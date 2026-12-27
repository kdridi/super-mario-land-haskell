#!/usr/bin/env python3
"""Statement by statement, is the assembly written by the Haskell sources the assembly of the RGBDS reference project?

  python tests/reference_equivalence.py REFERENCE_DIR        (after `python build.py`)

REFERENCE_DIR is a checkout of the RGBDS project this one was migrated from; it is only read. This is a check of the
migration, not a part of the build. For each source file of the reference, its labels, instructions and data
statements are compared in order with those of build/hs/gen/src; macros of the reference are expanded first. The
comparison ignores spelling: case of mnemonics, number bases, blanks, parentheses, `and x` for `and a, x`, `db` alone
for `ds 1`, `:` for `::`. Because parentheses are ignored, it does not prove that expressions group the same way: the
byte-identical image does. Named constants are compared as sets (name and value), per file and for the include files;
the character map is not compared here.
Writes build/reference_equivalence.tsv: reference file and line, Haskell file and line, statement.
"""
import pathlib, re, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
GEN = ROOT / "build" / "hs" / "gen"
ALU = {"add", "adc", "sub", "sbc", "and", "xor", "or", "cp"}
TOKEN = re.compile(r'"(?:[^"\\]|\\.)*"|\'(?:[^\'\\]|\\.)\'|\$[0-9A-Fa-f]+|%[01]+|[A-Za-z_.][\w.]*|\d+|\S')


def norm_expr(text):
    out = []
    for t in TOKEN.findall(text):
        if t in "()": continue
        if t[0] == "$": t = str(int(t[1:], 16))
        elif t[0] == "%": t = str(int(t[1:], 2))
        elif t.isdigit(): t = str(int(t))
        out.append(t)
    return "".join(out).replace("[hli]", "[hl+]").replace("[hld]", "[hl-]")


def split_comment(line):
    quote = None
    for i, ch in enumerate(line):
        if quote:
            if ch == quote: quote = None
        elif ch in "\"'": quote = ch
        elif ch == ";": return line[:i].rstrip(), line[i + 1:].strip()
    return line.rstrip(), ""


def norm_statement(text):
    word, _, rest = text.partition(" ")
    low = word.lower()
    if word == "SECTION": return "SECTION " + norm_expr(rest)
    if word == "ASSERT": return "ASSERT " + norm_expr(rest)
    if low == "db" and not rest.strip(): return "ds 1"
    rest = norm_expr(rest)
    if low in ALU and "," not in rest: rest = "a," + rest
    return (low + " " + rest).strip()


def statements(path, macros):
    """[(line number, normalized statement, comment)], and {constant: value}."""
    out, consts = [], {}
    for n, raw in enumerate(path.read_text("utf-8").split("\n"), 1):
        code, comment = split_comment(raw)
        text = code.strip()
        if not text or text.startswith("INCLUDE") or text.startswith("IF ") or text == "ENDC": continue
        if text.startswith("DEF "):
            name, value = re.match(r"DEF\s+(\w+)\s+EQU\s+(.*)$", text).groups(); consts[name] = norm_expr(value); continue
        if raw[:1] not in " \t":
            m = re.match(r"^(\.?[A-Za-z_][\w]*)(::?)?\s*(.*)$", text)
            if m and not text.startswith("SECTION"):
                out.append((n, "LABEL " + m.group(1), comment))
                if not m.group(3): continue
                text = m.group(3)
        word = text.split()[0]
        if word in macros:
            args = [x.strip() for x in text[len(word):].split(",")]
            for body in macros[word]:
                for k, v in enumerate(args, 1): body = body.replace(f"\\{k}", v)
                out.append((n, norm_statement(body), comment))
            continue
        out.append((n, norm_statement(text), comment))
    return out, consts


def read_macros(path):
    macros, cur = {}, None
    for raw in path.read_text("utf-8").split("\n"):
        text = split_comment(raw)[0].strip()
        if text.startswith("MACRO "): cur = macros.setdefault(text.split()[1], [])
        elif text == "ENDM": cur = None
        elif cur is not None and text: cur.append(text)
    return macros


def main():
    ref = pathlib.Path(sys.argv[1]).resolve()
    macros = read_macros(ref / "src" / "include" / "macros.inc")
    rows, bad, total, instr = ["reference_file\treference_line\thaskell_place\tstatement"], 0, 0, 0
    ref_files = sorted(p for p in (ref / "src").rglob("*.asm"))
    gen_files = sorted(p.relative_to(GEN / "src").as_posix() for p in (GEN / "src").rglob("*.asm"))
    if [p.relative_to(ref / "src").as_posix() for p in ref_files] != gen_files:
        print("PROBLEM: the lists of source files differ"); bad += 1
    for p in ref_files:
        rel = p.relative_to(ref / "src").as_posix()
        a, ac = statements(p, macros)
        b, bc = statements(GEN / "src" / rel, {})
        if ac != bc: print(f"PROBLEM: {rel}: constants differ: {set(ac.items()) ^ set(bc.items())}"); bad += 1
        if len(a) != len(b): print(f"PROBLEM: {rel}: {len(a)} statements in the reference, {len(b)} from Haskell"); bad += 1
        for (n, s, _), (_, t, place) in zip(a, b):
            total += 1; instr += s.split()[0] not in ("LABEL", "SECTION", "ASSERT", "db", "dw", "ds")
            if s != t:
                bad += 1
                if bad < 20: print(f"PROBLEM: {rel}:{n}: {s!r} != {t!r} ({place})")
            rows.append(f"src/{rel}\t{n}\t{place}\t{s}")
    for p in sorted((ref / "src" / "include").glob("*.inc")):
        if p.name in ("game.inc", "charmap.inc", "macros.inc"): continue
        _, ac = statements(p, {})
        _, bc = statements(GEN / "include" / p.name, {})
        bc.pop(p.name.replace(".", "_").upper(), None)      # the include guard
        total += len(ac)
        if ac != bc: print(f"PROBLEM: {p.name}: constants differ: {sorted(set(ac.items()) ^ set(bc.items()))[:6]}"); bad += 1
    (ROOT / "build" / "reference_equivalence.tsv").write_text("\n".join(rows) + "\n", "utf-8", newline="\n")
    print(f"{len(ref_files)} source files, {total} statements and constants compared ({instr} instructions), {bad} differences")
    print("reference equivalence:", "FAILED" if bad else "OK")
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
