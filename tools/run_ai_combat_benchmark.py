#!/usr/bin/env python3
"""Resumable, seeded and resource-bounded AI combat matrix benchmark."""

from __future__ import annotations

import argparse
import hashlib
import json
import math
import os
import subprocess
import sys
import time
from collections import defaultdict
from pathlib import Path
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
MATRIX_SCRIPT = ROOT / "tools/run_ai_style_matrix.gd"
BENCHMARK_SCRIPT = Path(__file__).resolve()
DEFAULT_MANIFEST = ROOT / ".agent/evidence/ai-combat-benchmark-progress.json"
BATCH_REPORT = ROOT / ".agent/evidence/ai-style-matrix-batch.json"
BATCH_LOG = ROOT / ".agent/logs/ai-combat-benchmark-batch.log"
BATCH_SIZE = 432
MAX_BATCH_SECONDS = 180
Z95 = 1.959963984540054
INPUT_PATHS = [
    ROOT / "content/combat_tuning.json",
    ROOT / "content/competitive_loadout_sources.json",
    ROOT / "content/classes.json",
    ROOT / "content/elements.json",
    ROOT / "content/fusions.generated.json",
    ROOT / "content/arena_roster.json",
    MATRIX_SCRIPT,
    ROOT / "scripts/arena.gd",
    ROOT / "scripts/combat_agent.gd",
    ROOT / "scripts/competitive_capacity.gd",
    BENCHMARK_SCRIPT,
]


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def empty_counter() -> dict[str, Any]:
    return {
        "matches": 0,
        "completed": 0,
        "timeouts": 0,
        "exposures": 0,
        "wins": 0,
        "losses": 0,
        "blue_wins": 0,
        "red_wins": 0,
        "duration_ticks_sum": 0,
        "duration_ticks_min": None,
        "duration_ticks_max": 0,
        "total_damage_sum": 0.0,
        "total_damage_min": None,
        "total_damage_max": 0.0,
        "metric_sums": {},
        "duration_histogram_ticks": {"0-300": 0, "301-600": 0, "601-900": 0, "901-1800": 0, "1801-3600": 0, "3601-7200": 0, ">7200": 0},
        "damage_histogram": {"0-25": 0, "25-50": 0, "50-75": 0, "75-100": 0, "100-150": 0, "150-200": 0, ">200": 0},
    }


def add_match(counter: dict[str, Any], result: dict[str, Any]) -> None:
    counter["matches"] += 1
    winner = str(result.get("winner", "timeout"))
    if winner == "timeout":
        counter["timeouts"] += 1
        return
    counter["completed"] += 1
    counter[f"{winner}_wins"] += 1
    ticks = int(result.get("ticks", 0))
    metrics = result.get("metrics", {})
    damage = float(metrics.get("blue_damage", 0.0)) + float(metrics.get("red_damage", 0.0))
    counter["duration_ticks_sum"] += ticks
    counter["duration_ticks_min"] = ticks if counter["duration_ticks_min"] is None else min(counter["duration_ticks_min"], ticks)
    counter["duration_ticks_max"] = max(counter["duration_ticks_max"], ticks)
    counter["total_damage_sum"] += damage
    counter["total_damage_min"] = damage if counter["total_damage_min"] is None else min(counter["total_damage_min"], damage)
    counter["total_damage_max"] = max(counter["total_damage_max"], damage)
    duration_bins = counter["duration_histogram_ticks"]
    duration_bins["0-300" if ticks <= 300 else "301-600" if ticks <= 600 else "601-900" if ticks <= 900 else "901-1800" if ticks <= 1800 else "1801-3600" if ticks <= 3600 else "3601-7200" if ticks <= 7200 else ">7200"] += 1
    damage_bins = counter["damage_histogram"]
    damage_bins["0-25" if damage < 25 else "25-50" if damage < 50 else "50-75" if damage < 75 else "75-100" if damage < 100 else "100-150" if damage < 150 else "150-200" if damage < 200 else ">200"] += 1
    for metric, value in metrics.items():
        if isinstance(value, (int, float)) and not isinstance(value, bool):
            counter["metric_sums"][metric] = float(counter["metric_sums"].get(metric, 0.0)) + float(value)


def add_exposure(counter: dict[str, int], won: bool) -> None:
    counter["exposures"] += 1
    counter["wins"] += int(won)
    counter["losses"] += int(not won)


