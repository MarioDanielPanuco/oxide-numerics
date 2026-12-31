//! cg rung: unpreconditioned conjugate gradients on the Poisson problem of
//! spec §5.3, A_h u_h = 2π²·u* from x₀ = 0, through `oxnum::host::cg_with`.
//!
//! Run from this directory: `cargo oxide run -- --sizes 64 --precision both`.
//! A size is the grid dimension N; the system has N² unknowns.

use std::sync::Arc;

use cuda_core::{CudaContext, CudaStream, DeviceBuffer};
use oxnum::csr::Csr;
use oxnum::host::{
    self, CgBackend, CgOptions, CgOutcome, CgStop, DeviceCsr, Error, Ops, OpsBackend, Scalar,
    StencilBackend,
};
use oxnum::kernels;

use common::bounds::{grid_errors, loglog_slope};
use common::cg_ref::{Arith, CgRefOptions, StopRule, backward_error, cg_ref_with};
use common::harness::{self, Args, Compiler, RunContext, Rung, Setup, launch_raw};
use common::laplacian::{laplace_csr, manufactured};
use common::nvcc_backend::{NvccBackend, NvccOp};
use common::report::Row;
use common::timing::time_launches;

/// Grid dimensions N of spec §5.4.
const DEFAULT_SIZES: &[usize] = &[64, 128, 256, 512];
const BLOCK: u32 = 256;
const REF_PTX: &str = include_str!(concat!(env!("OUT_DIR"), "/ref.ptx"));

fn e<E: std::fmt::Debug>(what: &'static str) -> impl Fn(E) -> String {
    move |err| format!("{what}: {err:?}")
}

fn lib(what: &'static str) -> impl Fn(Error) -> String {
    move |err| format!("{what}: {err}")
}

/// Backward-error tolerance of spec §6 for `T`.
fn tol<T: Scalar>() -> f64 {
    if T::NAME == "f32" { 1e-6 } else { 1e-12 }
}

/// The spec's bound on ‖A_h‖₂: 8/h² = 8(N+1)².
fn norm_a(n_grid: usize) -> f64 {
    8.0 * ((n_grid + 1) * (n_grid + 1)) as f64
}

/// Right-hand sides solved at every size.
#[derive(Debug, Clone, Copy, PartialEq)]
enum Rhs {
    /// f = 2π²·u* on the grid (spec §5.3). u* sampled on the grid is an
    /// eigenvector of A_h, so the Krylov space is one-dimensional and CG
    /// stops after one iteration: this checks the discretization, not the loop.
    Poisson,
    /// f ≡ 1: every odd-odd eigenmode is excited, so the solve runs O(N)
    /// iterations and exercises the direction update.
    Ones,
}

impl Rhs {
    fn name(self) -> &'static str {
        match self {
            Rhs::Poisson => "f=2pi^2 u*",
            Rhs::Ones => "f=1",
        }
    }
}

/// One size's system on the device plus what the host checks need.
struct Problem<T: Scalar> {
    n_grid: usize,
    rhs: Rhs,
    csr: Csr,
    a: DeviceCsr<T>,
    b: DeviceBuffer<T>,
    /// b after rounding to T, in f64.
    b64: Vec<f64>,
    u_star: Vec<f64>,
}

impl<T: Scalar> Problem<T> {
    fn new(stream: &Arc<CudaStream>, n_grid: usize, rhs: Rhs) -> Result<Self, String> {
        if n_grid == 0 || n_grid > 2046 {
            return Err(format!("grid size {n_grid} outside 1..=2046"));
        }
        let csr = laplace_csr(n_grid);
        let u_star = manufactured(n_grid);
        let c = 2.0 * std::f64::consts::PI * std::f64::consts::PI;
        let b_t: Vec<T> = match rhs {
            Rhs::Poisson => u_star.iter().map(|&u| T::from_f64(c * u)).collect(),
            Rhs::Ones => vec![T::ONE; u_star.len()],
        };
        Ok(Problem {
            n_grid,
            rhs,
            a: DeviceCsr::upload(stream, &csr).map_err(lib("upload A_h"))?,
            b: DeviceBuffer::from_host(stream, &b_t).map_err(e("upload b"))?,
            b64: b_t.iter().map(|v| v.to_f64()).collect(),
            csr,
            u_star,
        })
    }

