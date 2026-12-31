//! The heat study of spec §5.3 and §6: u_t = Δu on the unit square, method of
//! lines du_h/dt = −A_h u_h, classical RK4 (`oxnum::rk4::rk4_step`) to
//! T = 0.1 with steps(N) = ⌈(N+1)²/3⌉, so Δt ≤ 0.3·h².
//!
//! Two initial conditions: φ¹¹ (the manufactured u* of the spec) and
//! φ¹¹ + φ²¹. With a single eigenvector every stage vector is a multiple of
//! u⁰, so the first cannot tell the stencil from a scalar multiplication;
//! the second is not an eigenvector and not symmetric under i ↔ j.
//!
//! What is compared with what:
//! - the device state with the host emulation of the same 15 operations per
//!   step in `T` (`common::heat_ref::rk4_device_order`), bit for bit;
//! - the device state with the exact solution of the fully discrete scheme,
//!   Σ ρ̃_pq^M φ^pq, ρ̃ computed in f64 from the `T`-rounded coefficients;
//! - the error against the PDE solution with the error of the semi-discrete
//!   solution (the spatial error), to within the temporal error of the scheme
//!   (below 10⁻⁵ of the spatial error from N = 13 on, visible on smaller
//!   grids), and its order in h;
//! - the error against the semi-discrete solution and its order in Δt;
//! - ‖u^m‖² along the run, which must not increase, and for u⁰ = φ¹¹ must
//!   shrink by ρ̃² per step;
//! - the stability limit Δt_crit = x*/λ_max, from both sides, on the mode
//!   that goes unstable first.

use cuda_core::DeviceBuffer;
use oxnum::host::{CgBackend, DeviceCsr, Error, Ops, OpsBackend, Scalar, StencilBackend};
use oxnum::rk4::{Rk4Coeffs, Rk4Work, rk4_step};

use common::bounds::{
    DOT_BLOCK, DOT_RUN, dot_depth, gamma, grid_errors, loglog_slope, max_abs, max_abs_diff,
    min_max, nan_max, nan_min,
};
use common::harness::RunContext;
use common::heat_ref::{
    Measured, RK4_REAL_LIMIT, T_END, first_energy_violation, h2_gate, h3_gate, heat_steps, measure,
    pde_solution, rk4_amp_minus_one, rk4_device_order, rk4_growth, semi_discrete, superpose,
};
use common::laplacian::{lambda_h, laplace_csr, mode};
use common::nvcc_backend::{NvccBackend, NvccOp};

/// u⁰ = φ¹¹.
const ONE_MODE: &[(usize, usize)] = &[(1, 1)];
/// u⁰ = φ¹¹ + φ²¹.
const TWO_MODES: &[(usize, usize)] = &[(1, 1), (2, 1)];
/// Grids of the order check that f32 can show (H4b): at most 1409 steps, so
/// the accumulated f32 rounding stays far below the O(h²) error.
const SMALL_GRIDS: [usize; 4] = [8, 16, 32, 64];
/// Step counts of the temporal-order check (H6) on N = 16.
const TIME_STEPS: [usize; 4] = [89, 178, 356, 712];
/// Largest N the full runs are taken on (87 723 steps at N = 512).
pub const STUDY_MAX_GRID: usize = 512;
/// Largest N whose whole run is also emulated on the host for the bitwise
/// check (5547 steps at N = 128).
const FULL_EMULATION_MAX_GRID: usize = 128;

fn e<E: std::fmt::Debug>(what: &'static str) -> impl Fn(E) -> String {
    move |err| format!("{what}: {err:?}")
}

fn lib(what: &'static str) -> impl Fn(Error) -> String {
    move |err| format!("{what}: {err}")
}

fn to_t<T: Scalar>(v: &[f64]) -> Vec<T> {
    v.iter().map(|&x| T::from_f64(x)).collect()
}

fn to_f64<T: Scalar>(v: &[T]) -> Vec<f64> {
    v.iter().map(|x| x.to_f64()).collect()
}

fn sci(v: &[f64]) -> String {
    let s: Vec<String> = v.iter().map(|x| format!("{x:.4e}")).collect();
    s.join(", ")
}

fn modes_name(modes: &[(usize, usize)]) -> &'static str {
    if modes.len() == 1 {
        "u0=phi11"
    } else {
        "u0=phi11+phi21"
    }
}

