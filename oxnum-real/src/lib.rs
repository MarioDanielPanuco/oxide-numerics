//! `Real`: the one abstraction every oxide-numerics kernel is generic over.
//! `no_std` because device code reaches into it.
#![no_std]
#![feature(core_intrinsics)]
#![allow(internal_features)]

use core::ops::{Add, Div, Mul, Sub};

use cuda_device::atomic::{AtomicOrdering, DeviceAtomicF32, DeviceAtomicF64};
use cuda_device::warp::{shuffle_xor_f32, shuffle_xor_f64};

/// A floating-point scalar the kernels are generic over.
///
/// Every method lowers to a single device operation or a libdevice call.
/// Nothing here hides a loop, an allocation, or a branch (spec §4).
pub trait Real:
    Copy
    + Send
    + Sync
    + 'static
    + PartialOrd
    + core::fmt::Debug
    + Add<Output = Self>
    + Sub<Output = Self>
    + Mul<Output = Self>
    + Div<Output = Self>
{
    const ZERO: Self;
    const ONE: Self;
    /// Unit roundoff u: 2^-24 for f32, 2^-53 for f64.
    const UNIT_ROUNDOFF: f64;
    /// Short name used in CSV rows and kernel-name suffixes: "f32" or "f64".
    const NAME: &'static str;
    /// Device atomic cell type for this scalar.
    type Atomic;

    fn from_f64(x: f64) -> Self;
    fn to_f64(self) -> f64;
    fn sqrt(self) -> Self;
    fn abs(self) -> Self;
    /// `self * a + b` with one rounding (fma).
    fn mul_add(self, a: Self, b: Self) -> Self;
    /// Warp shuffle-xor of `self` across the full warp.
    fn shfl_xor(self, lane_mask: u32) -> Self;
    /// Relaxed atomic add into `target`.
    fn atomic_add(target: &Self::Atomic, v: Self);
}

impl Real for f32 {
    const ZERO: Self = 0.0;
    const ONE: Self = 1.0;
    const UNIT_ROUNDOFF: f64 = 5.960_464_477_539_063e-8; // 2^-24
    const NAME: &'static str = "f32";
    type Atomic = DeviceAtomicF32;

    #[inline(always)]
    fn from_f64(x: f64) -> Self {
        x as f32
    }
    #[inline(always)]
    fn to_f64(self) -> f64 {
        self as f64
    }
    #[inline(always)]
    fn sqrt(self) -> Self {
        libm_sqrt_f32(self)
    }
    #[inline(always)]
    fn abs(self) -> Self {
        self.abs()
    }
    #[inline(always)]
    fn mul_add(self, a: Self, b: Self) -> Self {
        core::intrinsics::fmaf32(self, a, b)
    }
    #[inline(always)]
    fn shfl_xor(self, lane_mask: u32) -> Self {
        shuffle_xor_f32(self, lane_mask)
    }
    #[inline(always)]
    fn atomic_add(target: &Self::Atomic, v: Self) {
        let _ = target.fetch_add(v, AtomicOrdering::Relaxed);
    }
}

impl Real for f64 {
    const ZERO: Self = 0.0;
    const ONE: Self = 1.0;
    const UNIT_ROUNDOFF: f64 = 1.110_223_024_625_156_5e-16; // 2^-53
    const NAME: &'static str = "f64";
    type Atomic = DeviceAtomicF64;

    #[inline(always)]
    fn from_f64(x: f64) -> Self {
        x
    }
    #[inline(always)]
    fn to_f64(self) -> f64 {
        self
    }
    #[inline(always)]
    fn sqrt(self) -> Self {
        libm_sqrt_f64(self)
    }
    #[inline(always)]
    fn abs(self) -> Self {
        self.abs()
    }
    #[inline(always)]
    fn mul_add(self, a: Self, b: Self) -> Self {
        core::intrinsics::fmaf64(self, a, b)
    }
    #[inline(always)]
    fn shfl_xor(self, lane_mask: u32) -> Self {
        shuffle_xor_f64(self, lane_mask)
    }
    #[inline(always)]
    fn atomic_add(target: &Self::Atomic, v: Self) {
        let _ = target.fetch_add(v, AtomicOrdering::Relaxed);
    }
}

// `no_std` has no `f32::sqrt`; the `sqrtf32`/`sqrtf64` intrinsics are what
// std's methods call. The intrinsic itself lowers to `llvm.sqrt.*`; whether
// cuda-oxide's backend emits a native `sqrt.rn` PTX instruction from that or
// routes it through libdevice (the upstream `libdevice_math` example
// exercises the libdevice path) is not assumed here -- it is verified by the
// reduce rung's norm2 check (spec §4).
#[inline(always)]
fn libm_sqrt_f32(x: f32) -> f32 {
    core::intrinsics::sqrtf32(x)
}
#[inline(always)]
fn libm_sqrt_f64(x: f64) -> f64 {
    core::intrinsics::sqrtf64(x)
}

#[cfg(test)]
mod tests {
    extern crate std;
    use super::Real;

    #[test]
    fn unit_roundoff_matches_ieee() {
        assert_eq!(<f32 as Real>::UNIT_ROUNDOFF, 2f64.powi(-24));
        assert_eq!(<f64 as Real>::UNIT_ROUNDOFF, 2f64.powi(-53));
    }

    #[test]
    fn f64_round_trip_is_exact_for_f64_and_rounds_for_f32() {
        let x = 0.1f64;
        assert_eq!(<f64 as Real>::from_f64(x).to_f64(), x);
        assert_eq!(<f32 as Real>::from_f64(x).to_f64(), 0.1f32 as f64);
    }

    #[test]
    fn mul_add_is_a_single_rounding() {
        // a = 1 + 2^-52, b = 1 - 2^-52, c = -1. Exactly, a*b = 1 - 2^-104, so
        // fma(a, b, c) = -2^-104 (representable; one rounding keeps it), while
        // (a*b) + c rounds a*b to 1.0 first and gives 0.0.
        let a = 1.0f64 + 2f64.powi(-52);
        let b = 1.0f64 - 2f64.powi(-52);
        let c = -1.0f64;
        assert_eq!(<f64 as Real>::mul_add(a, b, c), -(2f64.powi(-104)));
        assert_eq!(a * b + c, 0.0);
    }

    #[test]
    fn sqrt_and_abs_forward_to_std() {
        assert_eq!(<f32 as Real>::sqrt(9.0), 3.0);
        assert_eq!(<f64 as Real>::abs(-2.5), 2.5);
        assert_eq!(<f32 as Real>::abs(-0.0).to_bits(), 0.0f32.to_bits());
        assert_eq!(<f64 as Real>::abs(-0.0).to_bits(), 0.0f64.to_bits());
    }
}
