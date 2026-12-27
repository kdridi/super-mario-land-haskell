#!/usr/bin/env python3
"""One-time migration: RGBDS sources of the reference project -> Haskell modules of this project.

  python history/migration/asm2hs.py REFERENCE_DIR OUT_DIR

REFERENCE_DIR is a checkout of the RGBDS project (it is only read). OUT_DIR receives src/Game/**.hs. This script was
run once; since then the .hs files are the sources and are edited by hand. The build never calls this script and never
reads REFERENCE_DIR. Hand-written, not produced here: src/SM83*, Game/Common.hs, Game/Macros.hs, Game/Include.hs,
Game/Include/Charmap.hs, Main.hs.
"""
import pathlib, re, sys

REGS = {"a", "b", "c", "d", "e", "h", "l", "af", "bc", "de", "hl", "sp", "z", "nz", "nc"}
ZERO = {"nop", "rlca", "rrca", "rla", "rra", "daa", "cpl", "scf", "ccf", "halt", "stop", "di", "ei", "reti"}
ONE = {"inc", "dec", "push", "pop", "rst", "rlc", "rrc", "rl", "rr", "sla", "sra", "swap", "srl"}
ALU = {"add", "adc", "sub", "sbc", "and", "xor", "or", "cp"}
TWO = {"ld", "ldh", "bit", "res", "set"} | ALU
BRANCH = {"jp", "jr", "call", "ret"}
MACROS = {"BANK_ENTER": "bank_enter", "BANK_LEAVE": "bank_leave", "APPLY_ARC": "apply_arc"}
# Lower-case names that a routine binding must not take: the DSL vocabulary and the Haskell keywords.
RESERVED = REGS | ZERO | ONE | TWO | BRANCH | set(MACROS.values()) | set(
    "hli hld high low bank here str char label db dw ds dsFill assert equ charmap section sectionAt sourceFile "
    "sourceFileWith include source constants mapM_ case class data default deriving do else foreign if import in infix "
    "infixl infixr instance let module newtype of then type where pattern".split())
COMMENT_COL = 40

# ---------------------------------------------------------------- expressions

TOKEN = re.compile(r"""\s*(?:
    (?P<num>\$[0-9A-Fa-f]+|%[01]+|\d+)
  | (?P<id>[A-Za-z_.][A-Za-z0-9_.]*)
  | (?P<str>"(?:[^"\\]|\\.)*")
  | (?P<chr>'(?:[^'\\]|\\.)')
  | (?P<op><<|>>|==|!=|[-+*/%&|^~!@()\[\],])
)""", re.X)
PREC = [["=="], ["+", "-"], ["|", "^"], ["<<"], ["*"]]      # lowest first, as in rgbasm; only what the game uses
HSOP = {"+": "+", "-": "-", "*": "*", "|": ".|.", "^": ".^.", "<<": ".<<.", "==": ".==."}


def tokens(text):
    out, pos = [], 0
    text = text.strip()
    while pos < len(text):
        m = TOKEN.match(text, pos)
        if not m: raise ValueError(f"cannot read expression: {text!r} at {pos}")
        out.append((m.lastgroup, m.group(m.lastgroup))); pos = m.end()
    return out


class Parser:
    def __init__(self, text, refs):
        self.t, self.i, self.refs = tokens(text), 0, refs

    def peek(self): return self.t[self.i] if self.i < len(self.t) else (None, None)
    def take(self): self.i += 1; return self.t[self.i - 1]

    def expr(self, level=0):
        if level == len(PREC): return self.unary()
        node = self.expr(level + 1)
        while self.peek()[0] == "op" and self.peek()[1] in PREC[level]:
            o = self.take()[1]
            node = ("bin", o, node, self.expr(level + 1))
        return node

    def unary(self):
        kind, v = self.peek()
        if kind == "op" and v == "-": self.take(); return ("neg", self.unary())
        return self.atom()

    def atom(self):
        kind, v = self.take()
        if kind == "num": return ("num", v)
        if kind == "str": return ("str", v[1:-1])
        if kind == "chr": return ("chr", v[1:-1])
        if kind == "op" and v == "@": return ("here",)
        if kind == "op" and v == "(":
            n = self.expr(); assert self.take()[1] == ")"; return n
        if kind == "id":
            if v in ("HIGH", "LOW", "BANK") and self.peek()[1] == "(":
                self.take(); n = self.expr(); assert self.take()[1] == ")"; return ("fn", v.lower(), n)
            if v.lower() in REGS and v == v.lower(): return ("reg", v)
            if "." not in v: self.refs.add(v)
            return ("id", v)
        raise ValueError(f"unexpected {v!r}")


