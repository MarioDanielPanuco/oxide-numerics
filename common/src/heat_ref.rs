//! The heat problem of spec §5.3 on the host: the stability polynomial of
//! classical RK4, the step rule, the exact solutions of the fully discrete
//! scheme, and an emulation of the device's RK4 step in its launch order.

use oxnum::rk4::Rk4Coeffs;
use oxnum_real::Real;

use crate::bounds::{grid_errors, max_abs, max_abs_diff};
use crate::laplacian::{lambda_h, mode};
use crate::refs::laplace5_device_order;

/// x* with R(−x*) = 1: classical RK4 is stable on the real axis exactly for
/// Δt·λ ∈ [0, x*]. −x* is the one real root of x³ + 4x² + 12x + 24
/// ((R(x) − 1)·24/x), found by bisection; the cubic's residual there is 0 in
/// f64. Spec §5.3 quotes 2.7853 [Hairer–Wanner §IV.2].
pub const RK4_REAL_LIMIT: f64 = 2.785293563405282;

/// Final time of the heat study (spec §5.3).
pub const T_END: f64 = 0.1;

/// The stability polynomial of classical RK4: R(x) = 1 + x + x²/2 + x³/6 + x⁴/24.
pub fn rk4_r(x: f64) -> f64 {
    1.0 + x + x * x / 2.0 + x * x * x / 6.0 + x * x * x * x / 24.0
}

/// Steps to `T_END` on an `n_grid` × `n_grid` grid: ⌈(n_grid + 1)²/3⌉ in
/// integer arithmetic, so Δt = T_END/steps ≤ 0.3·h² and Δt·λ_max < 2.4.
pub fn heat_steps(n_grid: usize) -> usize {
    ((n_grid + 1) * (n_grid + 1)).div_ceil(3)
}

/// ρ̃(λ) − 1, the amplification factor of one RK4 step of u' = −λu minus one,
/// evaluated in f64 from the `T`-rounded coefficients the device uses. With
/// a₁ = −`neg_dt`, a₂ = −`neg_half_dt`, b₃ = −`neg_third_dt`,
/// b₆ = −`neg_sixth_dt`:
///
/// ρ̃ − 1 = −(b₆λ + b₃λ·s₂ + b₃λ·s₃ + b₆λ·s₄), s₂ = 1 − a₂λ,
/// s₃ = 1 − a₂λ·s₂, s₄ = 1 − a₁λ·s₃,
///
/// which is R(−Δtλ) − 1 for exact coefficients. Formed without subtracting
/// from 1, so it keeps its relative accuracy for small Δtλ.
pub fn rk4_amp_minus_one<T: Real>(c: &Rk4Coeffs<T>, lam: f64) -> f64 {
    let a1 = -c.neg_dt.to_f64();
    let a2 = -c.neg_half_dt.to_f64();
    let b3 = -c.neg_third_dt.to_f64();
    let b6 = -c.neg_sixth_dt.to_f64();
    let s2 = 1.0 - a2 * lam;
    let s3 = 1.0 - a2 * lam * s2;
    let s4 = 1.0 - a1 * lam * s3;
    -(b6 * lam + b3 * lam * s2 + b3 * lam * s3 + b6 * lam * s4)
}

/// ρ̃(λ)^steps = exp(steps · ln(1 + (ρ̃ − 1))) through `ln_1p`: `powi` on a
/// rounded ρ̃ ≈ 1 carries a relative error of order steps·2⁻⁵³.
pub fn rk4_growth<T: Real>(c: &Rk4Coeffs<T>, lam: f64, steps: usize) -> f64 {
    (steps as f64 * rk4_amp_minus_one(c, lam).ln_1p()).exp()
}

/// Σ w(p, q)·`mode(n, p, q)` over the listed (p, q), accumulated in list
/// order: the first term is `w·mode` itself, each further one is one f64
/// multiplication and one f64 addition per entry.
pub fn superpose(n: usize, modes: &[(usize, usize)], w: impl Fn(usize, usize) -> f64) -> Vec<f64> {
    let mut out = vec![0.0f64; n * n];
    for (idx, &(p, q)) in modes.iter().enumerate() {
        let (m, wpq) = (mode(n, p, q), w(p, q));
        for (o, v) in out.iter_mut().zip(&m) {
            *o = if idx == 0 { wpq * v } else { *o + wpq * v };
        }
    }
    out
}

