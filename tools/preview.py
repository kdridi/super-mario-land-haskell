#!/usr/bin/env python3
"""Draw the levels with their objects, and the sprite frames, into build/preview (run build.py first).

These pictures are for people only: nothing reads them. Objects are drawn at the place of their record in the
map; the game creates them when that place comes into view.
"""
import pathlib, re, sys
import png, conv_levels as cl

ROOT = pathlib.Path(__file__).resolve().parent.parent


class Rom:
    """Our own build, read through its symbol file."""
    def __init__(self, path):
        self.d = path.read_bytes(); self.sym = {}
        for l in path.with_suffix(".sym").read_text().split("\n"):
            if m := re.match(r"(\w\w):(\w{4}) (\S+)$", l): self.sym[m[3]] = (int(m[1], 16), int(m[2], 16))

    def at(self, bank, a): return self.d[a if a < 0x4000 else bank * 0x4000 + a - 0x4000]
    def word(self, bank, a): return self.at(bank, a) | self.at(bank, a + 1) << 8


def world_tiles(T, w):
    v = T["common"][:]
    if w > 1: v[0xA0:0xA0 + 61] = T[f"world{w}_sprites"][:61]
    return v


def draw_tile(pic, tiles, n, x, y, fx=0, fy=0, sprite=True):
    t = tiles[n]
    for r in range(8):
        for c in range(8):
            v = (t[2 * r] >> 7 - c & 1) | (t[2 * r + 1] >> 7 - c & 1) << 1
            X, Y = x + (7 - c if fx else c), y + (7 - r if fy else r)
            if (v or not sprite) and 0 <= Y < len(pic) and 0 <= X < len(pic[0]): pic[Y][X] = v


def object_frame(rom, frame, left=True):
    """[(tile, dx, dy, flip x, flip y)] of a frame of the object sprite tables."""
    b, a = rom.sym["ObjSpriteTableLeft" if left else "ObjSpriteTable"]; p = rom.word(b, a + 2 * frame); x = y = f = 0; o = []
    while (c := rom.at(b, p)) != 0xFF:
        if c & 0x80: o.append((c, x, y, f & 0x10, f & 0x20))
        else: f = c; y += (c >> 2 & 1) * 8 - (c >> 3 & 1) * 8; x += (c & 1) * 8 - (c >> 1 & 1) * 8
        p += 1
    return o


def first_frame(rom, typ):
    b, a = rom.sym["ObjScriptTable"]; p = rom.word(b, a + 2 * typ)
    for _ in range(40):
        c = rom.at(b, p)
        if c == 0xF8: return rom.at(b, p + 1)
        p += 2 if c >= 0xF0 and c != 0xFF else 1
    return None


def types(root):
    t = (root / "build" / "hs" / "gen" / "include" / "objects.inc").read_text("utf-8")
    return {m[1]: int(m[2], 16) for m in re.finditer(r"^DEF OBJT_(\w+)\s+EQU \$(\w\w)", t, re.M)}


def player_frame(rom, n):
    b, a = rom.sym["FrameTable"]; d = rom.word(b, a + 2 * n); l = rom.word(b, d); s = lambda v: v - 256 if v > 127 else v
    oy, ox = s(rom.at(b, d + 2)), s(rom.at(b, d + 3)); off = rom.word(b, l); l += 2; o = []
    while (c := rom.at(b, l)) != 0xFF:
        if c != 0xFD:
            if c != 0xFE: o.append((c, ox + s(rom.at(b, off + 1)), oy + s(rom.at(b, off)), 0, 0))
            off += 2
        l += 1
    return o


def scale(rows, k): return [[v for v in r for _ in range(k)] for r in rows for _ in range(k)]


def main():
    out = ROOT / "build" / "preview"; out.mkdir(parents=True, exist_ok=True)
    rom = Rom(ROOT / "build" / "game.gb"); G = ROOT / "assets" / "graphics"; T = {f.stem: png.tiles(f) for f in G.glob("*.png")}; ty = types(ROOT)
    for f in sorted((ROOT / "assets" / "levels").glob("level_*.tmx")):
        m = cl.Level(f); w = int(f.stem[6]); ts = png.tiles(ROOT / "assets" / "levels" / "tilesets" / f"world{w}.png"); pic = [[0] * (8 * m.width) for _ in range(128)]
        for y in range(16):
            for x in range(m.width): draw_tile(pic, ts, m.cell(x, y), 8 * x, 8 * y, sprite=False)
        sp = world_tiles(T, w)
        for o in m.objects["Enemies"]:
            fr = first_frame(rom, ty[o["type"]])
            for t, dx, dy, fx, fy in object_frame(rom, fr) if fr is not None else []: draw_tile(pic, sp, t, int(o["x"]) + dx, int(o["y"]) + dy, fx, fy)
        png.write(out / (f.stem + ".png"), len(pic[0]), len(pic), pic)
    for w in range(1, 5):
        pic = [[0] * 640 for _ in range(48 * 10)]; sp = world_tiles(T, w)
        for n, t in ty.items():
            if t < 99 and (fr := first_frame(rom, t)) is not None:
                for c, dx, dy, fx, fy in object_frame(rom, fr): draw_tile(pic, sp, c, t % 10 * 64 + 16 + dx, t // 10 * 48 + 36 + dy, fx, fy)
        png.write(out / f"objects_world{w}.png", 640, 480, pic)
    pic = [[0] * 640 for _ in range(240)]
    for n in range(0x2B):
        for c, dx, dy, fx, fy in player_frame(rom, n): draw_tile(pic, T["common"], c, n % 10 * 64 + 24 + dx, n // 10 * 48 + 20 + dy)
    png.write(out / "player_frames.png", 640, 240, pic)
    print(f"pictures written to {out}")


if __name__ == "__main__": main()
