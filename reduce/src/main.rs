//! reduce rung: dot products and norm2 (rung-2 spec §5.3).
//!
//! Run from this directory: `cargo oxide run -- --sizes 1048576 --precision both`

use std::ffi::c_void;
use std::sync::Arc;

use cuda_core::LaunchConfig;
use cuda_core::LaunchConfig1D;
use cuda_core::launch_kernel_on_stream;
use cuda_core::{CudaContext, CudaFunction, CudaStream, DeviceBuffer};
use cuda_device::atomic::{DeviceAtomicF32, DeviceAtomicF64};
use cuda_device::{SharedArray, cuda_module, kernel, launch_bounds, launch_contract, thread};
use oxnum::kernels;
use oxnum_real::Real;

use common::bounds::{DOT_BLOCK, DOT_RUN, dot_allowed, dot_atomic_depth, dot_depth};
use common::harness::{self, Args, Compiler, RunContext, Rung, Setup};
use common::refs::{dot_device_order, dot_ref, sum_abs_products};
use common::report::Row;
use common::timing::time_launches;

/// The atomic dot stays in the rung. Placed in `oxnum`, it failed to build
/// at cuda-oxide 6450374d9 with "Unsupported construct: atomic ordering must
/// be a compile-time constant (a literal AtomicOrdering variant)". The cause
/// is not the crate boundary: `oxnum` is also compiled as a build-dependency
/// (`common` depends on it, and the rungs' build scripts use `common`) at
/// opt-level 0, and at opt-level 0 device codegen rejects the atomic ordering
/// as non-constant. The same kernel compiles in a library built at opt-level
/// 3 without `-C incremental`. Moving `dot_atomic_*` into `oxnum` is
/// therefore possible now; it was not done (spec §9, milestone 4;
/// NVIDIA/cuda-rust#2033).
#[cuda_module]
mod atomic_kernels {
    use super::*;
    use oxnum::kernels::{block_tree, thread_dot};

    #[kernel(launch_context = lc)]
    #[launch_bounds(256)]
    #[launch_contract(domain = 1, coordinates = u32, block = (256, 1, 1))]
    pub fn dot_atomic_f32(x: &[f32], y: &[f32], out: &[DeviceAtomicF32]) {
        static mut W: SharedArray<f32, 8> = SharedArray::UNINIT;
        let gid = thread::index_1d_u32(lc).get();
        // SAFETY: the checked variant reads nothing unchecked.
        let acc = unsafe { thread_dot::<f32, false>(x, y, gid) };
        // SAFETY: as in dot_partials_f32.
        let s = unsafe { block_tree(acc, &raw mut W) };
        if thread::threadIdx_x() == 0 {
            <f32 as Real>::atomic_add(&out[0], s);
        }
    }

    #[kernel(launch_context = lc)]
    #[launch_bounds(256)]
    #[launch_contract(domain = 1, coordinates = u32, block = (256, 1, 1))]
    pub fn dot_atomic_f64(x: &[f64], y: &[f64], out: &[DeviceAtomicF64]) {
        static mut W: SharedArray<f64, 8> = SharedArray::UNINIT;
        let gid = thread::index_1d_u32(lc).get();
        // SAFETY: the checked variant reads nothing unchecked.
        let acc = unsafe { thread_dot::<f64, false>(x, y, gid) };
        // SAFETY: as in dot_partials_f32.
        let s = unsafe { block_tree(acc, &raw mut W) };
        if thread::threadIdx_x() == 0 {
            <f64 as Real>::atomic_add(&out[0], s);
        }
    }
}

const DEFAULT_SIZES: &[usize] = &[1 << 20, 1 << 22, 1 << 24];
const BLOCK: u32 = 256;
const REF_PTX: &str = include_str!(concat!(env!("OUT_DIR"), "/ref.ptx"));

/// Deterministic inputs in [-1, 1] with different periods (same as saxpy).
fn inputs(n: usize) -> (Vec<f64>, Vec<f64>) {
    let x: Vec<f64> = (0..n).map(|i| ((i % 1000) as f64) / 500.0 - 1.0).collect();
    let y: Vec<f64> = (0..n).map(|i| ((i % 777) as f64) / 388.5 - 1.0).collect();
    (x, y)
}

fn to_t<T: Real>(v: &[f64]) -> Vec<T> {
    v.iter().map(|&e| T::from_f64(e)).collect()
}

fn blocks_for(n: usize) -> u32 {
    n.div_ceil(BLOCK as usize * DOT_RUN) as u32
}

