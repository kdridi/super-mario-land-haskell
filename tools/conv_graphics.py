"""assets/graphics/*.png + graphics.toml -> tile data."""
import tomllib, png


def convert(assets, out):
    cfg = tomllib.loads((assets / "graphics" / "graphics.toml").read_text("utf-8"))
    lines = ["; Generated from assets/graphics by tools/conv_graphics.py: edit the pictures, not this file."]
    for name, g in cfg.items():
        t = png.tiles(assets / "graphics" / g["file"])
        n = g["tiles"]
        if len(t) < n: raise ValueError(f'{g["file"]}: {len(t)} tiles, but the program loads {n}')
        if any(any(x) for x in t[n:]): raise ValueError(f'{g["file"]}: something is drawn after tile {n - 1}, the last one stored')
        lines += ["", f'SECTION "Graphics {name}", ROMX', f"Gfx_{name}::"]
        lines += ["    db " + ", ".join(f"${b:02X}" for b in x) for x in t[:n]]
    (out / "graphics.asm").write_text("\n".join(lines) + "\n", "utf-8")
