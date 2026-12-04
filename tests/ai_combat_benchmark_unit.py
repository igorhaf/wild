#!/usr/bin/env python3
"""Fast invariants for the resumable combat benchmark aggregator."""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import run_ai_combat_benchmark as benchmark


def result(winner: str, final_hash: str) -> dict:
    return {
        "winner": winner,
        "ticks": 600,
        "final_hash": final_hash,
        "metrics": {"blue_damage": 12.0, "red_damage": 8.0, "blue_hits": 2, "red_hits": 1},
    }


def main() -> None:
    interval = benchmark.wilson(50, 100)
    assert interval is not None and interval["lower_95"] < 0.5 < interval["upper_95"]
    assert benchmark.wilson(100, 100)["lower_95"] > 0.95

    duel = {
        "style_id": "aggressive",
        "loadout_kind": "base",
        "creature_a": "ember_fox",
        "creature_b": "moss_badger",
        "class_a": "warrior",
        "class_b": "guardian",
        "element_a": "fire",
        "element_b": "water",
        "equipment_id": "",
        "progression_stratum": "sprout",
        "a_blue": result("blue", "hash-a"),
        "b_blue": result("blue", "hash-b"),
    }
    team = dict(duel)
    report = {"records": [duel], "team_records": [team]}
    aggregate = benchmark.fresh_aggregate()
    benchmark.aggregate_report(aggregate, report)
    digest = benchmark.batch_digest(aggregate)
    assert digest["matches"]["matches"] == 4, "two orientations per duel and team group must count once"
    assert digest["duels"]["matches"] == 2 and digest["teams"]["matches"] == 2
    assert digest["matches"]["completed"] == 4 and digest["matches"]["timeouts"] == 0
    assert digest["by_class"]["warrior"]["exposures"] == 2
    assert digest["by_class"]["guardian"]["exposures"] == 2
    assert digest["final_state_hash_observations"] == 4
    assert digest["unique_final_hashes_within_batch_sum"] == 2
    assert digest["by_style"]["aggressive"]["mean_duration_seconds"] == 10.0

    restored = benchmark.restore_aggregate(benchmark.jsonable(aggregate))
    benchmark.aggregate_report(restored, report)
    assert benchmark.batch_digest(restored)["matches"]["matches"] == 8, "serialized aggregate must resume without recounting prior samples"
    print("ai_combat_benchmark_unit: PASS Wilson intervals, orientations, metrics and resumable aggregation")


if __name__ == "__main__":
    main()
