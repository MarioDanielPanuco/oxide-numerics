//! oxnum: GPU numerical kernels written in Rust for cuda-oxide, and the host
//! layer that composes them. The rung binaries of this workspace are its tests.

pub use oxnum_real::Real;

pub mod csr;
pub mod host;
pub mod rk4;

use cuda_device::thread::Runtime2DIndex;
use cuda_device::{
    DisjointSlice, SharedArray, cuda_module, device, kernel, launch_bounds, launch_contract, thread,
};

/// Device kernels. The generic ones are monomorphized in the consuming
/// binary, so their PTX lands in that binary's own bundle.
#[cuda_module]
pub mod kernels {
    use super::*;

    /// y[i] = fma(alpha, x[i], y[i]); one element per thread.
    #[kernel]
    pub fn axpy<T: Real>(alpha: T, x: &[T], mut y: DisjointSlice<T>) {
        let idx = thread::index_1d();
        let i = idx.get();
        if let Some(yi) = y.get_mut(idx) {
            *yi = alpha.mul_add(x[i], *yi);
        }
    }

    /// out[i] = x[i]; the bandwidth-peak reference (spec §7.4).
    #[kernel]
    pub fn copy<T: Real>(x: &[T], mut out: DisjointSlice<T>) {
        let idx = thread::index_1d();
        let i = idx.get();
        if let Some(o) = out.get_mut(idx) {
            *o = x[i];
        }
    }

    /// Butterfly over the full warp; every lane ends with the warp sum.
    #[device]
    pub fn warp_tree<T: Real>(v: T) -> T {
        let v = v + v.shfl_xor(16);
        let v = v + v.shfl_xor(8);
        let v = v + v.shfl_xor(4);
        let v = v + v.shfl_xor(2);
        v + v.shfl_xor(1)
    }

    /// Lane `lane` of row `row`: folds entries `row_ptr[row] + lane, + 32, …`
    /// below `row_ptr[row + 1]`. Zero for a warp past the last row. Every
    /// index is checked unless `UNCHECKED`.
    #[device]
    fn csr_lane<T: Real, const UNCHECKED: bool>(
        row_ptr: &[u32],
        col_idx: &[u32],
        vals: &[T],
        x: &[T],
        row: usize,
        lane: usize,
    ) -> T {
        let mut acc = T::ZERO;
        if row + 1 < row_ptr.len() {
            let end = row_ptr[row + 1] as usize;
            let mut j = row_ptr[row] as usize + lane;
            if UNCHECKED {
                while j < end {
                    // SAFETY: the host validates the CSR structure before any
                    // launch (`Csr::validate`): j < end <=
                    // nnz == col_idx.len() == vals.len(), and every column
                    // index is below n_cols == x.len().
                    acc = unsafe {
                        vals.get_unchecked(j)
                            .mul_add(*x.get_unchecked(*col_idx.get_unchecked(j) as usize), acc)
                    };
                    j += 32;
                }
            } else {
                while j < end {
                    acc = vals[j].mul_add(x[col_idx[j] as usize], acc);
                    j += 32;
                }
            }
        }
        acc
    }

    /// y[row] = Σ_j vals[j] · x[col_idx[j]] over row `row`'s entries; thread
    /// `gid` is lane `gid % 32` of row `gid / 32`, lane 0 writes.
    #[kernel]
    pub fn spmv_csr<T: Real>(
        row_ptr: &[u32],
        col_idx: &[u32],
        vals: &[T],
        x: &[T],
        mut y: DisjointSlice<T>,
    ) {
        let gid = thread::index_1d().get();
        let row = gid >> 5;
        let lane = gid & 31;
        let s = warp_tree(csr_lane::<T, false>(row_ptr, col_idx, vals, x, row, lane));
        if lane == 0 && row < y.len() {
            // SAFETY: one thread per row writes its own slot, bounds checked above.
            unsafe { *y.get_unchecked_mut(row) = s };
        }
    }

    /// `spmv_csr` with the inner loop's three loads unchecked.
    #[kernel]
    pub fn spmv_csr_unchecked<T: Real>(
        row_ptr: &[u32],
        col_idx: &[u32],
        vals: &[T],
        x: &[T],
        mut y: DisjointSlice<T>,
    ) {
        let gid = thread::index_1d().get();
        let row = gid >> 5;
        let lane = gid & 31;
        let s = warp_tree(csr_lane::<T, true>(row_ptr, col_idx, vals, x, row, lane));
        if lane == 0 && row < y.len() {
            // SAFETY: as in spmv_csr.
            unsafe { *y.get_unchecked_mut(row) = s };
        }
    }

