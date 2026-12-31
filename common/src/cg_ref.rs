//! Sequential conjugate gradients on the host: the reference the `cg` rung's
//! iteration counts are compared with, and the measurement behind its
//! stopping rule (spec §6, CG row).

use crate::laplacian::Csr;

/// Arithmetic the reference runs in. `F32` rounds every operation's f64
/// result to f32; for +, −, ×, ÷ and √ on f32 operands that equals the f32
/// operation (53 ≥ 2·24 + 2, so the double rounding is innocuous).
#[derive(Debug, Clone, Copy, PartialEq)]
pub enum Arith {
    F64,
    F32,
}

impl Arith {
    fn r(self, v: f64) -> f64 {
        match self {
            Arith::F64 => v,
            Arith::F32 => v as f32 as f64,
        }
    }
}

/// What `tol` is compared with. Both use the recursively updated residual r_k.
#[derive(Debug, Clone, Copy, PartialEq)]
pub enum StopRule {
    /// ‖r_k‖₂ ≤ tol·‖b‖₂ (spec §6 as first written).
    RelativeResidual,
    /// ‖r_k‖₂ ≤ tol·(norm_a·‖x_k‖₂ + ‖b‖₂): the normwise backward error of
    /// x_k, with `norm_a` standing in for ‖A‖₂.
    BackwardError,
}

pub struct CgRefOptions {
    pub tol: f64,
    pub max_iter: usize,
    /// An upper bound on ‖A‖₂; 8/h² for the five-point Laplacian (spec §5.1).
    pub norm_a: f64,
    pub rule: StopRule,
    pub arith: Arith,
}

pub struct CgRefResult {
    pub x: Vec<f64>,
    /// Iterations performed (x updates).
    pub iterations: usize,
    /// `backward_error(a, x, b, norm_a)` of the returned x, in f64.
    pub backward_error: f64,
    /// ‖b − A x‖₂ / ‖b‖₂ of the returned x, residual recomputed in f64.
    pub relative_residual: f64,
    /// Minimum over the iterates x_1..x_k of that same recomputed quantity.
    pub min_relative_residual: f64,
}

fn norm2(v: &[f64]) -> f64 {
    v.iter().map(|e| e * e).sum::<f64>().sqrt()
}

/// b − A x in f64, row sums accumulated sequentially in storage order.
fn residual(a: &Csr, x: &[f64], b: &[f64]) -> Vec<f64> {
    (0..a.n_rows)
        .map(|k| b[k] - a.row(k).map(|(c, v)| v * x[c]).sum::<f64>())
        .collect()
}

/// Normwise backward error ‖b − A x‖₂ / (norm_a·‖x‖₂ + ‖b‖₂), computed in
/// f64. With norm_a = ‖A‖₂ this is the smallest ε for which
/// (A + ΔA) x = b + Δb with ‖ΔA‖₂ ≤ ε‖A‖₂, ‖Δb‖₂ ≤ ε‖b‖₂ (Rigal–Gaches);
/// with norm_a ≥ ‖A‖₂ it is a lower bound on that ε.
pub fn backward_error(a: &Csr, x: &[f64], b: &[f64], norm_a: f64) -> f64 {
    let (rn, xn, bn) = (norm2(&residual(a, x, b)), norm2(x), norm2(b));
    if rn == 0.0 {
        return 0.0;
    }
    rn / (norm_a * xn + bn)
}

/// Sequential f64 CG from x₀ = 0, stopping on the spec's relative-residual
/// rule. `norm_a` for the reported backward error is ‖A‖_∞ (the largest
/// absolute row sum), which bounds ‖A‖₂ for symmetric A.
pub fn cg_ref(a: &Csr, b: &[f64], tol: f64, max_iter: usize) -> CgRefResult {
    let norm_a = (0..a.n_rows)
        .map(|k| a.row(k).map(|(_, v)| v.abs()).sum::<f64>())
        .fold(0.0, f64::max);
    cg_ref_with(
        a,
        b,
        &CgRefOptions {
            tol,
            max_iter,
            norm_a,
            rule: StopRule::RelativeResidual,
            arith: Arith::F64,
        },
    )
}

