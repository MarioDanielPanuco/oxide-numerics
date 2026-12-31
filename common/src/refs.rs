//! Sequential f64 CPU references. Deliberately naive: a reference is
//! something a reader can verify by inspection.

/// y_out[i] = alpha * x[i] + y[i], computed in f64 with fma.
pub fn saxpy_ref(alpha: f64, x: &[f64], y: &[f64]) -> Vec<f64> {
    assert_eq!(x.len(), y.len());
    x.iter()
        .zip(y)
        .map(|(&xi, &yi)| alpha.mul_add(xi, yi))
        .collect()
}

/// out[i] = x[i].
pub fn copy_ref(x: &[f64]) -> Vec<f64> {
    x.to_vec()
}

/// Σ x_i y_i with products in f64 and a recursive pairwise (halving) sum.
/// For f32-rounded inputs the products are exact in f64 (24 + 24 ≤ 53 bits);
/// the sum's error is bounded by γ_{⌈log₂ n⌉} Σ|x_i y_i| [Higham §4.2].
pub fn dot_ref(x: &[f64], y: &[f64]) -> f64 {
    assert_eq!(x.len(), y.len());
    let p: Vec<f64> = x.iter().zip(y).map(|(&a, &b)| a * b).collect();
    pairwise_sum(&p)
}

fn pairwise_sum(v: &[f64]) -> f64 {
    match v.len() {
        0 => 0.0,
        1 => v[0],
        n => {
            let (a, b) = v.split_at(n / 2);
            pairwise_sum(a) + pairwise_sum(b)
        }
    }
}

/// Σ|x_i y_i| in f64, sequential; the scale every dot bound is relative to.
pub fn sum_abs_products(x: &[f64], y: &[f64]) -> f64 {
    assert_eq!(x.len(), y.len());
    x.iter().zip(y).map(|(&a, &b)| (a * b).abs()).sum()
}

/// Host emulation, in `T` arithmetic, of the device two-stage dot in the
/// exact order `reduce`'s kernels add (rung-2 spec §12.4): thread `t` of block
/// `b` folds elements `(b·block + t)·run ..` with `mul_add` (clipped at `n`);
/// lanes combine by xor masks 16, 8, 4, 2, 1 (every lane holds the warp sum,
/// lane 0's value is used); warp `w`'s sum goes to slot `w`; warp 0 lanes 0..8
/// load the slots and combine by masks 4, 2, 1; lane 0 writes the block
/// partial. `sum_partials` runs one block of `block` threads: thread `t` folds
/// `partials[t], partials[t + block], …` with plain adds in index order, then
/// the same two trees.
pub fn dot_device_order<T: oxnum_real::Real>(x: &[T], y: &[T], run: usize, block: usize) -> T {
    assert_eq!(x.len(), y.len());
    let n = x.len();
    let nblocks = n.div_ceil(block * run);
    let partials: Vec<T> = (0..nblocks)
        .map(|b| {
            let thread_sums: Vec<T> = (0..block)
                .map(|t| {
                    let base = (b * block + t) * run;
                    let end = (base + run).min(n);
                    let mut acc = T::ZERO;
                    for k in base..end {
                        acc = x[k].mul_add(y[k], acc);
                    }
                    acc
                })
                .collect();
            block_tree(&thread_sums)
        })
        .collect();
    let thread_sums: Vec<T> = (0..block)
        .map(|t| {
            let mut acc = T::ZERO;
            let mut i = t;
            while i < partials.len() {
                acc = acc + partials[i];
                i += block;
            }
            acc
        })
        .collect();
    block_tree(&thread_sums)
}

