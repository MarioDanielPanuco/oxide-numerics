//! Classical fourth-order Runge–Kutta for u' = −A u, composed on the host
//! from an operator application and `axpy`/`copy`.
//!
//! One step is 15 launches on four device vectors of the operator's
//! dimension: the state `u` and the scratch `acc`, `s`, `q` of [`Rk4Work`].
//! The order is fixed; `common::heat_ref::rk4_device_order` emulates it on
//! the host and the heat rung compares the two bit for bit.
//!
//! ```text
//!  1  q   <- A u              (spmv)
//!  2  acc <- u                (copy)
//!  3  acc <- neg_sixth_dt·q + acc
//!  4  s   <- u                (copy)
//!  5  s   <- neg_half_dt·q + s
//!  6  q   <- A s
//!  7  acc <- neg_third_dt·q + acc
//!  8  s   <- u                (copy)
//!  9  s   <- neg_half_dt·q + s
//! 10  q   <- A s
//! 11  acc <- neg_third_dt·q + acc
//! 12  s   <- u                (copy)
//! 13  s   <- neg_dt·q + s
//! 14  q   <- A s
//! 15  acc <- neg_sixth_dt·q + acc
//!     swap(u, acc)            (host pointer swap, no launch)
//! ```
//!
//! 4 operator applications, 7 axpys (one fma per element each), 4 copies; no
//! host read-back.

use std::sync::Arc;

use cuda_core::{CudaStream, DeviceBuffer};

use crate::Real;
use crate::host::{CgBackend, Error, Scalar, drv, same_len};

/// The four coefficients of one RK4 step of u' = −A u, each −dt·c computed
/// in f64 and rounded to `T` once.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Rk4Coeffs<T: Real> {
    pub neg_dt: T,
    pub neg_half_dt: T,
    pub neg_third_dt: T,
    pub neg_sixth_dt: T,
}

impl<T: Real> Rk4Coeffs<T> {
    /// `T::from_f64(-dt)`, `T::from_f64(-dt / 2.0)`, `T::from_f64(-dt / 3.0)`,
    /// `T::from_f64(-dt / 6.0)`.
    pub fn new(dt: f64) -> Self {
        Rk4Coeffs {
            neg_dt: T::from_f64(-dt),
            neg_half_dt: T::from_f64(-dt / 2.0),
            neg_third_dt: T::from_f64(-dt / 3.0),
            neg_sixth_dt: T::from_f64(-dt / 6.0),
        }
    }
}

/// Scratch of [`rk4_step`]: three vectors of the operator's dimension.
pub struct Rk4Work<T: Scalar> {
    acc: DeviceBuffer<T>,
    s: DeviceBuffer<T>,
    q: DeviceBuffer<T>,
}

impl<T: Scalar> Rk4Work<T> {
    pub fn new(stream: &Arc<CudaStream>, len: usize) -> Result<Self, Error> {
        let zeros = |what| DeviceBuffer::<T>::zeroed(stream, len).map_err(drv(what));
        Ok(Rk4Work {
            acc: zeros("rk4 acc")?,
            s: zeros("rk4 s")?,
            q: zeros("rk4 q")?,
        })
    }
}

/// The length guard of [`rk4_step`]: the state and the three scratch vectors
/// (`acc`, `s`, `q`) must each have the operator's dimension. No GPU.
fn rk4_lengths(dim: usize, u: usize, work: [usize; 3]) -> Result<(), Error> {
    same_len("rk4 u vs operator", dim, u)?;
    same_len("rk4 acc vs operator", dim, work[0])?;
    same_len("rk4 s vs operator", dim, work[1])?;
    same_len("rk4 q vs operator", dim, work[2])
}

/// One classical RK4 step of u' = −A u, A = `be.spmv`, in the 15-launch order
/// of the module docs (4 spmv, 7 axpy, 4 copy), no host read-back. Stable
/// only while dt·λ_max(A) ≤ 2.7852935634 (the real stability limit of RK4);
/// the caller chooses dt. Errors, before any launch, if `u` or `w` does not
/// have `be.dim()` elements.
pub fn rk4_step<T: Scalar, B: CgBackend<T>>(
    be: &mut B,
    c: &Rk4Coeffs<T>,
    u: &mut DeviceBuffer<T>,
    w: &mut Rk4Work<T>,
) -> Result<(), Error> {
    rk4_lengths(be.dim(), u.len(), [w.acc.len(), w.s.len(), w.q.len()])?;
    be.spmv(u, &mut w.q)?; //                         1
    be.copy(u, &mut w.acc)?; //                       2
    be.axpy(c.neg_sixth_dt, &w.q, &mut w.acc)?; //    3
    be.copy(u, &mut w.s)?; //                         4
    be.axpy(c.neg_half_dt, &w.q, &mut w.s)?; //       5
    be.spmv(&w.s, &mut w.q)?; //                      6
    be.axpy(c.neg_third_dt, &w.q, &mut w.acc)?; //    7
    be.copy(u, &mut w.s)?; //                         8
    be.axpy(c.neg_half_dt, &w.q, &mut w.s)?; //       9
    be.spmv(&w.s, &mut w.q)?; //                     10
    be.axpy(c.neg_third_dt, &w.q, &mut w.acc)?; //   11
    be.copy(u, &mut w.s)?; //                        12
    be.axpy(c.neg_dt, &w.q, &mut w.s)?; //           13
    be.spmv(&w.s, &mut w.q)?; //                     14
    be.axpy(c.neg_sixth_dt, &w.q, &mut w.acc)?; //   15
    std::mem::swap(u, &mut w.acc);
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn coefficients_round_once_from_f64() {
        let c = Rk4Coeffs::<f32>::new(0.3);
        assert_eq!(c.neg_dt, -0.3f64 as f32);
        assert_eq!(c.neg_half_dt, (-0.3f64 / 2.0) as f32);
        assert_eq!(c.neg_third_dt, (-0.3f64 / 3.0) as f32);
        assert_eq!(c.neg_sixth_dt, (-0.3f64 / 6.0) as f32);
        // Rounded once from f64, not derived from the rounded dt. With
        // dt = 3·(1 + 0.4·2⁻²³): dt/3 is 0.4 ulp above 1 and rounds to 1,
        // while fl(dt) = 3 + 2⁻²² (0.6 ulp, rounded up) and fl(fl(dt)/3) is
        // 1 + 2⁻²³.
        let e = Rk4Coeffs::<f32>::new(3.0 * (1.0 + 0.4 * 2f64.powi(-23)));
        assert_eq!(e.neg_third_dt, -1.0);
        assert_eq!(e.neg_dt, -(3.0 + 2f32.powi(-22)));
        assert_eq!(e.neg_dt / 3.0, -(1.0 + f32::EPSILON));
        let d = Rk4Coeffs::<f64>::new(0.3);
        assert_eq!(
            (d.neg_dt, d.neg_half_dt, d.neg_third_dt, d.neg_sixth_dt),
            (-0.3, -0.3 / 2.0, -0.3 / 3.0, -0.3 / 6.0)
        );
    }

    #[test]
    fn rk4_lengths_must_all_equal_the_operator_dimension() {
        assert_eq!(rk4_lengths(16, 16, [16, 16, 16]), Ok(()));
        for (u, work) in [
            (15, [16, 16, 16]),
            (16, [15, 16, 16]),
            (16, [16, 17, 16]),
            (16, [16, 16, 15]),
        ] {
            assert!(
                matches!(
                    rk4_lengths(16, u, work),
                    Err(Error::LengthMismatch { expected: 16, .. })
                ),
                "u {u} work {work:?}"
            );
        }
    }
}
