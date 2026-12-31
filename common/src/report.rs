//! One CSV row per (rung, variant, compiler, precision, indexing, size),
//! schema from spec §7.6, plus the provenance fields every row carries.

use std::fs;
use std::io::Write;
use std::path::Path;
use std::process::Command;

#[derive(Debug, Clone, PartialEq)]
pub struct Row {
    pub date: String,
    pub cuda_oxide_rev: String,
    pub nvcc_version: String,
    pub driver_version: String,
    pub gpu_name: String,
    pub rung: String,
    pub variant: String,
    pub compiler: String,
    pub precision: String,
    pub indexing: String,
    pub size: u64,
    pub median_us: f64,
    pub iqr_us: f64,
    pub noisy: bool,
    pub gbps: f64,
    pub copy_peak_gbps: f64,
    pub gflops: Option<f64>,
    pub regs_per_thread: u32,
    pub spill_store_bytes: u32,
    pub spill_load_bytes: u32,
    pub static_smem_bytes: u32,
    pub jit_ms: Option<f64>,
    pub dot_spread: Option<f64>,
}

pub const HEADER: &str = "date,cuda_oxide_rev,nvcc_version,driver_version,gpu_name,rung,variant,compiler,precision,indexing,size,median_us,iqr_us,noisy,gbps,copy_peak_gbps,gflops,regs_per_thread,spill_store_bytes,spill_load_bytes,static_smem_bytes,jit_ms,dot_spread";

fn opt(v: Option<f64>) -> String {
    v.map(|x| format!("{x}")).unwrap_or_default()
}

impl Row {
    pub fn to_csv_line(&self) -> String {
        format!(
            "{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{}",
            self.date,
            self.cuda_oxide_rev,
            self.nvcc_version,
            self.driver_version,
            self.gpu_name.replace(',', ";"),
            self.rung,
            self.variant,
            self.compiler,
            self.precision,
            self.indexing,
            self.size,
            self.median_us,
            self.iqr_us,
            self.noisy,
            self.gbps,
            self.copy_peak_gbps,
            opt(self.gflops),
            self.regs_per_thread,
            self.spill_store_bytes,
            self.spill_load_bytes,
            self.static_smem_bytes,
            opt(self.jit_ms),
            opt(self.dot_spread),
        )
    }
}

pub fn write_rows(path: &Path, rows: &[Row]) -> std::io::Result<()> {
    if let Some(parent) = path.parent() {
        fs::create_dir_all(parent)?;
    }
    let mut f = fs::File::create(path)?;
    writeln!(f, "{HEADER}")?;
    for r in rows {
        writeln!(f, "{}", r.to_csv_line())?;
    }
    Ok(())
}

/// The cuda-oxide git sha the workspace's `cuda-device` dependency resolves to.
pub fn cuda_oxide_rev() -> String {
    let lock = workspace_root().join("Cargo.lock");
    let text = fs::read_to_string(&lock).unwrap_or_default();
    parse_rev_from_lock(&text).unwrap_or_else(|| "unknown".into())
}

/// Finds the `[[package]] name = "cuda-device"` block and returns the sha
/// after `#` in its `source` line.
pub fn parse_rev_from_lock(lock: &str) -> Option<String> {
    let mut in_block = false;
    for line in lock.lines() {
        let line = line.trim();
        if line == "[[package]]" {
            in_block = false;
        } else if line == "name = \"cuda-device\"" {
            in_block = true;
        } else if in_block && line.starts_with("source = ") {
            return line
                .rsplit('#')
                .next()
                .map(|s| s.trim_end_matches('"').to_string());
        }
    }
    None
}

fn workspace_root() -> std::path::PathBuf {
    // Rung binaries run from their own directory (<root>/<rung>), so walk up
    // from CWD until the directory holding both Cargo.lock and the Justfile.
    let mut dir = std::env::current_dir().expect("cwd");
    loop {
        if dir.join("Cargo.lock").exists() && dir.join("Justfile").exists() {
            return dir;
        }
        if !dir.pop() {
            return std::env::current_dir().expect("cwd");
        }
    }
}

fn first_line_of(cmd: &str, args: &[&str]) -> Option<String> {
    let out = Command::new(cmd).args(args).output().ok()?;
    if !out.status.success() {
        return None;
    }
    String::from_utf8_lossy(&out.stdout)
        .lines()
        .next()
        .map(|s| s.trim().to_string())
}

pub fn nvcc_version() -> String {
    let out = Command::new("nvcc").arg("--version").output().ok();
    out.and_then(|o| {
        if !o.status.success() {
            return None;
        }
        let s = String::from_utf8_lossy(&o.stdout).into_owned();
        s.split_whitespace()
            .find(|t| t.starts_with('V') && t[1..].starts_with(|c: char| c.is_ascii_digit()))
            .map(|t| t[1..].to_string())
    })
    .unwrap_or_else(|| "unknown".into())
}

pub fn driver_version() -> String {
    first_line_of(
        "nvidia-smi",
        &["--query-gpu=driver_version", "--format=csv,noheader"],
    )
    .unwrap_or_else(|| "unknown".into())
}

pub fn today() -> String {
    first_line_of("date", &["+%F"]).unwrap_or_else(|| "unknown".into())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn csv_line_has_23_fields_and_empty_optionals() {
        let r = Row {
            date: "2026-09-08".into(),
            cuda_oxide_rev: "26754ae5".into(),
            nvcc_version: "13.2.51".into(),
            driver_version: "616.56".into(),
            gpu_name: "NVIDIA GeForce RTX 5080".into(),
            rung: "saxpy".into(),
            variant: "saxpy".into(),
            compiler: "oxide".into(),
            precision: "f32".into(),
            indexing: "checked".into(),
            size: 1 << 20,
            median_us: 12.5,
            iqr_us: 0.25,
            noisy: false,
            gbps: 800.0,
            copy_peak_gbps: 850.0,
            gflops: None,
            regs_per_thread: 10,
            spill_store_bytes: 0,
            spill_load_bytes: 0,
            static_smem_bytes: 0,
            jit_ms: Some(3.5),
            dot_spread: None,
        };
        let line = r.to_csv_line();
        assert_eq!(line.split(',').count(), 23);
        assert_eq!(HEADER.split(',').count(), 23);
        assert!(line.ends_with(",3.5,"));
    }

    #[test]
    fn parses_rev_from_lock_block() {
        let lock = r#"
[[package]]
name = "cuda-core"
version = "0.3.1"
source = "registry+https://github.com/rust-lang/crates.io-index"

[[package]]
name = "cuda-device"
version = "0.2.1"
source = "git+https://github.com/NVlabs/cuda-oxide?rev=26754ae5#26754ae52c26c097dc1c465a1e42c4c5d05a3d40"
"#;
        assert_eq!(
            parse_rev_from_lock(lock).as_deref(),
            Some("26754ae52c26c097dc1c465a1e42c4c5d05a3d40")
        );
    }

    #[test]
    fn missing_block_gives_none() {
        assert_eq!(parse_rev_from_lock("[[package]]\nname = \"x\"\n"), None);
    }
}
