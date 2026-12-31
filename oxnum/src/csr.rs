//! Compressed sparse row storage, host side.

/// Compressed sparse row matrix with `u32` indices, values kept in f64 on the
/// host (a rung rounds them to `T` before upload).
#[derive(Debug, Clone, PartialEq)]
pub struct Csr {
    pub n_rows: usize,
    pub n_cols: usize,
    /// `n_rows + 1` offsets into `col_idx` / `vals`; `row_ptr[0] == 0`.
    pub row_ptr: Vec<u32>,
    pub col_idx: Vec<u32>,
    pub vals: Vec<f64>,
}

impl Csr {
    pub fn nnz(&self) -> usize {
        self.vals.len()
    }

    /// Entries of row `k` as `(column, value)` in storage order.
    pub fn row(&self, k: usize) -> impl Iterator<Item = (usize, f64)> + '_ {
        let (s, e) = (self.row_ptr[k] as usize, self.row_ptr[k + 1] as usize);
        (s..e).map(move |j| (self.col_idx[j] as usize, self.vals[j]))
    }

    /// The structural invariants the device kernels' unchecked inner loop
    /// relies on: `row_ptr` has `n_rows + 1` non-decreasing offsets from 0 to
    /// nnz, `col_idx` and `vals` both have nnz entries, every column index is
    /// below `n_cols`.
    pub fn validate(&self) -> Result<(), String> {
        if self.row_ptr.len() != self.n_rows + 1 {
            return Err(format!(
                "row_ptr has {} entries, expected n_rows + 1 = {}",
                self.row_ptr.len(),
                self.n_rows + 1
            ));
        }
        if self.col_idx.len() != self.vals.len() {
            return Err(format!(
                "col_idx has {} entries, vals has {}",
                self.col_idx.len(),
                self.vals.len()
            ));
        }
        if self.row_ptr[0] != 0 || self.row_ptr[self.n_rows] as usize != self.nnz() {
            return Err(format!(
                "row_ptr runs {}..{}, expected 0..{}",
                self.row_ptr[0],
                self.row_ptr[self.n_rows],
                self.nnz()
            ));
        }
        if let Some(k) = self.row_ptr.windows(2).position(|w| w[0] > w[1]) {
            return Err(format!("row_ptr decreases at row {k}"));
        }
        if let Some(j) = self.col_idx.iter().position(|&c| c as usize >= self.n_cols) {
            return Err(format!(
                "col_idx[{j}] = {} >= n_cols = {}",
                self.col_idx[j], self.n_cols
            ));
        }
        Ok(())
    }

    /// Row-major dense copy, `n_rows · n_cols` entries, zeros stored.
    pub fn to_dense(&self) -> Vec<f64> {
        let mut a = vec![0.0; self.n_rows * self.n_cols];
        for k in 0..self.n_rows {
            for (c, v) in self.row(k) {
                a[k * self.n_cols + c] = v;
            }
        }
        a
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// [[2, -1, 0], [-1, 2, -1], [0, -1, 2]]
    fn tridiag3() -> Csr {
        Csr {
            n_rows: 3,
            n_cols: 3,
            row_ptr: vec![0, 2, 5, 7],
            col_idx: vec![0, 1, 0, 1, 2, 1, 2],
            vals: vec![2.0, -1.0, -1.0, 2.0, -1.0, -1.0, 2.0],
        }
    }

    #[test]
    fn validate_accepts_a_well_formed_matrix() {
        tridiag3().validate().unwrap();
    }

    #[test]
    fn validate_rejects_broken_structure() {
        let mut a = tridiag3();
        a.col_idx[0] = 99;
        assert!(a.validate().unwrap_err().contains("n_cols"));
        let mut a = tridiag3();
        a.row_ptr[2] = 0;
        assert!(a.validate().unwrap_err().contains("decreases"));
        let mut a = tridiag3();
        a.vals.pop();
        assert!(a.validate().is_err());
    }
}