    fn opts(&self) -> CgOptions {
        CgOptions {
            // Half the checked tolerance: the solver decides on a residual
            // computed in T, the check on one recomputed in f64, and in f32 the
            // two differ by up to ~10% of tol.
            tol: 0.5 * tol::<T>(),
            max_iter: 10 * self.n_grid,
            norm_a: norm_a(self.n_grid),
        }
    }

    /// Solves from x₀ = 0 on `be` and returns the outcome with x read back.
    fn solve<B: CgBackend<T>>(
        &self,
        stream: &Arc<CudaStream>,
        be: &mut B,
    ) -> Result<(CgOutcome, Vec<T>, f64), String> {
        let mut x = DeviceBuffer::<T>::zeroed(stream, self.b.len()).map_err(e("x"))?;
        let t0 = std::time::Instant::now();
        let out = host::cg_with(be, &self.b, &mut x, &self.opts()).map_err(lib("cg"))?;
        let x_host = x.to_host_vec(stream).map_err(e("read x"))?;
        Ok((out, x_host, t0.elapsed().as_secs_f64() * 1e3))
    }

    /// Checks 1 and 2 of the rung: the stop reason and the backward error of
    /// the T-rounded x recomputed in f64. Returns (backward error, relative
    /// residual).
    fn check(&self, who: &str, out: &CgOutcome, x: &[T]) -> Result<(f64, f64), String> {
        let label = format!("{who} cg {} N={} {}", T::NAME, self.n_grid, self.rhs.name());
        if out.stop == CgStop::MaxIter {
            return Err(format!(
                "{label}: no convergence in {} iterations, recursive ||r||_2 = {:e}",
                out.iterations, out.residual_norm
            ));
        }
        let x64: Vec<f64> = x.iter().map(|v| v.to_f64()).collect();
        let bwd = backward_error(&self.csr, &x64, &self.b64, norm_a(self.n_grid));
        let norm2 = |v: &[f64]| v.iter().map(|t| t * t).sum::<f64>().sqrt();
        let r: Vec<f64> = (0..self.csr.n_rows)
            .map(|k| self.b64[k] - self.csr.row(k).map(|(c, v)| v * x64[c]).sum::<f64>())
            .collect();
        let rel = norm2(&r) / norm2(&self.b64);
        println!(
            "{label}: {:?} after {} iterations, ||b - A x||_2 / (8/h^2 ||x||_2 + ||b||_2) = {bwd:e}, ||b - A x||_2 / ||b||_2 = {rel:e}",
            out.stop, out.iterations
        );
        if bwd.is_nan() || bwd > tol::<T>() {
            return Err(format!(
                "{label}: backward error {bwd:e} > tol {:e}",
                tol::<T>()
            ));
        }
        Ok((bwd, rel))
    }

    /// (‖x − u*‖_h, ‖x − u*‖_∞) with ‖v‖_h = h·‖v‖₂, in f64.
    fn errors(&self, x: &[T]) -> (f64, f64) {
        let x64: Vec<f64> = x.iter().map(|v| v.to_f64()).collect();
        grid_errors(self.n_grid, &x64, &self.u_star)
    }
}

fn bits_equal<T: Scalar>(a: &[T], b: &[T]) -> bool {
    a.len() == b.len()
        && a.iter()
            .zip(b)
            .all(|(x, y)| x.to_f64().to_bits() == y.to_f64().to_bits())
}

