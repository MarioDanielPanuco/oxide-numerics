# oxide-numerics

A differential test suite, with numerical verification, for
[cuda-oxide](https://github.com/NVIDIA/cuda-rust/tree/main/cuda-oxide), the Rust-to-PTX
compiler in the `NVIDIA/cuda-rust` repository (formerly `NVlabs/cuda-oxide`, an address
GitHub now redirects). It is a test suite, not a numerical library. Each rung writes
one kernel three ways: a sequential f64 CPU reference, the cuda-oxide kernel, and a
construct-for-construct CUDA C++ twin compiled by nvcc. Both GPU results are checked
against a derived rounding-error bound (the single kernels: saxpy, the dots, gemv, spmv,
`laplace5`) or against a stated tolerance (cg: a backward-error threshold; RK4: a closed
form of the scheme, with gates that are in part empirical and are named as such), and on
most rungs against a host emulation of the device's order of operations, bit for bit.
Both kernels are then timed the same way and both compilers' PTX and SASS are
snapshotted. The kernels under test are in the `oxnum` crate ("Library", below), except
the atomic dot, which is in the reduce rung.

## What is checked, and what came out

Correctness at the current pin, cuda-oxide `6450374d9b`, on one machine (RTX 5080,
driver 621.01, nvcc 13.2.51). u_T is the unit roundoff of the device precision (2⁻²⁴ or
2⁻⁵³), γ_n(u) = n·u/(1 − n·u). Unless a row says otherwise its population is both
compilers, f32 and f64, and every size of the rung's default sweep; the section named in
the last column has the definitions and the remaining figures.

| rung | kernel and default sweep | what is checked | result | where |
|---|---|---|---|---|
| saxpy | y ← αx + y, n ∈ {2²⁰, 2²², 2²⁴} | each element against the f64 reference rounded to the device precision, within 4u_T·(\|αx_i\| + \|y_i\|)·(1 + 4u_T) | holds for every element (the rung writes its CSV only after this check; no measured maximum is recorded in the repository) | spec §6 |
| reduce | dot product, n ∈ {2²⁰, 2²², 2²⁴}: a two-stage fixed-order dot and an atomic-accumulator dot | the scalar against the f64 reference within (γ_D(u_T) + γ_m(u₆₄))·Σ\|x_i y_i\|, D the longest chain of roundings on the device, the second term the reference's own rounding with m ≤ ⌈log₂ n⌉ + 1 (`common::bounds::dot_allowed`); fixed-order dot: two runs bitwise equal, and equal to a host emulation of the device summation order (required of cuda-oxide) | bound and bitwise equalities hold. The atomic dot is not reproducible, by design: over 10 runs r_0, …, r_9 of one configuration, max_i \|r_i − r_0\|/Σ\|x_i y_i\| is at most 7.99·10⁻⁹ (f32) and 7.81·10⁻¹⁸ (f64), the largest of the 12 committed `dot_spread` values of each precision (2 compilers × 3 sizes × 2 indexing modes) | reduce spec §6 |
| gemv | dense y = Ax, one warp per row, random n × n, n ∈ {1024, 2048, 4096} | each row k against the f64 reference within (γ_n(u_T) + γ_n(u₆₄))·Σ_j \|a_kj x_j\|; bitwise equality with a host emulation of the device summation order | bound holds on every row; cuda-oxide's and nvcc's results both equal the emulation bit for bit | "Current results" |
| spmv | CSR y = Ax, one warp per row, A the N² × N² five-point Laplacian, N ∈ {64, 128, 256, 512} | the same per-row bound with n replaced by the number of entries of the row, at most 5; the same bitwise equality, for the checked and the `get_unchecked` kernel | bound holds on every row; cuda-oxide's and nvcc's results both equal the emulation bit for bit | "Current results" |
| cg | unpreconditioned conjugate gradients on A_h u = f, 2 right-hand sides × 4 sizes × 2 precisions = 16 solves, with the stored matrix and matrix-free | normwise backward error ‖f − A_h x‖₂ / (8/h²·‖x‖₂ + ‖f‖₂), residual recomputed in f64 on the host, against 10⁻¹² (f64) and 10⁻⁶ (f32); iteration count against a sequential f64 CG on the host (f64, within 2); nvcc solve against cuda-oxide's | largest backward error over the 16 solves 4.91·10⁻¹³ (f64) and 5.45·10⁻⁷ (f32) with the stored matrix, 4.91·10⁻¹³ and 5.47·10⁻⁷ matrix-free; f64 iteration counts for f ≡ 1 (128, 249, 468, 899) equal to the host reference; nvcc iteration counts equal and x bitwise equal to cuda-oxide's, 16 of 16 | "cg" |
| heat | five-point stencil `laplace5`, then u_t = Δu by classical RK4 to T = 0.1 (1409 to 87 723 steps), N ∈ {64, 128, 256, 512} | stencil: bitwise equality with a host emulation, and the per-row bound; time integration: bitwise equality of the state with a host emulation of the 15 launches per step, an exact solution of the scheme, order in space and in time, norm decay, the stability limit from both sides | stencil bitwise equal to the emulation for cuda-oxide (checked and unchecked loads) and nvcc; RK4 state bitwise equal to the emulation wherever it is compared ("What is bitwise") and nvcc's final state bitwise equal to cuda-oxide's, 8 of 8 runs; f64 slope of ln ‖u^M − u(T)‖ against ln h over the four grids 2.0001 (h·‖·‖₂) and 1.9998 (max norm), u⁰ = φ¹¹; f64 least-squares slope of ln ‖u^M − u_h(T)‖ against ln Δt, u_h the semi-discrete solution, u⁰ = φ¹¹ + φ²¹, N = 16, steps ∈ {89, 178, 356, 712}: 4.0186 (h·‖·‖₂) and 4.0177 (max norm) | "heat" |

Where the figures come from: except for `dot_spread`, which is a column of the committed
CSVs, no correctness figure of this table is in a committed data file. The CSVs under
`results/rows/6450374d9b/` hold timing rows; the figures above are transcribed from the
standard output of the runs that wrote those rows, and that output is not committed. A
rung writes its CSV only if every check of the run returned without error
(`common::harness::run`), so the existence of a row file is the committed evidence that
the checks of that run passed. The rows are dated 2026-12-10 (saxpy, reduce), 2026-12-11
(gemv, spmv), 2026-12-24 (cg) and 2026-12-25 (heat). The kernels moved into `oxnum` on
2026-12-24, so for saxpy, reduce, gemv and spmv the full default sweep was last run on
the code before that move; on the current tree the only run of those four rungs that this repository
provides for is the `just check` smoke, which is one size per rung (n = 2²⁰, 2²⁰, 1024 and N = 64) in f32,
checked and unchecked. A rerun of the four default sweeps on the current tree has not
been made.

No timing figure is promoted here. The committed timing rows carry a `noisy` flag (set
when the interquartile range of the 100 timed launches exceeds 5 % of their median), all
160 heat rows have it set, and "Current results" gives every ratio with its flags.

### Findings about the compiler

Each of these is documented further down or in the spec, with the evidence it rests on.

- **No wrong result found** (one machine, one pin, the default sweeps). On the kernels
  that are compared bitwise (the two-stage dot, gemv, spmv, `laplace5`, the RK4 step)
  the cuda-oxide result equals a host emulation of the device's order of operations bit
  for bit; for the RK4 step that comparison covers the runs listed under "What is
  bitwise", not every run. On gemv, spmv, `laplace5`, CG and RK4 nvcc's result is
  bitwise the same as well ("Current results", "cg", "heat"). saxpy, whose order is
  also fixed, is not compared bitwise: it is checked only against its 4u_T bound, and
  the atomic dot only against the dot bound; both are inside them.
- **A global `f32` atomic add is lowered to a compare-and-swap loop.** nvcc emits one
  `atom.global.add.f32`; cuda-oxide emits a load, an `add.f32` and an
  `atom.relaxed.gpu.global.cas.b32` retry loop, where for `f64` it emits a native
  `atom.relaxed.gpu.global.add.f64` (`results/codegen/reduce/6450374d9b/`). Upstream
  documents this as intended, because the native instruction flushes subnormals to zero.
  The one large timing difference the suite has seen is on this kernel ("Current
  results"): in the six committed f32 `dot_atomic` pairs (3 sizes × 2 indexing modes)
  the ratio of cuda-oxide's `median_us` to nvcc's is between 8.01 and 41.6, but the nvcc
  row is flagged `noisy` in all six, so by spec §7.3 no ratio is claimed, only the
  direction.
- **An atomic ordering is rejected as non-constant at opt-level 0.** Device codegen
  stops with "atomic ordering must be a compile-time constant" on
  `fetch_add(s, AtomicOrdering::Relaxed)` when the unit holding the kernel is compiled at
  opt-level 0, which happens to a kernel library that is also reached as a
  build-dependency ("Library"; spec §9, milestone 4).
- **Contraction differs, the result does not.** In `laplace5` cuda-oxide's PTX contracts
  4·u_k − u_{k−1} into an fma where nvcc's has a multiply and a subtract; the expression
  has one IEEE-754 value either way and both results are bitwise equal ("heat").
- **Bounds checks are visible in the entry, and eliding them does not reach nvcc's
  counts.** Per-entry opcode counts for `laplace5`: 12 conditional and 15 unconditional
  branches and 39 integer operations from cuda-oxide with checked indexing, 8, 8 and 33
  with the five loads unchecked, against 5, 0 and 22 from nvcc
  (`results/codegen/heat/6450374d9b/counts.txt`). What that costs is not established:
  the rows that would show it are flagged `noisy` ("heat", "Outside the committed
  sweep").

Design: `docs/superpowers/specs/2026-09-08-oxide-numerics-design.md` (suite) and
`docs/superpowers/specs/2026-11-20-rung-2-reduce-design.md` (reduce rung).

## Requirements

- An NVIDIA GPU with a working driver. Codegen snapshots are pinned to `sm_120a`
  (`common::ARCH`); the committed rows were measured on an RTX 5080.
- Nix with flakes. `nix develop` provides the Rust toolchain, CUDA 13.2 (`nvcc`,
  `ptxas`, `cuobjdump`), LLVM and `just`, all following the pinned cuda-oxide rev.
- x86_64-linux or aarch64-linux. Only x86_64 NixOS on WSL2 has been run.

The cuda-oxide rev is pinned in `Cargo.toml` and `flake.lock`, currently `6450374d9`
(`main` of that day, 2026-12-10). Both files name the repository by its former address,
`NVlabs/cuda-oxide`, which GitHub redirects to `NVIDIA/cuda-rust`; the commit is the
same one under either name. The first `cargo oxide` invocation builds the
codegen backend for that rev, which takes several minutes.

## Run

```bash
nix develop
just check-host                 # fmt, clippy, host unit tests -- no GPU required
just check                      # check-host, plus a GPU smoke run per rung (checked + unchecked)
just run saxpy                  # correctness + timing; default sweep writes results/rows/<rev>/saxpy-checked.csv
just run-unchecked saxpy        # same with device bounds checks elided
just snapshot saxpy             # results/codegen/saxpy/<rev>/ (PTX pinned to sm_120a)
just snapshot-unchecked saxpy   # results/codegen/saxpy/<rev>-unchecked/
```

Without a GPU, `nix develop .#host -c just check-host` runs the same `check-host` in a
smaller shell: the toolchain of `rust-toolchain.toml` with clippy and rustfmt only,
clang, `just`, and from the CUDA toolkit `nvcc` (every rung's build script compiles its
`.cu` to PTX, also under clippy) and the headers `cuda-bindings` runs bindgen over. It
has no `cargo-oxide` and cannot build or run a rung. `.github/workflows/host.yml` runs
exactly that command on a GitHub-hosted runner.

Every rung binary also takes `--out <path>` to write its CSV somewhere other than the
default. The default is the committed `results/rows/<rev[..10]>/<rung>-<mode>.csv` only
when run with the exact spec default sweep at `--precision both`; any other `--sizes` or
`--precision` (including the smoke runs `just check` makes) default instead under
`target/oxnum/<rung>-<mode>.csv`, so an ad hoc or smoke run never touches committed data.
The path written is always printed on the last-but-one line.

## What a number means

Every CSV row names the cuda-oxide rev, nvcc version, driver, and GPU it was
measured on. `median_us` is the median of 100 event-timed launches after 10
warm-ups; `noisy` is set when the interquartile range exceeds 5 % of the
median. `gbps` is compulsory bytes moved over median time; `copy_peak_gbps` is
the *higher* of the two compilers' copy bandwidths — i.e. the *smaller* of
their two medians, never the larger — on a device-to-device copy launched over
the same byte count as the rung it accompanies, measured in the same run.
Ratios between the two compilers on one machine are the claim this suite
makes. Absolute figures measured on WSL2 are not comparable to a native-Linux
box and are not presented as such.

Samples are drained-stream: each of the 100 timed launches is bracketed by a pair of
CUDA events on the same stream, so a sample includes host enqueue latency, not only
device execution time. At the RTX 5080's ≈960 GB/s DRAM bandwidth, a launch that moves a few tens of
MB takes about as long as the ≈5 µs host enqueue itself, so the small sizes do not
amortize that latency below the noise floor and their rows are expected to come back
flagged `noisy` and excluded from ratio claims. Which sizes are also L2-resident
depends on the precision, because the L2 is 64 MB: saxpy moves 3·n·sizeof(T) bytes
and its copy reference 2·⌈3n/2⌉·sizeof(T). At n = 2²⁰ that is 12 MiB (f32) or
24 MiB (f64); at n = 2²² it is 48 MiB for f32 but 96 MiB for f64, which does not
fit. So f32 at n ≤ 2²² and f64 at n = 2²⁰ report L2-served bandwidth; f64 at 2²²
is DRAM-bound but still launch-latency-limited. Only n = 2²⁴ (192 / 384 MiB) is
both DRAM-bound and launch-overhead-amortized, and it is the only size this suite
treats as a clean bandwidth measurement (spec §5.4).

Opcode counts in `results/codegen/<rung>/<rev>[-unchecked]/counts.txt` are reported twice:
once per `.visible .entry` (one oxide kernel paired against its nvcc counterpart by stem
and precision) and once as module-wide totals across every entry in the PTX file.

## Current results

Rows and snapshots are kept per cuda-oxide rev; the current pin is
`results/rows/6450374d9b/` and `results/codegen/<rung>/6450374d9b[-unchecked]/`,
measured 2026-12-10 and 2026-12-11 (RTX 5080, driver 621.01, nvcc 13.2.51, WSL2); the cg rows and
every codegen snapshot at this pin were produced 2026-12-24 on the same machine, after
the kernels moved into `oxnum`; the saxpy, reduce, gemv and spmv timing rows predate that
move (their per-entry opcode counts did not change with it). The heat rows and the
heat snapshots were produced 2026-12-25 on the same machine. The cg snapshot was
regenerated that day, because the cg rung now also launches `laplace5` (two new
entries; no per-entry count of an existing kernel changed); the cg timing rows were not
re-measured. Directories for
`26754ae52c` and `8046b9e9d6` are earlier pins, kept for comparison.

Ratio of medians, oxide `median_us` / nvcc `median_us`, one row pair each, at
the largest size of each rung's committed sweep (n = 2²⁴ for saxpy and reduce), checked indexing. Each median is over the 100 timed launches described
above. A ratio is marked † when either row of the pair is flagged `noisy`.

| rung | variant | f32 | f64 |
|---|---|---|---|
| saxpy | saxpy | 1.002 | 1.003 |
| saxpy | copy | 1.005 † | 1.002 |
| reduce | dot | 1.013 † | 1.000 |
| reduce | dot_unchecked | 1.013 † | 0.995 |
| reduce | dot_atomic | 23.9 † | 0.995 † |
| reduce | copy | 1.010 | 0.997 |
| spmv (N = 512) | spmv | 1.038 | 0.998 † |
| spmv (N = 512) | spmv_unchecked | 1.137 † | 1.434 † |
| spmv (N = 512) | copy | 1.082 † | 0.989 † |
| gemv (n = 4096) | gemv | 2.906 † | 1.172 † |
| gemv (n = 4096) | copy | 1.073 † | 1.001 † |
| cg (N = 512) | cg_iter | 1.019 † | 1.004 |
| cg (N = 512) | copy | 1.009 † | 1.087 † |
| heat (N = 512) | laplace5 | 1.155 † | 1.025 † |
| heat (N = 512) | laplace5_unchecked | 0.958 † | 1.002 † |
| heat (N = 512) | rk4_step | 0.973 † | 1.009 † |
| heat (N = 512) | copy | 1.007 † | 1.069 † |
| heat (N = 512) | copy_rk4 | 1.087 † | 0.992 † |

Every heat ratio in the table is †: at N = 512 those rows measure launch latency. The
heat section below gives the three invocations behind each of them and the same rows at
N = 4095, where they are not launch-limited.

The f32 `dot_atomic` gap (3696 µs against 155 µs) is the one large difference the
suite has found. It is present at both `8046b9e9d6` and `6450374d9b`, in checked and
unchecked builds, and at every size in the sweep; f64 `dot_atomic` does not show it.
The two compilers lower the add differently: nvcc emits one native
`atom.global.add.f32`, while cuda-oxide emits a load, an `add.f32` and an
`atom.relaxed.gpu.global.cas.b32` retry loop (`results/codegen/reduce/6450374d9b/`,
`nvcc.norm.ptx` and `oxide.norm.ptx`, entry `dot_atomic_f32`). cuda-oxide documents
this lowering as intended for global `f32` adds, because the native instruction
flushes subnormals to zero (`cuda-device/src/atomic.rs`, `DeviceAtomicF32`). That
the retry loop accounts for the whole gap has not been measured in isolation.

For spmv a size is the grid dimension N: the matrix is the N² × N² five-point
Laplacian (262 144 rows, 1 308 672 nonzeros at N = 512), one warp per row. For gemv
a size is n for a random n × n dense matrix, one warp per row. Both pass the per-row
bound of spec §6 for both compilers at every size, and the cuda-oxide results equal
a host emulation of the device summation order bit for bit (so do nvcc's).

Two differences show up in these rungs, both in the inner loop's bounds checks:

- **spmv is slower without bounds checks.** With checks the cuda-oxide kernel is at
  parity with nvcc (f64, N = 512: 132.4 µs † against 132.7 µs †). The
  `get_unchecked` variant takes 190.3 µs † in the same run, and under
  `--unchecked-indexing` both variants take ≈ 191 µs against nvcc's ≈ 132 µs (ratios
  1.451 † and 1.444 †; f32: 1.155 and 1.157, neither row noisy). The SASS for the
  unchecked kernel shows ptxas unrolling the entry loop by four with a predicated
  remainder, which the checked loop (a trap on every index) does not get; with at
  most five entries per row a lane runs the loop at most once, so the unrolled form
  would be pure overhead. That this is the cause has not been tested.
- **gemv is slower with bounds checks.** Checked, the ratio at n = 4096 is 2.906 †
  (f32) and 1.172 † (f64); under `--unchecked-indexing` it is 1.093 † and 1.010 †.
  The f32 n = 4096 matrix is 64 MiB, the size of the L2, and that configuration is
  unstable between runs: nvcc's own median moved from 32.6 µs † to 22.6 µs † between
  the checked and unchecked runs of the same kernel, so the 2.906 figure is not a
  clean measurement.

### cg

The cg rung solves A_h u = f for the N² × N² five-point Laplacian with unpreconditioned
conjugate gradients from x₀ = 0 (`oxnum::host::cg_with`), for two right-hand sides at
each N ∈ {64, 128, 256, 512}. The solver considers stopping when its recursively
updated residual satisfies ‖r‖₂ ≤ τ·(8/h²·‖x‖₂ + ‖f‖₂), then recomputes f − A_h x on
the device and reports `Converged` if that meets the same bound and `Stagnated` if it
does not. The rung runs it at τ = tol/2 and checks the result at tol, tol = 10⁻⁶ (f32)
or 10⁻¹² (f64). Every figure below is from the checked-indexing run; the unchecked
run printed the same stop reasons, iteration counts, errors and slopes digit for digit.

- **f = 2π²·u\*, u\* = sin(πx) sin(πy) (spec §5.3).** u\* sampled on the grid is an
  eigenvector of A_h, so CG stops after 1 iteration at every N and precision. This
  right-hand side checks the discretization: in f64 the error ‖u_h − u\*‖ falls from
  9.73·10⁻⁵ to 1.56·10⁻⁶ in the norm h·‖·‖₂ and from 1.95·10⁻⁴ to 3.13·10⁻⁶ in the
  max norm between N = 64 and N = 512, and the least-squares slope of ln(error)
  against ln(h) over the four grids is 2.0001 and 1.9998. In f32 the same errors at
  N = 512 are 4.44·10⁻⁷ and 9.54·10⁻⁷, and the slopes (2.57, 2.54) are reported
  without a requirement, because at N = 512 the f32 rounding error of the solve is of
  the size of the discretization error.
- **f ≡ 1.** This is the right-hand side that exercises the direction update.
  Iterations at N = 64, 128, 256, 512: 128, 249, 468, 899 in f64, all `Converged`,
  and equal at every N to a sequential f64 CG on the host (`common::cg_ref`, plain
  operations, same rule; the rung requires agreement within 2). In f32: 78
  (`Converged`), then 147, 272, 491, each `Stagnated`: the residual recomputed in f32
  is just above tol/2 there, which is what f32 reaches, and the check at tol passes.
  With τ set to 10⁻⁶·tol, below what either precision reaches, the solver reports
  `Stagnated` at every N in both precisions; the rung requires that.

For all 16 solves (2 right-hand sides × 4 sizes × 2 precisions) the normwise backward
error ‖f − A_h x‖₂ / (8/h²·‖x‖₂ + ‖f‖₂), with the residual recomputed in f64 on the
host from the returned x, is at most 4.91·10⁻¹³ in f64 and 5.45·10⁻⁷ in f32. The rung
also requires that a second solve on the same binary take the same number of
iterations and return the same bits, and that the same host loop driven through the
nvcc kernels take the same number of iterations and return an x bitwise equal to
cuda-oxide's; both held for all 16.

The check is the backward error and not the relative residual ‖f − A_h x‖₂/‖f‖₂ that
the spec first asked for, because the latter is not reachable at the larger sizes: in
f64 with f = 2π²·u\* it is 1.7·10⁻¹³ and 5.3·10⁻¹³ at N = 64 and 128 but 1.9·10⁻¹² and
9.1·10⁻¹² at N = 256 and 512, against a tolerance of 10⁻¹² (at N = 512 its minimum
over 2048 iterates of the host reference is 6.2·10⁻¹²); in f32 it is between
3.1·10⁻⁵ and 2.1·10⁻³, against 10⁻⁶ (spec §6).

**Matrix-free.** Since milestone 5 the rung also runs every solve with the stencil
`laplace5` as the operator in place of the stored matrix (`oxnum::host::StencilBackend`,
same `cg_with` loop, same tolerances), on cuda-oxide and on the nvcc twins. For all 16
solves, in checked and in unchecked indexing, the matrix-free solve stops for the same
reason after the same number of iterations as the CSR solve: with f ≡ 1, 128, 249, 468,
899 (`Converged`) in f64, equal to the host reference as well, and 78 (`Converged`),
147, 272, 491 (`Stagnated`) in f32; with f = 2π²·u\*, 1 iteration. Its backward error,
as defined above and recomputed in f64 against the CSR matrix, is at most 4.91·10⁻¹³
(f64) and 5.47·10⁻⁷ (f32). The rung requires the backward error at tol, a stop reason
other than the iteration limit, a bitwise-identical second solve, an iteration count
within 2 of the host reference in f64, and that the nvcc matrix-free solve take the same
iterations and return an x bitwise equal to cuda-oxide's; all held. That the count
equals the CSR solve's is printed and not required: the two operators round differently
(see heat, below), and the two solutions are not bitwise equal.

`cg_iter` times one iteration's launches with no host read-back: one spmv, three
two-stage dots, three axpys and one copy, which is 11 kernel launches. Its byte count
is the spmv's (as in the spmv rung) plus 4·m elements for the dots (p·Ap reads two
vectors, r·r and x·x one each), 3·3·m for the axpys and 2·m for the copy, m = N²; the
second dot stage is not counted. The static columns of a `cg_iter` row (registers,
spills, shared memory) are those of its spmv entry.

These rows mostly measure launch overhead. The median is 67–78 µs at N = 64, 128 and
256, a 16-fold range of problem size, with at least one row of every pair flagged
`noisy`; only N = 512 rises above that (≈ 90 µs f32, ≈ 170 µs f64), and its whole
working set (≈ 27 MiB in f64) is L2-resident. So the checked-indexing ratios at
N = 512 (1.019 †, 1.004) say that 11 launches cost the same from either compiler and
bound kernel differences only loosely. Under `--unchecked-indexing` cuda-oxide's
iteration is slower: 227.4 µs against 169.1 µs in f64 (ratio 1.345, neither row
noisy; two earlier runs of the previous build gave 226.7/168.1 and 226.2/167.9) and
97.4 µs † against 89.9 µs † in f32 (1.083 †). The spmv rung shows the same direction
for its kernel alone; how much of the cg difference is the spmv has not been measured.

### heat

The heat rung checks the matrix-free stencil `laplace5` as a kernel and then integrates
the heat equation with it. Every figure in this section was measured on 2026-12-25 by
one invocation of the rung on its default sweep N ∈ {64, 128, 256, 512} per indexing
mode, unless it says otherwise; the checked and the unchecked invocation printed the
same digits for every figure that is not a timing. Errors are computed on the host in
f64 from the state read back; ‖v‖_h = h·‖v‖₂ over the N² grid values, ‖v‖_∞ is their
largest magnitude, u_T is the unit roundoff of the precision (2⁻²⁴ or 2⁻⁵³).

**The stencil.** `laplace5` computes A_h u, the negative discrete Laplacian of the cg
section, with one thread per grid point in a 2-D launch of 32 × 8 blocks:
out_k = (N+1)²·((((4·u_k − u_{k−1}) − u_{k+1}) − u_{k−N}) − u_{k+N}), a neighbour outside
the grid counting as zero. It is checked on two inputs, φ¹¹ + φ²¹ (below) and
N² values in [−1, 1) from a linear congruential generator, at each size given to
`--sizes` (the default sizes, and N = 2046 and 4095 in one separate invocation), and on
the random input only at N ∈ {1, 2, 33, 100}, which every invocation runs:

- cuda-oxide `laplace5`, cuda-oxide `laplace5_unchecked` (the five loads of u
  unchecked) and nvcc `laplace5` each equal a host emulation of that expression bit for
  bit, on every row of every input and size, in both precisions. The rung requires it.
  The expression has one value under IEEE-754 whatever a compiler contracts, because
  4·u_k is exact; cuda-oxide's PTX does contract 4·u_k − u_{k−1} into an fma where nvcc's
  has a multiply and a subtract, and both SASS listings end up with one fused
  multiply-add, three adds and one multiply.
- Against the sequential f64 reference, the largest |out_k − ref_k| / s_k over the
  default sizes, s_k = Σ_j |a_kj u_j|, is 3.26·u_T in f32 and 5.33·u_T in f64 (random
  input, N = 512), inside the per-row bound of spec §6, which is 5·u_T and 10·u_T for a
  five-point row.
- Against `spmv_csr` on the stored A_h, same compiler, the stencil is **not** bitwise
  equal: `spmv_csr` rounds each product a_kj·u_j and then sums, the stencil sums and
  scales once. The largest |difference| / s_k on the random input is 3.27, 3.72, 3.80,
  3.96·u_T (f32) and 3.49, 3.81, 4.35, 4.56·u_T (f64) at N = 64, 128, 256, 512, and 4.79
  and 5.57·u_T at N = 2046, against an allowed 2γ₅(u_T) ≈ 10·u_T; 105 173 (f32) and
  109 306 (f64) of the 262 144 rows agree bit for bit at N = 512. The cross-check is run
  up to N = 2046.

**The problem.** u_t = Δu on the unit square with zero boundary values, as
du_h/dt = −A_h u_h, integrated with classical RK4 to T = 0.1 in
steps(N) = ⌈(N+1)²/3⌉ steps, so Δt = T/steps ≤ 0.3·h²: 1409, 5547, 22 017, 87 723 steps
at the four N. One step (`oxnum::rk4::rk4_step`) is 15 kernel launches on four device
vectors with no host read-back: 4 stencil applications, 7 axpys and 4 copies, which is
37·N²·sizeof(T) compulsory bytes by the conventions of spec §7.4 and 38·N² FLOPs (an fma
counted as two).

There are two initial conditions, both sums of eigenvectors
φ^{pq}_{i,j} = sin(pπx_i) sin(qπy_j) of A_h: u⁰ = φ¹¹, the manufactured solution of the
spec, and u⁰ = φ¹¹ + φ²¹. With a single eigenvector every RK4 stage is a multiple of u⁰,
so the first run cannot tell the stencil from a multiplication by a number (the cg rung
met the same trap as a one-iteration solve). The second is not an eigenvector and not
symmetric under i ↔ j. For both, the scheme has an exact solution, Σ ρ̃_pq^M φ^pq after M
steps, with ρ̃ the RK4 amplification factor of the mode computed in f64 from the
coefficients as rounded to the device precision; the "closed-form deviation" below is
max_k |u^M_k − Σ ρ̃_pq^M φ^pq_k| / max_k |u^M_k|.

**f64.** Error against the PDE solution at T, ‖u^M − u(T)‖, and the closed-form
deviation:

| u⁰ | N | ‖·‖_h | ‖·‖_∞ | closed-form deviation |
|---|---|---|---|---|
| φ¹¹ | 64 | 2.6692·10⁻⁵ | 5.3352·10⁻⁵ | 9.99·10⁻¹⁶ |
| φ¹¹ | 128 | 6.7762·10⁻⁶ | 1.3550·10⁻⁵ | 1.34·10⁻¹³ |
| φ¹¹ | 256 | 1.7072·10⁻⁶ | 3.4143·10⁻⁶ | 9.99·10⁻¹⁶ |
| φ¹¹ | 512 | 4.2847·10⁻⁷ | 8.5693·10⁻⁷ | 2.05·10⁻¹² |
| φ¹¹ + φ²¹ | 64 | 2.9168·10⁻⁵ | 6.6617·10⁻⁵ | 9.94·10⁻¹⁶ |
| φ¹¹ + φ²¹ | 128 | 7.4037·10⁻⁶ | 1.6912·10⁻⁵ | 1.25·10⁻¹³ |
| φ¹¹ + φ²¹ | 256 | 1.8653·10⁻⁶ | 4.2609·10⁻⁶ | 1.39·10⁻¹⁵ |
| φ¹¹ + φ²¹ | 512 | 4.6813·10⁻⁷ | 1.0694·10⁻⁶ | 1.93·10⁻¹² |

The least-squares slope of ln(error) against ln(h) over the four grids is 2.0001
(‖·‖_h) and 1.9998 (‖·‖_∞) for φ¹¹, 2.0001 and 2.0001 for two modes; the rung requires
each to be at least 1.9 when it is run on exactly these four sizes, and does not form
the slope otherwise. The closed-form deviation is required to be at most 10⁻⁹. It
is not monotone in N: the two larger values occur where 3 divides (N+1)², so that
Δt·(N+1)² rounds to 0.30000000000000004 and the accumulator updates of the step land
next to rounding ties that break with one sign; spec §6.1 has the mechanism and what of
it was measured. The error is the spatial error: ‖u^M − u(T)‖_h differs from
‖u_h(T) − u(T)‖_h, u_h the semi-discrete solution, by a relative 3.3·10⁻⁷ at most (at
N = 512; 1.4·10⁻⁹ at most for N ≤ 256), against a requirement of 10⁻⁵ + τ/σ, where τ/σ is
the temporal error of the scheme at T over its spatial error, both from closed forms: at
most 7.8·10⁻¹⁰ on these four grids (N = 64, two modes), so the requirement here is 10⁻⁵;
"Other grid sizes" below says what it is on small grids. With Δt ∝ h² the
temporal error is O(h⁸), 2.81·h⁸ in the amplitude of φ¹¹: 8.8·10⁻¹⁵ at N = 64, which is
1.6·10⁻¹⁰ of the spatial error there and about 60 times the rounding of the f64 run
(closed-form deviation 9.99·10⁻¹⁶ of an amplitude 0.139), and 3.7·10⁻¹⁷ at N = 128, from
where it is below that rounding. It cannot carry a slope on these grids, so the order in
time is measured separately,
at N = 16 with 89, 178, 356, 712 steps, as the distance to the semi-discrete solution:
1.4884·10⁻⁹, 9.0961·10⁻¹¹, 5.6218·10⁻¹², 3.4940·10⁻¹³ in ‖·‖_h and 3.2736·10⁻⁹,
2.0028·10⁻¹⁰, 1.2385·10⁻¹¹, 7.6994·10⁻¹³ in ‖·‖_∞ for two modes, slopes against ln(Δt)
4.0186 and 4.0177, required in [3.9, 4.1].

**f32.** The same errors:

| u⁰ | N | steps | ‖·‖_h | ‖·‖_∞ | closed-form deviation | allowed, steps·u_T |
|---|---|---|---|---|---|---|
| φ¹¹ | 64 | 1409 | 2.6691·10⁻⁵ | 5.3372·10⁻⁵ | 3.63·10⁻⁷ | 8.40·10⁻⁵ |
| φ¹¹ | 128 | 5547 | 6.2992·10⁻⁶ | 1.2623·10⁻⁵ | 6.87·10⁻⁶ | 3.31·10⁻⁴ |
| φ¹¹ | 256 | 22 017 | 1.9218·10⁻⁵ | 3.9159·10⁻⁵ | 2.57·10⁻⁴ | 1.31·10⁻³ |
| φ¹¹ | 512 | 87 723 | 3.0847·10⁻⁵ | 6.6371·10⁻⁵ | 4.71·10⁻⁴ | 5.23·10⁻³ |
| φ¹¹ + φ²¹ | 64 | 1409 | 2.9164·10⁻⁵ | 6.6623·10⁻⁵ | 3.26·10⁻⁷ | 8.40·10⁻⁵ |
| φ¹¹ + φ²¹ | 128 | 5547 | 6.2933·10⁻⁶ | 1.4627·10⁻⁵ | 1.71·10⁻⁵ | 3.31·10⁻⁴ |
| φ¹¹ + φ²¹ | 256 | 22 017 | 1.7978·10⁻⁵ | 3.7167·10⁻⁵ | 2.39·10⁻⁴ | 1.31·10⁻³ |
| φ¹¹ + φ²¹ | 512 | 87 723 | 3.0739·10⁻⁵ | 6.4747·10⁻⁵ | 4.56·10⁻⁴ | 5.23·10⁻³ |

From N = 256 the f32 error grows with N. The rounding error accumulated over 22 017 and
87 723 steps exceeds the discretization error there: ‖u^M − u(T)‖_h is 11.3 and 72.0
times the spatial error ‖u_h(T) − u(T)‖_h at N = 256 and 512 for φ¹¹ (9.6 and 65.7 times
for two modes), and already 7.0 % (15.0 %) below it at N = 128. The f32 slopes over the
default grids, −0.23 and −0.26 (φ¹¹), −0.18 and −0.12 (two modes), therefore measure
rounding; they are reported, not required. Second order in f32 is required where f32
can show it, on N ∈ {8, 16, 32, 64} (27, 97, 363, 1409 steps), which the rung runs on
every invocation: slopes 2.0029 (‖·‖_h) and 1.9883 (‖·‖_∞) for φ¹¹, 2.0081 and 2.0046
for two modes, against 2.0028, 1.9883, 2.0080, 2.0046 in f64 on the same grids; each is
required in [1.9, 2.1]. The bound steps·u_T on the f32 closed-form deviation (the rung
applies max(steps, 8)·u_T, which differs at N = 2 and 3 only) is an
empirical gate, not a proven bound (less than one unit roundoff of drift per step on
average; the measured deviation is at most 0.196 of it). What pins the f32 state is the
bitwise comparison of the next paragraph.

**What is bitwise.** The cuda-oxide state equals a host emulation of the same 15
operations per step, in the device precision and order, bit for bit: for
u⁰ = φ¹¹ + φ²¹ after 16 steps at every N and after all 1409 and 5547 steps at N = 64
and 128 (the φ¹¹ runs of the default sizes are not compared with the emulation; they
are tied to it through the nvcc equality and the closed form), at the end of all 16
small-grid runs (2 initial conditions × 4 grids × 2 precisions), and at the end of the
100 steps of the stability run inside the limit (below); the rung requires it.
The run on the nvcc twins (u⁰ = φ¹¹, all steps, each N, both precisions) ends bitwise
equal to the cuda-oxide run, which is also required now that it has been measured. A run
with the stored CSR matrix as the operator is not bitwise equal to the stencil run (at
N = 64 the two final states differ by at most 8.3·10⁻¹⁷ in f64 and 4.5·10⁻⁸ in f32) and
meets the same closed-form gate (9.99·10⁻¹⁶ and 3.04·10⁻⁷).

**Norm and stability.** The squared norm ‖u^m‖₂², taken on the device after every step
with the fixed-order dot, never increased in the 233 392 steps of the cuda-oxide runs of
each precision, and for u⁰ = φ¹¹ its ratio between consecutive steps stayed within
5.55·10⁻¹⁶ (f64) and 2.53·10⁻⁷ (f32) of ρ̃², against an allowed 4γ₂₅(u_T) = 1.11·10⁻¹⁴
and 5.96·10⁻⁶ (the factor 4 is empirical). The slowest decay is at N = 512, where the
squared norm falls by a relative 4.4750·10⁻⁵ per step at the least (f32, φ¹¹; 4.5002·10⁻⁵
in f64, which is 1 − ρ̃²), 177 times the largest f32 ratio deviation. The stability limit is checked from both
sides on the mode that goes unstable first, u⁰ = φ^{NN} at N = 64, with 100 steps at
0.95 and 1.05 times Δt_crit = x\*/λ_max = 8.245328·10⁻⁵ = 0.348365·h², x\* = 2.7852936
being where the RK4 stability polynomial returns to 1 on the negative real axis. Inside,
max_k |u¹⁰⁰_k − ρ̃¹⁰⁰·u⁰_k| is 1.16·10⁻¹⁷ (f64) and 7.11·10⁻⁹ (f32), against
10⁻¹² and 10⁻⁶ times max|u⁰|, with ρ̃¹⁰⁰ = 6.67·10⁻¹⁰. In f64 that is agreement with the
closed form. In f32 it is not: max|u¹⁰⁰|/max|u⁰| is 7.60·10⁻⁹ there, eleven times ρ̃¹⁰⁰
(rounding left in slowly decaying modes), and the tolerance is 1500 times ρ̃¹⁰⁰ and
cannot tell the state from zero, so the f32 figure asserts decay only. For that reason
the inside state must also equal the
host emulation bit for bit, which it does in both precisions, and every norm of that run
must be finite. Outside, max|u¹⁰⁰|/max|u⁰| is
1.068922·10⁹ (f64) and 1.068926·10⁹ (f32), which is ρ̃¹⁰⁰ to a relative 6.46·10⁻¹⁴ and
2.52·10⁻⁷ (required 10⁻⁹ and 10⁻⁵), the norm increases at the first step, and the driver
refuses to continue.

**Other grid sizes.** The kernel checks and the timing rows run for every N given to
`--sizes` up to 4095; the time-integration study above runs for 2 ≤ N ≤ 512 and prints a
line when it skips a size. Two of its requirements depend on N, so that a correct run
meets them on small grids as well:

- The spatial-error requirement is |e/σ − 1| ≤ 10⁻⁵ + τ/σ, with e = ‖u^M − u(T)‖_h,
  σ = ‖u_h(T) − u(T)‖_h and τ = ‖Σ ρ̃_pq^M φ^pq − u_h(T)‖_h the temporal error of the
  scheme at T. With Δt ≤ 0.3·h², τ/σ ≈ 12.5·h⁶ for φ¹¹: 2.0·10⁻² at N = 2 (0.15 for two
  modes) and below 10⁻⁵ only from N = 10 (13 for two modes). By the triangle inequality
  the requirement holds whenever the accumulated rounding is at most 10⁻⁵·σ in ‖·‖_h, at
  every N. Below N = 13 it therefore does not say that the error is the spatial error:
  it says that the error is the spatial error and the temporal error the scheme predicts.
- The f32 closed-form requirement is max(steps, 8)·u_T. "One unit roundoff per step on
  average" is a statement about many steps: at N = 2 the two-mode run takes 3 steps and
  deviates by 3.41·u_T.

As first built, the rung applied the constants of the default grids (10⁻⁵ and
steps·u_T) at every N and printed `FAIL` on runs that were bitwise equal to the host
emulation: f64 for N ≤ 11 (7.19·10⁻⁵ at N = 8, two modes) and f32 at N = 2.

Measured on N = 2, 3, …, 63 (62 grids, 3 to 1366 steps) on 2026-12-25, same machine and
pin, by one invocation at `--sizes 2,…,63 --precision both` per indexing mode, which
printed the same digits for every figure that is not a timing: the cuda-oxide state
equals the host emulation after all steps (u⁰ = φ¹¹ + φ²¹) and the nvcc run ends bitwise
equal to the cuda-oxide run (u⁰ = φ¹¹), 124 of 124 runs each (62 N × 2 precisions); the
f64 closed-form deviation is at most 2.84·10⁻¹⁴ (N = 59, φ¹¹) and the f32 one at most
0.426 of its requirement (N = 2, two modes), 0.348 where the requirement is steps·u_T
(N = 4, two modes); |e/σ − 1| is inside its requirement in all 124 f64 runs, at 0.9995
of it at N = 2 for φ¹¹, where it is τ/σ; the squared norm never increased in 59 678 steps
per precision. With the CSR matrix as the operator (62 further invocations, one per N,
checked indexing only) the closed-form deviation is at most 1.40·10⁻¹⁵ in f64 and 0.405
of the requirement in f32 (N = 6). No N strictly between 64 and 512 other than 128 and
256 was run on the device. Spec §6.1 has the table and the two unit tests that hold the
host emulation to these requirements on 2 ≤ N ≤ 48.

**Timing.** Per size and precision the rung times `laplace5` and `laplace5_unchecked`
(2·N²·sizeof(T) bytes, 6·N² FLOPs), their copy reference `copy` over N² elements,
`rk4_step` (one step: its 15 launches between one pair of events are one sample;
37·N²·sizeof(T) bytes; the static columns are those of its `laplace5` entry) and its copy
reference `copy_rk4` over ⌈37N²/2⌉ elements. nvcc has one stencil kernel, so its
`laplace5_unchecked` row is the same kernel timed again.

Each mode was timed in three separate process invocations on the default sweep,
2026-12-25 between 03:28 and 03:40; the third is the committed CSV. The machine was
shared that night with other CPU jobs, so an invocation was kept only if the
1-minute load average of the host (16 hardware threads on 8 cores) was below 8
immediately before and immediately after it. That rule was fixed before the kept
invocations were run and applied without looking at their timings. The six kept
invocations ran at load averages between 1.0 and 3.8; seven earlier ones were discarded,
six of them taken as a batch at load averages from 3.8 to 53.

Checked indexing, N = 512: `median_us` of the three invocations in the order they were
run, each a median over 100 timed launches, and the ratio cuda-oxide / nvcc of each
invocation. Every one of these 60 rows is flagged `noisy`.

| variant | T | cuda-oxide, µs | nvcc, µs | ratio |
|---|---|---|---|---|
| laplace5 | f32 | 7.5, 8.0, 7.7 | 6.1, 7.2, 6.7 | 1.217, 1.111, 1.155 |
| laplace5 | f64 | 9.5, 10.3, 10.0 | 9.3, 9.7, 9.7 | 1.026, 1.058, 1.025 |
| laplace5_unchecked | f32 | 7.7, 7.9, 7.3 | 7.8, 7.5, 7.6 | 0.988, 1.053, 0.958 |
| laplace5_unchecked | f64 | 9.8, 8.9, 10.0 | 10.1, 9.5, 10.0 | 0.968, 0.939, 1.002 |
| rk4_step | f32 | 163.0, 98.1, 99.8 | 104.3, 102.2, 102.6 | 1.562, 0.960, 0.973 |
| rk4_step | f64 | 122.8, 107.5, 108.2 | 114.4, 109.9, 107.3 | 1.073, 0.978, 1.009 |
| copy | f32 | 7.0, 7.5, 7.1 | 7.0, 6.7, 7.1 | 1.005, 1.110, 1.007 |
| copy | f64 | 7.6, 7.7, 7.5 | 7.8, 7.5, 7.0 | 0.963, 1.028, 1.069 |
| copy_rk4 | f32 | 18.6, 18.8, 19.7 | 17.6, 17.8, 18.1 | 1.058, 1.055, 1.087 |
| copy_rk4 | f64 | 65.9, 66.4, 65.5 | 66.5, 64.3, 66.0 | 0.990, 1.034, 0.992 |

Under `--unchecked-indexing` the 30 ratios of the same ten pairs lie between 0.686 and
1.328, with 59 of the 60 rows flagged `noisy`; `rk4_step` is 0.942, 1.019, 0.993 (f32)
and 0.992, 0.973, 1.044 (f64).

The default sweep is launch-limited, as the cg rows are. Calling a row launch-limited
when its median is within a factor 2 of the smallest median of its variant over the
committed checked sweep (4 sizes × 2 precisions × 2 compilers = 16 rows per variant):
all 16 `copy` rows (4.8 to 7.5 µs) and all 16 `rk4_step` rows (82.8 to 108.2 µs for 15
launches, which is 5.5 to 7.2 µs per launch over a 64-fold range of problem size) are;
14 of 16 `laplace5` and 14 of 16 `laplace5_unchecked` rows are, the exceptions being the
f64 pair at N = 512 (≈ 10 µs against 4.5 µs); 8 of 16 `copy_rk4` rows are, the
exceptions being N = 256 and 512. All 80 rows of each committed heat CSV are flagged
`noisy`. So none of the ratios above is a claim about the kernels: they say that 1 or
15 launches cost the same from either compiler, to the scatter shown.

**Outside the committed sweep.** Three further invocations at
`--sizes 2048,4095 --precision both`, checked indexing, the same night under the same
load rule (load averages 3.1 to 7.6), not committed. At N = 4095 one stencil application
moves 128 MiB (f32) or 256 MiB (f64) and one RK4 step 2.31 GiB or 4.62 GiB, beyond the
64 MB L2. Medians in µs in invocation order; † marks a row flagged `noisy` in that
invocation, and a ratio with either row flagged:

| variant, N = 4095 | T | cuda-oxide, µs | nvcc, µs | ratio |
|---|---|---|---|---|
| laplace5 | f32 | 162.7, 169.7, 166.8 | 161.8 †, 164.3 †, 157.6 † | 1.006 †, 1.032 †, 1.058 † |
| laplace5 | f64 | 328.3, 329.0, 329.6 | 329.7, 328.1, 327.8 | 0.996, 1.003, 1.006 |
| laplace5_unchecked | f32 | 161.7, 164.8 †, 162.8 | 166.5, 167.8 †, 158.4 † | 0.971, 0.982 †, 1.028 † |
| laplace5_unchecked | f64 | 328.4, 328.3, 328.6 | 329.0, 329.8, 331.0 | 0.998, 0.995, 0.993 |
| rk4_step | f32 | 2951.0, 2953.1, 2956.8 | 2950.6, 2945.8, 2950.0 | 1.000, 1.002, 1.002 |
| rk4_step | f64 | 5942.2, 5936.3, 5940.4 | 5947.3, 5943.2, 5940.0 | 0.999, 0.999, 1.000 |
| copy_rk4 | f32 | 3008.3, 3006.7, 3011.5 | 3008.1, 3006.3, 3006.9 | 1.000, 1.000, 1.002 |
| copy_rk4 | f64 | 6064.9, 6046.2, 6048.5 | 6052.1, 6050.6, 6051.0 | 1.002, 0.999, 1.000 |

Here the rows are bandwidth-bound and the two compilers are at parity: on the rows with
no flag in any invocation (`laplace5` and `laplace5_unchecked` in f64, `rk4_step` and
`copy_rk4` in both precisions) the ratio is between 0.993 and 1.006. In f64 the stencil
moves its 256 MiB at 817 GB/s and the RK4 step its 4.62 GiB at 835 GB/s (first
invocation, cuda-oxide), against copy references of 802 and 820 GB/s measured in the
same invocation; in f32 824 and 841 GB/s against 821 and 825. Those are compulsory bytes
over the median, not measured DRAM traffic (spec §7.4); the rows come out 0.4 % to 1.9 %
above their copy reference.

Two things in these invocations are reported and not explained:

- The `copy` reference in f64 at N = 4095 came back at 680.9 †, 682.9 †, 677.0 † µs for
  cuda-oxide against 334.5 †, 329.3, 332.3 µs for nvcc (in f32: 163.5 against 163.5). It
  is not a property of the kernel. In a throwaway build that timed the cuda-oxide copy
  twice more directly after the nvcc one, one invocation gave 682.4 µs for the first
  timing and 328.8 and 328.9 µs for the two repeats (nvcc 329.4), and another gave
  330.3, 327.6 and 329.0 µs. The cuda-oxide copy is the first thing timed at each size,
  after the host-side checks; what slows the first 110 launches at that size in four of
  the five invocations seen was not identified. The copy peak, the smaller of the two
  medians, is not affected.
- At N = 2048 in f32 (32 MiB per application, inside the L2) the checked stencil's
  ratio was 1.356 †, 2.992 †, 1.242 † (24.4, 56.2, 26.9 µs against 18.0, 18.8, 21.6 µs)
  and `laplace5_unchecked`'s 1.125 †, 1.141 †, 1.156 †, every row flagged; in f64 at
  N = 2048 the ratios are 0.997 †, 1.009, 1.013 and 1.013, 1.003 †, 1.016 †. Flagged
  rows carry no ratio claim (spec §7.3), so this is recorded as an observation for the
  codegen report of milestone 6, not as a finding. It is also confounded with timing
  order: every pair is timed cuda-oxide first, and the `copy` pair at the same size and
  precision, which has no such difference between its entries, read 1.060 †, 1.064 †,
  1.086 † in the same three invocations (17.3, 17.4, 20.7 µs against 16.4, 16.3,
  19.1 µs; the CSVs of these three invocations are not committed, so these figures cannot
  be traced in the repository). The stencil entry's share cannot be separated from
  timing order and noise with these rows, and an order-swapped control has not been run. The per-entry opcode counts differ in
  the direction the observation suggests: the checked cuda-oxide entry has 12 conditional and 15
  unconditional branches and 39 integer operations where nvcc's has 5, 0 and 22 (8, 8
  and 33 for `laplace5_unchecked`). Global loads and stores are the same on both sides
  (5 and 1), there are no local loads or stores and no spills, and the floating-point
  work differs only in the contracted 4·u_k − u_{k−1}
  (`results/codegen/heat/6450374d9b/counts.txt`).

## Rungs

| rung | status |
|---|---|
| saxpy | milestone 1 |
| reduce | milestone 2 |
| gemv, spmv | milestone 3 |
| cg | milestone 4 |
| heat | milestone 5 |

## Library

`oxnum/` holds the kernels under test as a library crate, so that every rung and the
cg and RK4 drivers launch the same code. It is not a published or supported library. Its `kernels` module holds the device
kernels (`axpy`, `copy`, `gemv`, `spmv_csr`, `spmv_csr_unchecked`, the five-point
stencil `laplace5` and `laplace5_unchecked`, the two-stage
fixed-order dot `dot_partials_{f32,f64}` + `sum_partials_{f32,f64}`) and its `host`
module wraps them as calls on device buffers (`Ops::{axpy, copy, dot, spmv, laplace5}`,
`DeviceCsr`) and composes them: `cg` and `cg_with` over a `CgBackend`, which is either
the stored matrix (`OpsBackend`) or the stencil (`StencilBackend`), and `oxnum::rk4`
(`Rk4Coeffs`, `Rk4Work`, `rk4_step`: one classical RK4 step of u′ = −A u over the same
trait). The rung binaries are its tests: each one
launches the library's kernels, checks them against a named bound (and, for the single
kernels, a host
emulation of the device summation order), and times them against the nvcc twin in
`cuda/oxnum.cuh`.

