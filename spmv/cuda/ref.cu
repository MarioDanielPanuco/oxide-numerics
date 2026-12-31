// Construct-for-construct mirror of spmv/src/main.rs kernels (spec §5.2):
// CSR-vector, one warp per row. Thread gid serves row gid / 32 as lane
// gid % 32: it folds entries row_ptr[row] + lane, + 32, ... with fma, the
// warp reduces by a 5-level __shfl_xor_sync butterfly, lane 0 writes y[row].
// Warps past the last row still run the butterfly on zeros.
// The bodies live in cuda/oxnum.cuh.

#include "oxnum.cuh"

extern "C" __global__ void spmv_csr_f32(const unsigned* row_ptr, const unsigned* col_idx, const float* vals, const float* x, float* y, unsigned m) { spmv_csr_body(row_ptr, col_idx, vals, x, y, m); }
extern "C" __global__ void spmv_csr_f64(const unsigned* row_ptr, const unsigned* col_idx, const double* vals, const double* x, double* y, unsigned m) { spmv_csr_body(row_ptr, col_idx, vals, x, y, m); }
extern "C" __global__ void copy_f32(const float* x, float* out, unsigned n) { copy_body(x, out, n); }
extern "C" __global__ void copy_f64(const double* x, double* out, unsigned n) { copy_body(x, out, n); }
