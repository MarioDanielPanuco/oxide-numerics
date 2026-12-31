//! `snapshot <rung> [--unchecked]`: collect both compilers' IR/PTX/SASS for a
//! rung into results/codegen/<rung>/<rev>[-unchecked]/ (spec §8 step 1) plus
//! normalized PTX/SASS and per-entry + module-wide opcode counts (step 2).
//! Run from the workspace root after `cd <rung> && cargo oxide pipeline
//! --arch <common::ARCH>` (add `--unchecked-indexing` for the `-unchecked`
//! variant).
//!
//! `cargo oxide pipeline`, run from `<rung>/`, writes its IR/PTX artifacts at
//! the workspace root (`<rung>.ll`, `<rung>.linked.ll`, `<rung>.linked.opt.ll`,
//! `<rung>.ptx`), not inside `<rung>/`; there is no `<rung>.opt.ll`, the
//! post-`opt` IR is `<rung>.linked.opt.ll`. The nvcc `ref.ptx` is produced by
//! the rung's `build.rs` as part of that same `cargo oxide pipeline` build;
//! no separate `cargo oxide run` step is needed.

use std::collections::BTreeMap;
use std::fs;
use std::path::{Path, PathBuf};
use std::process::Command;

use common::codegen::{
    EntryCounts, OpcodeCounts, normalize_ptx, normalize_sass, opcode_counts,
    opcode_counts_per_entry,
};

/// Finds the newest `ref.ptx` written by nvcc for `rung`'s build script,
/// across both cargo profiles. Handles both the classic
/// `target/<profile>/build/<rung>-<hash>/out/ref.ptx` layout and this
/// toolchain's `target/<profile>/build/<rung>/<hash>/out/ref.ptx` layout
/// (build-script directories nested one level deeper, hash as its own
/// component rather than dash-joined to the crate name).
fn find_ref_ptx(rung: &str) -> Option<PathBuf> {
    let mut best: Option<(std::time::SystemTime, PathBuf)> = None;
    let consider = |p: PathBuf, best: &mut Option<(std::time::SystemTime, PathBuf)>| {
        if let Ok(m) = fs::metadata(&p) {
            let t = m.modified().unwrap_or(std::time::UNIX_EPOCH);
            if best.as_ref().map(|(bt, _)| t > *bt).unwrap_or(true) {
                *best = Some((t, p));
            }
        }
    };
    for profile in ["release", "debug"] {
        let dir = Path::new("target").join(profile).join("build");
        let Ok(entries) = fs::read_dir(&dir) else {
            continue;
        };
        for e in entries.flatten() {
            let name = e.file_name().to_string_lossy().into_owned();
            let path = e.path();
            if name == rung {
                // This toolchain's layout: build/<rung>/<hash>/out/ref.ptx
                if let Ok(hashes) = fs::read_dir(&path) {
                    for h in hashes.flatten() {
                        consider(h.path().join("out").join("ref.ptx"), &mut best);
                    }
                }
            } else if name.starts_with(&format!("{rung}-")) {
                // Classic cargo layout: build/<rung>-<hash>/out/ref.ptx
                consider(path.join("out").join("ref.ptx"), &mut best);
            }
        }
    }
    best.map(|(_, p)| p)
}

fn sass(ptx: &Path, dest_dir: &Path, stem: &str) {
    let cubin = dest_dir.join(format!("{stem}.cubin"));
    let st = Command::new("ptxas")
        .arg(format!("-arch={}", common::ARCH))
        .arg(ptx)
        .arg("-o")
        .arg(&cubin)
        .status()
        .expect("ptxas");
    assert!(st.success(), "ptxas failed on {}", ptx.display());
    let out = Command::new("cuobjdump")
        .arg("--dump-sass")
        .arg(&cubin)
        .output()
        .expect("cuobjdump");
    assert!(
        out.status.success(),
        "cuobjdump failed on {}: {}",
        cubin.display(),
        String::from_utf8_lossy(&out.stderr)
    );
    fs::write(dest_dir.join(format!("{stem}.sass")), &out.stdout).expect("write sass");
}