def hs_num(v):
    if v[0] == "$": return "0x" + v[1:]
    if v[0] == "%": return "0b" + v[1:]
    return v


def hs_string(s): return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def to_hs(n):
    """(text, atomic): atomic text can be a function argument without parentheses."""
    k = n[0]
    if k == "num": return hs_num(n[1]), True
    if k == "reg": return n[1], True
    if k == "id": return (hs_string(n[1]) if "." in n[1] else n[1]), True
    if k == "here": return "here", True
    if k == "str": return "str " + hs_string(n[1]), False
    if k == "chr": return "char '" + n[1] + "'", False
    if k == "fn": return n[1] + " " + arg(n[2]), False
    if k == "neg":
        t, at = to_hs(n[1])
        return ("-" + t, False) if at else ("negate " + arg(n[1]), False)
    if k == "bin":
        o, l, r = n[1], n[2], n[3]
        lt, lat = to_hs(l); rt, rat = to_hs(r)
        loose = l[0] == "bin" and (l[1] == o or (o in "+-" and l[1] in "+-*"))
        if not (lat or loose): lt = "(" + lt + ")"
        if not (rat or (r[0] == "bin" and o in "+-" and r[1] == "*")): rt = "(" + rt + ")"
        return f"{lt} {HSOP[o]} {rt}", False
    raise ValueError(n)


def arg(n):
    t, at = to_hs(n)
    return t if at else "(" + t + ")"


def split_operands(text):
    """Split at top-level commas; keep the blanks that follow each comma (tables are aligned by hand)."""
    parts, depth, quote, cur, i = [], 0, None, "", 0
    while i < len(text):
        ch = text[i]
        if quote:
            cur += ch
            if ch == "\\": cur += text[i + 1]; i += 1
            elif ch == quote: quote = None
        elif ch in "\"'": quote = ch; cur += ch
        elif ch in "([": depth += 1; cur += ch
        elif ch in ")]": depth -= 1; cur += ch
        elif ch == "," and depth == 0:
            j = i + 1
            while j < len(text) and text[j] == " ": j += 1
            parts.append((cur, text[i + 1:j])); cur = ""; i = j - 1
        else: cur += ch
        i += 1
    if cur.strip() or parts: parts.append((cur, ""))
    return [(p.strip(), gap + " " * (len(p) - len(p.rstrip()))) for p, gap in parts]


def operand(text, refs, in_list=False):
    text = text.strip()
    if text.startswith("[") and text.endswith("]"):
        inner = text[1:-1].strip()
        if inner in ("hl+", "hli"): return "[hli]"
        if inner in ("hl-", "hld"): return "[hld]"
        p = Parser(inner, refs); n = p.expr(); assert p.i == len(p.t), text
        return "[" + to_hs(n)[0] + "]"
    p = Parser(text, refs); n = p.expr(); assert p.i == len(p.t), text
    return to_hs(n)[0] if in_list else arg(n)


def data_list(text, refs):
    parts = split_operands(text)
    return "[" + "".join(operand(p, refs, True) + ("," + (gap or " ") if i < len(parts) - 1 else "")
                         for i, (p, gap) in enumerate(parts)) + "]"


