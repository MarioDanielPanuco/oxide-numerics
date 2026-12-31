// nvcc twins of the oxnum library kernels (oxnum/src/lib.rs), construct for
// construct. Each rung's cuda/ref.cu includes this header and declares only
// the `extern "C" __global__` entries it launches; a body that no entry
// instantiates emits nothing.
#pragma once

template <typename T>
__device__ __forceinline__ void saxpy_body(T alpha, const T* __restrict__ x, T* __restrict__ y, unsigned n) {
    unsigned i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < n) {
        y[i] = fma(alpha, x[i], y[i]);
    }
}

template <typename T>
__device__ __forceinline__ void copy_body(const T* __restrict__ x, T* __restrict__ out, unsigned n) {
    unsigned i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < n) {
        out[i] = x[i];
    }
}

#define RUN 8u
#define BLOCK 256u

template <typename T>
__device__ __forceinline__ T warp_tree(T v) {
    v = v + __shfl_xor_sync(0xffffffffu, v, 16);
    v = v + __shfl_xor_sync(0xffffffffu, v, 8);
    v = v + __shfl_xor_sync(0xffffffffu, v, 4);
    v = v + __shfl_xor_sync(0xffffffffu, v, 2);
    v = v + __shfl_xor_sync(0xffffffffu, v, 1);
    return v;
}

// Returns the block sum on lane 0 of warp 0; other lanes hold garbage.
template <typename T>
__device__ __forceinline__ T block_tree(T v, T* w) {
    unsigned lane = threadIdx.x & 31u;
    unsigned warp = threadIdx.x >> 5;
    v = warp_tree(v);
    if (lane == 0u) {
        w[warp] = v;
    }
    __syncthreads();
    if (warp == 0u) {
        T s = (lane < 8u) ? w[lane] : T(0);
        s = s + __shfl_xor_sync(0xffffffffu, s, 4);
        s = s + __shfl_xor_sync(0xffffffffu, s, 2);
        s = s + __shfl_xor_sync(0xffffffffu, s, 1);
        return s;
    }
    return T(0);
}

template <typename T>
__device__ __forceinline__ T thread_dot(const T* __restrict__ x, const T* __restrict__ y, unsigned n) {
    unsigned base = (blockIdx.x * BLOCK + threadIdx.x) * RUN;
    T acc = T(0);
    if (base + RUN <= n) {
        #pragma unroll
        for (unsigned k = 0; k < RUN; ++k) {
            acc = fma(x[base + k], y[base + k], acc);
        }
    } else {
        for (unsigned i = base; i < n; ++i) {
            acc = fma(x[i], y[i], acc);
        }
    }
    return acc;
}

template <typename T>
__device__ __forceinline__ void dot_partials_body(const T* __restrict__ x, const T* __restrict__ y, T* partials, unsigned n, unsigned nb) {
    __shared__ T w[8];
    T s = block_tree(thread_dot(x, y, n), w);
    if (threadIdx.x == 0u && blockIdx.x < nb) {
        partials[blockIdx.x] = s;
    }
}

template <typename T>
__device__ __forceinline__ void dot_atomic_body(const T* __restrict__ x, const T* __restrict__ y, T* out, unsigned n) {
    __shared__ T w[8];
    T s = block_tree(thread_dot(x, y, n), w);
    if (threadIdx.x == 0u) {
        atomicAdd(out, s);
    }
}

template <typename T>
__device__ __forceinline__ void sum_partials_body(const T* __restrict__ partials, T* out, unsigned nb) {
    __shared__ T w[8];
    T acc = T(0);
    for (unsigned i = threadIdx.x; i < nb; i += BLOCK) {
        acc = acc + partials[i];
    }
    T s = block_tree(acc, w);
    if (threadIdx.x == 0u) {
        out[0] = s;
    }
}

template <typename T>
__device__ __forceinline__ void gemv_body(const T* __restrict__ a, const T* __restrict__ x, T* __restrict__ y, unsigned m, unsigned n) {
    unsigned gid = blockIdx.x * blockDim.x + threadIdx.x;
    unsigned row = gid >> 5;
    unsigned lane = gid & 31u;
    T acc = T(0);
    if (row < m) {
        size_t base = (size_t)row * n;
        for (unsigned j = lane; j < n; j += 32u) {
            acc = fma(a[base + j], x[j], acc);
        }
    }
    acc = warp_tree(acc);
    if (lane == 0u && row < m) {
        y[row] = acc;
    }
}

template <typename T>
__device__ __forceinline__ void spmv_csr_body(const unsigned* __restrict__ row_ptr, const unsigned* __restrict__ col_idx, const T* __restrict__ vals, const T* __restrict__ x, T* __restrict__ y, unsigned m) {
    unsigned gid = blockIdx.x * blockDim.x + threadIdx.x;
    unsigned row = gid >> 5;
    unsigned lane = gid & 31u;
    T acc = T(0);
    if (row < m) {
        unsigned end = row_ptr[row + 1];
        for (unsigned j = row_ptr[row] + lane; j < end; j += 32u) {
            acc = fma(vals[j], x[col_idx[j]], acc);
        }
    }
    acc = warp_tree(acc);
    if (lane == 0u && row < m) {
        y[row] = acc;
    }
}

// out[i*n + j] = h_inv2 * ((((4 u[k] - u[k-1]) - u[k+1]) - u[k-n]) - u[k+n]),
// a neighbour outside the n x n grid replaced by zero. 2-D launch, one thread
// per grid point: y is the row i, x the column j.
template <typename T>
__device__ __forceinline__ void laplace5_body(const T* __restrict__ u, T* __restrict__ out, T h_inv2, unsigned n) {
    unsigned i = blockIdx.y * blockDim.y + threadIdx.y;
    unsigned j = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < n && j < n) {
        size_t k = (size_t)i * n + j;
        T c = u[k];
        T w = (j > 0u) ? u[k - 1] : T(0);
        T e = (j + 1u < n) ? u[k + 1] : T(0);
        T s = (i > 0u) ? u[k - n] : T(0);
        T nn = (i + 1u < n) ? u[k + n] : T(0);
        out[k] = h_inv2 * ((((T(4) * c - w) - e) - s) - nn);
    }
}
