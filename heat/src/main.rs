//! heat rung: the matrix-free five-point stencil `laplace5` (spec §5.1, §5.2)
//! checked against its f64 reference, its host emulation and the CSR
//! operator, and the heat equation u_t = Δu integrated with classical RK4
//! composed from it on the host (spec §5.3; the study is in `study.rs`).
//!
//! Run from this directory: `cargo oxide run -- --sizes 64 --precision both`.
//! A size is the grid dimension N; a vector has N² elements.

mod study;

use std::sync::Arc;

use cuda_core::{CudaContext, CudaStream, DeviceBuffer};
use oxnum::host::{CgBackend, DeviceCsr, Error, MAX_GRID, Ops, Scalar, StencilBackend};
use oxnum::kernels;
use oxnum::rk4::{Rk4Coeffs, Rk4Work, rk4_step};

use common::bounds::{check_rows, row_allowed, row_pair_allowed};
use common::harness::{self, Args, Compiler, RunContext, Rung, Setup, launch_raw};
use common::heat_ref::{T_END, heat_steps, superpose};
use common::laplacian::{laplace_csr, mode};
use common::nvcc_backend::{NvccBackend, NvccOp};
use common::refs::{laplace5_device_order, laplace5_ref, laplace5_terms, lcg};
use common::report::Row;
use common::timing::time_launches;

/// Grid dimensions N of spec §5.4.
const DEFAULT_SIZES: &[usize] = &[64, 128, 256, 512];
/// Grids checked on every invocation whatever `--sizes` is: one point, a
/// 2 × 2 grid with no interior, and two sides that are not a multiple of the
/// launch block (32 × 8), so partial blocks run.
const EDGE_GRIDS: [usize; 4] = [1, 2, 33, 100];
/// Largest grid the stencil is cross-checked against the stored matrix on:
/// the largest N with 4(N+1)² < 2²⁴. A choice of size (20.9 million stored
/// entries), not a limit of exactness: the entries of `laplace_csr(N)` are
/// exact in f32 for every N ≤ 4095, since (N+1)² ≤ 2²⁴ and 4 is a power of two.
const CSR_MAX_GRID: usize = 2046;
const BLOCK: u32 = 256;
const REF_PTX: &str = include_str!(concat!(env!("OUT_DIR"), "/ref.ptx"));

fn e<E: std::fmt::Debug>(what: &'static str) -> impl Fn(E) -> String {
    move |err| format!("{what}: {err:?}")
}

fn lib(what: &'static str) -> impl Fn(Error) -> String {
    move |err| format!("{what}: {err}")
}

fn to_t<T: Scalar>(v: &[f64]) -> Vec<T> {
    v.iter().map(|&x| T::from_f64(x)).collect()
}

fn to_f64<T: Scalar>(v: &[T]) -> Vec<f64> {
    v.iter().map(|x| x.to_f64()).collect()
}

fn same_bits<T: Scalar>(a: &[T], b: &[T]) -> usize {
    a.iter()
        .zip(b)
        .filter(|(x, y)| x.to_f64().to_bits() == y.to_f64().to_bits())
        .count()
}

/// The two test vectors of every kernel check, in f64 before rounding to `T`.
#[derive(Debug, Clone, Copy, PartialEq)]
enum Input {
    /// φ¹¹ + φ²¹: smooth, not an eigenvector, not symmetric under i ↔ j.
    TwoModes,
    /// N² values of `common::refs::lcg` from seed 7, in [−1, 1).
    Random,
}

impl Input {
    fn name(self) -> &'static str {
        match self {
            Input::TwoModes => "two modes",
            Input::Random => "random",
        }
    }

    fn build(self, n: usize) -> Vec<f64> {
        match self {
            Input::TwoModes => superpose(n, &[(1, 1), (2, 1)], |_, _| 1.0),
            Input::Random => {
                let mut seed = 7u64;
                (0..n * n).map(|_| lcg(&mut seed)).collect()
            }
        }
    }
}

/// The three stencil kernels.
#[derive(Debug, Clone, Copy, PartialEq)]
enum Kernel {
    Oxide,
    OxideUnchecked,
    Nvcc,
}

