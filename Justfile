set shell := ["bash", "-euo", "pipefail", "-c"]

# fmt + clippy + unit tests on the host-only crates -- no GPU required
check-host:
    cargo fmt --all -- --check
    cargo clippy -p oxnum-real -p oxnum -p common -p saxpy -p reduce -p gemv -p spmv -p cg -p heat --all-targets -- -D warnings
    cargo test -p oxnum-real -p oxnum -p common

# check-host, plus a GPU smoke step (spec §10): every rung, checked and
# unchecked, each asserting exit 0 and a final `SUCCESS:` line. Smoke sizes
# (heat: both precisions, its H3/H6 order gates are f64-only)
# aren't the spec default sweep, so the --out rule writes these under
# target/ and never touches committed results/ data.
check: check-host
    cd saxpy && cargo oxide run -- --sizes 1048576 --precision f32 | tail -n1 | grep -q '^SUCCESS:'
    cd saxpy && cargo oxide run --unchecked-indexing -- --sizes 1048576 --precision f32 | tail -n1 | grep -q '^SUCCESS:'
    cd reduce && cargo oxide run -- --sizes 1048576 --precision f32 | tail -n1 | grep -q '^SUCCESS:'
    cd reduce && cargo oxide run --unchecked-indexing -- --sizes 1048576 --precision f32 | tail -n1 | grep -q '^SUCCESS:'
    cd gemv && cargo oxide run -- --sizes 1024 --precision f32 | tail -n1 | grep -q '^SUCCESS:'
    cd gemv && cargo oxide run --unchecked-indexing -- --sizes 1024 --precision f32 | tail -n1 | grep -q '^SUCCESS:'
    cd spmv && cargo oxide run -- --sizes 64 --precision f32 | tail -n1 | grep -q '^SUCCESS:'
    cd spmv && cargo oxide run --unchecked-indexing -- --sizes 64 --precision f32 | tail -n1 | grep -q '^SUCCESS:'
    cd cg && cargo oxide run -- --sizes 64 --precision f32 | tail -n1 | grep -q '^SUCCESS:'
    cd cg && cargo oxide run --unchecked-indexing -- --sizes 64 --precision f32 | tail -n1 | grep -q '^SUCCESS:'
    cd heat && cargo oxide run -- --sizes 64 --precision both | tail -n1 | grep -q '^SUCCESS:'
    cd heat && cargo oxide run --unchecked-indexing -- --sizes 64 --precision both | tail -n1 | grep -q '^SUCCESS:'

# Build and run one rung from its own directory (cargo-oxide standalone mode)
run rung *args:
    cd {{rung}} && cargo oxide run -- {{args}}

# Same, with slice bounds checks elided in device code
run-unchecked rung *args:
    cd {{rung}} && cargo oxide run --unchecked-indexing -- {{args}}

# Collect both compilers' IR/PTX/SASS and opcode counts for a rung
snapshot rung:
    cd {{rung}} && cargo oxide pipeline --arch sm_120a > /dev/null
    cargo run -q -p common --bin snapshot -- {{rung}}

# Same, with slice bounds checks elided in device code (see common::ARCH for
# the sm_120a pin; Justfile recipes keep the literal since this isn't Rust)
snapshot-unchecked rung:
    cd {{rung}} && cargo oxide pipeline --unchecked-indexing --arch sm_120a > /dev/null
    cargo run -q -p common --bin snapshot -- {{rung}} --unchecked