def wilson(wins: int, n: int) -> dict[str, float] | None:
    if n <= 0:
        return None
    p = wins / n
    z2 = Z95 * Z95
    denominator = 1.0 + z2 / n
    center = (p + z2 / (2 * n)) / denominator
    half = Z95 * math.sqrt((p * (1 - p) + z2 / (4 * n)) / n) / denominator
    return {"rate": p, "lower_95": max(0.0, center - half), "upper_95": min(1.0, center + half)}


def fresh_aggregate() -> dict[str, Any]:
    return {
        "matches": empty_counter(),
        "duels": empty_counter(),
        "teams": empty_counter(),
        "by_style": defaultdict(empty_counter),
        "by_style_pair": defaultdict(empty_counter),
        "by_loadout_kind": defaultdict(empty_counter),
        "by_class": defaultdict(lambda: {"exposures": 0, "wins": 0, "losses": 0}),
        "by_element": defaultdict(lambda: {"exposures": 0, "wins": 0, "losses": 0}),
        "by_class_fusion": defaultdict(lambda: {"exposures": 0, "wins": 0, "losses": 0}),
        "by_element_fusion": defaultdict(lambda: {"exposures": 0, "wins": 0, "losses": 0}),
        "by_equipment_stratum": defaultdict(empty_counter),
        "by_matchup": defaultdict(empty_counter),
        "final_state_hash_observations": 0,
        "unique_final_hashes_within_batch_sum": 0,
    }


def restore_aggregate(raw: dict[str, Any]) -> dict[str, Any]:
    aggregate = dict(raw)
    aggregate["by_style"] = defaultdict(empty_counter, raw.get("by_style", {}))
    aggregate["by_style_pair"] = defaultdict(empty_counter, raw.get("by_style_pair", {}))
    aggregate["by_loadout_kind"] = defaultdict(empty_counter, raw.get("by_loadout_kind", {}))
    aggregate["by_equipment_stratum"] = defaultdict(empty_counter, raw.get("by_equipment_stratum", {}))
    aggregate["by_matchup"] = defaultdict(empty_counter, raw.get("by_matchup", {}))
    for key in ("by_class", "by_element", "by_class_fusion", "by_element_fusion"):
        aggregate[key] = defaultdict(lambda: {"exposures": 0, "wins": 0, "losses": 0}, raw.get(key, {}))
    return aggregate


def aggregate_report(agg: dict[str, Any], report: dict[str, Any]) -> None:
    batch_hashes = set()
    hash_observations = 0
    for records in (report["records"], report["team_records"]):
        for record in records:
            for field in ("a_blue", "b_blue"):
                final_hash = str(record[field].get("final_hash", ""))
                if final_hash:
                    batch_hashes.add(final_hash)
                    hash_observations += 1
    agg["final_state_hash_observations"] += hash_observations
    agg["unique_final_hashes_within_batch_sum"] += len(batch_hashes)
    for team_mode, records, category in ((False, report["records"], "duels"), (True, report["team_records"], "teams")):
        for record in records:
            style = str(record["style_id"])
            kind = str(record.get("loadout_kind", "base"))
            stratum = str(record.get("progression_stratum", "unknown"))
            equipment = str(record.get("equipment_id", "none")) or "none"
            matchup = f"{record.get('style_a', style)}|{record.get('style_b', style)}|{kind}|{record['creature_a']}|{record['creature_b']}"
            left = {"class": record["class_a"], "element": record["element_a"], "class_fusion": record.get("class_fusion_a", ""), "element_fusion": record.get("element_fusion_a", "")}
            right = {"class": record["class_b"], "element": record["element_b"], "class_fusion": record.get("class_fusion_b", ""), "element_fusion": record.get("element_fusion_b", "")}
            for field, blue_fighter, red_fighter in (("a_blue", left, right), ("b_blue", right, left)):
                result = record[field]
                winner_side = str(result.get("winner", "timeout"))
                add_match(agg["matches"], result)
                add_match(agg[category], result)
                add_match(agg["by_loadout_kind"][kind], result)
                add_match(agg["by_equipment_stratum"][f"{equipment}|{stratum}"], result)
                add_match(agg["by_matchup"][matchup], result)
                blue_style = str(record.get("style_a", style) if field == "a_blue" else record.get("style_b", style))
                red_style = str(record.get("style_b", style) if field == "a_blue" else record.get("style_a", style))
                pair_id = f"{blue_style}|{red_style}"
                add_match(agg["by_style_pair"][pair_id], result)
                for agent_style, side in ((blue_style, "blue"), (red_style, "red")):
                    agent_counts = agg["by_style"][agent_style]
                    add_match(agent_counts, result)
                    agent_counts["exposures"] += 1
                    agent_won = winner_side == side
                    agent_counts["wins"] += int(agent_won)
                    agent_counts["losses"] += int(winner_side != "timeout" and not agent_won)
                    if winner_side != "timeout":
                        agent_counts["agent_damage_sum"] = float(agent_counts.get("agent_damage_sum", 0.0)) + float(result.get("metrics", {}).get(f"{side}_damage", 0.0))
                if winner_side != "timeout" and not team_mode and kind == "base":
                    add_exposure(agg["by_class"][blue_fighter["class"]], winner_side == "blue")
                    add_exposure(agg["by_class"][red_fighter["class"]], winner_side == "red")
                    add_exposure(agg["by_element"][blue_fighter["element"]], winner_side == "blue")
                    add_exposure(agg["by_element"][red_fighter["element"]], winner_side == "red")
                if winner_side != "timeout" and not team_mode and kind == "fused_class_and_element":
                    add_exposure(agg["by_class_fusion"][blue_fighter["class_fusion"]], winner_side == "blue")
                    add_exposure(agg["by_class_fusion"][red_fighter["class_fusion"]], winner_side == "red")
                    add_exposure(agg["by_element_fusion"][blue_fighter["element_fusion"]], winner_side == "blue")
                    add_exposure(agg["by_element_fusion"][red_fighter["element_fusion"]], winner_side == "red")