impl Kernel {
    fn name(self) -> &'static str {
        match self {
            Kernel::Oxide => "oxide laplace5",
            Kernel::OxideUnchecked => "oxide laplace5_unchecked",
            Kernel::Nvcc => "nvcc laplace5",
        }
    }
}

/// One grid size on the device: input, output, and both compilers' stencil.
struct Grid<'a, 'm, T: Scalar> {
    n: usize,
    h_inv2: T,
    stream: &'a Arc<CudaStream>,
    ops: &'a Ops<'m>,
    nvcc: NvccBackend<'a, T>,
    u: DeviceBuffer<T>,
    out: DeviceBuffer<T>,
}

impl<'a, 'm, T: Scalar> Grid<'a, 'm, T> {
    fn new(cx: &'a RunContext, ops: &'a Ops<'m>, n: usize) -> Result<Self, String> {
        let h2 = ((n + 1) * (n + 1)) as f64;
        let h_inv2 = T::from_f64(h2);
        if h_inv2.to_f64() != h2 {
            return Err(format!(
                "h_inv2 = (N+1)² = {h2} is not exact in {} at N={n}",
                T::NAME
            ));
        }
        let stream = &cx.stream;
        let op = NvccOp::Stencil {
            n: n as u32,
            h_inv2,
        };
        Ok(Grid {
            n,
            h_inv2,
            stream,
            ops,
            nvcc: NvccBackend::new(&cx.nv, stream, op)?,
            u: DeviceBuffer::zeroed(stream, n * n).map_err(e("u"))?,
            out: DeviceBuffer::zeroed(stream, n * n).map_err(e("out"))?,
        })
    }

    fn upload(&mut self, x: &[T]) -> Result<(), String> {
        self.u.copy_from_host(self.stream, x).map_err(e("upload u"))
    }

    /// out <- A_h u through `which`.
    fn launch(&mut self, which: Kernel) -> Result<(), Error> {
        let n = self.n as u32;
        match which {
            Kernel::Oxide => self.ops.laplace5(n, self.h_inv2, &self.u, &mut self.out),
            Kernel::OxideUnchecked => {
                self.ops
                    .laplace5_unchecked(n, self.h_inv2, &self.u, &mut self.out)
            }
            Kernel::Nvcc => self.nvcc.spmv(&self.u, &mut self.out),
        }
    }

    /// Fills `out` with NaN, runs `launch` on (u, out) and reads `out` back:
    /// an element the kernel failed to write stays NaN and fails the bound.
    fn run_with(
        &mut self,
        launch: impl FnOnce(&DeviceBuffer<T>, &mut DeviceBuffer<T>) -> Result<(), Error>,
    ) -> Result<Vec<T>, String> {
        let nan = vec![T::from_f64(f64::NAN); self.n * self.n];
        self.out
            .copy_from_host(self.stream, &nan)
            .map_err(e("poison out"))?;
        launch(&self.u, &mut self.out).map_err(lib("launch"))?;
        self.out.to_host_vec(self.stream).map_err(e("read out"))
    }

    fn run(&mut self, which: Kernel) -> Result<Vec<T>, String> {
        let nan = vec![T::from_f64(f64::NAN); self.n * self.n];
        self.out
            .copy_from_host(self.stream, &nan)
            .map_err(e("poison out"))?;
        self.launch(which).map_err(lib(which.name()))?;
        self.out.to_host_vec(self.stream).map_err(e("read out"))
    }
}

/// What K1 leaves for K2: the input's scale and both compilers' results.
struct Checked<T> {
    scale: Vec<f64>,
    oxide: Vec<T>,
    nvcc: Vec<T>,
}

