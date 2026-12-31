# oxide-numerics rung 2 — harness extraction and the reduce rung

Date: 2026-11-20
Status: implemented 2026-11-21
Parent spec: `2026-09-08-oxide-numerics-design.md` (§5.2 reduce row, §6 dot bound, §7 timing, §8 codegen diff, §9 milestone 2)
cuda-oxide baseline: `8046b9e9d` (NVIDIA/cuda-rust monorepo main, 2026-11-20); branch `feat/pin-upstream-main`
Hardware baseline: unchanged (RTX 5080, sm_120a, NixOS on WSL2)

## 1. Intent

The suite's purpose has moved. Milestone 1 hunted codegen gaps against nvcc; the
SAXPY re-check of 2026-11-20 showed that hunt is largely done upstream (the
`ld.global.nc` gap closed in cuda-rust #1483, the `index_1d` guard cost is by
design with a documented opt-out). oxide-numerics is now the path to real
scientific computing in Rust on the GPU: conjugate gradient and an implicit
heat stepper first, a pseudo-spectral stepper once host-side cuFFT exists.

Rung 2 builds the first piece of that toolbox, the reduction, and pays the debt
that blocks every later rung: the host harness lives inside `saxpy/src/main.rs`
and would be copied into each new rung otherwise.

The nvcc twin stays. It is no longer there to find compiler bugs; it is the
only honest performance reference the suite has, and the codegen snapshot is
how a surprising ratio gets explained rather than argued about.

## 2. Goals, non-goals, anti-goals

Goals

- `common::harness`: everything in `saxpy/src/main.rs` that is not the SAXPY
  kernel or its reference, so the reduce rung's `main.rs` is kernels, reference
  calls, and one `harness::run` call.
- The five residuals parked at the milestone-1 final review, each with a test.
- A reduce rung that prints `SUCCESS`, with committed rows and snapshots, and
  whose two-stage fixed-order dot is what CG (rung 4) will consume.
- A decision, recorded here, on which thread-index API the suite uses from now
  on.

Non-goals

- gemv, spmv, CG. Rung 3 and 4.
- Grid-wide cooperative launches or `redux.sync`. The reduce rung uses the
  shuffle tree the parent spec names; `redux.sync` is integer-only on sm_120
  and has no f64 path.
- Shared-memory tiling beyond the eight-slot warp-sum array.
- Performance claims in absolute GB/s. Ratios on one machine only (§7 of the
  parent spec).

Anti-goals (what would make this a failure even if it runs)

- A reduce rung whose nvcc twin uses a different decomposition. Same block
  size, same per-thread run, same shuffle pattern, same second kernel.
- A dot bound that is loose enough to pass by accident. Every constant in §6
  below is derived, and the test suite has a case that fails when the bound is
  tightened by a factor of 2.
- Harness extraction that changes what milestone 1's `saxpy` binary prints or
  writes. `results/rows/<rev>/saxpy-*.csv` regenerated after the extraction
  must be identical except for the `date` column.

## 3. Constraints

- Device code is `no_std` Rust compiled by cargo-oxide at the pinned rev;
  `oxnum-real` reaches into `core_intrinsics` under `RUSTC_BOOTSTRAP=1`.
- `cooperative_groups::WarpShuffle` has no `f64` impl upstream (u32, i32, f32,
  u64, i64 only; the doc comment says to go through `to_bits`). `Real::shfl_xor`
  already wraps `warp::shuffle_xor_f64`, so the rung does not depend on it.
  This is the upstream filing the parent spec's §9 item 2 anticipated; see §9.
- `DeviceAtomicF64::fetch_add` exists (atomics example test 15).
- One thread per element is the SAXPY decomposition; reductions need each
  thread to own a run of elements. cuda-oxide's idiom for that is
  `DisjointSlice<T, LinearTiles<RUN>>::thread_run32`, which requires the u32
  launch contract. That forces the index-API decision in §5.

## 4. Approaches considered

