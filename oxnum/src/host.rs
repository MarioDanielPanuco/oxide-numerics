//! Host layer: device-resident operands, one method per kernel launch, and
//! conjugate gradients composed from them.

use std::fmt;
use std::sync::Arc;

use cuda_core::{
    CudaStream, DeviceBuffer, DeviceCopy, LaunchConfig, LaunchConfig1D, PreparedLaunch,
};

use crate::csr::Csr;
use crate::{Real, kernels};

/// Threads per block of the contract kernels (`dot_partials_*`, `sum_partials_*`).
const BLOCK: u32 = 256;
/// Largest grid dimension N the stencil kernels take: (N+1)² = `h_inv2` is
/// then at most 2²⁴ and exact in f32.
pub const MAX_GRID: usize = 4095;
/// Consecutive iterations without a decrease of ‖r‖₂ after which `cg` stops.
pub const STALL_LIMIT: u32 = 50;

#[derive(Debug, Clone, PartialEq)]
pub enum Error {
    LengthMismatch {
        what: &'static str,
        expected: usize,
        got: usize,
    },
    InvalidCsr(String),
    /// p·Ap ≤ 0, or a dot product was NaN, at this (1-based) iteration.
    /// A norm overflowed or the threshold is not finite, at this iteration
    /// (0 = before the first).
    NonFinite {
        iteration: usize,
    },
    NotPositiveDefinite {
        iteration: usize,
    },
    Driver(String),
}

impl fmt::Display for Error {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Error::LengthMismatch {
                what,
                expected,
                got,
            } => write!(f, "{what}: expected length {expected}, got {got}"),
            Error::InvalidCsr(m) => write!(f, "invalid CSR: {m}"),
            Error::NotPositiveDefinite { iteration } => write!(
                f,
                "p·Ap <= 0 or NaN at iteration {iteration}: the matrix is not symmetric positive definite on the Krylov space"
            ),
            Error::NonFinite { iteration } => write!(
                f,
                "a norm or the stopping threshold is not finite at iteration {iteration}"
            ),
            Error::Driver(m) => write!(f, "CUDA: {m}"),
        }
    }
}

impl std::error::Error for Error {}

pub(crate) fn drv<E: fmt::Debug>(what: &'static str) -> impl Fn(E) -> Error {
    move |err| Error::Driver(format!("{what}: {err:?}"))
}

