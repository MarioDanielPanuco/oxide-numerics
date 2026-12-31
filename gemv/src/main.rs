//! gemv rung: y <- A x for row-major dense A, one warp per row (spec §5.2),
//! plus the dense-vs-CSR cross-check of the Laplacian A_h (spec §5.3).
//!
//! Run from this directory: `cargo oxide run -- --sizes 1024 --precision both`.
//! A size is n for a random n × n matrix. The cross-check always runs first,
//! at grid size N = 64 (A_h is 4096 × 4096).

use std::sync::Arc;

use cuda_core::LaunchConfig;
use cuda_core::{CudaContext, CudaFunction, CudaStream, DeviceBuffer};
use oxnum::kernels;
use oxnum_real::Real;

use common::bounds::{check_rows, row_allowed, row_pair_allowed};
use common::harness::{self, Args, Compiler, RunContext, Rung, Setup, launch_raw};
use common::laplacian::{laplace_csr, manufactured};
use common::refs::{gemv_device_order, gemv_ref, spmv_device_order, spmv_ref};
use common::report::Row;
use common::timing::time_launches;

/// m = n of the random dense matrices timed (spec §5.3).
const DEFAULT_SIZES: &[usize] = &[1024, 2048, 4096];
/// Grid size of the dense-vs-CSR cross-check: A_h is 4096 × 4096.
const CROSS_N: usize = 64;
const BLOCK: u32 = 256;
const REF_PTX: &str = include_str!(concat!(env!("OUT_DIR"), "/ref.ptx"));

fn e<E: std::fmt::Debug>(what: &'static str) -> impl Fn(E) -> String {
    move |err| format!("{what}: {err:?}")
}

fn to_t<T: Real>(v: &[f64]) -> Vec<T> {
    v.iter().map(|&x| T::from_f64(x)).collect()
}

fn to_f64<T: Real>(v: &[T]) -> Vec<f64> {
    v.iter().map(|x| x.to_f64()).collect()
}

/// Deterministic values in [-1, 1): a 64-bit LCG (Knuth's MMIX multiplier),
/// top 53 bits.
fn lcg(seed: &mut u64) -> f64 {
    *seed = seed
        .wrapping_mul(6364136223846793005)
        .wrapping_add(1442695040888963407);
    ((*seed >> 11) as f64 / (1u64 << 53) as f64) * 2.0 - 1.0
}

/// A dense m × n matrix, x and y on the device.
struct Dense<T: Real + cuda_core::DeviceCopy> {
    m: usize,
    n: usize,
    a: DeviceBuffer<T>,
    x: DeviceBuffer<T>,
    y: DeviceBuffer<T>,
}

impl<T: Real + cuda_core::DeviceCopy> Dense<T> {
    fn new(stream: &Arc<CudaStream>, m: usize, n: usize, a: &[T], x: &[T]) -> Result<Self, String> {
        assert_eq!(a.len(), m * n);
        assert_eq!(x.len(), n);
        Ok(Dense {
            m,
            n,
            a: DeviceBuffer::from_host(stream, a).map_err(e("upload a"))?,
            x: DeviceBuffer::from_host(stream, x).map_err(e("upload x"))?,
            y: DeviceBuffer::<T>::zeroed(stream, m).map_err(e("y"))?,
        })
    }

    /// Threads launched: one warp per row.
    fn threads(&self) -> u32 {
        (self.m * 32) as u32
    }

    fn launch_oxide(
        &mut self,
        module: &kernels::LoadedModule,
        stream: &Arc<CudaStream>,
    ) -> Result<(), String> {
        // SAFETY: the grid covers 32 threads per row in blocks of 256, so warps
        // are whole; `a` holds m·n elements, `x` n, `y` m, and `y` is exclusive.
        unsafe {
            module.gemv::<T>(
                stream,
                LaunchConfig::for_num_elems(self.threads()),
                self.m as u32,
                self.n as u32,
                &self.a,
                &self.x,
                &mut self.y,
            )
        }
        .map_err(e("oxide gemv"))
    }