For the reduce kernel's decomposition and index API.

**A. Parent spec as written.** `thread::index_1d()`, one element per thread,
warp shuffle-xor tree, one partial per block, fixed-order second kernel.
Trade-off: no per-thread run means a block of 256 reduces 256 elements, so
n = 2²⁴ produces 65 536 partials and the second kernel does most of the work
sequentially; `index_1d`'s guards (overflow-checked 64-bit index plus y/z
launch-dimension checks, ~10 SASS instructions measured 2026-11-20) are paid
once per thread for no benefit on a reduction. Rejected.

**B. u32 launch contract, per-thread runs, hand-written shuffle tree
(chosen).** `#[kernel(launch_context = lc)]`,
`#[launch_contract(domain = 1, coordinates = u32, block = (256, 1, 1))]`,
inputs viewed as `LinearTiles<RUN>` so each thread folds `RUN` contiguous
products with `mul_add`, then a 5-level `Real::shfl_xor` tree, eight warp sums
through a `SharedArray<T, 8>`, a 3-level tree on warp 0, and lane 0 writes the
block's partial. Second kernel `sum_partials` is one block of 256 that strides
the partials in fixed order and repeats the same in-block tree. The nvcc twin
mirrors every step with `__shfl_xor_sync`, a `__shared__ T w[8]`, and
`unsigned` index arithmetic. Trade-off: the suite commits to the contract API,
so every later rung declares a block shape at the kernel. That is the right
trade: CG, spmv (warp per row) and the stencil all have a natural fixed block
anyway, and the host launcher validates the contract once per launch.

**C. `cooperative_groups` block reduction.** Shortest Rust. Rejected: no f64
`WarpShuffle` impl, and the generated tree has no construct-for-construct CUDA
C++ mirror, which breaks the comparison the suite exists to make.

## 5. Decisions

### 5.1 Harness extraction (`common::harness`)

Move out of `saxpy/src/main.rs`, unchanged in behavior:

| today (saxpy/src/main.rs) | becomes |
|---|---|
| `Args`, `usage`, `parse_args`, `default_csv_path` | `harness::Args::parse(rung_name, default_sizes)`; `--sizes`, `--precision`, `--out`, `--help` as before; `Args::csv_path(&self, rev)` applies the §7.6 default rule |
| `Provenance` + its construction in `main` | `harness::Provenance::collect(&ctx)` |
| `indexing_mode`, `embedded_oxide_ptx`, the `.target` assertion, temp-file `ptxas` on both PTX files | `harness::StaticStats::collect(rung_name, nvcc_ref_ptx: &str) -> (oxide: Vec<KernelStats>, nvcc: Vec<KernelStats>)`; the embedded-payload search keys on the rung name |
| `stats_for`, `stats_for_or_warn`, `row` | `harness::RowBuilder` holding `prov`, both stats vectors, `jit_ms`, `indexing`; `fn row(&self, variant, compiler, precision, size, bytes, timing, copy_peak_gbps, gflops, dot_spread) -> Row` |
| `check_against_ref` | `harness::check_elementwise_or_fail` (thin wrapper over `bounds::check_elementwise` that prints the `FAIL:` line and exits 1) plus a new `harness::check_scalar_or_fail` for the dot |
| `main`'s skeleton: context, stream, JIT timing of `kernels::load`, nvcc module load, `SUCCESS:`/`FAIL:` lines, `write_rows`, exit code | `harness::run(rung: &dyn Rung)` where `trait Rung { fn name(&self) -> &str; fn ref_ptx(&self) -> &str; fn default_sizes(&self) -> &[usize]; fn run_precision<T: Real + DeviceCopy>(&self, cx: &RunContext<'_>, sizes: &[usize]) -> Result<Vec<Row>, String>; }` |

`RunContext` carries `ctx`, `stream`, `nv: Arc<CudaModule>`, `rows: RowBuilder`,
and `copy_peak: &dyn Fn(usize /*bytes*/) -> f64` so the copy-peak measurement
(`copy` kernel launched over the rung's byte count, higher of the two
compilers' bandwidths) is shared rather than re-implemented. The `copy`
kernel and its nvcc twin move to `common`'s device-side sibling: a new
`oxnum-kernels` crate is **not** introduced; instead `copy<T>` stays in each
rung's `#[cuda_module]` (device code cannot cross a host-only crate) and the
host-side timing of it moves to `harness`. Builder's call on the exact
signature.