fn is_f64<T: Scalar>() -> bool {
    T::NAME == "f64"
}

/// A measured gate: `Err(msg)` when it does not hold. Every condition is a
/// comparison that is false for a NaN, and every maximum or minimum a
/// condition reads is folded with the NaN-propagating helpers of
/// `common::bounds` (`f64::max` and `f64::min` drop a NaN operand), so a NaN
/// anywhere in a measured state fails the gate that reads it.
fn gate(ok: bool, msg: impl FnOnce() -> String) -> Result<(), String> {
    if ok { Ok(()) } else { Err(msg()) }
}

/// `Err` naming the first index at which `device` and `emulated` differ in
/// their bits.
fn bitwise<T: Scalar>(what: &str, device: &[T], emulated: &[T]) -> Result<(), String> {
    let bits = |v: &T| v.to_f64().to_bits();
    if device.len() != emulated.len() {
        return Err(format!(
            "{what}: {} elements on the device, {} emulated",
            device.len(),
            emulated.len()
        ));
    }
    let differing = device
        .iter()
        .zip(emulated)
        .filter(|(a, b)| bits(a) != bits(b))
        .count();
    match device
        .iter()
        .zip(emulated)
        .position(|(a, b)| bits(a) != bits(b))
    {
        None => Ok(()),
        Some(k) => Err(format!(
            "{what}: {differing} of {} elements differ bitwise from the host emulation; first at index {k}: device {:#018x}, emulation {:#018x} (bits of the value widened to f64)",
            device.len(),
            bits(&device[k]),
            bits(&emulated[k])
        )),
    }
}

/// One integration: the final state, the state after `snapshot_at` steps if
/// asked for, and ‖u^m‖² for m = 0..=steps if `energy`.
pub struct Run<T> {
    pub u: Vec<T>,
    pub snapshot: Option<Vec<T>>,
    pub r: Vec<f64>,
}

/// Uploads `u0` and takes `steps` RK4 steps on `be`. With `energy`,
/// r[0] = u0·u0 and r[m] = u^m·u^m from `be.dot` (the fixed-order two-stage
/// dot in `T`, as f64), and the run stops with `Err` naming m at the first
/// r[m] that is not finite or not ≤ r[m−1], unless `allow_growth`. Without
/// `energy` the stream is synchronized every 256 steps. `snapshot_at =
/// Some(m)` reads the state back after step m.
pub fn integrate<T: Scalar, B: CgBackend<T>>(
    be: &mut B,
    u0: &[T],
    c: &Rk4Coeffs<T>,
    steps: usize,
    energy: bool,
    allow_growth: bool,
    snapshot_at: Option<usize>,
) -> Result<Run<T>, String> {
    let stream = be.stream().clone();
    let mut u = DeviceBuffer::from_host(&stream, u0).map_err(e("upload u0"))?;
    let mut w = Rk4Work::<T>::new(&stream, u0.len()).map_err(lib("rk4 work"))?;
    let mut r = Vec::new();
    if energy {
        r.push(be.dot(&u, &u).map_err(lib("dot"))?.to_f64());
    }
    let mut snapshot = None;
    for m in 1..=steps {
        rk4_step(be, c, &mut u, &mut w).map_err(lib("rk4_step"))?;
        if energy {
            let rm = be.dot(&u, &u).map_err(lib("dot"))?.to_f64();
            r.push(rm);
            let grew = !rm.is_finite() || first_energy_violation(&r[m - 1..]).is_some();
            if grew && !allow_growth {
                return Err(format!(
                    "step {m} of {steps}: ||u||_2^2 = {rm:e} after {:e}: not finite or increased",
                    r[m - 1]
                ));
            }
        } else if m % 256 == 0 {
            stream.synchronize().map_err(e("synchronize"))?;
        }
        if snapshot_at == Some(m) {
            snapshot = Some(u.to_host_vec(&stream).map_err(e("read snapshot"))?);
        }
    }
    Ok(Run {
        u: u.to_host_vec(&stream).map_err(e("read u"))?,
        snapshot,
        r,
    })
}