/// K1. Each of the three kernels on `input` against the sequential f64
/// reference under the per-row bound of spec §6 (`row_allowed` with the
/// row's structural term count), and against the host emulation of the
/// device expression bit for bit. The bitwise part is required of all three:
/// 4·c is exact, so the expression has one IEEE value whether or not a
/// compiler contracts 4·c − w, and nvcc was measured equal on every input
/// before it was made a requirement.
fn check_kernels<T: Scalar>(g: &mut Grid<'_, '_, T>, input: Input) -> Result<Checked<T>, String> {
    let n = g.n;
    let x_t = to_t::<T>(&input.build(n));
    let x64 = to_f64(&x_t);
    g.upload(&x_t)?;
    let (y_ref, scale) = laplace5_ref(n, &x64);
    let emulated = laplace5_device_order::<T>(n, g.h_inv2, &x_t);
    let label = format!("{} N={n} {}", T::NAME, input.name());
    let mut results = Vec::new();
    for which in [Kernel::Oxide, Kernel::OxideUnchecked, Kernel::Nvcc] {
        let got = g.run(which)?;
        let rel = check_rows(&to_f64(&got), &y_ref, &scale, |k| {
            row_allowed(T::UNIT_ROUNDOFF, laplace5_terms(n, k), scale[k])
        })
        .map_err(|v| format!("{} {label}: row {v}", which.name()))?;
        let equal = same_bits(&got, &emulated);
        let bitwise = equal == n * n;
        println!(
            "{} {label}: max_k |out_k - ref_k|/s_k = {:.2} u, bitwise {} emulator",
            which.name(),
            rel / T::UNIT_ROUNDOFF,
            if bitwise { "==" } else { "!=" }
        );
        if !bitwise {
            let k = (0..n * n)
                .find(|&k| got[k].to_f64().to_bits() != emulated[k].to_f64().to_bits())
                .unwrap_or(0);
            return Err(format!(
                "{} {label}: {} of {} rows differ bitwise from the host emulation; first at row {k}: device {:#018x}, emulation {:#018x} (bits of the value widened to f64)",
                which.name(),
                n * n - equal,
                n * n,
                got[k].to_f64().to_bits(),
                emulated[k].to_f64().to_bits()
            ));
        }
        results.push(got);
    }
    let [oxide, _, nvcc]: [Vec<T>; 3] = results
        .try_into()
        .map_err(|_| "three kernels, three results".to_string())?;
    Ok(Checked { scale, oxide, nvcc })
}

/// K2. The stencil against `spmv_csr` on `laplace_csr(N)`, per compiler,
/// under `row_pair_allowed` = 2γ_t(u_T)·s_k per row. The two are not bitwise
/// equal: `spmv_csr` rounds each product and adds lanes in a tree, the
/// stencil sums first and scales once.
fn cross_check<T: Scalar>(
    g: &mut Grid<'_, '_, T>,
    a: &DeviceCsr<T>,
    nv_csr: &mut NvccBackend<'_, T>,
    input: Input,
    k1: &Checked<T>,
) -> Result<(), String> {
    let n = g.n;
    let ops = g.ops;
    let label = format!("{} N={n} {}", T::NAME, input.name());
    let csr_ox = g.run_with(|u, out| ops.spmv(a, u, out))?;
    let csr_nv = g.run_with(|u, out| nv_csr.spmv(u, out))?;
    for (who, stencil, csr) in [("oxide", &k1.oxide, &csr_ox), ("nvcc", &k1.nvcc, &csr_nv)] {
        let rel = check_rows(&to_f64(stencil), &to_f64(csr), &k1.scale, |k| {
            row_pair_allowed(T::UNIT_ROUNDOFF, laplace5_terms(n, k), k1.scale[k])
        })
        .map_err(|v| format!("{who} laplace5 vs spmv_csr {label}: row {v}"))?;
        println!(
            "{who} laplace5 vs spmv_csr {label}: max_k |diff_k|/s_k = {:.2} u, {} of {} rows bitwise equal",
            rel / T::UNIT_ROUNDOFF,
            same_bits(stencil, csr),
            n * n
        );
    }
    Ok(())
}

