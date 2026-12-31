// Construct-for-construct mirror of reduce/src/main.rs kernels (rung-2 spec §5.3,
// §12.1): 256 threads per block, RUN = 8 contiguous products per thread folded
// with fma, a full-run fast path and a clipped tail, a 5-level __shfl_xor_sync
// butterfly, eight warp sums through shared memory, a 3-level butterfly on warp
// 0, one partial per block (or one atomicAdd). sum_partials is one block that
// strides the partials in index order and repeats the in-block tree.
// The bodies live in cuda/oxnum.cuh.

#include "oxnum.cuh"

extern "C" __global__ void dot_partials_f32(const float* x, const float* y, float* partials, unsigned n, unsigned nb) { dot_partials_body(x, y, partials, n, nb); }
extern "C" __global__ void dot_partials_f64(const double* x, const double* y, double* partials, unsigned n, unsigned nb) { dot_partials_body(x, y, partials, n, nb); }
extern "C" __global__ void dot_atomic_f32(const float* x, const float* y, float* out, unsigned n) { dot_atomic_body(x, y, out, n); }
extern "C" __global__ void dot_atomic_f64(const double* x, const double* y, double* out, unsigned n) { dot_atomic_body(x, y, out, n); }
extern "C" __global__ void sum_partials_f32(const float* partials, float* out, unsigned nb) { sum_partials_body(partials, out, nb); }
extern "C" __global__ void sum_partials_f64(const double* partials, double* out, unsigned nb) { sum_partials_body(partials, out, nb); }
extern "C" __global__ void copy_f32(const float* x, float* out, unsigned n) { copy_body(x, out, n); }
extern "C" __global__ void copy_f64(const double* x, double* out, unsigned n) { copy_body(x, out, n); }