/// The PDE solution Σ exp(−(p² + q²)π²·T_END)·φ^pq on the grid.
pub fn pde_solution(n: usize, modes: &[(usize, usize)]) -> Vec<f64> {
    use std::f64::consts::PI;
    superpose(n, modes, |p, q| {
        (-((p * p + q * q) as f64) * PI * PI * T_END).exp()
    })
}

/// The semi-discrete solution Σ exp(−λ^h_pq·T_END)·φ^pq: exact in time, A_h
/// in space.
pub fn semi_discrete(n: usize, modes: &[(usize, usize)]) -> Vec<f64> {
    superpose(n, modes, |p, q| (-lambda_h(n, p, q) * T_END).exp())
}

/// The H2 gate on max_k |u^M_k − Σ ρ̃^M φ_k| / max_k |u^M_k|: 10⁻⁹ in f64 (a
/// linear scheme against its own closed form; what is left is accumulated
/// rounding), max(steps, 8)·u in f32. The f32 gate is empirical, not a bound:
/// less than one unit roundoff of drift per step on average, which is a
/// statement about many steps. The floor of 8·u is for the two grids with
/// fewer than 8 steps, N = 2 (3 steps) and N = 3 (6 steps): the host
/// emulation deviates by 3.41·u at N = 2 (φ¹¹ + φ²¹) and 2.27·u at N = 3
/// (φ¹¹), so steps·u fails a correct run at N = 2. Over 2 ≤ N ≤ 130, both
/// initial conditions, the emulation reaches at most 0.43 of this gate
/// (N = 2), and at most 0.35 from N = 4 on, where the gate is steps·u.
pub fn h2_gate<T: Real>(steps: usize) -> f64 {
    if T::NAME == "f64" {
        1e-9
    } else {
        steps.max(8) as f64 * T::UNIT_ROUNDOFF
    }
}

/// The H3 gate on [`Measured::h3`], applied in f64: 10⁻⁵ + τ/σ, with
/// σ = ‖u_h(T) − u(T)‖_h the spatial error and τ = ‖Σ ρ̃^M φ − u_h(T)‖_h the
/// temporal error of the scheme, both known in closed form.
///
/// By the triangle inequality, with e = ‖u^M − u(T)‖_h,
/// |e − σ| ≤ ‖u^M − u_h(T)‖_h ≤ ‖u^M − Σ ρ̃^M φ‖_h + τ, so
/// |e/σ − 1| ≤ τ/σ + ‖u^M − Σ ρ̃^M φ‖_h/σ: the gate holds whenever the
/// rounding accumulated by the run, measured in ‖·‖_h, is at most 10⁻⁵·σ.
/// For one mode the three closed forms are parallel, e = σ ± τ up to that
/// rounding, and the gate has no slack beyond the 10⁻⁵.
///
/// Under the step rule Δt ≤ 0.3h², τ/σ ≈ 12.5·h⁶ for φ¹¹ (2.81·h⁸ against
/// 0.2255·h², spec §5.3). As `measure::<f64>` evaluates it, it is
/// 2.0·10⁻² at N = 2, below 10⁻⁵ from N = 10 (φ¹¹; from N = 13 for
/// φ¹¹ + φ²¹, where it is 0.15 at N = 2), and 7.8·10⁻¹⁰ at N = 64, the
/// largest value on 64 ≤ N ≤ 130.
/// The constant 10⁻⁵ alone, which this gate first was, fails a correct run
/// for N ≤ 9 (φ¹¹) and N ≤ 11 (φ¹¹ + φ²¹).
pub fn h3_gate(m: &Measured) -> f64 {
    1e-5 + m.temporal
}

