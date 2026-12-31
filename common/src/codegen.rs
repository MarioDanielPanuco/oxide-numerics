//! Spec §8 steps 1–2: snapshot both compilers' PTX and SASS, normalize away
//! renaming noise, and count opcode classes side by side, per kernel and
//! module-wide.

#[derive(Debug, Default, Clone, PartialEq, Eq)]
pub struct OpcodeCounts {
    pub global_ld: usize,
    pub global_st: usize,
    pub local_ld: usize,
    pub local_st: usize,
    pub shared_ld: usize,
    pub shared_st: usize,
    pub shfl: usize,
    pub fma: usize,
    pub fmul_fadd: usize,
    pub int_ops: usize,
    /// Predicated `@%p bra` (data-dependent: bounds checks, `Option` matches).
    pub bra_cond: usize,
    /// `bra.uni` or an unpredicated `bra` (control-flow structure, not data).
    pub bra_uncond: usize,
    pub barriers: usize,
    pub total: usize,
}

fn replace_numbered(line: &str, prefix: &str) -> String {
    // Replace every occurrence of `<prefix><digits>` with `<prefix>`, but only
    // where the prefix starts a token: the byte before it must not be an
    // identifier character. Otherwise the `R` inside `R2UR` or the `P` inside
    // `P2R` would be taken for a register and the mnemonic mangled.
    let mut out = String::with_capacity(line.len());
    let mut rest = line;
    let mut consumed = 0usize;
    while let Some(pos) = rest.find(prefix) {
        let abs = consumed + pos;
        let at_boundary = abs == 0
            || !line.as_bytes()[abs - 1].is_ascii_alphanumeric()
                && line.as_bytes()[abs - 1] != b'_';
        out.push_str(&rest[..pos + prefix.len()]);
        rest = &rest[pos + prefix.len()..];
        consumed = abs + prefix.len();
        if at_boundary {
            let digits = rest.chars().take_while(|c| c.is_ascii_digit()).count();
            // A register number ends at a boundary too: `R2UR` is a mnemonic
            // whose digit is followed by more identifier characters.
            let ends_token = rest[digits..]
                .chars()
                .next()
                .is_none_or(|c| !c.is_ascii_alphanumeric() && c != '_');
            if digits > 0 && ends_token {
                rest = &rest[digits..];
                consumed += digits;
            }
        }
    }
    out.push_str(rest);
    out
}

pub fn normalize_ptx(src: &str) -> String {
    let mut out = String::new();
    for raw in src.lines() {
        let line = match raw.find("//") {
            Some(i) => &raw[..i],
            None => raw,
        };
        let t = line.trim();
        if t.is_empty() || t.starts_with(".loc") || t.starts_with(".file") {
            continue;
        }
        // Order matters: %rd before %r, %fd before %f.
        let mut l = t.to_string();
        for p in ["%rd", "%r", "%fd", "%f", "%p"] {
            l = replace_numbered(&l, p);
        }
        // Labels: $L__BB<d>_<d> -> $L
        while let Some(pos) = l.find("$L__BB") {
            let tail = &l[pos + 6..];
            let n = tail
                .chars()
                .take_while(|c| c.is_ascii_digit() || *c == '_')
                .count();
            l.replace_range(pos..pos + 6 + n, "$L");
        }
        out.push_str(&l);
        out.push('\n');
    }
    out
}

