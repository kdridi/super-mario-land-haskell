"""Minimal PNG reader and writer (standard library only) for four-shade Game Boy pictures."""
import struct, zlib

SHADES = [(255, 255, 255), (170, 170, 170), (85, 85, 85), (0, 0, 0)]     # colour numbers 0-3


def write(path, width, height, pixels):
    """pixels: rows of colour numbers 0-3. Written as a 2-bit indexed PNG; the file changes only if needed."""
    rows = b""
    for y in range(height):
        row = pixels[y]; out = bytearray((width + 3) // 4)
        for x, c in enumerate(row): out[x >> 2] |= c << (6 - 2 * (x & 3))
        rows += b"\0" + out
    chunk = lambda k, d: struct.pack(">I", len(d)) + k + d + struct.pack(">I", zlib.crc32(k + d))
    data = (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 2, 3, 0, 0, 0))
            + chunk(b"PLTE", bytes(v for s in SHADES for v in s)) + chunk(b"IDAT", zlib.compress(rows, 9)) + chunk(b"IEND", b""))
    if not path.exists() or path.read_bytes() != data: path.write_bytes(data)


def read(path):
    """Return (width, height, rows of colour numbers 0-3). Any non-interlaced PNG whose colours are close to the
    four shades is accepted: editors are free to save as indexed, grey or true colour."""
    d = path.read_bytes()
    if d[:8] != b"\x89PNG\r\n\x1a\n": raise ValueError(f"{path}: not a PNG file")
    p, idat, plte, trns = 8, b"", b"", b""
    while p < len(d):
        n, k = struct.unpack(">I4s", d[p:p + 8]); body = d[p + 8:p + 8 + n]; p += 12 + n
        if k == b"IHDR": w, h, depth, kind, _, _, lace = struct.unpack(">IIBBBBB", body)
        elif k == b"PLTE": plte = body
        elif k == b"tRNS": trns = body
        elif k == b"IDAT": idat += body
    if lace: raise ValueError(f"{path}: save it without interlacing")
    ch = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[kind]; bpp = max(1, ch * depth // 8); stride = (w * ch * depth + 7) // 8
    raw = zlib.decompress(idat); prev = bytearray(stride); rows = []; cache = {}

    def shade(rgb, x, y):
        if rgb not in cache:
            lum = (299 * rgb[0] + 587 * rgb[1] + 114 * rgb[2]) / 1000; i = min(range(4), key=lambda i: abs(SHADES[i][0] - lum))
            if abs(SHADES[i][0] - lum) > 24 or max(rgb) - min(rgb) > 48: raise ValueError(f"{path}: pixel ({x}, {y}) colour {rgb} is not one of the four shades {SHADES}")
            cache[rgb] = i
        return cache[rgb]
    for y in range(h):
        f, line = raw[y * (stride + 1)], bytearray(raw[y * (stride + 1) + 1:(y + 1) * (stride + 1)])
        for i in range(stride):
            a = line[i - bpp] if i >= bpp else 0; b = prev[i]; c = prev[i - bpp] if i >= bpp else 0
            if f == 1: line[i] = line[i] + a & 255
            elif f == 2: line[i] = line[i] + b & 255
            elif f == 3: line[i] = line[i] + (a + b >> 1) & 255
            elif f == 4:
                q = a + b - c; pa, pb, pc = abs(q - a), abs(q - b), abs(q - c)
                line[i] = line[i] + (a if pa <= pb and pa <= pc else b if pb <= pc else c) & 255
        prev = line; row = []
        for x in range(w):
            if depth < 8: v = [line[x * depth >> 3] >> (8 - depth - (x * depth & 7)) & ((1 << depth) - 1)]
            else: v = [line[(x * ch + j) * depth // 8] for j in range(ch)]
            if kind == 3: rgb = tuple(plte[3 * v[0]:3 * v[0] + 3])
            elif kind in (0, 4): g = v[0] * 255 // ((1 << min(depth, 8)) - 1); rgb = (g, g, g)
            else: rgb = tuple(v[:3])
            if kind == 6 and v[3] < 128 or kind == 3 and v[0] < len(trns) and trns[v[0]] < 128: rgb = SHADES[0]
            row.append(shade(rgb, x, y))
        rows.append(row)
    return w, h, rows


def tiles(path):
    """The 8 x 8 tiles of a picture, left to right then top to bottom, 16 bytes each (Game Boy 2bpp)."""
    w, h, rows = read(path)
    if w % 8 or h % 8: raise ValueError(f"{path}: width and height must be multiples of 8 (they are {w} x {h})")
    out = []
    for ty in range(0, h, 8):
        for tx in range(0, w, 8):
            t = bytearray()
            for y in range(8):
                px = rows[ty + y][tx:tx + 8]
                t.append(sum((c & 1) << 7 - i for i, c in enumerate(px))); t.append(sum((c >> 1) << 7 - i for i, c in enumerate(px)))
            out.append(bytes(t))
    return out


def picture(tile_list, columns=16):
    """Inverse of tiles(): rows of colour numbers for a list of 16-byte tiles."""
    n = (len(tile_list) + columns - 1) // columns; rows = [[0] * (8 * columns) for _ in range(8 * n)]
    for i, t in enumerate(tile_list):
        for y in range(8):
            for x in range(8): rows[i // columns * 8 + y][i % columns * 8 + x] = (t[2 * y] >> 7 - x & 1) | (t[2 * y + 1] >> 7 - x & 1) << 1
    return 8 * columns, 8 * n, rows