    fn launch_nvcc(&mut self, f: &CudaFunction, stream: &Arc<CudaStream>) -> Result<(), String> {
        // SAFETY: same geometry and buffers as `launch_oxide`; three pointers
        // then m and n.
        unsafe {
            launch_raw(
                f,
                stream,
                self.threads().div_ceil(BLOCK),
                BLOCK,
                &[
                    self.a.cu_deviceptr(),
                    self.x.cu_deviceptr(),
                    self.y.cu_deviceptr(),
                ],
                &[self.m as u32, self.n as u32],
            )
        }
        .map_err(e("nvcc gemv"))
    }

    /// Fills y with NaN, runs `launch`, and returns y; a row the kernel
    /// failed to write stays NaN and fails the bound.
    fn run(
        &mut self,
        stream: &Arc<CudaStream>,
        launch: impl FnOnce(&mut Self) -> Result<(), String>,
    ) -> Result<Vec<T>, String> {
        let nan = vec![T::from_f64(f64::NAN); self.m];
        self.y.copy_from_host(stream, &nan).map_err(e("poison y"))?;
        launch(self)?;
        self.y.to_host_vec(stream).map_err(e("read y"))
    }
}

fn bitwise_eq<T: Real>(a: &[T], b: &[T]) -> bool {
    a.len() == b.len()
        && a.iter()
            .zip(b)
            .all(|(p, q)| p.to_f64().to_bits() == q.to_f64().to_bits())
}

/// One device result against the reference under the per-row bound of spec
/// §6, and against the host device-order emulation (required when
/// `must_match`). Prints the max over rows of |diff_k| / Σ_j |a_kj x_j|.
#[allow(clippy::too_many_arguments)]
fn check_vs_ref<T: Real>(
    name: &str,
    label: &str,
    got: &[T],
    y_ref: &[f64],
    scale: &[f64],
    terms: impl Fn(usize) -> usize,
    emulated: &[T],
    must_match: bool,
) -> Result<(), String> {
    let rel = check_rows(&to_f64(got), y_ref, scale, |k| {
        row_allowed(T::UNIT_ROUNDOFF, terms(k), scale[k])
    })
    .map_err(|v| format!("{name} {label}: row {v}"))?;
    let same = bitwise_eq(got, emulated);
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
}