`saxpy` is ported onto `harness` in the same change. Acceptance: the `saxpy`
binary's stdout and CSV are byte-identical to before except `date`, verified by
running the default sweep before and after and diffing.

### 5.2 Index API for the suite

From rung 2 on, every kernel in the suite is declared with
`#[kernel(launch_context = lc)]` and a `#[launch_contract(domain = 1 or 2,
coordinates = u32, block = (...))]`, and indexes with `index_1d_u32` /
`coord_2d_u32` / `thread_run32` / `get_mut_indexed`. SAXPY is **not**
retrofitted in this rung: its rows and snapshots are the milestone-1 record
at two revs and changing the kernel would break the comparison. A SAXPY
`index_1d_u32` variant is a candidate for the book note on index cost and is
tracked separately.

### 5.3 The reduce rung

Crate `reduce/`, laid out like `saxpy/` (`build.rs` compiles `cuda/ref.cu`).

Kernels (generic over `T: Real`, monomorphized for f32 and f64; the harness
pairs oxide `_TID_` symbols to nvcc `<stem>_<precision>` as today):

| kernel | signature | work |
|---|---|---|
| `dot_partials` | `(x: &[T], y: &[T], mut partials: DisjointSlice<T>)` | per thread `base = idx·RUN`; if `base + RUN <= n` fold the run with `acc = acc.mul_add(x[base+k], y[base+k])` (slice indexing, so RUN bounds checks); else fold the clipped tail; warp tree; shared `[T; 8]` (see §12.2); warp-0 tree; lane 0 writes `partials[block]` |
| `dot_partials_unchecked` | same | same tail guard; the full-run fast path indexes through `get_unchecked` after the one range test `base + RUN <= n`; the clipped tail stays checked. This is the parent §5.2 "checked and unchecked variant of the inner loop" |
| `dot_atomic` | `(x, y, out: &[T::Atomic])` | same tree; lane 0 does one `atomic_add` into `out[0]` |
| `sum_partials` | `(partials: &[T], mut out: DisjointSlice<T>)` | one block; thread t folds `partials[t], partials[t+256], …` in index order; same in-block tree; lane 0 writes `out[0]` |

`RUN = 8`. Block 256 threads. Grid for `dot_partials`: ⌈n / (256·RUN)⌉ blocks,
so n = 2²⁴ gives 8192 partials and `sum_partials` folds 32 per thread.

Host composition: `dot(x, y) = sum_partials(dot_partials(x, y))`;
`norm2(x) = sqrt(dot(x, x))` on the host from the device scalar. The timed
quantity for `dot` is both launches bracketed by one event pair.

nvcc twin (`cuda/ref.cu`): `dot_partials_f32/f64`, `dot_atomic_*`,
`sum_partials_*` with the same RUN, block, `__shfl_xor_sync(0xffffffff, v, m)`
for m in 16, 8, 4, 2, 1, `__shared__ T w[8]`, `atomicAdd` on `double` (sm_60+).
`fma()` where Rust calls `mul_add`. Bounds check present in both (`if i < n`
in CUDA; the run view in Rust).

### 5.4 Sizes, bytes, peak

n ∈ {2²⁰, 2²², 2²⁴} (parent §5.4). Compulsory bytes 2·n·sizeof(T). Copy peak
measured over the same byte count (`n_copy = n`). The parent spec's noise
remarks for the two small sizes apply unchanged.

### 5.5 Variants timed

