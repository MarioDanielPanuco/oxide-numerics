//! spmv rung: y <- A_h x in CSR, one warp per row (spec §5.2).
//!
//! Run from this directory: `cargo oxide run -- --sizes 64 --precision both`.
//! A size is the grid dimension N; the matrix is the N² × N² five-point
//! Laplacian of spec §5.1.

use std::sync::Arc;

use cuda_core::LaunchConfig;
use cuda_core::{CudaContext, CudaFunction, CudaStream, DeviceBuffer};
use oxnum::kernels;
use oxnum_real::Real;

use common::bounds::{check_rows, row_allowed};
use common::harness::{self, Args, Compiler, RunContext, Rung, Setup, launch_raw};
use common::laplacian::{Csr, laplace_csr, manufactured};
use common::refs::{spmv_device_order, spmv_ref};
use common::report::Row;
use common::timing::time_launches;

/// Grid dimensions N of spec §5.4; the matrix has N² rows.
const DEFAULT_SIZES: &[usize] = &[64, 128, 256, 512];
const BLOCK: u32 = 256;
const REF_PTX: &str = include_str!(concat!(env!("OUT_DIR"), "/ref.ptx"));

fn e<E: std::fmt::Debug>(what: &'static str) -> impl Fn(E) -> String {
    move |err| format!("{what}: {err:?}")
}

fn to_t<T: Real>(v: &[f64]) -> Vec<T> {
    v.iter().map(|&x| T::from_f64(x)).collect()
}

/// A_h at grid size N with x = the manufactured solution, on host and device.
struct Problem<T: Real + cuda_core::DeviceCopy> {
    csr: Csr,
    vals_t: Vec<T>,
    x_t: Vec<T>,
    /// x after rounding to T, back in f64: what the reference consumes.
    x64: Vec<f64>,
    row_ptr: DeviceBuffer<u32>,
    col_idx: DeviceBuffer<u32>,
    vals: DeviceBuffer<T>,
    x: DeviceBuffer<T>,
    y: DeviceBuffer<T>,
}

impl<T: Real + cuda_core::DeviceCopy> Problem<T> {
    fn new(stream: &Arc<CudaStream>, n_grid: usize) -> Result<Self, String> {
        let csr = laplace_csr(n_grid);
        csr.validate()?;
        let vals_t = to_t::<T>(&csr.vals);
        if vals_t.iter().zip(&csr.vals).any(|(t, &v)| t.to_f64() != v) {
            return Err(format!(
                "A_h entries are not exact in {} at N={n_grid}",
                T::NAME
            ));
        }
        let x_t = to_t::<T>(&manufactured(n_grid));
        let x64 = x_t.iter().map(|v| v.to_f64()).collect();
        Ok(Problem {
            row_ptr: DeviceBuffer::from_host(stream, &csr.row_ptr).map_err(e("upload row_ptr"))?,
            col_idx: DeviceBuffer::from_host(stream, &csr.col_idx).map_err(e("upload col_idx"))?,
            vals: DeviceBuffer::from_host(stream, &vals_t).map_err(e("upload vals"))?,
            x: DeviceBuffer::from_host(stream, &x_t).map_err(e("upload x"))?,
            y: DeviceBuffer::<T>::zeroed(stream, csr.n_rows).map_err(e("y"))?,
            csr,
            vals_t,
            x_t,
            x64,
        })
    }

    fn rows(&self) -> usize {
        self.csr.n_rows
    }

    /// Threads launched: one warp per row.
    fn threads(&self) -> u32 {
        (self.rows() * 32) as u32
    }

    fn launch_oxide(
        &mut self,
        module: &kernels::LoadedModule,
        stream: &Arc<CudaStream>,
        unchecked: bool,
    ) -> Result<(), String> {
        let cfg = LaunchConfig::for_num_elems(self.threads());
        // SAFETY: the grid covers 32 threads per row in blocks of 256, so warps
        // are whole; buffers are live, `y` is exclusive, and the CSR structure
        // was validated in `new`.
        if unchecked {
            unsafe {
                module.spmv_csr_unchecked::<T>(
                    stream,
                    cfg,
                    &self.row_ptr,
                    &self.col_idx,
                    &self.vals,
                    &self.x,
                    &mut self.y,
                )
            }
            .map_err(e("oxide spmv_csr_unchecked"))
        } else {
            unsafe {
                module.spmv_csr::<T>(
                    stream,
                    cfg,
                    &self.row_ptr,
                    &self.col_idx,
                    &self.vals,
                    &self.x,
                    &mut self.y,
                )
            }
            .map_err(e("oxide spmv_csr"))
        }
    }