pub(crate) fn same_len(what: &'static str, expected: usize, got: usize) -> Result<(), Error> {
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

/// 2-D launch shape of the stencil kernels: block (32, 8, 1), grid
/// (⌈n/32⌉, ⌈n/8⌉, 1). x is the column j, so a warp covers 32 consecutive
/// elements of one grid row.
pub fn stencil_launch(n: u32) -> LaunchConfig {
    LaunchConfig {
        grid_dim: (n.div_ceil(32), n.div_ceil(8), 1),
        block_dim: (32, 8, 1),
        shared_mem_bytes: 0,
    }
}

/// What the stencil kernels require of a launch: 1 ≤ n ≤ [`MAX_GRID`] and
/// `u_len == out_len == n²`. No GPU.
pub fn stencil_check(n: u32, u_len: usize, out_len: usize) -> Result<(), Error> {
    let side = n as usize;
    grid_side(side)?;
    same_len("laplace5 u vs n²", side * side, u_len)?;
    same_len("laplace5 out vs n²", side * side, out_len)
}

fn grid_side(side: usize) -> Result<(), Error> {
    if side == 0 || side > MAX_GRID {
        return Err(Error::LengthMismatch {
            what: "stencil grid size must be in 1..=4095",
            expected: side.clamp(1, MAX_GRID),
            got: side,
        });
    }
    Ok(())
}

/// The validation half of [`StencilBackend::new`]: `(n_grid as u32, h_inv2)`
/// with h_inv2 = (n_grid + 1)² rounded to `T`, exact for n_grid ≤
/// [`MAX_GRID`]. Errors outside 1..=`MAX_GRID`. No GPU.
fn stencil_grid<T: Scalar>(n_grid: usize) -> Result<(u32, T), Error> {
    grid_side(n_grid)?;
    Ok((
        n_grid as u32,
        T::from_f64(((n_grid + 1) * (n_grid + 1)) as f64),
    ))
}

/// A scalar the library has kernels for. The dot kernels are concrete per
/// precision (each owns a block-shared scratch array), so the two-stage dot
/// is dispatched here; everything else is generic over [`Real`].
///
/// The prepared-launch types name cuda-oxide's generated marker structs
/// (`__<kernel>_CudaKernel`); a pin bump that renames them fails to compile.
pub trait Scalar: Real + DeviceCopy {
    type DotPrepared;
    type SumPrepared;
    fn prepare_dot(m: &kernels::LoadedModule, blocks: u32) -> Result<Self::DotPrepared, Error>;
    fn prepare_sum(m: &kernels::LoadedModule) -> Result<Self::SumPrepared, Error>;
    fn launch_dot(
        m: &kernels::LoadedModule,
        stream: &Arc<CudaStream>,
        p: &Self::DotPrepared,
        x: &DeviceBuffer<Self>,
        y: &DeviceBuffer<Self>,
        partials: &mut DeviceBuffer<Self>,
    ) -> Result<(), Error>;
    fn launch_sum(
        m: &kernels::LoadedModule,
        stream: &Arc<CudaStream>,
        p: &Self::SumPrepared,
        partials: &DeviceBuffer<Self>,
        out: &mut DeviceBuffer<Self>,
    ) -> Result<(), Error>;
}

macro_rules! impl_scalar {
    ($t:ty, $dot:ident, $sum:ident, $prep_dot:ident, $prep_sum:ident, $dot_marker:ident, $sum_marker:ident) => {
        impl Scalar for $t {
            type DotPrepared = PreparedLaunch<kernels::$dot_marker>;
            type SumPrepared = PreparedLaunch<kernels::$sum_marker>;
            fn prepare_dot(
                m: &kernels::LoadedModule,
                blocks: u32,
            ) -> Result<Self::DotPrepared, Error> {
                m.$prep_dot(LaunchConfig1D::new(blocks, BLOCK, 0))
                    .map_err(drv(concat!("prepare ", stringify!($dot))))
            }
            fn prepare_sum(m: &kernels::LoadedModule) -> Result<Self::SumPrepared, Error> {
                m.$prep_sum(LaunchConfig1D::new(1, BLOCK, 0))
                    .map_err(drv(concat!("prepare ", stringify!($sum))))
            }
            fn launch_dot(
                m: &kernels::LoadedModule,
                stream: &Arc<CudaStream>,
                p: &Self::DotPrepared,
                x: &DeviceBuffer<Self>,
                y: &DeviceBuffer<Self>,
                partials: &mut DeviceBuffer<Self>,
            ) -> Result<(), Error> {
                m.$dot(stream, p, x, y, partials)
                    .map_err(drv(stringify!($dot)))
            }
            fn launch_sum(
                m: &kernels::LoadedModule,
                stream: &Arc<CudaStream>,
                p: &Self::SumPrepared,
                partials: &DeviceBuffer<Self>,
                out: &mut DeviceBuffer<Self>,
            ) -> Result<(), Error> {
                m.$sum(stream, p, partials, out)
                    .map_err(drv(stringify!($sum)))
            }
        }
    };
}

impl_scalar!(
    f32,
    dot_partials_f32,
    sum_partials_f32,
    prepare_dot_partials_f32,
    prepare_sum_partials_f32,
    __dot_partials_f32_CudaKernel,
    __sum_partials_f32_CudaKernel
);
impl_scalar!(
    f64,
    dot_partials_f64,
    sum_partials_f64,
    prepare_dot_partials_f64,
    prepare_sum_partials_f64,
    __dot_partials_f64_CudaKernel,
    __sum_partials_f64_CudaKernel
);

/// Blocks the first dot stage launches for `n` elements: 256 threads, each
/// folding `kernels::DOT_RUN` products.
pub fn dot_blocks(n: usize) -> u32 {
    n.div_ceil(BLOCK as usize * kernels::DOT_RUN) as u32
}

/// Scratch and prepared launches of the two-stage dot for vectors of one length.
pub struct DotWork<T: Scalar> {
    n: usize,
    partials: DeviceBuffer<T>,
    out: DeviceBuffer<T>,
    dot: T::DotPrepared,
    sum: T::SumPrepared,
}

impl<T: Scalar> DotWork<T> {
    pub fn new(ops: &Ops<'_>, n: usize) -> Result<Self, Error> {
        if n == 0 || n > u32::MAX as usize {
            return Err(Error::LengthMismatch {
                what: "dot length must be in 1..=u32::MAX",
                expected: 1,
                got: n,
            });
        }
        let blocks = dot_blocks(n);
        Ok(DotWork {
            n,
            partials: DeviceBuffer::zeroed(&ops.stream, blocks as usize)
                .map_err(drv("partials"))?,
            out: DeviceBuffer::zeroed(&ops.stream, 1).map_err(drv("dot out"))?,
            dot: T::prepare_dot(ops.module, blocks)?,
            sum: T::prepare_sum(ops.module)?,
        })
    }
}

/// A CSR matrix on the device, values rounded to `T`.
pub struct DeviceCsr<T: Scalar> {
    pub n_rows: usize,
    pub n_cols: usize,
    pub nnz: usize,
    row_ptr: DeviceBuffer<u32>,
    col_idx: DeviceBuffer<u32>,
    vals: DeviceBuffer<T>,
}

impl<T: Scalar> DeviceCsr<T> {
    /// The validation half of [`upload`](Self::upload): `Csr::validate`, and
    /// one warp per row must fit a `u32` thread count (32·n_rows ≤ u32::MAX).
    pub fn check(a: &Csr) -> Result<(), Error> {
        if a.n_rows.saturating_mul(32) > u32::MAX as usize {
            return Err(Error::InvalidCsr(format!(
                "n_rows = {}: 32·n_rows exceeds u32::MAX",
                a.n_rows
            )));
        }
        a.validate().map_err(Error::InvalidCsr)
    }

    /// The three device arrays, for a caller that launches its own kernel on them.
    pub fn buffers(&self) -> (&DeviceBuffer<u32>, &DeviceBuffer<u32>, &DeviceBuffer<T>) {
        (&self.row_ptr, &self.col_idx, &self.vals)
    }

    pub fn upload(stream: &Arc<CudaStream>, a: &Csr) -> Result<Self, Error> {
        Self::check(a)?;
        let vals: Vec<T> = a.vals.iter().map(|&v| T::from_f64(v)).collect();
        Ok(DeviceCsr {
            n_rows: a.n_rows,
            n_cols: a.n_cols,
            nnz: a.nnz(),
            row_ptr: DeviceBuffer::from_host(stream, &a.row_ptr).map_err(drv("upload row_ptr"))?,
            col_idx: DeviceBuffer::from_host(stream, &a.col_idx).map_err(drv("upload col_idx"))?,
            vals: DeviceBuffer::from_host(stream, &vals).map_err(drv("upload vals"))?,
        })
    }
}

/// The library's kernels as host calls on one stream.
pub struct Ops<'m> {
    module: &'m kernels::LoadedModule,
    stream: Arc<CudaStream>,
}