/// Rewrites every `; ModuleID = '<path>'` comment to the path's final
/// component. `opt` stamps the absolute path of its input file there, which
/// would otherwise commit the checkout location of whoever took the snapshot
/// and make two snapshots of identical IR differ by machine.
fn relative_module_id(ir: &str) -> String {
    let mut out = String::with_capacity(ir.len());
    for line in ir.split_inclusive('\n') {
        let body = line.trim_end_matches(['\n', '\r']);
        let id = body
            .strip_prefix("; ModuleID = '")
            .and_then(|r| r.strip_suffix('\''));
        match id {
            Some(path) => {
                let base = path.rsplit('/').next().unwrap_or(path);
                out.push_str(&format!("; ModuleID = '{base}'"));
                out.push_str(&line[body.len()..]);
            }
            None => out.push_str(line),
        }
    }
    out
}

#[rustfmt::skip]
fn format_counts_table(title: &str, oxide: &OpcodeCounts, nvcc: &OpcodeCounts) -> String {
    format!(
        "{title}\nclass        oxide   nvcc\nglobal_ld  {:>7} {:>6}\nglobal_st  {:>7} {:>6}\nlocal_ld   {:>7} {:>6}\nlocal_st   {:>7} {:>6}\nshared_ld  {:>7} {:>6}\nshared_st  {:>7} {:>6}\nshfl       {:>7} {:>6}\nfma        {:>7} {:>6}\nfmul_fadd  {:>7} {:>6}\nint_ops    {:>7} {:>6}\nbra_cond   {:>7} {:>6}\nbra_uncond {:>7} {:>6}\nbarriers   {:>7} {:>6}\ntotal      {:>7} {:>6}\n",
        oxide.global_ld, nvcc.global_ld,
        oxide.global_st, nvcc.global_st,
        oxide.local_ld, nvcc.local_ld,
        oxide.local_st, nvcc.local_st,
        oxide.shared_ld, nvcc.shared_ld,
        oxide.shared_st, nvcc.shared_st,
        oxide.shfl, nvcc.shfl,
        oxide.fma, nvcc.fma,
        oxide.fmul_fadd, nvcc.fmul_fadd,
        oxide.int_ops, nvcc.int_ops,
        oxide.bra_cond, nvcc.bra_cond,
        oxide.bra_uncond, nvcc.bra_uncond,
        oxide.barriers, nvcc.barriers,
        oxide.total, nvcc.total,
    )
}

/// One (stem, precision) key's oxide and nvcc counts, either side possibly
/// missing when only one compiler's PTX has that entry.
type PairedCounts<'a> = (Option<&'a OpcodeCounts>, Option<&'a OpcodeCounts>);

/// Pairs oxide and nvcc per-`.visible .entry` counts by (stem, precision)
/// (spec §8.2: oxide `<fn>_ptx_name::<T>()` symbols against nvcc's
/// `<fn>_<T::NAME>`) and renders one row-block per pair, in (stem,
/// precision) order, followed by any entry that had no counterpart on the
/// other side (rendered against a zeroed `OpcodeCounts`).
fn per_entry_tables(oxide_entries: &[EntryCounts], nvcc_entries: &[EntryCounts]) -> String {
    let mut paired: BTreeMap<(&str, &str), PairedCounts> = BTreeMap::new();
    for e in oxide_entries {
        let slot = &mut paired.entry((e.stem.as_str(), e.precision)).or_default().0;
        assert!(
            slot.is_none(),
            "duplicate entry key {} {} on oxide side ({})",
            e.stem,
            e.precision,
            e.name
        );
        *slot = Some(&e.counts);
    }
    for e in nvcc_entries {
        let slot = &mut paired.entry((e.stem.as_str(), e.precision)).or_default().1;
        assert!(
            slot.is_none(),
            "duplicate entry key {} {} on nvcc side ({})",
            e.stem,
            e.precision,
            e.name
        );
        *slot = Some(&e.counts);
    }
    let mut out = String::new();
    for ((stem, precision), (ox, nv)) in &paired {
        let zero = OpcodeCounts::default();
        if ox.is_none() || nv.is_none() {
            eprintln!(
                "warning: no {} counterpart for {stem} {precision}",
                if ox.is_none() { "oxide" } else { "nvcc" }
            );
        }
        out.push_str(&format_counts_table(
            &format!("{stem} {precision}"),
            ox.unwrap_or(&zero),
            nv.unwrap_or(&zero),
        ));
        out.push('\n');
    }
    out
}

