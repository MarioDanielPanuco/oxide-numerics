//! Build-script helper: compile a `.cu` to PTX with nvcc. The rung's
//! `build.rs` calls this; the binary embeds the PTX with `include_str!`.

use std::path::{Path, PathBuf};
use std::process::Command;

/// Compiles `cu` to `<out_dir>/<stem>.ptx` for `arch` and returns that path.
/// The shared kernel bodies are found through `-I <workspace root>/cuda`
/// (the build script runs in a member directory, one level below the root).
/// Emits `cargo:rerun-if-changed` for the source and that header. Panics with nvcc's stderr on
/// failure so the build stops with the real diagnostic.
pub fn compile_ptx(cu: &Path, out_dir: &Path, arch: &str) -> PathBuf {
    println!("cargo:rerun-if-changed={}", cu.display());
    let include = PathBuf::from(std::env::var("CARGO_MANIFEST_DIR").expect("CARGO_MANIFEST_DIR"))
        .join("..")
        .join("cuda");
    println!(
        "cargo:rerun-if-changed={}",
        include.join("oxnum.cuh").display()
    );
    let stem = cu
        .file_stem()
        .expect("cu file has a stem")
        .to_string_lossy();
    let ptx = out_dir.join(format!("{stem}.ptx"));
    let output = Command::new("nvcc")
        .args(["-std=c++17", "-O3", "--fmad=true"])
        .arg(format!("-arch={arch}"))
        .arg("-I")
        .arg(&include)
        .arg("-ptx")
        .arg(cu)
        .arg("-o")
        .arg(&ptx)
        .output()
        .expect("failed to spawn nvcc; is the nix dev shell active?");
    if !output.status.success() {
        panic!(
            "nvcc failed on {}:\n{}",
            cu.display(),
            String::from_utf8_lossy(&output.stderr)
        );
    }
    ptx
}