impl<'m> Ops<'m> {
    pub fn new(module: &'m kernels::LoadedModule, stream: Arc<CudaStream>) -> Self {
        Ops { module, stream }
    }

    pub fn stream(&self) -> &Arc<CudaStream> {
        &self.stream
    }

    /// y <- alpha·x + y, one fma per element. Errors if lengths differ.
    pub fn axpy<T: Scalar>(
        &self,
        alpha: T,
        x: &DeviceBuffer<T>,
        y: &mut DeviceBuffer<T>,
    ) -> Result<(), Error> {
        same_len("axpy x vs y", y.len(), x.len())?;
        let cfg = LaunchConfig::for_num_elems(y.len() as u32);
        // SAFETY: both buffers hold y.len() elements and are live; y is exclusive.
        unsafe { self.module.axpy::<T>(&self.stream, cfg, alpha, x, y) }.map_err(drv("axpy"))
    }

    /// out <- x. Errors if lengths differ.
    pub fn copy<T: Scalar>(
        &self,
        x: &DeviceBuffer<T>,
        out: &mut DeviceBuffer<T>,
    ) -> Result<(), Error> {
        same_len("copy x vs out", out.len(), x.len())?;
        let cfg = LaunchConfig::for_num_elems(out.len() as u32);
        // SAFETY: as in axpy.
        unsafe { self.module.copy::<T>(&self.stream, cfg, x, out) }.map_err(drv("copy"))
    }

    /// Enqueues both stages of the fixed-order dot; the result is left in
    /// `work` on the device. Errors if lengths differ.
    pub fn dot_launch<T: Scalar>(
        &self,
        x: &DeviceBuffer<T>,
        y: &DeviceBuffer<T>,
        work: &mut DotWork<T>,
    ) -> Result<(), Error> {
        same_len("dot x vs work", work.n, x.len())?;
        same_len("dot y vs work", work.n, y.len())?;
        T::launch_dot(
            self.module,
            &self.stream,
            &work.dot,
            x,
            y,
            &mut work.partials,
        )?;
        T::launch_sum(
            self.module,
            &self.stream,
            &work.sum,
            &work.partials,
            &mut work.out,
        )
    }