def statement(code, refs):
    """One assembly statement (no label, no comment) -> one Haskell expression."""
    m = re.match(r"(\S+)\s*(.*)$", code)
    word, rest = m.group(1), m.group(2).strip()
    low = word.lower()
    if word in MACROS:
        return (MACROS[word] + " " + " ".join(operand(p, refs) for p, _ in split_operands(rest))).strip()
    if word == "ASSERT": return "assert " + operand(rest, refs)
    if word == "DEF":
        name, value = re.match(r"(\w+)\s+EQU\s+(.*)$", rest).groups()
        return f"equ {name} {operand(value, refs)}"
    if low in ("db", "dw"):
        return "ds 1" if (low == "db" and not rest) else f"{low} {data_list(rest, refs)}"
    if low == "ds":
        ops = [operand(p, refs) for p, _ in split_operands(rest)]
        return "ds " + ops[0] if len(ops) == 1 else "dsFill " + " ".join(ops)
    ops = [operand(p, refs) for p, _ in split_operands(rest)] if rest else []
    if low in ZERO and not ops: return low
    if low in ONE and len(ops) == 1: return f"{low} {ops[0]}"
    if low in ALU and len(ops) == 1: ops = ["a"] + ops
    if low in TWO and len(ops) == 2: return f"{low} {ops[0]} {ops[1]}"
    if low in BRANCH and len(ops) <= 2 and (ops or low == "ret"): return " ".join([low] + ops)
    raise ValueError(f"unknown statement: {code!r}")


# ---------------------------------------------------------------- lines

def split_comment(line):
    quote = None
    for i, ch in enumerate(line):
        if quote:
            if ch == quote: quote = None
        elif ch in "\"'": quote = ch
        elif ch == ";": return line[:i].rstrip(), line[i + 1:]
    return line.rstrip(), None


PATHS = {}      # "objects/script_vm.asm", "script_vm.asm", "include/objects.inc", "objects.inc" -> Haskell file


def new_path(m):
    return PATHS.get(m.group(0), m.group(0))


def hs_comment(text):
    text = re.sub(r"[A-Za-z_/]+\.(?:asm|inc)\b", new_path, text.rstrip())
    return "--" + ("" if not text else (text if text.startswith(" ") else " " + text))


def with_comment(code, comment):
    if comment is None: return code
    return ((code + " ").ljust(COMMENT_COL) + hs_comment(comment)) if code else hs_comment(comment)


LABEL = re.compile(r"^([A-Za-z_][A-Za-z0-9_]*)(::?)\s*(.*)$")
LOCAL = re.compile(r"^(\.[A-Za-z0-9_]+):?\s*(.*)$")
SECTION = re.compile(r'^SECTION\s+"([^"]+)"\s*,\s*(\w+)(?:\[(\$?[0-9A-Fa-f]+)\])?$')


def read_items(path, refs, defs):
    """Parse a source file into items: blank, comment, section, label, stmt, def."""
    items = []
    for raw in path.read_text("utf-8").split("\n"):
        code, comment = split_comment(raw)
        text = code.strip()
        if not text:
            items.append({"k": "blank"} if comment is None else {"k": "comment", "c": comment}); continue
        if text.startswith("INCLUDE"): continue
        m = SECTION.match(text)
        if m:
            items.append({"k": "section", "name": m.group(1), "region": m.group(2), "addr": m.group(3), "c": comment}); continue
        if text.startswith("DEF "):
            name = text.split()[1]; defs.append(name)
            items.append({"k": "def", "hs": statement(text, refs), "c": comment}); continue
        m = None if raw[:1] in " \t" else (LOCAL.match(text) or LABEL.match(text))
        if m:
            local = text.startswith(".")
            name, rest = (m.group(1), m.group(2)) if local else (m.group(1), m.group(3))
            hs = "label " + (hs_string(name) if local else name)
            if rest: hs += "; " + statement(rest, refs)
            items.append({"k": "label", "name": name, "local": local, "exported": (not local) and m.group(2) == "::",
                          "hs": hs, "c": comment}); continue
        items.append({"k": "stmt", "hs": statement(text, refs), "c": comment})
    return items


