//! Named error bounds from spec §6. Every rung checks against one of these.

/// Higham's γ_n = n·u / (1 − n·u), valid for n·u < 1 (ASNA 2nd ed., §3.1).
pub fn gamma(n: usize, unit_roundoff: f64) -> f64 {
    let nu = n as f64 * unit_roundoff;
    assert!(nu < 1.0, "gamma_n undefined: n*u = {nu} >= 1");
    nu / (1.0 - nu)
}

/// The saxpy bound. Inputs are rounded from f64 to T before upload:
/// α_T = α(1+δ0), x_T = x(1+δ1), y_T = y(1+δ2); the device fma gives
/// r = (α_T x_T + y_T)(1+δ3); the f64 reference rounded to T is
/// expected = (αx + y)(1+δ4), all |δ| ≤ u. δ4 covers both the reference's
/// f64 fma rounding and its conversion to T: for T = f64 the conversion is
/// exact so δ4 is just the fma rounding (≤ 2^-53 = u); for T = f32 the extra
/// 2^-53 relative term from that conversion is below the second-order slack
/// already absorbed by (1+4u). Expanding to first order, |r − expected| ≤
/// |αx|·4u (α, x, fma, reference all touch this term) + |y|·3u (y, fma,
/// reference), loosened to 4u on both terms for a single readable
/// coefficient; the (1+4u) factor absorbs the second-order terms.
pub fn saxpy_allowed(unit_roundoff: f64, alpha: f64, x_i: f64, y_i: f64) -> f64 {
    let u = unit_roundoff;
    4.0 * u * ((alpha * x_i).abs() + y_i.abs()) * (1.0 + 4.0 * u)
}

#[derive(Debug, Clone, PartialEq)]
pub struct Violation {
    pub index: usize,
    pub got: f64,
    pub expected: f64,
    pub allowed: f64,
}

impl core::fmt::Display for Violation {
    fn fmt(&self, f: &mut core::fmt::Formatter<'_>) -> core::fmt::Result {
        write!(
            f,
            "index {}: got {:e}, expected {:e}, |diff| {:e} > allowed {:e}",
            self.index,
            self.got,
            self.expected,
            (self.got - self.expected).abs(),
            self.allowed
        )
    }
}

/// Checks `|got[i] − expected[i]| ≤ allowed(i)` for every i. Returns the max
/// observed absolute difference, or the first violation.
pub fn check_elementwise(
    got: &[f64],
    expected: &[f64],
    allowed: impl Fn(usize) -> f64,
) -> Result<f64, Violation> {
    assert_eq!(got.len(), expected.len(), "length mismatch");
    let mut max_diff = 0.0f64;
    for (i, (&g, &e)) in got.iter().zip(expected).enumerate() {
        let diff = (g - e).abs();
        let a = allowed(i);
        if diff.is_nan() || a.is_nan() || diff > a {
            return Err(Violation {
                index: i,
                got: g,
                expected: e,
                allowed: a,
            });
        }
        max_diff = max_diff.max(diff);
    }
    Ok(max_diff)
}

/// Elements each thread folds in the reduce rung (rung-2 spec §5.3).
pub const DOT_RUN: usize = 8;
/// Threads per block in the reduce rung.
pub const DOT_BLOCK: usize = 256;

/// Blocks launched by `dot_partials`: ⌈n / (block·run)⌉.
pub fn dot_blocks(n: usize, run: usize, block: usize) -> usize {
    n.div_ceil(block * run)
}

/// Longest chain of roundings on the two-stage dot (rung-2 spec §6): the
/// per-thread run fold (`run` adds, each a single-rounding fma), the 5-level
/// warp tree, the 3-level warp-0 tree, then `sum_partials`' strided fold of
/// ⌈B/block⌉ adds followed by the same two trees.
pub fn dot_depth(n: usize, run: usize, block: usize) -> usize {
    let b = dot_blocks(n, run, block);
    run + 5 + 3 + b.div_ceil(block) + 5 + 3
}

/// `dot_atomic`: B lane-0 atomic adds into one location form a sequential
/// chain, so the path is run + 5 + 3 + B (rung-2 spec §12.3).
pub fn dot_atomic_depth(n: usize, run: usize, block: usize) -> usize {
    run + 5 + 3 + dot_blocks(n, run, block)
}