    /// Fixed-order two-stage dot, read back to the host: the same bits on
    /// every run for the same inputs. Errors if lengths differ.
    pub fn dot<T: Scalar>(
        &self,
        x: &DeviceBuffer<T>,
        y: &DeviceBuffer<T>,
        work: &mut DotWork<T>,
    ) -> Result<T, Error> {
        self.dot_launch(x, y, work)?;
        Ok(work
            .out
            .to_host_vec(&self.stream)
            .map_err(drv("read dot"))?[0])
    }

    /// y <- A x, checked-indexing kernel, one warp per row.
    pub fn spmv<T: Scalar>(
        &self,
        a: &DeviceCsr<T>,
        x: &DeviceBuffer<T>,
        y: &mut DeviceBuffer<T>,
    ) -> Result<(), Error> {
        same_len("spmv x vs n_cols", a.n_cols, x.len())?;
        same_len("spmv y vs n_rows", a.n_rows, y.len())?;
        let cfg = LaunchConfig::for_num_elems((a.n_rows * 32) as u32);
        // SAFETY: 32 threads per row in blocks of 256, so warps are whole;
        // buffers are live, y is exclusive, lengths checked above.
        unsafe {
            self.module
                .spmv_csr::<T>(&self.stream, cfg, &a.row_ptr, &a.col_idx, &a.vals, x, y)
        }
        .map_err(drv("spmv_csr"))
    }

    /// out <- A_h u on an n × n grid without a stored matrix, `h_inv2` =
    /// (n+1)²: the checked-indexing stencil kernel, one thread per grid
    /// point. Errors unless [`stencil_check`] passes.
    pub fn laplace5<T: Scalar>(
        &self,
        n: u32,
        h_inv2: T,
        u: &DeviceBuffer<T>,
        out: &mut DeviceBuffer<T>,
    ) -> Result<(), Error> {
        stencil_check(n, u.len(), out.len())?;
        let out = cuda_host::RowWidth::new(out, n);
        // SAFETY: both buffers hold n² elements (checked above) and are live;
        // out is exclusive and its row width is n.
        unsafe {
            self.module
                .laplace5::<T>(&self.stream, stencil_launch(n), n, h_inv2, u, out)
        }
        .map_err(drv("laplace5"))
    }

    /// [`laplace5`](Self::laplace5) with the five loads of `u` unchecked on
    /// the device; the same host checks.
    pub fn laplace5_unchecked<T: Scalar>(
        &self,
        n: u32,
        h_inv2: T,
        u: &DeviceBuffer<T>,
        out: &mut DeviceBuffer<T>,
    ) -> Result<(), Error> {
        stencil_check(n, u.len(), out.len())?;
        let out = cuda_host::RowWidth::new(out, n);
        // SAFETY: as in laplace5; u.len() == n² is what the unchecked loads rely on.
        unsafe {
            self.module
                .laplace5_unchecked::<T>(&self.stream, stencil_launch(n), n, h_inv2, u, out)
        }
        .map_err(drv("laplace5_unchecked"))
    }
}

pub struct CgOptions {
    /// Stop when ‖r‖₂ ≤ tol·(norm_a·‖x‖₂ + ‖b‖₂).
    pub tol: f64,
    pub max_iter: usize,
    /// ‖A‖₂ or an upper bound on it.
    pub norm_a: f64,
}

#[derive(Debug, Clone, Copy, PartialEq)]
pub enum CgStop {
    Converged,
    MaxIter,
    Stagnated,
}

#[derive(Debug, Clone, PartialEq)]
pub struct CgOutcome {
    /// Updates of x performed.
    pub iterations: usize,
    pub stop: CgStop,
    /// ‖b − A x‖₂ recomputed on the device in `T` when a stop was considered
    /// (`Converged`, or `Stagnated` by that recomputation); otherwise ‖r‖₂ of
    /// the recursively updated residual.
    pub residual_norm: f64,
}

/// One step of the stopping logic, on f64 copies of the `T` dots: `rr` =
/// r·r after the update, `prev_rr` before it, `p_ap` = p·Ap of this
/// iteration, `threshold` = tol·(norm_a·‖x‖₂ + ‖b‖₂). `stalled` counts
/// consecutive iterations with `rr >= prev_rr`.
fn cg_decide(
    rr: f64,
    prev_rr: f64,
    p_ap: f64,
    threshold: f64,
    stalled: &mut u32,
    iteration: usize,
) -> Result<Option<CgStop>, Error> {
    if rr.is_nan() || p_ap.is_nan() || p_ap <= 0.0 {
        return Err(Error::NotPositiveDefinite { iteration });
    }
    if !rr.is_finite() || !p_ap.is_finite() || !threshold.is_finite() {
        return Err(Error::NonFinite { iteration });
    }
    if rr.sqrt() <= threshold {
        return Ok(Some(CgStop::Converged));
    }
    if rr >= prev_rr {
        *stalled += 1;
    } else {
        *stalled = 0;
    }
    if *stalled >= STALL_LIMIT {
        return Ok(Some(CgStop::Stagnated));
    }
    Ok(None)
}