type Launch<'a, T> = Box<
    dyn Fn(
            &Arc<CudaStream>,
            &DeviceBuffer<T>,
            &DeviceBuffer<T>,
            &mut DeviceBuffer<T>,
        ) -> Result<(), String>
        + 'a,
>;
type AtomicLaunch<'a, T> = Box<
    dyn Fn(
            &Arc<CudaStream>,
            &DeviceBuffer<T>,
            &DeviceBuffer<T>,
            &DeviceBuffer<<T as Real>::Atomic>,
        ) -> Result<(), String>
        + 'a,
>;
type SumLaunch<'a, T> = Box<
    dyn Fn(&Arc<CudaStream>, &DeviceBuffer<T>, &mut DeviceBuffer<T>) -> Result<(), String> + 'a,
>;

fn e<E: std::fmt::Debug>(what: &'static str) -> impl Fn(E) -> String {
    move |err| format!("{what}: {err:?}")
}

/// The monomorphic oxide entries behind one generic host interface. Each
/// constructor prepares the contract launch once (outside any timed loop) and
/// returns a closure that fires it.
trait ReduceKernels: Real + cuda_core::DeviceCopy {
    fn dot_partials<'a>(
        m: &'a kernels::LoadedModule,
        n: usize,
        unchecked: bool,
    ) -> Result<Launch<'a, Self>, String>;
    fn dot_atomic<'a>(
        m: &'a atomic_kernels::LoadedModule,
        n: usize,
    ) -> Result<AtomicLaunch<'a, Self>, String>;
    fn sum_partials<'a>(m: &'a kernels::LoadedModule) -> Result<SumLaunch<'a, Self>, String>;
    fn atomic_buffer(stream: &Arc<CudaStream>) -> Result<DeviceBuffer<Self::Atomic>, String>;
    /// `wrap_elem`/`peel_elem` consume the buffer, so these take and return it.
    fn zero_atomic(
        buf: DeviceBuffer<Self::Atomic>,
        stream: &Arc<CudaStream>,
    ) -> Result<DeviceBuffer<Self::Atomic>, String>;
    fn read_atomic(
        buf: DeviceBuffer<Self::Atomic>,
        stream: &Arc<CudaStream>,
    ) -> Result<(Self, DeviceBuffer<Self::Atomic>), String>;
    /// ptxas symbol of the oxide entry on the dot_partials / dot_atomic rows.
    fn dot_partials_symbol(unchecked: bool) -> &'static str;
    fn dot_atomic_symbol() -> &'static str;
}

impl ReduceKernels for f32 {
    fn dot_partials<'a>(
        m: &'a kernels::LoadedModule,
        n: usize,
        unchecked: bool,
    ) -> Result<Launch<'a, Self>, String> {
        let cfg = LaunchConfig1D::new(blocks_for(n), BLOCK, 0);
        if unchecked {
            let p = m
                .prepare_dot_partials_unchecked_f32(cfg)
                .map_err(e("prepare dot_partials_unchecked_f32"))?;
            Ok(Box::new(move |s, x, y, out| {
                assert_eq!(x.len(), y.len(), "dot_partials: x and y lengths differ");
                m.dot_partials_unchecked_f32(s, &p, x, y, out)
                    .map_err(e("dot_partials_unchecked_f32"))
            }))
        } else {
            let p = m
                .prepare_dot_partials_f32(cfg)
                .map_err(e("prepare dot_partials_f32"))?;
            Ok(Box::new(move |s, x, y, out| {
                assert_eq!(x.len(), y.len(), "dot_partials: x and y lengths differ");
                m.dot_partials_f32(s, &p, x, y, out)
                    .map_err(e("dot_partials_f32"))
            }))
        }
    }
    fn dot_atomic<'a>(
        m: &'a atomic_kernels::LoadedModule,
        n: usize,
    ) -> Result<AtomicLaunch<'a, Self>, String> {
        let p = m
            .prepare_dot_atomic_f32(LaunchConfig1D::new(blocks_for(n), BLOCK, 0))
            .map_err(e("prepare dot_atomic_f32"))?;
        Ok(Box::new(move |s, x, y, out| {
            m.dot_atomic_f32(s, &p, x, y, out)
                .map_err(e("dot_atomic_f32"))
        }))
    }
    fn sum_partials<'a>(m: &'a kernels::LoadedModule) -> Result<SumLaunch<'a, Self>, String> {
        let p = m
            .prepare_sum_partials_f32(LaunchConfig1D::new(1, BLOCK, 0))
            .map_err(e("prepare sum_partials_f32"))?;
        Ok(Box::new(move |s, partials, out| {
            m.sum_partials_f32(s, &p, partials, out)
                .map_err(e("sum_partials_f32"))
        }))
    }
    fn atomic_buffer(stream: &Arc<CudaStream>) -> Result<DeviceBuffer<Self::Atomic>, String> {
        Ok(DeviceBuffer::<f32>::zeroed(stream, 1)
            .map_err(e("zeroed"))?
            .wrap_elem::<DeviceAtomicF32>())
    }
    fn zero_atomic(
        buf: DeviceBuffer<Self::Atomic>,
        stream: &Arc<CudaStream>,
    ) -> Result<DeviceBuffer<Self::Atomic>, String> {
        let mut plain = buf.peel_elem::<f32>();
        plain
            .copy_from_host(stream, &[0.0f32])
            .map_err(e("zero atomic"))?;
        Ok(plain.wrap_elem())
    }
    fn read_atomic(
        buf: DeviceBuffer<Self::Atomic>,
        stream: &Arc<CudaStream>,
    ) -> Result<(Self, DeviceBuffer<Self::Atomic>), String> {
        let plain = buf.peel_elem::<f32>();
        let v = plain.to_host_vec(stream).map_err(e("read atomic"))?[0];
        Ok((v, plain.wrap_elem()))
    }
    fn dot_partials_symbol(unchecked: bool) -> &'static str {
        if unchecked {
            "dot_partials_unchecked_f32"
        } else {
            "dot_partials_f32"
        }
    }
    fn dot_atomic_symbol() -> &'static str {
        "dot_atomic_f32"
    }
}

