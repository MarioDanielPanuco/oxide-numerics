// nvcc side of the heat rung: the five-point stencil twin of
// oxnum::kernels::laplace5 and the entries the host loops of
// common::nvcc_backend launch around it (spec §5.2, §5.3).
// The bodies live in cuda/oxnum.cuh.

#include "oxnum.cuh"

extern "C" __global__ void laplace5_f32(const float* u, float* out, float h_inv2, unsigned n) { laplace5_body(u, out, h_inv2, n); }
extern "C" __global__ void laplace5_f64(const double* u, double* out, double h_inv2, unsigned n) { laplace5_body(u, out, h_inv2, n); }
extern "C" __global__ void spmv_csr_f32(const unsigned* row_ptr, const unsigned* col_idx, const float* vals, const float* x, float* y, unsigned m) { spmv_csr_body(row_ptr, col_idx, vals, x, y, m); }
extern "C" __global__ void spmv_csr_f64(const unsigned* row_ptr, const unsigned* col_idx, const double* vals, const double* x, double* y, unsigned m) { spmv_csr_body(row_ptr, col_idx, vals, x, y, m); }
extern "C" __global__ void axpy_f32(float alpha, const float* x, float* y, unsigned n) { saxpy_body(alpha, x, y, n); }
extern "C" __global__ void axpy_f64(double alpha, const double* x, double* y, unsigned n) { saxpy_body(alpha, x, y, n); }
extern "C" __global__ void copy_f32(const float* x, float* out, unsigned n) { copy_body(x, out, n); }
extern "C" __global__ void copy_f64(const double* x, double* out, unsigned n) { copy_body(x, out, n); }
extern "C" __global__ void dot_partials_f32(const float* x, const float* y, float* partials, unsigned n, unsigned nb) { dot_partials_body(x, y, partials, n, nb); }
extern "C" __global__ void dot_partials_f64(const double* x, const double* y, double* partials, unsigned n, unsigned nb) { dot_partials_body(x, y, partials, n, nb); }
extern "C" __global__ void sum_partials_f32(const float* partials, float* out, unsigned nb) { sum_partials_body(partials, out, nb); }
extern "C" __global__ void sum_partials_f64(const double* partials, double* out, unsigned nb) { sum_partials_body(partials, out, nb); }