The generic kernels are monomorphized into the binary that uses them; the dot kernels
are concrete per precision and are compiled into the library's own PTX module. The
atomic dot stays in the reduce rung. Placed in `oxnum`, it failed to build at this pin
with "atomic ordering must be a compile-time constant"; the cause is not the crate
boundary, as an earlier version of this file said. `oxnum` is also compiled as a
build-dependency (`common` depends on it, and the rungs' build scripts use `common`) at
opt-level 0, and at opt-level 0 device codegen rejects the atomic ordering as
non-constant; the same kernel compiles in a library unit built at opt-level 3
(incremental compilation matters only for an ordering passed through a function
parameter, which this kernel does not do). Moving it into `oxnum` therefore needs either
`[profile.release.build-override] opt-level = 3` or the ordering written
`const { AtomicOrdering::Relaxed }`; each was built once on this repository at the pin,
the build finished, and the result was not launched. It was not done (spec §9,
milestone 4). The reproducer and its variation matrix are in the upstream report,
[NVIDIA/cuda-rust#2033](https://github.com/NVIDIA/cuda-rust/issues/2033). A rung that launches the
library's concrete kernels therefore has two cuda-oxide PTX files in its snapshot,
`oxide.ptx` and `oxide.lib.ptx`, and its module-wide opcode total is over both.

## License

MIT, see `LICENSE`. cuda-oxide itself is a separate project under its own license.