impl ReduceKernels for f64 {
    fn dot_partials<'a>(
        m: &'a kernels::LoadedModule,
        n: usize,
        unchecked: bool,
    ) -> Result<Launch<'a, Self>, String> {
        let cfg = LaunchConfig1D::new(blocks_for(n), BLOCK, 0);
        if unchecked {
            let p = m
                .prepare_dot_partials_unchecked_f64(cfg)
                .map_err(e("prepare dot_partials_unchecked_f64"))?;
            Ok(Box::new(move |s, x, y, out| {
                assert_eq!(x.len(), y.len(), "dot_partials: x and y lengths differ");
                m.dot_partials_unchecked_f64(s, &p, x, y, out)
                    .map_err(e("dot_partials_unchecked_f64"))
            }))
        } else {
            let p = m
                .prepare_dot_partials_f64(cfg)
                .map_err(e("prepare dot_partials_f64"))?;
            Ok(Box::new(move |s, x, y, out| {
                assert_eq!(x.len(), y.len(), "dot_partials: x and y lengths differ");
                m.dot_partials_f64(s, &p, x, y, out)
                    .map_err(e("dot_partials_f64"))
            }))
        }
    }
    fn dot_atomic<'a>(
        m: &'a atomic_kernels::LoadedModule,
        n: usize,
    ) -> Result<AtomicLaunch<'a, Self>, String> {
        let p = m
            .prepare_dot_atomic_f64(LaunchConfig1D::new(blocks_for(n), BLOCK, 0))
            .map_err(e("prepare dot_atomic_f64"))?;
        Ok(Box::new(move |s, x, y, out| {
            m.dot_atomic_f64(s, &p, x, y, out)
                .map_err(e("dot_atomic_f64"))
        }))
    }
    fn sum_partials<'a>(m: &'a kernels::LoadedModule) -> Result<SumLaunch<'a, Self>, String> {
        let p = m
            .prepare_sum_partials_f64(LaunchConfig1D::new(1, BLOCK, 0))
            .map_err(e("prepare sum_partials_f64"))?;
        Ok(Box::new(move |s, partials, out| {
            m.sum_partials_f64(s, &p, partials, out)
                .map_err(e("sum_partials_f64"))
        }))
    }
    fn atomic_buffer(stream: &Arc<CudaStream>) -> Result<DeviceBuffer<Self::Atomic>, String> {
        Ok(DeviceBuffer::<f64>::zeroed(stream, 1)
            .map_err(e("zeroed"))?
            .wrap_elem::<DeviceAtomicF64>())
    }
    fn zero_atomic(
        buf: DeviceBuffer<Self::Atomic>,
        stream: &Arc<CudaStream>,
    ) -> Result<DeviceBuffer<Self::Atomic>, String> {
        let mut plain = buf.peel_elem::<f64>();
        plain
            .copy_from_host(stream, &[0.0f64])
            .map_err(e("zero atomic"))?;
        Ok(plain.wrap_elem())
    }
    fn read_atomic(
        buf: DeviceBuffer<Self::Atomic>,
        stream: &Arc<CudaStream>,
    ) -> Result<(Self, DeviceBuffer<Self::Atomic>), String> {
        let plain = buf.peel_elem::<f64>();
        let v = plain.to_host_vec(stream).map_err(e("read atomic"))?[0];
        Ok((v, plain.wrap_elem()))
    }
    fn dot_partials_symbol(unchecked: bool) -> &'static str {
        if unchecked {
            "dot_partials_unchecked_f64"
        } else {
            "dot_partials_f64"
        }
    }
    fn dot_atomic_symbol() -> &'static str {
        "dot_atomic_f64"
    }
}

