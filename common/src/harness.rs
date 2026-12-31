//! The host skeleton every rung binary shares (rung-2 spec §5.1): argument
//! parsing, provenance, static ptxas stats from both compilers' PTX, row
//! building, the copy-peak measurement, and the run loop that prints the
//! `SUCCESS:`/`FAIL:` contract lines.

use std::fmt::Debug;
use std::path::{Path, PathBuf};
use std::sync::Arc;

use cuda_core::{CudaContext, CudaModule, CudaStream};

use crate::ptxas::KernelStats;
use crate::report::Row;
use crate::timing::{Timing, time_launches};

/// Command line of every rung binary: `--sizes n1,n2,...`, `--precision
/// f32|f64|both`, `--out <path>`, `--help`.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Args {
    pub sizes: Vec<usize>,
    pub f32: bool,
    pub f64: bool,
    pub out: Option<PathBuf>,
}

impl Args {
    pub fn usage(rung: &str) -> String {
        format!(
            "usage: {rung} [--sizes n1,n2,...] [--precision f32|f64|both] [--out <path>] [--help]"
        )
    }

    /// Pure parse of `argv` (program name excluded). `Err` carries the usage
    /// problem; `--help` is reported as `Err("help")` so `parse` can exit 0.
    pub fn parse_from(
        rung: &str,
        default_sizes: &[usize],
        argv: &[String],
    ) -> Result<Args, String> {
        let mut sizes = default_sizes.to_vec();
        let (mut f32, mut f64) = (true, true);
        let mut out = None;
        let mut i = 0;
        while i < argv.len() {
            let flag = argv[i].as_str();
            let value = |i: usize| -> Result<&String, String> {
                argv.get(i + 1)
                    .ok_or_else(|| format!("{flag} requires a value"))
            };
            match flag {
                "--help" => return Err("help".into()),
                "--sizes" => {
                    sizes = value(i)?
                        .split(',')
                        .map(|s| {
                            s.parse::<usize>()
                                .map_err(|e| format!("bad size `{s}`: {e}"))
                        })
                        .collect::<Result<_, _>>()?;
                    i += 1;
                }
                "--precision" => {
                    match value(i)?.as_str() {
                        "f32" => (f32, f64) = (true, false),
                        "f64" => (f32, f64) = (false, true),
                        "both" => (f32, f64) = (true, true),
                        other => return Err(format!("unknown precision {other}")),
                    }
                    i += 1;
                }
                "--out" => {
                    out = Some(PathBuf::from(value(i)?));
                    i += 1;
                }
                other => return Err(format!("unknown argument {other}")),
            }
            i += 1;
        }
        let _ = rung;
        Ok(Args {
            sizes,
            f32,
            f64,
            out,
        })
    }

    /// `parse_from` on the process arguments; prints usage and exits 0 on
    /// `--help`, prints `FAIL: usage: ...` and exits 1 on an error.
    pub fn parse(rung: &str, default_sizes: &[usize]) -> Args {
        let argv: Vec<String> = std::env::args().skip(1).collect();
        match Args::parse_from(rung, default_sizes, &argv) {
            Ok(a) => a,
            Err(e) if e == "help" => {
                println!("{}", Args::usage(rung));
                std::process::exit(0);
            }
            Err(e) => {
                println!("FAIL: usage: {e}\n{}", Args::usage(rung));
                std::process::exit(1);
            }
        }
    }

    /// Spec §7.6 default rule: the committed `results/rows/<rev[..10]>/<rung>-<mode>.csv`
    /// only for the exact default sweep at both precisions; anything else
    /// under `target/oxnum/`; `--out` overrides both.
    pub fn csv_path(
        &self,
        root: &Path,
        rung: &str,
        rev: &str,
        default_sizes: &[usize],
        indexing: &str,
    ) -> PathBuf {
        if let Some(out) = &self.out {
            return out.clone();
        }
        let is_default = self.sizes == default_sizes && self.f32 && self.f64;
        if is_default {
            root.join("results")
                .join("rows")
                .join(&rev[..rev.len().min(10)])
                .join(format!("{rung}-{indexing}.csv"))
        } else {
            root.join("target")
                .join("oxnum")
                .join(format!("{rung}-{indexing}.csv"))
        }
    }
}

