#!/usr/bin/env python3
"""Build a deterministic species-by-state review sheet from animation provenance."""

from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


ROOT = Path(__file__).resolve().parents[1]
PROVENANCE = ROOT / "assets/art/animation-provenance.json"
SPECIES = ["ember_fox", "moss_badger", "river_otter", "amber_beetle"]
STATES = ["idle", "attack", "special", "hit"]
STATE_LABELS = {"idle": "IDLE", "attack": "BASIC ATTACK", "special": "SPECIAL", "hit": "HIT REACTION"}
SPECIES_LABELS = {
    "ember_fox": "EMBER FOX",
    "moss_badger": "MOSS BADGER",
    "river_otter": "RIVER OTTER",
    "amber_beetle": "AMBER BEETLE",
}
CANVAS = (1392, 868)
CELL_SIZE = (336, 174)
GRID_ORIGIN = (32, 124)
GAP = 8
SPRITE_BOUNDS = (308, 108)
BACKGROUND = (23, 40, 38)
CELL_BACKGROUND = (239, 233, 210)


def digest(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def state_for(asset_id: str) -> str:
    if "idle_breathing" in asset_id:
        return "idle"
    if "special" in asset_id:
        return "special"
    if "hit_reaction" in asset_id:
        return "hit"
    if "attack" in asset_id or "shoulder_ram" in asset_id or "tail_sweep" in asset_id or "horn_thrust" in asset_id:
        return "attack"
    raise ValueError(f"unclassified animation asset: {asset_id}")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", default=".agent/evidence/animation-roster-contact-sheet-v1.png")
    args = parser.parse_args()
    output = (ROOT / args.output).resolve()
    output.parent.mkdir(parents=True, exist_ok=True)

    data = json.loads(PROVENANCE.read_text())
    matrix: dict[tuple[str, str], dict] = {}
    for entry in data["assets"]:
        if not bool(entry.get("validation", {}).get("runtime_integrated", entry.get("validation", {}).get("integrated", False))):
            continue
        asset_id = str(entry["asset_id"])
        species = next((key for key in SPECIES if asset_id.startswith(key + "_")), None)
        if species is None:
            continue
        state = state_for(asset_id)
        key = (species, state)
        if key in matrix:
            raise ValueError(f"duplicate species/state pair: {key}")
        matrix[key] = entry

    expected = {(species, state) for species in SPECIES for state in STATES}
    if set(matrix) != expected:
        raise ValueError(f"animation coverage differs from expected roster: missing={sorted(expected - set(matrix))}; extra={sorted(set(matrix) - expected)}")

    sheet = Image.new("RGB", CANVAS, BACKGROUND)
    draw = ImageDraw.Draw(sheet)
    title_font = ImageFont.load_default(size=24)
    label_font = ImageFont.load_default(size=16)
    draw.text((32, 22), "ANIMA WILDS  ·  BASE ROSTER ANIMATION REVIEW", fill=(241, 216, 156), font=title_font)
    draw.text((32, 58), "4 species | idle, attack, special and hit reaction | authored RGBA strips", fill=(216, 233, 207), font=label_font)

    for column, state in enumerate(STATES):
        x = GRID_ORIGIN[0] + column * (CELL_SIZE[0] + GAP)
        draw.text((x + 8, GRID_ORIGIN[1] - 24), STATE_LABELS[state], fill=(241, 216, 156), font=label_font)

    source_records = []
    for row, species in enumerate(SPECIES):
        y = GRID_ORIGIN[1] + row * (CELL_SIZE[1] + GAP)
        for column, state in enumerate(STATES):
            x = GRID_ORIGIN[0] + column * (CELL_SIZE[0] + GAP)
            draw.rounded_rectangle((x, y, x + CELL_SIZE[0], y + CELL_SIZE[1]), radius=9, fill=CELL_BACKGROUND)
            draw.text((x + 10, y + 8), SPECIES_LABELS[species], fill=(36, 57, 47), font=label_font)
            entry = matrix[(species, state)]
            asset_path = ROOT / entry["asset"]
            source_records.append({"asset_id": entry["asset_id"], "path": str(asset_path.relative_to(ROOT)), "sha256": digest(asset_path)})
            sprite = Image.open(asset_path).convert("RGBA")
            sprite.thumbnail(SPRITE_BOUNDS, Image.Resampling.LANCZOS)
            sprite_x = x + (CELL_SIZE[0] - sprite.width) // 2
            sprite_y = y + 34 + (SPRITE_BOUNDS[1] - sprite.height) // 2
            sheet.paste(sprite, (sprite_x, sprite_y), sprite)

    sheet.save(output, format="PNG", optimize=False, compress_level=9)
    record = {
        "schema_version": 1,
        "tool": "tools/build_animation_contact_sheet.py",
        "source_manifest": str(PROVENANCE.relative_to(ROOT)),
        "source_manifest_sha256": digest(PROVENANCE),
        "matrix": {"species": SPECIES, "states": STATES, "entries": len(matrix)},
        "canvas_size": list(CANVAS),
        "sources": source_records,
        "output": str(output.relative_to(ROOT)),
        "output_sha256": digest(output),
    }
    output.with_suffix(".json").write_text(json.dumps(record, indent=2, ensure_ascii=False) + "\n")
    print(f"animation_contact_sheet: PASS ({len(matrix)} species/state strips, sha256={record['output_sha256']}, output={record['output']})")


if __name__ == "__main__":
    main()