/// Raw launch of an nvcc kernel with `(ptr, ptr, ptr, u32 [, u32])` params.
///
/// # Safety
/// Buffers must cover the kernel's accesses for `n` / `nb`.
unsafe fn launch_nvcc(
    f: &CudaFunction,
    stream: &Arc<CudaStream>,
    grid: u32,
    ptrs: &[u64],
    scalars: &[u32],
) -> Result<(), cuda_core::DriverError> {
    let mut ptrs: Vec<u64> = ptrs.to_vec();
    let mut scalars: Vec<u32> = scalars.to_vec();
    let mut params: Vec<*mut c_void> = ptrs
        .iter_mut()
        .map(|p| p as *mut u64 as *mut c_void)
        .collect();
    params.extend(scalars.iter_mut().map(|s| s as *mut u32 as *mut c_void));
    unsafe { launch_kernel_on_stream(f, (grid, 1, 1), (BLOCK, 1, 1), 0, stream, &mut params) }
}

/// # Safety
/// `x` and `out` must have at least `n` elements.
unsafe fn launch_nvcc_copy<T: Real + cuda_core::DeviceCopy>(
    f: &CudaFunction,
    stream: &Arc<CudaStream>,
    x: &DeviceBuffer<T>,
    out: &mut DeviceBuffer<T>,
    n: usize,
) -> Result<(), cuda_core::DriverError> {
    let mut xp = x.cu_deviceptr();
    let mut op = out.cu_deviceptr();
    let mut nn = n as u32;
    let mut params = [
        &mut xp as *mut _ as *mut c_void,
        &mut op as *mut _ as *mut c_void,
        &mut nn as *mut _ as *mut c_void,
    ];
    let cfg = LaunchConfig::for_num_elems(n as u32);
    unsafe {
        launch_kernel_on_stream(
            f,
            cfg.grid_dim,
            cfg.block_dim,
            cfg.shared_mem_bytes,
            stream,
            &mut params,
        )
    }
}

/// Everything one precision needs on the device for size `n`.
struct Buffers<T: ReduceKernels> {
    x: DeviceBuffer<T>,
    y: DeviceBuffer<T>,
    partials: DeviceBuffer<T>,
    out: DeviceBuffer<T>,
    atomic: Option<DeviceBuffer<T::Atomic>>,
    x64: Vec<f64>,
    y64: Vec<f64>,
}

impl<T: ReduceKernels> Buffers<T> {
    fn new(stream: &Arc<CudaStream>, n: usize) -> Result<Self, String> {
        let (x, y) = inputs(n);
        let xt = to_t::<T>(&x);
        let yt = to_t::<T>(&y);
        // The reference consumes the T-rounded values (rung-2 spec §6).
        let x64: Vec<f64> = xt.iter().map(|v| v.to_f64()).collect();
        let y64: Vec<f64> = yt.iter().map(|v| v.to_f64()).collect();
        Ok(Buffers {
            x: DeviceBuffer::from_host(stream, &xt).map_err(e("upload x"))?,
            y: DeviceBuffer::from_host(stream, &yt).map_err(e("upload y"))?,
            partials: DeviceBuffer::<T>::zeroed(stream, blocks_for(n) as usize)
                .map_err(e("partials"))?,
            out: DeviceBuffer::<T>::zeroed(stream, 1).map_err(e("out"))?,
            atomic: Some(T::atomic_buffer(stream)?),
            x64,
            y64,
        })
    }
    fn xt(&self) -> Vec<T> {
        to_t::<T>(&self.x64)
    }
    fn yt(&self) -> Vec<T> {
        to_t::<T>(&self.y64)
    }
}