/// Emulated in-block reduction of `block` per-thread values: xor-shuffle tree
/// within each warp of 32, warp sums to shared slots, warp 0 reduces the
/// slots with a 3-level tree. Returns lane 0 of warp 0.
fn block_tree<T: oxnum_real::Real>(vals: &[T]) -> T {
    let warps = vals.len() / 32;
    let mut slots: Vec<T> = (0..warps)
        .map(|w| warp_tree(&vals[w * 32..w * 32 + 32]))
        .collect();
    // Warp 0: lanes < warps load a slot, the rest hold zero; tree over 8 lanes.
    slots.resize(8, T::ZERO);
    let mut lanes = slots;
    for mask in [4usize, 2, 1] {
        let prev = lanes.clone();
        for (l, v) in lanes.iter_mut().enumerate() {
            *v = prev[l] + prev[l ^ mask];
        }
    }
    lanes[0]
}

fn warp_tree<T: oxnum_real::Real>(lane_vals: &[T]) -> T {
    let mut lanes = lane_vals.to_vec();
    for mask in [16usize, 8, 4, 2, 1] {
        let prev = lanes.clone();
        for (l, v) in lanes.iter_mut().enumerate() {
            *v = prev[l] + prev[l ^ mask];
        }
    }
    lanes[0]
}

/// y = A x for row-major dense `a` (m × n), sequential f64, columns in index
/// order: `acc += a[k][j] * x[j]`. Returns `(y, s)` with
/// `s[k] = Σ_j |a_kj x_j|`, the scale the per-row bound is relative to.
pub fn gemv_ref(m: usize, n: usize, a: &[f64], x: &[f64]) -> (Vec<f64>, Vec<f64>) {
    assert_eq!(a.len(), m * n);
    assert_eq!(x.len(), n);
    let mut y = Vec::with_capacity(m);
    let mut s = Vec::with_capacity(m);
    for row in a.chunks_exact(n.max(1)).take(m) {
        let (mut acc, mut abs) = (0.0f64, 0.0f64);
        for (&av, &xv) in row.iter().zip(x) {
            acc += av * xv;
            abs += (av * xv).abs();
        }
        y.push(acc);
        s.push(abs);
    }
    (y, s)
}

/// y = A x for CSR `a`, sequential f64, entries in storage order. Returns
/// `(y, s)` as [`gemv_ref`] does.
pub fn spmv_ref(a: &crate::laplacian::Csr, x: &[f64]) -> (Vec<f64>, Vec<f64>) {
    assert_eq!(x.len(), a.n_cols);
    let mut y = Vec::with_capacity(a.n_rows);
    let mut s = Vec::with_capacity(a.n_rows);
    for k in 0..a.n_rows {
        let (mut acc, mut abs) = (0.0f64, 0.0f64);
        for (c, v) in a.row(k) {
            acc += v * x[c];
            abs += (v * x[c]).abs();
        }
        y.push(acc);
        s.push(abs);
    }
    (y, s)
}

/// Host emulation, in `T` arithmetic, of one warp-per-row product in the
/// order the gemv and spmv kernels add: lane `l` folds terms `l, l + 32, …`
/// with `acc = a.mul_add(x, acc)` from zero, then the lanes combine by xor
/// masks 16, 8, 4, 2, 1 and lane 0's value is the row result. `a(t)` and
/// `x(t)` give the two factors of term `t` of `len`.
pub fn warp_row_device_order<T: oxnum_real::Real>(
    len: usize,
    a: impl Fn(usize) -> T,
    x: impl Fn(usize) -> T,
) -> T {
    let mut lanes = [T::ZERO; 32];
    for (l, acc) in lanes.iter_mut().enumerate() {
        let mut t = l;
        while t < len {
            *acc = a(t).mul_add(x(t), *acc);
            t += 32;
        }
    }
    warp_tree(&lanes)
}

/// [`warp_row_device_order`] over every row of a row-major dense matrix.
pub fn gemv_device_order<T: oxnum_real::Real>(m: usize, n: usize, a: &[T], x: &[T]) -> Vec<T> {
    assert_eq!(a.len(), m * n);
    assert_eq!(x.len(), n);
    (0..m)
        .map(|k| warp_row_device_order(n, |j| a[k * n + j], |j| x[j]))
        .collect()
}

