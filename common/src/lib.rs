//! Host-only harness code shared by every rung. Never compiled for the device.

/// The one arch every nvcc and ptxas invocation in this suite targets (spec
/// §3.1): the RTX 5080 is sm_120 (compute capability 12.0); `a` selects the
/// architecture-specific feature set. `cargo oxide` recipes may keep the
/// literal in the Justfile (it is not Rust and cannot reference this
/// constant) with a comment pointing back here.
pub const ARCH: &str = "sm_120a";

pub mod bounds;
pub mod cg_ref;
pub mod codegen;
pub mod harness;
pub mod heat_ref;
pub mod laplacian;
pub mod nvcc;
pub mod nvcc_backend;
pub mod ptxas;
pub mod refs;
pub mod report;
pub mod timing;
