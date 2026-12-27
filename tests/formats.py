#!/usr/bin/env python3
"""Converters against files saved the way other editors save them, and against mistakes.

usage: python tests/formats.py WORK_DIR        (standard library only; WORK_DIR receives copies of assets/)

Part 1: the pictures, maps and songs are rewritten in other valid forms; the converted data must not change.
Part 2: one mistake at a time; the converter must stop and name the file.
"""
import pathlib, random, re, shutil, struct, sys, zlib
import xml.etree.ElementTree as ET
ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
import conv_graphics, conv_levels, conv_music, midi, png

WORK = pathlib.Path(sys.argv[1]).resolve() / "formats"; random.seed(1); bad = 0
CONV = {"graphics": conv_graphics, "levels": conv_levels, "music": conv_music}


def say(ok, name, text=""):
    global bad
    bad += not ok; print(f"{'PASS' if ok else 'FAIL'} {name}{': ' + text if text else ''}")


def fresh():
    shutil.rmtree(WORK, ignore_errors=True); shutil.copytree(ROOT / "assets", WORK / "assets"); (WORK / "out").mkdir()
    return WORK / "assets"


def output(assets, kind):
    CONV[kind].convert(assets, WORK / "out"); return (WORK / "out" / f"{kind}.asm").read_text("utf-8")


def save_png(path, mode):
    """Rewrite a picture as true colour, true colour + alpha, grey, or 8-bit indexed with another palette order; all row filters."""
    w, h, rows = png.read(path); order = [2, 0, 3, 1]
    enc = {"rgb": lambda c: bytes(png.SHADES[c]), "rgba": lambda c: bytes(png.SHADES[c]) + b"\xff", "grey": lambda c: bytes([png.SHADES[c][0]]),
           "indexed": lambda c: bytes([order.index(c)])}[mode]
    n = len(enc(0)); prev = bytes(w * n); raw = b""
    for y, r in enumerate(rows):
        cur = b"".join(map(enc, r)); f = y % 5; out = bytearray()
        for i, v in enumerate(cur):
            a = cur[i - n] if i >= n else 0; b = prev[i]; c = prev[i - n] if i >= n else 0; q = a + b - c
            pa, pb, pc = abs(q - a), abs(q - b), abs(q - c)
            out.append(v - (0, a, b, a + b >> 1, a if pa <= pb and pa <= pc else b if pb <= pc else c)[f] & 255)
        raw += bytes([f]) + out; prev = cur
    ch = lambda k, d: struct.pack(">I", len(d)) + k + d + struct.pack(">I", zlib.crc32(k + d)); z = zlib.compress(raw)
    path.write_bytes(b"\x89PNG\r\n\x1a\n" + ch(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, {"rgb": 2, "rgba": 6, "grey": 0, "indexed": 3}[mode], 0, 0, 0)) + ch(b"tEXt", b"Software\0other")
                     + (ch(b"PLTE", b"".join(bytes(png.SHADES[c]) for c in order)) if mode == "indexed" else b"") + ch(b"IDAT", z[:50]) + ch(b"IDAT", z[50:]) + ch(b"IEND", b""))


def save_midi(path, scale, running):
    """Rewrite a song at another resolution, with note-off as note-on velocity 0, running status and extra events."""
    d = path.read_bytes(); div, _ = midi.read(d); p = 14; out = struct.pack(">4sIHHH", b"MThd", 6, 1, struct.unpack(">H", d[10:12])[0], div * scale)
    while p < len(d):
        n = struct.unpack(">I", d[p + 4:p + 8])[0]; q = p + 8; p = q + n; b = b"\0\xff\x01\x05other"; last = None; st = 0
        while q < p:
            v = 0
            while True:
                c = d[q]; q += 1; v = v << 7 | c & 127
                if c < 128: break
            if d[q] & 128: st = d[q]; q += 1
            b += midi.vlq(v * scale)
            if st == 255:
                k, m = d[q], d[q + 1]; b += bytes([255]) + d[q:q + 2 + m]; q += 2 + m; last = None; continue
            size = 1 if st >> 4 in (12, 13) else 2; a = d[q:q + size]; q += size; s = st
            if st >> 4 == 8: s, a = 0x90 | st & 15, bytes([a[0], 0])
            b += (b"" if running and s == last else bytes([s])) + a; last = s
        out += b"MTrk" + struct.pack(">I", len(b)) + b
    path.write_bytes(out)