def jsonable(value: Any) -> Any:
    if isinstance(value, defaultdict):
        value = dict(value)
    if isinstance(value, dict):
        return {str(k): jsonable(v) for k, v in value.items()}
    if isinstance(value, set):
        return sorted(value)
    if isinstance(value, list):
        return [jsonable(x) for x in value]
    return value


def with_intervals(groups: dict[str, Any]) -> dict[str, Any]:
    output = {}
    for key, counts in groups.items():
        result = dict(counts)
        result["wilson_95"] = wilson(int(counts["wins"]), int(counts["exposures"]))
        output[key] = result
    return output


def batch_digest(aggregate: dict[str, Any]) -> dict[str, Any]:
    value = jsonable(aggregate)
    for name in ("matches", "duels", "teams", "by_style", "by_style_pair", "by_loadout_kind", "by_equipment_stratum", "by_matchup"):
        groups = value[name].values() if isinstance(value[name], dict) and name not in {"matches", "duels", "teams"} else (value[name],)
        for counter in groups:
            completed = int(counter["completed"])
            counter["mean_duration_seconds"] = counter["duration_ticks_sum"] / max(1, completed) / 60.0
            counter["mean_total_damage"] = counter["total_damage_sum"] / max(1, completed)
            counter["mean_metric_values_per_match"] = {key: total / max(1, completed) for key, total in counter["metric_sums"].items()}
    value["class_win_rates"] = with_intervals(value["by_class"])
    value["element_win_rates"] = with_intervals(value["by_element"])
    value["class_fusion_win_rates"] = with_intervals(value["by_class_fusion"])
    value["element_fusion_win_rates"] = with_intervals(value["by_element_fusion"])
    value["style_win_rates"] = with_intervals(value["by_style"])
    value["style_pair_blue_win_rates"] = {
        key: {"blue_wins": counts["blue_wins"], "matches": counts["completed"], "wilson_95": wilson(int(counts["blue_wins"]), int(counts["completed"]))}
        for key, counts in value["by_style_pair"].items()
    }
    anomalies = []
    for dimension, scores in (
        ("class", value["class_win_rates"]),
        ("element", value["element_win_rates"]),
        ("class_fusion", value["class_fusion_win_rates"]),
        ("element_fusion", value["element_fusion_win_rates"]),
    ):
        for option_id, score in scores.items():
            if score["exposures"] and (score["wilson_95"]["lower_95"] > 0.55 or score["wilson_95"]["upper_95"] < 0.45):
                anomalies.append({"kind": f"{dimension}_outside_initial_target", "id": option_id, **score})
    recommendations = []
    if any(anomaly["kind"] == "unresolved_matches" for anomaly in anomalies):
        recommendations.append("Repair stalls and incomplete outcomes before using this batch for balance decisions.")
    if any(anomaly["kind"].endswith("side_advantage_ci") for anomaly in anomalies):
        recommendations.append("Inspect side initialization, action ordering, targeting and spawn geometry before changing fighter coefficients.")
    if any("outside_initial_target" in anomaly["kind"] for anomaly in anomalies):
        recommendations.append("Review outlying class/element/fusion interactions with larger independent-seed samples; do not auto-tune from this report.")
    if not recommendations:
        recommendations.append("Continue stratified sampling and review interaction-specific telemetry before approving balance.")
    if value["matches"]["timeouts"]:
        anomalies.append({"kind": "unresolved_matches", "count": value["matches"]["timeouts"]})
    if value["matches"]["red_wins"] > value["matches"]["blue_wins"]:
        side = wilson(value["matches"]["red_wins"], value["matches"]["completed"])
        if side and side["lower_95"] > 0.5:
            anomalies.append({"kind": "red_side_advantage_ci", **side})
    else:
        side = wilson(value["matches"]["blue_wins"], value["matches"]["completed"])
        if side and side["lower_95"] > 0.5:
            anomalies.append({"kind": "blue_side_advantage_ci", **side})
    value["anomalies"] = anomalies
    value["recommendations"] = recommendations
    value["interpretation"] = "AI self-play diagnostic only; Wilson intervals summarize sampled exposures and do not establish human competitive balance."
    return value


