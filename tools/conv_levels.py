"""assets/levels/*.tmx (Tiled maps) -> screens, screen lists, enemy lists, pipe and block lists.

A map is 16 rows high; its width is a multiple of 20 columns (one screen). In a level, screens 0-2 are the pipe
rooms and play starts at screen 3. Identical screens are stored once per bank.
"""
import tomllib, xml.etree.ElementTree as ET, pathlib
import png

COLS, ROWS, BLANK, FILL, END_COLUMN = 20, 16, 0x2C, 0xFD, 0xFE
ENEMY_X0, ENEMY_Y0 = 3 * COLS * 8, -16              # map pixel of (block 0, offset 0) and of row 0 of an enemy record
PIPE_TILE, BLOCK_TILES = 0x70, (0x80, 0x5F, 0x81)
PLACES = [f"{w}-{l}" for w in range(1, 5) for l in range(1, 4)]


def encode_column(col):
    """Runs of non-blank cells: (row << 4 | length) then the ids, or FILL + id when the run repeats one id."""
    o = []; r = 0
    while r < ROWS:
        if col[r] == BLANK: r += 1; continue
        s = r
        while r < ROWS and col[r] != BLANK: r += 1
        run = col[s:r]; o.append(s << 4 | len(run) & 15)
        o += [FILL, run[0]] if len(run) > 1 and len(set(run)) == 1 else run
    return o + [END_COLUMN]


