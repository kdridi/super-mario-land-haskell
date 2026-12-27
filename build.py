#!/usr/bin/env python3
"""Build the game from its Haskell sources.

  python build.py              compile the Haskell program, write the assembly, convert the assets, assemble, link,
                               and compare with the reference digest
  python build.py --no-check   same, without the comparison (use it when the game is modified on purpose)
  python build.py --free       same, without the gaps and unused bytes of the released image: parts may grow, up to
                               the size of their bank. Use it as soon as a level, a song or some code gets longer.

Needs Python 3.11+ (standard library only), GHC 9.6+ (compiler and its bundled libraries only) and RGBDS 1.0.x.
GHC is found through --ghc DIR, the GHC_BIN environment variable, or PATH; RGBDS through --rgbds DIR, the RGBDS
environment variable, or PATH. No ROM image is read, and no assembly source of the game: the program is src/**/*.hs.
Results in build/: game.gb, game.sym (labels for emulators), game.map, correspondence.tsv (label, address, Haskell
file and line), hs/gen (the generated assembly, for inspection only).
"""
import argparse, concurrent.futures as cf, hashlib, os, pathlib, shutil, subprocess, sys, time

ROOT = pathlib.Path(__file__).resolve().parent
RGBDS_DIRS = [os.environ.get("RGBDS"), str(pathlib.Path(os.environ.get("LOCALAPPDATA", "")) / "GBLab/tools/rgbds-bd1d7e386f")]
GHC_DIRS = [os.environ.get("GHC_BIN"), r"D:\GB\_private\toolchains\ghc-9.6.7-x86_64-unknown-mingw32\bin"]
FIX = ["-v", "-t", "SUPER MARIOLAND", "-m", "MBC1", "-l", "0x01", "-n", "1", "-r", "0", "-p", "0x00"]


def tool(name, folders, hint):
    for d in filter(None, folders):
        for n in (name, name + ".exe"):
            if (pathlib.Path(d) / n).is_file():
                return str(pathlib.Path(d) / n)
    return shutil.which(name) or sys.exit(f"{name} not found: {hint}")


def run(cmd):
    p = subprocess.run([str(c) for c in cmd], cwd=ROOT, capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def free_layout(build):
    """layout.link without the addresses that only reproduce the gaps of the released image."""
    keep = [l for l in (ROOT / "layout.link").read_text("utf-8").split("\n") if '"Unused bytes' not in l and "after an unused gap" not in l]
    (build / "free.link").write_text("\n".join(keep), "utf-8", newline="\n")
    return build / "free.link"


def generate(ghc, build):
    """Compile src/Main.hs and run it: the Haskell sources become build/hs/gen/src/**/*.asm and include/*.inc."""
    hs = build / "hs"; gen = hs / "gen"
    shutil.rmtree(gen, ignore_errors=True); (hs / "obj").mkdir(parents=True, exist_ok=True)
    exe = hs / ("smlgen.exe" if os.name == "nt" else "smlgen")
    code, text = run([ghc, "--make", "-O0", "-j", "-isrc", "-outputdir", hs / "obj", "-o", exe, "src/Main.hs"])
    errors = "\n".join(l for l in text.split("\n") if not l.startswith("[") and "Linking" not in l).strip()
    if errors: print(errors)
    if code: sys.exit("Haskell compilation failed")
    code, text = run([exe, gen])
    if text: print(text)
    if code: sys.exit("writing the assembly failed")
    return gen


def correspondence(build, gen):
    """Join the labels of the Haskell sources with the addresses the linker gave them."""
    where = {}
    for line in (build / "game.sym").read_text("utf-8").split("\n"):
        parts = line.split()
        if len(parts) == 2 and ":" in parts[0] and not line.startswith(";"): where[parts[1]] = parts[0]
    rows = (gen / "labels.tsv").read_text("utf-8").strip().split("\n")
    out = ["\t".join(["label", "bank:address"] + rows[0].split("\t")[1:])]
    for row in rows[1:]:
        f = row.split("\t")
        key = f[0]
        out.append("\t".join([key, where.get(key, "?")] + f[1:]))
    (build / "correspondence.tsv").write_text("\n".join(out) + "\n", "utf-8", newline="\n")


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument("--rgbds", help="folder of rgbasm, rgblink and rgbfix")
    a.add_argument("--ghc", help="folder of ghc")
    a.add_argument("--no-check", action="store_true", help="do not compare with the reference digest")
    a.add_argument("--free", action="store_true", help="let the parts of the game move and grow (implies --no-check)")
    a.add_argument("--build-dir", default="build", help="folder for everything that is generated (default: build)")
    o = a.parse_args(); t0 = time.time()
    asm, link, fix = (tool(n, [o.rgbds] + RGBDS_DIRS, "install RGBDS 1.0.x, or pass --rgbds DIR") for n in ("rgbasm", "rgblink", "rgbfix"))
    ghc = tool("ghc", [o.ghc] + GHC_DIRS, "install GHC 9.6 or later, or pass --ghc DIR")
    build = ROOT / o.build_dir; obj, gen = build / "obj", build / "gen"
    for d in (obj, gen):
        shutil.rmtree(d, ignore_errors=True); d.mkdir(parents=True)
    hsgen = generate(ghc, build)
    sys.path.insert(0, str(ROOT / "tools"))
    import convert
    convert.all_assets(ROOT, gen)
    sources = sorted((hsgen / "src").rglob("*.asm")) + sorted(gen.rglob("*.asm"))
    if o.free: sources.remove(hsgen / "src" / "unused_bytes.asm")
    layout = free_layout(build) if o.free else ROOT / "layout.link"

    def one(s):
        out = obj / ("_".join(s.relative_to(build).with_suffix(".o").parts))
        return s, out, *run([asm, "-Wall", "-I", hsgen / "include", "-o", out, s])
    with cf.ThreadPoolExecutor(max_workers=min(8, os.cpu_count() or 4)) as ex:
        res = list(ex.map(one, sources))
    for s, _, code, text in res:
        if text: print(f"--- {s.relative_to(ROOT)}\n{text}")
    if any(r[2] for r in res): sys.exit("assembly failed: each line of the generated file ends with the Haskell file and line it comes from")
    rom = build / "game.gb"
    for cmd in ([link, "-p", "0x00", "-l", layout, "-o", rom, "-n", rom.with_suffix(".sym"), "-m", rom.with_suffix(".map"), *[r[1] for r in res]],
                [fix, *FIX, rom]):
        code, text = run(cmd)
        if text: print(text)
        if code: sys.exit("link failed" + ("" if o.free else ": if a part of the game has grown, build with --free"))
    correspondence(build, hsgen)
    digest = hashlib.sha256(rom.read_bytes()).hexdigest()
    print(f"{rom.relative_to(ROOT)}: {rom.stat().st_size} bytes, SHA-256 {digest}, {time.time() - t0:.1f} s")
    if not (o.no_check or o.free):
        want = (ROOT / "reference.sha256").read_text().split()[0]
        if digest != want: sys.exit(f"DIFFERENT from the reference {want}\n(expected if you changed the game: use --no-check)")
        print("IDENTICAL to the reference")


if __name__ == "__main__":
    main()
