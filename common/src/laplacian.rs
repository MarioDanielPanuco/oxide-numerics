//! CSR storage and the five-point Laplacian A_h of spec §5.1: unit square,
//! homogeneous Dirichlet boundary, N interior points per side, h = 1/(N+1),
//! row-major unknown index k = i·N + j.

pub use oxnum::csr::Csr;

/// A_h for N = `n` interior points per side: an N² × N² matrix with 4/h² on
/// the diagonal and −1/h² to each of the four grid neighbours, boundary
/// neighbours dropped. Columns within a row are ascending: k−N, k−1, k, k+1,
/// k+N. 1/h² = (N+1)² is an integer, so every entry is exact in f32 for
/// 4(N+1)² < 2²⁴, i.e. N ≤ 2046.
pub fn laplace_csr(n: usize) -> Csr {
    let m = n * n;
    let h_inv2 = ((n + 1) * (n + 1)) as f64;
    let mut row_ptr = Vec::with_capacity(m + 1);
    let mut col_idx = Vec::with_capacity(5 * m);
    let mut vals = Vec::with_capacity(5 * m);
    row_ptr.push(0u32);
    for i in 0..n {
        for j in 0..n {
            let k = i * n + j;
            let mut push = |c: usize, v: f64| {
                col_idx.push(c as u32);
                vals.push(v);
            };
            if i > 0 {
                push(k - n, -h_inv2);
            }
            if j > 0 {
                push(k - 1, -h_inv2);
            }
            push(k, 4.0 * h_inv2);
            if j + 1 < n {
                push(k + 1, -h_inv2);
            }
            if i + 1 < n {
                push(k + n, -h_inv2);
            }
            row_ptr.push(col_idx.len() as u32);
        }
    }
    Csr {
        n_rows: m,
        n_cols: m,
        row_ptr,
        col_idx,
        vals,
    }
}

/// The manufactured solution u*(x, y) = sin(πx) sin(πy) of spec §5.3 sampled
/// on the interior grid: entry k = i·N + j is u*((i+1)h, (j+1)h).
pub fn manufactured(n: usize) -> Vec<f64> {
    let h = 1.0 / (n + 1) as f64;
    let s: Vec<f64> = (1..=n)
        .map(|i| (std::f64::consts::PI * i as f64 * h).sin())
        .collect();
    let mut u = Vec::with_capacity(n * n);
    for si in &s {
        for sj in &s {
            u.push(si * sj);
        }
    }
    u
}

/// The grid function φ^{pq}_{i,j} = sin(pπx_i)·sin(qπy_j), x_i = (i+1)h,
/// y_j = (j+1)h, entry k = i·N + j: for 1 ≤ p, q ≤ N an eigenvector of A_h
/// with eigenvalue [`lambda_h`], of norm h·‖φ‖₂ = 1/2, distinct modes
/// orthogonal. `mode(n, 1, 1)` is [`manufactured`] bit for bit.
pub fn mode(n: usize, p: usize, q: usize) -> Vec<f64> {
    use std::f64::consts::PI;
    let h = 1.0 / (n + 1) as f64;
    let mut u = Vec::with_capacity(n * n);
    for i in 0..n {
        let si = (PI * (p * (i + 1)) as f64 * h).sin();
        for j in 0..n {
            u.push(si * (PI * (q * (j + 1)) as f64 * h).sin());
        }
    }
    u
}