/// A full run to `T_END` measured against its three references.
pub struct Measured {
    /// ‖u^M − u(T)‖_h, h·‖·‖₂ on the N² grid values, against the PDE solution.
    pub eh: f64,
    /// ‖u^M − u(T)‖_∞.
    pub emax: f64,
    /// H2: max_k |u^M_k − Σ ρ̃^M φ_k| / max_k |u^M_k|.
    pub dev: f64,
    /// H3: |‖u^M − u(T)‖_h / ‖u_h(T) − u(T)‖_h − 1|.
    pub h3: f64,
    /// τ/σ = ‖Σ ρ̃^M φ − u_h(T)‖_h / ‖u_h(T) − u(T)‖_h: the temporal error of
    /// the scheme at T over its spatial error, from the closed forms alone.
    pub temporal: f64,
}

/// Measures the state `u` after `steps` steps with coefficients `c` from
/// u⁰ = Σ φ^pq over `modes` on an n × n grid. All arithmetic in f64.
pub fn measure<T: Real>(
    n: usize,
    modes: &[(usize, usize)],
    c: &Rk4Coeffs<T>,
    steps: usize,
    u: &[T],
) -> Measured {
    let u: Vec<f64> = u.iter().map(|x| x.to_f64()).collect();
    let pde = pde_solution(n, modes);
    let (eh, emax) = grid_errors(n, &u, &pde);
    let exact = superpose(n, modes, |p, q| rk4_growth(c, lambda_h(n, p, q), steps));
    let semi = semi_discrete(n, modes);
    let spatial = grid_errors(n, &semi, &pde).0;
    Measured {
        eh,
        emax,
        dev: max_abs_diff(&u, &exact) / max_abs(&u),
        h3: (eh / spatial - 1.0).abs(),
        temporal: grid_errors(n, &exact, &semi).0 / spatial,
    }
}

/// Host emulation, in `T` arithmetic, of `steps` steps of `oxnum::rk4::rk4_step`
/// on the stencil operator of an n × n grid, in the launch order of that
/// module: operator = [`laplace5_device_order`] with h_inv2 = (n+1)² rounded
/// to `T`, axpy = `alpha.mul_add(x, y)`, copy exact. Returns the state.
pub fn rk4_device_order<T: Real>(n: usize, c: &Rk4Coeffs<T>, u0: &[T], steps: usize) -> Vec<T> {
    assert_eq!(u0.len(), n * n);
    let h_inv2 = T::from_f64(((n + 1) * (n + 1)) as f64);
    let lap = |x: &[T]| laplace5_device_order(n, h_inv2, x);
    let axpy = |alpha: T, x: &[T], y: &mut [T]| {
        for (yi, &xi) in y.iter_mut().zip(x) {
            *yi = alpha.mul_add(xi, *yi);
        }
    };
    let mut u = u0.to_vec();
    let mut acc = vec![T::ZERO; n * n];
    let mut s = vec![T::ZERO; n * n];
    for _ in 0..steps {
        let q = lap(&u); //                          1
        acc.copy_from_slice(&u); //                  2
        axpy(c.neg_sixth_dt, &q, &mut acc); //       3
        s.copy_from_slice(&u); //                    4
        axpy(c.neg_half_dt, &q, &mut s); //          5
        let q = lap(&s); //                          6
        axpy(c.neg_third_dt, &q, &mut acc); //       7
        s.copy_from_slice(&u); //                    8
        axpy(c.neg_half_dt, &q, &mut s); //          9
        let q = lap(&s); //                         10
        axpy(c.neg_third_dt, &q, &mut acc); //      11
        s.copy_from_slice(&u); //                   12
        axpy(c.neg_dt, &q, &mut s); //              13
        let q = lap(&s); //                         14
        axpy(c.neg_sixth_dt, &q, &mut acc); //      15
        std::mem::swap(&mut u, &mut acc);
    }
    u
}