{dot_partials+sum_partials (checked), dot_partials_unchecked+sum_partials,
dot_atomic} × {f32, f64} × {checked, `--unchecked-indexing` build} × 3 sizes,
on both compilers. `dot_atomic` runs 10 times per configuration; the max
absolute spread between the 10 results, divided by Σ|x_i y_i|, fills
`dot_spread`. `norm2` is not timed separately (it is a dot plus a host sqrt).

## 6. Verification

Inputs: x_i, y_i generated in f64 as in saxpy (`inputs(n)`), rounded to T, and
the **T-rounded values are what the reference consumes** (converted back to
f64 exactly). No input-conversion term then appears in the bound.

Reference: `refs::dot_ref(x: &[f64], y: &[f64]) -> f64` computes p_i = x_i·y_i
in f64 and sums the p_i by recursive pairwise halving. For f32 inputs the
products are exact in f64 (24 + 24 significand bits ≤ 53). Error of the
reference, from Higham §4.2 [3]:

  |s_ref − s| ≤ (u₆₄·[T = f64] + γ_{⌈log₂ n⌉}(u₆₄)) · Σ|x_i y_i|

(the first term only when the products themselves round, i.e. T = f64).

GPU value: every addition on the longest path from an element to the result
rounds once; `mul_add` makes the product exact within the fma. Path length
D = RUN + 5 + 3 + ⌈B/256⌉ + 5 + 3, with B the number of blocks:

| n | B | D (RUN = 8) |
|---|---|---|
| 2²⁰ | 512 | 26 |
| 2²² | 2048 | 32 |
| 2²⁴ | 8192 | 56 |

so |s_gpu − s| ≤ γ_D(u_T) · Σ|x_i y_i| [Higham §3.1, §4.2][3]. The check is

  |s_gpu − s_ref| ≤ (γ_D(u_T) + u₆₄·[T = f64] + γ_{⌈log₂ n⌉}(u₆₄)) · Σ|x_i y_i|

with Σ|x_i y_i| computed in f64 on the host. The implementation computes D from
n, RUN and the block size, never from a literal. `dot_atomic` is checked
against the same bound (its summation order is unknown but every order has
depth ≤ D + ⌈B/256⌉ — state the bound used with that larger depth) and its
spread is recorded, not judged.

`norm2`: |√a − √b| ≤ |a − b| / (√a + √b) for a, b ≥ 0, plus one rounding of the
host sqrt; checked at n = 2²⁰ only, as a unit test of the composition.

Determinism: two runs of the two-stage dot on the same binary must agree
bitwise; the harness asserts it (parent §6, last paragraph).

Tests that must exist: `bounds::gamma` cases already present; a `dot_bound`
test that passes at the stated D and fails at D/2 on a constructed worst-case
input (all products positive, so the error accumulates); `refs::dot_ref`
against a naive sequential sum on random data within 10·γ_n(u₆₄).

## 7. The five parked residuals

Each is its own task with a test, done before the reduce kernels.

1. **Harness extraction** — §5.1.
2. **`normalize_sass` left word boundary.** The register renumbering matches
   `R` inside `UR…`, `P` inside `UP…`, and mangles `R2UR`, `P2R`, `R2P`. Fix:
   a register token starts at a non-identifier boundary; test with a line
   containing `R2UR UR4, R3` and `P2R R0, PR, RZ, 0x1`.
3. **`per_entry_tables` collision assert.** Two oxide entries with the same
   (stem, precision) must be an error, not a silent overwrite; test with a
   fabricated duplicate.
4. **README L2 sentence.** "n = 2²² fits in L2" is false for f64: saxpy moves
   3·2²²·8 B = 96 MiB and the copy 2·2²²·8 B = 64 MiB, the L2 is 64 MB. Rewrite
   the sentence per precision; `check-host` gains no test (prose), but the
   spec's §5.4 paragraph is corrected in the same commit.