/// Unpreconditioned CG from x₀ = 0 in `opts.arith`, plain (non-fma)
/// operations, every dot and row sum accumulated sequentially in index order.
/// Stops when `opts.rule` holds, at `opts.max_iter`, when r_k is exactly
/// zero, or when p·Ap ≤ 0 (or is NaN); the iterate reached is returned.
pub fn cg_ref_with(a: &Csr, b: &[f64], opts: &CgRefOptions) -> CgRefResult {
    assert_eq!(a.n_rows, a.n_cols);
    assert_eq!(a.n_rows, b.len());
    let ar = opts.arith;
    let m = b.len();
    let dot = |u: &[f64], v: &[f64]| {
        u.iter()
            .zip(v)
            .fold(0.0, |acc, (&p, &q)| ar.r(acc + ar.r(p * q)))
    };
    let b_t: Vec<f64> = b.iter().map(|&v| ar.r(v)).collect();
    let b_norm = ar.r(dot(&b_t, &b_t).sqrt());

    let mut x = vec![0.0; m];
    let mut r = b_t.clone();
    let mut p = r.clone();
    let mut ap = vec![0.0; m];
    let mut rr = dot(&r, &r);
    let mut iterations = 0;
    let mut min_relative_residual = f64::INFINITY;
    let b_norm_f64 = norm2(&b_t);

    while iterations < opts.max_iter && rr > 0.0 {
        for (k, slot) in ap.iter_mut().enumerate() {
            *slot = a
                .row(k)
                .fold(0.0, |acc, (c, v)| ar.r(acc + ar.r(ar.r(v) * p[c])));
        }
        let p_ap = dot(&p, &ap);
        if p_ap.is_nan() || p_ap <= 0.0 {
            break;
        }
        let alpha = ar.r(rr / p_ap);
        for i in 0..m {
            x[i] = ar.r(x[i] + ar.r(alpha * p[i]));
            r[i] = ar.r(r[i] - ar.r(alpha * ap[i]));
        }
        iterations += 1;
        let rr_new = dot(&r, &r);
        min_relative_residual =
            min_relative_residual.min(norm2(&residual(a, &x, &b_t)) / b_norm_f64);

        let r_norm = ar.r(rr_new.sqrt());
        let threshold = match opts.rule {
            StopRule::RelativeResidual => ar.r(opts.tol * b_norm),
            StopRule::BackwardError => {
                let x_norm = ar.r(dot(&x, &x).sqrt());
                ar.r(opts.tol * ar.r(ar.r(opts.norm_a * x_norm) + b_norm))
            }
        };
        if r_norm <= threshold {
            break;
        }
        let beta = ar.r(rr_new / rr);
        for i in 0..m {
            p[i] = ar.r(r[i] + ar.r(beta * p[i]));
        }
        rr = rr_new;
    }

    CgRefResult {
        backward_error: backward_error(a, &x, &b_t, opts.norm_a),
        relative_residual: norm2(&residual(a, &x, &b_t)) / b_norm_f64,
        min_relative_residual,
        iterations,
        x,
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::laplacian::{laplace_csr, manufactured};

    fn poisson_rhs(n: usize) -> Vec<f64> {
        let c = 2.0 * std::f64::consts::PI * std::f64::consts::PI;
        manufactured(n).iter().map(|u| c * u).collect()
    }

    fn norm_a(n: usize) -> f64 {
        8.0 * ((n + 1) * (n + 1)) as f64
    }

    #[test]
    fn cg_ref_converges_on_small_laplacian() {
        let a = laplace_csr(8);
        let (b, _) = crate::refs::spmv_ref(&a, &vec![1.0; 64]);
        let r = cg_ref(&a, &b, 1e-13, 200);
        let worst = r.x.iter().map(|v| (v - 1.0).abs()).fold(0.0, f64::max);
        assert!(
            worst <= 1e-10,
            "max |x - 1| = {worst:e} after {} iterations",
            r.iterations
        );
    }

    #[test]
    fn relative_residual_floor_exceeds_spec_tol_at_n512() {
        let n = 512;
        let a = laplace_csr(n);
        let r = cg_ref_with(
            &a,
            &poisson_rhs(n),
            &CgRefOptions {
                tol: 0.0,
                max_iter: 4 * n,
                norm_a: norm_a(n),
                rule: StopRule::RelativeResidual,
                arith: Arith::F64,
            },
        );
        println!(
            "N=512 f64: min over {} iterations of ||b - A x_k||_2 / ||b||_2 = {:e}",
            r.iterations, r.min_relative_residual
        );
        assert_eq!(r.iterations, 4 * n);
        assert!(r.min_relative_residual > 1e-12 && r.min_relative_residual < 1e-10);
    }

    #[test]
    fn backward_error_reaches_spec_tol() {
        let n = 512;
        let a = laplace_csr(n);
        for (arith, tol) in [(Arith::F64, 1e-12), (Arith::F32, 1e-6)] {
            let r = cg_ref_with(
                &a,
                &poisson_rhs(n),
                &CgRefOptions {
                    tol: 0.0,
                    max_iter: 4 * n,
                    norm_a: norm_a(n),
                    rule: StopRule::RelativeResidual,
                    arith,
                },
            );
            println!(
                "N=512 {arith:?}: after {} iterations backward error = {:e}, relative residual = {:e} (min {:e})",
                r.iterations, r.backward_error, r.relative_residual, r.min_relative_residual
            );
            assert_eq!(r.iterations, 4 * n);
            // Measured 1.9e-16 (f64) and 1.1e-7 (f32): within tol, and not
            // orders below it, which is what an f32 run that silently ran
            // in f64 would show.
            assert!(
                r.backward_error <= tol && r.backward_error > tol * 1e-5,
                "{arith:?}: {:e} outside ({:e}, {tol:e}]",
                r.backward_error,
                tol * 1e-5
            );
        }
    }

    /// The same loop written directly in `f32`, same operation order.
    fn cg_native_f32(a: &Csr, b: &[f64], iters: usize) -> Vec<f32> {
        let m = b.len();
        let dot = |u: &[f32], v: &[f32]| u.iter().zip(v).fold(0.0f32, |s, (p, q)| s + p * q);
        let mut x = vec![0.0f32; m];
        let mut r: Vec<f32> = b.iter().map(|&v| v as f32).collect();
        let mut p = r.clone();
        let mut rr = dot(&r, &r);
        for _ in 0..iters {
            let ap: Vec<f32> = (0..m)
                .map(|k| a.row(k).fold(0.0f32, |s, (c, v)| s + v as f32 * p[c]))
                .collect();
            let alpha = rr / dot(&p, &ap);
            for i in 0..m {
                x[i] += alpha * p[i];
                r[i] -= alpha * ap[i];
            }
            let rr_new = dot(&r, &r);
            let beta = rr_new / rr;
            for i in 0..m {
                p[i] = r[i] + beta * p[i];
            }
            rr = rr_new;
        }
        x
    }

    #[test]
    fn f32_arithmetic_matches_native_f32_bitwise() {
        let n = 8;
        let a = laplace_csr(n);
        let b = vec![1.0; n * n];
        let opts = |arith| CgRefOptions {
            tol: 0.0,
            max_iter: 12,
            norm_a: norm_a(n),
            rule: StopRule::RelativeResidual,
            arith,
        };
        let emulated = cg_ref_with(&a, &b, &opts(Arith::F32));
        assert_eq!(emulated.iterations, 12);
        let native = cg_native_f32(&a, &b, 12);
        for (e, v) in emulated.x.iter().zip(&native) {
            assert_eq!((*e as f32).to_bits(), v.to_bits());
            assert_eq!(*e, *v as f64, "an emulated value must be exactly an f32");
        }
        // And it is not the f64 run.
        let f64_run = cg_ref_with(&a, &b, &opts(Arith::F64));
        assert!(emulated.x.iter().zip(&f64_run.x).any(|(e, d)| e != d));
    }

    #[test]
    fn backward_error_of_an_exact_solution_is_zero() {
        // A = I (3x3), x = b: residual is exactly zero.
        let a = Csr {
            n_rows: 3,
            n_cols: 3,
            row_ptr: vec![0, 1, 2, 3],
            col_idx: vec![0, 1, 2],
            vals: vec![1.0; 3],
        };
        let b = [1.0, -2.0, 3.0];
        assert_eq!(backward_error(&a, &b, &b, 1.0), 0.0);
        // x = 0: ||b|| / (0 + ||b||) = 1.
        assert_eq!(backward_error(&a, &[0.0; 3], &b, 1.0), 1.0);
    }
}