/// Prints one full run and applies H2 (both precisions) and H3 (f64).
fn report<T: Scalar>(who: &str, label: &str, steps: usize, m: &Measured) -> Result<(), String> {
    let (h2, h3) = (h2_gate::<T>(steps), h3_gate(m));
    println!(
        "{who} {label}: {steps} steps, h||u^M - u(T)||_2 = {:.4e}, ||u^M - u(T)||_inf = {:.4e}, closed-form deviation {:.3e} (gate {:.3e}), |spatial ratio - 1| = {:.3e}, temporal/spatial error of the scheme tau/sigma = {:.3e}{}",
        m.eh,
        m.emax,
        m.dev,
        h2,
        m.h3,
        m.temporal,
        if is_f64::<T>() {
            format!(" (gate 1e-5 + tau/sigma = {h3:.3e})")
        } else {
            " (reported, not required)".to_string()
        }
    );
    gate(m.dev <= h2, || {
        format!("{who} {label}: closed-form deviation {:e} > {h2:e}", m.dev)
    })?;
    gate(!is_f64::<T>() || m.h3 <= h3, || {
        format!(
            "{who} {label}: the error against the PDE solution is not the spatial error plus the temporal error of the scheme: |ratio - 1| = {:e} > 1e-5 + tau/sigma = {h3:e}",
            m.h3
        )
    })
}

/// The errors one size contributes to the H4 slopes.
pub struct SizeErrors {
    pub n: usize,
    /// (‖·‖_h, ‖·‖_∞) of u^M − u(T) for u⁰ = φ¹¹.
    pub one: (f64, f64),
    /// The same for u⁰ = φ¹¹ + φ²¹.
    pub two: (f64, f64),
}

