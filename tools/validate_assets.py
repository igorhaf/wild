#!/usr/bin/env python3
"""Check generated creature assets against their recorded provenance."""

import hashlib
import json
from pathlib import Path
import wave

from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
PROVENANCE = ROOT / "assets/art/creature-quartet.provenance.json"


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as source:
        for block in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def main() -> None:
    data = json.loads(PROVENANCE.read_text())
    source = ROOT / data["source_file"]
    assert sha256(source) == data["source_sha256"], "source art hash differs from provenance"
    assert sha256(ROOT / "tools/split_creature_sheet.py") == data["generator_sha256"], "art pipeline hash differs from provenance"
    for asset in data["derivatives"]:
        path = ROOT / asset["path"]
        image = Image.open(path)
        assert image.mode == "RGBA", f"{asset['path']} must preserve alpha"
        assert image.size == tuple(asset["size"]), f"{asset['path']} dimensions changed"
        assert image.getchannel("A").getbbox(), f"{asset['path']} is fully transparent"
        assert sha256(path) == asset["sha256"], f"{asset['path']} hash differs from provenance"
    audio = json.loads((ROOT / "assets/audio/manifest.json").read_text())
    assert sha256(ROOT / "tools/generate_audio.py") == audio["generator_sha256"], "audio pipeline hash differs from manifest"
    for asset in audio["assets"]:
        path = ROOT / asset["path"]
        assert sha256(path) == asset["sha256"], f"{asset['path']} hash differs from manifest"
        if "loop_seconds" in asset:
            with wave.open(str(path), "rb") as stream:
                assert stream.getnchannels() == audio["channels"]
                assert stream.getframerate() == audio["sample_rate_hz"]
                assert abs(stream.getnframes() / stream.getframerate() - float(asset["loop_seconds"])) < 0.001
    bosses = json.loads((ROOT / "assets/bosses/provenance.json").read_text())
    for asset in bosses["assets"]:
        path = ROOT / asset["path"]
        image = Image.open(path)
        assert image.mode == "RGBA" and list(image.size) == asset["size"]
        assert image.getchannel("A").getbbox(), f"{asset['path']} is fully transparent"
        assert sha256(path) == asset["sha256"], f"{asset['path']} hash differs from boss provenance"
    evolution = json.loads((ROOT / "assets/art/evolution-provenance.json").read_text())
    assert sha256(ROOT / "tools/process_evolution_art.py") == evolution["generator_sha256"], "evolution art pipeline hash differs from manifest"
    for asset in evolution["assets"]:
        source_path = ROOT / asset["source_path"]
        path = ROOT / asset["path"]
        assert sha256(source_path) == asset["source_sha256"], f"{asset['source_path']} hash differs from provenance"
        assert sha256(path) == asset["sha256"], f"{asset['path']} hash differs from provenance"
        image = Image.open(path)
        assert image.mode == "RGBA" and list(image.size) == asset["dimensions"]
        assert image.getchannel("A").getbbox(), f"{asset['path']} is fully transparent"
        assert (ROOT / asset["reference"]).is_file()
    animation = json.loads((ROOT / "assets/art/animation-provenance.json").read_text())
    integrated_animation_assets = 0
    for entry in animation["assets"]:
        animation_path = ROOT / entry["asset"]
        animation_image = Image.open(animation_path)
        assert sha256(animation_path) == entry["asset_sha256"], f"{entry['asset']} hash differs from provenance"
        assert animation_image.mode == "RGBA", f"{entry['asset']} must preserve RGBA transparency"
        layout = entry["layout"]
        columns = int(layout["columns"])
        rows = int(layout["rows"])
        frame_width = int(layout["frame_width"])
        frame_height = int(layout["frame_height"])
        assert columns > 0 and rows > 0 and frame_width > 0 and frame_height > 0
        assert animation_image.size == (columns * frame_width, rows * frame_height), f"{entry['asset']} dimensions do not match its frame grid"
        alpha = animation_image.getchannel("A")
        assert alpha.getbbox(), f"{entry['asset']} is fully transparent"
        assert alpha.getextrema()[0] == 0, f"{entry['asset']} must contain genuinely transparent pixels"
        for row in range(rows):
            for column in range(columns):
                frame = alpha.crop((column * frame_width, row * frame_height, (column + 1) * frame_width, (row + 1) * frame_height))
                assert frame.getbbox(), f"{entry['asset']} frame {row * columns + column} is empty"
        assert (ROOT / entry["source_reference"]).is_file()
        assert sha256(ROOT / entry["source_reference"]) == entry["source_reference_sha256"]
        integrated_animation_assets += int(bool(entry.get("validation", {}).get("runtime_integrated", entry.get("validation", {}).get("integrated", False))))
    background = json.loads((ROOT / "assets/backgrounds/mosslight-grove.provenance.json").read_text())
    assert sha256(ROOT / background["source_file"]) == background["source_sha256"]
    assert sha256(ROOT / background["generator_file"]) == background["generator_sha256"]
    background_path = ROOT / background["output_file"]
    background_image = Image.open(background_path)
    assert background_image.mode == "RGB" and list(background_image.size) == background["dimensions"]
    assert len(background_image.getcolors(maxcolors=257) or []) <= background["palette_colors"]
    assert sha256(background_path) == background["output_sha256"]
    print(f"validate_assets: PASS ({len(data['derivatives'])} base, {len(evolution['assets'])} evolved, {len(animation['assets'])} creature animation strips ({integrated_animation_assets} runtime-integrated), {len(bosses['assets'])} original bosses, {len(audio['assets'])} audio assets including loop-duration validation, Mosslight background, provenance hashes)")


if __name__ == "__main__":
    main()