/// Strips blank and comment-only lines, the leading `/*addr*/` program-counter
/// column and the trailing `/* <hex encoding> */` column that
/// `cuobjdump --dump-sass` prints (each instruction's second encoding word is
/// its own otherwise-blank line, so it disappears entirely), and replaces
/// register numbers (`R\d+`, `UR\d+`, `P\d+`, `UP\d+` -> bare prefixes; the
/// special names `RZ`/`URZ`/`PT`/`UPT` are left alone since no digits follow
/// them) and `.L_x_\d+` branch-target labels (-> `.L`), so `diff` shows
/// instruction-mix differences rather than renaming or PC-offset drift.
pub fn normalize_sass(src: &str) -> String {
    let mut out = String::new();
    for raw in src.lines() {
        let mut t = raw.trim();
        // Leading "/*0000*/" PC column: hex digits only inside the comment.
        if let Some(rest) = t.strip_prefix("/*")
            && let Some(end) = rest.find("*/")
            && !rest[..end].is_empty()
            && rest[..end].chars().all(|c| c.is_ascii_hexdigit())
        {
            t = rest[end + 2..].trim_start();
        }
        // Trailing "/* 0x... */" encoding column, when it is the last thing
        // on the line (an instruction's operands never end in a comment).
        if let Some(start) = t.rfind("/*")
            && let Some(rel_end) = t[start..].find("*/")
            && start + rel_end + 2 == t.len()
            && t[start + 2..start + rel_end].trim().starts_with("0x")
        {
            t = t[..start].trim_end();
        }
        if t.is_empty() || t.starts_with("//") {
            continue;
        }
        let mut l = t.to_string();
        // One pass per register class; `replace_numbered` only touches a
        // prefix+digits run that is a whole token, so `R2UR`/`P2R` survive.
        for p in ["UR", "UP", "R", "P"] {
            l = replace_numbered(&l, p);
        }
        while let Some(pos) = l.find(".L_x_") {
            let tail = &l[pos + 5..];
            let n = tail.chars().take_while(|c| c.is_ascii_digit()).count();
            l.replace_range(pos..pos + 5 + n, ".L");
        }
        out.push_str(&l);
        out.push('\n');
    }
    out
}

/// Integer arithmetic/logic/compare ops — index and address computation:
/// `add`, `sub`, `mul`, `mad`, `div`, `rem`, `and`, `or`, `xor`, `not`,
/// `shl`, `shr`, `min`, `max`, `neg`, `setp`, `cvt`, whose type suffix (the
/// last `.`-separated one; for `cvt` the destination type, which comes first
/// after any rounding/saturation modifier) is a signed/unsigned/bit-width integer type
/// (`s8/16/32/64`, `u8/16/32/64`, `b8/16/32/64`) rather than a float type
/// (`f16/f32/f64`). Loads, stores, branches, barriers, shuffles, and `mov`
/// are excluded even when integer-typed: they are counted, or deliberately
/// not counted, elsewhere.
fn is_int_op(op: &str) -> bool {
    const INT_MNEMONICS: &[&str] = &[
        "add", "sub", "mul", "mad", "div", "rem", "and", "or", "xor", "not", "shl", "shr", "min",
        "max", "neg", "setp", "cvt",
    ];
    let mut parts = op.split('.');
    let mnemonic = parts.next().unwrap_or("");
    if !INT_MNEMONICS.contains(&mnemonic) {
        return false;
    }
    if mnemonic == "cvt" {
        // `cvt.<rnd>.<sat>.<dst>.<src>`: the op produces its *destination*
        // type, so that is what decides integer-vs-float. Skip the rounding
        // and saturation modifiers that may precede it.
        return parts
            .find(|s| is_integer_type(s) || is_float_type(s))
            .is_some_and(is_integer_type);
    }
    op.rsplit('.').next().is_some_and(is_integer_type)
}

fn is_float_type(ty: &str) -> bool {
    matches!(ty, "f16" | "bf16" | "f32" | "f64")
}

fn is_integer_type(ty: &str) -> bool {
    let mut chars = ty.chars();
    match chars.next() {
        Some('s' | 'u' | 'b') => {
            let rest = chars.as_str();
            !rest.is_empty() && rest.chars().all(|c| c.is_ascii_digit())
        }
        _ => false,
    }
}