def lower_first(name): return name[0].lower() + name[1:]


def camel(text):
    words = re.findall(r"[A-Za-z0-9]+", text)
    return lower_first("".join(w[0].upper() + w[1:] for w in words))


def module_name(rel):
    return "Game." + ".".join("".join(w.capitalize() for w in part.split("_")) for part in rel.with_suffix("").parts)


def declare(name): return (f'pattern {name} = Sym "{name}"' if name[0].isupper() else f'{name} = Sym "{name}"')


def chunks_of(body, whole_section, section_name, taken):
    """Cut the items of a section into top-level bindings. Returns a list of ('comment', lines) and
    ('chunk', name, doc lines, items)."""
    out, starts = [], []
    if not whole_section:
        for i, it in enumerate(body):
            if it["k"] == "label" and not it["local"]:
                j = i
                while j > 0 and body[j - 1]["k"] == "comment": j -= 1
                if j == 0 or body[j - 1]["k"] == "blank": starts.append((j, i))
    def unique(name):
        while name in taken or name in RESERVED: name += "_"
        taken.add(name); return name
    def close(doc_from, first, end, name):
        seg = body[first:end]
        last = max((k for k, it in enumerate(seg) if it["k"] in ("label", "stmt")), default=-1)
        tail = seg[last + 1:]
        cut = next((k for k, it in enumerate(tail) if it["k"] == "blank"), len(tail))
        out.append(("chunk", unique(name), [it["c"] for it in body[doc_from:first]], seg[:last + 1 + cut]))
        loose = [it for it in tail[cut:]]
        while loose and loose[-1]["k"] == "blank": loose.pop()
        while loose and loose[0]["k"] == "blank": loose.pop(0)
        if loose: out.append(("comment", loose))
    head_end = starts[0][0] if starts else len(body)
    head = body[:head_end]
    if any(it["k"] in ("label", "stmt") for it in head):
        first = next(k for k, it in enumerate(head) if it["k"] in ("label", "stmt"))
        j = first
        while j > 0 and head[j - 1]["k"] == "comment": j -= 1
        lead = [it for it in head[:j]]
        while lead and lead[-1]["k"] == "blank": lead.pop()
        while lead and lead[0]["k"] == "blank": lead.pop(0)
        if lead: out.append(("comment", lead))
        close(j, first, head_end, camel(section_name))
    else:
        lead = list(head)
        while lead and lead[-1]["k"] == "blank": lead.pop()
        while lead and lead[0]["k"] == "blank": lead.pop(0)
        if lead: out.append(("comment", lead))
    for n, (j, i) in enumerate(starts):
        end = starts[n + 1][0] if n + 1 < len(starts) else len(body)
        close(j, i, end, lower_first(body[i]["name"]))
    return out


def loose_lines(items):
    return [hs_comment(it["c"]) if it["k"] == "comment" else "" for it in items]