/// K3. A wrong-length buffer is refused by both host wrappers before any
/// launch: `out` one element short (one long on the one-point grid), then `u`.
fn refuses_wrong_lengths<T: Scalar>(g: &Grid<'_, '_, T>) -> Result<(), String> {
    let m = g.n * g.n;
    let wrong = if m > 1 { m - 1 } else { m + 1 };
    let mut bad = DeviceBuffer::<T>::zeroed(g.stream, wrong).map_err(e("wrong-length buffer"))?;
    let mut good = DeviceBuffer::<T>::zeroed(g.stream, m).map_err(e("buffer"))?;
    let n = g.n as u32;
    let results = [
        ("laplace5, out", g.ops.laplace5(n, g.h_inv2, &g.u, &mut bad)),
        (
            "laplace5_unchecked, out",
            g.ops.laplace5_unchecked(n, g.h_inv2, &g.u, &mut bad),
        ),
        ("laplace5, u", g.ops.laplace5(n, g.h_inv2, &bad, &mut good)),
        (
            "laplace5_unchecked, u",
            g.ops.laplace5_unchecked(n, g.h_inv2, &bad, &mut good),
        ),
    ];
    for (what, res) in results {
        if !matches!(res, Err(Error::LengthMismatch { .. })) {
            return Err(format!(
                "{} N={}: {what} of length {wrong} instead of {m} was not refused: {res:?}",
                T::NAME,
                g.n
            ));
        }
    }
    Ok(())
}

struct Heat {
    module: kernels::LoadedModule,
}

impl Rung for Heat {
    const NAME: &'static str = "heat";
    const DEFAULT_SIZES: &'static [usize] = DEFAULT_SIZES;
    /// {laplace5, laplace5_unchecked, copy, rk4_step, copy_rk4} per size.
    const CONFIGS_PER_SIZE: usize = 5;
    fn run_f32(&self, cx: &RunContext, sizes: &[usize]) -> Result<Vec<Row>, String> {
        self.run_precision::<f32>(cx, sizes)
    }
    fn run_f64(&self, cx: &RunContext, sizes: &[usize]) -> Result<Vec<Row>, String> {
        self.run_precision::<f64>(cx, sizes)
    }
}