pub fn opcode_counts(ptx: &str) -> OpcodeCounts {
    let mut c = OpcodeCounts::default();
    for raw in ptx.lines() {
        let t = raw.trim();
        if t.is_empty()
            || t.starts_with('.')
            || t.starts_with('/')
            || t.starts_with('$')
            || t.starts_with('{')
            || t.starts_with('}')
            || t.starts_with('(')
            || t.starts_with(')')
        {
            continue;
        }
        let predicated = t.starts_with('@');
        let op = if predicated {
            t.split_whitespace().nth(1).unwrap_or("")
        } else {
            t.split_whitespace().next().unwrap_or("")
        };
        c.total += 1;
        if op.starts_with("ld.global") {
            c.global_ld += 1;
        } else if op.starts_with("st.global") {
            c.global_st += 1;
        } else if op.starts_with("ld.local") {
            c.local_ld += 1;
        } else if op.starts_with("st.local") {
            c.local_st += 1;
        } else if op.starts_with("ld.shared") {
            c.shared_ld += 1;
        } else if op.starts_with("st.shared") {
            c.shared_st += 1;
        } else if op.starts_with("shfl") {
            c.shfl += 1;
        } else if op.starts_with("fma.") {
            c.fma += 1;
        } else if op.starts_with("mul.f")
            || op.starts_with("add.f")
            || op.starts_with("mul.rn.f")
            || op.starts_with("add.rn.f")
        {
            c.fmul_fadd += 1;
        } else if op.starts_with("bra") {
            if predicated {
                c.bra_cond += 1;
            } else {
                c.bra_uncond += 1;
            }
        } else if op.starts_with("bar.") || op.starts_with("barrier") {
            c.barriers += 1;
        } else if is_int_op(op) {
            c.int_ops += 1;
        }
    }
    c
}

/// One `.visible .entry`'s opcode counts, plus the (stem, precision) key
/// (spec §8.2) that pairs it with its counterpart on the other side.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct EntryCounts {
    pub name: String,
    pub stem: String,
    pub precision: &'static str,
    pub counts: OpcodeCounts,
}

/// Extracts the entry name from a `.visible .entry <name>(` (or bare
/// `.entry <name>(`) header line.
fn entry_name(header: &str) -> Option<String> {
    let rest = header
        .strip_prefix(".visible .entry")
        .or_else(|| header.strip_prefix(".entry"))?
        .trim_start();
    let name: String = rest
        .chars()
        .take_while(|c| !c.is_whitespace() && *c != '(')
        .collect();
    (!name.is_empty()).then_some(name)
}

/// Splits `ptx` into its `.visible .entry` bodies via a balanced-brace scan
/// (so a nested block-scope brace inside one entry doesn't end it early) and
/// returns [`opcode_counts`] for each, in file order. The sum over the
/// returned entries need not equal [`opcode_counts`] on the whole file: any
/// `.func` bodies (not `.entry`) are not represented here.
pub fn opcode_counts_per_entry(ptx: &str) -> Vec<EntryCounts> {
    let lines: Vec<&str> = ptx.lines().collect();
    let mut out = Vec::new();
    let mut i = 0;
    while i < lines.len() {
        let t = lines[i].trim();
        let Some(name) = entry_name(t) else {
            i += 1;
            continue;
        };
        let mut depth = 0i32;
        let mut started = false;
        let mut body = String::new();
        let mut j = i;
        while j < lines.len() {
            let line = lines[j];
            for ch in line.chars() {
                match ch {
                    '{' => {
                        depth += 1;
                        started = true;
                    }
                    '}' => depth -= 1,
                    _ => {}
                }
            }
            if started {
                body.push_str(line);
                body.push('\n');
            }
            let done = started && depth == 0;
            j += 1;
            if done {
                break;
            }
        }
        let (stem, precision) = entry_stem_and_precision(&name, &body);
        out.push(EntryCounts {
            name,
            stem,
            precision,
            counts: opcode_counts(&body),
        });
        i = j;
    }
    out
}

/// Whether any `ld.global`/`st.global` instruction in `body` moves a 64-bit
/// value (`ld.global.b64`/`.f64`/`.u64`/`.s64`, and likewise for `st`).
/// cuda-oxide's `copy<T>` erases `T` from its PTX signature entirely (both
/// params are untyped `.u64` pointers, spec §5.2's `DisjointSlice`), so
/// there is no `.f64`/`.f32` anywhere in the entry -- but the one load and
/// one store it does emit are still sized to `sizeof(T)`, which is what
/// this looks at. Scoped to `ld.global`/`st.global` specifically (the same
/// prefixes [`opcode_counts`] classifies) so it never matches an unrelated
/// 64-bit width on address arithmetic (`ld.param.b64`, `cvta...u64`,
/// `shl.b64`, all pointer/index plumbing, not the element being moved).
fn has_64bit_global_access(body: &str) -> bool {
    body.lines().any(|line| {
        let op = line.split_whitespace().next().unwrap_or("");
        (op.starts_with("ld.global") || op.starts_with("st.global")) && op.contains("64")
    })
}

