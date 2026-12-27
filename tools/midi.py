"""Minimal Standard MIDI File reader and writer (standard library only)."""
import struct


def vlq(n):
    o = [n & 127]; n >>= 7
    while n: o.insert(0, n & 127 | 128); n >>= 7
    return bytes(o)


def write(division, tracks):
    """tracks: list of lists of (time, order, raw event bytes without delta). Returns the file bytes."""
    out = struct.pack(">4sIHHH", b"MThd", 6, 1, len(tracks), division)
    for ev in tracks:
        t = 0; b = b""
        for time, _, raw in sorted(ev, key=lambda e: (e[0], e[1])): b += vlq(time - t) + raw; t = time
        b += b"\0\xff\x2f\0"; out += b"MTrk" + struct.pack(">I", len(b)) + b
    return out


def meta(kind, text): d = text if isinstance(text, bytes) else text.encode("utf-8"); return bytes([255, kind]) + vlq(len(d)) + d


def read(data):
    """Return (division, tracks); a track is a list of (time, kind, a, b): kind 'on' 'off' 'program' 'marker' 'text' 'name' 'end'."""
    if data[:4] != b"MThd": raise ValueError("not a MIDI file")
    n, fmt, ntr, div = struct.unpack(">IHHH", data[4:14]); p = 8 + n; tracks = []
    if div & 0x8000: raise ValueError("SMPTE time division is not supported")
    while p < len(data):
        k, n = struct.unpack(">4sI", data[p:p + 8]); p += 8; end = p + n
        if k != b"MTrk": p = end; continue
        t = 0; status = 0; ev = []
        def var():
            nonlocal p
            v = 0
            while True:
                c = data[p]; p += 1; v = v << 7 | c & 127
                if c < 128: return v
        while p < end:
            t += var()
            if data[p] & 128: status = data[p]; p += 1
            if status == 255:
                k = data[p]; p += 1; n = var(); d = data[p:p + n]; p += n
                name = {1: "text", 3: "name", 6: "marker", 0x2F: "end"}.get(k)
                if name: ev.append((t, name, d.decode("utf-8", "replace"), 0))
            elif status in (0xF0, 0xF7): n = var(); p += n
            else:
                h, c = status >> 4, status & 15
                a = data[p]; b = data[p + 1] if h not in (12, 13) else 0; p += 1 if h in (12, 13) else 2
                if h == 9 and b: ev.append((t, "on", a, c))
                elif h in (8, 9): ev.append((t, "off", a, c))
                elif h == 12: ev.append((t, "program", a, c))
        tracks.append(ev); p = end
    return div, tracks
