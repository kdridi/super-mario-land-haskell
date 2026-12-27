#!/usr/bin/env python3
"""Change one operand of one instruction in a Haskell source, predict the bytes that change, and check the build.

  python tests/mutation.py WORK_DIR [--ghc DIR] [--rgbds DIR]

Works on a copy of the project made in WORK_DIR/mutant (which must not exist): the project itself is not touched.
  1. the copy builds an image identical to the reference;
  2. in src/Game/Objects/ScriptVm.hs, `and a 0xF8` (RunScript, back to the row of tiles) becomes `and a 0xF0`;
  3. prediction, made before the build: the operand byte at RunScript.onGround + 3 goes from $F8 to $F0, and the
     global checksum of the header ($014E-$014F, big endian, sum of all the other bytes) goes down by 8; the header
     checksum ($014D) covers $0134-$014C only and stays; nothing else changes, because the instruction keeps its size;
  4. the build must refuse the image ("DIFFERENT from the reference") and the bytes that differ must be exactly the
     predicted ones;
  5. the edit is undone and the build must give the identical image again.
Writes WORK_DIR/mutation_result.json and exits with 0 only if every step went as predicted.
"""
import argparse, hashlib, json, pathlib, shutil, subprocess, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
FILE = "src/Game/Objects/ScriptVm.hs"
OLD = "    and a 0xF8                          -- back to the row of tiles"
NEW = "    and a 0xF0                          -- back to the row of tiles"
LABEL, OFFSET = "RunScript.onGround", 3     # ldh a, [hObjY] is 2 bytes; then the opcode of `and a, n`; then n


def build(copy, extra):
    p = subprocess.run([sys.executable, "build.py", *extra], cwd=copy, capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument("work"); a.add_argument("--ghc"); a.add_argument("--rgbds")
    o = a.parse_args()
    extra = (["--ghc", o.ghc] if o.ghc else []) + (["--rgbds", o.rgbds] if o.rgbds else [])
    work = pathlib.Path(o.work).resolve(); copy = work / "mutant"
    if copy.exists(): sys.exit(f"{copy} exists: give a fresh folder")
    shutil.copytree(ROOT, copy, ignore=shutil.ignore_patterns(".git", "build", "__pycache__"))
    want = (ROOT / "reference.sha256").read_text().split()[0]
    result, ok = {"file": FILE, "old": OLD.strip(), "new": NEW.strip()}, True

    def step(name, passed, **more):
        nonlocal ok
        ok &= bool(passed); result[name] = {"passed": bool(passed), **more}
        print(f"{'ok ' if passed else 'FAIL'} {name}: {more}")

    code, text = build(copy, extra)
    base = (copy / "build/game.gb").read_bytes()
    step("1_copy_identical", code == 0 and "IDENTICAL" in text and hashlib.sha256(base).hexdigest() == want, exit_code=code, last_line=text.split("\n")[-1])

    sym = dict(reversed(l.split()) for l in (copy / "build/game.sym").read_text().split("\n") if len(l.split()) == 2 and not l.startswith(";"))
    bank, addr = (int(x, 16) for x in sym[LABEL].split(":"))
    at = addr + OFFSET                          # bank 0: file offset = address
    old_sum = int.from_bytes(base[0x14E:0x150], "big"); new_sum = (old_sum - 8) & 0xFFFF
    predicted = {at: (0xF8, 0xF0)}
    for off, o_, n_ in zip((0x14E, 0x14F), old_sum.to_bytes(2, "big"), new_sum.to_bytes(2, "big")):
        if o_ != n_: predicted[off] = (o_, n_)
    step("2_prediction", bank == 0 and base[at - 1] == 0xE6 and base[at] == 0xF8,
         label=f"{LABEL} = {sym[LABEL]}", operand_offset=f"${at:04X}", opcode_before=f"${base[at - 1]:02X}",
         predicted={f"${k:04X}": f"${v[0]:02X} -> ${v[1]:02X}" for k, v in sorted(predicted.items())})

    src = copy / FILE; original = src.read_text("utf-8")
    assert original.count(OLD) == 1, "the line to change must appear exactly once"
    src.write_text(original.replace(OLD, NEW), "utf-8", newline="\n")
    code, text = build(copy, extra)
    mut = (copy / "build/game.gb").read_bytes()
    observed = {i: (x, y) for i, (x, y) in enumerate(zip(base, mut)) if x != y}
    step("3_comparison_fails", code != 0 and "DIFFERENT from the reference" in text, exit_code=code,
         sha256=hashlib.sha256(mut).hexdigest())
    step("4_bytes_as_predicted", len(mut) == len(base) == 65536 and observed == predicted, size=len(mut),
         observed={f"${k:04X}": f"${v[0]:02X} -> ${v[1]:02X}" for k, v in sorted(observed.items())},
         header_checksum_unchanged=base[0x14D] == mut[0x14D])

    src.write_text(original, "utf-8", newline="\n")
    code, text = build(copy, extra)
    back = (copy / "build/game.gb").read_bytes()
    step("5_undone_identical", code == 0 and "IDENTICAL" in text and back == base and hashlib.sha256(back).hexdigest() == want,
         exit_code=code, sha256=hashlib.sha256(back).hexdigest())
    result["all_passed"] = ok
    (work / "mutation_result.json").write_text(json.dumps(result, indent=1), "utf-8")
    print("mutation test:", "PASSED" if ok else "FAILED")
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