    /// y[row] = Σ_j a[row·n + j] · x[j]; thread `gid` is lane `gid % 32` of
    /// row `gid / 32` and folds columns `lane, lane + 32, …`; lane 0 writes.
    #[kernel]
    pub fn gemv<T: Real>(m: u32, n: u32, a: &[T], x: &[T], mut y: DisjointSlice<T>) {
        let gid = thread::index_1d().get();
        let row = gid >> 5;
        let lane = gid & 31;
        let (m, n) = (m as usize, n as usize);
        let mut acc = T::ZERO;
        if row < m {
            let base = row * n;
            let mut j = lane;
            while j < n {
                acc = a[base + j].mul_add(x[j], acc);
                j += 32;
            }
        }
        let s = warp_tree(acc);
        if lane == 0 && row < m && row < y.len() {
            // SAFETY: one thread per row writes its own slot, bounds checked above.
            unsafe { *y.get_unchecked_mut(row) = s };
        }
    }

    /// Row k = i·n + j of A_h u on an n × n grid, a neighbour outside the
    /// grid replaced by zero. The association order is fixed: 4·c is exact,
    /// so the value does not depend on whether 4·c − w is contracted to an
    /// fma, and the host emulation
    /// (`common::refs::laplace5_device_order`) is compared with it bit for
    /// bit. The five loads of `u` are checked unless `UNCHECKED`.
    #[device]
    fn stencil5<T: Real, const UNCHECKED: bool>(
        n: usize,
        h_inv2: T,
        u: &[T],
        i: usize,
        j: usize,
    ) -> T {
        let k = i * n + j;
        // SAFETY (UNCHECKED): the host launches only after `stencil_check`:
        // u.len() == n², and the caller has i, j < n.
        let at = |idx: usize| {
            if UNCHECKED {
                unsafe { *u.get_unchecked(idx) }
            } else {
                u[idx]
            }
        };
        let c = at(k);
        let w = if j > 0 { at(k - 1) } else { T::ZERO };
        let e = if j + 1 < n { at(k + 1) } else { T::ZERO };
        let s = if i > 0 { at(k - n) } else { T::ZERO };
        let nn = if i + 1 < n { at(k + n) } else { T::ZERO };
        h_inv2 * ((((T::from_f64(4.0) * c - w) - e) - s) - nn)
    }

    /// out[i·n + j] = h_inv2 · ((((4·u[k] − u[k−1]) − u[k+1]) − u[k−n]) − u[k+n]),
    /// k = i·n + j, a neighbour outside the n × n grid replaced by zero: A_h u
    /// of spec §5.1 (the negative Laplacian). One thread per grid point in a
    /// 2-D launch; row i is the y coordinate, column j the x coordinate. The
    /// host binds `out`'s row width to `n`.
    #[kernel]
    pub fn laplace5<T: Real>(
        n: u32,
        h_inv2: T,
        u: &[T],
        mut out: DisjointSlice<T, Runtime2DIndex>,
    ) {
        let i = thread::index_2d_row();
        let j = thread::index_2d_col();
        // `Some` from the first: j < row width = n. `Some` from the second:
        // i·n + j < out.len() = n², so i < n.
        if let Some(idx) = thread::index_2d_runtime(&out)
            && let Some(o) = out.get_mut(idx)
        {
            *o = stencil5::<T, false>(n as usize, h_inv2, u, i, j);
        }
    }

    /// `laplace5` with the five loads of `u` unchecked.
    #[kernel]
    pub fn laplace5_unchecked<T: Real>(
        n: u32,
        h_inv2: T,
        u: &[T],
        mut out: DisjointSlice<T, Runtime2DIndex>,
    ) {
        let i = thread::index_2d_row();
        let j = thread::index_2d_col();
        if let Some(idx) = thread::index_2d_runtime(&out)
            && let Some(o) = out.get_mut(idx)
        {
            *o = stencil5::<T, true>(n as usize, h_inv2, u, i, j);
        }
    }