/// `"checked"` or `"unchecked"`, read from `CUDA_OXIDE_UNCHECKED_INDEXING` at
/// the *calling* crate's compile time (cargo-oxide sets it for the whole build
/// when `--unchecked-indexing` is passed; the backend's own parse accepts `1`
/// or case-insensitive `true`). A macro, not a function, so the `option_env!`
/// is evaluated in the rung crate and never in a cached build of `common`.
#[macro_export]
macro_rules! indexing_mode {
    () => {
        match ::core::option_env!("CUDA_OXIDE_UNCHECKED_INDEXING") {
            Some(v) if v == "1" || v.eq_ignore_ascii_case("true") => "unchecked",
            _ => "checked",
        }
    };
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Provenance {
    pub date: String,
    pub rev: String,
    pub nvcc: String,
    pub driver: String,
    pub gpu: String,
}

impl Provenance {
    pub fn collect(ctx: &Arc<CudaContext>) -> Provenance {
        Provenance {
            date: crate::report::today(),
            rev: crate::report::cuda_oxide_rev(),
            nvcc: crate::report::nvcc_version(),
            driver: crate::report::driver_version(),
            gpu: ctx.device_name().unwrap_or_else(|_| "unknown".into()),
        }
    }
}

/// Every embedded PTX payload whose text contains at least one of `markers`,
/// in payload order, each returned once. A rung whose kernels come from more
/// than one crate carries one bundle per crate (the library's concrete
/// kernels, the binary's own and its monomorphized generics), so it names a
/// marker per bundle. Errors if a marker matches no payload or a selected
/// payload's `.target` is not [`crate::ARCH`].
pub fn select_embedded_ptx(payloads: &[Vec<u8>], markers: &[&str]) -> Result<Vec<Vec<u8>>, String> {
    let texts: Vec<_> = payloads
        .iter()
        .map(|p| String::from_utf8_lossy(p))
        .collect();
    if let Some(m) = markers
        .iter()
        .find(|m| !texts.iter().any(|t| t.contains(**m)))
    {
        return Err(format!("no embedded PTX payload contains `{m}`"));
    }
    let mut out = Vec::new();
    for (p, text) in payloads.iter().zip(&texts) {
        if !markers.iter().any(|m| text.contains(m)) {
            continue;
        }
        let target = text
            .lines()
            .find_map(|l| l.trim().strip_prefix(".target"))
            .map(|s| s.trim().to_string())
            .unwrap_or_default();
        if target != crate::ARCH {
            return Err(format!(
                "embedded oxide PTX .target ({target}) != common::ARCH ({})",
                crate::ARCH
            ));
        }
        out.push(p.clone());
    }
    Ok(out)
}

/// `ptxas -v` on the nvcc reference PTX and on each of this binary's embedded
/// oxide PTX payloads selected by `markers` (written to temp files first):
/// `(oxide_stats, nvcc_stats)`, oxide stats concatenated over payloads.
pub fn static_stats(
    ref_ptx_path: &Path,
    markers: &[&str],
) -> Result<(Vec<KernelStats>, Vec<KernelStats>), String> {
    let nvcc = crate::ptxas::run_ptxas(ref_ptx_path, crate::ARCH, None)?;
    let modules =
        cuda_core::embedded::embedded_modules_from_current_exe().map_err(|e| format!("{e}"))?;
    let payloads: Vec<Vec<u8>> = modules
        .iter()
        .filter_map(|m| {
            m.payload(cuda_core::artifacts::ArtifactPayloadKind::Ptx)
                .map(|b| b.to_vec())
        })
        .collect();
    let mut oxide = Vec::new();
    for (i, ptx) in select_embedded_ptx(&payloads, markers)?.iter().enumerate() {
        let tmp = std::env::temp_dir().join(format!(
            "oxide-numerics-{}-{}-{i}.ptx",
            markers[0],
            std::process::id()
        ));
        std::fs::write(&tmp, ptx).map_err(|e| format!("write embedded PTX to temp file: {e}"))?;
        let stats = crate::ptxas::run_ptxas(&tmp, crate::ARCH, None);
        let _ = std::fs::remove_file(&tmp);
        oxide.extend(stats?);
    }
    Ok((oxide, nvcc))
}

/// Everything a `Row` needs beyond the per-measurement values.
pub struct RowBuilder {
    pub prov: Provenance,
    pub rung: String,
    pub indexing: &'static str,
    pub oxide_stats: Vec<KernelStats>,
    pub nvcc_stats: Vec<KernelStats>,
    pub jit_ms: f64,
}

impl RowBuilder {
    /// `symbol` is the exact ptxas kernel name on `compiler`'s side; a miss
    /// warns on stderr and zero-fills the static columns. `jit_ms` is set only
    /// on oxide rows.
    #[allow(clippy::too_many_arguments)]
    pub fn row(
        &self,
        variant: &str,
        compiler: &str,
        precision: &str,
        size: usize,
        t: &Timing,
        bytes: f64,
        copy_peak_gbps: f64,
        symbol: &str,
        gflops: Option<f64>,
        dot_spread: Option<f64>,
    ) -> Row {
        let stats = if compiler == "oxide" {
            &self.oxide_stats
        } else {
            &self.nvcc_stats
        };
        let st = stats.iter().find(|s| s.kernel == symbol);
        if st.is_none() {
            eprintln!(
                "warning: no ptxas stats matched for {compiler} {variant} {precision} (looked for `{symbol}`); this row's regs/spill/smem columns are placeholders"
            );
        }
        Row {
            date: self.prov.date.clone(),
            cuda_oxide_rev: self.prov.rev.clone(),
            nvcc_version: self.prov.nvcc.clone(),
            driver_version: self.prov.driver.clone(),
            gpu_name: self.prov.gpu.clone(),
            rung: self.rung.clone(),
            variant: variant.into(),
            compiler: compiler.into(),
            precision: precision.into(),
            indexing: self.indexing.into(),
            size: size as u64,
            median_us: t.median_us,
            iqr_us: t.iqr_us,
            noisy: t.noisy,
            gbps: bytes / (t.median_us * 1e-6) / 1e9,
            copy_peak_gbps,
            gflops,
            regs_per_thread: st.map(|s| s.registers).unwrap_or(0),
            spill_store_bytes: st.map(|s| s.spill_store_bytes).unwrap_or(0),
            spill_load_bytes: st.map(|s| s.spill_load_bytes).unwrap_or(0),
            static_smem_bytes: st.map(|s| s.static_smem_bytes).unwrap_or(0),
            jit_ms: (compiler == "oxide").then_some(self.jit_ms),
            dot_spread,
        }
    }
}

pub struct RunContext {
    pub ctx: Arc<CudaContext>,
    pub stream: Arc<CudaStream>,
    pub nv: Arc<CudaModule>,
    pub rows: RowBuilder,
}

pub trait Rung {
    const NAME: &'static str;
    const DEFAULT_SIZES: &'static [usize];
    /// (variant, size) configurations one precision run yields per size.
    const CONFIGS_PER_SIZE: usize;
    /// One method per precision: a rung needs its own trait bound on the
    /// element type (e.g. a per-precision kernel-dispatch trait), which a
    /// generic method on this trait could not express.
    fn run_f32(&self, cx: &RunContext, sizes: &[usize]) -> Result<Vec<Row>, String>;
    fn run_f64(&self, cx: &RunContext, sizes: &[usize]) -> Result<Vec<Row>, String>;
}

pub struct Setup<'a> {
    pub ref_ptx: &'a str,
    pub ref_ptx_path: PathBuf,
    pub manifest_dir: PathBuf,
    pub indexing: &'static str,
    pub jit_ms: f64,
    pub embedded_markers: &'a [&'a str],
}