/// The full runs at one grid size N (2 ≤ N ≤ [`STUDY_MAX_GRID`]): H1, H2,
/// H3, H5 on the oxide stencil, the nvcc run, optionally the run on the CSR
/// operator, and L1. The gates of H2 and H3 (`common::heat_ref::h2_gate`,
/// `h3_gate`) depend on N through the step count and through the temporal
/// error of the scheme, so that they hold on a correct run at every N of that
/// range, not only on the default grids they were first set on.
pub fn size_study<T: Scalar>(
    cx: &RunContext,
    ops: &Ops<'_>,
    n: usize,
    with_csr: bool,
) -> Result<SizeErrors, String> {
    let stream = &cx.stream;
    let steps = heat_steps(n);
    let c = Rk4Coeffs::<T>::new(T_END / steps as f64);
    let mut be = StencilBackend::<T>::new(ops, n).map_err(lib("stencil backend"))?;
    let (side, h_inv2) = be.grid();
    let tag = |modes: &[(usize, usize)]| format!("{} N={n} {}", T::NAME, modes_name(modes));

    // Two modes. H5: the run stops at the first norm that increases.
    let label = tag(TWO_MODES);
    let u0_two = to_t::<T>(&superpose(n, TWO_MODES, |_, _| 1.0));
    let snap_at = steps.min(16);
    let two = integrate(&mut be, &u0_two, &c, steps, true, false, Some(snap_at))
        .map_err(|m| format!("oxide heat {label}: {m}"))?;
    // H1: the device ran the emulated arithmetic.
    let snap = two.snapshot.as_deref().ok_or("snapshot missing")?;
    bitwise(
        &format!("oxide heat {label} after {snap_at} steps"),
        snap,
        &rk4_device_order(n, &c, &u0_two, snap_at),
    )?;
    let full = n <= FULL_EMULATION_MAX_GRID;
    if full {
        bitwise(
            &format!("oxide heat {label} after all {steps} steps"),
            &two.u,
            &rk4_device_order(n, &c, &u0_two, steps),
        )?;
    }
    println!(
        "oxide heat {label}: state bitwise == host emulation after {snap_at} steps{}",
        if full {
            format!(" and after all {steps} steps")
        } else {
            format!(" (the whole run is emulated only for N <= {FULL_EMULATION_MAX_GRID})")
        }
    );
    let m_two = measure(n, TWO_MODES, &c, steps, &two.u);
    report::<T>("oxide heat", &label, steps, &m_two)?;
    let decrease = |r: &[f64]| {
        r.windows(2)
            .map(|w| 1.0 - w[1] / w[0])
            .fold(f64::INFINITY, nan_min)
    };
    println!(
        "oxide heat {label}: ||u^m||_2^2 never increased over {steps} steps, min_m (1 - r_m/r_(m-1)) = {:.4e}",
        decrease(&two.r)
    );

    // One mode: the norm shrinks by ρ̃² at every step.
    let label = tag(ONE_MODE);
    let u0_one = to_t::<T>(&superpose(n, ONE_MODE, |_, _| 1.0));
    let one = integrate(&mut be, &u0_one, &c, steps, true, false, None)
        .map_err(|m| format!("oxide heat {label}: {m}"))?;
    let m_one = measure(n, ONE_MODE, &c, steps, &one.u);
    report::<T>("oxide heat", &label, steps, &m_one)?;
    let rho = 1.0 + rk4_amp_minus_one(&c, lambda_h(n, 1, 1));
    let ratio_dev = one
        .r
        .windows(2)
        .map(|w| (w[1] / w[0] - rho * rho).abs())
        .fold(0.0f64, nan_max);
    let ratio_gate = 4.0 * gamma(dot_depth(n * n, DOT_RUN, DOT_BLOCK), T::UNIT_ROUNDOFF);
    println!(
        "oxide heat {label}: ||u^m||_2^2 never increased over {steps} steps, min_m (1 - r_m/r_(m-1)) = {:.4e} (1 - rho^2 = {:.4e}), max_m |r_m/r_(m-1) - rho^2| = {ratio_dev:.3e} (gate 4 gamma_d = {ratio_gate:.3e}, d = {})",
        decrease(&one.r),
        1.0 - rho * rho,
        dot_depth(n * n, DOT_RUN, DOT_BLOCK)
    );
    gate(ratio_dev <= ratio_gate, || {
        format!("oxide heat {label}: max_m |r_m/r_(m-1) - rho^2| = {ratio_dev:e} > {ratio_gate:e}")
    })?;
    // Admissibility: the exact discrete solution ρ̃^M·φ¹¹ is positive at every
    // grid point; the computed state must be too, with a margin, also at the
    // corners where φ¹¹ = sin²(πh) is smallest.
    let growth = rk4_growth(&c, lambda_h(n, 1, 1), steps);
    let phi = mode(n, 1, 1);
    let ratios: Vec<f64> = one
        .u
        .iter()
        .zip(&phi)
        .map(|(u, p)| u.to_f64() / (growth * p))
        .collect();
    let (lo, hi) = min_max(&ratios);
    println!(
        "oxide heat {label}: pointwise u^M_k / (rho^M phi11_k) in [{lo:.9}, {hi:.9}] over all {} points",
        n * n
    );
    gate(lo > 0.5 && hi < 1.5, || {
        format!(
            "oxide heat {label}: the state left the range of the exact discrete solution: u^M_k / (rho^M phi11_k) in [{lo:e}, {hi:e}]"
        )
    })?;

    // The same one-mode run on the nvcc twins.
    let mut nv = NvccBackend::new(&cx.nv, stream, NvccOp::Stencil { n: side, h_inv2 })?;
    let one_nv = integrate(&mut nv, &u0_one, &c, steps, false, false, None)
        .map_err(|m| format!("nvcc heat {label}: {m}"))?;
    report::<T>(
        "nvcc heat",
        &label,
        steps,
        &measure(n, ONE_MODE, &c, steps, &one_nv.u),
    )?;
    let nv_same = bitwise("nvcc", &one_nv.u, &one.u);
    println!(
        "nvcc heat {label}: final state bitwise {} oxide",
        if nv_same.is_ok() { "==" } else { "!=" }
    );
    // Measured equal at every size, in both precisions and both indexing
    // modes, before it was required.
    nv_same.map_err(|m| format!("nvcc heat {label} against the oxide final state: {m}"))?;

    // The same run with the stored matrix as the operator. Not bitwise the
    // stencil run: `spmv_csr` rounds each product first (kernel check K2).
    if with_csr {
        let a = DeviceCsr::<T>::upload(stream, &laplace_csr(n)).map_err(lib("upload A_h"))?;
        let mut csr = OpsBackend::new(ops, &a).map_err(lib("CSR backend"))?;
        let one_csr = integrate(&mut csr, &u0_one, &c, steps, false, false, None)
            .map_err(|m| format!("oxide-csr heat {label}: {m}"))?;
        report::<T>(
            "oxide-csr heat",
            &label,
            steps,
            &measure(n, ONE_MODE, &c, steps, &one_csr.u),
        )?;
        println!(
            "oxide-csr heat {label}: max_k |u_csr - u_stencil| = {:.3e}",
            max_abs_diff(&to_f64(&one_csr.u), &to_f64(&one.u))
        );
    }

    // L1: a scratch of the wrong length is refused before any launch.
    let mut u = DeviceBuffer::from_host(stream, &u0_one).map_err(e("upload u0"))?;
    let mut short = Rk4Work::<T>::new(stream, n * n - 1).map_err(lib("short rk4 work"))?;
    let res = rk4_step(&mut be, &c, &mut u, &mut short);
    if !matches!(res, Err(Error::LengthMismatch { .. })) {
        return Err(format!(
            "{} N={n}: rk4_step with a scratch of {} elements was not refused: {res:?}",
            T::NAME,
            n * n - 1
        ));
    }

    Ok(SizeErrors {
        n,
        one: (m_one.eh, m_one.emax),
        two: (m_two.eh, m_two.emax),
    })
}

