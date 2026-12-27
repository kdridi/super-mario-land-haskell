"""assets/music/*.mid + songs.toml -> song data of the sound driver.

One MIDI file per song, one track per sound channel. Program changes select an entry of [instruments]; markers cut a
track into patterns ("pattern 3": the number is the place in the ROM; patterns with equal content are stored once) and
"loop" marks where the channel starts again. Text events are hints that reproduce choices of the original data which
the notes alone do not tell: see docs/musique.md.
"""
import tomllib
import midi

TRACKS = {"channel 1": 0, "channel 2": 1, "wave": 2, "noise": 3}
HINTS = {"keep length", "restate length", "rest", "no end", "no stop"}
DRUMS = {42: "DRUM_1", 46: "DRUM_2", 38: "DRUM_3"}
NAMES = ["C_", "Cs", "D_", "Ds", "E_", "F_", "Fs", "G_", "Gs", "A_", "As", "B_"]


def note_name(n, where):
    if not 36 <= n <= 107: raise ValueError(f"{where}: note {n} is outside C2 (36) - B7 (107)")
    return NAMES[n % 12] + str(n // 12 - 1)


def split_rest(gap, lengths, where):
    """Codes for a silence: longest first; when that leaves a remainder no length can fill, the fewest codes that fit."""
    o = []; left = gap; use = sorted({l for l in lengths if l > 0}, reverse=True)
    for l in use: o += [l] * (left // l); left %= l
    if not left: return o
    best = {0: []}
    for n in range(1, gap + 1):
        c = [best[n - l] + [l] for l in use if n - l in best]
        if c: best[n] = min(c, key=len)
    if gap not in best: raise ValueError(f"{where}: a silence of {gap} ticks cannot be written with the lengths {lengths}")
    return sorted(best[gap], reverse=True)


def pattern_tokens(events, end, lengths, noise, instruments, where):
    """events: [(time, kind, value)] of one pattern, in file order. Returns the list of data items."""
    o = []; cur = None; hints = {}; now = events[0][0] if events else end; t0 = now
    for t, k, v in events:
        if k == "text": hints.setdefault(t, set()).add(v)
    if "keep length" in hints.get(t0, ()): cur = -1
    def put(ticks, name, t):
        nonlocal cur
        if ticks not in lengths: raise ValueError(f"{where}: {name} at tick {t} lasts {ticks} ticks; the song's lengths are {lengths}")
        i = lengths.index(ticks)
        if cur == -1: cur = i
        elif i != cur or "restate length" in hints.get(t, ()): o.append(f"SND_LEN + {i}"); cur = i
        o.append(name)
    def rests(a, b):
        cuts = [a] + sorted(t for t, h in hints.items() if a < t < b and "rest" in h) + [b]
        for x, y in zip(cuts, cuts[1:]):
            for n in split_rest(y - x, lengths, where): put(n, "REST", x); x += n
    for i, (t, k, v) in enumerate(events):
        if k == "program":
            if t > now: rests(now, t); now = t
            if v not in instruments: raise ValueError(f"{where}: no instrument has the program number {v}")
            o.append(instruments[v])
        elif k == "on":
            if t < now: raise ValueError(f"{where}: two notes sound together at tick {t}; a channel plays one note at a time")
            if t > now: rests(now, t)
            off = next((x for x, kk, vv in events[i + 1:] if kk == "off" and vv == v), end)
            if noise and v not in DRUMS: raise ValueError(f"{where}: drum note {v} is not one of {sorted(DRUMS)}")
            put(off - t, DRUMS[v] if noise else note_name(v, where), t); now = off
    if now < end: rests(now, end)
    if not any("no end" in h for h in hints.values()): o.append("SND_END")
    return o


def read_song(path, song, lengths, instruments):
    div, tracks = midi.read(path.read_bytes()); chans = [None] * 4; q = song["quarter"]
    for tr in tracks:
        name = next((a for _, k, a, _ in tr if k == "name"), "").lower()
        if name not in TRACKS:
            if any(k == "on" for _, k, _, _ in tr): raise ValueError(f"{path.name}: track '{name}' has notes; tracks must be named {list(TRACKS)}")
            continue
        c = TRACKS[name]; ev = [(round(t * q / div), k, a) for t, k, a, _ in tr]; end = max((t for t, *_ in ev), default=0)
        parts = []; loop = None; unterminated = False
        for t, k, a in ev:
            if k == "text" and a not in HINTS: continue                # added by an editor
            if k == "marker" and a.startswith("pattern"): parts.append((int(a[7:] or 0), t, []))
            elif k == "marker" and a == "loop": loop = len(parts)
            elif k == "text" and a == "no stop": unterminated = True
            elif k in ("on", "off", "program", "text"):
                if not parts: parts.append((0, 0, []))
                if k == "off" and not any(x[1] == "on" and x[2] == a for x in parts[-1][2]) and len(parts) > 1: parts[-2][2].append((t, k, a))
                else: parts[-1][2].append((t, k, a))
        if not parts: continue
        res = []
        for i, (num, t, e) in enumerate(parts):
            stop = parts[i + 1][1] if i + 1 < len(parts) else end
            if not e or e[0][0] > t: e.insert(0, (t, "start", 0))
            res.append((num, tuple(pattern_tokens(e, stop, lengths, c == 3, instruments, f"{path.name}, {name}, pattern {num}"))))
        chans[c] = (res, loop, unterminated)
    return chans


def rows(items):
    o = []; line = []
    for x in items:
        if x.startswith("dw"): 
            if line: o.append("    db " + ", ".join(line)); line = []
            o += ["    db SND_SET", "    " + x.split("|")[0], "    db " + x.split("|")[1]]; continue
        if (x.startswith("SND_LEN") or x.startswith("SND_SET")) and line: o.append("    db " + ", ".join(line)); line = []
        line.append(x)
    return o + (["    db " + ", ".join(line)] if line else [])


def convert(assets, out):
    folder = assets / "music"; cfg = tomllib.loads((folder / "songs.toml").read_text("utf-8")); inst = {}
    for name, i in cfg["instruments"].items():
        if i["program"] in inst: raise ValueError(f"instrument {name}: program {i['program']} is used twice")
        inst[i["program"]] = (f"dw {i['wave']}|${i['level']:02X}" if "wave" in i else
                              f"SND_SET, ${i['envelope']:02X}, ${i['modulation']:02X}, ${i['duty_length']:02X}")
    L = ["; Generated from assets/music by tools/conv_music.py: edit the MIDI files and songs.toml, not this file.", 'INCLUDE "game.inc"',
         "", 'SECTION "Note Lengths", ROMX']
    for n, t in cfg["note_lengths"].items(): L += [f"NoteLengths_{n}::", "    db " + ", ".join(map(str, t))]
    songs = cfg["songs"]; L += ["", 'SECTION "Songs", ROMX']; data = {}
    for name, s in songs.items():
        ch = read_song(folder / s["file"], s, cfg["note_lengths"][s["lengths"]], inst); pats = {}; heads = []
        for c in ch:
            for num, tok in (c[0] if c else []):
                if tok not in pats: pats[tok] = num or 1000 + len(pats)
        label = {t: f"Music_{name}_p{i}" for i, t in enumerate(sorted(pats, key=pats.get), 1)}
        O = []
        for i, c in enumerate(ch):
            if not c: heads.append("0"); continue
            res, loop, unterminated = c; heads.append(f"Music_{name}_ch{i + 1}"); O.append(f"{heads[-1]}:")
            for j, (_, tok) in enumerate(res):
                if loop == j: O.append(".loop")
                O.append(f"    dw {label[tok]}")
            if loop is not None: O.append(f"    dw SND_ORDER_LOOP, {heads[-1]}.loop")
            elif not unterminated: O.append("    dw SND_ORDER_STOP")
        for t, l in label.items(): O += [f"{l}:"] + rows(t)
        data[name] = O
        s["_head"] = [f"Song_{name}::", "    db 0", f"    dw NoteLengths_{s['lengths']}", "    dw " + ", ".join(heads)]
    order = cfg["layout"]["order"]
    for x in order + [f"{k} {n}" for k in ("header", "data") for n in songs if f"{k} {n}" not in order]:
        kind, n = x.split()
        if n in songs: L += [""] + (songs[n]["_head"] if kind == "header" else data[n])
    (out / "music.asm").write_text("\n".join(L) + "\n", "utf-8")