def convert_source(root, path, exported, lower_symbols, whole_sections=False):
    rel = path.relative_to(root / "src")
    refs, defs = set(), []
    items = read_items(path, refs, defs)
    first_section = next(i for i, it in enumerate(items) if it["k"] == "section")
    header = [it for it in items[:first_section] if it["k"] != "def"]
    while header and header[-1]["k"] == "blank": header.pop()
    while header and header[0]["k"] == "blank": header.pop(0)
    consts = [it for it in items if it["k"] == "def"]
    items = [it for it in items[first_section:] if it["k"] != "def"]
    private = [it["name"] for it in items if it["k"] == "label" and not it["local"] and not it["exported"]]
    exported[str(rel.with_suffix("")).replace("\\", "/")] = [it["name"] for it in items if it["k"] == "label" and it["exported"]]
    taken = set(lower_symbols)
    sections, cur = [], None
    for it in items:
        if it["k"] == "section": cur = {"head": it, "body": []}; sections.append(cur)
        else: cur["body"].append(it)
    L = ["{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}", ""]
    if header: L += loose_lines(header) + [""]
    L += [f"module {module_name(rel)} where", "", "import Game.Common", ""]
    if private or defs:
        L += ["-- Names used only in this module"] + [declare(n) for n in defs + private] + [""]
    body_lines, toc = [], []
    for s in sections:
        h = s["head"]
        parts = chunks_of(s["body"], whole_sections, h["name"], taken)
        names = [p[1] for p in parts if p[0] == "chunk"]
        region = h["region"]
        call = f'sectionAt "{h["name"]}" {region} {hs_num(h["addr"])}' if h["addr"] else f'section "{h["name"]}" {region}'
        toc.append((call, names))
        body_lines += [f'-- SECTION "{h["name"]}"' + (f"  {hs_comment(h['c'])[3:]}" if h["c"] else ""), ""]
        for p in parts:
            if p[0] == "comment": body_lines += loose_lines(p[1]) + [""]; continue
            _, name, doc, seg = p
            body_lines += [hs_comment(c) for c in doc] + [f"{name} :: Asm ()", f"{name} = do"]
            for it in seg:
                if it["k"] == "blank": body_lines.append("")
                elif it["k"] == "comment": body_lines.append("    " + hs_comment(it["c"]))
                else: body_lines.append(with_comment("    " + it["hs"], it["c"]))
            body_lines.append("")
    L += ["source :: Source"]
    L += [f'source = sourceFile{"With" if consts else ""} "{str(rel.with_suffix("")).replace(chr(92), "/")}"' + (" constants" if consts else "")]
    for n, (call, names) in enumerate(toc):
        L.append(f"    {'[' if n == 0 else ','} {call}")
        if not names: L.append("        []")
        for k, name in enumerate(names):
            L.append(f"        {'[' if k == 0 else ','} {name}")
        if names: L.append("        ]")
    L += ["    ]", ""]
    if consts:
        L += ["constants :: Asm ()", "constants = do"] + [with_comment("    " + it["hs"], it["c"]) for it in consts] + [""]
    L += body_lines
    while L[-1] == "": L.pop()
    return module_name(rel), "\n".join(L) + "\n", refs, set(defs) | set(private)


def convert_include(path, owners):
    """An include file of DEF lines -> a module of names and one `equ` per name."""
    refs, defs = set(), []
    name = path.stem
    mod = "Game.Include." + "".join(w.capitalize() for w in name.split("_"))
    body, header, seen_def = [], [], False
    for raw in path.read_text("utf-8").split("\n"):
        code, comment = split_comment(raw)
        text = code.strip()
        if text.startswith("DEF "):
            seen_def = True
            n, value = re.match(r"DEF\s+(\w+)\s+EQU\s+(.*)$", text).groups()
            defs.append(n)
            body.append((f"    equ {n} ", operand(value, refs), comment))
        elif not text:
            body.append(("" if comment is None else "    " + hs_comment(comment), None, None))
        else: raise ValueError(f"{path}: {raw!r}")
    width = max(len(b[0]) for b in body if b[1] is not None)
    lines = [with_comment(b[0].ljust(width) + b[1], b[2]) if b[1] is not None else b[0] for b in body]
    while lines and lines[-1] == "": lines.pop()
    head = []
    while lines and lines[0].startswith("    --"): head.append(lines.pop(0)[4:])
    while lines and lines[0] == "": lines.pop(0)
    for n in defs: owners[n] = mod
    return mod, name, head, defs, lines, refs