/// H4, after the default sweep: least-squares slopes of ln‖u^M − u(T)‖
/// against ln h over the grids run, both initial conditions, both norms.
/// Required ≥ 1.9 in f64. In f32 the rounding accumulated over 22 017 and
/// 87 723 steps exceeds the O(h²) error from N = 256, so those slopes measure
/// rounding and are printed only; the f32 order is asserted by H4b.
pub fn default_slopes<T: Scalar>(errors: &[SizeErrors]) -> Result<(), String> {
    let hs: Vec<f64> = errors.iter().map(|s| 1.0 / (s.n + 1) as f64).collect();
    let grids: Vec<usize> = errors.iter().map(|s| s.n).collect();
    for (name, pick) in [
        (
            modes_name(ONE_MODE),
            (|s: &SizeErrors| s.one) as fn(&SizeErrors) -> (f64, f64),
        ),
        (modes_name(TWO_MODES), |s: &SizeErrors| s.two),
    ] {
        let eh: Vec<f64> = errors.iter().map(|s| pick(s).0).collect();
        let emax: Vec<f64> = errors.iter().map(|s| pick(s).1).collect();
        let (sh, smax) = (loglog_slope(&hs, &eh), loglog_slope(&hs, &emax));
        println!(
            "{} {name}: least-squares slope of ln(error) against ln(h) over N = {grids:?}: {sh:.4} (h-weighted 2-norm), {smax:.4} (max norm){}",
            T::NAME,
            if is_f64::<T>() {
                ""
            } else {
                " reported, not required (f32 rounding exceeds the O(h^2) error from N = 256)"
            }
        );
        gate(!is_f64::<T>() || (sh >= 1.9 && smax >= 1.9), || {
            format!(
                "{} {name}: heat convergence slopes {sh:.4}, {smax:.4}: both must be >= 1.9",
                T::NAME
            )
        })?;
    }
    Ok(())
}

/// The checks that do not depend on `--sizes`: H4b, H6 and the stability
/// pair H7. Run once per precision on every invocation.
pub fn fixed_checks<T: Scalar>(ops: &Ops<'_>) -> Result<(), String> {
    small_grid_order::<T>(ops)?;
    temporal_order::<T>(ops)?;
    stability_pair::<T>(ops)
}