    /// Products each thread folds; mirrored by `common::bounds::DOT_RUN`.
    pub const DOT_RUN: usize = 8;

    /// In-block reduction of one value per thread: warp tree, eight warp sums
    /// through `w`, a 3-level tree on warp 0. Returns the block sum on lane 0
    /// of warp 0 and `T::ZERO` elsewhere.
    ///
    /// # Safety
    /// `w` is this block's shared scratch and every thread of the block calls
    /// this exactly once per use of `w`.
    #[device]
    pub unsafe fn block_tree<T: Real>(v: T, w: *mut SharedArray<T, 8>) -> T {
        let tid = thread::threadIdx_x();
        let lane = tid & 31;
        let warp = tid >> 5;
        let v = warp_tree(v);
        // SAFETY (both accesses): `w` is live block-shared storage of 8 `T`;
        // warp slots are written before the barrier and read after it.
        let slots: *mut T = unsafe { SharedArray::as_raw_mut_ptr(w) };
        if lane == 0 {
            unsafe { slots.add(warp as usize).write(v) };
        }
        thread::sync_threads();
        if warp == 0 {
            let s = if lane < 8 {
                unsafe { slots.add(lane as usize).read() }
            } else {
                T::ZERO
            };
            let s = s + s.shfl_xor(4);
            let s = s + s.shfl_xor(2);
            return s + s.shfl_xor(1);
        }
        T::ZERO
    }

    /// Thread `gid`'s run of `DOT_RUN` products: a full-run fast path (every
    /// index checked unless `UNCHECKED`) and a checked clipped tail.
    ///
    /// # Safety
    /// With `UNCHECKED`, `y.len() >= x.len()`: `y` is read without a bounds
    /// check up to `x.len()`. The launchers of `dot_partials_unchecked_*` are
    /// safe functions and do not check this; a host caller must (as
    /// `reduce` does before every launch).
    #[device]
    pub unsafe fn thread_dot<T: Real, const UNCHECKED: bool>(x: &[T], y: &[T], gid: u32) -> T {
        let n = x.len();
        let base = gid as usize * DOT_RUN;
        let mut acc = T::ZERO;
        if base + DOT_RUN <= n {
            if UNCHECKED {
                for k in 0..DOT_RUN {
                    // SAFETY: base + DOT_RUN <= n == x.len(), and the host launcher
                    // must assert y.len() == x.len()
                    // before every launch.
                    acc = unsafe {
                        x.get_unchecked(base + k)
                            .mul_add(*y.get_unchecked(base + k), acc)
                    };
                }
            } else {
                for k in 0..DOT_RUN {
                    acc = x[base + k].mul_add(y[base + k], acc);
                }
            }
        } else {
            let mut i = base;
            while i < n {
                acc = x[i].mul_add(y[i], acc);
                i += 1;
            }
        }
        acc
    }

    #[kernel(launch_context = lc)]
    #[launch_bounds(256)]
    #[launch_contract(domain = 1, coordinates = u32, block = (256, 1, 1))]
    pub fn dot_partials_f32(x: &[f32], y: &[f32], mut partials: DisjointSlice<f32>) {
        static mut W: SharedArray<f32, 8> = SharedArray::UNINIT;
        let gid = thread::index_1d_u32(lc).get();
        // SAFETY: the checked variant reads nothing unchecked.
        let acc = unsafe { thread_dot::<f32, false>(x, y, gid) };
        // SAFETY: W is this block's scratch; every thread reaches this call.
        let s = unsafe { block_tree(acc, &raw mut W) };
        let block = thread::blockIdx_x() as usize;
        if thread::threadIdx_x() == 0 && block < partials.len() {
            // SAFETY: one thread per block writes its own slot, bounds checked above.
            unsafe { *partials.get_unchecked_mut(block) = s };
        }
    }

