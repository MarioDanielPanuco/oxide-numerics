# oxide-numerics — design spec

Date: 2026-09-08
Status: approved in discussion, pending written review
cuda-oxide baseline: `6450374d9` (NVlabs/cuda-oxide main, 2026-12-10, crates at v0.5.0; `cuda-oxide/` subdirectory). Milestone 1 was first measured at `26754ae5` (2026-09-06) and milestone 2 at `8046b9e9d` (2026-11-19); both rungs were re-measured at the baseline on 2026-12-10.
Hardware baseline: NVIDIA GeForce RTX 5080 (sm_120, compute capability 12.0), driver 621.01, NixOS on WSL2 (kernel 6.6.87.2)

## 1. Purpose

oxide-numerics is a small scientific-computing suite written against
[cuda-oxide](https://github.com/NVlabs/cuda-oxide), the Rust-to-PTX compiler.
Its job is to answer one question per kernel:

> Does cuda-oxide emit CUDA C++-quality code for this representative
> scientific workload, and if not, at which layer of the compiler does the gap
> originate?

Every kernel is built three ways — a sequential CPU reference in f64, a
cuda-oxide kernel, and a construct-for-construct CUDA C++ kernel compiled by
`nvcc` — and run through one host harness that checks correctness against a
named error bound, times both GPU kernels identically, and snapshots the
intermediate representations of both for diffing.

The suite is a torture test for the compiler, not a numerical library. It is
deliberately small: six kernels, one PDE, one grid.

### Non-goals

- A general-purpose GPU linear-algebra crate.
- Absolute performance claims within a few percent of hardware peak. WSL2
  bounds what a single number can say; see §7.
- Preconditioning, multigrid, non-uniform grids, or anything beyond what the
  five-point Laplacian on the unit square needs.
- Nsight Compute captures, occupancy modelling, CUDA Graph timing, automated
  bisection over cuda-oxide commits. Each is a v2 item if a real finding needs it.

## 2. Relationship to upstream

Findings flow upstream; the harness does not. The repository is standalone so
that the CUDA C++ references and the measurement code carry no NVIDIA copyright
headers or IP-review obligations. When a kernel exposes a codegen gap, the
kernel is reduced (§8) into a scratch crate that mirrors an upstream example —
a single binary crate with a `[workspace]` marker, a `#[cuda_module]`, and a
`SUCCESS` marker on stdout — and that reduced crate is what becomes the
reproducer in a Discord `#contributors` post, an issue, or a PR.

The maintainers' acceptance bar, as observed on the tracker, is a before/after
table, named tests, and hardware evidence naming the GPU and driver. Every
result row in this suite records exactly that (§7.6) so a finding can be
reported without re-measuring.

## 3. Repository layout

```
oxide-numerics/
├── flake.nix                 # cuda-oxide template dev shell + cuda_cuobjdump + cuda_nvdisasm
├── flake.lock                # pins nixpkgs and the cuda-oxide flake input
├── Cargo.toml                # virtual workspace: members = ["oxnum-real", "oxnum", "common", "saxpy", "reduce", "gemv", "spmv", "cg", "heat"]
├── Justfile                  # check, check-host, run/run-unchecked <rung>, snapshot/snapshot-unchecked <rung>
├── rust-toolchain.toml       # lockstep with cuda-oxide/rust-toolchain.toml upstream (stable 1.99.1 + rustc-dev/llvm-tools)
├── .cargo/config.toml        # RUSTC_BOOTSTRAP=1, as upstream: unlocks -Z flags and core_intrinsics on stable
├── oxnum-real/                # no_std library; the Real trait (§4) -- device code reaches into it
│   └── src/lib.rs
├── oxnum/                    # the library (milestone 4): device kernels and the host layer; the rungs are its tests
│   └── src/
│       ├── lib.rs            # #[cuda_module] pub mod kernels: axpy, copy, gemv, spmv_csr[_unchecked], laplace5[_unchecked], dot_partials_*, sum_partials_*
│       ├── csr.rs            # Csr (host CSR storage, validate)
│       ├── host.rs           # Ops, DeviceCsr, DotWork, CgBackend (OpsBackend over a CSR matrix, StencilBackend over laplace5), cg / cg_with
│       └── rk4.rs            # Rk4Coeffs, Rk4Work, rk4_step: classical RK4 for u' = −A u over a CgBackend (milestone 5)
├── cuda/oxnum.cuh            # nvcc twins of the library kernel bodies; each rung's ref.cu includes it and declares entries
├── common/                   # std library, host-only; never goes upstream
│   └── src/
│       ├── lib.rs             # also `pub const ARCH: &str = "sm_120a"` (§3.1)
│       ├── refs.rs           # sequential f64 CPU references for every kernel
│       ├── laplacian.rs      # A_h as CSR and as a dense matrix; manufactured solutions (§5)
│       ├── cg_ref.rs         # sequential host CG (f64 or f32-rounded) and the normwise backward error (§6)
│       ├── heat_ref.rs       # the step rule, exact solutions of the fully discrete heat scheme, host emulation of the device RK4 step (§5.3, §6.1)
│       ├── nvcc_backend.rs   # CgBackend over the nvcc twins, with the CSR matrix or the stencil as operator
│       ├── bounds.rs         # γ_n, per-kernel error bounds, norm helpers (§6)
│       ├── timing.rs         # event-timed launch protocol (§7)
│       ├── nvcc.rs           # build-script helper: nvcc → PTX/cubin into OUT_DIR
│       ├── ptxas.rs          # ptxas -v parsing: KernelStats, run_ptxas (§7.6)
│       ├── codegen.rs        # IR/PTX/SASS normalize + opcode counts, per entry and module-wide (§8)
│       ├── report.rs         # CSV row type and writer
│       └── bin/
│           └── snapshot.rs   # `snapshot <rung> [--unchecked]`: drives codegen.rs into results/codegen (§8)
├── saxpy/                    # one binary crate per rung; upstream-example shape
│   ├── Cargo.toml
│   ├── build.rs              # calls common::nvcc on cuda/ref.cu, arch = common::ARCH
│   ├── cuda/ref.cu           # like-for-like CUDA C++ kernel, templated on T
│   └── src/main.rs           # launches oxnum::kernels + harness + SUCCESS marker
├── reduce/  gemv/  spmv/  cg/  heat/       # same shape (reduce keeps its own atomic-dot module; heat has src/study.rs, the convergence study)
├── results/
│   ├── rows/<rev>/<rung>-<mode>.csv                 # one CSV per rung per cuda-oxide rev per indexing mode
│   └── codegen/<rung>/<rev>[-unchecked]/            # .ll, .opt.ll, .ptx + .norm.ptx (oxide) + .ptx + .norm.ptx (nvcc) + .sass + .norm.sass (both) + counts.txt
└── docs/superpowers/specs/                 # this file
```

### 3.1 Dependency pinning

Each rung's `Cargo.toml` depends on `cuda-device` and `cuda-host` as git
dependencies pinned to a rev:

```toml
cuda-device = { git = "https://github.com/NVlabs/cuda-oxide", rev = "6450374d9" }
cuda-host   = { git = "https://github.com/NVlabs/cuda-oxide", rev = "6450374d9" }
cuda-core   = { git = "https://github.com/NVlabs/cuda-oxide", rev = "6450374d9" }  # same rev as cuda-host, or two copies
cuda-bindings = { git = "https://github.com/NVlabs/cuda-oxide", rev = "6450374d9" }
oxide-artifacts = "0.2.1"  # crates.io on purpose: upstream cuda-core reads bundles through it
common      = { path = "../common" }
```

`cuda-bindings` and `oxide-artifacts` are workspace dependencies alongside `cuda-core`:
`cuda-bindings` kept at workspace level for raw driver constants a rung may need, `oxide-artifacts`
for `ArtifactPayloadKind` when a rung reads its own embedded PTX payload back out of the
running binary (§7.6).

`cargo-oxide` in standalone mode builds the codegen backend from the commit
the project's cuda-oxide dependency resolves to and caches it keyed on that
commit (`crates/cargo-oxide/src/backend.rs`, "The backend follows the
dependency"). So bumping the rev in `Cargo.toml` is the whole procedure for
moving the suite to a new compiler; the flake input follows via `nix flake
update cuda-oxide` so the toolchain (Rust, CUDA, LLVM) matches what that rev
expects. The rev recorded in every CSV row is read from `Cargo.lock` at
runtime, not typed by hand.

### 3.2 Invocation

From inside a rung directory, inside `nix develop`. `cargo-oxide`'s standalone
mode operates on the current directory's `Cargo.toml`, and `pipeline` and
`inspect` take no `--bin` flag, so each rung is driven from its own directory:

```
cd saxpy
cargo oxide run -- [--sizes 1048576,4194304,16777216] [--precision f32|f64|both] [--out <path>]
cargo oxide run --unchecked-indexing -- ...
cargo oxide pipeline --arch sm_120a   # writes saxpy.ll / saxpy.linked.ll / saxpy.linked.opt.ll / saxpy.ptx at the WORKSPACE ROOT, not beside the crate
```

`pipeline` must always be invoked with `--arch sm_120a` (`common::ARCH`, §3.1): without it,
`cargo oxide` auto-detects an arch from the local GPU, which need not match the arch the
harness's own `ptxas`/`cuobjdump` calls are pinned to, and the codegen snapshot would then be
comparing PTX assembled for two different targets. `--out` defaults to the committed
`results/rows/<rev[..10]>/saxpy-<mode>.csv` only for the exact default sweep above at
`--precision both`; any other sizes or precision default under `target/oxnum/` instead, so a
smoke run or a one-off size never touches committed data (§7.6).

A `just` recipe at the root loops over the rung directories (`run`, `run-unchecked`,
`snapshot`, `snapshot-unchecked`; §10).

Every binary exits non-zero and prints `FAIL: <reason>` on any bound
violation, and prints `SUCCESS: <rung> <n_configs> configurations` on the
last line otherwise. The success marker is the smoketest contract upstream
uses; keeping it means a rung can be dropped into the upstream examples
directory unchanged.

## 4. The `Real` trait

One trait makes every kernel generic over f32 and f64 while keeping the device
side to operations the compiler lowers directly. Nothing in the trait hides a
loop, an allocation, or a branch.

```rust
pub trait Real:
    Copy + Send + Sync + 'static + PartialOrd + core::fmt::Debug
    + Add<Output = Self> + Sub<Output = Self> + Mul<Output = Self> + Div<Output = Self>
{
    const ZERO: Self;
    const ONE: Self;
    const UNIT_ROUNDOFF: f64;            // 2^-24 for f32, 2^-53 for f64
    const NAME: &'static str;            // "f32" / "f64": CSV rows and kernel-name suffixes
    type Atomic;                         // cuda_device::atomic::{DeviceAtomicF32, DeviceAtomicF64}

    fn from_f64(x: f64) -> Self;
    fn to_f64(self) -> f64;
    fn sqrt(self) -> Self;               // core::intrinsics::{sqrtf32, sqrtf64} (no_std; std's f32::sqrt calls the same intrinsic)
    fn abs(self) -> Self;                // core's own f32::abs / f64::abs (no_std)
    fn mul_add(self, a: Self, b: Self) -> Self;   // core::intrinsics::{fmaf32, fmaf64}; the nvcc side calls fma()/fmaf() explicitly
    fn shfl_xor(self, lane_mask: u32) -> Self;    // cuda_device::warp::shuffle_xor_f32 / shuffle_xor_f64
    fn atomic_add(target: &Self::Atomic, v: Self);
}
```

`oxnum-real` is `#![no_std]` (device code reaches into it), which is why `sqrt` and `mul_add`
go through `core::intrinsics::{sqrtf32, sqrtf64, fmaf32, fmaf64}` directly rather than the
`std::f32`/`f64` inherent methods those intrinsics back: whether cuda-oxide emits a native
`sqrt.rn` for this path or routes it through libdevice is verified by the reduce rung's `norm2`
check (§4 below), not assumed. `abs` uses core's own `f32::abs`/`f64::abs`, both available
`no_std`.

Two device-API facts drive this shape, both verified against cuda-oxide
`26754ae5`:

- `cuda_device::cooperative_groups::warp_reduce` and its `WarpShuffle` trait
  are implemented for `u32`, `i32`, and `f32` only. There is no `f64` path,
  although the raw `shuffle_xor_f64` intrinsic exists in `cuda_device::warp`.
  The reduction tree therefore lives in `common` on top of `Real::shfl_xor`.
  This is the first candidate upstream finding and is filed as such once the
  reduce rung is green (§9, milestone 2).
- Plain `f32::sqrt()` in device code lowers through libdevice (the
  `libdevice_math` upstream example exercises it). The f64 path is assumed
  symmetric and is verified by the reduce rung's `norm2` check before anything
  depends on it.

## 5. Kernels, the PDE, and manufactured solutions

### 5.1 Domain and operator

Unit square Ω = (0,1)², homogeneous Dirichlet boundary. N×N interior points,
h = 1/(N+1), row-major unknown index k = i·N + j for 0 ≤ i, j < N. The
five-point Laplacian A_h is symmetric positive definite of size N², with
diagonal 4/h² and off-diagonals −1/h² to the four neighbours, boundary
neighbours dropped. It is stored once as CSR (5 nonzeros per interior row,
fewer on the boundary) and once as a matrix-free stencil kernel; the two must
agree on the same vector to within the bound in §6.

Eigenvalues of A_h are λ_{pq} = (4/h²)(sin²(pπh/2) + sin²(qπh/2)), 1 ≤ p, q ≤ N,
so λ_min ≈ 2π² and λ_max < 8/h², giving κ(A_h) ≈ 4/(π²h²) [LeVeque §3.3][1].

### 5.2 The six rungs

| Rung | Kernel signature (device) | Decomposition | Consumed by |
|---|---|---|---|
| saxpy | `saxpy<T>(alpha: T, x: &[T], mut y: DisjointSlice<T>)` | one element per thread (`LaunchConfig::for_num_elems`); grid-stride deferred: cuda-oxide's idiom is the `LinearTiles` thread-run API, which has no construct-for-construct CUDA C++ mirror | cg, heat |
| reduce | `dot_atomic<T>(x, y, out: &[T])` (the one-element `out` slice is reinterpreted on device as `&T::Atomic`, the way the upstream `atomics` example does); `dot_partials<T>(x, y, mut partials: DisjointSlice<T>)` + `sum_partials<T>` | block: warp shuffle-xor tree, then one atomic per block (`dot_atomic`) or one partial per block and a fixed-order second kernel (`dot_partials`) | cg (two-stage only), norms |
| gemv | `gemv<T>(m: u32, n: u32, a: &[T], x: &[T], mut y: DisjointSlice<T>)` | one warp per row, row-major, lanes stride the row, warp-reduce | cross-check of A_h only |
| spmv | `spmv_csr<T>(row_ptr: &[u32], col_idx: &[u32], vals: &[T], x: &[T], mut y: DisjointSlice<T>)` | CSR-vector: one warp per row | cg |
| cg | host loop `oxnum::host::cg` over `axpy`, `copy`, `dot_partials_*` + `sum_partials_*`, `spmv_csr` (the `laplace5<T>` matrix-free variant moves to milestone 5, where `laplace5` is built) | — | Poisson |
| heat | `laplace5<T>(n: u32, h_inv2: T, u: &[T], mut out: DisjointSlice<T>)`; RK4 stages composed on the host from `laplace5` and `saxpy` | one thread per grid point, 2-D index, no shared-memory tiling in v1 | heat equation |

As built (milestones 2 and 4): the saxpy kernel is named `axpy` in the library;
the dot kernels are not generic but one entry per precision
(`dot_partials_f32`, `dot_partials_f64`, likewise `sum_partials_*`,
`dot_atomic_*`), because each owns a `static mut` block-shared scratch array;
and the kernels live in `oxnum::kernels`, not in the rung binaries, except
`dot_atomic_*` (§9, milestone 4).

As built (milestone 5, 2026-12-25): the stencil is
`laplace5<T>(n: u32, h_inv2: T, u: &[T], mut out: DisjointSlice<T, Runtime2DIndex>)`,
generic, in `oxnum::kernels`, with a variant `laplace5_unchecked` whose five
loads of `u` use `get_unchecked`. The 2-D index type works in a generic
library kernel at `6450374d9` in both indexing modes, so the 1-D fallback the
plan kept in reserve was not needed; the host binds the row width with
`cuda_host::RowWidth::new(out, n)` and the kernel takes its index from
`thread::index_2d_runtime(&out)`. Launch block (32, 8, 1), grid
(⌈N/32⌉, ⌈N/8⌉, 1): x is the column j, so a warp covers 32 consecutive
elements of one grid row. The kernel computes **A_h u**, the negative of the
discrete Laplacian, as `h_inv2 · ((((4·c − w) − e) − s) − n)` in that
association order, a neighbour outside the grid being the constant zero;
`h_inv2` = (N+1)² is passed in `T` and is exact in f32 for N ≤ 4095, the
largest grid the host layer accepts (`oxnum::host::MAX_GRID`). The RK4 step is
composed on the host from `laplace5`, `axpy` and `copy` (not from `laplace5`
and `saxpy` alone): `oxnum::rk4::rk4_step`, 15 launches (4 stencil
applications, 7 axpys, 4 copies) on four vectors, no host read-back. The
matrix-free CG of the cg row runs through `oxnum::host::StencilBackend`
(§9, milestone 5).

The nvcc `.cu` for each rung mirrors the Rust kernel construct for construct:
same decomposition, same warp strategy, `fma()` where Rust calls `mul_add`,
bounds check present in both. Anything else would not be a codegen
comparison. The two things known to differ by construction — Rust slice
bounds checks and `DisjointSlice` provenance — are measured rather than
argued about: every rung is timed with and without `--unchecked-indexing`
(§7.5), and the reduce and spmv rungs keep both a checked and a
`get_unchecked` variant of their inner loop.

### 5.3 Two problems on one operator

**Poisson (steady).** −Δu = f with manufactured solution
u*(x,y) = sin(πx) sin(πy), so f = 2π² u*. Solve A_h u_h = f_h by
unpreconditioned CG from u_0 = 0.

**Correction (2026-12-24).** This section first expected O(√κ) = O(N)
iterations for that right-hand side. u* sampled on the grid is an eigenvector
of A_h (eigenvalue (8/h²)·sin²(πh/2)), so the Krylov space of f_h is
one-dimensional and CG stops after one iteration at every N; the measured
count is 1 for N ∈ {64, 128, 256, 512} in f32 and f64. The manufactured
problem therefore checks the discretization error only. The cg rung adds a
second right-hand side, f ≡ 1, which runs 128, 249, 468, 899 iterations (f64)
and 78, 147, 272, 491 (f32) at those N with the solver run at half the tolerance of §6, and is
what exercises the loop. One iteration is one spmv, three dots (p·Ap, r·r, and
x·x for the stopping rule), three axpys and one copy (p ← r + β p is a copy
of r and an axpy into it).

**Heat (transient).** u_t = Δu, u(·,0) = u*, exact solution
u(x,y,t) = e^{−2π²t} u*(x,y). Method of lines: du_h/dt = −A_h u_h, integrated
with classical RK4 to T = 0.1. The eigenvalues of −A_h lie in (−8/h², 0). The
RK4 stability region meets the negative real axis on (−2.7853, 0]
[Hairer–Wanner §IV.2][2], so Δt·8/h² ≤ 2.7853 gives Δt ≤ 0.348 h². The suite
uses Δt = 0.3 h². With Δt ∝ h² the O(Δt⁴) time error is O(h⁸), so the
measured convergence order is the spatial order, 2 [LeVeque §2.4, §9.2][1].

**Correction (2026-12-25).** As built:

- *Step rule.* steps(N) = ⌈(N+1)²/3⌉ in integer arithmetic and Δt = T/steps,
  so Δt ≤ 0.3 h², with equality exactly when 3 divides (N+1)²: 1409, 5547,
  22 017, 87 723 steps at N = 64, 128, 256, 512. Evaluating ⌈T/(0.3 h²)⌉ in
  f64 gives 5548 and 87 724 at N = 128 and 512, one more, because 0.3 is not
  representable; the integer form is the rule
  (`common::heat_ref::heat_steps`).
- *Stability limit.* For real x, |R(x)| ≤ 1 for R(x) = 1 + x + x²/2 + x³/6 +
  x⁴/24 exactly on [−x\*, 0], where −x\* is the one real root of
  x³ + 4x² + 12x + 24 (that is (R(x) − 1)·24/x), x\* = 2.785293563405282 (bisection in f64;
  the cubic evaluates to 0 there; pinned by `common::heat_ref::tests`). The
  largest eigenvalue is λ^h_{NN} = (8/h²)·cos²(πh/2), so the sharp limit is
  Δt_crit = x\*/λ^h_{NN} = 0.348162·h²/cos²(πh/2): 0.348365·h² at N = 64. The
  0.348 h² above is its limit for h → 0.
- *Two initial conditions.* u⁰ = φ¹¹ (the u\* above; φ^{pq}_{i,j} =
  sin(pπx_i) sin(qπy_j) are the eigenvectors of A_h) and u⁰ = φ¹¹ + φ²¹. With
  a single eigenvector every stage vector of RK4 is a multiple of u⁰, so the
  first run cannot tell the stencil from a multiplication by a scalar (the
  same trap as the one-iteration CG above). The second is not an eigenvector
  and not symmetric under i ↔ j; its PDE solution is
  e^{−2π²t}φ¹¹ + e^{−5π²t}φ²¹.
- *The two error terms.* For a mode with eigenvalue λ^h of A_h and λ of −Δ,
  the fully discrete solution after M steps is ρ^M·φ with ρ = R(−Δt·λ^h), and
  its error against the PDE solution e^{−λT}φ splits into a spatial part
  e^{−λ^h T} − e^{−λT} and a temporal part ρ^M − e^{−λ^h T}. For φ¹¹,
  λ^h_{11} = (8/h²)·sin²(πh/2) = 2π² − (π⁴/6)·h² + O(h⁴), so the spatial part
  is e^{−2π²T}·(π⁴T/6)·h² + O(h⁴) = 0.2255·h² at T = 0.1; the temporal part is
  T·e^{−λ^h T}·(λ^h)⁵·Δt⁴/120 + O(Δt⁵) = 346.9·Δt⁴, which is 2.81·h⁸ at
  Δt = 0.3 h²: 8.8·10⁻¹⁵ at N = 64, which is 1.6·10⁻¹⁰ of the spatial part there
  and about 60 times the f64 rounding of the run (H2 deviation 9.99·10⁻¹⁶ of an
  amplitude 0.139, so 1.4·10⁻¹⁶), and is what H3 measures at that N; 3.7·10⁻¹⁷ at
  N = 128, from where it is below that rounding (**corrected 2026-12-30**: this
  first read "below f64 rounding of the run" at N = 64). Measured
  in f64 on the device, with ‖φ¹¹‖_h = 1/2: ‖u^M − u(T)‖_h = 2.6692·10⁻⁵ at
  N = 64 and 4.2847·10⁻⁷ at N = 512, which is ½·0.22555·h² and ½·0.22552·h².
  So the study of the default grids measures the spatial order only, and the
  temporal order has its own experiment at fixed N (§6.1, H6).

**GEMV's role.** For N = 64 the dense A_h has 4096² entries (134 MB in f64).
The gemv rung applies the dense A_h and the CSR A_h to the same vector and
requires agreement within the §6 bound. For timing, gemv also runs a random
dense matrix at m = n ∈ {1024, 2048, 4096}, where the memory-access pattern is
the point.

### 5.4 Sizes

Convergence studies: N ∈ {64, 128, 256, 512}.
Timing sweeps independent of the PDE: saxpy and reduce at
n ∈ {2²⁰, 2²², 2²⁴}; spmv on A_h at the four N; stencil at the four N; gemv
as above. **Corrected arithmetic (R10, final review):** 8 MB at the RTX 5080's
≈960 GB/s DRAM bandwidth [5] takes ≈8.7 µs — the same order as, not two decades
above, a single kernel launch's ≈5 µs host-enqueue latency, so "moves at least
8 MB" does **not** amortize launch overhead below 1 % at the smaller sizes.
Concretely, saxpy moves 3·n·sizeof(T) bytes and its copy reference
2·⌈3n/2⌉·sizeof(T): at n = 2²⁰ that is 12 MiB (f32) / 24 MiB (f64), at n = 2²²
48 MiB (f32) / 96 MiB (f64), at n = 2²⁴ 192 / 384 MiB. Against the RTX 5080's
64 MB L2 [5], f32 at n ≤ 2²² and f64 at n = 2²⁰ are L2-resident, so the bandwidth
measured there is L2-served rather than DRAM-bound; f64 at n = 2²² is not
resident (**corrected 2026-11-20**: the earlier text implied both small sizes
fit regardless of precision). All of these small configurations are expected
to show up flagged `noisy` (§7.3) for the launch-latency reason above.
Only n = 2²⁴ is large enough to be both DRAM-bound and launch-overhead-
amortized; the README says so, and it is the only size this suite treats as a
clean bandwidth measurement.

## 6. Verification bounds

The CPU reference is always sequential f64. Unit roundoff u is 2⁻²⁴ (f32) or
2⁻⁵³ (f64). γ_n = n·u / (1 − n·u), valid for n·u < 1 [Higham §3.1][3].

| Check | Bound | Norm and population |
|---|---|---|
| saxpy | per element `\|y_gpu[i] − y_ref_T[i]\| ≤ 4u·(\|α x_i\| + \|y_i\|)·(1+4u)`, where y_ref_T is the f64 reference rounded to T; five roundings, `\|δ\| ≤ u` each: α, x, y to T, the device fma, and the f64 reference to T; expanding gives first-order coefficient 4u on `\|α x_i\|` (α, x, fma, reference) and 3u on `\|y_i\|` (y, fma, reference), loosened to 4u on both, with the (1+4u) factor absorbing second-order terms (derivation in `common/src/bounds.rs`) | max over all n elements, for both GPU kernels |
| dot | `\|s_gpu − s_ref\| ≤ γ_d · Σ_i \|x_i y_i\|`, d = ⌈log₂ n⌉ + 2: the shuffle tree is a pairwise summation of depth log₂ 32 per warp, block partials add ⌈log₂(blocks)⌉, and the final stage adds two [Higham §4.2 (pairwise summation)][3] | one scalar; `dot_atomic` is repeated 10 times and the max spread between runs is recorded as a measurement, not a failure |
| gemv, spmv, laplace5 | per row k `\|y_gpu[k] − y_ref[k]\| ≤ γ_{nnz_k} · Σ_j \|a_kj x_j\|`, nnz_k = n for dense, ≤ 5 for A_h [Higham §3.5][3]. **As built for laplace5 (2026-12-25):** `row_allowed(u_T, t, s_k)` = (γ_t(u_T) + γ_t(u₆₄))·s_k of milestone 3, with t ∈ {3, 4, 5} the number of grid points in the row's stencil and s_k = Σ_j \|a_kj u_j\|; measured values and the bitwise relations are in §6.2 | max over rows |
| spmv vs laplace5, gemv vs spmv | same per-row bound applied between the two GPU results. **As built for spmv vs laplace5 (2026-12-25):** `row_pair_allowed(u_T, t, s_k)` = 2γ_t(u_T)·s_k; the two kernels are not bitwise equal (§6.2) | max over rows |
| CG | explicitly recomputed normwise backward error `‖b − A_h x_k‖₂ / (‖A_h‖·‖x_k‖₂ + ‖b‖₂) ≤ tol`, tol = 10⁻⁶ (f32), 10⁻¹² (f64), with ‖A_h‖ replaced by its bound 8/h² (§5.1), residual recomputed in f64 from the T-rounded x_k and b [Higham Thm 7.1, Rigal–Gaches][3]; the recursively updated residual is never used as the stopping criterion for the check. **Deviation (2026-12-24):** this row first asked for `‖b − A_h x_k‖₂ ≤ tol·‖b‖₂` at the same tol. That is unreachable: on the Poisson problem of §5.3 at N = 512, sequential f64 CG from x₀ = 0 (`common::cg_ref`, plain operations, 2048 iterations) has min over the iterates x_1..x_2048 of `‖b − A_h x_k‖₂/‖b‖₂` = 6.2·10⁻¹² > 10⁻¹²; the same loop with every operation rounded to f32 has min 2.1·10⁻³. The backward error of the final iterate with ‖A_h‖ → 8/h² is 1.9·10⁻¹⁶ (f64) and 1.1·10⁻⁷ (f32). Pinned by `common::cg_ref::tests` | Euclidean norm on the N² vector |
| Poisson accuracy | `‖u_h − u*‖_h ≤ C h²` with ‖v‖_h = h·‖v‖₂, and the same in the max norm. **Deviation (2026-12-24):** required in f64 only. Measured f64 slopes over N ∈ {64, 128, 256, 512}: 2.0001 (‖·‖_h) and 1.9998 (max norm). In f32 the errors at those N are 9.80·10⁻⁵, 2.31·10⁻⁵, 5.03·10⁻⁶, 4.44·10⁻⁷ (‖·‖_h) and 1.96·10⁻⁴, 4.62·10⁻⁵, 1.01·10⁻⁵, 9.54·10⁻⁷ (max norm), against 9.73·10⁻⁵, 2.47·10⁻⁵, 6.23·10⁻⁶, 1.56·10⁻⁶ and 1.95·10⁻⁴, 4.94·10⁻⁵, 1.25·10⁻⁵, 3.13·10⁻⁶ in f64: from N = 128 on the f32 rounding error of the solve is a visible fraction of the discretization error, so the f32 slopes (2.57, 2.54) measure rounding and are printed, not required | least-squares slope of log error vs log h over the four grids, required ≥ 1.9 (f64) |
| Heat accuracy | same two norms at T = 0.1, slope ≥ 1.9; additionally ‖u_h^{m}‖_h ≤ ‖u_h^{m−1}‖_h for every step m (the exact solution's energy decays and RK4 within its stability interval is contractive here). **Deviation (2026-12-25):** the slope over N ∈ {64, 128, 256, 512} is required in f64 only; in f32 second order is required on N ∈ {8, 16, 32, 64} instead, and six further checks were added. All of it, with every gate and measured value, is §6.1 | over all steps |

Determinism is stated, not assumed. `dot_atomic` is not bitwise reproducible
between runs and its spread is a column in the CSV. CG uses only
`dot_partials` (fixed order) so iteration counts are comparable between the
two compilers; two CG runs on the same binary must produce identical iteration
counts and bitwise-identical x_k, and the harness checks that.

### 6.1 Heat, as built (2026-12-25)

Every figure in this subsection and the next was measured on 2026-12-25 on the
RTX 5080 (driver 621.01, nvcc 13.2.51, cuda-oxide `6450374d9`) by one
invocation of the heat rung on its default sweep per indexing mode, except in
the two paragraphs dated "after review", which say what they were measured
with; the checked and the unchecked invocation printed the same digits for
every figure here. Errors are computed on the host in f64 from the state read
back.
‖v‖_h = h·‖v‖₂ over the N² grid values, ‖v‖_∞ their largest magnitude, u_T the
unit roundoff of `T`, M = steps(N) (§5.3), u^M the device state after M steps,
u(T) the PDE solution on the grid, u_h(T) = Σ c_pq·e^{−λ^h_pq T}·φ^pq the
semi-discrete solution. ρ̃ is the amplification factor of one step computed in
f64 **from the `T`-rounded coefficients** fl(−Δt), fl(−Δt/2), fl(−Δt/3),
fl(−Δt/6) the device uses, and ρ̃^M is evaluated as exp(M·ln(1 + (ρ̃ − 1)));
Σ ρ̃_pq^M φ^pq is then the exact solution of the scheme the device runs. "Host
emulation" is `common::heat_ref::rk4_device_order::<T>`: the same 15
operations per step in `T`, in the same order, with `mul_add` where the device
has an fma.

Errors against the PDE solution, ‖u^M − u(T)‖, and the H2 quantity ("dev"):

| T | u⁰ | N | steps | ‖·‖_h | ‖·‖_∞ | dev |
|---|---|---|---|---|---|---|
| f64 | φ¹¹ | 64 | 1409 | 2.6692·10⁻⁵ | 5.3352·10⁻⁵ | 9.99·10⁻¹⁶ |
| f64 | φ¹¹ | 128 | 5547 | 6.7762·10⁻⁶ | 1.3550·10⁻⁵ | 1.34·10⁻¹³ |
| f64 | φ¹¹ | 256 | 22 017 | 1.7072·10⁻⁶ | 3.4143·10⁻⁶ | 9.99·10⁻¹⁶ |
| f64 | φ¹¹ | 512 | 87 723 | 4.2847·10⁻⁷ | 8.5693·10⁻⁷ | 2.05·10⁻¹² |
| f64 | φ¹¹ + φ²¹ | 64 | 1409 | 2.9168·10⁻⁵ | 6.6617·10⁻⁵ | 9.94·10⁻¹⁶ |
| f64 | φ¹¹ + φ²¹ | 128 | 5547 | 7.4037·10⁻⁶ | 1.6912·10⁻⁵ | 1.25·10⁻¹³ |
| f64 | φ¹¹ + φ²¹ | 256 | 22 017 | 1.8653·10⁻⁶ | 4.2609·10⁻⁶ | 1.39·10⁻¹⁵ |
| f64 | φ¹¹ + φ²¹ | 512 | 87 723 | 4.6813·10⁻⁷ | 1.0694·10⁻⁶ | 1.93·10⁻¹² |
| f32 | φ¹¹ | 64 | 1409 | 2.6691·10⁻⁵ | 5.3372·10⁻⁵ | 3.63·10⁻⁷ |
| f32 | φ¹¹ | 128 | 5547 | 6.2992·10⁻⁶ | 1.2623·10⁻⁵ | 6.87·10⁻⁶ |
| f32 | φ¹¹ | 256 | 22 017 | 1.9218·10⁻⁵ | 3.9159·10⁻⁵ | 2.57·10⁻⁴ |
| f32 | φ¹¹ | 512 | 87 723 | 3.0847·10⁻⁵ | 6.6371·10⁻⁵ | 4.71·10⁻⁴ |
| f32 | φ¹¹ + φ²¹ | 64 | 1409 | 2.9164·10⁻⁵ | 6.6623·10⁻⁵ | 3.26·10⁻⁷ |
| f32 | φ¹¹ + φ²¹ | 128 | 5547 | 6.2933·10⁻⁶ | 1.4627·10⁻⁵ | 1.71·10⁻⁵ |
| f32 | φ¹¹ + φ²¹ | 256 | 22 017 | 1.7978·10⁻⁵ | 3.7167·10⁻⁵ | 2.39·10⁻⁴ |
| f32 | φ¹¹ + φ²¹ | 512 | 87 723 | 3.0739·10⁻⁵ | 6.4747·10⁻⁵ | 4.56·10⁻⁴ |

The checks. "Slope" is the least-squares slope of ln(error) against ln(h)
(H4, H4b) or ln(Δt) (H6) over the four points named.

| # | Check and population | Gate | Measured |
|---|---|---|---|
| H1 | The cuda-oxide state equals the host emulation bit for bit: after 16 steps at every N of the sweep, and after all M steps for N ≤ 128 (1409 and 5547 steps), u⁰ = φ¹¹ + φ²¹; also the final state of each of the 8 small-grid runs of H4b | required, both precisions | equal in every case. The nvcc run (u⁰ = φ¹¹, all M steps, each N) ends bitwise equal to the cuda-oxide run: 8 of 8; required since it was measured |
| H2 | Closed form: dev = max_k \|u^M_k − Σ ρ̃_pq^M φ^pq_k\| / max_k \|u^M_k\|, every full run (cuda-oxide: 2 u⁰ × 4 N; nvcc: φ¹¹ × 4 N; the CSR matrix as operator: φ¹¹ at the first N) | f64: ≤ 10⁻⁹. f32: ≤ max(steps, 8)·u_T, **an empirical gate, not a bound**: less than one unit roundoff of drift per step on average. It is steps·u_T on every grid with at least 8 steps (N ≥ 4); the floor 8·u_T is for N = 2 and 3 (3 and 6 steps), see "Grids below the default sweep" | table above. f64 at most 2.05·10⁻¹². f32 against gates 8.40·10⁻⁵, 3.31·10⁻⁴, 1.31·10⁻³, 5.23·10⁻³: at most 0.196 of the gate (φ¹¹, N = 256). CSR operator, N = 64: 9.99·10⁻¹⁶ (f64), 3.04·10⁻⁷ (f32) |
| H3 | The error is the spatial error, up to the temporal error of the scheme: \|e/σ − 1\| with e = ‖u^M − u(T)‖_h and σ = ‖u_h(T) − u(T)‖_h, every full run | f64: ≤ 10⁻⁵ + τ/σ, τ = ‖Σ ρ̃_pq^M φ^pq − u_h(T)‖_h, both norms from the closed forms on the host in f64 (changed 2026-12-25 from the constant 10⁻⁵, see "Grids below the default sweep"). As evaluated, τ/σ is 1.65·10⁻¹⁰, 2.1·10⁻¹², 0, 3.4·10⁻¹¹ (φ¹¹) and 7.80·10⁻¹⁰, 1.3·10⁻¹¹, 2.9·10⁻¹², 3.1·10⁻¹¹ (two modes) at the four N, the last two of each being the f64 resolution of the two closed forms and not τ (12.5·h⁶ is 4·10⁻¹⁴ and 7·10⁻¹⁶ there): on the default sweep the gate is 10⁻⁵. f32: printed | f64, φ¹¹: 1.67·10⁻¹⁰, 1.35·10⁻⁹, 8.22·10⁻¹², 3.27·10⁻⁷; two modes: 4.48·10⁻¹⁰, 1.08·10⁻⁹, 3.16·10⁻¹¹, 2.65·10⁻⁷ (N = 64, 128, 256, 512). f32, φ¹¹: 2.2·10⁻⁵, 0.070, 10.3, 71.0; two modes: 1.3·10⁻⁴, 0.150, 8.64, 64.7 |
| H4 | Order in space on N ∈ {64, 128, 256, 512}: slopes of ‖u^M − u(T)‖_h and ‖·‖_∞, both u⁰ | f64: each ≥ 1.9. f32: printed, "reported, not required" | f64: 2.0001, 1.9998 (φ¹¹); 2.0001, 2.0001 (two modes). f32: −0.226, −0.261; −0.177, −0.124 |
| H4b | Order in space where f32 can show it: the same slopes on N ∈ {8, 16, 32, 64} (27, 97, 363, 1409 steps), run on every invocation whatever `--sizes` is | each in [1.9, 2.1], both precisions | f64: 2.0028, 1.9883 (φ¹¹); 2.0080, 2.0046 (two modes). f32: 2.0029, 1.9883; 2.0081, 2.0046 |
| H5 | Norm: r_m = ‖u^m‖₂² from the device (two-stage fixed-order dot in `T`) is finite and r_m ≤ r_{m−1} at every step of every cuda-oxide full run (the driver stops at the first violation); for u⁰ = φ¹¹ also \|r_m/r_{m−1} − ρ̃²\| ≤ 4γ_d(u_T), d = `dot_depth(N², 8, 256)` = 25. The factor 4 is empirical: 2γ_d is what the two dots can contribute, the other 2γ_d is an allowance for the rounding of one step | required, both precisions | no increase in 233 392 steps per precision. Largest ratio deviation 5.55·10⁻¹⁶ against 1.11·10⁻¹⁴ (f64), 2.53·10⁻⁷ against 5.96·10⁻⁶ (f32). Smallest decrease min_m (1 − r_m/r_{m−1}), φ¹¹: 2.7974·10⁻³, 7.1142·10⁻⁴, 1.7929·10⁻⁴, 4.5002·10⁻⁵ (f64, equal to 1 − ρ̃² to the digits shown); 2.7972·10⁻³, 7.1118·10⁻⁴, 1.7904·10⁻⁴, 4.4750·10⁻⁵ (f32) |
| H6 | Order in time: N = 16, u⁰ = φ¹¹ + φ²¹, steps ∈ {89, 178, 356, 712}, slopes of ‖u^M − u_h(T)‖_h and ‖·‖_∞ against ln Δt | f64: each in [3.9, 4.1]. f32: printed | f64: errors 1.4884·10⁻⁹, 9.0961·10⁻¹¹, 5.6218·10⁻¹², 3.4940·10⁻¹³ (‖·‖_h), 3.2736·10⁻⁹, 2.0028·10⁻¹⁰, 1.2385·10⁻¹¹, 7.6994·10⁻¹³ (‖·‖_∞); slopes 4.0186, 4.0177. f32: errors 5.5·10⁻⁹ to 3.2·10⁻⁸ (‖·‖_h), a rounding floor above the temporal error at all four step counts; slopes −0.79, −0.69 |
| H7 | Stability pair: u⁰ = φ^{NN}, N = 64, 100 steps at Δt = 0.95·Δt_crit and at 1.05·Δt_crit, Δt_crit = x\*/λ^h_{NN} = 8.245328·10⁻⁵. "Amplitude" is max_k\|u¹⁰⁰_k\| / max_k\|u⁰_k\| | inside: max_k\|u_k − ρ̃¹⁰⁰u⁰_k\| ≤ 10⁻¹²·max\|u⁰\|, amplitude < 10⁻⁶, every r_m = ‖u^m‖₂² of the run finite, and u¹⁰⁰ equal to the host emulation bit for bit (the last two added 2026-12-25, see "NaN and the inside half of H7"); outside: amplitude > 10⁶ and \|amplitude/ρ̃¹⁰⁰ − 1\| ≤ 10⁻⁹; f32: 10⁻⁶ and 10⁻⁵ in place of 10⁻¹² and 10⁻⁹. Also, outside: the norm increases at step 1, and a run without permission to grow is stopped by the driver at step 1 | f64 inside: amplitude 6.6718·10⁻¹⁰ (= ρ̃¹⁰⁰), deviation 1.16·10⁻¹⁷; outside: amplitude 1.068922·10⁹, mismatch 6.46·10⁻¹⁴. f32 inside: amplitude 7.5965·10⁻⁹ (ρ̃¹⁰⁰ = 6.6719·10⁻¹⁰), deviation 7.11·10⁻⁹; outside: amplitude 1.068926·10⁹, mismatch 2.52·10⁻⁷. First increase at step 1 and driver stop at step 1 in both precisions. Inside state bitwise equal to the host emulation, all 4096 elements, and all 101 norms finite, in both precisions and both indexing modes |

One further requirement was added while building (not in the first design): for
u⁰ = φ¹¹ the pointwise ratio u^M_k / (ρ̃^M·φ¹¹_k) must lie in (0.5, 1.5) at
every grid point, which asserts that the state is positive with a margin, also
at the corners where φ¹¹ is smallest. Measured range over the four N:
[0.99999266, 1.00047160] in f32; 1.000000000 to nine decimals in f64.

Why the row deviates, and what the figures say:

- **f32 slopes over the default grids measure rounding.** From N = 256 the f32
  rounding error accumulated over 22 017 and 87 723 steps exceeds the O(h²)
  error: ‖u^M − u(T)‖_h is 11.3 and 72.0 times the spatial error
  ‖u_h(T) − u(T)‖_h at N = 256 and 512 for u⁰ = φ¹¹ (9.6 and 65.7 times for
  two modes), where in f64 the two agree to 3.3·10⁻⁷ or better (H3). At
  N = 128 the f32 error is 7.0 % (15.0 %) *below* the spatial error: rounding
  is already visible, with the other sign. A slope through those points is
  not an order of convergence, so it is printed and not required. On
  N ∈ {8, 16, 32, 64} the runs are at most 1409 steps, the f32 errors equal
  the f64 ones to three digits or better (‖·‖_h, φ¹¹: 1.4004·10⁻³,
  3.9083·10⁻⁴, 1.0351·10⁻⁴, 2.6691·10⁻⁵ in f32 against 1.4004·10⁻³,
  3.9083·10⁻⁴, 1.0359·10⁻⁴, 2.6692·10⁻⁵ in f64), and second order is required
  there in both precisions (H4b). The window is two-sided because a slope
  above 2.1 on those grids would be rounding again. The max-norm slope 1.9883
  for φ¹¹ is below 2 in both precisions: it is the O(h⁴) term on the coarse
  grids. The f32 state itself is pinned by H1 (bit for bit, all steps for
  N ≤ 128, 16 steps above) and by H7; the full-run f32 gate of H2 is loose by
  comparison and says so.
- **The f64 closed-form deviation is not monotone in N**, and that is the
  arithmetic: it is 1.0·10⁻¹⁵ at N = 64 and 256 and 1.3·10⁻¹³, 2.0·10⁻¹² at
  N = 128 and 512, which is 0.217·steps·u and 0.21·steps·u. The large values
  occur exactly where 3 divides (N+1)² (129 = 3·43, 513 = 3³·19): then
  steps = (N+1)²/3 exactly and fl(Δt)·h_inv2 = 0.30000000000000004, so the four
  accumulator updates of a step add (0.05, 0.1, 0.1, 0.05)·D to `acc`, D being
  the stencil's bracket, a multiple of ulp(u); the exact results sit on a
  lattice of spacing ulp/20 or ulp/10 displaced by about 10⁻⁴ ulp, a fixed
  fraction of them next to a rounding tie, and the displacement breaks those
  ties with one sign. This mechanism was measured on the host emulation while
  planning, on the first step only (fraction of grid points within 10⁻³ ulp of
  a tie: 0.05 to 0.10 per update at N = 128 and 512 against 0.001 to 0.002
  with one more step; mean signed rounding error +0.148 ulp per step against
  −0.002); that the bias persists over the run is inferred from the total and
  from its absence with 5548 steps (1.4·10⁻¹⁵) and with the CSR operator
  (9.0·10⁻¹⁶, host emulation); no derivation of its sign is given. The gate
  holds with a margin of 500 and the step rule is kept. It is also why H3 is
  3.3·10⁻⁷ at N = 512 and 10⁻⁹ or less at N ≤ 256: its margin to the gate at
  N = 512 is 30.
- **H7 inside is measured against the initial amplitude.** After 100 steps the
  mode has decayed to 6.7·10⁻¹⁰ while rounding noise left in slowly decaying
  modes is of order u_T, so in f32 the amplitude is 7.6·10⁻⁹, eleven times
  ρ̃¹⁰⁰; a tolerance relative to the decayed amplitude would fail there for a
  correct kernel.
- **The reference uses the rounded coefficients.** In f32, at N = 64, they move
  ρ̃ by a relative 1.27·10⁻⁷ at 0.95·Δt_crit and 3.06·10⁻⁸ at 1.05·Δt_crit, so
  ρ̃¹⁰⁰ by 1.27·10⁻⁵ and 3.06·10⁻⁶ (host, f64, `rk4_growth` with the f32-rounded
  against the unrounded coefficients). The measured f32 mismatch of H7,
  2.52·10⁻⁷, is that of the outside run, so the like-for-like factor is 12
  (**corrected 2026-12-30**: this first compared the inside shift with the
  outside mismatch and gave "fifty times"). With unrounded coefficients the
  outside mismatch would be about 3.1·10⁻⁶, still inside its 10⁻⁵ gate: that
  gate does not by itself show that the rounded coefficients are needed; the
  f64 gate of H2 and the f32 bitwise equality of H1 do not depend on them.
- **What H4 and H4b cannot see.** Both use Δt ∝ h², where the temporal error
  is O(h⁸) (§5.3), so they measure the order in space only, whatever the
  scheme's order in time. The order in time is required on the device in f64
  only (H6; its f32 slopes are printed). In f32 it is not measured on the
  device: it rests on H1, the bitwise equality with the host emulation, and on
  the host unit tests of that emulation.

Three of the gates (H1, H2, H7) were seen to fail on a deliberate fault, in
f32 at N = 64, one run each: `neg_dt` in place of `neg_half_dt` in launch 9
fails H1 at the first small grid (64 of 64 elements differ); the closed form
with M + 1 steps fails H2 (1.44·10⁻³ against 8.40·10⁻⁵); the "outside" run at
0.99·Δt_crit fails H7 (amplitude 1.5·10⁻²); the "inside" run at 1.01·Δt_crit
fails H7 (deviation 2.5·10⁻⁵ against 10⁻⁶). H3, H4, H4b, the ratio form of
H5, H6 and the nvcc equality of H1 were not exercised that way on the device.
The two faults of "NaN and the inside half of H7" below were. H2 and H3 are
also exercised on the host emulation, not on the device, by the second unit
test named under "Grids below the default sweep".

**Grids below the default sweep (2026-12-25, after review).** The size study
runs for every N of `--sizes` with 2 ≤ N ≤ 512 (at N = 1 there is no mode φ²¹;
above 512 it is skipped for its cost). As first built, two of its gates were
constants set on the default grids, and they failed a correct run on small
grids; the note made while building, that running the study down to N = 2
would cost nothing if that choice was wrong, was itself wrong. Both failures
were reproduced on the device before the gates were changed, each with the
state bitwise equal to the host emulation after all M steps:

- **H3 was |e/σ − 1| ≤ 10⁻⁵**, with e = ‖u^M − u(T)‖_h and
  σ = ‖u_h(T) − u(T)‖_h. On a small grid that quantity is not rounding. It is
  τ/σ, where τ = ‖Σ ρ̃_pq^M φ^pq − u_h(T)‖_h is the temporal error of the scheme
  at T: to leading order 2.81·h⁸ / (0.2255·h²) = 12.5·h⁶ for φ¹¹ under
  Δt ≤ 0.3·h² (§5.3). Evaluated on the host in f64 from the two closed forms,
  τ/σ is 2.02·10⁻² (φ¹¹) and 0.150 (two modes) at N = 2, is below 10⁻⁵ from
  N = 10 (φ¹¹) and from N = 13 (two modes), and is 1.65·10⁻¹⁰ and 7.80·10⁻¹⁰ at
  N = 64 (f64 coefficients; with the f32-rounded ones ρ̃ also carries their
  rounding and τ/σ is 1.3·10⁻⁴ at N = 64, which is printed, H3 not being
  required in f32). The constant failed for N ≤ 9 (φ¹¹) and N ≤ 11 (two modes,
  where the measured |e/σ − 1| is 0.57 to 0.72 of τ/σ): 7.19·10⁻⁵ at N = 8, f64,
  two modes. The gate is now 10⁻⁵ + τ/σ. By the triangle inequality
  |e − σ| ≤ ‖u^M − u_h(T)‖_h ≤ ‖u^M − Σ ρ̃^M φ‖_h + τ, so the gate holds at every
  N whenever the rounding accumulated by the run, ‖u^M − Σ ρ̃^M φ‖_h, is at most
  10⁻⁵·σ; for one mode the three closed forms are parallel, |e/σ − 1| = τ/σ up
  to that rounding, and the gate has no other slack. What H3 asserts therefore
  depends on N: where τ/σ < 10⁻⁵ (from N = 13 for both u⁰), that the error is
  the spatial error to a relative 2·10⁻⁵; below, that it is the spatial error
  and the temporal error the scheme predicts.
- **The f32 gate of H2 was steps·u_T.** "Less than one unit roundoff of drift
  per step on average" is a statement about many steps. At N = 2 (3 steps) the
  two-mode run deviates by 2.03·10⁻⁷ = 3.41·u_T, more than 3·u_T. The gate is
  now max(steps, 8)·u_T, which differs from the old one at N = 2 and 3 only
  (3 and 6 steps). The floor 8 is as empirical as the rest of the gate.

Measured on N = 2, 3, …, 63 (62 grids, 3 to 1366 steps), 2026-12-25, same
machine and pin, by one invocation at `--sizes 2,…,63 --precision both` per
indexing mode; the two printed the same digits for every figure that is not a
timing. "Runs" are counted per precision.

| Check | Population | Result |
|---|---|---|
| H1 | u⁰ = φ¹¹ + φ²¹, cuda-oxide state after min(16, M) steps and after all M steps against the host emulation; u⁰ = φ¹¹, nvcc final state against cuda-oxide; 62 N × 2 precisions each | bitwise equal, 124 of 124 and 124 of 124 |
| H2 | cuda-oxide, 2 u⁰ × 62 N; nvcc, φ¹¹ × 62 N | f64: at most 2.84·10⁻¹⁴ (N = 59, φ¹¹). f32: at most 0.426 of the gate (N = 2, two modes: 3.41·u_T against 8·u_T), and at most 0.348 of it where the gate is steps·u_T (N = 4, two modes, 9 steps) |
| H3 | f64, cuda-oxide, 2 u⁰ × 62 N | inside the gate in all 124 runs. Largest fraction of the gate: 0.9995 (N = 2, φ¹¹: 2.017·10⁻² against 2.018·10⁻², which is τ/σ itself) |
| H5 | r_m at every step, both u⁰; the ratio for φ¹¹ | no increase in 59 678 steps per precision (2 × Σ_{N=2}^{63} steps(N) = 2 × 29 839). Ratio deviation at most 5.55·10⁻¹⁶ against 1.11·10⁻¹⁴ (f64) and 2.90·10⁻⁷ against 5.96·10⁻⁶ (f32); d = 25 at every N |
| pointwise range | φ¹¹, all N² points of each N | f32: [0.99998678, 1.00001499]. f64: 1.000000000 to nine decimals |
| CSR matrix as operator | φ¹¹; 62 further invocations `--sizes N --precision both`, checked indexing only (the CSR run is made at the first size of an invocation) | H2, f64: at most 1.40·10⁻¹⁵ (N = 53). H2, f32: at most 0.405 of the gate (N = 6, 17 steps: 6.88·u_T). H3, f64: inside the gate at every N |

Two unit tests keep this on the host, where the device state is known bit for
bit: `common::heat_ref::tests::full_run_gates_hold_on_the_emulation_at_every_small_grid`
holds the host emulation to the gates of H2 (both precisions) and H3 (f64) at
every 2 ≤ N ≤ 48, both u⁰; `full_run_gates_reject_a_state_one_step_late`
requires the same gates to fail on a state M + 1 steps old measured as M
steps, on those grids and N = 64, so the gates have not become vacuous where
they were widened. Not run on the device: any N strictly between 64 and 512
other than 128 and 256. A scan of the host emulation over 2 ≤ N ≤ 130 made
while fixing (both u⁰, both precisions, not committed) gave an f32 deviation
of at most 0.2415·steps·u_T on 5 ≤ N ≤ 130 (N = 101, φ¹¹), and an f64 rounding
part ‖u^M − Σ ρ̃^M φ‖_h/σ, the quantity the 10⁻⁵ of H3 is there for, of at most
1.35·10⁻⁹ (N = 128, φ¹¹).

**NaN and the inside half of H7 (2026-12-25, after review).** `f64::max` and
`f64::min` return their other operand when one operand is NaN. Every maximum
the gates read (max|u|, max|u − v|, the max norm of `grid_errors`, the
pointwise range, the ratio deviation of H5) was folded with them, so it
ignored NaN elements and was 0 for a state with no number in it. The inside
run of H7 has the driver's stop switched off, as the outside run must, so
there such a state passed: with the inside step size set to 3·Δt_crit as a
deliberate fault (R(−3x\*) = 133.4 per step; the f32 state overflows and is
NaN within the 100 steps) the rung printed amplitude 0, deviation 0 and
`SUCCESS`. In f32 an all-zero state passed too (zeros substituted on the host
for the state read back, as a second fault), because the tolerance
10⁻⁶·max|u⁰| is 1500·ρ̃¹⁰⁰·max|u⁰|. Now the folds return NaN if any element is
NaN (`common::bounds::{nan_max, nan_min, max_abs, max_abs_diff, min_max}` and
`grid_errors`), every norm of the inside run must be finite, and its final
state must equal the host emulation bit for bit. With that, the same two
faults fail the rung: `max_k |u_k − ρ̃¹⁰⁰u⁰_k| = NaN`, and 4096 of 4096
elements differing from the emulation. Each of the four runs (two faults,
before and after) was f32, N = 64, checked indexing, once.

### 6.2 `laplace5`, as built (2026-12-25)

Measured in the same invocations as §6.1, on two inputs: φ¹¹ + φ²¹
and a vector of N² values in [−1, 1) from a 64-bit linear congruential
generator (seed 7, `common::refs::lcg`). Both inputs are run at each size given
to `--sizes`: the default sweep, and N ∈ {2046, 4095} in one separate
invocation. The edge grids N ∈ {1, 2, 33, 100} (one point; no interior point;
two sides that are not multiples of the launch block) are run on every
invocation with the random input only (`check_kernels(&mut g, Input::Random)`;
**corrected 2026-12-30**, this first read "two inputs per size" for them
too).

| Pair | Relation | Measured |
|---|---|---|
| cuda-oxide `laplace5` vs host emulation `common::refs::laplace5_device_order::<T>` | bitwise, required | equal on every row of every input and size, both precisions; in both indexing modes at the default and edge sizes, in checked mode at N = 2046 and 4095 (the unchecked-indexing build was not run there) |
| cuda-oxide `laplace5_unchecked` vs the same emulation | bitwise, required | equal, likewise |
| nvcc `laplace5` vs the same emulation | bitwise, required since it was measured | equal, likewise |
| any of the three vs the f64 reference `laplace5_ref` | `row_allowed(u_T, t, s_k)` per row | largest \|out_k − ref_k\|/s_k over the default sizes, random input: 3.26·u_T (f32, N = 512) and 5.33·u_T (f64, N = 512), against 5·u_T and 10·u_T for an interior row; two modes: 0.74·u_T and 1.72·u_T. N = 2046: 3.61 and 5.56; N = 4095: 3.35 and 3.96 |
| `laplace5` vs `spmv_csr` on `laplace_csr(N)`, same compiler, N ≤ 2046 | **not bitwise**; `row_pair_allowed(u_T, t, s_k)` = 2γ_t(u_T)·s_k per row | largest \|difference\|/s_k, random input, N = 64, 128, 256, 512: 3.27, 3.72, 3.80, 3.96·u_T (f32) and 3.49, 3.81, 4.35, 4.56·u_T (f64), against 10·u_T; N = 2046: 4.79 and 5.57. Rows that agree bit for bit, random input: 1745 of 4096, 6597 of 16 384, 26 294 of 65 536, 105 173 of 262 144 (f32); 1745, 6840, 27 380, 109 306 (f64). Two modes, default sizes: between 13 and 34 rows agree |
| RK4 state vs host emulation; cuda-oxide vs nvcc final state | bitwise | §6.1, H1 |

The stencil has one value under IEEE-754 whatever a compiler contracts: 4·c is
a scaling by a power of two and exact, so fma(4, c, −w) and fl(fl(4c) − w) are
the same number; the final product has no adjacent addition; subtracting the
zero of a missing neighbour is exact. In the snapshots cuda-oxide's PTX has
`fma.rn(c, 4, −w)` where nvcc's has `mul` and `sub`, and both SASS listings
have one FFMA/DFMA, three FADD/DADD and one FMUL/DMUL in the same order
(`results/codegen/heat/6450374d9b/`). That neither pipeline reassociates the
four subtractions is what the bitwise rows above establish.

`laplace5` and `spmv_csr` differ because `spmv_csr` rounds each product
a_kj·u_j and then adds the five lanes in its butterfly order, while `laplace5`
sums first and scales once. The cross-check runs for N ≤ 2046, where
4(N+1)² < 2²⁴. That is a choice of size, not a limit of exactness: the
entries of `laplace_csr(N)` are exact in f32 for every N ≤ 4095, because
(N+1)² ≤ 2²⁴ is representable and the factor 4 is a power of two (checked
for all N in 1..4095). The plan and the first version of the rung's skip
message gave "exact in f32 only for N ≤ 2046" as the reason; that was wrong
and the message was corrected. At N = 4095 the stored matrix would have
83 828 745 entries; the cross-check was not run there.

Lengths: `Ops::laplace5[_unchecked]` returns `LengthMismatch` before any launch
unless `u` and `out` both hold N² elements, and `rk4_step` likewise unless the
state and the three scratch vectors hold the operator's dimension; the rung
requires both refusals.

## 7. Timing protocol

One protocol for both compilers; the only variable is the kernel.

1. **Warm-up.** 10 untimed launches per configuration. The first launch of a
   cuda-oxide module also pays the PTX→SASS JIT; that time is recorded once per
   binary in its own column, never folded into kernel time.
2. **Samples.** 100 timed launches. Each launch is bracketed by a pair of
   `cuda_core::Event`s recorded on the same stream; `Event::elapsed_time`
   gives one sample in milliseconds, stored as microseconds.
3. **Statistic.** The reported time is the median of the 100 samples. The
   interquartile range is stored beside it. A configuration whose IQR exceeds
   5 % of its median is flagged `noisy`. That flag is the WSL2 noise detector;
   flagged rows are reported but excluded from ratio claims.
4. **Derived rates.** Achieved bandwidth in GB/s is compulsory bytes moved
   divided by median time: saxpy 3·n·sizeof(T); dot 2·n·sizeof(T); gemv
   (m·n + n + m)·sizeof(T); spmv (nnz·(sizeof(T)+4) + (m+1)·4 + n·sizeof(T) +
   m·sizeof(T)); laplace5 2·N²·sizeof(T) (assumes the stencil's five reads of
   u hit cache after the first; the actual DRAM traffic is not claimed);
   `rk4_step` (milestone 5) 37·N²·sizeof(T): 4 stencil applications at 2·N²,
   7 axpys at 3·N² and 4 copies at 2·N² elements, with its own copy reference
   `copy_rk4` over ⌈37N²/2⌉ elements. It is
   reported against a peak measured on this machine by a plain
   device-to-device copy kernel launched over the SAME BYTE COUNT as the rung
   it is peak for (**R1, final review**: for saxpy, `n_copy` elements with
   `n_copy = ⌈3n/2⌉` so `2·n_copy·sizeof(T) ≥ 3·n·sizeof(T)`), never against
   the datasheet; `copy_peak_gbps` is the higher of the two compilers'
   bandwidths on that copy, i.e. the smaller of their two medians, not the
   larger. FLOP rates are reported only for gemv (2mn) and laplace5 (6N²);
   `gflops` stays empty for `rk4_step`, whose count is 4·6N² + 7·2N² = 38·N²
   per step (an fma counted as two).
5. **Modes.** {f32, f64} × {checked, `--unchecked-indexing`}. The nvcc side
   has no analogue of the unchecked flag; its two rows are identical by
   construction and the unchecked row is the like-for-like comparison.
6. **Row schema.** One CSV line per (rung, kernel variant, compiler,
   precision, indexing mode, size):
   `date, cuda_oxide_rev, nvcc_version, driver_version, gpu_name, rung,
   variant, compiler, precision, indexing, size, median_us, iqr_us, noisy,
   gbps, copy_peak_gbps, gflops, regs_per_thread, spill_store_bytes,
   spill_load_bytes, static_smem_bytes, jit_ms, dot_spread`. Static resource
   columns come from `ptxas -v -arch=sm_120a` run on each side's PTX, so the
   assembler is the same for both; the oxide side's PTX is read out of the
   running binary's own embedded artifact payload (`cuda_core::embedded`), not
   from a side file a stale `cargo oxide pipeline` run could leave stale.
   Committed under `results/rows/<rev[..10]>/<rung>-<mode>.csv` (one file per
   indexing mode) **only** for the exact default sweep at `--precision both`
   (**R5, final review**); every rung's `--out <path>` flag overrides this,
   and any other sizes or precision default instead under
   `target/oxnum/<rung>-<mode>.csv` so a smoke run or an ad hoc size never
   touches committed data. The path written is always printed.

What this protocol does not claim: absolute peak numbers comparable to a
native-Linux box. A cuda-oxide/nvcc ratio measured on the same machine in the
same minute is defensible; a GB/s figure compared across machines is not, and
the README says so.

## 8. Codegen-diff workflow

Triggered when a ratio in the CSV falls outside [0.9, 1.1] on a non-noisy
row, or when spill bytes are non-zero on one side only, or when the opcode
counts in step 2 differ in local-memory traffic.

1. **Snapshot.** `common::bin::snapshot` (`just snapshot <rung>` /
   `just snapshot-unchecked <rung>`) collects, per module: the cuda-oxide
   `.ll`, `.linked.opt.ll`, `.ptx` (from `cargo oxide pipeline --arch sm_120a`
   run in the rung directory, which writes them at the workspace root, not
   inside the rung directory), and the nvcc `.ptx` (from OUT_DIR). Both PTX
   files go through the same `ptxas -arch=sm_120a` to cubin, then
   `cuobjdump --dump-sass`, under `results/codegen/<rung>/<rev>/` for the
   checked build and `results/codegen/<rung>/<rev>-unchecked/` for the
   `--unchecked-indexing` one.
2. **Normalize and count.** `common::codegen::normalize_ptx` /
   `normalize_sass` strip register numbers, label names, `.loc` / `//`
   comment lines, and (for SASS) the leading `/*addr*/` program-counter and
   trailing `/* <encoding> */` columns `cuobjdump` prints, writing
   `<side>.norm.ptx` and `<side>.norm.sass` so `diff` shows instruction-mix
   differences rather than renaming or PC drift. `opcode_counts` classifies:
   global loads/stores, local loads/stores, shared loads/stores, shuffles,
   fma, plain fmul/fadd, integer ops (`int_ops`: index/address arithmetic and
   compares — `add`/`sub`/`mul`/`mad`/`div`/`rem`/`and`/`or`/`xor`/`not`/
   `shl`/`shr`/`min`/`max`/`neg`/`setp`/`cvt` on an integer-typed operand),
   branches split into `bra_cond` (predicated `@%p bra`: data-dependent —
   bounds checks, `Option` matches) and `bra_uncond` (`bra.uni` or an
   unpredicated `bra`: control-flow structure, not data), barriers, and total
   instructions. Counts are printed and written to `counts.txt` twice over:
   once per `.visible .entry` (pairing an oxide `<fn>_TID_<hash>` symbol
   against nvcc's `<fn>_<precision>` by the kernel's own stem and precision —
   cuda-oxide's PTX carries no precision in the symbol name, so
   `entry_stem_and_precision` reads it off the entry body instead), and once
   as module-wide totals.
3. **Classify.** The difference lands in one bucket, and the bucket names the
   layer to inspect first:
   - local loads/stores on the cuda-oxide side only → spill or un-promoted
     alloca → `dialect-mir` mem2reg / `mir-lower`;
   - extra branches → bounds checks or `Option` matching that did not fold →
     compare the unchecked row first, then `mir-transforms`;
   - fma missing on one side → contraction blocked by IR shape → `llvm-export`
     / `--no-fmad` control run;
   - different loop structure → grid-stride or warp decomposition lowered
     differently → `mir-importer`.
4. **Reduce.** Cut the rung's kernel down until the diff is one construct, in
   a scratch crate shaped like an upstream example (§2). That crate is the
   reproducer.
5. **Report.** The reduced Rust kernel, the equivalent `.cu`, both normalized
   PTX excerpts, the SASS opcode-count table, the CSV row with the ratio, and
   the cuda-oxide rev. Posted to `#contributors` first per CONTRIBUTING.md;
   promoted to an issue or PR on the maintainers' say-so.

## 9. Milestones and order

Each milestone ends with the rung's binary printing `SUCCESS`, its CSV rows
committed, and its codegen snapshot committed.

1. **common + saxpy.** `Real`, `refs`, `bounds`, `timing`, `nvcc`, `report`,
   the copy-kernel peak (a device-to-device copy written once in cuda-oxide and
   once in nvcc, launched over the same byte count as saxpy; the peak is the
   higher of the two compilers' copy bandwidths, i.e. the smaller of their two
   medians, never the larger), and the saxpy rung end to end. Proves the
   harness, the build-script nvcc path, the pinned-rev backend build, and f64
   on device.
2. **reduce.** Done 2026-11-21 (`docs/superpowers/specs/2026-11-20-rung-2-reduce-design.md`):
   two-stage fixed-order dot
   (checked and unchecked inner loop), atomic dot with spread, norm2, host
   emulator of the device summation order as the bitwise oracle, harness
   extracted to `common::harness`. The f64 `WarpShuffle` gap in upstream
   `cooperative_groups` is a filing candidate, not a blocker (`Real::shfl_xor`
   uses `warp::shuffle_xor_f64`).
3. **gemv + spmv.** Done 2026-12-11. Warp-per-row on dense and CSR; A_h construction; the
   dense-vs-CSR cross-check. As built: the per-row bound is
   `(γ_t(u_T) + γ_t(u₆₄)) · Σ_j |a_kj x_j|` with t the number of products in the row
   that are not exactly zero (the second term is the f64 reference's own error), and the
   gemv-vs-spmv bound is `2 γ_t(u_T) · Σ_j |a_kj x_j|` (`common::bounds::row_allowed`,
   `row_pair_allowed`); both kernels are also checked bitwise against a host emulation of
   the lane-stride and butterfly order. The nvcc `gemv` takes `(a, x, y, m, n)`, pointers
   first, where the Rust kernel takes `(m, n, a, x, y)`. A CSV `size` is the grid
   dimension N for spmv and n (= m) for gemv. gemv has no `get_unchecked` variant (§5.2
   keeps one for reduce and spmv only).
4. **cg.** Done 2026-12-24. As built:
   - **Library.** The kernels moved from the rung binaries into the library
     crate `oxnum` (`oxnum::kernels`), with a host layer `oxnum::host`
     (`Ops`, `DeviceCsr`, `DotWork`, `cg`, and `cg_with` over a `CgBackend`
     trait so the nvcc twins run the same loop). The nvcc bodies moved to
     `cuda/oxnum.cuh`. Per-entry opcode counts of every moved kernel are
     unchanged for both compilers; `gemv`'s cross-check now launches the
     library `spmv_csr` (the spmv rung's kernel) instead of a private copy.
   - **Atomic dot stays in `reduce`.** With `dot_atomic_f64` placed in
     `oxnum`, the build failed at `6450374d9` with
     `[rustc_codegen_cuda] Device codegen failed: PTX generation failed:
     Translation failed: dot_atomic_f64: ["oxnum/src/lib.rs": line: 307,
     column: 21] Compilation error: invalid input program. Unsupported
     construct: atomic ordering must be a compile-time constant (a literal
     AtomicOrdering variant)`. The call there was
     `out[0].fetch_add(s, AtomicOrdering::Relaxed)`; the same kernel compiles
     in the `reduce` binary crate.
     **Correction (2026-12-25).** This item first gave the cause as "a
     concrete kernel that calls `fetch_add` does not compile in a library
     crate" and left it uninvestigated. That cause is wrong: the failure is
     not about the crate boundary (reported upstream as
     NVIDIA/cuda-rust#2033, which holds the reproducer). `oxnum` is also compiled as a
     build-dependency (`common` depends on `oxnum`, and every rung's build
     script uses `common`), and that unit is built at opt-level 0. At
     opt-level 0 device codegen rejects the atomic ordering as non-constant;
     the same kernel compiles in a library unit built at opt-level 3
     (variant `z01` of the reproducer's matrix; `-C incremental` matters only
     for an ordering forwarded through a function parameter, which this
     kernel does not do). A binary crate is never a build-dependency, which is
     why the kernel compiled in `reduce`. Moving `dot_atomic_*` into `oxnum`
     needs either `[profile.release.build-override] opt-level = 3` or the
     ordering written `const { AtomicOrdering::Relaxed }`; with the kernel in
     `oxnum::kernels`, `cd reduce && cargo oxide build` was run once each way
     at the pin, both builds finished, and neither result was launched. It was
     not done, and the kernel stays in `reduce`.
   - **Two PTX modules.** `cargo oxide pipeline` writes the library's concrete
     kernels to `oxnum.ptx`, not `<rung>.ptx`; `snapshot` copies it to
     `oxide.lib.*` for rungs that launch them (reduce, cg), and
     `common::harness` reads ptxas statistics from every embedded bundle a
     rung names a marker for.
   - **Check.** The backward-error rule of §6 (deviation recorded there) and
     the f64-only slope requirement (also §6). The solver considers stopping
     when its recursive residual meets the rule, then recomputes b − A x on
     the device in `T`: `Converged` if that meets it too, `Stagnated` if not.
     It also stops `Stagnated` after 50 iterations without a decrease of ‖r‖₂,
     and errors on p·Ap ≤ 0, NaN, or a non-finite norm. The rung runs the
     solver at half the checked tolerance, because the solver's residual is
     computed in `T` and the check's in f64.
   - **Right-hand sides.** f = 2π²·u* converges in one iteration (§5.3), so
     f ≡ 1 was added; iteration counts are in §5.3. On f ≡ 1 the f64 solves
     are `Converged` with counts equal to the sequential host reference's at
     all four N (required within 2); the f32 solves are `Converged` at N = 64
     and `Stagnated` at N = 128, 256, 512 (recomputed f32 residual just above
     half the tolerance). For all 16 solves the backward error recomputed in
     f64 is ≤ 4.91·10⁻¹³ (f64) and ≤ 5.45·10⁻⁷ (f32). The rung requires a
     bitwise-identical second solve, the same iterations and a bitwise-equal
     x from the nvcc-kernel solve, `Stagnated` for a tolerance 10⁻⁶ times
     smaller, and a refusal of a wrong-length right-hand side.
   - **Timing.** `cg_iter` at N = 512, oxide `median_us` / nvcc `median_us`,
     medians over 100 timed launches of one iteration's 11 kernel launches
     (1 spmv, 3 two-stage dots, 3 axpys, 1 copy): 1.019 (f32, nvcc row noisy)
     and 1.004 (f64) checked; 1.083 (f32, both rows noisy) and 1.345 (f64)
     under `--unchecked-indexing`. Below N = 512 the rows are launch-overhead
     limited (README).
   The matrix-free `laplace5` CG variant is deferred to milestone 5.
5. **heat.** Done 2026-12-25. `laplace5`, RK4 on the host, the heat
   convergence study, spmv-vs-stencil cross-check. As built:
   - **Stencil.** `laplace5` and `laplace5_unchecked` in `oxnum::kernels`
     with `out: DisjointSlice<T, Runtime2DIndex>` (§5.2); the gate fixed beforehand
     for that type, "builds, loads and runs in a generic library kernel in
     both indexing modes, else fall back to a 1-D slice", passed, so there is
     no fallback and no error text to record. All three kernels (cuda-oxide
     checked, cuda-oxide unchecked, nvcc) return the bits of the host
     expression on every row (§6.2).
   - **Matrix-free CG.** `oxnum::host::StencilBackend` is a `CgBackend` whose
     operator is `laplace5`; the cg rung runs `cg_with` on it, and on the
     nvcc stencil through `common::nvcc_backend`, next to every CSR solve.
     For all 16 solves (2 right-hand sides × N ∈ {64, 128, 256, 512} × 2
     precisions), in both indexing modes: the stop reason and the iteration
     count equal those of the CSR solve (f ≡ 1: 128, 249, 468, 899
     `Converged` in f64; 78 `Converged`, then 147, 272, 491 `Stagnated` in
     f32; f = 2π²·u\*: 1 iteration) and, in f64, those of the sequential host
     reference; the backward error of §6, recomputed in f64 against the CSR
     matrix, is at most 4.91·10⁻¹³ (f64) and 5.47·10⁻⁷ (f32); a second solve
     returns the same bits; the nvcc matrix-free solve takes the same
     iterations and returns an x bitwise equal to cuda-oxide's. Required:
     stop reason not `MaxIter`, the backward error at tol, the identical
     second solve, the nvcc equality (since it was measured in every case),
     and in f64 an iteration count within 2 of the host reference. Equality
     with the CSR solve's count is printed, not required: the two operators
     round differently (§6.2), and the solutions are not bitwise equal.
     The cg codegen snapshot was regenerated for the two new entries; no
     per-entry count of an existing kernel changed.
   - **RK4.** `oxnum::rk4`: `Rk4Coeffs` (the four coefficients −Δt, −Δt/2,
     −Δt/3, −Δt/6, each computed in f64 and rounded to `T` once), `Rk4Work`,
     `rk4_step` over any `CgBackend` (§5.2). Stability is the caller's
     business: the step is stable only while Δt·λ_max(A) ≤ x\* (§5.3).
   - **Study.** §5.3 (correction) and §6.1: checks H1 to H7 and H4b, all
     passing in both indexing modes with identical printed figures.
   - **Shared code.** The nvcc `CgBackend` moved from the cg rung to
     `common::nvcc_backend` and gained the stencil operator;
     `common::bounds::{loglog_slope, grid_errors}` likewise; the cg rung's
     printed figures are unchanged by the move.
   - **Timing.** Rows `laplace5`, `laplace5_unchecked`, `copy`, `rk4_step`,
     `copy_rk4` per size and precision (§7.4). Three process invocations per
     indexing mode on the default sweep, 2026-12-25, each kept only if the
     host's 1-minute load average was below 8 (8 cores, 16 threads; the
     machine was shared with other CPU jobs) immediately before and
     after it, a rule fixed before the kept invocations were run; seven
     earlier invocations were discarded. At N = 512, checked, the ratio
     cuda-oxide `median_us` / nvcc `median_us` (medians over 100 timed
     launches) in the three invocations: `laplace5` 1.217, 1.111, 1.155 (f32)
     and 1.026, 1.058, 1.025 (f64); `laplace5_unchecked` 0.988, 1.053, 0.958
     and 0.968, 0.939, 1.002; `rk4_step` 1.562, 0.960, 0.973 and 1.073,
     0.978, 1.009. Every row of every pair is flagged `noisy`, in all three:
     the default sweep is launch-limited (4.5 to 10 µs per stencil launch and
     83 to 108 µs per 15-launch step at every N), so these carry no claim.
     Outside the committed sweep, at N = 4095 (three invocations, same rule,
     not committed), on rows with no flag in any invocation: `laplace5` f64
     0.996, 1.003, 1.006; `laplace5_unchecked` f64 0.998, 0.995, 0.993;
     `rk4_step` 1.000, 1.002, 1.002 (f32) and 0.999, 0.999, 1.000 (f64). The
     README has the medians.
   - **§8 triggers.** None by the rule: no ratio outside [0.9, 1.1] on rows
     unflagged in all three invocations; spill bytes are 0 on both sides;
     no local loads or stores on either side. Registers per thread: 26
     (f32) and 30 (f64) for cuda-oxide `laplace5`, 19 and 22 for
     `laplace5_unchecked`, 16 and 20 for nvcc. An observation below the
     rule's bar, for milestone 6: at N = 2048 in f32, with every row flagged,
     the checked stencil's ratio was 1.356, 2.992, 1.242 and the unchecked
     variant's 1.125, 1.141, 1.156; the checked entry has 12 conditional and
     15 unconditional branches where nvcc's has 5 and 0 (bucket "extra
     branches", §8.3). The observation is confounded with timing order:
     every pair is timed cuda-oxide first, and the `copy` pair at N = 2048 in
     f32 read 1.060, 1.064, 1.086 in the same three invocations, every row
     flagged (the CSVs of these invocations are not committed). An order-swapped or interleaved control is the first step of
     the milestone 6 reduction.
   - **Harness.** `SUCCESS: <rung> <n> configurations` prints the declared
     `CONFIGS_PER_SIZE` times the number of sizes and precisions; it is not
     derived from the rows written, so it cannot detect a rung that declares
     more configurations than it measures. Left as is; the heat row counts
     were checked from the `wrote N rows` line and the CSVs (80 rows per
     mode).
6. **First codegen report.** Whatever §8 has turned up by then, reduced and
   posted.

The first upstream PR is independent of this ladder and already verified: add
`libnvjitlink.include` to the `cuda-symlinked` bundle in cuda-oxide's
`flake.nix`, which makes `device_ffi_test` and `small_type_ffi_test` pass under
`nix develop` (measured 2026-09-08 on the hardware baseline above).

## 10. Testing the suite itself

- `common` has unit tests for `bounds` (γ_n against hand-computed values;
  per-row bound on a 3×3 case), `laplacian` (A_h·1 on the interior equals the
  known boundary-corrected vector; CSR and dense agree bitwise on a random
  vector in f64), and `refs` (each reference against a two-line naive
  implementation). Since milestone 5 also `heat_ref`: the step rule, x\* and
  the cubic, the amplification factor from rounded coefficients, and the
  host emulation of the RK4 run against the closed form, the spatial and
  temporal orders and the stability pair (the figures of §6.1 at N ≤ 128
  were fixed there before any device code existed); and `oxnum` has unit
  tests for the launch geometry and length checks of the stencil and of
  `rk4_step`.
- Each rung binary is its own integration test: bound violations are exit
  code 1 with `FAIL:`; the smoketest contract is the `SUCCESS` line.
- Two `just` recipes (**R6, final review**): `check-host` runs
  `cargo fmt --all -- --check`, `cargo clippy -p oxnum-real -p oxnum -p common
  -p saxpy -p reduce -p gemv -p spmv -p cg -p heat --all-targets -- -D warnings`
  (every rung crate, not just `common`), and
  `cargo test -p oxnum-real -p oxnum -p common` — no GPU required. `check` runs
  `check-host` and then a GPU smoke step: for each rung, `cargo oxide run --
  --sizes <smallest> --precision f32` and the same with
  `--unchecked-indexing`, each required to exit 0 with a final stdout line
  starting `SUCCESS:`. The smoke sizes are never the rung's spec default
  sweep, so by the `--out` default rule (§7.6) these runs land under
  `target/` and never touch committed `results/` data. The heat rung alone
  runs its smoke with `--precision both`: its temporal-order gates (H3, H6)
  are f64-only and would otherwise not execute in `check`. H4 still needs
  the default sweep and is not part of it.

## Sources

[1] R. J. LeVeque, *Finite Difference Methods for Ordinary and Partial
    Differential Equations*, SIAM, 2007. §2.4 (O(h²) error for the 3-point
    and 5-point Laplacian), §3.3 (eigenvalues of the 2-D discrete Laplacian),
    §9.2 (method of lines and the stiffness of −A_h).
[2] E. Hairer and G. Wanner, *Solving Ordinary Differential Equations II*,
    2nd ed., Springer, 1996. §IV.2, stability regions of explicit Runge–Kutta
    methods; the real-axis interval for classical RK4 is (−2.7853, 0]
    (tabulated there; not re-derived in this spec). Note (2026-12-25): the
    book was not reopened for milestone 5, so the section number is carried
    from the first version of this spec and is unverified. The endpoint was
    obtained independently here as the real root of x³ + 4x² + 12x + 24
    (§5.3 correction): x\* = 2.785293563405282, checked numerically in
    `common::heat_ref::tests`; it agrees with the cited 2.7853.
[3] N. J. Higham, *Accuracy and Stability of Numerical Algorithms*, 2nd ed.,
    SIAM, 2002. §3.1 (γ_n), §3.5 (inner products and matrix–vector products),
    §4.2 (pairwise summation error bound of order γ_{⌈log₂ n⌉}), Theorem 7.1
    (Rigal and Gaches: the normwise backward error of an approximate solution
    of a linear system is ‖r‖ / (‖E‖‖y‖ + ‖f‖)).
[4] cuda-oxide `26754ae5`: `crates/cargo-oxide/src/backend.rs` (backend
    follows the dependency rev), `crates/cuda-device/src/cooperative_groups.rs`
    (`ReduceOp` and `WarpShuffle` impls: u32, i32, f32 only),
    `crates/cuda-device/src/warp.rs` (`shuffle_xor_f64`),
    `scripts/smoketest.sh` (SUCCESS-marker contract).
[5] RTX 5080 (GB203): 256-bit bus, 30 Gbps GDDR7 → 256/8 × 30 = 960 GB/s
    theoretical peak DRAM bandwidth; 64 MB (65,536 KB) shared L2. NVIDIA's own
    product page does not publish the bandwidth figure directly (only bus
    width and memory type/size); the 960 GB/s and 64 MB figures are
    corroborated by NVIDIA GeForce RTX 5080, techpowerup.com/gpu-specs, and
    Tom's Hardware (2025-10-01), "Nvidia RTX 5080 allegedly adopts faster
    30 Gbps GDDR7 modules, delivering 960 GB/s of bandwidth" (title notes
    "allegedly" from its original pre-launch report; the 30 Gbps / 960 GB/s
    figure matches the as-shipped retail card per the TechPowerUp database
    entry above).