/// Recovers `(stem, precision)` for a PTX entry so an oxide `<fn>_ptx_name`
/// symbol (a cuda-oxide `_TID_<hash>` name, no precision in the name itself)
/// can be paired against nvcc's `<fn>_<precision>` name by the kernel's own
/// stem and precision (spec §8.2). nvcc names carry precision in the suffix;
/// oxide's don't, so precision is read off the entry body: cuda-oxide (rev
/// 26754ae5) puts every value, float or integer, in the generic `%r`/`%rd`
/// register classes (never nvcc's float-specific `%f`/`%fd`), so the
/// register name can't tell f32 from f64. Where a `.f64` type suffix
/// survives (a `.param .f64 ..._param_0` alpha parameter, or `fma.rn.f64`)
/// that settles it; where `T` is erased entirely (`copy<T>`'s untyped
/// pointer params) the width of its one global load/store does instead.
pub fn entry_stem_and_precision(name: &str, body: &str) -> (String, &'static str) {
    if let Some(stem) = name.strip_suffix("_f64") {
        return (stem.to_string(), "f64");
    }
    if let Some(stem) = name.strip_suffix("_f32") {
        return (stem.to_string(), "f32");
    }
    let stem = name.split("_TID_").next().unwrap_or(name);
    // A monomorphic oxide entry (`dot_partials_f32`) carries its precision in
    // the stem itself, ahead of the `_TID_` hash; that beats the body heuristic.
    if let Some(s) = stem.strip_suffix("_f64") {
        return (s.to_string(), "f64");
    }
    if let Some(s) = stem.strip_suffix("_f32") {
        return (s.to_string(), "f32");
    }
    let stem = stem.to_string();
    let precision = if body.contains(".f64") || has_64bit_global_access(body) {
        "f64"
    } else {
        "f32"
    };
    (stem, precision)
}

#[cfg(test)]
mod tests {

    #[test]
    fn oxide_monomorphic_entry_pairs_by_suffix_before_tid() {
        assert_eq!(
            entry_stem_and_precision("dot_partials_f64_TID_0123", ""),
            ("dot_partials".to_string(), "f64")
        );
        assert_eq!(
            entry_stem_and_precision("dot_partials_f32_TID_0123", ".f64 nothing"),
            ("dot_partials".to_string(), "f32")
        );
    }

    #[test]
    fn cvt_to_float_is_not_an_int_op() {
        assert!(!is_int_op("cvt.rn.f32.s32"));
    }

    #[test]
    fn cvt_to_int_is_an_int_op() {
        assert!(is_int_op("cvt.u64.u32"));
        assert!(is_int_op("cvt.rzi.s32.f32"));
    }

    #[test]
    fn non_cvt_ops_still_key_on_last_suffix() {
        assert!(is_int_op("mad.lo.s32"));
        assert!(!is_int_op("add.f32"));
    }

    #[test]
    fn normalize_sass_leaves_mnemonics_with_embedded_register_letters_alone() {
        let n = normalize_sass(
            "        /*0010*/  R2UR UR4, R3 ;   /* 0x0 */\n        /*0020*/  P2R R0, PR, RZ, 0x1 ;   /* 0x0 */\n",
        );
        assert!(n.contains("R2UR UR"), "{n}");
        assert!(n.contains("P2R R"), "{n}");
        assert!(
            !n.contains("R2UR UR4"),
            "operands must still be renumbered: {n}"
        );
    }
    use super::*;

    const PTX: &str = "\
\t.loc\t1 12 0
\tld.global.b32 \t%r8, [%rd18];   // load x
\tld.global.b32 \t%r9, [%rd19];
\tfma.rn.f32 \t%f3, %f1, %f2, %f4;
\tst.global.b32 \t[%rd3], %r10;
\t@%p12 bra \t$L__BB0_4;
$L__BB0_4:
\tret;
";