    #[kernel(launch_context = lc)]
    #[launch_bounds(256)]
    #[launch_contract(domain = 1, coordinates = u32, block = (256, 1, 1))]
    pub fn dot_partials_f64(x: &[f64], y: &[f64], mut partials: DisjointSlice<f64>) {
        static mut W: SharedArray<f64, 8> = SharedArray::UNINIT;
        let gid = thread::index_1d_u32(lc).get();
        // SAFETY: the checked variant reads nothing unchecked.
        let acc = unsafe { thread_dot::<f64, false>(x, y, gid) };
        // SAFETY: as in dot_partials_f32.
        let s = unsafe { block_tree(acc, &raw mut W) };
        let block = thread::blockIdx_x() as usize;
        if thread::threadIdx_x() == 0 && block < partials.len() {
            // SAFETY: as in dot_partials_f32.
            unsafe { *partials.get_unchecked_mut(block) = s };
        }
    }

    #[kernel(launch_context = lc)]
    #[launch_bounds(256)]
    #[launch_contract(domain = 1, coordinates = u32, block = (256, 1, 1))]
    pub fn dot_partials_unchecked_f32(x: &[f32], y: &[f32], mut partials: DisjointSlice<f32>) {
        static mut W: SharedArray<f32, 8> = SharedArray::UNINIT;
        let gid = thread::index_1d_u32(lc).get();
        // SAFETY: the host caller guarantees y.len() >= x.len() (see `thread_dot`).
        let acc = unsafe { thread_dot::<f32, true>(x, y, gid) };
        // SAFETY: as in dot_partials_f32.
        let s = unsafe { block_tree(acc, &raw mut W) };
        let block = thread::blockIdx_x() as usize;
        if thread::threadIdx_x() == 0 && block < partials.len() {
            // SAFETY: as in dot_partials_f32.
            unsafe { *partials.get_unchecked_mut(block) = s };
        }
    }

    #[kernel(launch_context = lc)]
    #[launch_bounds(256)]
    #[launch_contract(domain = 1, coordinates = u32, block = (256, 1, 1))]
    pub fn dot_partials_unchecked_f64(x: &[f64], y: &[f64], mut partials: DisjointSlice<f64>) {
        static mut W: SharedArray<f64, 8> = SharedArray::UNINIT;
        let gid = thread::index_1d_u32(lc).get();
        // SAFETY: the host caller guarantees y.len() >= x.len() (see `thread_dot`).
        let acc = unsafe { thread_dot::<f64, true>(x, y, gid) };
        // SAFETY: as in dot_partials_f32.
        let s = unsafe { block_tree(acc, &raw mut W) };
        let block = thread::blockIdx_x() as usize;
        if thread::threadIdx_x() == 0 && block < partials.len() {
            // SAFETY: as in dot_partials_f32.
            unsafe { *partials.get_unchecked_mut(block) = s };
        }
    }

    /// One block: thread t folds partials[t], partials[t + 256], ... in index
    /// order, then the in-block tree; thread 0 writes out[0].
    #[kernel(launch_context = lc)]
    #[launch_bounds(256)]
    #[launch_contract(domain = 1, coordinates = u32, block = (256, 1, 1))]
    pub fn sum_partials_f32(partials: &[f32], mut out: DisjointSlice<f32>) {
        static mut W: SharedArray<f32, 8> = SharedArray::UNINIT;
        let tid = thread::index_1d_u32(lc).get() as usize;
        let mut acc = 0.0f32;
        let mut i = tid;
        while i < partials.len() {
            acc += partials[i];
            i += 256;
        }
        // SAFETY: as in dot_partials_f32.
        let s = unsafe { block_tree(acc, &raw mut W) };
        if tid == 0 && !out.is_empty() {
            // SAFETY: thread 0 alone writes slot 0, which exists.
            unsafe { *out.get_unchecked_mut(0) = s };
        }
    }

    #[kernel(launch_context = lc)]
    #[launch_bounds(256)]
    #[launch_contract(domain = 1, coordinates = u32, block = (256, 1, 1))]
    pub fn sum_partials_f64(partials: &[f64], mut out: DisjointSlice<f64>) {
        static mut W: SharedArray<f64, 8> = SharedArray::UNINIT;
        let tid = thread::index_1d_u32(lc).get() as usize;
        let mut acc = 0.0f64;
        let mut i = tid;
        while i < partials.len() {
            acc += partials[i];
            i += 256;
        }
        // SAFETY: as in dot_partials_f32.
        let s = unsafe { block_tree(acc, &raw mut W) };
        if tid == 0 && !out.is_empty() {
            // SAFETY: as in sum_partials_f32.
            unsafe { *out.get_unchecked_mut(0) = s };
        }
    }
}