impl Heat {
    fn run_precision<T: Scalar>(
        &self,
        cx: &RunContext,
        sizes: &[usize],
    ) -> Result<Vec<Row>, String> {
        let stream = &cx.stream;
        let ops = Ops::new(&self.module, stream.clone());
        let elem = std::mem::size_of::<T>() as f64;
        let mut rows = Vec::new();
        if let Some(bad) = sizes.iter().find(|&&n| n == 0 || n > MAX_GRID) {
            return Err(format!("grid size {bad} outside 1..={MAX_GRID}"));
        }

        // K0: grids the default sweep never produces.
        for n in EDGE_GRIDS {
            let mut g = Grid::<T>::new(cx, &ops, n)?;
            check_kernels(&mut g, Input::Random)?;
        }

        // The parts of the heat study that do not depend on the sizes.
        study::fixed_checks::<T>(&ops)?;
        let mut study_errors = Vec::new();

        for &n_grid in sizes {
            let mut g = Grid::<T>::new(cx, &ops, n_grid)?;
            let csr = if n_grid <= CSR_MAX_GRID {
                let a = DeviceCsr::<T>::upload(stream, &laplace_csr(n_grid))
                    .map_err(lib("upload A_h"))?;
                Some(a)
            } else {
                println!(
                    "{} N={n_grid}: laplace5 vs spmv_csr skipped (the cross-check runs for N <= {CSR_MAX_GRID})",
                    T::NAME
                );
                None
            };
            for input in [Input::TwoModes, Input::Random] {
                let k1 = check_kernels(&mut g, input)?;
                if let Some(a) = &csr {
                    let mut nv_csr = NvccBackend::new(&cx.nv, stream, NvccOp::Csr(a))?;
                    cross_check(&mut g, a, &mut nv_csr, input, &k1)?;
                }
            }
            drop(csr);
            refuses_wrong_lengths(&g)?;

            // The heat study at this size; the run on the CSR operator only
            // at the first requested size and only where it is cheap.
            if (2..=study::STUDY_MAX_GRID).contains(&n_grid) {
                let with_csr = n_grid == sizes[0] && n_grid <= 128;
                let t0 = std::time::Instant::now();
                study_errors.push(study::size_study::<T>(cx, &ops, n_grid, with_csr)?);
                println!(
                    "{} N={n_grid}: heat study took {:.1} s",
                    T::NAME,
                    t0.elapsed().as_secs_f64()
                );
            } else {
                println!(
                    "{} N={n_grid}: heat study skipped (it runs for 2 <= N <= {})",
                    T::NAME,
                    study::STUDY_MAX_GRID
                );
            }

            // Timing. Compulsory bytes of one stencil application (spec
            // §7.4): u read once, out written once. The copy reference moves
            // the same bytes: N² elements in, N² out.
            let m = n_grid * n_grid;
            let bytes = 2.0 * m as f64 * elem;
            g.upload(&to_t::<T>(&Input::TwoModes.build(n_grid)))?;
            let x_copy = DeviceBuffer::<T>::zeroed(stream, m).map_err(e("copy in"))?;
            let mut out_copy = DeviceBuffer::<T>::zeroed(stream, m).map_err(e("copy out"))?;
            let f_copy = cx
                .nv
                .load_function(&format!("copy_{}", T::NAME))
                .map_err(e("load copy"))?;
            let (t_copy_ox, t_copy_nv, copy_peak) =
                harness::copy_peak(cx, bytes, |which| match which {
                    Compiler::Oxide => ops.copy(&x_copy, &mut out_copy).map_err(lib("oxide copy")),
                    // SAFETY: two pointers then the element count; both hold m.
                    Compiler::Nvcc => unsafe {
                        launch_raw(
                            &f_copy,
                            stream,
                            (m as u32).div_ceil(BLOCK),
                            BLOCK,
                            &[x_copy.cu_deviceptr(), out_copy.cu_deviceptr()],
                            &[m as u32],
                        )
                    }
                    .map_err(e("nvcc copy")),
                })?;

            let r = &cx.rows;
            let nv_name = |stem: &str| format!("{stem}_{}", T::NAME);
            // FLOPs of one application (spec §7.4): 6 per grid point.
            let gflops = |median_us: f64| Some(6.0 * m as f64 / (median_us * 1e-6) / 1e9);
            for (variant, which, symbol) in [
                ("laplace5", Kernel::Oxide, kernels::laplace5_ptx_name::<T>()),
                (
                    "laplace5_unchecked",
                    Kernel::OxideUnchecked,
                    kernels::laplace5_unchecked_ptx_name::<T>(),
                ),
            ] {
                let t_ox = time_launches(&cx.ctx, stream, || g.launch(which))?;
                // nvcc has no unchecked variant: its row is the same kernel,
                // re-timed, so both rows are real measurements.
                let t_nv = time_launches(&cx.ctx, stream, || g.launch(Kernel::Nvcc))?;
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
                rows.push(r.row(
                    variant,
                    "oxide",
                    T::NAME,
                    n_grid,
                    &t_ox,
                    bytes,
                    copy_peak,
                    symbol,
                    gflops(t_ox.median_us),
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
                    &nv_name("laplace5"),
                    gflops(t_nv.median_us),
                    None,
                ));
            }
            rows.push(r.row(
                "copy",
                "oxide",
                T::NAME,
                n_grid,
                &t_copy_ox,
                bytes,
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
                bytes,
                copy_peak,
                &nv_name("copy"),
                None,
                None,
            ));
            drop((x_copy, out_copy));

            // One RK4 step: the 15 launches of `oxnum::rk4`. Compulsory bytes
            // (spec §7.4): 4 stencil applications reading one vector and
            // writing one, 7 axpys reading two and writing one, 4 copies
            // reading one and writing one: (8 + 21 + 8)·N² elements. The step
            // size is the study's rule at every N. The state is φ¹¹, uploaded
            // once; the 110 steps of one timing leave it at 110 steps of
            // decay, far from the subnormals.
            let rk4_bytes = 37.0 * m as f64 * elem;
            let c = Rk4Coeffs::<T>::new(T_END / heat_steps(n_grid) as f64);
            let u0 = to_t::<T>(&mode(n_grid, 1, 1));
            let mut ox = StencilBackend::<T>::new(&ops, n_grid).map_err(lib("stencil backend"))?;
            let (side, h_inv2) = ox.grid();
            let mut nv = NvccBackend::new(&cx.nv, stream, NvccOp::Stencil { n: side, h_inv2 })?;
            let mut w = Rk4Work::<T>::new(stream, m).map_err(lib("rk4 work"))?;
            let mut u = DeviceBuffer::from_host(stream, &u0).map_err(e("upload u0"))?;
            let t_rk_ox = time_launches(&cx.ctx, stream, || rk4_step(&mut ox, &c, &mut u, &mut w))?;
            let mut u = DeviceBuffer::from_host(stream, &u0).map_err(e("upload u0"))?;
            let t_rk_nv = time_launches(&cx.ctx, stream, || rk4_step(&mut nv, &c, &mut u, &mut w))?;
            drop((u, w));

            // Its copy reference moves the same bytes: ⌈37N²/2⌉ elements in,
            // as many out.
            let n_rk = (37 * m).div_ceil(2);
            let rk4_copy_bytes = 2.0 * n_rk as f64 * elem;
            let x_copy = DeviceBuffer::<T>::zeroed(stream, n_rk).map_err(e("copy_rk4 in"))?;
            let mut out_copy =
                DeviceBuffer::<T>::zeroed(stream, n_rk).map_err(e("copy_rk4 out"))?;
            let (t_rkc_ox, t_rkc_nv, rk4_peak) =
                harness::copy_peak(cx, rk4_copy_bytes, |which| match which {
                    Compiler::Oxide => ops.copy(&x_copy, &mut out_copy).map_err(lib("oxide copy")),
                    // SAFETY: two pointers then the element count; both hold n_rk.
                    Compiler::Nvcc => unsafe {
                        launch_raw(
                            &f_copy,
                            stream,
                            (n_rk as u32).div_ceil(BLOCK),
                            BLOCK,
                            &[x_copy.cu_deviceptr(), out_copy.cu_deviceptr()],
                            &[n_rk as u32],
                        )
                    }
                    .map_err(e("nvcc copy")),
                })?;
            println!(
                "{} N={n_grid}: rk4_step oxide {:.1} us ({:.0} GB/s){} | nvcc {:.1} us ({:.0} GB/s){} | copy peak {:.0} GB/s",
                T::NAME,
                t_rk_ox.median_us,
                rk4_bytes / (t_rk_ox.median_us * 1e-6) / 1e9,
                if t_rk_ox.noisy { " noisy" } else { "" },
                t_rk_nv.median_us,
                rk4_bytes / (t_rk_nv.median_us * 1e-6) / 1e9,
                if t_rk_nv.noisy { " noisy" } else { "" },
                rk4_peak,
            );
            // The static columns of an rk4_step row are those of its stencil
            // entry, as cg_iter's are those of its spmv.
            for (variant, t_o, t_n, by, sym_o, sym_n) in [
                (
                    "rk4_step",
                    &t_rk_ox,
                    &t_rk_nv,
                    rk4_bytes,
                    kernels::laplace5_ptx_name::<T>(),
                    nv_name("laplace5"),
                ),
                (
                    "copy_rk4",
                    &t_rkc_ox,
                    &t_rkc_nv,
                    rk4_copy_bytes,
                    kernels::copy_ptx_name::<T>(),
                    nv_name("copy"),
                ),
            ] {
                rows.push(r.row(
                    variant,
                    "oxide",
                    T::NAME,
                    n_grid,
                    t_o,
                    by,
                    rk4_peak,
                    sym_o,
                    None,
                    None,
                ));
                rows.push(r.row(
                    variant,
                    "nvcc",
                    T::NAME,
                    n_grid,
                    t_n,
                    by,
                    rk4_peak,
                    &sym_n,
                    None,
                    None,
                ));
            }
        }

        // H4: second order in space over the four default grids.
        if sizes == DEFAULT_SIZES {
            study::default_slopes::<T>(&study_errors)?;
        }
        Ok(rows)
    }
}

fn main() {
    let args = Args::parse("heat", DEFAULT_SIZES);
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
        embedded_markers: &["laplace5"],
    };
    harness::run(ctx, stream, &Heat { module }, &args, setup)
}