# ---- part 1
a = fresh(); want = {k: output(a, k) for k in CONV}
for mode in ("rgb", "rgba", "grey", "indexed"):
    a = fresh()
    for f in (a / "graphics").glob("*.png"): save_png(f, mode)
    say(output(a, "graphics") == want["graphics"], f"pictures saved as {mode}")
a = fresh()
for f in (a / "levels").glob("*.tmx"):
    t = ET.parse(f); m = t.getroot(); m.set("tiledversion", "1.11.0"); m.set("compressionlevel", "-1")
    for g in m.findall("objectgroup"):
        for o in g.findall("object"): o.set("class", o.attrib.pop("type")); o.set("x", o.get("x") + ".0")
    d = m.find("layer/data"); d.text = d.text.replace("\n", "\r\n"); t.write(f, "utf-8", xml_declaration=True)
say(output(a, "levels") == want["levels"], "maps saved with other attributes, object classes, line ends")
for scale, running in ((4, True), (10, False)):
    a = fresh()
    for f in (a / "music").glob("*.mid"): save_midi(f, scale, running)
    say(output(a, "music") == want["music"], f"songs at {scale} times the resolution, running status {running}")
a = fresh()                                                                     # a sequencer that drops every text event
for f in (a / "music").glob("*.mid"):
    b = f.read_bytes()
    for h in (b"keep length", b"restate length", b"rest", b"no end", b"no stop"): b = b.replace(b"\xff\x01" + bytes([len(h)]) + h, b"\xff\x02" + bytes([len(h)]) + h)
    f.write_bytes(b)
size = lambda t: sum(len(l.split(",")) for l in t.split("\n") if l.startswith("    db"))
n, o = size(output(a, "music")), size(want["music"]); say(True, "songs without the hints convert", f"{n - o:+d} bytes; the result was not compared by ear")


# ---- part 2
def mistake(name, kind, file, edit, expect):
    a = fresh(); f = a / file; edit(f)
    try: output(a, kind); say(False, name, "accepted without a word")
    except ValueError as e: say(expect in str(e) and f.name in str(e), name, str(e).replace(str(WORK), "..."))
    except Exception as e: say(False, name, f"{type(e).__name__}: {e}")


def text(old, new): 
    def go(f):
        t = f.read_text("utf-8"); assert old in t, old; f.write_text(t.replace(old, new, 1), "utf-8")
    return go


def colour(f): w, h, r = png.read(f); png.write(f, w, h, r); b = f.read_bytes(); i = b.index(b"PLTE") + 4; f.write_bytes(b[:i] + bytes([255, 0, 0]) + b[i + 3:])
def crop(f): w, h, r = png.read(f); png.write(f, w - 3, h, [x[:-3] for x in r])
def shorter(f): w, h, r = png.read(f); png.write(f, w, h - 8, r[:-8])
def note(new):
    def go(f):
        b = bytearray(f.read_bytes()); i = b.index(b"channel 1"); i = next(k for k in range(i + 9, len(b)) if b[k] >> 4 == 9 and b[k + 1] < 128 and b[k - 1] < 128); b[i + 1] = new; f.write_bytes(b)
    return go


mistake("colour that is not a shade", "graphics", "graphics/common.png", colour, "not one of the four shades")
mistake("picture of a wrong width", "graphics", "graphics/common.png", crop, "multiples of 8")
mistake("picture too short", "graphics", "graphics/background.png", shorter, "tiles, but the program loads")
L = "levels/level_1_1.tmx"
mistake("map one column short", "levels", L, text('width="360"', 'width="359"'), "multiple of 20")
mistake("base64 tile layer", "levels", L, text('encoding="csv"', 'encoding="base64"'), "CSV")
mistake("flipped tile", "levels", L, lambda f: f.write_text(re.sub(r'(csv">\n)\d+', r"\g<1>2147483700", f.read_text("utf-8")), "utf-8"), "without flipping")
mistake("enemy off the grid", "levels", L, text('x="672" y="104"', 'x="673" y="104"'), "multiple of 4")
mistake("enemy far left of the map start", "levels", L, text('x="672" y="104"', 'x="40" y="104"'), "outside")
mistake("block content away from a block", "levels", L, lambda f: f.write_text(re.sub(r'(name="Blocks".*?<object [^>]*?y=")\d+', r"\g<1>0", f.read_text("utf-8"), count=1, flags=re.S), "utf-8"), "block tile")
mistake("note out of range", "music", "music/07_overworld.mid", note(20), "")
sys.exit(bad)