    #[test]
    fn normalize_strips_comments_locs_and_numbers() {
        let n = normalize_ptx(PTX);
        assert!(!n.contains(".loc"));
        assert!(!n.contains("// load x"));
        assert!(n.contains("ld.global.b32 \t%r, [%rd];"));
        assert!(n.contains("fma.rn.f32 \t%f, %f, %f, %f;"));
        assert!(n.contains("@%p bra \t$L;"));
        assert!(n.contains("$L:"));
    }

    #[test]
    fn counts_classes() {
        let c = opcode_counts(PTX);
        assert_eq!(c.global_ld, 2);
        assert_eq!(c.global_st, 1);
        assert_eq!(c.fma, 1);
        assert_eq!(c.bra_cond, 1);
        assert_eq!(c.bra_uncond, 0);
        assert_eq!(c.local_ld + c.local_st, 0);
        assert_eq!(c.total, 6); // ld, ld, fma, st, bra, ret
    }

    #[test]
    fn bra_split_separates_predicated_from_unconditional() {
        let ptx = "\
\t@%p1 bra \t$L__BB0_2;
\tbra.uni \t$L__BB0_3;
\tbra \t$L__BB0_4;
";
        let c = opcode_counts(ptx);
        assert_eq!(c.bra_cond, 1);
        assert_eq!(c.bra_uncond, 2);
    }

    #[test]
    fn int_ops_counts_integer_typed_arithmetic_and_compares_only() {
        let ptx = "\
\tmad.lo.s32 \t%r1, %r2, %r3, %r4;
\tsetp.lt.s32 \t%p1, %r1, %r5;
\tmul.wide.u32 \t%rd1, %r1, %r2;
\tshl.b64 \t%rd2, %rd1, 2;
\tcvt.s64.s32 \t%rd3, %r1;
\tadd.f32 \t%f1, %f2, %f3;
\tmov.u32 \t%r6, %tid.x;
\tld.global.f32 \t%f4, [%rd1];
";
        let c = opcode_counts(ptx);
        assert_eq!(c.int_ops, 5); // mad, setp, mul.wide, shl, cvt
        assert_eq!(c.fmul_fadd, 1); // add.f32 only
        assert_eq!(c.global_ld, 1);
        assert_eq!(c.total, 8);
    }

    #[test]
    fn normalize_sass_strips_pc_and_encoding_and_renumbers_registers() {
        let sass = "\
        /*0000*/                   LDC R1, c[0x0][0x37c] ;                       /* 0x0000df00ff017b82 */
                                                                                 /* 0x000ff00000000800 */
        /*0080*/                   UISETP.NE.U32.AND UP0, UPT, UR6, 0x1, UPT ;   /* 0x000000010600788c */
                                                                                 /* 0x004fce000bf05070 */
        /*0140*/               @P0 EXIT ;                                        /* 0x000000000000094d */
                                                                                 /* 0x000fea0003800000 */
.L_x_12:
\tBRA .L_x_12;
";
        let n = normalize_sass(sass);
        assert!(!n.contains("/*"));
        assert!(!n.contains("0x0000df00ff017b82"));
        assert!(n.contains("LDC R, c[0x0][0x37c] ;"));
        assert!(n.contains("UISETP.NE.U32.AND UP, UPT, UR, 0x1, UPT ;"));
        assert!(n.contains("@P EXIT ;"));
        assert!(n.contains(".L:"));
        assert!(n.contains("BRA .L;"));
        assert_eq!(n.lines().count(), 5); // the two pure-encoding lines vanish
    }

    #[test]
    fn normalize_sass_drops_blank_and_comment_only_lines() {
        let sass = "\n   \n// a comment\n\tLDC R1, c[0x0][0x0] ;\n";
        let n = normalize_sass(sass);
        assert_eq!(n.trim(), "LDC R, c[0x0][0x0] ;");
    }