/// Dense A_h and CSR A_h applied to the same vector (the manufactured
/// solution) at N = `CROSS_N`, both compilers. Each of the four results is
/// checked against the f64 reference; then gemv against spmv per compiler
/// under `row_pair_allowed`. A stored zero multiplies to an exact zero, so a
/// dense row has the same number of inexact terms as its CSR row.
fn cross_check<T: Real + cuda_core::DeviceCopy>(
    stream: &Arc<CudaStream>,
    module: &kernels::LoadedModule,
    nv: &Arc<cuda_core::CudaModule>,
) -> Result<(), String> {
    let csr = laplace_csr(CROSS_N);
    csr.validate()?;
    let m = csr.n_rows;
    let vals_t = to_t::<T>(&csr.vals);
    let dense_t = to_t::<T>(&csr.to_dense());
    let x_t = to_t::<T>(&manufactured(CROSS_N));
    let x64 = to_f64(&x_t);
    let (y_ref, scale) = spmv_ref(&csr, &x64);
    let terms: Vec<usize> = (0..m).map(|k| csr.row(k).count()).collect();
    let label = format!("{} A_h N={CROSS_N} (rows {m}, nnz {})", T::NAME, csr.nnz());

    let f_gemv = nv
        .load_function(&format!("gemv_{}", T::NAME))
        .map_err(e("load gemv"))?;
    let f_spmv = nv
        .load_function(&format!("spmv_csr_{}", T::NAME))
        .map_err(e("load spmv_csr"))?;

    let mut d = Dense::<T>::new(stream, m, m, &dense_t, &x_t)?;
    let emu_gemv = gemv_device_order::<T>(m, m, &dense_t, &x_t);
    let gemv_ox = d.run(stream, |d| d.launch_oxide(module, stream))?;
    let gemv_nv = d.run(stream, |d| d.launch_nvcc(&f_gemv, stream))?;
    let t = |k: usize| terms[k];
    check_vs_ref(
        "oxide gemv",
        &label,
        &gemv_ox,
        &y_ref,
        &scale,
        t,
        &emu_gemv,
        true,
    )?;
    check_vs_ref(
        "nvcc gemv",
        &label,
        &gemv_nv,
        &y_ref,
        &scale,
        t,
        &emu_gemv,
        false,
    )?;

    let row_ptr = DeviceBuffer::from_host(stream, &csr.row_ptr).map_err(e("upload row_ptr"))?;
    let col_idx = DeviceBuffer::from_host(stream, &csr.col_idx).map_err(e("upload col_idx"))?;
    let vals = DeviceBuffer::from_host(stream, &vals_t).map_err(e("upload vals"))?;
    let nan = vec![T::from_f64(f64::NAN); m];
    let threads = (m * 32) as u32;
    let emu_spmv = spmv_device_order::<T>(&csr.row_ptr, &csr.col_idx, &vals_t, &x_t);

    d.y.copy_from_host(stream, &nan).map_err(e("poison y"))?;
    // SAFETY: one warp per row in blocks of 256; the CSR structure was
    // validated above and `x` has n_cols elements; `y` is exclusive.
    unsafe {
        module.spmv_csr::<T>(
            stream,
            LaunchConfig::for_num_elems(threads),
            &row_ptr,
            &col_idx,
            &vals,
            &d.x,
            &mut d.y,
        )
    }
    .map_err(e("oxide spmv_csr"))?;
    let spmv_ox = d.y.to_host_vec(stream).map_err(e("read y"))?;

    d.y.copy_from_host(stream, &nan).map_err(e("poison y"))?;
    // SAFETY: as above; five pointers then the row count.
    unsafe {
        launch_raw(
            &f_spmv,
            stream,
            threads.div_ceil(BLOCK),
            BLOCK,
            &[
                row_ptr.cu_deviceptr(),
                col_idx.cu_deviceptr(),
                vals.cu_deviceptr(),
                d.x.cu_deviceptr(),
                d.y.cu_deviceptr(),
            ],
            &[m as u32],
        )
    }
    .map_err(e("nvcc spmv_csr"))?;
    let spmv_nv = d.y.to_host_vec(stream).map_err(e("read y"))?;
    check_vs_ref(
        "oxide spmv",
        &label,
        &spmv_ox,
        &y_ref,
        &scale,
        t,
        &emu_spmv,
        true,
    )?;
    check_vs_ref(
        "nvcc spmv",
        &label,
        &spmv_nv,
        &y_ref,
        &scale,
        t,
        &emu_spmv,
        false,
    )?;

    for (compiler, g, s) in [("oxide", &gemv_ox, &spmv_ox), ("nvcc", &gemv_nv, &spmv_nv)] {
        let rel = check_rows(&to_f64(g), &to_f64(s), &scale, |k| {
            row_pair_allowed(T::UNIT_ROUNDOFF, terms[k], scale[k])
        })
        .map_err(|v| format!("{compiler} gemv vs spmv {label}: row {v}"))?;
        println!(
            "{compiler} gemv vs spmv {label}: max_k |gemv_k - spmv_k|/Σ_j|a_kj x_j| = {rel:e}"
        );
    }
    Ok(())
}

struct Gemv {
    module: kernels::LoadedModule,
}

impl Rung for Gemv {
    const NAME: &'static str = "gemv";
    const DEFAULT_SIZES: &'static [usize] = DEFAULT_SIZES;
    /// {gemv, copy} per size.
    const CONFIGS_PER_SIZE: usize = 2;
    fn run_f32(&self, cx: &RunContext, sizes: &[usize]) -> Result<Vec<Row>, String> {
        self.run_precision::<f32>(cx, sizes)
    }
    fn run_f64(&self, cx: &RunContext, sizes: &[usize]) -> Result<Vec<Row>, String> {
        self.run_precision::<f64>(cx, sizes)
    }
}

