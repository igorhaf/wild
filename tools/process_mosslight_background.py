#!/usr/bin/env python3
"""Create a deterministic 640x360 palette-reduced background from the archived source."""

from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "assets/backgrounds/mosslight-grove-source.png"
OUTPUT = ROOT / "assets/backgrounds/mosslight-grove-background.png"


def main() -> None:
    with Image.open(SOURCE) as source:
        rgb = source.convert("RGB").resize((640, 360), Image.Resampling.LANCZOS)
        indexed = rgb.quantize(colors=96, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.FLOYDSTEINBERG)
        indexed.convert("RGB").save(OUTPUT, format="PNG", optimize=False, compress_level=9)
    with Image.open(OUTPUT) as result:
        assert result.size == (640, 360)
        assert result.mode == "RGB"
    print(f"process_mosslight_background: PASS {OUTPUT.relative_to(ROOT)} 640x360 96-color palette")


if __name__ == "__main__":
    main()