/// H4b: second order in space on N ∈ {8, 16, 32, 64}, both precisions. Each
/// final state must also equal the host emulation bit for bit.
fn small_grid_order<T: Scalar>(ops: &Ops<'_>) -> Result<(), String> {
    let hs: Vec<f64> = SMALL_GRIDS.iter().map(|&n| 1.0 / (n + 1) as f64).collect();
    for modes in [ONE_MODE, TWO_MODES] {
        let (mut eh, mut emax) = (Vec::new(), Vec::new());
        for n in SMALL_GRIDS {
            let steps = heat_steps(n);
            let c = Rk4Coeffs::<T>::new(T_END / steps as f64);
            let u0 = to_t::<T>(&superpose(n, modes, |_, _| 1.0));
            let mut be = StencilBackend::<T>::new(ops, n).map_err(lib("stencil backend"))?;
            let label = format!("{} N={n} {}", T::NAME, modes_name(modes));
            let run = integrate(&mut be, &u0, &c, steps, false, false, None)
                .map_err(|m| format!("oxide heat {label}: {m}"))?;
            bitwise(
                &format!("oxide heat {label} after all {steps} steps"),
                &run.u,
                &rk4_device_order(n, &c, &u0, steps),
            )?;
            let (a, b) = grid_errors(n, &to_f64(&run.u), &pde_solution(n, modes));
            eh.push(a);
            emax.push(b);
        }
        let (sh, smax) = (loglog_slope(&hs, &eh), loglog_slope(&hs, &emax));
        println!(
            "{} {} N = {SMALL_GRIDS:?} (final states bitwise == host emulation): h||u^M - u(T)||_2 = {}; ||.||_inf = {}; slopes {sh:.4}, {smax:.4} (required in [1.9, 2.1])",
            T::NAME,
            modes_name(modes),
            sci(&eh),
            sci(&emax)
        );
        gate(
            (1.9..=2.1).contains(&sh) && (1.9..=2.1).contains(&smax),
            || {
                format!(
                    "{} {}: slopes over N = {SMALL_GRIDS:?} are {sh:.4}, {smax:.4}: both must be in [1.9, 2.1]",
                    T::NAME,
                    modes_name(modes)
                )
            },
        )?;
    }
    Ok(())
}

/// H6: fourth order in time on N = 16, u⁰ = φ¹¹ + φ²¹, error against the
/// semi-discrete solution at T. Required in f64; in f32 the error sits at a
/// rounding floor for every Δt and the slopes are printed only.
fn temporal_order<T: Scalar>(ops: &Ops<'_>) -> Result<(), String> {
    let n = 16;
    let semi = semi_discrete(n, TWO_MODES);
    let u0 = to_t::<T>(&superpose(n, TWO_MODES, |_, _| 1.0));
    let mut be = StencilBackend::<T>::new(ops, n).map_err(lib("stencil backend"))?;
    let (mut dts, mut eh, mut emax) = (Vec::new(), Vec::new(), Vec::new());
    for steps in TIME_STEPS {
        let dt = T_END / steps as f64;
        let run = integrate(
            &mut be,
            &u0,
            &Rk4Coeffs::<T>::new(dt),
            steps,
            false,
            false,
            None,
        )
        .map_err(|m| format!("oxide heat {} N={n} {steps} steps: {m}", T::NAME))?;
        let (a, b) = grid_errors(n, &to_f64(&run.u), &semi);
        dts.push(dt);
        eh.push(a);
        emax.push(b);
    }
    let (sh, smax) = (loglog_slope(&dts, &eh), loglog_slope(&dts, &emax));
    println!(
        "{} N={n} {} steps {TIME_STEPS:?}: h||u^M - u_h(T)||_2 = {}; ||.||_inf = {}; slopes against ln(dt) {sh:.4}, {smax:.4}{}",
        T::NAME,
        modes_name(TWO_MODES),
        sci(&eh),
        sci(&emax),
        if is_f64::<T>() {
            " (required in [3.9, 4.1])"
        } else {
            " reported, not required (f32 rounding floor)"
        }
    );
    gate(
        !is_f64::<T>() || ((3.9..=4.1).contains(&sh) && (3.9..=4.1).contains(&smax)),
        || {
            format!(
                "{} N={n}: temporal slopes {sh:.4}, {smax:.4}: both must be in [3.9, 4.1]",
                T::NAME
            )
        },
    )
}