    fn launch_nvcc(&mut self, f: &CudaFunction, stream: &Arc<CudaStream>) -> Result<(), String> {
        // SAFETY: same geometry and buffers as `launch_oxide`; the kernel's
        // parameters are five pointers then the row count.
        unsafe {
            launch_raw(
                f,
                stream,
                self.threads().div_ceil(BLOCK),
                BLOCK,
                &[
                    self.row_ptr.cu_deviceptr(),
                    self.col_idx.cu_deviceptr(),
                    self.vals.cu_deviceptr(),
                    self.x.cu_deviceptr(),
                    self.y.cu_deviceptr(),
                ],
                &[self.rows() as u32],
            )
        }
        .map_err(e("nvcc spmv_csr"))
    }

    /// Fills y with NaN, runs `launch`, and returns y in f64; a row the kernel
    /// failed to write stays NaN and fails the bound.
    fn run(
        &mut self,
        stream: &Arc<CudaStream>,
        launch: impl FnOnce(&mut Self) -> Result<(), String>,
    ) -> Result<Vec<T>, String> {
        let nan = vec![T::from_f64(f64::NAN); self.rows()];
        self.y.copy_from_host(stream, &nan).map_err(e("poison y"))?;
        launch(self)?;
        self.y.to_host_vec(stream).map_err(e("read y"))
    }
}

/// Correctness at one grid size: oxide checked, oxide unchecked, nvcc, each
/// against the sequential f64 reference under the per-row bound of spec §6;
/// the oxide results must also equal the host device-order emulation bitwise.
fn correctness<T: Real + cuda_core::DeviceCopy>(
    stream: &Arc<CudaStream>,
    module: &kernels::LoadedModule,
    f_nv: &CudaFunction,
    p: &mut Problem<T>,
    n_grid: usize,
) -> Result<(), String> {
    let (y_ref, scale) = spmv_ref(&p.csr, &p.x64);
    let terms: Vec<usize> = (0..p.rows()).map(|k| p.csr.row(k).count()).collect();
    let emulated = spmv_device_order::<T>(&p.csr.row_ptr, &p.csr.col_idx, &p.vals_t, &p.x_t);
    let label = format!(
        "{} N={n_grid} (rows {}, nnz {})",
        T::NAME,
        p.rows(),
        p.csr.nnz()
    );
    let check = |name: &str, got: &[T], must_match: bool| -> Result<(), String> {
        let got64: Vec<f64> = got.iter().map(|v| v.to_f64()).collect();
        let rel = check_rows(&got64, &y_ref, &scale, |k| {
            row_allowed(T::UNIT_ROUNDOFF, terms[k], scale[k])
        })
        .map_err(|v| format!("{name} {label}: row {v}"))?;
        let same = got
            .iter()
            .zip(&emulated)
            .all(|(g, m)| g.to_f64().to_bits() == m.to_f64().to_bits());
        if must_match && !same {
            return Err(format!(
                "{name} {label}: device result differs bitwise from the host device-order emulation"
            ));
        }
        println!(
            "{name} {label}: max_k |diff_k|/Σ_j|a_kj x_j| = {rel:e}, bitwise {} emulator",
            if same { "==" } else { "!=" }
        );
        Ok(())
    };
    let got = p.run(stream, |p| p.launch_oxide(module, stream, false))?;
    check("oxide spmv", &got, true)?;
    let got = p.run(stream, |p| p.launch_oxide(module, stream, true))?;
    check("oxide spmv_unchecked", &got, true)?;
    let got = p.run(stream, |p| p.launch_nvcc(f_nv, stream))?;
    check("nvcc spmv", &got, false)
}

struct Spmv {
    module: kernels::LoadedModule,
}

impl Rung for Spmv {
    const NAME: &'static str = "spmv";
    const DEFAULT_SIZES: &'static [usize] = DEFAULT_SIZES;
    /// {spmv, spmv_unchecked, copy} per size.
    const CONFIGS_PER_SIZE: usize = 3;
    fn run_f32(&self, cx: &RunContext, sizes: &[usize]) -> Result<Vec<Row>, String> {
        self.run_precision::<f32>(cx, sizes)
    }
    fn run_f64(&self, cx: &RunContext, sizes: &[usize]) -> Result<Vec<Row>, String> {
        self.run_precision::<f64>(cx, sizes)
    }
}