/// The dot check of rung-2 spec §6 for one device result. Returns |diff| / Σ|x_i y_i|.
fn check_scalar<T: Real>(
    what: &str,
    got: T,
    b_x: &[f64],
    b_y: &[f64],
    depth: usize,
) -> Result<f64, String> {
    let n = b_x.len();
    let s = sum_abs_products(b_x, b_y);
    let reference = dot_ref(b_x, b_y);
    let allowed = dot_allowed(T::UNIT_ROUNDOFF, depth, n, T::NAME == "f64", s);
    let diff = (got.to_f64() - reference).abs();
    if diff.is_nan() || diff > allowed {
        return Err(format!(
            "{what} {} n={n}: got {:e}, reference {reference:e}, |diff| {diff:e} > allowed {allowed:e} (depth {depth})",
            T::NAME,
            got.to_f64()
        ));
    }
    Ok(diff / s)
}

/// Runs the two-stage oxide dot into `b.out` and returns the scalar.
fn oxide_two_stage<T: ReduceKernels>(
    stream: &Arc<CudaStream>,
    dp: &Launch<'_, T>,
    sp: &SumLaunch<'_, T>,
    b: &mut Buffers<T>,
) -> Result<T, String> {
    dp(stream, &b.x, &b.y, &mut b.partials)?;
    sp(stream, &b.partials, &mut b.out)?;
    Ok(b.out.to_host_vec(stream).map_err(e("read out"))?[0])
}

/// Correctness for one precision at one size, both compilers, all variants.
fn correctness<T: ReduceKernels>(
    stream: &Arc<CudaStream>,
    module: &kernels::LoadedModule,
    atomic: &atomic_kernels::LoadedModule,
    nv: &Arc<cuda_core::CudaModule>,
    n: usize,
) -> Result<(), String> {
    let mut b = Buffers::<T>::new(stream, n)?;
    let depth = dot_depth(n, DOT_RUN, DOT_BLOCK);
    let adepth = dot_atomic_depth(n, DOT_RUN, DOT_BLOCK);
    let sp = T::sum_partials(module)?;
    let emulated = dot_device_order::<T>(&b.xt(), &b.yt(), DOT_RUN, DOT_BLOCK);

    for unchecked in [false, true] {
        let dp = T::dot_partials(module, n, unchecked)?;
        let name = if unchecked {
            "oxide dot_unchecked"
        } else {
            "oxide dot"
        };
        let first = oxide_two_stage(stream, &dp, &sp, &mut b)?;
        let rel = check_scalar(name, first, &b.x64, &b.y64, depth)?;
        let second = oxide_two_stage(stream, &dp, &sp, &mut b)?;
        if first.to_f64().to_bits() != second.to_f64().to_bits() {
            return Err(format!(
                "{name} {} n={n}: two runs differ bitwise ({first:?} vs {second:?})",
                T::NAME
            ));
        }
        if first.to_f64().to_bits() != emulated.to_f64().to_bits() {
            return Err(format!(
                "{name} {} n={n}: device {first:?} != host device-order emulation {emulated:?}",
                T::NAME
            ));
        }
        println!(
            "{name} {} n={n}: |diff|/Σ|xy| = {rel:e}, bitwise == emulator",
            T::NAME
        );
    }

    let da = T::dot_atomic(atomic, n)?;
    let atomic = T::zero_atomic(b.atomic.take().expect("atomic buffer"), stream)?;
    da(stream, &b.x, &b.y, &atomic)?;
    let (got, atomic) = T::read_atomic(atomic, stream)?;
    b.atomic = Some(atomic);
    let rel = check_scalar("oxide dot_atomic", got, &b.x64, &b.y64, adepth)?;
    println!("oxide dot_atomic {} n={n}: |diff|/Σ|xy| = {rel:e}", T::NAME);

    // nvcc twin: same three paths.
    let f_dp = nv
        .load_function(&format!("dot_partials_{}", T::NAME))
        .map_err(e("load dot_partials"))?;
    let f_sp = nv
        .load_function(&format!("sum_partials_{}", T::NAME))
        .map_err(e("load sum_partials"))?;
    let f_da = nv
        .load_function(&format!("dot_atomic_{}", T::NAME))
        .map_err(e("load dot_atomic"))?;
    let nb = blocks_for(n);
    // SAFETY: buffers sized for n / nb; grids as the kernels expect.
    unsafe {
        launch_nvcc(
            &f_dp,
            stream,
            nb,
            &[
                b.x.cu_deviceptr(),
                b.y.cu_deviceptr(),
                b.partials.cu_deviceptr(),
            ],
            &[n as u32, nb],
        )
        .map_err(e("nvcc dot_partials"))?;
        launch_nvcc(
            &f_sp,
            stream,
            1,
            &[b.partials.cu_deviceptr(), b.out.cu_deviceptr()],
            &[nb],
        )
        .map_err(e("nvcc sum_partials"))?;
    }
    let got = b.out.to_host_vec(stream).map_err(e("read out"))?[0];
    let rel = check_scalar("nvcc dot", got, &b.x64, &b.y64, depth)?;
    let same = got.to_f64().to_bits() == emulated.to_f64().to_bits();
    println!(
        "nvcc dot {} n={n}: |diff|/Σ|xy| = {rel:e}, bitwise {} emulator",
        T::NAME,
        if same { "==" } else { "!=" }
    );
    let atomic = T::zero_atomic(b.atomic.take().expect("atomic buffer"), stream)?;
    // SAFETY: as above; the atomic buffer holds one T.
    unsafe {
        launch_nvcc(
            &f_da,
            stream,
            nb,
            &[
                b.x.cu_deviceptr(),
                b.y.cu_deviceptr(),
                atomic.cu_deviceptr(),
            ],
            &[n as u32],
        )
        .map_err(e("nvcc dot_atomic"))?;
    }
    let (got, atomic) = T::read_atomic(atomic, stream)?;
    b.atomic = Some(atomic);
    let rel = check_scalar("nvcc dot_atomic", got, &b.x64, &b.y64, adepth)?;
    println!("nvcc dot_atomic {} n={n}: |diff|/Σ|xy| = {rel:e}", T::NAME);

    // norm2 = sqrt(dot(x, x)) on the host, checked at the smallest size only.
    if n == DEFAULT_SIZES[0] {
        let dp = T::dot_partials(module, n, false)?;
        dp(stream, &b.x, &b.x, &mut b.partials)?;
        sp(stream, &b.partials, &mut b.out)?;
        let xx = b.out.to_host_vec(stream).map_err(e("read out"))?[0].to_f64();
        let xx_ref = dot_ref(&b.x64, &b.x64);
        let s = sum_abs_products(&b.x64, &b.x64);
        let allowed = dot_allowed(T::UNIT_ROUNDOFF, depth, n, T::NAME == "f64", s);
        let (a, r) = (xx.sqrt(), xx_ref.sqrt());
        let bound = allowed / (a + r) + T::UNIT_ROUNDOFF * r;
        if (a - r).abs() > bound {
            return Err(format!(
                "norm2 {} n={n}: |{a:e} - {r:e}| > {bound:e}",
                T::NAME
            ));
        }
        println!(
            "norm2 {} n={n}: |diff| = {:e} <= {bound:e}",
            T::NAME,
            (a - r).abs()
        );
    }
    Ok(())
}

