//! saxpy rung: y <- alpha * x + y, one element per thread.
//!
//! Run from this directory: `cargo oxide run -- --sizes 1048576 --precision both`

use std::ffi::c_void;
use std::sync::Arc;

use cuda_core::LaunchConfig;
use cuda_core::launch_kernel_on_stream;
use cuda_core::{CudaContext, CudaFunction, CudaStream, DeviceBuffer};
use oxnum::kernels;
use oxnum_real::Real;

use common::harness::{self, Args, Compiler, RunContext, Rung, Setup};
use common::report::Row;
use common::timing::time_launches;

/// Deterministic inputs: cheap non-trivial patterns in [-1, 1] with different periods.
fn inputs(n: usize) -> (Vec<f64>, Vec<f64>) {
    let x: Vec<f64> = (0..n).map(|i| ((i % 1000) as f64) / 500.0 - 1.0).collect();
    let y: Vec<f64> = (0..n).map(|i| ((i % 777) as f64) / 388.5 - 1.0).collect();
    (x, y)
}

fn to_t<T: Real>(v: &[f64]) -> Vec<T> {
    v.iter().map(|&e| T::from_f64(e)).collect()
}

fn to_f64<T: Real>(v: &[T]) -> Vec<f64> {
    v.iter().map(|e| e.to_f64()).collect()
}

/// Runs one saxpy launch (oxide or nvcc, whichever `launch` closes over) at
/// size n and checks it against the CPU reference under the spec §6 saxpy
/// bound. Returns the max |diff| observed. Shared by both compilers (R8);
/// full harness extraction into a size-generic checker is deferred to the
/// start of rung 2.
fn check_against_ref<T: Real + cuda_core::DeviceCopy>(
    stream: &Arc<CudaStream>,
    n: usize,
    alpha: f64,
    launch: impl FnOnce(&DeviceBuffer<T>, &mut DeviceBuffer<T>) -> Result<(), String>,
) -> Result<f64, String> {
    let (x, y) = inputs(n);
    let y_ref = common::refs::saxpy_ref(alpha, &x, &y);
    // The reference rounded to T is what "expected" means for the bound.
    let expected: Vec<f64> = y_ref.iter().map(|&v| T::from_f64(v).to_f64()).collect();

    let x_dev = DeviceBuffer::from_host(stream, &to_t::<T>(&x)).map_err(|e| format!("{e:?}"))?;
    let mut y_dev =
        DeviceBuffer::from_host(stream, &to_t::<T>(&y)).map_err(|e| format!("{e:?}"))?;
    launch(&x_dev, &mut y_dev)?;
    let got = to_f64(&y_dev.to_host_vec(stream).map_err(|e| format!("{e:?}"))?);
    common::bounds::check_elementwise(&got, &expected, |i| {
        common::bounds::saxpy_allowed(T::UNIT_ROUNDOFF, alpha, x[i], y[i])
    })
    .map_err(|v| format!("saxpy {} n={n}: {v}", T::NAME))
}

const REF_PTX: &str = include_str!(concat!(env!("OUT_DIR"), "/ref.ptx"));