impl Gemv {
    fn run_precision<T: Real + cuda_core::DeviceCopy>(
        &self,
        cx: &RunContext,
        sizes: &[usize],
    ) -> Result<Vec<Row>, String> {
        let module = &self.module;
        let stream = &cx.stream;
        cross_check::<T>(stream, module, &cx.nv)?;

        let f_gemv = cx
            .nv
            .load_function(&format!("gemv_{}", T::NAME))
            .map_err(e("load gemv"))?;
        let f_copy = cx
            .nv
            .load_function(&format!("copy_{}", T::NAME))
            .map_err(e("load copy"))?;
        let elem = std::mem::size_of::<T>() as f64;
        let mut rows = Vec::new();

        for &n in sizes {
            // γ_n(u_T) needs n·u < 1, and m·32 threads must fit a u32.
            if n == 0 || n > 1 << 20 {
                return Err(format!("size {n} outside 1..=2^20"));
            }
            let m = n;
            let mut seed = n as u64;
            let a_t: Vec<T> = (0..m * n).map(|_| T::from_f64(lcg(&mut seed))).collect();
            let x_t: Vec<T> = (0..n).map(|_| T::from_f64(lcg(&mut seed))).collect();
            let mut d = Dense::<T>::new(stream, m, n, &a_t, &x_t)?;
            {
                // The reference consumes the T-rounded values.
                let (y_ref, scale) = gemv_ref(m, n, &to_f64(&a_t), &to_f64(&x_t));
                let emulated = gemv_device_order::<T>(m, n, &a_t, &x_t);
                let label = format!("{} random {m}x{n}", T::NAME);
                let got = d.run(stream, |d| d.launch_oxide(module, stream))?;
                check_vs_ref(
                    "oxide gemv",
                    &label,
                    &got,
                    &y_ref,
                    &scale,
                    |_| n,
                    &emulated,
                    true,
                )?;
                let got = d.run(stream, |d| d.launch_nvcc(&f_gemv, stream))?;
                check_vs_ref(
                    "nvcc gemv",
                    &label,
                    &got,
                    &y_ref,
                    &scale,
                    |_| n,
                    &emulated,
                    false,
                )?;
            }

            // Compulsory bytes (spec §7.4): A, x and y once each.
            let elems = m * n + n + m;
            let bytes = elems as f64 * elem;
            let n_copy = elems.div_ceil(2);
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

            let t_ox = time_launches(&cx.ctx, stream, || d.launch_oxide(module, stream))?;
            let t_nv = time_launches(&cx.ctx, stream, || d.launch_nvcc(&f_gemv, stream))?;
            // 2mn flops: one multiply and one add per matrix entry.
            let gflops = |median_us: f64| 2.0 * (m * n) as f64 / (median_us * 1e-6) / 1e9;
            let r = &cx.rows;
            rows.push(r.row(
                "gemv",
                "oxide",
                T::NAME,
                n,
                &t_ox,
                bytes,
                copy_peak,
                kernels::gemv_ptx_name::<T>(),
                Some(gflops(t_ox.median_us)),
                None,
            ));
            rows.push(r.row(
                "gemv",
                "nvcc",
                T::NAME,
                n,
                &t_nv,
                bytes,
                copy_peak,
                &format!("gemv_{}", T::NAME),
                Some(gflops(t_nv.median_us)),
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
                "{} n={n}: gemv oxide {:.1} us ({:.0} GB/s, {:.1} GFLOP/s){} | nvcc {:.1} us ({:.0} GB/s, {:.1} GFLOP/s){} | copy peak {:.0} GB/s",
                T::NAME,
                t_ox.median_us,
                bytes / (t_ox.median_us * 1e-6) / 1e9,
                gflops(t_ox.median_us),
                if t_ox.noisy { " noisy" } else { "" },
                t_nv.median_us,
                bytes / (t_nv.median_us * 1e-6) / 1e9,
                gflops(t_nv.median_us),
                if t_nv.noisy { " noisy" } else { "" },
                copy_peak,
            );
        }
        Ok(rows)
    }
}

fn main() {
    let args = Args::parse("gemv", DEFAULT_SIZES);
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
        embedded_markers: &["gemv"],
    };
    harness::run(ctx, stream, &Gemv { module }, &args, setup)
}