impl Spmv {
    fn run_precision<T: Real + cuda_core::DeviceCopy>(
        &self,
        cx: &RunContext,
        sizes: &[usize],
    ) -> Result<Vec<Row>, String> {
        let module = &self.module;
        let stream = &cx.stream;
        let f_spmv = cx
            .nv
            .load_function(&format!("spmv_csr_{}", T::NAME))
            .map_err(e("load spmv_csr"))?;
        let f_copy = cx
            .nv
            .load_function(&format!("copy_{}", T::NAME))
            .map_err(e("load copy"))?;
        let elem = std::mem::size_of::<T>() as f64;
        let mut rows = Vec::new();

        for &n_grid in sizes {
            if n_grid == 0 || n_grid > 2046 {
                return Err(format!("grid size {n_grid} outside 1..=2046"));
            }
            let mut p = Problem::<T>::new(stream, n_grid)?;
            correctness::<T>(stream, module, &f_spmv, &mut p, n_grid)?;

            // Compulsory bytes (spec §7.4): values and column indices once,
            // row offsets once, x and y once each.
            let (m, nnz) = (p.rows() as f64, p.csr.nnz() as f64);
            let bytes = nnz * (elem + 4.0) + (m + 1.0) * 4.0 + m * elem + m * elem;
            let n_copy = (bytes / (2.0 * elem)).ceil() as usize;
            let copy_bytes = 2.0 * n_copy as f64 * elem;
            let x_copy = DeviceBuffer::<T>::zeroed(stream, n_copy).map_err(e("copy in"))?;
            let mut out_copy = DeviceBuffer::<T>::zeroed(stream, n_copy).map_err(e("copy out"))?;
            let (t_copy_ox, t_copy_nv, copy_peak) =
                harness::copy_peak(cx, copy_bytes, |which| match which {
                    // SAFETY: both buffers hold n_copy elements and are live.
                    Compiler::Oxide => unsafe {
                        module.copy::<T>(
                            stream,
                            LaunchConfig::for_num_elems(n_copy as u32),
                            &x_copy,
                            &mut out_copy,
                        )
                    }
                    .map_err(e("oxide copy")),
                    // SAFETY: as above; two pointers then the element count.
                    Compiler::Nvcc => unsafe {
                        launch_raw(
                            &f_copy,
                            stream,
                            (n_copy as u32).div_ceil(BLOCK),
                            BLOCK,
                            &[x_copy.cu_deviceptr(), out_copy.cu_deviceptr()],
                            &[n_copy as u32],
                        )
                    }
                    .map_err(e("nvcc copy")),
                })?;

            let r = &cx.rows;
            for unchecked in [false, true] {
                let variant = if unchecked { "spmv_unchecked" } else { "spmv" };
                let t_ox = time_launches(&cx.ctx, stream, || {
                    p.launch_oxide(module, stream, unchecked)
                })?;
                // nvcc has no unchecked variant: its row is the same kernel,
                // re-timed, so both rows are real measurements.
                let t_nv = time_launches(&cx.ctx, stream, || p.launch_nvcc(&f_spmv, stream))?;
                let symbol = if unchecked {
                    kernels::spmv_csr_unchecked_ptx_name::<T>()
                } else {
                    kernels::spmv_csr_ptx_name::<T>()
                };
                rows.push(r.row(
                    variant,
                    "oxide",
                    T::NAME,
                    n_grid,
                    &t_ox,
                    bytes,
                    copy_peak,
                    symbol,
                    None,
                    None,
                ));
                rows.push(r.row(
                    variant,
                    "nvcc",
                    T::NAME,
                    n_grid,
                    &t_nv,
                    bytes,
                    copy_peak,
                    &format!("spmv_csr_{}", T::NAME),
                    None,
                    None,
                ));
                println!(
                    "{} N={n_grid}: {variant} oxide {:.1} us ({:.0} GB/s){} | nvcc {:.1} us ({:.0} GB/s){} | copy peak {:.0} GB/s",
                    T::NAME,
                    t_ox.median_us,
                    bytes / (t_ox.median_us * 1e-6) / 1e9,
                    if t_ox.noisy { " noisy" } else { "" },
                    t_nv.median_us,
                    bytes / (t_nv.median_us * 1e-6) / 1e9,
                    if t_nv.noisy { " noisy" } else { "" },
                    copy_peak,
                );
            }
            rows.push(r.row(
                "copy",
                "oxide",
                T::NAME,
                n_grid,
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
                n_grid,
                &t_copy_nv,
                copy_bytes,
                copy_peak,
                &format!("copy_{}", T::NAME),
                None,
                None,
            ));
        }
        Ok(rows)
    }
}

fn main() {
    let args = Args::parse("spmv", DEFAULT_SIZES);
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
        embedded_markers: &["spmv_csr"],
    };
    harness::run(ctx, stream, &Spmv { module }, &args, setup)
}