fn fail(msg: &str) -> ! {
    println!("FAIL: {msg}");
    std::process::exit(1)
}

/// The run loop: nvcc module, provenance, static stats, each requested
/// precision, CSV, `wrote N rows to <path>`, `SUCCESS: <name> <configs>
/// configurations`. Any error prints `FAIL: ...` and exits 1.
pub fn run<R: Rung>(
    ctx: Arc<CudaContext>,
    stream: Arc<CudaStream>,
    rung: &R,
    args: &Args,
    setup: Setup<'_>,
) -> ! {
    let nv = match ctx.load_module_from_ptx_src(setup.ref_ptx) {
        Ok(m) => m,
        Err(e) => fail(&format!("load nvcc PTX: {e:?}")),
    };
    let prov = Provenance::collect(&ctx);
    println!(
        "{} @ cuda-oxide {} | nvcc {} | driver {} | {}",
        R::NAME,
        prov.rev,
        prov.nvcc,
        prov.driver,
        prov.gpu
    );
    let (oxide_stats, nvcc_stats) = match static_stats(&setup.ref_ptx_path, setup.embedded_markers)
    {
        Ok(s) => s,
        Err(e) => fail(&e),
    };
    let rows_b = RowBuilder {
        prov,
        rung: R::NAME.into(),
        indexing: setup.indexing,
        oxide_stats,
        nvcc_stats,
        jit_ms: setup.jit_ms,
    };
    let cx = RunContext {
        ctx,
        stream,
        nv,
        rows: rows_b,
    };
    let mut rows = Vec::new();
    let mut configs = 0usize;
    let mut one = |r: Result<Vec<Row>, String>| match r {
        Ok(r) => {
            configs += args.sizes.len() * R::CONFIGS_PER_SIZE;
            rows.extend(r);
        }
        Err(e) => fail(&e),
    };
    if args.f32 {
        one(rung.run_f32(&cx, &args.sizes));
    }
    if args.f64 {
        one(rung.run_f64(&cx, &args.sizes));
    }
    let root = setup.manifest_dir.join("..");
    let csv = args.csv_path(
        &root,
        R::NAME,
        &cx.rows.prov.rev,
        R::DEFAULT_SIZES,
        setup.indexing,
    );
    if let Err(e) = crate::report::write_rows(&csv, &rows) {
        fail(&format!("write csv {}: {e}", csv.display()));
    }
    println!("wrote {} rows to {}", rows.len(), csv.display());
    println!("SUCCESS: {} {configs} configurations", R::NAME);
    std::process::exit(0)
}

