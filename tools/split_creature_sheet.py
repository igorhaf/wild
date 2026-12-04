#!/usr/bin/env python3
"""Deterministically split the generated 2x2 character concept sheet."""

from collections import deque
import hashlib
import json
from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "assets/art/concepts/creature-quartet-source.png"
DEST = ROOT / "assets/creatures"
NAMES = ("ember_fox", "moss_badger", "river_otter", "amber_beetle")
PROVENANCE = ROOT / "assets/art/creature-quartet.provenance.json"


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def largest_alpha_component(image: Image.Image, threshold: int = 24):
    rgba = image.convert("RGBA")
    alpha = rgba.getchannel("A")
    width, height = rgba.size
    data = alpha.load()
    seen = bytearray(width * height)
    largest = []

    for y in range(height):
        for x in range(width):
            pos = y * width + x
            if seen[pos] or data[x, y] < threshold:
                continue
            seen[pos] = 1
            queue = deque([pos])
            component = []
            while queue:
                item = queue.popleft()
                component.append(item)
                px, py = item % width, item // width
                for ny in range(max(0, py - 1), min(height, py + 2)):
                    for nx in range(max(0, px - 1), min(width, px + 2)):
                        neighbor = ny * width + nx
                        if not seen[neighbor] and data[nx, ny] >= threshold:
                            seen[neighbor] = 1
                            queue.append(neighbor)
            if len(component) > len(largest):
                largest = component

    if not largest:
        raise ValueError("No visible creature component found")
    xs = [item % width for item in largest]
    ys = [item // width for item in largest]
    return rgba.crop((min(xs), min(ys), max(xs) + 1, max(ys) + 1))


def main():
    sheet = Image.open(SOURCE).convert("RGBA")
    width, height = sheet.size
    if width != height or width % 2:
        raise ValueError(f"Expected square even-sized sheet, got {sheet.size}")
    mid_x, mid_y = width // 2, height // 2
    boxes = (
        (0, 0, mid_x, mid_y),
        (mid_x, 0, width, mid_y),
        (0, mid_y, mid_x, height),
        (mid_x, mid_y, width, height),
    )
    DEST.mkdir(parents=True, exist_ok=True)
    derivatives = []
    for name, box in zip(NAMES, boxes):
        sprite = largest_alpha_component(sheet.crop(box))
        output = DEST / f"{name}.png"
        sprite.save(output, optimize=True)
        derivatives.append({
            "path": str(output.relative_to(ROOT)),
            "sha256": sha256(output),
            "size": [sprite.width, sprite.height],
            "mode": "RGBA",
            "generator": "tools/split_creature_sheet.py",
        })
        print(f"{name}: {sprite.width}x{sprite.height}")
    metadata = json.loads(PROVENANCE.read_text())
    metadata["source_sha256"] = sha256(SOURCE)
    metadata["generator_sha256"] = sha256(Path(__file__).resolve())
    metadata["derivatives"] = derivatives
    PROVENANCE.write_text(json.dumps(metadata, indent=2, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    main()
