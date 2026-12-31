// Construct-for-construct mirror of gemv/src/main.rs kernels (spec §5.2):
// one warp per row. Thread gid serves row gid / 32 as lane gid % 32: gemv
// folds columns lane, lane + 32, ... of a row-major dense row with fma;
// spmv_csr (the CSR side of the dense-vs-CSR cross-check, spec §5.3) folds
// entries row_ptr[row] + lane, + 32, ... . The warp reduces by a 5-level
// __shfl_xor_sync butterfly and lane 0 writes y[row]. Warps past the last
// row still run the butterfly on zeros.
// The bodies live in cuda/oxnum.cuh.

#include "oxnum.cuh"

extern "C" __global__ void gemv_f32(const float* a, const float* x, float* y, unsigned m, unsigned n) { gemv_body(a, x, y, m, n); }
extern "C" __global__ void gemv_f64(const double* a, const double* x, double* y, unsigned m, unsigned n) { gemv_body(a, x, y, m, n); }
extern "C" __global__ void spmv_csr_f32(const unsigned* row_ptr, const unsigned* col_idx, const float* vals, const float* x, float* y, unsigned m) { spmv_csr_body(row_ptr, col_idx, vals, x, y, m); }
extern "C" __global__ void spmv_csr_f64(const unsigned* row_ptr, const unsigned* col_idx, const double* vals, const double* x, double* y, unsigned m) { spmv_csr_body(row_ptr, col_idx, vals, x, y, m); }
extern "C" __global__ void copy_f32(const float* x, float* out, unsigned n) { copy_body(x, out, n); }
extern "C" __global__ void copy_f64(const double* x, double* out, unsigned n) { copy_body(x, out, n); }