/// The five launches `cg_with` is written in. The library's own kernels are
/// behind [`OpsBackend`]; the `cg` rung implements this for the nvcc twins so
/// both compilers run the one loop.
pub trait CgBackend<T: Scalar> {
    fn stream(&self) -> &Arc<CudaStream>;
    /// Number of unknowns: the length every vector passed in must have.
    fn dim(&self) -> usize;
    /// y <- A x.
    fn spmv(&mut self, x: &DeviceBuffer<T>, y: &mut DeviceBuffer<T>) -> Result<(), Error>;
    /// y <- alpha·x + y.
    fn axpy(&mut self, alpha: T, x: &DeviceBuffer<T>, y: &mut DeviceBuffer<T>)
    -> Result<(), Error>;
    /// out <- x.
    fn copy(&mut self, x: &DeviceBuffer<T>, out: &mut DeviceBuffer<T>) -> Result<(), Error>;
    /// Enqueues x·y; the value stays on the device until `dot_read`.
    fn dot_launch(&mut self, x: &DeviceBuffer<T>, y: &DeviceBuffer<T>) -> Result<(), Error>;
    /// The value of the last `dot_launch`.
    fn dot_read(&mut self) -> Result<T, Error>;
    fn dot(&mut self, x: &DeviceBuffer<T>, y: &DeviceBuffer<T>) -> Result<T, Error> {
        self.dot_launch(x, y)?;
        self.dot_read()
    }
}

/// [`CgBackend`] on the library's kernels for one matrix.
pub struct OpsBackend<'o, 'm, T: Scalar> {
    ops: &'o Ops<'m>,
    a: &'o DeviceCsr<T>,
    work: DotWork<T>,
}

impl<'o, 'm, T: Scalar> OpsBackend<'o, 'm, T> {
    pub fn new(ops: &'o Ops<'m>, a: &'o DeviceCsr<T>) -> Result<Self, Error> {
        same_len("cg: A must be square", a.n_rows, a.n_cols)?;
        Ok(OpsBackend {
            ops,
            a,
            work: DotWork::new(ops, a.n_rows)?,
        })
    }
}

impl<T: Scalar> CgBackend<T> for OpsBackend<'_, '_, T> {
    fn stream(&self) -> &Arc<CudaStream> {
        &self.ops.stream
    }
    fn dim(&self) -> usize {
        self.a.n_rows
    }
    fn spmv(&mut self, x: &DeviceBuffer<T>, y: &mut DeviceBuffer<T>) -> Result<(), Error> {
        self.ops.spmv(self.a, x, y)
    }
    fn axpy(
        &mut self,
        alpha: T,
        x: &DeviceBuffer<T>,
        y: &mut DeviceBuffer<T>,
    ) -> Result<(), Error> {
        self.ops.axpy(alpha, x, y)
    }
    fn copy(&mut self, x: &DeviceBuffer<T>, out: &mut DeviceBuffer<T>) -> Result<(), Error> {
        self.ops.copy(x, out)
    }
    fn dot_launch(&mut self, x: &DeviceBuffer<T>, y: &DeviceBuffer<T>) -> Result<(), Error> {
        self.ops.dot_launch(x, y, &mut self.work)
    }
    fn dot_read(&mut self) -> Result<T, Error> {
        Ok(self
            .work
            .out
            .to_host_vec(&self.ops.stream)
            .map_err(drv("read dot"))?[0])
    }
}

/// [`CgBackend`] whose `spmv` is `laplace5` on an n_grid × n_grid grid: A_h
/// of spec §5.1 without a stored matrix.
pub struct StencilBackend<'o, 'm, T: Scalar> {
    ops: &'o Ops<'m>,
    n: u32,
    h_inv2: T,
    work: DotWork<T>,
}

impl<'o, 'm, T: Scalar> StencilBackend<'o, 'm, T> {
    /// h_inv2 = `T::from_f64(((n_grid + 1)²) as f64)`. Errors outside
    /// 1..=[`MAX_GRID`].
    pub fn new(ops: &'o Ops<'m>, n_grid: usize) -> Result<Self, Error> {
        let (n, h_inv2) = stencil_grid::<T>(n_grid)?;
        Ok(StencilBackend {
            ops,
            n,
            h_inv2,
            work: DotWork::new(ops, n_grid * n_grid)?,
        })
    }