/// Launches `saxpy_<T::NAME>` from the nvcc module using the same
/// `LaunchConfig::for_num_elems(n)` geometry as the oxide launch. `f` is
/// loaded once per precision by the caller (R10: `load_function` is not in
/// the timed path).
///
/// # Safety
/// `x` and `y` must have at least `n` elements.
unsafe fn launch_nvcc_saxpy<T: Real + cuda_core::DeviceCopy>(
    f: &CudaFunction,
    stream: &Arc<CudaStream>,
    alpha: T,
    x: &DeviceBuffer<T>,
    y: &mut DeviceBuffer<T>,
    n: usize,
) -> Result<(), cuda_core::DriverError> {
    let mut alpha = alpha;
    let mut xp = x.cu_deviceptr();
    let mut yp = y.cu_deviceptr();
    let mut nn = n as u32;
    let mut params = [
        &mut alpha as *mut T as *mut c_void,
        &mut xp as *mut _ as *mut c_void,
        &mut yp as *mut _ as *mut c_void,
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

const DEFAULT_SIZES: &[usize] = &[1 << 20, 1 << 22, 1 << 24];

struct Saxpy {
    module: kernels::LoadedModule,
}

impl Rung for Saxpy {
    const NAME: &'static str = "saxpy";
    const DEFAULT_SIZES: &'static [usize] = DEFAULT_SIZES;
    /// {saxpy, copy} per size.
    const CONFIGS_PER_SIZE: usize = 2;

    fn run_f32(&self, cx: &RunContext, sizes: &[usize]) -> Result<Vec<Row>, String> {
        self.run_precision::<f32>(cx, sizes)
    }
    fn run_f64(&self, cx: &RunContext, sizes: &[usize]) -> Result<Vec<Row>, String> {
        self.run_precision::<f64>(cx, sizes)
    }
}

impl Saxpy {
    /// Correctness, then timing, for one precision over all sizes.
    fn run_precision<T: Real + cuda_core::DeviceCopy>(
        &self,
        cx: &RunContext,
        sizes: &[usize],
    ) -> Result<Vec<Row>, String> {
        let module = &self.module;
        let stream = &cx.stream;
        // R10: load nvcc's functions once per precision, not once per launch.
        let f_saxpy = cx
            .nv
            .load_function(&format!("axpy_{}", T::NAME))
            .map_err(|e| format!("{e:?}"))?;
        let f_copy = cx
            .nv
            .load_function(&format!("copy_{}", T::NAME))
            .map_err(|e| format!("{e:?}"))?;

        let mut rows = Vec::new();
        for &n in sizes {
            let alpha = 1.5f64;
            let d_ox = check_against_ref::<T>(stream, n, alpha, |x_dev, y_dev| {
                // SAFETY: launch shape covers n elements; buffers are live and exclusive.
                unsafe {
                    module.axpy::<T>(
                        stream,
                        LaunchConfig::for_num_elems(n as u32),
                        T::from_f64(alpha),
                        x_dev,
                        y_dev,
                    )
                }
                .map_err(|e| format!("oxide saxpy launch: {e:?}"))
            })?;
            let d_nv = check_against_ref::<T>(stream, n, alpha, |x_dev, y_dev| {
                // SAFETY: both buffers hold n elements.
                unsafe {
                    launch_nvcc_saxpy::<T>(&f_saxpy, stream, T::from_f64(alpha), x_dev, y_dev, n)
                }
                .map_err(|e| format!("nvcc saxpy launch: {e:?}"))
            })?;
            println!(
                "{} n={n}: oxide max|diff|={d_ox:e} nvcc max|diff|={d_nv:e}",
                T::NAME
            );

            let (x, y) = inputs(n);
            let x_dev =
                DeviceBuffer::from_host(stream, &to_t::<T>(&x)).map_err(|e| format!("{e:?}"))?;
            let mut y_dev =
                DeviceBuffer::from_host(stream, &to_t::<T>(&y)).map_err(|e| format!("{e:?}"))?;
            let alpha = T::from_f64(1.5);
            let elem = std::mem::size_of::<T>() as f64;

            // R1 (spec §7.4 literal): the copy kernel is measured on the SAME BYTE
            // COUNT as saxpy, not on n elements. n_copy = ceil(3n/2) so
            // 2*n_copy*sizeof(T) >= 3*n*sizeof(T). Separate buffers from saxpy's
            // x/y so saxpy's own inputs are untouched.
            let n_copy = (3 * n).div_ceil(2);
            let (x_copy, _) = inputs(n_copy);
            let x_copy_dev = DeviceBuffer::from_host(stream, &to_t::<T>(&x_copy))
                .map_err(|e| format!("{e:?}"))?;
            let mut out_copy_dev =
                DeviceBuffer::<T>::zeroed(stream, n_copy).map_err(|e| format!("{e:?}"))?;
            let copy_bytes = 2.0 * n_copy as f64 * elem;
            let (t_copy_ox, t_copy_nv, copy_peak) =
                harness::copy_peak(cx, copy_bytes, |which| match which {
                    // SAFETY: both buffers hold n_copy elements and are live.
                    Compiler::Oxide => unsafe {
                        module.copy::<T>(
                            stream,
                            LaunchConfig::for_num_elems(n_copy as u32),
                            &x_copy_dev,
                            &mut out_copy_dev,
                        )
                    }
                    .map_err(|e| format!("{e:?}")),
                    Compiler::Nvcc => unsafe {
                        launch_nvcc_copy::<T>(
                            &f_copy,
                            stream,
                            &x_copy_dev,
                            &mut out_copy_dev,
                            n_copy,
                        )
                    }
                    .map_err(|e| format!("{e:?}")),
                })?;

            let t_ox = time_launches(&cx.ctx, stream, || unsafe {
                module.axpy::<T>(
                    stream,
                    LaunchConfig::for_num_elems(n as u32),
                    alpha,
                    &x_dev,
                    &mut y_dev,
                )
            })?;
            let t_nv = time_launches(&cx.ctx, stream, || unsafe {
                launch_nvcc_saxpy::<T>(&f_saxpy, stream, alpha, &x_dev, &mut y_dev, n)
            })?;
            let saxpy_bytes = 3.0 * n as f64 * elem;

            let r = &cx.rows;
            rows.push(r.row(
                "saxpy",
                "oxide",
                T::NAME,
                n,
                &t_ox,
                saxpy_bytes,
                copy_peak,
                kernels::axpy_ptx_name::<T>(),
                None,
                None,
            ));
            rows.push(r.row(
                "saxpy",
                "nvcc",
                T::NAME,
                n,
                &t_nv,
                saxpy_bytes,
                copy_peak,
                &format!("axpy_{}", T::NAME),
                None,
                None,
            ));
            rows.push(r.row(
                "copy",
                "oxide",
                T::NAME,
                n,
                &t_copy_ox,
                copy_bytes,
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
                copy_bytes,
                copy_peak,
                &format!("copy_{}", T::NAME),
                None,
                None,
            ));
            println!(
                "{} n={n}: saxpy oxide {:.1} us ({:.0} GB/s){} | nvcc {:.1} us ({:.0} GB/s){} | copy peak {:.0} GB/s",
                T::NAME,
                t_ox.median_us,
                saxpy_bytes / (t_ox.median_us * 1e-6) / 1e9,
                if t_ox.noisy { " noisy" } else { "" },
                t_nv.median_us,
                saxpy_bytes / (t_nv.median_us * 1e-6) / 1e9,
                if t_nv.noisy { " noisy" } else { "" },
                copy_peak,
            );
        }
        Ok(rows)
    }
}

fn main() {
    let args = Args::parse("saxpy", DEFAULT_SIZES);
    let ctx = CudaContext::new(0).expect("CUDA context");
    let stream = ctx.default_stream();

    let t0 = std::time::Instant::now();
    // SAFETY: the embedded module is the one built from `oxnum::kernels`, so
    // every generated launcher matches its kernel.
    let module = unsafe { kernels::load(&ctx) }.expect("load embedded module");
    let jit_ms = t0.elapsed().as_secs_f64() * 1e3;

    let setup = Setup {
        ref_ptx: REF_PTX,
        ref_ptx_path: std::path::Path::new(env!("OUT_DIR")).join("ref.ptx"),
        manifest_dir: std::path::PathBuf::from(env!("CARGO_MANIFEST_DIR")),
        indexing: common::indexing_mode!(),
        jit_ms,
        embedded_markers: &["axpy"],
    };
    harness::run(ctx, stream, &Saxpy { module }, &args, setup)
}
