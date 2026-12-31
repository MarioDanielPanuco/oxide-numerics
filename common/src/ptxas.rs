//! `ptxas -v` gives registers/thread, spill bytes, and static shared memory
//! for every entry in a PTX file. Both compilers' PTX go through the same
//! ptxas so the assembler is not a variable (spec §7.6).

use std::path::Path;
use std::process::Command;

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct KernelStats {
    pub kernel: String,
    pub registers: u32,
    pub spill_store_bytes: u32,
    pub spill_load_bytes: u32,
    pub static_smem_bytes: u32,
}

/// Parses the stderr of `ptxas -v`. The format, per entry function:
///
/// ```text
/// ptxas info    : Compiling entry function 'saxpy_f32' for 'sm_120a'
/// ptxas info    : Function properties for saxpy_f32
///     0 bytes stack frame, 0 bytes spill stores, 0 bytes spill loads
/// ptxas info    : Used 10 registers, used 0 barriers, 380 bytes cmem[0]
/// ```
///
/// Static shared memory appears as `N bytes smem` inside the `Used` line when
/// non-zero.
pub fn parse_ptxas_verbose(stderr: &str) -> Vec<KernelStats> {
    let mut out: Vec<KernelStats> = Vec::new();
    let mut current: Option<KernelStats> = None;
    for line in stderr.lines() {
        let line = line.trim();
        if let Some(rest) = line.strip_prefix("ptxas info    : Compiling entry function '") {
            if let Some(k) = current.take() {
                out.push(k);
            }
            let name = rest.split('\'').next().unwrap_or("").to_string();
            current = Some(KernelStats {
                kernel: name,
                registers: 0,
                spill_store_bytes: 0,
                spill_load_bytes: 0,
                static_smem_bytes: 0,
            });
        } else if line.contains("bytes spill stores") {
            if let Some(k) = current.as_mut() {
                k.spill_store_bytes = number_before(line, "bytes spill stores");
                k.spill_load_bytes = number_before(line, "bytes spill loads");
            }
        } else if let Some(rest) = line.strip_prefix("ptxas info    : Used ")
            && let Some(k) = current.as_mut()
        {
            k.registers = rest
                .split_whitespace()
                .next()
                .and_then(|s| s.parse().ok())
                .unwrap_or(0);
            if line.contains("bytes smem") {
                k.static_smem_bytes = number_before(line, "bytes smem");
            }
        }
    }
    if let Some(k) = current {
        out.push(k);
    }
    out
}

/// The integer immediately preceding `marker` in `line`, e.g. 48 in
/// "..., 48 bytes spill stores, ...".
fn number_before(line: &str, marker: &str) -> u32 {
    let Some(idx) = line.find(marker) else {
        return 0;
    };
    line[..idx]
        .split(|c: char| !c.is_ascii_digit())
        .rfind(|s| !s.is_empty())
        .and_then(|s| s.parse().ok())
        .unwrap_or(0)
}

/// Runs `ptxas -v -arch=<arch>` on `ptx`, writing the cubin to `cubin_out`
/// (or discarding it), and returns the parsed stats.
pub fn run_ptxas(
    ptx: &Path,
    arch: &str,
    cubin_out: Option<&Path>,
) -> Result<Vec<KernelStats>, String> {
    let out = cubin_out
        .map(|p| p.to_path_buf())
        .unwrap_or_else(|| "/dev/null".into());
    let output = Command::new("ptxas")
        .arg("-v")
        .arg(format!("-arch={arch}"))
        .arg(ptx)
        .arg("-o")
        .arg(&out)
        .output()
        .map_err(|e| format!("failed to run ptxas: {e}"))?;
    let stderr = String::from_utf8_lossy(&output.stderr).into_owned();
    if !output.status.success() {
        return Err(format!("ptxas failed on {}:\n{stderr}", ptx.display()));
    }
    Ok(parse_ptxas_verbose(&stderr))
}

#[cfg(test)]
mod tests {
    use super::*;

    const SAMPLE: &str = "\
ptxas info    : 0 bytes gmem
ptxas info    : Compiling entry function 'saxpy_f32' for 'sm_120a'
ptxas info    : Function properties for saxpy_f32
    0 bytes stack frame, 0 bytes spill stores, 0 bytes spill loads
ptxas info    : Used 10 registers, used 0 barriers, 380 bytes cmem[0]
ptxas info    : Compiling entry function 'dot_f64' for 'sm_120a'
ptxas info    : Function properties for dot_f64
    16 bytes stack frame, 48 bytes spill stores, 40 bytes spill loads
ptxas info    : Used 40 registers, used 1 barriers, 1024 bytes smem, 376 bytes cmem[0]
";

    #[test]
    fn parses_two_entries_with_spills_and_smem() {
        let stats = parse_ptxas_verbose(SAMPLE);
        assert_eq!(stats.len(), 2);
        assert_eq!(
            stats[0],
            KernelStats {
                kernel: "saxpy_f32".into(),
                registers: 10,
                spill_store_bytes: 0,
                spill_load_bytes: 0,
                static_smem_bytes: 0
            }
        );
        assert_eq!(
            stats[1],
            KernelStats {
                kernel: "dot_f64".into(),
                registers: 40,
                spill_store_bytes: 48,
                spill_load_bytes: 40,
                static_smem_bytes: 1024
            }
        );
    }

    #[test]
    fn empty_input_gives_no_entries() {
        assert!(parse_ptxas_verbose("").is_empty());
    }
}
