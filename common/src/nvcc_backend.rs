//! [`CgBackend`] on the nvcc twins of the library kernels, so the host loops
//! written over that trait (`oxnum::host::cg_with`, `oxnum::rk4::rk4_step`)
//! run unchanged on either compiler's kernels.

use std::ffi::c_void;
use std::sync::Arc;

use cuda_core::{CudaFunction, CudaModule, CudaStream, DeviceBuffer, LaunchConfig};
use oxnum::host::{self, CgBackend, DeviceCsr, Error, Scalar};

use crate::harness::launch_raw;

/// Threads per block of the 1-D launches, as in `oxnum::host`.
const BLOCK: u32 = 256;

fn e<E: std::fmt::Debug>(what: &'static str) -> impl Fn(E) -> String {
    move |err| format!("{what}: {err:?}")
}

fn drv<E: std::fmt::Debug>(what: &'static str) -> impl Fn(E) -> Error {
    move |err| Error::Driver(format!("{what}: {err:?}"))
}

/// The length guard every launch runs first: a raw-pointer launch is only in
/// bounds when each vector has the operator's dimension.
fn need(what: &'static str, expected: usize, got: usize) -> Result<(), Error> {
    if expected == got {
        Ok(())
    } else {
        Err(Error::LengthMismatch {
            what,
            expected,
            got,
        })
    }
}

/// The operator behind [`NvccBackend`]'s `spmv`.
pub enum NvccOp<'a, T: Scalar> {
    /// y <- A x through the `spmv_csr_<T>` entry.
    Csr(&'a DeviceCsr<T>),
    /// y <- A_h x on an n × n grid through the `laplace5_<T>` entry, launched
    /// with `oxnum::host::stencil_launch(n)`; `h_inv2` = (n+1)².
    Stencil { n: u32, h_inv2: T },
}

impl<T: Scalar> NvccOp<'_, T> {
    /// Stem of the nvcc entry this operator launches.
    fn entry(&self) -> &'static str {
        match self {
            NvccOp::Csr(_) => "spmv_csr",
            NvccOp::Stencil { .. } => "laplace5",
        }
    }

    /// (rows, columns) of the operator.
    fn shape(&self) -> (usize, usize) {
        match self {
            NvccOp::Csr(a) => (a.n_rows, a.n_cols),
            NvccOp::Stencil { n, .. } => {
                let m = *n as usize * *n as usize;
                (m, m)
            }
        }
    }
}

/// [`CgBackend`] on the nvcc twins, same launch geometry as `oxnum::host::Ops`.
pub struct NvccBackend<'a, T: Scalar> {
    stream: &'a Arc<CudaStream>,
    op: NvccOp<'a, T>,
    f_axpy: CudaFunction,
    f_copy: CudaFunction,
    f_op: CudaFunction,
    f_dot: CudaFunction,
    f_sum: CudaFunction,
    partials: DeviceBuffer<T>,
    out: DeviceBuffer<T>,
}

impl<'a, T: Scalar> NvccBackend<'a, T> {
    /// Loads `axpy_<T>`, `copy_<T>`, `dot_partials_<T>`, `sum_partials_<T>`
    /// and the operator's entry from `nv`.
    pub fn new(
        nv: &Arc<CudaModule>,
        stream: &'a Arc<CudaStream>,
        op: NvccOp<'a, T>,
    ) -> Result<Self, String> {
        let load = |stem: &str| {
            nv.load_function(&format!("{stem}_{}", T::NAME))
                .map_err(e("load nvcc entry"))
        };
        if let NvccOp::Stencil { n, .. } = &op {
            let m = *n as usize * *n as usize;
            host::stencil_check(*n, m, m).map_err(|err| format!("nvcc stencil backend: {err}"))?;
        }
        let blocks = host::dot_blocks(op.shape().0) as usize;
        Ok(NvccBackend {
            stream,
            f_axpy: load("axpy")?,
            f_copy: load("copy")?,
            f_op: load(op.entry())?,
            f_dot: load("dot_partials")?,
            f_sum: load("sum_partials")?,
            partials: DeviceBuffer::zeroed(stream, blocks).map_err(e("partials"))?,
            out: DeviceBuffer::zeroed(stream, 1).map_err(e("dot out"))?,
            op,
        })
    }
}