/// λ^h_{pq} = (4/h²)·(sin²(pπh/2) + sin²(qπh/2)), the eigenvalue of A_h on
/// [`mode`]`(n, p, q)` (spec §5.1).
pub fn lambda_h(n: usize, p: usize, q: usize) -> f64 {
    use std::f64::consts::PI;
    let h = 1.0 / (n + 1) as f64;
    let h_inv2 = ((n + 1) * (n + 1)) as f64;
    let sp = (PI * p as f64 * h / 2.0).sin();
    let sq = (PI * q as f64 * h / 2.0).sin();
    4.0 * h_inv2 * (sp * sp + sq * sq)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::refs::{gemv_ref, spmv_ref};

    #[test]
    fn laplace_csr_is_valid_and_counts_nonzeros() {
        for n in [1usize, 2, 3, 8] {
            let a = laplace_csr(n);
            a.validate().unwrap();
            // 5 per row minus one per dropped boundary neighbour: 4N of them.
            assert_eq!(a.nnz(), 5 * n * n - 4 * n, "N={n}");
        }
    }

    #[test]
    fn laplace_times_ones_is_the_boundary_correction() {
        // Row sum = (4 − #neighbours)/h²: 0 in the interior, 1/h² on an edge,
        // 2/h² in a corner.
        let n = 5;
        let a = laplace_csr(n);
        let (y, _) = spmv_ref(&a, &vec![1.0; n * n]);
        let h_inv2 = ((n + 1) * (n + 1)) as f64;
        for i in 0..n {
            for j in 0..n {
                let on_edge = |t: usize| usize::from(t == 0 || t == n - 1);
                let want = (on_edge(i) + on_edge(j)) as f64 * h_inv2;
                assert_eq!(y[i * n + j], want, "({i},{j})");
            }
        }
    }

    #[test]
    fn laplace_is_symmetric() {
        let n = 4;
        let m = n * n;
        let d = laplace_csr(n).to_dense();
        for r in 0..m {
            for c in 0..m {
                assert_eq!(d[r * m + c], d[c * m + r]);
            }
        }
    }

    #[test]
    fn csr_and_dense_agree_bitwise_on_a_random_vector() {
        let n = 6;
        let a = laplace_csr(n);
        let mut seed = 11u64;
        let x: Vec<f64> = (0..n * n)
            .map(|_| {
                seed = seed
                    .wrapping_mul(6364136223846793005)
                    .wrapping_add(1442695040888963407);
                ((seed >> 11) as f64 / (1u64 << 53) as f64) * 2.0 - 1.0
            })
            .collect();
        let (ys, ss) = spmv_ref(&a, &x);
        let (yd, sd) = gemv_ref(n * n, n * n, &a.to_dense(), &x);
        for k in 0..n * n {
            assert_eq!(ys[k].to_bits(), yd[k].to_bits(), "row {k}");
            assert_eq!(ss[k].to_bits(), sd[k].to_bits(), "row {k} scale");
        }
    }

    #[test]
    fn manufactured_is_symmetric_and_peaks_at_the_centre() {
        let n = 7;
        let u = manufactured(n);
        assert_eq!(u.len(), n * n);
        assert!((u[3 * n + 3] - 1.0).abs() < 1e-15);
        assert_eq!(u[n + 2].to_bits(), u[2 * n + 1].to_bits());
    }

    #[test]
    fn mode_1_1_is_manufactured_bitwise() {
        for n in [7usize, 64] {
            let (m, u) = (mode(n, 1, 1), manufactured(n));
            assert_eq!(m.len(), u.len());
            for k in 0..n * n {
                assert_eq!(m[k].to_bits(), u[k].to_bits(), "n={n} k={k}");
            }
        }
    }

    #[test]
    fn mode_2_1_is_not_symmetric() {
        // p runs along i: entry (i, j) = (1, 0) is sin(4πh)·sin(πh),
        // entry (0, 1) is sin(2πh)·sin(2πh).
        let m = mode(5, 2, 1);
        assert_ne!(m[5], m[1]);
        let h = 1.0 / 6.0;
        let pi = std::f64::consts::PI;
        assert_eq!(m[5], (pi * 4.0 * h).sin() * (pi * 1.0 * h).sin());
        assert_eq!(m[1], (pi * 2.0 * h).sin() * (pi * 2.0 * h).sin());
    }

    #[test]
    fn modes_are_eigenvectors_of_a_h() {
        let n = 7;
        let a = laplace_csr(n);
        for (p, q) in [(1, 1), (2, 1), (7, 7)] {
            let phi = mode(n, p, q);
            let lam = lambda_h(n, p, q);
            let (y, _) = spmv_ref(&a, &phi);
            let worst = (0..n * n)
                .map(|k| (y[k] - lam * phi[k]).abs())
                .fold(0.0f64, f64::max);
            assert!(worst <= 1e-12 * lam, "({p},{q}): {worst:e}");
        }
    }

    #[test]
    fn modes_are_orthogonal_with_norm_one_half() {
        let n = 9;
        let h2 = 1.0 / ((n + 1) * (n + 1)) as f64;
        for (p, q) in [(1, 1), (2, 1), (9, 9)] {
            let s: f64 = mode(n, p, q).iter().map(|v| v * v).sum();
            assert!((h2 * s - 0.25).abs() <= 1e-14, "({p},{q}): {}", h2 * s);
        }
        let (a, b) = (mode(n, 1, 1), mode(n, 2, 1));
        let ip: f64 = a.iter().zip(&b).map(|(x, y)| x * y).sum();
        assert!((h2 * ip).abs() <= 1e-15, "{:e}", h2 * ip);
    }

    #[test]
    fn lambda_max_is_below_eight_over_h2() {
        let lam = lambda_h(64, 64, 64);
        let eight = 8.0 * 65.0 * 65.0;
        assert!(lam < eight);
        let c = (std::f64::consts::PI / 130.0).cos();
        assert!((lam / (eight * c * c) - 1.0).abs() <= 1e-12);
    }
}