5. **`is_int_op` keys on the last type suffix.** `cvt.rn.f32.s32` is a
   float-producing conversion counted as an integer op. Rule: for `cvt`, the
   *destination* type is the first type suffix; for everything else the last
   suffix stands. Test both `cvt.rn.f32.s32` (not int) and `cvt.u64.u32`
   (int).

## 8. Codegen snapshot expectations

`just snapshot reduce` and `just snapshot-unchecked reduce` as for saxpy.
Expected on both sides: `shfl` = 5 per warp tree × 2 trees per kernel,
`barriers` = 1 or 2 per kernel, `local_ld`/`local_st` = 0. A nonzero local
count or a branch-count ratio outside [0.9, 1.1] on the unchecked rows triggers
the parent §8 workflow. The `index_1d` guard block seen in saxpy must be
absent from every reduce entry; its presence means the contract path was not
taken.

## 9. Upstream filing that falls out

`impl WarpShuffle for f64` in `cuda-device::cooperative_groups`, via
`to_bits`/`from_bits` over the existing `u64` methods, exactly as the trait's
own doc comment suggests. Small PR, motivated by this rung; it does not block
the rung because `Real::shfl_xor` uses `warp::shuffle_xor_f64` directly.

## 10. Testing the suite

- `just check-host` adds `-p reduce` to clippy and the new unit tests to
  `cargo test -p common`.
- `just check` adds the reduce smoke lines: `cargo oxide run -- --sizes 1048576
  --precision f32` and the `--unchecked-indexing` twin, each requiring a final
  `SUCCESS:` line; n = 2²⁰ is not the default sweep so the rows land under
  `target/`.
- The saxpy byte-identity check of §5.1 is a one-off manual step; its record (the
  two CSV paths diffed) is in working notes that are not part of this repository.

## 11. Left to the builder

- Exact `RunContext` fields and how the copy-peak closure is wired.
- How `dot_partials` obtains its block index on the contract path (lane 0 of
  warp 0 writes `partials[block]`); whichever `cuda_device::thread` accessor is
  used, the `.cu` uses `blockIdx.x`.
- Whether `sum_partials` reuses the `dot_partials` in-block tree as a shared
  `#[device]` function or repeats it; repeating is acceptable if the `.cu`
  repeats it too.
- Order of the residual tasks 2–5 among themselves.

## Sources

[3] N. J. Higham, *Accuracy and Stability of Numerical Algorithms*, 2nd ed.,
    SIAM, 2002. §3.1 (γ_n = n·u/(1 − n·u)), §3.5 (inner products),
    §4.2 (recursive/pairwise summation: error ≤ γ_{⌈log₂ n⌉} Σ|x_i|, and the
    general bound by the depth of the summation tree).
[6] cuda-rust `8046b9e9d`: `cuda-oxide/crates/cuda-device/src/cooperative_groups.rs`
    (`WarpShuffle` impls: u32, i32, f32, u64, i64; f64 noted as `to_bits`),
    `src/warp.rs` (`shuffle_xor_f64`, `redux_sync_add` integer-only),
    `src/view.rs` (`thread_run32`, `LinearTiles<N>`), `src/disjoint.rs`
    (`get_mut_indexed`), `src/thread.rs` (`index_1d_u32`, `checked_axis`,
    `one_dimensional_launch`); examples `warp_reduce`, `atomics` (test 15,
    `DeviceAtomicF64::fetch_add`), `thread_runs`.
[7] cuda-rust PR #1483 (merged 2026-10-11) and issue #1088: rustc-proven
    `noalias` on kernel references; measured here 2026-11-20 as `ld.global.nc`
    in `results/codegen/saxpy/8046b9e9d6*/oxide.ptx`.

## 12. Rulings after the builder check

A reviewer read the draft as the implementer. Five points needed a ruling;
none changes what gets built, so they are recorded here as the author's calls.

### 12.1 No per-thread run view over `&[T]`