def main():
    ref, out = pathlib.Path(sys.argv[1]).resolve(), pathlib.Path(sys.argv[2]).resolve()
    game = out / "src" / "Game"
    owners, incs = {}, []
    for p in sorted((ref / "src").rglob("*.asm")) + sorted((ref / "src" / "include").glob("*.inc")):
        rel = p.relative_to(ref / "src")
        hs = "Game/" + "/".join("".join(w.capitalize() for w in part.split("_")) for part in rel.with_suffix("").parts) + ".hs"
        PATHS[rel.as_posix()] = PATHS[rel.name] = hs
    PATHS["game.inc"] = PATHS["include/game.inc"] = "Game/Include.hs"
    for p in sorted((ref / "src" / "include").glob("*.inc")):
        if p.name in ("game.inc", "charmap.inc", "macros.inc"): continue
        incs.append(convert_include(p, owners))
    for mod, name, head, defs, lines, refs in incs:
        needs = sorted({owners[r] for r in refs if r in owners and owners[r] != mod})
        L = ["{-# LANGUAGE NoImplicitPrelude, OverloadedLists, OverloadedStrings, PatternSynonyms #-}", ""] + head + [""]
        L += [f"module {mod} where", "", "import SM83"] + [f"import {m}" for m in needs] + [""]
        L += [declare(n) for n in defs] + ["", f"{camel(name)}Inc :: Include", f'{camel(name)}Inc = include "{name}.inc" $ do'] + lines
        f = game / "Include" / (mod.split(".")[-1] + ".hs"); f.parent.mkdir(parents=True, exist_ok=True)
        f.write_text("\n".join(L) + "\n", "utf-8", newline="\n")
    # RAM first: its names are lower-case values that routine bindings must not shadow.
    sources = sorted(p for p in (ref / "src").rglob("*.asm"))
    ram_labels = re.findall(r"^([A-Za-z_]\w*)::", (ref / "src" / "ram.asm").read_text("utf-8"), re.M)
    lower_symbols = {n for n in list(owners) + ram_labels if n[0].islower()}
    exported, modules, all_refs, defined = {}, [], set(), set(owners) | set(ram_labels)
    for p in sources:
        is_ram = p.name == "ram.asm"
        mod, text, refs, own = convert_source(ref, p, exported, lower_symbols, whole_sections=is_ram)
        if is_ram:
            decl = "\n".join(declare(n) for n in ram_labels)
            text = text.replace("import Game.Common\n", "import SM83\nimport Game.Include\n\n" + decl + "\n", 1)
            exported.pop("ram")
        modules.append(mod); all_refs |= refs; defined |= own
        f = out / "src" / pathlib.Path(*mod.split(".")).with_suffix(".hs"); f.parent.mkdir(parents=True, exist_ok=True)
        f.write_text(text, "utf-8", newline="\n")
    L = ["{-# LANGUAGE PatternSynonyms #-}", "",
         "-- The names of the labels that one module defines and others use. A label used only inside its module is declared",
         "-- at the top of that module. To add a routine: `label Name` where it starts, and its name here or there.",
         "module Game.Labels where", "", "import SM83"]
    for rel, names in exported.items():
        if names: L += ["", f"-- {rel}"] + [declare(n) for n in names]
        defined |= set(names)
    (game / "Labels.hs").write_text("\n".join(L) + "\n", "utf-8", newline="\n")
    missing = sorted(all_refs - defined)
    L = ["{-# LANGUAGE PatternSynonyms #-}", "",
         "-- Labels defined by the files that the asset converters generate (tools/conv_*.py): graphics, levels, music.",
         "module Game.Assets where", "", "import SM83", ""] + [declare(n) for n in missing]
    (game / "Assets.hs").write_text("\n".join(L) + "\n", "utf-8", newline="\n")
    L = ["-- The modules of the game, in the order of the generated files.", "module Game.All (sources) where", "", "import SM83 (Source)"]
    L += [f"import qualified {m}" for m in modules] + ["", "sources :: [Source]", "sources ="]
    L += [f"    {'[' if i == 0 else ','} {m}.source" for i, m in enumerate(modules)] + ["    ]"]
    (game / "All.hs").write_text("\n".join(L) + "\n", "utf-8", newline="\n")
    print(f"{len(incs)} include modules, {len(modules)} source modules, {sum(map(len, exported.values()))} exported labels, "
          f"{len(missing)} asset labels")


if __name__ == "__main__":
    main()