struct Reduce {
    module: kernels::LoadedModule,
    atomic: atomic_kernels::LoadedModule,
}

impl Rung for Reduce {
    const NAME: &'static str = "reduce";
    const DEFAULT_SIZES: &'static [usize] = DEFAULT_SIZES;
    /// {dot, dot_unchecked, dot_atomic, copy} per size.
    const CONFIGS_PER_SIZE: usize = 4;
    fn run_f32(&self, cx: &RunContext, sizes: &[usize]) -> Result<Vec<Row>, String> {
        self.run_precision::<f32>(cx, sizes)
    }
    fn run_f64(&self, cx: &RunContext, sizes: &[usize]) -> Result<Vec<Row>, String> {
        self.run_precision::<f64>(cx, sizes)
    }
}

/// 10 zero-launch-read cycles of an atomic dot; the max |r_i − r_0| / `scale`
/// (`scale` = Σ|x_i y_i|). Takes and returns the atomic cell because
/// zeroing and reading consume it.
fn atomic_spread<T: ReduceKernels>(
    stream: &Arc<CudaStream>,
    mut atomic: DeviceBuffer<T::Atomic>,
    scale: f64,
    mut launch: impl FnMut(&DeviceBuffer<T::Atomic>) -> Result<(), String>,
) -> Result<(f64, DeviceBuffer<T::Atomic>), String> {
    let mut first = None;
    let mut spread = 0.0f64;
    for _ in 0..10 {
        atomic = T::zero_atomic(atomic, stream)?;
        launch(&atomic)?;
        let (got, a) = T::read_atomic(atomic, stream)?;
        atomic = a;
        let g = got.to_f64();
        let f = *first.get_or_insert(g);
        spread = spread.max((g - f).abs());
    }
    Ok((spread / scale, atomic))
}