    /// (n, h_inv2) as passed to the kernel.
    pub fn grid(&self) -> (u32, T) {
        (self.n, self.h_inv2)
    }
}

impl<T: Scalar> CgBackend<T> for StencilBackend<'_, '_, T> {
    fn stream(&self) -> &Arc<CudaStream> {
        &self.ops.stream
    }
    fn dim(&self) -> usize {
        self.n as usize * self.n as usize
    }
    fn spmv(&mut self, x: &DeviceBuffer<T>, y: &mut DeviceBuffer<T>) -> Result<(), Error> {
        self.ops.laplace5(self.n, self.h_inv2, x, y)
    }
    fn axpy(
        &mut self,
        alpha: T,
        x: &DeviceBuffer<T>,
        y: &mut DeviceBuffer<T>,
    ) -> Result<(), Error> {
        self.ops.axpy(alpha, x, y)
    }
    fn copy(&mut self, x: &DeviceBuffer<T>, out: &mut DeviceBuffer<T>) -> Result<(), Error> {
        self.ops.copy(x, out)
    }
    fn dot_launch(&mut self, x: &DeviceBuffer<T>, y: &DeviceBuffer<T>) -> Result<(), Error> {
        self.ops.dot_launch(x, y, &mut self.work)
    }
    fn dot_read(&mut self) -> Result<T, Error> {
        Ok(self
            .work
            .out
            .to_host_vec(&self.ops.stream)
            .map_err(drv("read dot"))?[0])
    }
}

/// Unpreconditioned conjugate gradients for A x = b, A symmetric positive
/// definite, starting from the `x` passed in (pass zeros for x₀ = 0).
///
/// Per iteration: one spmv, three dots (p·Ap, r·r, x·x), three axpys and one
/// copy (the direction update p <- r + β p is a copy of r followed by an axpy
/// into it). Scalars α, β are formed on the host in f64 from the `T` dots and
/// rounded to `T`; for f32 that equals the f32 quotient.
///
/// A stop is considered when the recursively updated residual satisfies
/// ‖r‖₂ ≤ tol·(norm_a·‖x‖₂ + ‖b‖₂); b − A x is then recomputed on the device in
/// `T` and the result is `Converged` if it meets the same bound (the normwise
/// backward error of x) and `Stagnated` if it does not (tol is below what `T`
/// reaches). Also `Stagnated` when ‖r‖₂ has
/// not decreased for [`STALL_LIMIT`] consecutive iterations; `MaxIter`
/// otherwise. `Err(Error::NotPositiveDefinite)` if p·Ap ≤ 0 or a dot is NaN;
/// `Err(Error::NonFinite)` if a norm overflows. After an error x holds the
/// iterate reached, which for a NaN or overflow in r·r includes that step.
///
/// Every dot is the fixed-order two-stage reduction, so two solves of the
/// same inputs on the same binary take the same iterations and return the
/// same bits.
pub fn cg<T: Scalar>(
    ops: &Ops<'_>,
    a: &DeviceCsr<T>,
    b: &DeviceBuffer<T>,
    x: &mut DeviceBuffer<T>,
    opts: &CgOptions,
) -> Result<CgOutcome, Error> {
    same_len("cg b vs n_rows", a.n_rows, b.len())?;
    same_len("cg x vs n_cols", a.n_cols, x.len())?;
    cg_with(&mut OpsBackend::new(ops, a)?, b, x, opts)
}