/// Index m ≥ 1 of the first `r[m]` that is not ≤ `r[m − 1]` (a NaN on either
/// side counts), or `None`.
pub fn first_energy_violation(r: &[f64]) -> Option<usize> {
    (1..r.len()).find(|&m| !matches!(r[m].partial_cmp(&r[m - 1]), Some(o) if o.is_le()))
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::bounds::loglog_slope;
    use std::f64::consts::PI;

    const ONE: &[(usize, usize)] = &[(1, 1)];
    const TWO: &[(usize, usize)] = &[(1, 1), (2, 1)];

    /// u⁰ = superpose(modes) rounded to `T`, `steps` emulated steps of size
    /// `dt`; the state in f64 and the coefficients used.
    fn run<T: Real>(
        n: usize,
        modes: &[(usize, usize)],
        steps: usize,
        dt: f64,
    ) -> (Vec<f64>, Rk4Coeffs<T>) {
        let c = Rk4Coeffs::<T>::new(dt);
        let u0: Vec<T> = superpose(n, modes, |_, _| 1.0)
            .iter()
            .map(|&v| T::from_f64(v))
            .collect();
        let u = rk4_device_order(n, &c, &u0, steps);
        (u.iter().map(|v| v.to_f64()).collect(), c)
    }

    fn full_run<T: Real>(n: usize, modes: &[(usize, usize)]) -> (Vec<f64>, Rk4Coeffs<T>, usize) {
        let steps = heat_steps(n);
        let (u, c) = run::<T>(n, modes, steps, T_END / steps as f64);
        (u, c, steps)
    }

    fn sci(v: &[f64]) -> String {
        let s: Vec<String> = v.iter().map(|x| format!("{x:.4e}")).collect();
        s.join(", ")
    }

    /// max_k |u_k − Σ ρ̃_{pq}^steps φ^{pq}_k| / max_k |u_k|.
    fn closed_form_deviation<T: Real>(
        n: usize,
        modes: &[(usize, usize)],
        u: &[f64],
        c: &Rk4Coeffs<T>,
        steps: usize,
    ) -> f64 {
        let exact = superpose(n, modes, |p, q| rk4_growth(c, lambda_h(n, p, q), steps));
        let diff: Vec<f64> = u.iter().zip(&exact).map(|(a, b)| a - b).collect();
        max_abs(&diff) / max_abs(u)
    }

    #[test]
    fn rk4_limit_is_the_root_of_the_stability_cubic() {
        let x = -RK4_REAL_LIMIT;
        assert!((x * x * x + 4.0 * x * x + 12.0 * x + 24.0).abs() <= 1e-12);
        assert!((rk4_r(x) - 1.0).abs() <= 1e-14);
        assert!(rk4_r(1.05 * x) > 1.23 && rk4_r(0.95 * x) < 0.81);
    }

    #[test]
    fn heat_steps_keeps_dt_inside_the_rule() {
        assert_eq!(
            [64, 128, 256, 512].map(heat_steps),
            [1409, 5547, 22017, 87723]
        );
        assert_eq!([8, 16, 32].map(heat_steps), [27, 97, 363]);
        for n in 1..=4095usize {
            let dt_lam = T_END / heat_steps(n) as f64 * 8.0 * ((n + 1) * (n + 1)) as f64;
            assert!(dt_lam <= 2.4 * (1.0 + 1e-12), "n={n}: {dt_lam}");
        }
    }

    #[test]
    fn amplification_reduces_to_the_stability_polynomial() {
        let c = Rk4Coeffs::<f64>::new(1e-3);
        for lam in [10.0, 1000.0, 2700.0] {
            let d = (1.0 + rk4_amp_minus_one(&c, lam) - rk4_r(-1e-3 * lam)).abs();
            assert!(d <= 1e-14, "lam={lam}: {d:e}");
        }
    }

    #[test]
    fn amplification_uses_the_rounded_coefficients() {
        // In f32 the coefficients differ from the exact ones by up to 2^-24
        // relative; near the stability limit that moves ρ̃ by about 1e-7.
        let dt = 0.95 * RK4_REAL_LIMIT / lambda_h(64, 64, 64);
        let lam = lambda_h(64, 64, 64);
        let exact = rk4_amp_minus_one(&Rk4Coeffs::<f64>::new(dt), lam);
        let rounded = rk4_amp_minus_one(&Rk4Coeffs::<f32>::new(dt), lam);
        let d = (exact - rounded).abs();
        assert!(d > 1e-9 && d < 1e-6, "{d:e}");
    }

    #[test]
    fn growth_is_the_power_of_the_amplification() {
        let c = Rk4Coeffs::<f64>::new(1e-3);
        let rho: f64 = 1.0 + rk4_amp_minus_one(&c, 100.0);
        assert!((rk4_growth(&c, 100.0, 7) / rho.powi(7) - 1.0).abs() <= 1e-14);
        assert_eq!(rk4_growth(&c, 100.0, 0), 1.0);
    }

    #[test]
    fn superpose_is_one_addition_in_listed_order() {
        for n in [7usize, 64] {
            let one = superpose(n, ONE, |_, _| 1.0);
            let two = superpose(n, TWO, |_, _| 1.0);
            let (m11, m21) = (mode(n, 1, 1), mode(n, 2, 1));
            let u_star = crate::laplacian::manufactured(n);
            for k in 0..n * n {
                assert_eq!(one[k].to_bits(), u_star[k].to_bits(), "n={n} k={k}");
                assert_eq!(two[k].to_bits(), (m11[k] + m21[k]).to_bits(), "n={n} k={k}");
            }
        }
        let w = superpose(5, TWO, |p, _| p as f64 * 0.5);
        let (m11, m21) = (mode(5, 1, 1), mode(5, 2, 1));
        for k in 0..25 {
            assert_eq!(w[k].to_bits(), (0.5 * m11[k] + 1.0 * m21[k]).to_bits());
        }
    }

    #[test]
    fn one_emulated_step_scales_an_eigenvector_by_the_amplification() {
        // A_h φ = λφ, so one step is u ← ρ̃·u up to the rounding of the
        // 15 operations; the two-mode state separates into its two factors.
        let n = 16;
        let dt = T_END / heat_steps(n) as f64;
        let (u, c) = run::<f64>(n, TWO, 1, dt);
        let exact = superpose(n, TWO, |p, q| {
            1.0 + rk4_amp_minus_one(&c, lambda_h(n, p, q))
        });
        let diff: Vec<f64> = u.iter().zip(&exact).map(|(a, b)| a - b).collect();
        assert!(max_abs(&diff) <= 1e-14, "{:e}", max_abs(&diff));
    }

    #[test]
    fn f64_run_matches_the_closed_form() {
        for n in [64usize, 128] {
            for modes in [ONE, TWO] {
                let (u, c, steps) = full_run::<f64>(n, modes);
                let dev = closed_form_deviation(n, modes, &u, &c, steps);
                println!(
                    "f64 n={n} modes={} steps={steps}: dev {dev:.3e}",
                    modes.len()
                );
                assert!(dev <= 1e-11, "n={n} modes={}: {dev:e}", modes.len());
            }
        }
    }

    #[test]
    fn spatial_error_is_the_eigenvalue_error_f64() {
        for n in [64usize, 128] {
            let (u, _, _) = full_run::<f64>(n, ONE);
            let e = grid_errors(n, &u, &pde_solution(n, ONE)).0;
            let pred =
                0.5 * ((-lambda_h(n, 1, 1) * T_END).exp() - (-2.0 * PI * PI * T_END).exp()).abs();
            let rel = (e / pred - 1.0).abs();
            println!(
                "f64 n={n}: ‖u^M − u(T)‖_h {e:.6e}, predicted {pred:.6e}, |ratio − 1| {rel:.3e}"
            );
            assert!(rel <= 1e-7, "n={n}: {rel:e}");
        }
    }

    /// (slope of ‖·‖_h, slope of ‖·‖_∞) of the error against the PDE
    /// solution over `grids`, and the ‖·‖_h errors.
    fn space_slopes<T: Real>(grids: &[usize], modes: &[(usize, usize)]) -> (f64, f64, Vec<f64>) {
        let hs: Vec<f64> = grids.iter().map(|&n| 1.0 / (n + 1) as f64).collect();
        let (mut eh, mut emax) = (Vec::new(), Vec::new());
        for &n in grids {
            let (u, _, _) = full_run::<T>(n, modes);
            let (a, b) = grid_errors(n, &u, &pde_solution(n, modes));
            eh.push(a);
            emax.push(b);
        }
        (loglog_slope(&hs, &eh), loglog_slope(&hs, &emax), eh)
    }

    #[test]
    fn second_order_in_space_f64() {
        for modes in [ONE, TWO] {
            let (sh, smax, _) = space_slopes::<f64>(&[64, 128], modes);
            println!(
                "f64 N in {{64, 128}} modes={}: slopes {sh:.4} (h) {smax:.4} (max)",
                modes.len()
            );
            assert!(
                sh >= 1.9 && smax >= 1.9,
                "modes={}: {sh} {smax}",
                modes.len()
            );
        }
    }

    fn small_grid_slopes<T: Real>() {
        for modes in [ONE, TWO] {
            let (sh, smax, eh) = space_slopes::<T>(&[8, 16, 32, 64], modes);
            println!(
                "{} N in {{8, 16, 32, 64}} modes={}: slopes {sh:.4} (h) {smax:.4} (max); h-norm errors {}",
                T::NAME,
                modes.len(),
                sci(&eh)
            );
            for s in [sh, smax] {
                assert!(
                    (1.9..=2.1).contains(&s),
                    "{} modes={}: {s}",
                    T::NAME,
                    modes.len()
                );
            }
        }
    }

    #[test]
    fn second_order_in_space_on_small_grids_both_precisions() {
        small_grid_slopes::<f64>();
        small_grid_slopes::<f32>();
    }

    #[test]
    fn fourth_order_in_time_f64() {
        let n = 16;
        let semi = superpose(n, TWO, |p, q| (-lambda_h(n, p, q) * T_END).exp());
        let (mut dts, mut eh, mut emax) = (Vec::new(), Vec::new(), Vec::new());
        for steps in [89usize, 178, 356, 712] {
            let dt = T_END / steps as f64;
            let (u, _) = run::<f64>(n, TWO, steps, dt);
            let (a, b) = grid_errors(n, &u, &semi);
            dts.push(dt);
            eh.push(a);
            emax.push(b);
        }
        let (sh, smax) = (loglog_slope(&dts, &eh), loglog_slope(&dts, &emax));
        println!(
            "f64 N=16 two modes: temporal errors {} (h) {} (max), slopes {sh:.4} {smax:.4}",
            sci(&eh),
            sci(&emax)
        );
        for s in [sh, smax] {
            assert!((3.9..=4.1).contains(&s), "{s}");
        }
    }

    fn stability_pair<T: Real>(tol_in: f64, tol_out: f64) {
        let n = 64;
        let lam = lambda_h(n, n, n);
        let dt_crit = RK4_REAL_LIMIT / lam;
        let u0 = mode(n, n, n);
        // The f64 mode rounded to T is what is stepped; a0 is its amplitude.
        let u0_t: Vec<f64> = u0.iter().map(|&v| T::from_f64(v).to_f64()).collect();
        let a0 = max_abs(&u0_t);

        let (u, c) = run::<T>(n, &[(n, n)], 100, 0.95 * dt_crit);
        let g = rk4_growth(&c, lam, 100);
        let dev: Vec<f64> = u.iter().zip(&u0).map(|(a, b)| a - g * b).collect();
        let amp = max_abs(&u) / a0;
        println!(
            "{} inside: amplitude {amp:.4e}, ρ̃^100 {g:.4e}, max|u − ρ̃^100·u0| {:.2e}",
            T::NAME,
            max_abs(&dev)
        );
        assert!(
            max_abs(&dev) <= tol_in * a0,
            "{}: {:e}",
            T::NAME,
            max_abs(&dev)
        );
        assert!(amp < 1e-6, "{}: {amp:e}", T::NAME);

        let (u, c) = run::<T>(n, &[(n, n)], 100, 1.05 * dt_crit);
        let g = rk4_growth(&c, lam, 100);
        let amp = max_abs(&u) / a0;
        println!(
            "{} outside: amplitude {amp:.6e}, ρ̃^100 {g:.6e}, |amp/ρ̃^100 − 1| {:.2e}",
            T::NAME,
            (amp / g - 1.0).abs()
        );
        assert!(amp > 1e6, "{}: {amp:e}", T::NAME);
        assert!(
            (amp / g - 1.0).abs() <= tol_out,
            "{}: {:e}",
            T::NAME,
            (amp / g - 1.0).abs()
        );
    }

    #[test]
    fn stability_limit_is_sharp() {
        stability_pair::<f64>(1e-12, 1e-9);
        stability_pair::<f32>(1e-6, 1e-5);
    }

    #[test]
    fn f32_run_matches_closed_form_within_steps_times_u() {
        for n in [64usize, 128] {
            for modes in [ONE, TWO] {
                let (u, c, steps) = full_run::<f32>(n, modes);
                let dev = closed_form_deviation(n, modes, &u, &c, steps);
                let gate = steps as f64 * 2f64.powi(-24);
                println!(
                    "f32 n={n} modes={} steps={steps}: dev {dev:.3e}, gate steps·u {gate:.3e}",
                    modes.len()
                );
                assert!(
                    dev <= gate,
                    "n={n} modes={}: {dev:e} > {gate:e}",
                    modes.len()
                );
            }
        }
    }

    fn energy_series<T: Real>() -> Vec<f64> {
        let n = 64;
        let c = Rk4Coeffs::<T>::new(T_END / heat_steps(n) as f64);
        let mut u: Vec<T> = superpose(n, TWO, |_, _| 1.0)
            .iter()
            .map(|&v| T::from_f64(v))
            .collect();
        let norm2 = |u: &[T]| u.iter().map(|v| v.to_f64() * v.to_f64()).sum::<f64>();
        let mut r = vec![norm2(&u)];
        for _ in 0..200 {
            u = rk4_device_order(n, &c, &u, 1);
            r.push(norm2(&u));
        }
        r
    }

    #[test]
    fn energy_never_increases_in_the_emulation() {
        assert_eq!(first_energy_violation(&energy_series::<f32>()), None);
        assert_eq!(first_energy_violation(&energy_series::<f64>()), None);
    }

    /// The grids below the default sweep that the size study accepts and the
    /// gate tests cover: every N from 2 (3 steps) to 48 (801 steps).
    const SMALL_STUDY_GRIDS: std::ops::RangeInclusive<usize> = 2..=48;

    #[test]
    fn full_run_gates_hold_on_the_emulation_at_every_small_grid() {
        // The device state equals this emulation bit for bit (H1), so a gate
        // that fails here fails on a correct kernel.
        for n in SMALL_STUDY_GRIDS {
            for modes in [ONE, TWO] {
                let who = format!("n={n} modes={}", modes.len());
                let steps = heat_steps(n);
                let (u, c, _) = full_run::<f64>(n, modes);
                let m = measure(n, modes, &c, steps, &u);
                assert!(m.dev <= h2_gate::<f64>(steps), "f64 {who}: H2 {:e}", m.dev);
                assert!(
                    m.h3 <= h3_gate(&m),
                    "f64 {who}: H3 {:e} > {:e}",
                    m.h3,
                    h3_gate(&m)
                );
                let (u, c, _) = full_run::<f32>(n, modes);
                let u: Vec<f32> = u.iter().map(|&v| v as f32).collect();
                let m = measure(n, modes, &c, steps, &u);
                let gate = h2_gate::<f32>(steps);
                assert!(m.dev <= gate, "f32 {who}: H2 {:e} > {gate:e}", m.dev);
            }
        }
    }

    #[test]
    fn full_run_gates_reject_a_state_one_step_late() {
        // The same grids, M + 1 steps of the same size measured as if they
        // were M: both gates must fail, so widening them for the small grids
        // has not made them vacuous there.
        for n in SMALL_STUDY_GRIDS.chain([64]) {
            for modes in [ONE, TWO] {
                let who = format!("n={n} modes={}", modes.len());
                let steps = heat_steps(n);
                let dt = T_END / steps as f64;
                let (u, c) = run::<f64>(n, modes, steps + 1, dt);
                let m = measure(n, modes, &c, steps, &u);
                assert!(m.dev > h2_gate::<f64>(steps), "f64 {who}: H2 passed");
                assert!(m.h3 > h3_gate(&m), "f64 {who}: H3 passed");
                let (u, c) = run::<f32>(n, modes, steps + 1, dt);
                let u: Vec<f32> = u.iter().map(|&v| v as f32).collect();
                let m = measure(n, modes, &c, steps, &u);
                assert!(m.dev > h2_gate::<f32>(steps), "f32 {who}: H2 passed");
            }
        }
    }

    #[test]
    fn gates_are_the_calibrated_ones_on_the_default_grids() {
        // f32 H2: steps·u for every N with at least 8 steps (N ≥ 4).
        let u32_ = 2f64.powi(-24);
        for n in [4usize, 64, 128, 256, 512] {
            let steps = heat_steps(n);
            assert_eq!(h2_gate::<f32>(steps), steps as f64 * u32_, "n={n}");
            assert_eq!(h2_gate::<f64>(steps), 1e-9, "n={n}");
        }
        assert_eq!(h2_gate::<f32>(heat_steps(2)), 8.0 * u32_);
        assert_eq!(h2_gate::<f32>(heat_steps(3)), 8.0 * u32_);
        // H3: 1e-5 to a relative 1e-4 from N = 64 on.
        for n in [64usize, 128] {
            for modes in [ONE, TWO] {
                let (u, c, steps) = full_run::<f64>(n, modes);
                let m = measure(n, modes, &c, steps, &u);
                assert!(m.temporal <= 1e-9, "n={n}: {:e}", m.temporal);
                assert_eq!(h3_gate(&m), 1e-5 + m.temporal);
            }
        }
    }

    #[test]
    fn a_state_with_a_nan_fails_every_measured_quantity() {
        // What the gates of the rung see when the device state holds a NaN
        // (one element, or all of them): every quantity must be NaN, so that
        // every `x <= gate` is false.
        let n = 8;
        let (u, c, steps) = full_run::<f32>(n, TWO);
        let mut one_nan: Vec<f32> = u.iter().map(|&v| v as f32).collect();
        one_nan[11] = f32::NAN;
        let all_nan = vec![f32::NAN; n * n];
        for state in [one_nan, all_nan] {
            let m = measure(n, TWO, &c, steps, &state);
            assert!(m.dev.is_nan(), "dev {}", m.dev);
            assert!(m.eh.is_nan() && m.emax.is_nan(), "{} {}", m.eh, m.emax);
            assert!(m.h3.is_nan(), "h3 {}", m.h3);
        }
        // The two inside conditions of the stability pair (H7).
        let all_nan = vec![f64::NAN; n * n];
        let scaled = vec![1e-10; n * n];
        assert!(!matches!(max_abs_diff(&all_nan, &scaled), d if d <= 1e-6));
        assert!(!matches!(max_abs(&all_nan), a if a < 1e-6));
    }

    #[test]
    fn first_energy_violation_flags_growth_and_nan() {
        assert_eq!(first_energy_violation(&[3.0, 2.0, 2.0, 1.0]), None);
        assert_eq!(first_energy_violation(&[3.0, 2.0, 2.5]), Some(2));
        assert_eq!(first_energy_violation(&[3.0, f64::NAN]), Some(1));
        assert_eq!(first_energy_violation(&[]), None);
    }

    #[test]
    #[ignore]
    fn f32_rounding_exceeds_the_spatial_error_at_n256() {
        let n = 256;
        let (u, c, steps) = full_run::<f32>(n, ONE);
        let exact = superpose(n, ONE, |p, q| rk4_growth(&c, lambda_h(n, p, q), steps));
        let rounding = grid_errors(n, &u, &exact).0;
        let spatial =
            0.5 * ((-lambda_h(n, 1, 1) * T_END).exp() - (-2.0 * PI * PI * T_END).exp()).abs();
        println!(
            "f32 n=256 steps={steps}: ‖u^M − closed form‖_h {rounding:.4e}, spatial error ‖u_h(T) − u(T)‖_h {spatial:.4e}"
        );
        assert!(rounding > spatial, "{rounding:e} <= {spatial:e}");
    }
}
