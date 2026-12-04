#!/usr/bin/env python3
"""Build every two-part class and elemental fusion from versioned content."""

import hashlib
import itertools
import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
CLASSES_FILE = ROOT / "content/classes.json"
ELEMENTS_FILE = ROOT / "content/elements.json"
OUTPUT_FILE = ROOT / "content/fusions.generated.json"
CLASS_NAMES = {
    "elementalist__warrior": "Vanguarda das Brasas",
    "guardian__mystic": "Bastião do Vínculo",
}
ELEMENT_NAMES = {
    "earth__fire": "Magma",
    "water__wind": "Névoa",
}


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def pair_id(a: dict, b: dict) -> tuple[dict, dict, str]:
    first, second = sorted((a, b), key=lambda value: value["id"])
    return first, second, f"{first['id']}__{second['id']}"


def build_class_fusions(classes: list[dict]) -> list[dict]:
    result = []
    for a, b in itertools.combinations(classes, 2):
        first, second, key = pair_id(a, b)
        stats = {
            stat: round((first["stats"][stat] + second["stats"][stat]) / 2.0, 2)
            for stat in ("attack", "defense", "mobility", "control", "support")
        }
        result.append({
            "id": key,
            "name": CLASS_NAMES.get(key, f"{first['fusion_prefix']} {second['fusion_suffix']}"),
            "components": [first["id"], second["id"]],
            "description": f"Une {first['role']} a {second['role']}; ganha recursos híbridos, mas aceita recuperação e custo maiores.",
            "signature": f"hybrid:{first['signature']}+{second['signature']}",
            "special_mechanics": [first["special_mechanic"], second["special_mechanic"]],
            "stats": stats,
            "resource_cost_multiplier": 1.12,
            "recovery_multiplier": 1.08,
            "budget_total": round(sum(stats.values()), 2),
        })
    return result


def color_rgb(hex_color: str) -> tuple[int, int, int]:
    value = hex_color.lstrip("#")
    return tuple(int(value[i : i + 2], 16) for i in (0, 2, 4))


def color_hex(rgb: tuple[int, int, int]) -> str:
    return "#" + "".join(f"{max(0, min(255, channel)):02x}" for channel in rgb)


def build_element_fusions(elements: list[dict]) -> list[dict]:
    result = []
    for a, b in itertools.combinations(elements, 2):
        first, second, key = pair_id(a, b)
        color_a = color_rgb(first["color"])
        color_b = color_rgb(second["color"])
        color = tuple(round((left + right) / 2) for left, right in zip(color_a, color_b))
        result.append({
            "id": key,
            "name": ELEMENT_NAMES.get(key, f"{first['fusion_prefix']} {second['fusion_suffix']}"),
            "components": [first["id"], second["id"]],
            "description": f"Combina {first['behavior']} com {second['behavior']}; aplica os dois efeitos sob um orçamento de poder compartilhado.",
            "status_effects": [first["status"], second["status"]],
            "behavior": [first["behavior"], second["behavior"]],
            "color": color_hex(color),
            "power_multiplier": round(0.90 + (first["power"] + second["power"]) * 0.025, 3),
            "area_multiplier": round(0.94 + (first["power"] + second["power"]) * 0.015, 3),
            "resource_cost_multiplier": 1.15,
        })
    return result


def main() -> None:
    classes_data = json.loads(CLASSES_FILE.read_text())
    elements_data = json.loads(ELEMENTS_FILE.read_text())
    classes = classes_data["classes"]
    elements = elements_data["elements"]
    catalog = {
        "schema_version": 1,
        "content_version": "0.1.0",
        "generator": "tools/generate_fusions.py",
        "generator_sha256": sha256(Path(__file__).resolve()),
        "sources": {
            "classes.json": sha256(CLASSES_FILE),
            "elements.json": sha256(ELEMENTS_FILE),
        },
        "class_fusions": build_class_fusions(classes),
        "element_fusions": build_element_fusions(elements),
    }
    OUTPUT_FILE.write_text(json.dumps(catalog, indent=2, ensure_ascii=False) + "\n")
    print(f"generated {len(catalog['class_fusions'])} class and {len(catalog['element_fusions'])} elemental fusions")


if __name__ == "__main__":
    main()