/// The dot check: `|s_gpu − s_ref| ≤ (γ_depth(u_T) + γ_{⌈log₂ n⌉ + r}(u₆₄)) · Σ|x_i y_i|`
/// with r = 1 when the reference rounds its products (one more rounding level). The reference ([`crate::refs::dot_ref`])
/// forms products in f64 — exact for f32 inputs, one rounding for f64 — and
/// sums them pairwise, hence the ⌈log₂ n⌉ term [Higham §4.2].
pub fn dot_allowed(
    unit_roundoff_t: f64,
    depth: usize,
    n: usize,
    products_round_in_ref: bool,
    sum_abs_products: f64,
) -> f64 {
    let u64_ = 2f64.powi(-53);
    let log2n = n.next_power_of_two().trailing_zeros() as usize;
    // When the reference's products round too, (1+u)(1+γ_k) − 1 ≤ γ_{k+1}
    // (Higham, Lemma 3.3), so the product rounding is one more level of depth.
    let ref_depth = log2n.max(1) + usize::from(products_round_in_ref);
    let ref_term = gamma(ref_depth, u64_);
    (gamma(depth, unit_roundoff_t) + ref_term) * sum_abs_products
}

/// The per-row matrix-vector bound of spec §6 for a row with `terms`
/// products that are not exactly zero and scale `sum_abs = Σ_j |a_kj x_j|`:
/// `|y_gpu[k] − y_ref[k]| ≤ (γ_terms(u_T) + γ_terms(u₆₄)) · sum_abs`.
///
/// Device term. A value on the warp-per-row kernels' summation path is
/// rounded once per fma in its lane's fold (k_l of them for a lane holding
/// k_l terms) and once per tree add whose partner is nonzero; adding an exact
/// zero is exact, and a lane with no terms holds an exact zero. With L lanes
/// nonzero, at most L − 1 tree adds on a path have a nonzero partner, so no
/// term sees more than k_l + L − 1 ≤ terms roundings, and the error is at
/// most γ_terms(u_T) · sum_abs [Higham §3.1: the inner-product bound γ_n
/// holds for every order of evaluation]. The same argument covers a dense
/// row whose stored zeros multiply to exact zeros.
///
/// Reference term. [`crate::refs::gemv_ref`] / [`crate::refs::spmv_ref`] sum
/// rounded f64 products sequentially: γ_terms(u₆₄) · sum_abs.
pub fn row_allowed(unit_roundoff_t: f64, terms: usize, sum_abs: f64) -> f64 {
    if terms == 0 {
        return 0.0;
    }
    let u64_ = 2f64.powi(-53);
    (gamma(terms, unit_roundoff_t) + gamma(terms, u64_)) * sum_abs
}

/// Bound between two device results for the same row (spec §6, "gemv vs
/// spmv"): each is within γ_terms(u_T) · sum_abs of the exact product of the
/// T-rounded inputs, so they are within twice that of each other.
pub fn row_pair_allowed(unit_roundoff_t: f64, terms: usize, sum_abs: f64) -> f64 {
    if terms == 0 {
        return 0.0;
    }
    2.0 * gamma(terms, unit_roundoff_t) * sum_abs
}

/// Applies a per-row bound to a whole vector: returns the maximum over rows
/// of `|got[k] − expected[k]| / scale[k]` (rows with zero scale must match
/// exactly and contribute 0), or the first row that exceeds `allowed(k)`.
pub fn check_rows(
    got: &[f64],
    expected: &[f64],
    scale: &[f64],
    allowed: impl Fn(usize) -> f64,
) -> Result<f64, Violation> {
    assert_eq!(got.len(), scale.len(), "length mismatch");
    check_elementwise(got, expected, &allowed)?;
    let mut max_rel = 0.0f64;
    for k in 0..got.len() {
        if scale[k] > 0.0 {
            max_rel = max_rel.max((got[k] - expected[k]).abs() / scale[k]);
        }
    }
    Ok(max_rel)
}

/// Least-squares slope of ln y against ln x: the observed order p of
/// y ≈ C·x^p over the points given.
pub fn loglog_slope(x: &[f64], y: &[f64]) -> f64 {
    assert_eq!(x.len(), y.len(), "length mismatch");
    let n = x.len() as f64;
    let (lx, ly): (Vec<f64>, Vec<f64>) = x.iter().zip(y).map(|(a, b)| (a.ln(), b.ln())).unzip();
    let (mx, my) = (lx.iter().sum::<f64>() / n, ly.iter().sum::<f64>() / n);
    let sxy: f64 = lx.iter().zip(&ly).map(|(a, b)| (a - mx) * (b - my)).sum();
    let sxx: f64 = lx.iter().map(|a| (a - mx) * (a - mx)).sum();
    sxy / sxx
}

/// `(‖got − want‖_h, ‖got − want‖_∞)` on an `n_grid` × `n_grid` grid, with
/// ‖v‖_h = h·‖v‖₂ and h = 1/(n_grid + 1) (spec §6), in f64. Both are NaN if any
/// difference is NaN.
pub fn grid_errors(n_grid: usize, got: &[f64], want: &[f64]) -> (f64, f64) {
    assert_eq!(got.len(), want.len(), "length mismatch");
    let h = 1.0 / (n_grid + 1) as f64;
    let (mut s2, mut smax) = (0.0f64, 0.0f64);
    for (g, w) in got.iter().zip(want) {
        let d = (g - w).abs();
        s2 += d * d;
        smax = nan_max(smax, d);
    }
    (h * s2.sqrt(), smax)
}