def save_manifest(path: Path, manifest: dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    temp = path.with_suffix(path.suffix + ".tmp")
    temp.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n")
    temp.replace(path)


def run(args: argparse.Namespace) -> int:
    godot = args.godot or os.environ.get("GODOT_BIN", "godot")
    manifest_path = Path(args.manifest).resolve()
    script_hash = sha256(MATRIX_SCRIPT)
    if manifest_path.exists() and not args.reset:
        manifest = json.loads(manifest_path.read_text())
        if int(manifest.get("target_matches", -1)) != args.target_matches:
            raise SystemExit(f"manifest target is {manifest.get('target_matches')}; use --reset or a new --manifest for target {args.target_matches}")
        if manifest.get("matrix_script_sha256") != script_hash:
            raise SystemExit("matrix script changed since manifest; use --reset or a new --manifest to avoid mixing versions")
        expected_rules = {str(path.relative_to(ROOT)): sha256(path) for path in INPUT_PATHS}
        if manifest.get("rules_sha256") != expected_rules:
            raise SystemExit("combat/content rules changed since manifest; use a new --manifest to keep evidence strata separate")
        aggregate = restore_aggregate(manifest.get("aggregate_raw", jsonable(fresh_aggregate())))
        if int(aggregate["matches"]["matches"]) != len(manifest.get("completed_seeds", [])) * BATCH_SIZE:
            raise SystemExit("manifest aggregate count does not match its completed seeded batches")
        manifest["aggregate"] = batch_digest(aggregate)
    else:
        aggregate = fresh_aggregate()
        manifest = {
            "schema_version": 1,
            "status": "in_progress",
            "target_matches": args.target_matches,
            "batch_size": BATCH_SIZE,
            "completed_seeds": [],
            "batch_reports": [],
            "matrix_script_sha256": script_hash,
            "rules_sha256": {str(path.relative_to(ROOT)): sha256(path) for path in INPUT_PATHS},
            "aggregate": batch_digest(aggregate),
            "aggregate_raw": jsonable(aggregate),
        }

    already = int(manifest["aggregate"]["matches"]["completed"])
    batches_run = 0
    BATCH_REPORT.parent.mkdir(parents=True, exist_ok=True)
    BATCH_LOG.parent.mkdir(parents=True, exist_ok=True)
    while already < args.target_matches and (args.batch_limit is None or batches_run < args.batch_limit):
        seed = 2026 + len(manifest["completed_seeds"])
        try:
            BATCH_REPORT.unlink(missing_ok=True)
            env = os.environ.copy()
            env.update({"AI_STYLE_MATRIX_SEED": str(seed), "AI_STYLE_MATRIX_OUTPUT": "res://.agent/evidence/ai-style-matrix-batch.json", "AI_STYLE_MATRIX_QUIET": "1"})
            started = time.monotonic()
            completed = subprocess.run([godot, "--headless", "--path", str(ROOT), "--script", "res://tools/run_ai_style_matrix.gd"], cwd=ROOT, env=env, capture_output=True, text=True, timeout=MAX_BATCH_SECONDS)
            elapsed = time.monotonic() - started
        except subprocess.TimeoutExpired as exc:
            partial_output = exc.stdout or b""
            if isinstance(partial_output, bytes):
                partial_output = partial_output.decode("utf-8", errors="replace")
            BATCH_LOG.write_text(str(partial_output)[-10000:] + "\nBATCH TIMEOUT\n")
            manifest["status"] = "stalled_batch_timeout"
            manifest["stalled_seed"] = seed
            save_manifest(manifest_path, manifest)
            return 2
        log = completed.stdout + completed.stderr
        BATCH_LOG.write_text(log)
        if completed.returncode != 0 or "SCRIPT ERROR:" in log or "Parse Error:" in log or "ERROR:" in log or not BATCH_REPORT.exists():
            manifest["status"] = "failed_batch"
            manifest["failed_seed"] = seed
            manifest["failure_tail"] = log[-5000:]
            save_manifest(manifest_path, manifest)
            return 1
        report_bytes = BATCH_REPORT.read_bytes()
        report = json.loads(report_bytes)
        if int(report.get("match_count", -1)) != BATCH_SIZE or int(report.get("completed_match_count", -1)) != BATCH_SIZE or int(report.get("unresolved_match_count", -1)) != 0:
            manifest["status"] = "incomplete_batch"
            manifest["incomplete_seed"] = seed
            manifest["incomplete_counts"] = {k: report.get(k) for k in ["match_count", "completed_match_count", "unresolved_match_count"]}
            save_manifest(manifest_path, manifest)
            return 3
        if int(report.get("agent_seed", -1)) != seed:
            manifest["status"] = "seed_mismatch"
            manifest["failed_seed"] = seed
            save_manifest(manifest_path, manifest)
            return 4
        aggregate_report(aggregate, report)
        if int(aggregate["matches"]["matches"]) != (len(manifest["completed_seeds"]) + 1) * BATCH_SIZE:
            manifest["status"] = "aggregate_count_mismatch"
            manifest["failed_seed"] = seed
            save_manifest(manifest_path, manifest)
            return 5
        report_hash = hashlib.sha256(report_bytes).hexdigest()
        manifest["completed_seeds"].append(seed)
        manifest["batch_reports"].append({"seed": seed, "sha256": report_hash, "elapsed_seconds": round(elapsed, 3), "matches": BATCH_SIZE, "completed": BATCH_SIZE})
        manifest["aggregate"] = batch_digest(aggregate)
        manifest["aggregate_raw"] = jsonable(aggregate)
        already = int(manifest["aggregate"]["matches"]["completed"])
        manifest["status"] = "complete" if already >= args.target_matches else "in_progress"
        manifest["actual_completed_matches"] = already
        manifest["updated_at_epoch_seconds"] = int(time.time())
        save_manifest(manifest_path, manifest)
        print(f"benchmark batch seed={seed} completed={BATCH_SIZE} total={already}/{args.target_matches} elapsed={elapsed:.1f}s report_sha256={report_hash}", flush=True)
        BATCH_REPORT.unlink(missing_ok=True)
        batches_run += 1
    manifest["aggregate"] = batch_digest(aggregate)
    manifest["aggregate_raw"] = jsonable(aggregate)
    manifest["actual_completed_matches"] = int(manifest["aggregate"]["matches"]["completed"])
    manifest["status"] = "complete" if manifest["actual_completed_matches"] >= args.target_matches else "in_progress"
    save_manifest(manifest_path, manifest)
    print(f"benchmark status={manifest['status']} completed={manifest['actual_completed_matches']} target={args.target_matches} seeds={len(manifest['completed_seeds'])} manifest={manifest_path}", flush=True)
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--target-matches", type=int, default=100_000)
    parser.add_argument("--batch-limit", type=int, default=None, help="maximum 432-match seeded batches this invocation; default runs until target")
    parser.add_argument("--manifest", default=str(DEFAULT_MANIFEST))
    parser.add_argument("--godot", default=None)
    parser.add_argument("--reset", action="store_true", help="start a fresh run manifest; use only with a dedicated manifest path")
    args = parser.parse_args()
    if args.target_matches < 1 or (args.batch_limit is not None and args.batch_limit < 1):
        parser.error("target and batch limit must be positive")
    try:
        return run(args)
    except subprocess.TimeoutExpired:
        print(f"batch exceeded the {MAX_BATCH_SECONDS}s process guard", file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