impl Reduce {
    /// Correctness (every variant, both compilers), then timing, for one
    /// precision over all sizes.
    fn run_precision<T: ReduceKernels>(
        &self,
        cx: &RunContext,
        sizes: &[usize],
    ) -> Result<Vec<Row>, String> {
        let module = &self.module;
        let atomic = &self.atomic;
        let stream = &cx.stream;
        let f_dp = cx
            .nv
            .load_function(&format!("dot_partials_{}", T::NAME))
            .map_err(e("load dot_partials"))?;
        let f_sp = cx
            .nv
            .load_function(&format!("sum_partials_{}", T::NAME))
            .map_err(e("load sum_partials"))?;
        let f_da = cx
            .nv
            .load_function(&format!("dot_atomic_{}", T::NAME))
            .map_err(e("load dot_atomic"))?;
        let f_copy = cx
            .nv
            .load_function(&format!("copy_{}", T::NAME))
            .map_err(e("load copy"))?;
        let elem = std::mem::size_of::<T>() as f64;
        let mut rows = Vec::new();

        for &n in sizes {
            correctness::<T>(stream, module, atomic, &cx.nv, n)?;
            let mut b = Buffers::<T>::new(stream, n)?;
            let nb = blocks_for(n);
            let dot_bytes = 2.0 * n as f64 * elem;

            // Copy peak over the same byte count: n_copy = n (2·n·sizeof(T)).
            let mut out_copy = DeviceBuffer::<T>::zeroed(stream, n).map_err(e("copy out"))?;
            let (t_copy_ox, t_copy_nv, copy_peak) =
                harness::copy_peak(cx, dot_bytes, |which| match which {
                    // SAFETY: both buffers hold n elements and are live.
                    Compiler::Oxide => unsafe {
                        module.copy::<T>(
                            stream,
                            LaunchConfig::for_num_elems(n as u32),
                            &b.x,
                            &mut out_copy,
                        )
                    }
                    .map_err(e("oxide copy")),
                    Compiler::Nvcc => {
                        unsafe { launch_nvcc_copy::<T>(&f_copy, stream, &b.x, &mut out_copy, n) }
                            .map_err(e("nvcc copy"))
                    }
                })?;

            let sp = T::sum_partials(module)?;
            let nvcc_two_stage = |b: &mut Buffers<T>| -> Result<(), String> {
                // SAFETY: buffers sized for n / nb; grids as the kernels expect.
                unsafe {
                    launch_nvcc(
                        &f_dp,
                        stream,
                        nb,
                        &[
                            b.x.cu_deviceptr(),
                            b.y.cu_deviceptr(),
                            b.partials.cu_deviceptr(),
                        ],
                        &[n as u32, nb],
                    )
                    .map_err(e("nvcc dot_partials"))?;
                    launch_nvcc(
                        &f_sp,
                        stream,
                        1,
                        &[b.partials.cu_deviceptr(), b.out.cu_deviceptr()],
                        &[nb],
                    )
                    .map_err(e("nvcc sum_partials"))
                }
            };

            for unchecked in [false, true] {
                let variant = if unchecked { "dot_unchecked" } else { "dot" };
                let dp = T::dot_partials(module, n, unchecked)?;
                let t_ox = time_launches(&cx.ctx, stream, || {
                    dp(stream, &b.x, &b.y, &mut b.partials)?;
                    sp(stream, &b.partials, &mut b.out)
                })?;
                // nvcc has no unchecked variant: its row is the same two-stage
                // kernels, re-timed, so both rows are real measurements.
                let t_nv = time_launches(&cx.ctx, stream, || nvcc_two_stage(&mut b))?;
                let r = &cx.rows;
                rows.push(r.row(
                    variant,
                    "oxide",
                    T::NAME,
                    n,
                    &t_ox,
                    dot_bytes,
                    copy_peak,
                    T::dot_partials_symbol(unchecked),
                    None,
                    None,
                ));
                rows.push(r.row(
                    variant,
                    "nvcc",
                    T::NAME,
                    n,
                    &t_nv,
                    dot_bytes,
                    copy_peak,
                    &format!("dot_partials_{}", T::NAME),
                    None,
                    None,
                ));
                println!(
                    "{} n={n}: {variant} oxide {:.1} us ({:.0} GB/s){} | nvcc {:.1} us ({:.0} GB/s){} | copy peak {:.0} GB/s",
                    T::NAME,
                    t_ox.median_us,
                    dot_bytes / (t_ox.median_us * 1e-6) / 1e9,
                    if t_ox.noisy { " noisy" } else { "" },
                    t_nv.median_us,
                    dot_bytes / (t_nv.median_us * 1e-6) / 1e9,
                    if t_nv.noisy { " noisy" } else { "" },
                    copy_peak,
                );
            }

            // Atomic variant: timing accumulates into the (unzeroed) cell, which
            // does not change the work; the spread is measured separately.
            let da = T::dot_atomic(atomic, n)?;
            let atomic = b.atomic.take().expect("atomic buffer");
            let t_ox = time_launches(&cx.ctx, stream, || da(stream, &b.x, &b.y, &atomic))?;
            let t_nv = time_launches(&cx.ctx, stream, || {
                // SAFETY: as above; the atomic buffer holds one T.
                unsafe {
                    launch_nvcc(
                        &f_da,
                        stream,
                        nb,
                        &[
                            b.x.cu_deviceptr(),
                            b.y.cu_deviceptr(),
                            atomic.cu_deviceptr(),
                        ],
                        &[n as u32],
                    )
                }
                .map_err(e("nvcc dot_atomic"))
            })?;
            let scale = sum_abs_products(&b.x64, &b.y64);
            let (spread_ox, atomic) =
                atomic_spread::<T>(stream, atomic, scale, |a| da(stream, &b.x, &b.y, a))?;
            let (spread_nv, atomic) = atomic_spread::<T>(stream, atomic, scale, |a| {
                // SAFETY: as above.
                unsafe {
                    launch_nvcc(
                        &f_da,
                        stream,
                        nb,
                        &[b.x.cu_deviceptr(), b.y.cu_deviceptr(), a.cu_deviceptr()],
                        &[n as u32],
                    )
                }
                .map_err(e("nvcc dot_atomic"))
            })?;
            b.atomic = Some(atomic);
            let r = &cx.rows;
            rows.push(r.row(
                "dot_atomic",
                "oxide",
                T::NAME,
                n,
                &t_ox,
                dot_bytes,
                copy_peak,
                T::dot_atomic_symbol(),
                None,
                Some(spread_ox),
            ));
            rows.push(r.row(
                "dot_atomic",
                "nvcc",
                T::NAME,
                n,
                &t_nv,
                dot_bytes,
                copy_peak,
                &format!("dot_atomic_{}", T::NAME),
                None,
                Some(spread_nv),
            ));
            rows.push(r.row(
                "copy",
                "oxide",
                T::NAME,
                n,
                &t_copy_ox,
                dot_bytes,
                copy_peak,
                kernels::copy_ptx_name::<T>(),
                None,
                None,
            ));
            rows.push(r.row(
                "copy",
                "nvcc",
                T::NAME,
                n,
                &t_copy_nv,
                dot_bytes,
                copy_peak,
                &format!("copy_{}", T::NAME),
                None,
                None,
            ));
            println!(
                "{} n={n}: dot_atomic oxide {:.1} us (spread {spread_ox:e}){} | nvcc {:.1} us (spread {spread_nv:e}){}",
                T::NAME,
                t_ox.median_us,
                if t_ox.noisy { " noisy" } else { "" },
                t_nv.median_us,
                if t_nv.noisy { " noisy" } else { "" },
            );
        }
        Ok(rows)
    }
}

fn main() {
    let args = Args::parse("reduce", DEFAULT_SIZES);
    let ctx = CudaContext::new(0).expect("CUDA context");
    let stream = ctx.default_stream();

    let t0 = std::time::Instant::now();
    // SAFETY: the embedded module is the one built from `oxnum::kernels` and this crate's `atomic_kernels`,
    // so every generated launcher matches its kernel.
    let module = unsafe { kernels::load(&ctx) }.expect("load embedded module");
    // SAFETY: as above.
    let atomic = unsafe { atomic_kernels::load(&ctx) }.expect("load atomic module");
    let jit_ms = t0.elapsed().as_secs_f64() * 1e3;

    let setup = Setup {
        ref_ptx: REF_PTX,
        ref_ptx_path: std::path::Path::new(env!("OUT_DIR")).join("ref.ptx"),
        manifest_dir: std::path::PathBuf::from(env!("CARGO_MANIFEST_DIR")),
        indexing: common::indexing_mode!(),
        jit_ms,
        embedded_markers: &["dot_partials", "dot_atomic"],
    };
    harness::run(ctx, stream, &Reduce { module, atomic }, &args, setup)
}