/// The larger of `m` and `x`, NaN if either is NaN. `f64::max` returns its
/// other operand when one is NaN, so a fold built on it drops every NaN
/// element and reports 0 for an all-NaN vector; a gate `max <= tol` on such a
/// fold passes on a state that is not a number. Every maximum or minimum a
/// gate reads is folded with this function or [`nan_min`].
pub fn nan_max(m: f64, x: f64) -> f64 {
    if m.is_nan() || x.is_nan() {
        f64::NAN
    } else {
        m.max(x)
    }
}

/// The smaller of `m` and `x`, NaN if either is NaN.
pub fn nan_min(m: f64, x: f64) -> f64 {
    if m.is_nan() || x.is_nan() {
        f64::NAN
    } else {
        m.min(x)
    }
}

/// (min_k v_k, max_k v_k), both NaN if any element is NaN; (+∞, −∞) for an
/// empty slice.
pub fn min_max(v: &[f64]) -> (f64, f64) {
    v.iter()
        .fold((f64::INFINITY, f64::NEG_INFINITY), |(lo, hi), &x| {
            (nan_min(lo, x), nan_max(hi, x))
        })
}

/// max_k |v_k|, NaN if any element is NaN; 0 for an empty slice.
pub fn max_abs(v: &[f64]) -> f64 {
    v.iter().fold(0.0f64, |m, x| nan_max(m, x.abs()))
}

/// max_k |a_k − b_k| over the common length, NaN if any difference is NaN;
/// 0 for an empty slice.
pub fn max_abs_diff(a: &[f64], b: &[f64]) -> f64 {
    a.iter()
        .zip(b)
        .fold(0.0f64, |m, (x, y)| nan_max(m, (x - y).abs()))
}

#[cfg(test)]
mod tests {

    #[test]
    fn dot_depth_matches_spec_table() {
        for (n, d) in [(1usize << 20, 26usize), (1 << 22, 32), (1 << 24, 56)] {
            assert_eq!(dot_depth(n, DOT_RUN, DOT_BLOCK), d, "n={n}");
        }
    }

    #[test]
    fn dot_atomic_depth_is_run_plus_8_plus_blocks() {
        assert_eq!(dot_atomic_depth(1 << 24, 8, 256), 8 + 8 + 8192);
    }

    #[test]
    fn dot_allowed_is_gamma_depth_plus_reference_terms() {
        let u = 2f64.powi(-24);
        let u64_ = 2f64.powi(-53);
        let n = 1 << 20;
        let s = 3.0;
        let want = (gamma(26, u) + gamma(20, u64_)) * s;
        assert!((dot_allowed(u, 26, n, false, s) - want).abs() <= 1e-18 * s);
        // Products round too: (1+u)(1+γ_20) − 1 ≤ γ_21 (Higham, Lemma 3.3).
        let want64 = (gamma(26, u64_) + gamma(21, u64_)) * s;
        assert!((dot_allowed(u64_, 26, n, true, s) - want64).abs() <= 1e-30 * s);
    }
    use super::*;

    #[test]
    fn gamma_small_n_is_close_to_n_u() {
        let u = 2f64.powi(-53);
        let g = gamma(10, u);
        assert!((g - 10.0 * u).abs() < 2e-30);
        assert!(g > 10.0 * u);
    }

    #[test]
    #[should_panic]
    fn gamma_rejects_n_u_ge_one() {
        gamma(1 << 25, 2f64.powi(-24));
    }

    #[test]
    fn check_elementwise_passes_within_bound_and_reports_max() {
        let got = [1.0, 2.0 + 1e-12, 3.0];
        let exp = [1.0, 2.0, 3.0];
        let max = check_elementwise(&got, &exp, |_| 1e-9).unwrap();
        assert!((max - 1e-12).abs() < 1e-15);
    }

    #[test]
    fn check_elementwise_reports_first_violation() {
        let got = [1.0, 2.5, 4.0];
        let exp = [1.0, 2.0, 3.0];
        let v = check_elementwise(&got, &exp, |_| 0.1).unwrap_err();
        assert_eq!(v.index, 1);
        assert_eq!(v.got, 2.5);
    }

    #[test]
    fn check_elementwise_treats_nan_as_violation() {
        let v = check_elementwise(&[f64::NAN], &[0.0], |_| 1.0).unwrap_err();
        assert_eq!(v.index, 0);
        assert!(check_elementwise(&[0.0], &[0.0], |_| f64::NAN).is_err());
    }