/// Which compiler's kernel a shared launch closure should fire.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Compiler {
    Oxide,
    Nvcc,
}

/// Times the two compilers' copy kernels over `bytes` and returns
/// `(t_oxide, t_nvcc, peak_gbps)`, peak being the higher bandwidth (the
/// smaller median), per spec §7.4. One closure serves both compilers so it can
/// hold the single mutable borrow of the output buffer.
pub fn copy_peak<E: Debug>(
    cx: &RunContext,
    bytes: f64,
    mut launch: impl FnMut(Compiler) -> Result<(), E>,
) -> Result<(Timing, Timing, f64), String> {
    let t_ox = time_launches(&cx.ctx, &cx.stream, || launch(Compiler::Oxide))?;
    let t_nv = time_launches(&cx.ctx, &cx.stream, || launch(Compiler::Nvcc))?;
    let gbps = |t: &Timing| bytes / (t.median_us * 1e-6) / 1e9;
    let peak = gbps(&t_ox).max(gbps(&t_nv));
    Ok((t_ox, t_nv, peak))
}

/// Raw 1-D launch of an nvcc kernel whose parameters are `ptrs.len()` device
/// pointers followed by `scalars.len()` `unsigned` values, on `grid` blocks
/// of `block` threads with no dynamic shared memory.
///
/// # Safety
/// The kernel's signature must be exactly those pointers then those scalars,
/// and every pointed-to buffer must cover the kernel's accesses.
pub unsafe fn launch_raw(
    f: &cuda_core::CudaFunction,
    stream: &Arc<CudaStream>,
    grid: u32,
    block: u32,
    ptrs: &[u64],
    scalars: &[u32],
) -> Result<(), cuda_core::DriverError> {
    use std::ffi::c_void;
    let mut ptrs: Vec<u64> = ptrs.to_vec();
    let mut scalars: Vec<u32> = scalars.to_vec();
    let mut params: Vec<*mut c_void> = ptrs
        .iter_mut()
        .map(|p| p as *mut u64 as *mut c_void)
        .collect();
    params.extend(scalars.iter_mut().map(|s| s as *mut u32 as *mut c_void));
    unsafe {
        cuda_core::launch_kernel_on_stream(f, (grid, 1, 1), (block, 1, 1), 0, stream, &mut params)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::path::{Path, PathBuf};

    fn args(v: &[&str]) -> Vec<String> {
        v.iter().map(|s| s.to_string()).collect()
    }

    #[test]
    fn parse_from_defaults() {
        let a = Args::parse_from("saxpy", &[1, 2], &[]).unwrap();
        assert_eq!(
            (a.sizes, a.f32, a.f64, a.out),
            (vec![1, 2], true, true, None)
        );
    }

    #[test]
    fn parse_from_precision_f64_only() {
        let a = Args::parse_from("saxpy", &[1], &args(&["--precision", "f64"])).unwrap();
        assert!(!a.f32 && a.f64);
    }

    #[test]
    fn parse_from_sizes_and_out() {
        let a =
            Args::parse_from("saxpy", &[1], &args(&["--sizes", "7,9", "--out", "/x.csv"])).unwrap();
        assert_eq!(a.sizes, vec![7, 9]);
        assert_eq!(a.out, Some(PathBuf::from("/x.csv")));
    }

    #[test]
    fn parse_from_rejects_unknown_flag() {
        let e = Args::parse_from("saxpy", &[1], &args(&["--bogus"])).unwrap_err();
        assert!(e.contains("unknown argument"), "{e}");
    }

    #[test]
    fn parse_from_rejects_missing_value() {
        let e = Args::parse_from("saxpy", &[1], &args(&["--sizes"])).unwrap_err();
        assert!(e.contains("requires a value"), "{e}");
    }

    #[test]
    fn csv_path_default_sweep_goes_to_results() {
        let d = [1 << 20, 1 << 22, 1 << 24];
        let a = Args {
            sizes: d.to_vec(),
            f32: true,
            f64: true,
            out: None,
        };
        assert_eq!(
            a.csv_path(Path::new("/w"), "saxpy", "8046b9e9d696", &d, "checked"),
            PathBuf::from("/w/results/rows/8046b9e9d6/saxpy-checked.csv")
        );
    }

    #[test]
    fn csv_path_other_sweep_goes_to_target() {
        let d = [1 << 20, 1 << 22, 1 << 24];
        let a = Args {
            sizes: vec![1 << 20],
            f32: true,
            f64: true,
            out: None,
        };
        assert_eq!(
            a.csv_path(Path::new("/w"), "saxpy", "8046b9e9d696", &d, "unchecked"),
            PathBuf::from("/w/target/oxnum/saxpy-unchecked.csv")
        );
        let a = Args {
            sizes: d.to_vec(),
            f32: true,
            f64: false,
            out: None,
        };
        assert!(
            a.csv_path(Path::new("/w"), "saxpy", "8046b9e9d696", &d, "checked")
                .starts_with("/w/target")
        );
    }

    #[test]
    fn csv_path_out_overrides() {
        let a = Args {
            sizes: vec![1],
            f32: true,
            f64: true,
            out: Some(PathBuf::from("/x.csv")),
        };
        assert_eq!(
            a.csv_path(Path::new("/w"), "saxpy", "rev", &[1], "checked"),
            PathBuf::from("/x.csv")
        );
    }

    #[test]
    fn select_embedded_ptx_returns_all_matches() {
        let entry =
            |name: &str| format!(".target {}\n.visible .entry {name}(\n", crate::ARCH).into_bytes();
        let (a, b, c) = (
            entry("copy_TID_1"),
            entry("dot_partials_f32"),
            entry("other"),
        );
        let all = [a.clone(), b.clone(), c];
        // Two markers living in two bundles: both payloads, in payload order.
        assert_eq!(
            select_embedded_ptx(&all, &["dot_partials", "copy_TID"]).unwrap(),
            vec![a.clone(), b.clone()]
        );
        // A payload matched by two markers is returned once.
        assert_eq!(
            select_embedded_ptx(&all, &["dot_partials", "f32"]).unwrap(),
            vec![b]
        );
        // Every marker must be found somewhere.
        let e = select_embedded_ptx(&all, &["copy_TID", "absent"]).unwrap_err();
        assert!(e.contains("`absent`"), "{e}");
    }

    #[test]
    fn select_embedded_ptx_by_marker_and_target() {
        let a = format!(".target {}\n.visible .entry copy_TID_1(\n", crate::ARCH).into_bytes();
        let b = format!(
            ".target {}\n.visible .entry dot_partials_f32_TID_2(\n",
            crate::ARCH
        )
        .into_bytes();
        assert_eq!(
            select_embedded_ptx(&[a.clone(), b.clone()], &["dot_partials"]).unwrap(),
            vec![b.clone()]
        );
        let bad = b".target sm_90\n.visible .entry dot_partials_f32_TID_2(\n".to_vec();
        let e = select_embedded_ptx(&[bad], &["dot_partials"]).unwrap_err();
        assert!(e.contains("sm_90"), "{e}");
        let e = select_embedded_ptx(&[a], &["dot_partials"]).unwrap_err();
        assert!(e.contains("no embedded"), "{e}");
    }

    #[test]
    fn indexing_mode_macro_yields_a_mode() {
        let m: &'static str = crate::indexing_mode!();
        assert!(m == "checked" || m == "unchecked");
    }
}