/// [`warp_row_device_order`] over every row of a CSR matrix whose values are
/// already rounded to `T`.
pub fn spmv_device_order<T: oxnum_real::Real>(
    row_ptr: &[u32],
    col_idx: &[u32],
    vals: &[T],
    x: &[T],
) -> Vec<T> {
    row_ptr
        .windows(2)
        .map(|w| {
            let (s, e) = (w[0] as usize, w[1] as usize);
            warp_row_device_order(e - s, |t| vals[s + t], |t| x[col_idx[s + t] as usize])
        })
        .collect()
}

/// A_h u for the five-point Laplacian of spec §5.1 on an n × n grid, without
/// the matrix: sequential f64, the products −h⁻²·u[k−n], −h⁻²·u[k−1],
/// 4h⁻²·u[k], −h⁻²·u[k+1], −h⁻²·u[k+n] accumulated in that order, a neighbour
/// outside the grid skipped. Bit for bit `spmv_ref(&laplace_csr(n), u)`.
/// Returns `(y, s)` with `s[k] = Σ_j |a_kj u_j|`.
pub fn laplace5_ref(n: usize, u: &[f64]) -> (Vec<f64>, Vec<f64>) {
    assert_eq!(u.len(), n * n);
    let h_inv2 = ((n + 1) * (n + 1)) as f64;
    let mut y = Vec::with_capacity(n * n);
    let mut s = Vec::with_capacity(n * n);
    for i in 0..n {
        for j in 0..n {
            let k = i * n + j;
            let (mut acc, mut abs) = (0.0f64, 0.0f64);
            let mut add = |p: f64| {
                acc += p;
                abs += p.abs();
            };
            if i > 0 {
                add(-h_inv2 * u[k - n]);
            }
            if j > 0 {
                add(-h_inv2 * u[k - 1]);
            }
            add(4.0 * h_inv2 * u[k]);
            if j + 1 < n {
                add(-h_inv2 * u[k + 1]);
            }
            if i + 1 < n {
                add(-h_inv2 * u[k + n]);
            }
            y.push(acc);
            s.push(abs);
        }
    }
    (y, s)
}

/// Host emulation, in `T` arithmetic, of the `laplace5` kernels: with
/// c = u[k], w = u[k−1], e = u[k+1], s = u[k−n], nn = u[k+n] (a neighbour
/// outside the grid is `T::ZERO`),
/// `out[k] = h_inv2 · ((((4·c − w) − e) − s) − nn)`.
pub fn laplace5_device_order<T: oxnum_real::Real>(n: usize, h_inv2: T, u: &[T]) -> Vec<T> {
    assert_eq!(u.len(), n * n);
    let four = T::from_f64(4.0);
    let mut out = Vec::with_capacity(n * n);
    for i in 0..n {
        for j in 0..n {
            let k = i * n + j;
            let c = u[k];
            let w = if j > 0 { u[k - 1] } else { T::ZERO };
            let e = if j + 1 < n { u[k + 1] } else { T::ZERO };
            let s = if i > 0 { u[k - n] } else { T::ZERO };
            let nn = if i + 1 < n { u[k + n] } else { T::ZERO };
            out.push(h_inv2 * ((((four * c - w) - e) - s) - nn));
        }
    }
    out
}

/// Structural number of terms of row k of A_h on an n × n grid: 5 minus the
/// number of grid edges point k lies on (3 in a corner for n ≥ 2, 1 for
/// n = 1, where the single point lies on all four).
pub fn laplace5_terms(n: usize, k: usize) -> usize {
    let (i, j) = (k / n, k % n);
    let on = |t: usize| usize::from(t == 0) + usize::from(t + 1 == n);
    5 - on(i) - on(j)
}