/// Device vectors of the timed iteration; contents are arbitrary but finite.
struct IterBuffers<T: Scalar> {
    x: DeviceBuffer<T>,
    r: DeviceBuffer<T>,
    p: DeviceBuffer<T>,
    ap: DeviceBuffer<T>,
    z: DeviceBuffer<T>,
}

impl<T: Scalar> IterBuffers<T> {
    fn new(stream: &Arc<CudaStream>, b: &[f64]) -> Result<Self, String> {
        let b_t: Vec<T> = b.iter().map(|&v| T::from_f64(v)).collect();
        let from = |what| DeviceBuffer::from_host(stream, &b_t).map_err(e(what));
        Ok(IterBuffers {
            x: DeviceBuffer::zeroed(stream, b.len()).map_err(e("x"))?,
            r: from("r")?,
            p: from("p")?,
            ap: DeviceBuffer::zeroed(stream, b.len()).map_err(e("Ap"))?,
            z: DeviceBuffer::zeroed(stream, b.len()).map_err(e("z"))?,
        })
    }

    /// The launches of one `cg_with` iteration in its order, no host
    /// read-back, with α = β = 0 so repeated launches leave x, r and p
    /// unchanged and every sample moves the same data.
    fn launch<B: CgBackend<T>>(&mut self, be: &mut B) -> Result<(), Error> {
        be.spmv(&self.p, &mut self.ap)?;
        be.dot_launch(&self.p, &self.ap)?;
        be.axpy(T::ZERO, &self.p, &mut self.x)?;
        be.axpy(T::ZERO, &self.ap, &mut self.r)?;
        be.dot_launch(&self.r, &self.r)?;
        be.dot_launch(&self.x, &self.x)?;
        be.copy(&self.r, &mut self.z)?;
        be.axpy(T::ZERO, &self.p, &mut self.z)
    }
}

struct Cg {
    module: kernels::LoadedModule,
}

impl Rung for Cg {
    const NAME: &'static str = "cg";
    const DEFAULT_SIZES: &'static [usize] = DEFAULT_SIZES;
    /// {cg_iter, copy} per size.
    const CONFIGS_PER_SIZE: usize = 2;
    fn run_f32(&self, cx: &RunContext, sizes: &[usize]) -> Result<Vec<Row>, String> {
        self.run_precision::<f32>(cx, sizes)
    }
    fn run_f64(&self, cx: &RunContext, sizes: &[usize]) -> Result<Vec<Row>, String> {
        self.run_precision::<f64>(cx, sizes)
    }
}

