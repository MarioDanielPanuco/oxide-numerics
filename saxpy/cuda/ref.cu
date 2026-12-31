// Construct-for-construct mirror of saxpy/src/main.rs kernels (spec §5.2):
// one element per thread, explicit fma, bounds check present.
// The bodies live in cuda/oxnum.cuh.

#include "oxnum.cuh"

extern "C" __global__ void axpy_f32(float alpha, const float* x, float* y, unsigned n) { saxpy_body(alpha, x, y, n); }
extern "C" __global__ void axpy_f64(double alpha, const double* x, double* y, unsigned n) { saxpy_body(alpha, x, y, n); }
extern "C" __global__ void copy_f32(const float* x, float* out, unsigned n) { copy_body(x, out, n); }
extern "C" __global__ void copy_f64(const double* x, double* out, unsigned n) { copy_body(x, out, n); }