impl<T: Scalar> CgBackend<T> for NvccBackend<'_, T> {
    fn dim(&self) -> usize {
        self.op.shape().0
    }
    fn stream(&self) -> &Arc<CudaStream> {
        self.stream
    }
    fn spmv(&mut self, x: &DeviceBuffer<T>, y: &mut DeviceBuffer<T>) -> Result<(), Error> {
        let (n_rows, n_cols) = self.op.shape();
        need("nvcc spmv x", n_cols, x.len())?;
        need("nvcc spmv y", n_rows, y.len())?;
        match &self.op {
            NvccOp::Csr(a) => {
                let (row_ptr, col_idx, vals) = a.buffers();
                let rows = a.n_rows as u32;
                // SAFETY: one warp per row in blocks of 256; five pointers then the
                // row count; x has n_cols and y n_rows elements (checked above).
                unsafe {
                    launch_raw(
                        &self.f_op,
                        self.stream,
                        (rows * 32).div_ceil(BLOCK),
                        BLOCK,
                        &[
                            row_ptr.cu_deviceptr(),
                            col_idx.cu_deviceptr(),
                            vals.cu_deviceptr(),
                            x.cu_deviceptr(),
                            y.cu_deviceptr(),
                        ],
                        &[rows],
                    )
                }
                .map_err(drv("nvcc spmv_csr"))
            }
            NvccOp::Stencil { n, h_inv2 } => {
                let (mut up, mut outp) = (x.cu_deviceptr(), y.cu_deviceptr());
                let (mut h, mut nn) = (*h_inv2, *n);
                let mut params = [
                    &mut up as *mut _ as *mut c_void,
                    &mut outp as *mut _ as *mut c_void,
                    &mut h as *mut T as *mut c_void,
                    &mut nn as *mut _ as *mut c_void,
                ];
                let cfg = host::stencil_launch(*n);
                // SAFETY: the entry takes (const T*, T*, T, unsigned); x and y
                // hold n² elements (checked above) and the kernel writes only
                // points with i, j < n.
                unsafe {
                    cuda_core::launch_kernel_on_stream(
                        &self.f_op,
                        cfg.grid_dim,
                        cfg.block_dim,
                        cfg.shared_mem_bytes,
                        self.stream,
                        &mut params,
                    )
                }
                .map_err(drv("nvcc laplace5"))
            }
        }
    }
    fn axpy(
        &mut self,
        alpha: T,
        x: &DeviceBuffer<T>,
        y: &mut DeviceBuffer<T>,
    ) -> Result<(), Error> {
        need("nvcc axpy x vs y", y.len(), x.len())?;
        let n = y.len() as u32;
        let mut alpha = alpha;
        let (mut xp, mut yp, mut nn) = (x.cu_deviceptr(), y.cu_deviceptr(), n);
        let mut params = [
            &mut alpha as *mut T as *mut c_void,
            &mut xp as *mut _ as *mut c_void,
            &mut yp as *mut _ as *mut c_void,
            &mut nn as *mut _ as *mut c_void,
        ];
        let cfg = LaunchConfig::for_num_elems(n);
        // SAFETY: the entry takes (T, const T*, T*, unsigned); both buffers
        // hold n elements.
        unsafe {
            cuda_core::launch_kernel_on_stream(
                &self.f_axpy,
                cfg.grid_dim,
                cfg.block_dim,
                cfg.shared_mem_bytes,
                self.stream,
                &mut params,
            )
        }
        .map_err(drv("nvcc axpy"))
    }
    fn copy(&mut self, x: &DeviceBuffer<T>, out: &mut DeviceBuffer<T>) -> Result<(), Error> {
        need("nvcc copy x vs out", out.len(), x.len())?;
        let n = out.len() as u32;
        // SAFETY: two pointers then the element count; both hold n elements.
        unsafe {
            launch_raw(
                &self.f_copy,
                self.stream,
                n.div_ceil(BLOCK),
                BLOCK,
                &[x.cu_deviceptr(), out.cu_deviceptr()],
                &[n],
            )
        }
        .map_err(drv("nvcc copy"))
    }
    fn dot_launch(&mut self, x: &DeviceBuffer<T>, y: &DeviceBuffer<T>) -> Result<(), Error> {
        let dim = self.op.shape().0;
        need("nvcc dot x", dim, x.len())?;
        need("nvcc dot y", dim, y.len())?;
        let (n, nb) = (x.len() as u32, self.partials.len() as u32);
        // SAFETY: (x, y, partials, n, nb) then (partials, out, nb); x and y
        // hold n elements, partials nb, out one.
        unsafe {
            launch_raw(
                &self.f_dot,
                self.stream,
                nb,
                BLOCK,
                &[
                    x.cu_deviceptr(),
                    y.cu_deviceptr(),
                    self.partials.cu_deviceptr(),
                ],
                &[n, nb],
            )
            .map_err(drv("nvcc dot_partials"))?;
            launch_raw(
                &self.f_sum,
                self.stream,
                1,
                BLOCK,
                &[self.partials.cu_deviceptr(), self.out.cu_deviceptr()],
                &[nb],
            )
        }
        .map_err(drv("nvcc sum_partials"))
    }
    fn dot_read(&mut self) -> Result<T, Error> {
        Ok(self.out.to_host_vec(self.stream).map_err(drv("read dot"))?[0])
    }
}