/// The suite's test-vector generator: a 64-bit LCG (multiplier
/// 6364136223846793005, increment 1442695040888963407) whose top 53 bits are
/// mapped to [−1, 1).
pub fn lcg(seed: &mut u64) -> f64 {
    *seed = seed
        .wrapping_mul(6364136223846793005)
        .wrapping_add(1442695040888963407);
    ((*seed >> 11) as f64 / (1u64 << 53) as f64) * 2.0 - 1.0
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn saxpy_ref_matches_hand_computation() {
        let out = saxpy_ref(2.0, &[1.0, 2.0, 3.0], &[10.0, 20.0, 30.0]);
        assert_eq!(out, vec![12.0, 24.0, 36.0]);
    }

    #[test]
    fn saxpy_ref_uses_fma() {
        // Same separating case as Real::mul_add: (1+2^-52)(1-2^-52) - 1 = -2^-104 under fma.
        let a = 1.0f64 + 2f64.powi(-52);
        let out = saxpy_ref(a, &[1.0 - 2f64.powi(-52)], &[-1.0]);
        assert_eq!(out[0], -(2f64.powi(-104)));
    }

    #[test]
    fn copy_ref_is_identity() {
        assert_eq!(copy_ref(&[1.5, -2.0]), vec![1.5, -2.0]);
    }

    #[test]
    fn dot_ref_matches_naive_within_gamma_n() {
        let n = 10_000;
        let mut s = 7u64;
        let x: Vec<f64> = (0..n).map(|_| lcg(&mut s)).collect();
        let y: Vec<f64> = (0..n).map(|_| lcg(&mut s)).collect();
        let naive: f64 = x.iter().zip(&y).map(|(a, b)| a * b).sum();
        let bound = 10.0 * crate::bounds::gamma(n, 2f64.powi(-53)) * sum_abs_products(&x, &y);
        assert!((dot_ref(&x, &y) - naive).abs() <= bound);
    }

    #[test]
    fn dot_ref_products_exact_for_f32_inputs() {
        let v = (1.0f32 + 2f32.powi(-23)) as f64;
        assert_eq!(dot_ref(&[v], &[v]), v * v);
        assert_eq!(dot_ref(&[v, v], &[v, v]), 2.0 * (v * v));
    }

    #[test]
    fn emulator_handles_clipped_tail_and_single_block() {
        use crate::bounds::{DOT_BLOCK, DOT_RUN, dot_allowed, dot_depth};
        for n in [100usize, 1000, 2049] {
            let x: Vec<f64> = (0..n).map(|i| (i % 7) as f64 - 3.0).collect();
            let xf: Vec<f32> = x.iter().map(|&v| v as f32).collect();
            let got = dot_device_order::<f32>(&xf, &xf, DOT_RUN, DOT_BLOCK) as f64;
            let s = sum_abs_products(&x, &x);
            let allowed = dot_allowed(
                2f64.powi(-24),
                dot_depth(n, DOT_RUN, DOT_BLOCK),
                n,
                false,
                s,
            );
            assert!((got - dot_ref(&x, &x)).abs() <= allowed, "n={n}: got {got}");
        }
    }

    /// Adversary for n = 2²⁰ (B = 512 blocks, 2 partials per final thread):
    /// x_0 = 1 and every other value is a power of two chosen so that each
    /// partner on lane 0's summation path sums to exactly 2⁻²⁴. In a xor
    /// butterfly with masks 16, 8, 4, 2, 1, lane 0's partner at step M is the
    /// sum of the lanes whose lowest set bit is M (16/M of them); likewise for
    /// the 3-level slot tree (4/M slots) and the final-stage threads. Partner
    /// group sums are sums of identical powers of two, hence exact; each add on
    /// the path is then 1 + 2⁻²⁴, a round-to-even tie that rounds back to 1 and
    /// loses a full half-ulp, always in the same direction. The path has
    /// 7 + 5 + 3 + 1 + 5 + 3 = 24 such adds against a depth of 26.
    fn adversary_2_20() -> Vec<f32> {
        use crate::bounds::{DOT_BLOCK, DOT_RUN};
        let n = 1usize << 20;
        let (run, block) = (DOT_RUN, DOT_BLOCK);
        let per_block = run * block; // 2048 elements, 11 bits
        let lb = |v: usize| v.trailing_zeros() as i32; // lowest set bit, v >= 1
        (0..n)
            .map(|i| {
                if i == 0 {
                    return 1.0f32;
                }
                let b = i / per_block;
                let t = (i / run) % block;
                let (lane, warp) = (t % 32, t / 32);
                let e: i32 = if b == 0 && t == 0 {
                    // Thread 0's own run: each element is a fold partner.
                    -24
                } else if b == 0 && warp == 0 {
                    // Lane group of 16/M lanes, 8 elements each: 2^-24 total.
                    -24 - 4 + lb(lane) - 3
                } else if b == 0 {
                    // Warp-slot group of 4/M warps, 256 elements each.
                    -24 - 2 + lb(warp) - 8
                } else {
                    // Final stage: thread tp = b % 256 folds partials[tp] and
                    // partials[tp + 256] (B = 512), then the same two trees.
                    let tp = b % block;
                    let (lp, wp) = (tp % 32, tp / 32);
                    let per_partial: i32 = if tp == 0 {
                        -24 // partials[256] is the fold partner itself
                    } else if wp == 0 {
                        -24 - 4 + lb(lp) - 1
                    } else {
                        -24 - 2 + lb(wp) - 5 - 1
                    };
                    per_partial - 11
                };
                2f32.powi(e)
            })
            .collect()
    }
    #[test]
    fn dot_bound_is_tight_within_factor_two() {
        use crate::bounds::{DOT_BLOCK, DOT_RUN, dot_allowed, dot_depth};
        let x = adversary_2_20();
        let n = x.len();
        let d = dot_depth(n, DOT_RUN, DOT_BLOCK);
        let u = 2f64.powi(-24);
        let ones = vec![1.0f32; n];
        let xd: Vec<f64> = x.iter().map(|&v| v as f64).collect();
        let od = vec![1.0f64; n];
        let got = dot_device_order::<f32>(&x, &ones, DOT_RUN, DOT_BLOCK) as f64;
        let err = (got - dot_ref(&xd, &od)).abs();
        let s = sum_abs_products(&xd, &od);
        assert!(
            err <= dot_allowed(u, d, n, false, s),
            "bound violated: err {err}"
        );
        assert!(
            err > dot_allowed(u, d / 2, n, false, s),
            "half-depth bound did not fail: err {err} = {} ulp(1)",
            err / u
        );
    }

    #[test]
    fn gemv_ref_matches_hand_computation() {
        // [1 2 3; 4 5 6] · [1, -1, 2] = [5, 11]; Σ|a x| = [9, 21].
        let (y, s) = gemv_ref(2, 3, &[1.0, 2.0, 3.0, 4.0, 5.0, 6.0], &[1.0, -1.0, 2.0]);
        assert_eq!(y, vec![5.0, 11.0]);
        assert_eq!(s, vec![9.0, 21.0]);
    }

    #[test]
    fn spmv_ref_matches_hand_computation() {
        // [2 0 -1; 0 0 0; 0 3 0] · [1, 2, 4] = [-2, 0, 6].
        let a = crate::laplacian::Csr {
            n_rows: 3,
            n_cols: 3,
            row_ptr: vec![0, 2, 2, 3],
            col_idx: vec![0, 2, 1],
            vals: vec![2.0, -1.0, 3.0],
        };
        let (y, s) = spmv_ref(&a, &[1.0, 2.0, 4.0]);
        assert_eq!(y, vec![-2.0, 0.0, 6.0]);
        assert_eq!(s, vec![6.0, 0.0, 6.0]);
    }

    #[test]
    fn warp_row_order_strides_lanes_then_trees() {
        // 40 terms a_t = 1, x_t = t: lane l holds l (+ l + 32 for l < 8).
        // Small integers, so every order is exact and the sum is 0 + … + 39.
        let got = warp_row_device_order::<f32>(40, |_| 1.0, |t| t as f32);
        assert_eq!(got, 780.0);
        assert_eq!(warp_row_device_order::<f64>(0, |_| 1.0, |_| 1.0), 0.0);
    }

    #[test]
    fn warp_row_order_differs_from_sequential_where_rounding_does() {
        // Terms 1, e, e, e with e = 2^-24 in f32, one per lane 0..3.
        // Sequential: 1 + e is a tie that rounds to 1, three times. Warp
        // order: the mask-2 step forms lane0 + lane2 = 1 + e -> 1 and
        // lane1 + lane3 = 2e exactly; the mask-1 step adds them, and
        // 1 + 2^-23 is representable.
        let e = 2f32.powi(-24);
        let terms = [1.0f32, e, e, e];
        let got = warp_row_device_order::<f32>(4, |t| terms[t], |_| 1.0);
        assert_eq!(got, 1.0 + 2f32.powi(-23));
        let seq = terms.iter().fold(0.0f32, |acc, &t| acc + t);
        assert_eq!(seq, 1.0);
    }

    #[test]
    fn device_order_wrappers_agree_with_refs_within_the_row_bound() {
        use crate::bounds::row_allowed;
        let n = 9;
        let a = crate::laplacian::laplace_csr(n);
        let x: Vec<f32> = crate::laplacian::manufactured(n)
            .iter()
            .map(|&v| v as f32)
            .collect();
        let x64: Vec<f64> = x.iter().map(|&v| v as f64).collect();
        let vals: Vec<f32> = a.vals.iter().map(|&v| v as f32).collect();
        let sp = spmv_device_order::<f32>(&a.row_ptr, &a.col_idx, &vals, &x);
        let dense: Vec<f32> = a.to_dense().iter().map(|&v| v as f32).collect();
        let ge = gemv_device_order::<f32>(n * n, n * n, &dense, &x);
        let (y, s) = spmv_ref(&a, &x64);
        for k in 0..n * n {
            let terms = a.row(k).count();
            let allowed = row_allowed(2f64.powi(-24), terms, s[k]);
            assert!((sp[k] as f64 - y[k]).abs() <= allowed, "spmv row {k}");
            assert!((ge[k] as f64 - y[k]).abs() <= allowed, "gemv row {k}");
        }
    }

    fn lcg_vec(seed: u64, len: usize) -> Vec<f64> {
        let mut s = seed;
        (0..len).map(|_| lcg(&mut s)).collect()
    }

    #[test]
    fn lcg_is_the_documented_generator() {
        let mut s = 11u64;
        let v = lcg(&mut s);
        let want_seed = 11u64
            .wrapping_mul(6364136223846793005)
            .wrapping_add(1442695040888963407);
        assert_eq!(s, want_seed);
        assert_eq!(
            v,
            ((want_seed >> 11) as f64 / (1u64 << 53) as f64) * 2.0 - 1.0
        );
        assert!((-1.0..1.0).contains(&v));
    }

    #[test]
    fn laplace5_ref_is_spmv_ref_bitwise() {
        for n in [1usize, 2, 3, 8] {
            let x = lcg_vec(11, n * n);
            let (y, s) = laplace5_ref(n, &x);
            let (ys, ss) = spmv_ref(&crate::laplacian::laplace_csr(n), &x);
            assert_eq!(y.len(), n * n);
            for k in 0..n * n {
                assert_eq!(y[k].to_bits(), ys[k].to_bits(), "n={n} row {k}");
                assert_eq!(s[k].to_bits(), ss[k].to_bits(), "n={n} row {k} scale");
            }
        }
    }

    #[test]
    fn laplace5_terms_counts_edges() {
        let t: Vec<usize> = (0..9).map(|k| laplace5_terms(3, k)).collect();
        assert_eq!(t, vec![3, 4, 3, 4, 5, 4, 3, 4, 3]);
        assert_eq!(laplace5_terms(1, 0), 1);
        // The count is the structural number of entries of the CSR row.
        for n in [1usize, 2, 3, 8] {
            let a = crate::laplacian::laplace_csr(n);
            for k in 0..n * n {
                assert_eq!(laplace5_terms(n, k), a.row(k).count(), "n={n} k={k}");
            }
        }
    }

    fn device_order_within_row_bound<T: oxnum_real::Real>() {
        use crate::bounds::{check_rows, row_allowed};
        let n = 8;
        let xt: Vec<T> = lcg_vec(7, n * n).iter().map(|&v| T::from_f64(v)).collect();
        let x: Vec<f64> = xt.iter().map(|v| v.to_f64()).collect();
        let h_inv2 = T::from_f64(((n + 1) * (n + 1)) as f64);
        let got: Vec<f64> = laplace5_device_order(n, h_inv2, &xt)
            .iter()
            .map(|v| v.to_f64())
            .collect();
        let (y, s) = laplace5_ref(n, &x);
        let rel = check_rows(&got, &y, &s, |k| {
            row_allowed(T::UNIT_ROUNDOFF, laplace5_terms(n, k), s[k])
        })
        .unwrap_or_else(|v| panic!("{}: {v}", T::NAME));
        // Not the reference itself: the two orders round differently somewhere.
        assert!(rel > 0.0, "{}", T::NAME);
    }

    #[test]
    fn laplace5_device_order_is_within_the_row_bound() {
        device_order_within_row_bound::<f32>();
        device_order_within_row_bound::<f64>();
    }

    #[test]
    fn laplace5_device_order_is_not_spmv_device_order() {
        use crate::bounds::row_pair_allowed;
        let n = 64;
        let a = crate::laplacian::laplace_csr(n);
        let xt: Vec<f32> = lcg_vec(7, n * n).iter().map(|&v| v as f32).collect();
        let x: Vec<f64> = xt.iter().map(|&v| v as f64).collect();
        let vals: Vec<f32> = a.vals.iter().map(|&v| v as f32).collect();
        let st = laplace5_device_order::<f32>(n, ((n + 1) * (n + 1)) as f32, &xt);
        let sp = spmv_device_order::<f32>(&a.row_ptr, &a.col_idx, &vals, &xt);
        let (_, s) = laplace5_ref(n, &x);
        let u = 2f64.powi(-24);
        let (mut same, mut worst) = (0usize, 0.0f64);
        for k in 0..n * n {
            let d = (st[k] as f64 - sp[k] as f64).abs();
            assert!(
                d <= row_pair_allowed(u, laplace5_terms(n, k), s[k]),
                "row {k}: {d:e}"
            );
            same += usize::from(st[k].to_bits() == sp[k].to_bits());
            worst = worst.max(d / s[k]);
        }
        println!(
            "n=64 seed 7 f32: {same} of {} rows bitwise equal, largest difference {:.4} u_T·s_k",
            n * n,
            worst / u
        );
        assert!(same < n * n);
    }

    fn four_c_minus_w<T: oxnum_real::Real>() {
        let mut s = 3u64;
        for _ in 0..1000 {
            let (c, w) = (T::from_f64(lcg(&mut s)), T::from_f64(lcg(&mut s)));
            let four = T::from_f64(4.0);
            let plain = (four * c - w).to_f64();
            let fused = four.mul_add(c, T::ZERO - w).to_f64();
            assert_eq!(
                plain.to_bits(),
                fused.to_bits(),
                "{} c={c:?} w={w:?}",
                T::NAME
            );
        }
    }

    #[test]
    fn four_c_minus_w_is_contraction_invariant() {
        four_c_minus_w::<f32>();
        four_c_minus_w::<f64>();
    }
}