class Level:
    def __init__(self, path):
        self.path = path; m = ET.parse(path).getroot(); self.name = path.stem
        w, h = int(m.get("width")), int(m.get("height"))
        if h != ROWS or w % COLS: raise ValueError(f"{path.name}: the map must have {ROWS} rows and a multiple of {COLS} columns")
        first = int(m.find("tileset").get("firstgid")); layer = m.find("layer"); d = layer.find("data")
        if d.get("encoding") != "csv": raise ValueError(f"{path.name}: set the tile layer format to CSV in Tiled")
        ids = [int(x) for x in d.text.replace("\n", "").split(",") if x.strip()]
        self.cells = []
        for i, g in enumerate(ids):
            t = BLANK if g == 0 else g - first
            if not 0 <= t <= 0xFC: raise ValueError(f"{path.name}: cell ({i % w}, {i // w}) uses tile {t}: only 0-$FC without flipping can be stored")
            self.cells.append(t)
        self.width = w; self.screens = w // COLS
        self.props = {p.get("name"): p.get("value") for p in m.findall("properties/property")}
        self.objects = {}
        for g in m.findall("objectgroup"):
            self.objects[g.get("name")] = [dict(type=o.get("type") or o.get("class") or "", x=float(o.get("x")), y=float(o.get("y")), id=o.get("id"),
                **{p.get("name"): p.get("value") for p in o.findall("properties/property")}) for o in g.findall("object")]

    def cell(self, x, y): return self.cells[y * self.width + x]

    def screen(self, n):
        return tuple(tuple(self.cell(n * COLS + c, r) for r in range(ROWS)) for c in range(COLS))

    def fail(self, o, text): raise ValueError(f'{self.path.name}, object {o["id"]} ({o["type"]}) at ({o["x"]:g}, {o["y"]:g}): {text}')

    def enemies(self):
        rec = []
        for o in self.objects.get("Enemies", []):
            block, off = divmod(round(o["x"]) - ENEMY_X0, 16); row, rest = divmod(round(o["y"]) - ENEMY_Y0, 8)
            if off % 4 or rest: self.fail(o, "move it to a multiple of 4 pixels in x and 8 in y")
            if not 0 <= block <= 0xFE or not 0 <= row <= 31: self.fail(o, "outside the part of the map an enemy record can describe")
            rec.append((block, off // 4, row, o["type"], o.get("hard_only") == "true"))
        rec.sort(key=lambda r: r[0])                 # the game needs them in this order; ties keep the order of the layer
        return [f"    db ${b:02X}, {x} << 6 | {y}, OBJT_{t}" + (" | LIST_HARD_ONLY" if hard else "") for b, x, y, t, hard in rec]

    def cell_of(self, o): return int(o["x"]) // 8, int(o["y"]) // 8

    def pipes(self):
        rec = []
        for o in self.objects.get("Pipes", []):
            x, y = self.cell_of(o)
            if self.cell(x, y) != PIPE_TILE: self.fail(o, "a pipe entrance must be on the left mouth tile $70")
            rec.append((x // COLS, x % COLS, *(int(o[k]) for k in ("room_screen", "return_screen", "return_x", "return_y"))))
        rec.sort(key=lambda r: r[:2])
        return ["    db " + ", ".join(str(v) for v in r) for r in rec]

    def blocks(self):
        rec = []
        for o in self.objects.get("Blocks", []):
            x, y = self.cell_of(o)
            if self.cell(x, y) not in BLOCK_TILES: self.fail(o, "a block content must be on a block tile ($5F hidden, $80 or $81)")
            rec.append((x // COLS, x % COLS, ("CONTENT_" if o["type"] in ("NONE", "MULTI_COIN") else "OBJT_") + o["type"]))
        rec.sort(key=lambda r: r[:2])
        for a, b in zip(rec, rec[1:]):
            if a[:2] == b[:2]: raise ValueError(f"{self.path.name}: two block contents in column {a[0] * COLS + a[1]}: the game can store one per column")
        return [f"    db {s}, {c}, {t}" for s, c, t in rec]


def tilesets(assets):
    """Pictures of video RAM as the maps see it (ids 0-127 at $9000, 128-255 at $8800), for use in Tiled only."""
    g = assets / "graphics"; T = {f.stem: png.tiles(f) for f in g.glob("*.png")}
    for w in range(1, 5):
        v = T["background"][:128] + T["common"][128:256]
        if w > 1:
            a, b = T[f"world{w}_sprites"], T[f"world{w}_background"]
            v[0xA0:0xA0 + 61] = a[:61]; v[0x31:0x31 + 63] = b[:63]
        png.write(assets / "levels" / "tilesets" / f"world{w}.png", *png.picture(v))
    v = T["background"][:48] + T["title"][:80] + T["title_menu"][:23] + T["common"][151:256]
    v[0xAC] = T["common"][131]
    png.write(assets / "levels" / "tilesets" / "title.png", *png.picture(v))


def convert(assets, out):
    folder = assets / "levels"; tilesets(assets)
    cfg = tomllib.loads((folder / "levels.toml").read_text("utf-8"))
    maps = {k: Level(folder / f) for k, f in cfg["maps"].items()}
    L = ["; Generated from assets/levels by tools/conv_levels.py: edit the Tiled maps, not this file.", 'INCLUDE "game.inc"']
    lab = lambda k: k.replace("-", "_")
    for bank, b in cfg["banks"].items():
        pool = {}; body = []
        def add(k, n):
            s = maps[k].screen(n)
            if s not in pool:
                pool[s] = f"Screen_{lab(k)}_s{n}"
                body.append(f"{pool[s]}::")
                body.extend("    db " + ", ".join(f"${v:02X}" for v in encode_column(c)) for c in s)
        for ref in b["screen_order"]:
            k, n = ref.split(":")
            if int(n) < maps[k].screens: add(k, int(n))
        for k in b["maps"]:
            for n in range(maps[k].screens): add(k, n)
        L += ["", f'SECTION "Screens {"Bank " + bank if bank.isdigit() else bank.capitalize()}", ROMX'] + body
        for k in b["maps"]:
            m = maps[k]; L += ["", f'SECTION "Screen List {k}", ROMX', f"{lab(k) if k[0].isalpha() else 'Level_' + lab(k)}_Screens::"]
            for n in range(m.screens):
                s = pool[m.screen(n)]
                L += [f"    dw {s}", f'    ASSERT LOW({s}) != LEVEL_END, "the low byte of a screen address must not be $FF: reorder the screens"']
            if m.props.get("end_marker") != "false": L.append("    db LEVEL_END")
            if k in PLACES: L += ["", f'SECTION "Enemies {k}", ROMX', f"Enemies_{lab(k)}::"] + m.enemies() + ["    db LIST_END"]
    L += ["", 'SECTION "Pipe And Block Lists", ROMX']
    for kind, get, end in (("Pipes", Level.pipes, "PIPE_LIST_END"), ("Blocks", Level.blocks, "BLOCK_LIST_END")):
        names = PLACES + (["Title"] if kind == "Blocks" else [])
        for i, k in enumerate(names):
            rec = get(maps[k]); nxt = names[i + 1] if i + 1 < len(names) else None
            L += [f"{kind}_{lab(k)}::"] + rec
            # an empty list needs no byte of its own: its label is put on the end marker of the list before it
            if nxt and not get(maps[nxt]): continue
            L.append(f"    db {end}")
    (out / "levels.asm").write_text("\n".join(L) + "\n", "utf-8")