/// H7: the stability limit is sharp. u⁰ = φ^{NN} on N = 64, the mode with the
/// largest eigenvalue, 100 steps at 0.95 and 1.05 times
/// Δt_crit = x*/λ^h_NN. Inside, the state must equal ρ̃¹⁰⁰·u⁰ to a tolerance
/// relative to the *initial* amplitude (the mode itself has decayed below the
/// rounding noise left in slowly decaying modes), every norm of the run must
/// be finite, and the state must equal the host emulation of the same 100
/// steps bit for bit; outside, the amplitude must have grown by ρ̃¹⁰⁰ > 10⁶.
/// The driver's own stop is exercised on the outside step size: without
/// `allow_growth` it must refuse to go on.
fn stability_pair<T: Scalar>(ops: &Ops<'_>) -> Result<(), String> {
    let n = 64;
    let steps = 100;
    let (tol_in, tol_out) = if is_f64::<T>() {
        (1e-12, 1e-9)
    } else {
        (1e-6, 1e-5)
    };
    let lam = lambda_h(n, n, n);
    let dt_crit = RK4_REAL_LIMIT / lam;
    let phi = mode(n, n, n);
    let u0 = to_t::<T>(&phi);
    let a0 = max_abs(&to_f64(&u0));
    let mut be = StencilBackend::<T>::new(ops, n).map_err(lib("stencil backend"))?;
    let label = format!("{} N={n} u0=phi{n},{n}", T::NAME);

    let c = Rk4Coeffs::<T>::new(0.95 * dt_crit);
    let run = integrate(&mut be, &u0, &c, steps, true, true, None)
        .map_err(|m| format!("oxide heat {label} inside: {m}"))?;
    let g = rk4_growth(&c, lam, steps);
    let scaled: Vec<f64> = phi.iter().map(|p| g * p).collect();
    let dev = max_abs_diff(&to_f64(&run.u), &scaled);
    let amp = max_abs(&to_f64(&run.u)) / a0;
    println!(
        "{label} dt = 0.95 dt_crit (dt_crit = {dt_crit:.6e} = {:.6} h^2), {steps} steps: amplitude {amp:.4e}, rho^{steps} = {g:.4e}, max_k |u_k - rho^{steps} u0_k| = {dev:.2e} (gate {tol_in:e} max|u0|)",
        dt_crit * ((n + 1) * (n + 1)) as f64
    );
    gate(dev <= tol_in * a0, || {
        format!(
            "{label} inside the limit: max_k |u_k - rho^{steps} u0_k| = {dev:e} > {tol_in:e} max|u0|"
        )
    })?;
    gate(amp < 1e-6, || {
        format!("{label} inside the limit: amplitude {amp:e} did not fall below 1e-6")
    })?;
    // With `allow_growth` the driver does not stop on a norm that is not a
    // number, so that is required here.
    gate(run.r.iter().all(|r| r.is_finite()), || {
        format!("{label} inside the limit: a norm ||u^m||_2^2 is not finite")
    })?;
    // The tolerance on `dev` is relative to max|u0| and in f32 it is 1500 times
    // rho^100: it cannot tell the decayed state from zero. What pins the state
    // is the host emulation of the same 100 steps.
    bitwise(
        &format!("oxide heat {label} inside the limit after {steps} steps"),
        &run.u,
        &rk4_device_order(n, &c, &u0, steps),
    )?;
    println!("{label} dt = 0.95 dt_crit: state bitwise == host emulation after {steps} steps");

    let c = Rk4Coeffs::<T>::new(1.05 * dt_crit);
    let run = integrate(&mut be, &u0, &c, steps, true, true, None)
        .map_err(|m| format!("oxide heat {label} outside: {m}"))?;
    let g = rk4_growth(&c, lam, steps);
    let amp = max_abs(&to_f64(&run.u)) / a0;
    let mismatch = (amp / g - 1.0).abs();
    let first = first_energy_violation(&run.r);
    println!(
        "{label} dt = 1.05 dt_crit, {steps} steps: amplitude {amp:.6e}, rho^{steps} = {g:.6e}, |amplitude/rho^{steps} - 1| = {mismatch:.2e} (gate {tol_out:e}), first step whose norm increased: {first:?}"
    );
    gate(amp > 1e6, || {
        format!("{label} outside the limit: amplitude {amp:e} did not exceed 1e6")
    })?;
    gate(mismatch <= tol_out, || {
        format!(
            "{label} outside the limit: |amplitude/rho^{steps} - 1| = {mismatch:e} > {tol_out:e}"
        )
    })?;
    gate(first == Some(1), || {
        format!(
            "{label} outside the limit: the norm first increased at step {first:?}, expected Some(1)"
        )
    })?;
    let stopped = integrate(&mut be, &u0, &c, steps, true, false, None);
    match stopped {
        Err(msg) if msg.starts_with("step 1 of") => {
            println!("{label} dt = 1.05 dt_crit, growth not allowed: the driver stops: {msg}");
            Ok(())
        }
        Err(msg) => Err(format!(
            "{label} outside the limit: the driver stopped, but not at step 1: {msg}"
        )),
        Ok(_) => Err(format!(
            "{label} outside the limit: the driver ran {steps} steps of a growing norm without stopping"
        )),
    }
}