At `8046b9e9d`, `thread_run32` and `LinearTiles<N>` exist only on
`DisjointSlice`; read-only slices have no run view. The §5.3 table is
corrected: `dot_partials` keeps `x: &[T], y: &[T]` (so the `noalias` →
`ld.global.nc` lowering of #1483 applies and the `.cu` keeps
`const T* __restrict__`), computes `base = idx.get() as usize * RUN`, and
indexes `x[base + k]` directly. The nvcc twin does the same with
`if (base + RUN <= n)` fast path and a clipped tail; both compilers therefore
carry the same two-level bounds structure, and `--unchecked-indexing` plus the
`_unchecked` variant are what remove the per-element checks on the Rust side.

### 12.2 Shared memory in a generic kernel

`static mut W: SharedArray<T, 8>` cannot name the kernel's type parameter
(E0401). Ruling: the `#[kernel]` entries are monomorphic,
`dot_partials_f32` / `dot_partials_f64` (and likewise for the other three
kernels), each declaring its own `SharedArray<f32, 8>` / `SharedArray<f64, 8>`
and calling one generic `#[device] fn dot_partials_body<T: Real>(…, w: &mut
[T; 8])` (or the `SharedArray` handle type, builder's call). Consequences:
static shared bytes match nvcc's `__shared__ T w[8]` exactly (32 / 64 B), the
entry names match the `.cu` names, and the harness's entry pairing gains a
rule for explicit `<stem>_<precision>` oxide names alongside the `_TID_` rule
(parent §8 step 2). `DynamicSharedArray` is rejected because it zeroes the
`static_smem_bytes` column and changes the launch; `SharedArray<u64, 8>` with
`to_bits` is the fallback if the generic `#[device]` body fails to inline
(cuda-rust issue #1471), in which case the f32 rows report 64 B and the
README says why.

### 12.3 `dot_atomic` bound

B lane-0 atomic adds into one location form a sequential chain, so the
longest path is RUN + 5 + 3 + B roundings, not D + ⌈B/256⌉. §6 is corrected:
`dot_atomic` is judged against γ_{RUN+8+B}(u_T) · Σ|x_i y_i| (for n = 2²⁴,
f32, that is about 5·10⁻⁴ relative) plus the reference term; it is a `FAIL:`
if violated, because the bound is derived, but the "fails when tightened 2×"
test requirement of §2 applies to the two-stage bound only. The spread column
stays a measurement.

### 12.4 The two-stage bound test needs a device-order emulator

A host-only `cargo test` cannot make a real GPU result fail at D/2, since
observed errors grow like √D·u. Ruling: `common::refs` gains
`dot_device_order<T: Real>(x, y, run, block) -> T`, a host emulation of the
exact device summation tree (RUN-fold with `mul_add`, 5-level xor tree, 3-level
warp-0 tree, `sum_partials` strided fold and tree) in T arithmetic. The
`dot_bound` test feeds it an adversarial input (one large term, then terms
just above half an ulp of the running sum) and checks the bound passes at D
and fails at D/2. The emulator is also the bit-exact oracle for the §6
determinism assertion and lets the harness assert oxide == emulator bitwise,
which is a stronger statement than "two runs agree". About 60 lines; worth it
because CG's iteration counts will rest on this dot.

### 12.5 Tail handling in the unchecked variant

Resolved by §12.1: both variants keep the per-thread range test, so the
unchecked variant is sound for every n and the `.cu` is identical for the two
variants. The snapshot's `bra_cond` for the unchecked rows is therefore not
expected to be zero; the expectation in §8 is read as "no per-element bounds
branches inside the fast path", checked by eye on the normalized PTX of one
entry.

### 12.6 Decidable points the reviewer settled (recorded so they are not re-litigated)

`trait Rung` with a generic `run_precision<T>` is not dyn-compatible; `harness::run<R: Rung>`.
`env!("OUT_DIR")` cannot move into `common`; the rung passes its reference PTX
text and paths in. Contract-path launches go through the generated
`prepare_<kernel>` once outside the timed loop.