    #[test]
    fn saxpy_allowed_is_four_u_times_term_magnitudes() {
        let u = 2f64.powi(-24);
        let got = saxpy_allowed(u, 2.0, -3.0, 4.0); // |αx| + |y| = 10
        let want = 40.0 * u * (1.0 + 4.0 * u);
        assert!((got - want).abs() <= 1e-30);
    }

    #[test]
    fn row_allowed_on_a_3x3_case() {
        // Row [2, -1, 0] · x = [1, 3, 5]: two nonzero products, Σ|a x| = 5.
        let u = 2f64.powi(-24);
        let u64_ = 2f64.powi(-53);
        let want = (2.0 * u / (1.0 - 2.0 * u) + 2.0 * u64_ / (1.0 - 2.0 * u64_)) * 5.0;
        assert!((row_allowed(u, 2, 5.0) - want).abs() <= 1e-22);
        assert_eq!(row_allowed(u, 0, 0.0), 0.0);
        assert_eq!(row_pair_allowed(u, 2, 5.0), 2.0 * gamma(2, u) * 5.0);
    }

    #[test]
    fn check_rows_reports_max_relative_and_first_violation() {
        let got = [1.0, 2.0 + 1e-9, 0.0];
        let exp = [1.0, 2.0, 0.0];
        let scale = [1.0, 4.0, 0.0];
        let rel = check_rows(&got, &exp, &scale, |k| 1e-8 * scale[k]).unwrap();
        assert!((rel - 2.5e-10).abs() < 1e-15);
        let v = check_rows(&got, &exp, &scale, |k| 1e-10 * scale[k]).unwrap_err();
        assert_eq!(v.index, 1);
        // A zero-scale row must match exactly.
        assert!(check_rows(&[1e-30], &[0.0], &[0.0], |_| 0.0).is_err());
    }

    #[test]
    fn loglog_slope_recovers_a_power_law() {
        let x = [0.1f64, 0.2, 0.4, 0.8];
        let y: Vec<f64> = x.iter().map(|v| 3.0 * v.powf(2.5)).collect();
        assert!((loglog_slope(&x, &y) - 2.5).abs() <= 1e-12);
    }

    #[test]
    fn grid_errors_on_a_known_vector() {
        // n_grid = 1: h = 1/2, one point, difference 2.
        assert_eq!(grid_errors(1, &[3.0], &[1.0]), (1.0, 2.0));
        // n_grid = 3: h = 1/4; differences 3 and 4 on two of nine points.
        let mut got = [0.0f64; 9];
        got[2] = 3.0;
        got[7] = -4.0;
        assert_eq!(grid_errors(3, &got, &[0.0; 9]), (1.25, 4.0));
    }

    #[test]
    fn max_folds_return_nan_when_any_element_is_nan() {
        // `f64::max` returns its other operand when one is NaN, so a fold
        // built on it reports 0 for an all-NaN vector.
        assert!(max_abs(&[f64::NAN]).is_nan());
        assert!(max_abs(&[1.0, f64::NAN, 2.0]).is_nan());
        assert!(max_abs(&[f64::NAN, 1.0]).is_nan());
        assert!(max_abs_diff(&[f64::NAN, f64::NAN], &[0.0, 0.0]).is_nan());
        assert!(max_abs_diff(&[1.0, 2.0], &[1.0, f64::NAN]).is_nan());
        assert!(nan_max(f64::NAN, 1.0).is_nan() && nan_max(1.0, f64::NAN).is_nan());
        assert!(nan_min(f64::NAN, 1.0).is_nan() && nan_min(1.0, f64::NAN).is_nan());
        let (lo, hi) = min_max(&[0.9, f64::NAN, 1.1]);
        assert!(lo.is_nan() && hi.is_nan());
        // Finite and infinite data: the usual values.
        assert_eq!(max_abs(&[1.0, -3.0, 2.0]), 3.0);
        assert_eq!(max_abs(&[]), 0.0);
        assert_eq!(max_abs(&[1.0, f64::NEG_INFINITY]), f64::INFINITY);
        assert_eq!(max_abs_diff(&[1.0, 5.0], &[2.0, 2.0]), 3.0);
        assert_eq!((nan_max(1.0, 2.0), nan_min(1.0, 2.0)), (2.0, 1.0));
        assert_eq!(min_max(&[0.9, 1.2, 1.1]), (0.9, 1.2));
        assert_eq!(min_max(&[]), (f64::INFINITY, f64::NEG_INFINITY));
    }

    #[test]
    fn grid_errors_are_nan_when_any_difference_is_nan() {
        let mut got = [0.0f64; 9];
        got[4] = f64::NAN;
        got[7] = 2.0;
        let (eh, emax) = grid_errors(3, &got, &[0.0; 9]);
        assert!(eh.is_nan() && emax.is_nan(), "{eh} {emax}");
    }
}
