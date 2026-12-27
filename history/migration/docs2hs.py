#!/usr/bin/env python3
"""One-time migration of the documentation: copy docs/*.md of the reference project, with the paths of the assembly
sources replaced by the paths of the Haskell modules.

  python history/migration/docs2hs.py REFERENCE_DIR OUT_DIR
"""
import pathlib, re, sys

ref, out = pathlib.Path(sys.argv[1]).resolve(), pathlib.Path(sys.argv[2]).resolve()
paths = {}
for p in sorted((ref / "src").rglob("*.asm")) + sorted((ref / "src" / "include").glob("*.inc")):
    rel = p.relative_to(ref / "src")
    hs = "Game/" + "/".join("".join(w.capitalize() for w in part.split("_")) for part in rel.with_suffix("").parts) + ".hs"
    paths["src/" + rel.as_posix()] = "src/" + hs
    paths[rel.as_posix()] = hs
    paths[rel.name] = hs.rsplit("/", 1)[-1]
(out / "docs").mkdir(exist_ok=True)
for p in sorted((ref / "docs").glob("*.md")):
    text = re.sub(r"[A-Za-z_/]+\.(?:asm|inc)\b", lambda m: paths.get(m.group(0), m.group(0)), p.read_text("utf-8"))
    (out / "docs" / p.name).write_text(text, "utf-8", newline="\n")
    print(p.name)