impl Cg {
    fn run_precision<T: Scalar>(
        &self,
        cx: &RunContext,
        sizes: &[usize],
    ) -> Result<Vec<Row>, String> {
        let stream = &cx.stream;
        let ops = Ops::new(&self.module, stream.clone());
        let elem = std::mem::size_of::<T>() as f64;
        let is_f64 = T::NAME == "f64";
        let mut rows = Vec::new();
        let (mut hs, mut e_h, mut e_max) = (Vec::new(), Vec::new(), Vec::new());

        for &n_grid in sizes {
            for rhs in [Rhs::Poisson, Rhs::Ones] {
                let p = Problem::<T>::new(stream, n_grid, rhs)?;
                let tag = format!("{} N={n_grid} {}", T::NAME, rhs.name());
                let mut oxide = OpsBackend::new(&ops, &p.a).map_err(lib("oxide backend"))?;
                let mut nvcc = NvccBackend::new(&cx.nv, &cx.stream, NvccOp::Csr(&p.a))?;

                // 1, 2: solve and backward error.
                let (out, x, _) = p.solve(stream, &mut oxide)?;
                p.check("oxide", &out, &x)?;

                // 3: determinism on the same binary.
                let (out2, x2, ms) = p.solve(stream, &mut oxide)?;
                let same_bits = x
                    .iter()
                    .zip(&x2)
                    .all(|(a, b)| a.to_f64().to_bits() == b.to_f64().to_bits());
                if out2.iterations != out.iterations || !same_bits {
                    return Err(format!(
                        "oxide cg {tag}: second solve differs (iterations {} vs {}, x bitwise equal: {same_bits})",
                        out.iterations, out2.iterations
                    ));
                }

                // 4: the same loop on the nvcc twins.
                let (out_nv, x_nv, ms_nv) = p.solve(stream, &mut nvcc)?;
                p.check("nvcc", &out_nv, &x_nv)?;
                let nv_bits = x
                    .iter()
                    .zip(&x_nv)
                    .all(|(a, b)| a.to_f64().to_bits() == b.to_f64().to_bits());
                println!(
                    "{tag}: oxide {} iterations in {ms:.1} ms (second solve, bitwise identical to the first) | nvcc {} iterations in {ms_nv:.1} ms, x bitwise equal to oxide: {nv_bits}",
                    out.iterations, out_nv.iterations
                );
                if out_nv.iterations != out.iterations || !nv_bits {
                    return Err(format!(
                        "nvcc cg {tag}: differs from oxide (iterations {} vs {}, x bitwise equal: {nv_bits})",
                        out_nv.iterations, out.iterations
                    ));
                }

                // 7: a tolerance below what T can reach must not be reported
                // as converged (the recursive residual keeps shrinking after
                // the true one has stalled).
                if rhs == Rhs::Ones {
                    let mut x_low = DeviceBuffer::<T>::zeroed(stream, p.b.len()).map_err(e("x"))?;
                    let low = CgOptions {
                        tol: tol::<T>() * 1e-6,
                        ..p.opts()
                    };
                    let out_low =
                        host::cg_with(&mut oxide, &p.b, &mut x_low, &low).map_err(lib("cg"))?;
                    println!(
                        "{tag}: tol {:e} (below the {} floor): {:?} after {} iterations",
                        low.tol,
                        T::NAME,
                        out_low.stop,
                        out_low.iterations
                    );
                    if out_low.stop != CgStop::Stagnated {
                        return Err(format!(
                            "oxide cg {tag}: tol {:e} reported {:?}, expected Stagnated",
                            low.tol, out_low.stop
                        ));
                    }
                    // 8: a right-hand side of the wrong length is refused.
                    let short =
                        DeviceBuffer::<T>::zeroed(stream, p.b.len() - 1).map_err(e("short b"))?;
                    let mut x_short =
                        DeviceBuffer::<T>::zeroed(stream, p.b.len() - 1).map_err(e("short x"))?;
                    for (who, res) in [
                        (
                            "oxide",
                            host::cg_with(&mut oxide, &short, &mut x_short, &p.opts()),
                        ),
                        (
                            "nvcc",
                            host::cg_with(&mut nvcc, &short, &mut x_short, &p.opts()),
                        ),
                    ] {
                        if !matches!(res, Err(Error::LengthMismatch { .. })) {
                            return Err(format!(
                                "{who} cg {tag}: b one element short was not refused: {res:?}"
                            ));
                        }
                    }
                }

                // 5: discretization error against u*.
                if rhs == Rhs::Poisson {
                    let (eh, emax) = p.errors(&x);
                    println!(
                        "{} N={n_grid}: h ||u_h - u*||_2 = {eh:e}, ||u_h - u*||_inf = {emax:e}",
                        T::NAME
                    );
                    hs.push(1.0 / (n_grid + 1) as f64);
                    e_h.push(eh);
                    e_max.push(emax);
                }

                // 6: iteration count against the sequential f64 reference.
                let mut ref_iterations = None;
                if is_f64 {
                    let reference = cg_ref_with(
                        &p.csr,
                        &p.b64,
                        &CgRefOptions {
                            tol: 0.5 * tol::<T>(),
                            max_iter: 10 * n_grid,
                            norm_a: norm_a(n_grid),
                            rule: StopRule::BackwardError,
                            arith: Arith::F64,
                        },
                    );
                    println!(
                        "{tag}: iterations oxide {} | sequential f64 reference {}",
                        out.iterations, reference.iterations
                    );
                    if out.iterations.abs_diff(reference.iterations) > 2 {
                        return Err(format!(
                            "oxide cg {tag}: {} iterations, reference {} (allowed difference 2)",
                            out.iterations, reference.iterations
                        ));
                    }
                    ref_iterations = Some(reference.iterations);
                }

                // 9: the same solve matrix-free, the stencil kernel as A_h
                // (spec §5.2). Checked against the CSR matrix in f64, as 1, 2.
                let mut oxide_mf =
                    StencilBackend::<T>::new(&ops, n_grid).map_err(lib("stencil backend"))?;
                let (side, h_inv2) = oxide_mf.grid();
                let mut nvcc_mf =
                    NvccBackend::new(&cx.nv, stream, NvccOp::Stencil { n: side, h_inv2 })?;
                let (out_mf, x_mf, _) = p.solve(stream, &mut oxide_mf)?;
                p.check("oxide-mf", &out_mf, &x_mf)?;
                let (out_mf2, x_mf2, ms_mf) = p.solve(stream, &mut oxide_mf)?;
                let mf_same = bits_equal(&x_mf, &x_mf2);
                if out_mf2.iterations != out_mf.iterations || !mf_same {
                    return Err(format!(
                        "oxide-mf cg {tag}: second solve differs (iterations {} vs {}, x bitwise equal: {mf_same})",
                        out_mf.iterations, out_mf2.iterations
                    ));
                }
                let (out_mf_nv, x_mf_nv, ms_mf_nv) = p.solve(stream, &mut nvcc_mf)?;
                p.check("nvcc-mf", &out_mf_nv, &x_mf_nv)?;
                let mf_nv_bits = bits_equal(&x_mf, &x_mf_nv);
                println!(
                    "{tag}: matrix-free: oxide-mf {:?} after {} iterations in {ms_mf:.1} ms (second solve, bitwise identical to the first) | nvcc-mf {:?} after {} iterations in {ms_mf_nv:.1} ms, x bitwise equal to oxide-mf: {mf_nv_bits} | CSR solve {} iterations{}",
                    out_mf.stop,
                    out_mf.iterations,
                    out_mf_nv.stop,
                    out_mf_nv.iterations,
                    out.iterations,
                    match ref_iterations {
                        Some(r) => format!(" | sequential f64 reference {r}"),
                        None => String::new(),
                    }
                );
                // Measured equal at every N, in both precisions and both
                // indexing modes, before it was required: the stencil is
                // bitwise the same on both compilers (heat rung, K1), and so
                // are axpy, copy and the dot.
                if out_mf_nv.iterations != out_mf.iterations || !mf_nv_bits {
                    return Err(format!(
                        "nvcc-mf cg {tag}: differs from oxide-mf (iterations {} vs {}, x bitwise equal: {mf_nv_bits})",
                        out_mf_nv.iterations, out_mf.iterations
                    ));
                }
                // The CSR solve's count is printed above and not required
                // equal: the two operators round differently (heat rung, K2),
                // so neither x nor, in principle, the count need agree.
                if let Some(r) = ref_iterations
                    && out_mf.iterations.abs_diff(r) > 2
                {
                    return Err(format!(
                        "oxide-mf cg {tag}: {} iterations, reference {r} (allowed difference 2)",
                        out_mf.iterations
                    ));
                }
            }
            let p = Problem::<T>::new(stream, n_grid, Rhs::Poisson)?;
            let mut oxide = OpsBackend::new(&ops, &p.a).map_err(lib("oxide backend"))?;
            let mut nvcc = NvccBackend::new(&cx.nv, &cx.stream, NvccOp::Csr(&p.a))?;

            // Timing: one iteration's launches. Compulsory bytes (spec §7.4):
            // the spmv (values and column indices, row offsets, x and y once
            // each), three dots (p·Ap reads two vectors, r·r and x·x one each),
            // three axpys reading
            // two and writing one, one copy reading and writing one. The
            // second dot stage (one block over ≤ ⌈m/2048⌉ partials) is not counted.
            let (m, nnz) = (p.csr.n_rows as f64, p.csr.nnz() as f64);
            let bytes = nnz * (elem + 4.0)
                + (m + 1.0) * 4.0
                + 2.0 * m * elem
                + 4.0 * m * elem
                + 3.0 * 3.0 * m * elem
                + 2.0 * m * elem;
            let n_copy = (bytes / (2.0 * elem)).ceil() as usize;
            let copy_bytes = 2.0 * n_copy as f64 * elem;
            let x_copy = DeviceBuffer::<T>::zeroed(stream, n_copy).map_err(e("copy in"))?;
            let mut out_copy = DeviceBuffer::<T>::zeroed(stream, n_copy).map_err(e("copy out"))?;
            let f_copy = cx
                .nv
                .load_function(&format!("copy_{}", T::NAME))
                .map_err(e("load copy"))?;
            let (t_copy_ox, t_copy_nv, copy_peak) =
                harness::copy_peak(cx, copy_bytes, |which| match which {
                    Compiler::Oxide => ops.copy(&x_copy, &mut out_copy).map_err(lib("oxide copy")),
                    // SAFETY: two pointers then the element count; both hold n_copy.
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

            let mut it = IterBuffers::<T>::new(stream, &p.b64)?;
            let t_ox = time_launches(&cx.ctx, stream, || it.launch(&mut oxide))?;
            let t_nv = time_launches(&cx.ctx, stream, || it.launch(&mut nvcc))?;
            println!(
                "{} N={n_grid}: cg_iter oxide {:.1} us ({:.0} GB/s){} | nvcc {:.1} us ({:.0} GB/s){} | copy peak {:.0} GB/s",
                T::NAME,
                t_ox.median_us,
                bytes / (t_ox.median_us * 1e-6) / 1e9,
                if t_ox.noisy { " noisy" } else { "" },
                t_nv.median_us,
                bytes / (t_nv.median_us * 1e-6) / 1e9,
                if t_nv.noisy { " noisy" } else { "" },
                copy_peak,
            );

            // The static columns of a cg_iter row are those of its spmv entry.
            let r = &cx.rows;
            let nv_name = |stem: &str| format!("{stem}_{}", T::NAME);
            for (variant, t_o, t_n, by, sym_o, sym_n) in [
                (
                    "cg_iter",
                    &t_ox,
                    &t_nv,
                    bytes,
                    kernels::spmv_csr_ptx_name::<T>(),
                    nv_name("spmv_csr"),
                ),
                (
                    "copy",
                    &t_copy_ox,
                    &t_copy_nv,
                    copy_bytes,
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
                    copy_peak,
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
                    copy_peak,
                    &sym_n,
                    None,
                    None,
                ));
            }
        }

        // 5, continued: second-order convergence over the four default grids.
        if sizes == DEFAULT_SIZES {
            let (s_h, s_max) = (loglog_slope(&hs, &e_h), loglog_slope(&hs, &e_max));
            if is_f64 {
                println!(
                    "f64: least-squares slope of ln(error) against ln(h) over N = {DEFAULT_SIZES:?}: {s_h:.4} (h-weighted 2-norm), {s_max:.4} (max norm)"
                );
                if s_h.is_nan() || s_max.is_nan() || s_h < 1.9 || s_max < 1.9 {
                    return Err(format!(
                        "Poisson convergence slopes {s_h:.4}, {s_max:.4}: both must be >= 1.9"
                    ));
                }
            } else {
                println!(
                    "f32: slopes {s_h:.4} (h-weighted 2-norm), {s_max:.4} (max norm) reported, not required (see spec §6)"
                );
            }
        }
        Ok(rows)
    }
}

fn main() {
    let args = Args::parse("cg", DEFAULT_SIZES);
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
    harness::run(ctx, stream, &Cg { module }, &args, setup)
}