/// [`cg`] over any [`CgBackend`]; `b` and `x` must have the backend's length.
pub fn cg_with<T: Scalar, B: CgBackend<T>>(
    be: &mut B,
    b: &DeviceBuffer<T>,
    x: &mut DeviceBuffer<T>,
    opts: &CgOptions,
) -> Result<CgOutcome, Error> {
    same_len("cg b vs backend", be.dim(), b.len())?;
    same_len("cg x vs backend", be.dim(), x.len())?;
    let m = b.len();
    let stream = be.stream().clone();
    let zeros = |what| DeviceBuffer::<T>::zeroed(&stream, m).map_err(drv(what));
    let (mut r, mut p, mut ap, mut z) = (zeros("r")?, zeros("p")?, zeros("Ap")?, zeros("z")?);
    let minus = |v: f64| T::from_f64(-v);

    // r = b − A x, p = r.
    be.copy(b, &mut r)?;
    be.spmv(x, &mut ap)?;
    be.axpy(minus(1.0), &ap, &mut r)?;
    be.copy(&r, &mut p)?;

    let b_norm = be.dot(b, b)?.to_f64().sqrt();
    let threshold = |x_norm: f64| opts.tol * (opts.norm_a * x_norm + b_norm);
    let mut rr = be.dot(&r, &r)?.to_f64();
    let x_norm0 = be.dot(x, x)?.to_f64().sqrt();
    if !(b_norm.is_finite() && x_norm0.is_finite()) || rr.is_infinite() {
        return Err(Error::NonFinite { iteration: 0 });
    }
    if rr.is_nan() {
        return Err(Error::NotPositiveDefinite { iteration: 0 });
    }
    if rr.sqrt() <= threshold(x_norm0) {
        return Ok(CgOutcome {
            iterations: 0,
            stop: CgStop::Converged,
            residual_norm: rr.sqrt(),
        });
    }

    let mut stalled = 0u32;
    for k in 1..=opts.max_iter {
        be.spmv(&p, &mut ap)?;
        let p_ap = be.dot(&p, &ap)?.to_f64();
        if p_ap.is_nan() || p_ap <= 0.0 {
            return Err(Error::NotPositiveDefinite { iteration: k });
        }
        let alpha = rr / p_ap;
        be.axpy(T::from_f64(alpha), &p, x)?;
        be.axpy(minus(alpha), &ap, &mut r)?;
        let rr_new = be.dot(&r, &r)?.to_f64();
        let x_norm = be.dot(x, x)?.to_f64().sqrt();
        let limit = threshold(x_norm);
        if let Some(stop) = cg_decide(rr_new, rr, p_ap, limit, &mut stalled, k)? {
            if stop != CgStop::Converged {
                return Ok(CgOutcome {
                    iterations: k,
                    stop,
                    residual_norm: rr_new.sqrt(),
                });
            }
            // The recursive residual met the threshold. It drifts from
            // b − A x by rounding and keeps shrinking after the true residual
            // has stalled, so recompute the true one (in T, on the device)
            // and let that decide.
            be.copy(b, &mut z)?;
            be.spmv(x, &mut ap)?;
            be.axpy(minus(1.0), &ap, &mut z)?;
            let true_norm = be.dot(&z, &z)?.to_f64().sqrt();
            if !true_norm.is_finite() {
                return Err(Error::NonFinite { iteration: k });
            }
            return Ok(CgOutcome {
                iterations: k,
                stop: if true_norm <= limit {
                    CgStop::Converged
                } else {
                    CgStop::Stagnated
                },
                residual_norm: true_norm,
            });
        }
        let beta = rr_new / rr;
        be.copy(&r, &mut z)?;
        be.axpy(T::from_f64(beta), &p, &mut z)?;
        std::mem::swap(&mut p, &mut z);
        rr = rr_new;
    }
    Ok(CgOutcome {
        iterations: opts.max_iter,
        stop: CgStop::MaxIter,
        residual_norm: rr.sqrt(),
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    fn nonpd(r: Result<Option<CgStop>, Error>, iteration: usize) -> bool {
        r == Err(Error::NotPositiveDefinite { iteration })
    }

    #[test]
    fn cg_rejects_non_positive_curvature() {
        for p_ap in [0.0, -1.0] {
            let mut stalled = 0;
            assert!(nonpd(cg_decide(1.0, 2.0, p_ap, 1e-6, &mut stalled, 7), 7));
        }
    }

    #[test]
    fn cg_rejects_nan() {
        let mut stalled = 0;
        assert!(nonpd(
            cg_decide(f64::NAN, 2.0, 1.0, 1e-6, &mut stalled, 3),
            3
        ));
        assert!(nonpd(
            cg_decide(1.0, 2.0, f64::NAN, 1e-6, &mut stalled, 4),
            4
        ));
    }

    #[test]
    fn cg_rejects_non_finite_norms() {
        let nonfinite =
            |r: Result<Option<CgStop>, Error>| r == Err(Error::NonFinite { iteration: 5 });
        let mut stalled = 0;
        // An overflowed r·r, p·Ap or threshold must not compare as converged.
        assert!(nonfinite(cg_decide(
            f64::INFINITY,
            2.0,
            1.0,
            f64::INFINITY,
            &mut stalled,
            5
        )));
        assert!(nonfinite(cg_decide(
            1.0,
            2.0,
            f64::INFINITY,
            1e-6,
            &mut stalled,
            5
        )));
        assert!(nonfinite(cg_decide(
            1.0,
            2.0,
            1.0,
            f64::INFINITY,
            &mut stalled,
            5
        )));
        assert!(nonfinite(cg_decide(
            1.0,
            2.0,
            1.0,
            f64::NAN,
            &mut stalled,
            5
        )));
    }

    #[test]
    fn cg_reports_stagnation() {
        let mut stalled = 0;
        for k in 1..STALL_LIMIT {
            assert_eq!(
                cg_decide(4.0, 4.0, 1.0, 1e-6, &mut stalled, k as usize),
                Ok(None),
                "call {k}"
            );
        }
        assert_eq!(
            cg_decide(4.0, 4.0, 1.0, 1e-6, &mut stalled, 50),
            Ok(Some(CgStop::Stagnated))
        );
    }

    #[test]
    fn cg_stall_count_resets_on_a_decrease() {
        let mut stalled = STALL_LIMIT - 1;
        assert_eq!(cg_decide(3.0, 4.0, 1.0, 1e-6, &mut stalled, 9), Ok(None));
        assert_eq!(stalled, 0);
    }

    #[test]
    fn cg_converges_at_threshold() {
        let mut stalled = 0;
        // sqrt(rr) == threshold counts as converged; just above does not.
        assert_eq!(
            cg_decide(4.0, 9.0, 1.0, 2.0, &mut stalled, 1),
            Ok(Some(CgStop::Converged))
        );
        assert_eq!(cg_decide(4.0, 9.0, 1.0, 1.999, &mut stalled, 1), Ok(None));
    }

    #[test]
    fn device_csr_rejects_invalid_structure() {
        let good = Csr {
            n_rows: 2,
            n_cols: 2,
            row_ptr: vec![0, 1, 2],
            col_idx: vec![0, 1],
            vals: vec![1.0, 1.0],
        };
        assert_eq!(DeviceCsr::<f32>::check(&good), Ok(()));
        let mut broken = good.clone();
        broken.col_idx[1] = 5;
        assert!(
            matches!(DeviceCsr::<f64>::check(&broken), Err(Error::InvalidCsr(m)) if m.contains("n_cols"))
        );
        // One warp per row: 32·n_rows threads must fit the u32 launch size.
        let huge = Csr {
            n_rows: (u32::MAX as usize) / 32 + 1,
            n_cols: 1,
            row_ptr: Vec::new(),
            col_idx: Vec::new(),
            vals: Vec::new(),
        };
        assert!(
            matches!(DeviceCsr::<f32>::check(&huge), Err(Error::InvalidCsr(m)) if m.contains("u32"))
        );
    }

    #[test]
    fn stencil_check_accepts_matching_lengths() {
        assert_eq!(stencil_check(1, 1, 1), Ok(()));
        assert_eq!(stencil_check(64, 4096, 4096), Ok(()));
        assert_eq!(stencil_check(4095, 4095 * 4095, 4095 * 4095), Ok(()));
        assert_eq!(MAX_GRID, 4095);
    }

    #[test]
    fn stencil_check_rejects_zero_and_oversize_grid() {
        assert!(matches!(
            stencil_check(0, 0, 0),
            Err(Error::LengthMismatch { .. })
        ));
        assert!(matches!(
            stencil_check(4096, 4096 * 4096, 4096 * 4096),
            Err(Error::LengthMismatch { .. })
        ));
    }

    #[test]
    fn stencil_check_rejects_wrong_lengths() {
        assert!(matches!(
            stencil_check(64, 4095, 4096),
            Err(Error::LengthMismatch {
                expected: 4096,
                got: 4095,
                ..
            })
        ));
        assert!(matches!(
            stencil_check(64, 4096, 4097),
            Err(Error::LengthMismatch {
                expected: 4096,
                got: 4097,
                ..
            })
        ));
    }

    #[test]
    fn stencil_launch_covers_the_grid() {
        let c = stencil_launch(100);
        assert_eq!(
            (c.grid_dim, c.block_dim, c.shared_mem_bytes),
            ((4, 13, 1), (32, 8, 1), 0)
        );
        // A side that is a multiple of the block needs no extra block; one
        // point still gets one.
        assert_eq!(stencil_launch(64).grid_dim, (2, 8, 1));
        assert_eq!(stencil_launch(1).grid_dim, (1, 1, 1));
    }

    #[test]
    fn stencil_grid_is_exact_and_bounded() {
        assert_eq!(stencil_grid::<f32>(64), Ok((64, 4225.0)));
        assert_eq!(stencil_grid::<f32>(4095), Ok((4095, 16_777_216.0)));
        assert_eq!(stencil_grid::<f64>(1), Ok((1, 4.0)));
        assert!(matches!(
            stencil_grid::<f64>(0),
            Err(Error::LengthMismatch { .. })
        ));
        assert!(matches!(
            stencil_grid::<f32>(4096),
            Err(Error::LengthMismatch { .. })
        ));
    }
}