/// `cargo oxide pipeline` writes the concrete (non-generic) kernels of the
/// `oxnum` library to `oxnum.ptx` at the workspace root, not to
/// `<rung>.ptx`. That file is part of a rung's snapshot exactly when the rung
/// launches one of those entries, which shows as an nvcc twin of the same stem.
fn library_entries_used(lib: &[EntryCounts], nvcc: &[EntryCounts]) -> bool {
    lib.iter().any(|l| nvcc.iter().any(|n| n.stem == l.stem))
}

fn main() {
    let argv: Vec<String> = std::env::args().skip(1).collect();
    let Some(rung) = argv.first().cloned() else {
        eprintln!("usage: snapshot <rung> [--unchecked]");
        std::process::exit(1);
    };
    let unchecked = argv.iter().any(|a| a == "--unchecked");

    let rev = common::report::cuda_oxide_rev();
    let short = &rev[..rev.len().min(10)];
    let dir_name = if unchecked {
        format!("{short}-unchecked")
    } else {
        short.to_string()
    };
    let dest = Path::new("results")
        .join("codegen")
        .join(&rung)
        .join(&dir_name);
    fs::create_dir_all(&dest).expect("mkdir");

    // cargo oxide pipeline, run from <rung>/, writes its artifacts at the
    // workspace root -- not inside <rung>/.
    for (ext, oxide_name) in [
        ("ll", "oxide.ll"),
        ("linked.opt.ll", "oxide.opt.ll"),
        ("ptx", "oxide.ptx"),
    ] {
        let src = Path::new(&format!("{rung}.{ext}")).to_path_buf();
        if !src.exists() {
            panic!(
                "{} missing; run `cd {rung} && cargo oxide pipeline --arch {}` (or `just snapshot {rung}` / `just snapshot-unchecked {rung}`) first -- it writes to the workspace root",
                src.display(),
                common::ARCH
            );
        }
        if ext == "ptx" {
            fs::copy(&src, dest.join(oxide_name)).expect("copy");
        } else {
            let ir = fs::read_to_string(&src).expect("read IR");
            fs::write(dest.join(oxide_name), relative_module_id(&ir)).expect("write IR");
        }
    }
    let ref_ptx = find_ref_ptx(&rung).unwrap_or_else(|| {
        panic!(
            "nvcc ref.ptx not found under target/; run `cd {rung} && cargo oxide pipeline --arch {}` (or `just snapshot {rung}`) first",
            common::ARCH
        )
    });
    fs::copy(&ref_ptx, dest.join("nvcc.ptx")).expect("copy nvcc ptx");

    sass(&dest.join("oxide.ptx"), &dest, "oxide");
    sass(&dest.join("nvcc.ptx"), &dest, "nvcc");

    let ox = fs::read_to_string(dest.join("oxide.ptx")).expect("read oxide.ptx");
    let nv = fs::read_to_string(dest.join("nvcc.ptx")).expect("read nvcc.ptx");
    fs::write(dest.join("oxide.norm.ptx"), normalize_ptx(&ox)).expect("write oxide.norm.ptx");
    fs::write(dest.join("nvcc.norm.ptx"), normalize_ptx(&nv)).expect("write nvcc.norm.ptx");

    let oxide_sass = fs::read_to_string(dest.join("oxide.sass")).expect("read oxide.sass");
    let nvcc_sass = fs::read_to_string(dest.join("nvcc.sass")).expect("read nvcc.sass");
    fs::write(dest.join("oxide.norm.sass"), normalize_sass(&oxide_sass))
        .expect("write oxide.norm.sass");
    fs::write(dest.join("nvcc.norm.sass"), normalize_sass(&nvcc_sass))
        .expect("write nvcc.norm.sass");

    let mut oxide_entries = opcode_counts_per_entry(&ox);
    let nvcc_entries = opcode_counts_per_entry(&nv);

    // The library's concrete kernels, from the same pipeline run (it rebuilds
    // `oxnum` whenever the indexing mode changes, so the file is this mode's).
    let lib_names = [
        "oxide.lib.ptx",
        "oxide.lib.norm.ptx",
        "oxide.lib.sass",
        "oxide.lib.norm.sass",
    ];
    let lib_ptx = fs::read_to_string("oxnum.ptx").unwrap_or_default();
    let lib_entries = opcode_counts_per_entry(&lib_ptx);
    let mut ox_all = ox.clone();
    if library_entries_used(&lib_entries, &nvcc_entries) {
        fs::write(dest.join("oxide.lib.ptx"), &lib_ptx).expect("write oxide.lib.ptx");
        fs::write(dest.join("oxide.lib.norm.ptx"), normalize_ptx(&lib_ptx))
            .expect("write oxide.lib.norm.ptx");
        sass(&dest.join("oxide.lib.ptx"), &dest, "oxide.lib");
        let lib_sass =
            fs::read_to_string(dest.join("oxide.lib.sass")).expect("read oxide.lib.sass");
        fs::write(dest.join("oxide.lib.norm.sass"), normalize_sass(&lib_sass))
            .expect("write oxide.lib.norm.sass");
        oxide_entries.extend(lib_entries);
        ox_all.push('\n');
        ox_all.push_str(&lib_ptx);
    } else {
        for name in lib_names {
            let _ = fs::remove_file(dest.join(name));
        }
    }
    let entry_table = per_entry_tables(&oxide_entries, &nvcc_entries);

    let (co, cn) = (opcode_counts(&ox_all), opcode_counts(&nv));
    let module_table = format_counts_table("module-wide totals", &co, &cn);

    let table = format!("{entry_table}{module_table}");
    fs::write(dest.join("counts.txt"), &table).expect("write counts.txt");
    print!("{table}");
    println!("snapshot written to {}", dest.display());
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn module_id_keeps_only_the_file_name() {
        let ir = "; ModuleID = '/a/b/saxpy.linked.ll'\nsource_filename = \"llvm-link\"\n";
        assert_eq!(
            relative_module_id(ir),
            "; ModuleID = 'saxpy.linked.ll'\nsource_filename = \"llvm-link\"\n"
        );
        let plain = "; ModuleID = 'builtin.module'\ndefine void @f() {\n";
        assert_eq!(relative_module_id(plain), plain);
    }

    #[test]
    fn library_ptx_is_included_only_when_the_rung_launches_its_entries() {
        let e = |stem: &str| EntryCounts {
            name: format!("{stem}_f32"),
            stem: stem.into(),
            precision: "f32",
            counts: OpcodeCounts::default(),
        };
        let lib = [
            e("dot_partials"),
            e("dot_partials_unchecked"),
            e("sum_partials"),
        ];
        // reduce and cg declare nvcc twins of library entries; saxpy does not.
        assert!(library_entries_used(&lib, &[e("copy"), e("sum_partials")]));
        assert!(!library_entries_used(&lib, &[e("copy"), e("axpy")]));
        assert!(!library_entries_used(&[], &[e("dot_partials")]));
    }
    #[test]
    #[should_panic(expected = "duplicate entry key")]
    fn per_entry_tables_rejects_duplicate_keys() {
        let e = |n: &str| EntryCounts {
            name: n.into(),
            stem: "dot".into(),
            precision: "f32",
            counts: OpcodeCounts::default(),
        };
        per_entry_tables(&[e("a"), e("b")], &[]);
    }
}