    #[test]
    fn per_entry_splits_two_kernels_and_sums_to_module_total() {
        let ptx = "\
.visible .entry saxpy_f32(
\t.param .u64 saxpy_f32_param_0
)
{
\tld.global.f32 \t%f1, [%rd1];
\tst.global.f32 \t[%rd2], %f1;
\tret;
}

.visible .entry copy_f32(
\t.param .u64 copy_f32_param_0
)
{
\tld.global.f32 \t%f1, [%rd1];
\tld.global.f32 \t%f2, [%rd2];
\tst.global.f32 \t[%rd3], %f1;
\tret;
}
";
        let entries = opcode_counts_per_entry(ptx);
        assert_eq!(entries.len(), 2);
        assert_eq!(entries[0].name, "saxpy_f32");
        assert_eq!(entries[0].counts.global_ld, 1);
        assert_eq!(entries[0].counts.global_st, 1);
        assert_eq!(entries[1].name, "copy_f32");
        assert_eq!(entries[1].counts.global_ld, 2);
        assert_eq!(entries[1].counts.global_st, 1);
        let whole = opcode_counts(ptx);
        let sum_ld: usize = entries.iter().map(|e| e.counts.global_ld).sum();
        let sum_st: usize = entries.iter().map(|e| e.counts.global_st).sum();
        assert_eq!(sum_ld, whole.global_ld);
        assert_eq!(sum_st, whole.global_st);
    }

    #[test]
    fn entry_stem_and_precision_reads_nvcc_suffix_and_oxide_type_suffix() {
        assert_eq!(
            entry_stem_and_precision("saxpy_f32", ""),
            ("saxpy".to_string(), "f32")
        );
        assert_eq!(
            entry_stem_and_precision("copy_f64", ""),
            ("copy".to_string(), "f64")
        );
        // cuda-oxide (rev 26754ae5) puts every value in the generic
        // %r/%rd register classes regardless of precision -- only the
        // `.param .fNN` line and any `fma.rn.fNN` carry the type suffix.
        assert_eq!(
            entry_stem_and_precision(
                "saxpy_TID_71d9126628295b78ccb041d626fb2b1f",
                "\t.param .f32 saxpy_TID_..._param_0,\n\tfma.rn.f32 \t%r11, %r1, %r9, %r10;\n"
            ),
            ("saxpy".to_string(), "f32")
        );
        assert_eq!(
            entry_stem_and_precision(
                "saxpy_TID_b1cae1a34ed6bc8e1a21e95c5febff90",
                "\t.param .f64 saxpy_TID_..._param_0,\n\tfma.rn.f64 \t%rd19, %rd3, %rd17, %rd18;\n"
            ),
            ("saxpy".to_string(), "f64")
        );
        // copy<T>'s PTX signature is type-erased entirely (untyped .u64
        // pointer params, no .fNN anywhere); only its one load/store's bit
        // width gives T away. Pointer/index plumbing (ld.param.b64,
        // cvta...u64, shl.b64) must NOT be mistaken for it.
        assert_eq!(
            entry_stem_and_precision(
                "copy_TID_47c9ec0e6a315bd5f0194a08d406facb",
                "\tld.param.b64 \t%rd4, [copy_TID_..._param_0];\n\
                 \tcvta.to.global.u64 \t%rd1, %rd4;\n\
                 \tshl.b64 \t%rd12, %rd11, 2;\n\
                 \tld.global.b32 \t%r8, [%rd15];\n\
                 \tst.global.b32 \t[%rd2], %r8;\n"
            ),
            ("copy".to_string(), "f32")
        );
        assert_eq!(
            entry_stem_and_precision(
                "copy_TID_065123fa2f3300023583a71ec93dbdd4",
                "\tld.param.b64 \t%rd4, [copy_TID_..._param_0];\n\
                 \tcvta.to.global.u64 \t%rd1, %rd4;\n\
                 \tshl.b64 \t%rd12, %rd11, 3;\n\
                 \tld.global.b64 \t%rd16, [%rd15];\n\
                 \tst.global.b64 \t[%rd2], %rd16;\n"
            ),
            ("copy".to_string(), "f64")
        );
    }
}
