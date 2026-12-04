#!/usr/bin/env python3
"""Summarize AI-lab outcomes by mirrored borrowed equipment/progression source stratum."""

import json
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
INPUT = ROOT / ".agent/evidence/ai-style-matrix-v1.json"
OUTPUT = ROOT / ".agent/evidence/competitive-loadout-source-analysis-v1.json"


def bucket() -> dict:
    return {"duel_matches": 0, "duel_blue_wins": 0, "duel_red_wins": 0, "duel_timeouts": 0,
            "team_matches": 0, "team_blue_wins": 0, "team_red_wins": 0, "team_timeouts": 0}


def key_for(record: dict) -> str:
    return "%s|%s" % (record.get("equipment_id", "") or "none", record.get("progression_stratum", "missing"))


def main() -> None:
    report = json.loads(INPUT.read_text())
    groups = defaultdict(bucket)
    for record in report["records"]:
        group = groups[key_for(record)]
        for side in ("a_blue", "b_blue"):
            result = record[side]
            group["duel_matches"] += 1
            winner = str(result.get("winner", "timeout"))
            group["duel_blue_wins"] += winner == "blue"
            group["duel_red_wins"] += winner == "red"
            group["duel_timeouts"] += winner == "timeout"
    for record in report["team_records"]:
        group = groups[key_for(record)]
        for side in ("a_blue", "b_blue"):
            result = record[side]
            group["team_matches"] += 1
            winner = str(result.get("winner", "timeout"))
            group["team_blue_wins"] += winner == "blue"
            group["team_red_wins"] += winner == "red"
            group["team_timeouts"] += winner == "timeout"
    result = {
        "schema_version": 1,
        "input_sha256": __import__("hashlib").sha256(INPUT.read_bytes()).hexdigest(),
        "matches": {"completed": report["completed_match_count"], "unresolved": report["unresolved_match_count"]},
        "source_pairing_count": len(groups),
        "source_pairings": dict(sorted(groups.items())),
        "interpretation": "Each borrowed equipment/progression stratum is mirrored across both sides. Per-stratum sample sizes are diagnostic, not balance approvals or proof of human PvP fairness.",
        "gates_approved": [],
    }
    OUTPUT.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n")
    print("analyze_competitive_sources: PASS (%d source pairings, %d completed bouts)" % (len(groups), report["completed_match_count"]))


if __name__ == "__main__":
    main()
