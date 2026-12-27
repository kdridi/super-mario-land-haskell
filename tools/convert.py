"""Convert every asset of assets/ into RGBDS source files (called by build.py; run alone it writes to build/gen)."""
import pathlib, sys
import conv_graphics, conv_levels, conv_music


def all_assets(root, out):
    out.mkdir(parents=True, exist_ok=True)
    for m in (conv_graphics, conv_levels, conv_music):
        try: m.convert(root / "assets", out)
        except (ValueError, KeyError) as e: sys.exit(f"asset error ({m.__name__}): {e}")


if __name__ == "__main__":
    r = pathlib.Path(__file__).resolve().parent.parent
    all_assets(r, r / "build" / "gen")
