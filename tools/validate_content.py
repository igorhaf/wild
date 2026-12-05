#!/usr/bin/env python3
"""Validate versioned combat content and the complete two-way fusion matrix."""

import hashlib
import itertools
import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


def read(relative: str) -> dict:
    return json.loads((ROOT / relative).read_text())


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def expected_pairs(items: list[dict]) -> set[str]:
    ids = sorted(item["id"] for item in items)
    return {f"{a}__{b}" for a, b in itertools.combinations(ids, 2)}


def validate_unique_ids(items: list[dict], label: str) -> None:
    ids = [item["id"] for item in items]
    assert len(ids) == len(set(ids)), f"duplicate {label} ids"


def main() -> None:
    class_data = read("content/classes.json")
    element_data = read("content/elements.json")
    roster_data = read("content/arena_roster.json")
    rpg_fighter_profiles = read("content/rpg_fighter_profiles.json")
    fusion_data = read("content/fusions.generated.json")
    combat_tuning = read("content/combat_tuning.json")
    competitive_trial = read("content/competitive_trial_rules.json")
    competitive_loadout_sources = read("content/competitive_loadout_sources.json")
    equipment_economy = read("content/equipment_economy_rules.json")
    tournament_rules = read("content/tournament_rules.json")
    progression_rules = read("content/progression_rules.json")
    arena_matchmaking = read("content/arena_matchmaking_rules.json")
    classes, elements = class_data["classes"], element_data["elements"]
    class_fusions, element_fusions = fusion_data["class_fusions"], fusion_data["element_fusions"]
    validate_unique_ids(classes, "class")
    validate_unique_ids(elements, "element")
    assert len(classes) == 12, "the specified 12 base classes must be present"
    assert len(elements) == 12, "the specified 12 base elements must be present"
    for field in ("name", "role", "signature", "constraint"):
        values = [item[field] for item in classes]
        assert all(values) and len(values) == len(set(values)), f"class {field} values must be present and unique"
    for item in classes:
        assert set(item["stats"]) == {"attack", "defense", "mobility", "control", "support"}
        assert all(1 <= value <= 5 for value in item["stats"].values())
        assert item["special_mechanic"]["id"]
    mechanic_ids = [item["special_mechanic"]["id"] for item in classes]
    assert len(mechanic_ids) == len(set(mechanic_ids)) == 12, "each base class needs a unique functional special mechanic"
    assert len(class_fusions) == len(element_fusions) == 66, "each unordered pair must have a fusion"
    assert {fusion["id"] for fusion in class_fusions} == expected_pairs(classes), "class fusion matrix is incomplete"
    assert {fusion["id"] for fusion in element_fusions} == expected_pairs(elements), "element fusion matrix is incomplete"
    assert len({fusion["name"] for fusion in class_fusions}) == 66, "class fusion names must be unique"
    assert len({fusion["name"] for fusion in element_fusions}) == 66, "element fusion names must be unique"
    for fusion in class_fusions:
        assert fusion["resource_cost_multiplier"] > 1.0 and fusion["recovery_multiplier"] > 1.0
        assert all(1.0 <= value <= 5.0 for value in fusion["stats"].values())
        assert len(fusion["special_mechanics"]) == 2
    for fusion in element_fusions:
        assert len(fusion["status_effects"]) == 2
        assert 0.9 <= fusion["power_multiplier"] <= 1.2
        assert fusion["resource_cost_multiplier"] > 1.0

    class_ids = {item["id"] for item in classes}
    element_ids = {item["id"] for item in elements}
    assert len(roster_data["fighters"]) == 4
    validate_unique_ids(rpg_fighter_profiles["fighters"], "RPG fighter profile")
    roster_ids = {fighter["id"] for fighter in roster_data["fighters"]}
    assert rpg_fighter_profiles["schema_version"] == 1 and rpg_fighter_profiles["catalog_version"]
    assert {fighter["id"] for fighter in rpg_fighter_profiles["fighters"]} == roster_ids, "RPG profile must exactly cover the arena roster"
    for fighter_profile in rpg_fighter_profiles["fighters"]:
        assert 1 <= int(fighter_profile["attack"]) <= 100
        assert 1 <= int(fighter_profile["max_hp"]) <= 1000
        assert 0.0 < float(fighter_profile["speed"]) <= 1000.0
    assert all(80.0 <= float(fighter.get("max_energy", 0.0)) <= 120.0 for fighter in roster_data["fighters"]), "each roster fighter needs a bounded base energy reserve"
    evolution_ids = {evolution["id"] for evolution in roster_data["evolutions"]}
    assert len(evolution_ids) == len(roster_data["evolutions"]), "evolution ids must be unique"
    evolutions = {evolution["id"]: evolution for evolution in roster_data["evolutions"]}
    for evolution in evolutions.values():
        if "texture" in evolution:
            assert (ROOT / evolution["texture"].removeprefix("res://")).is_file()
    for fighter in roster_data["fighters"]:
        assert fighter["class_id"] in class_ids and fighter["class_partner_id"] in class_ids
        assert fighter["element_id"] in element_ids and fighter["element_partner_id"] in element_ids
        assert fighter["class_id"] != fighter["class_partner_id"]
        assert fighter["element_id"] != fighter["element_partner_id"]
        assert (ROOT / fighter["texture"].removeprefix("res://")).is_file()
        if "idle_animation" in fighter:
            assert (ROOT / fighter["idle_animation"].removeprefix("res://")).is_file()
            assert 0.1 <= float(fighter["idle_scale"]) <= 0.4, "animated roster scale should stay within the presentation range"
        assert 1.25 <= float(fighter["run_multiplier"]) <= 1.9, "run speed multiplier must remain bounded"
        jump = fighter["jump_profile"]
        assert set(jump) == {"velocity", "gravity"}
        assert 260.0 <= float(jump["velocity"]) <= 420.0 and 700.0 <= float(jump["gravity"]) <= 1100.0
        jump_height = float(jump["velocity"]) ** 2 / (2.0 * float(jump["gravity"]))
        assert 45.0 <= jump_height <= 95.0, "virtual jump arc must remain visible and bounded"
        movement = fighter["movement_profile"]
        assert set(movement) == {"step_rate", "body_bob", "squash_x", "squash_y", "lean"}
        assert movement["step_rate"] > 0.0 and movement["body_bob"] >= 0.0
        assert all(abs(movement[field]) <= 0.1 for field in ("squash_x", "squash_y", "lean"))
        attack = fighter["attack_profile"]
        assert set(attack) == {"windup", "impact", "duration", "lunge", "anticipation", "impact_tilt", "recovery_bounce"}
        assert 0.05 <= attack["windup"] <= 0.3 and 0.04 <= attack["impact"] <= 0.15
        assert attack["windup"] + attack["impact"] < attack["duration"] <= 0.8
        assert 4.0 <= attack["lunge"] <= 20.0 and 1.0 <= attack["anticipation"] <= 10.0
        assert abs(attack["impact_tilt"]) <= 0.25 and attack["recovery_bounce"] <= 8.0
        combo = fighter["combo_profile"]
        assert set(combo) == {"max_hits", "chain_window", "damage_scaling", "hitstun"}
        assert 2 <= combo["max_hits"] <= 5 and 0.1 <= combo["chain_window"] <= 0.3
        assert len(combo["damage_scaling"]) == combo["max_hits"]
        assert combo["damage_scaling"][0] == 1.0
        assert all(0.35 <= combo["damage_scaling"][index] < combo["damage_scaling"][index - 1] for index in range(1, len(combo["damage_scaling"])))
        assert 0.08 <= combo["hitstun"] <= 0.4
        assert fighter["evolution_id"] in evolution_ids, "fighter evolution must reference a defined evolution"
        assert evolutions[fighter["evolution_id"]]["species_id"] == fighter["id"]
    assert len(roster_data["evolutions"]) >= 2
    profiles = [tuple(sorted(fighter["movement_profile"].items())) for fighter in roster_data["fighters"]]
    assert len(profiles) == len(set(profiles)), "each arena species requires an individual locomotion profile"
    attack_profiles = [tuple(sorted(fighter["attack_profile"].items())) for fighter in roster_data["fighters"]]
    assert len(attack_profiles) == len(set(attack_profiles)), "each arena species requires an individual attack profile"
    combo_profiles = [json.dumps(fighter["combo_profile"], sort_keys=True) for fighter in roster_data["fighters"]]
    assert len(combo_profiles) == len(set(combo_profiles)), "each arena species requires an individual combo profile"
    assert len({fighter["run_multiplier"] for fighter in roster_data["fighters"]}) == 4, "each arena species requires a distinct run speed"
    jump_profiles = [json.dumps(fighter["jump_profile"], sort_keys=True) for fighter in roster_data["fighters"]]
    assert len(jump_profiles) == len(set(jump_profiles)) == 4, "each arena species requires a distinct jump profile"
    assert set(combat_tuning["hitstop_ticks"]) == {"light", "heavy", "aerial", "special", "counter", "blocked"}
    assert all(1 <= ticks <= 12 for ticks in combat_tuning["hitstop_ticks"].values())
    knockdown = combat_tuning["knockdown"]
    assert 20.0 <= knockdown["stagger_threshold"] <= 60.0
    assert 0.5 <= knockdown["stagger_decay_per_second"] <= 5.0
    assert 0.4 <= knockdown["duration"] <= 1.2
    assert 0.1 <= knockdown["recovery_invulnerability"] <= 0.5
    assert 0.05 <= combat_tuning["dash_invulnerability_duration"] <= 0.5
    class_effects = combat_tuning["class_attribute_effects"]
    assert class_effects["neutral_rating"] == 3.0
    assert 0.0 <= class_effects["defense_damage_change_per_point"] <= 0.1
    assert 0.0 <= class_effects["control_duration_change_per_point"] <= 0.1
    assert 0.0 <= class_effects["support_healing_change_per_point"] <= 0.1
    assert 0.5 <= class_effects["minimum_effect_multiplier"] <= 1.0
    assert 1.0 <= class_effects["maximum_effect_multiplier"] <= 1.5
    class_capacity = combat_tuning["class_attribute_capacity"]
    assert class_capacity["normalization"] == "bounded_water_filling"
    assert class_capacity["attributes"] == ["attack", "defense", "mobility", "control", "support"]
    assert len(class_capacity["attributes"]) == len(set(class_capacity["attributes"]))
    assert len(class_capacity["attributes"]) * class_capacity["minimum_rating"] <= class_capacity["total_points"] <= len(class_capacity["attributes"]) * class_capacity["maximum_rating"]
    assert 1.0 <= class_capacity["minimum_rating"] < class_capacity["maximum_rating"] <= 5.0
    creature_capacity = combat_tuning["creature_profile_capacity"]
    creature_attributes = ["max_hp", "energy", "strength", "special_damage", "speed", "reach", "recovery", "combo_potential", "dps", "invulnerability"]
    assert creature_capacity["normalization"] == "bounded_water_filling"
    assert creature_capacity["attributes"] == creature_attributes
    assert len(creature_attributes) * creature_capacity["minimum_rating"] <= creature_capacity["total_points"] <= len(creature_attributes) * creature_capacity["maximum_rating"]
    assert 1.0 <= creature_capacity["minimum_rating"] < creature_capacity["maximum_rating"] <= 5.0
    assert set(creature_capacity["input_ranges"]) == set(creature_attributes)
    assert creature_capacity["directions"] == {
        "recovery": "lower_is_better",
        "combo_potential": "higher_is_better",
        "energy": "higher_is_better",
        "dps": "higher_is_better",
        "invulnerability": "higher_is_better",
    }
    energy_system = combat_tuning["energy_system"]
    for attribute in creature_attributes:
        attribute_range = creature_capacity["input_ranges"][attribute]
        def source_value(fighter: dict) -> float:
            if attribute == "strength":
                return float(fighter["base_damage"])
            if attribute == "energy":
                return float(fighter["max_energy"])
            if attribute == "recovery":
                attack = fighter["attack_profile"]
                return max(0.0, float(attack["duration"]) - float(attack["windup"]) - float(attack["impact"]))
            if attribute == "combo_potential":
                combo = fighter["combo_profile"]
                return sum(float(value) for value in combo["damage_scaling"]) * (1.0 + float(combo["chain_window"]))
            if attribute == "dps":
                special_cycle = float(energy_system["special_cost"]) / float(energy_system["regeneration_per_second"])
                return float(fighter["base_damage"]) / float(fighter["attack_profile"]["duration"]) + float(fighter["special_damage"]) / special_cycle
            if attribute == "invulnerability":
                return float(combat_tuning["dash_invulnerability_duration"]) + float(knockdown["recovery_invulnerability"])
            source_attribute = "base_damage" if attribute == "strength" else attribute
            return float(fighter[source_attribute])
        observed_values = [source_value(fighter) for fighter in roster_data["fighters"]]
        assert float(attribute_range["minimum"]) <= min(observed_values) + 1e-6, f"{attribute} capacity minimum must contain roster data"
        assert float(attribute_range["maximum"]) >= max(observed_values) - 1e-6, f"{attribute} capacity maximum must contain roster data"
        if attribute not in ("max_hp", "energy", "invulnerability"):
            assert abs(float(attribute_range["minimum"]) - min(observed_values)) <= 1e-6, f"{attribute} capacity minimum must match roster data"
            assert abs(float(attribute_range["maximum"]) - max(observed_values)) <= 1e-6, f"{attribute} capacity maximum must match roster data"
        assert attribute_range["minimum"] < attribute_range["maximum"]
    assert energy_system["maximum_energy"] > 0.0
    assert 0.0 < energy_system["special_cost"] <= energy_system["maximum_energy"]
    assert 0.0 < energy_system["regeneration_per_second"] <= energy_system["maximum_energy"]
    runtime_effects = creature_capacity["runtime_effects"]
    assert set(runtime_effects) == {"energy", "dps", "invulnerability"}
    for effect in runtime_effects.values():
        assert 0.5 <= effect["minimum_multiplier"] <= effect["maximum_multiplier"] <= 1.5
        assert effect["change_per_point"] >= 0.0
    unified_capacity = combat_tuning["unified_competitive_capacity"]
    unified_dimensions = ["life", "energy", "strength", "speed", "mobility", "defense", "reach", "control", "recovery", "dps", "combo_potential", "invulnerability", "healing", "synergies", "passives"]
    assert unified_capacity["model_version"] == 1
    assert unified_capacity["normalization"] == "bounded_water_filling"
    assert unified_capacity["dimensions"] == unified_dimensions
    assert unified_capacity["minimum_rating"] == 1.0 and unified_capacity["maximum_rating"] == 5.0
    assert unified_capacity["neutral_rating"] == 3.0
    assert unified_capacity["total_points"] == len(unified_dimensions) * unified_capacity["neutral_rating"] == 45.0
    assert set(unified_capacity["source_ranges"]) == set(unified_dimensions)
    assert set(unified_capacity["source_bindings"]) == set(unified_dimensions)
    assert set(unified_capacity["runtime_effects"]) == set(unified_dimensions)
    assert unified_capacity["directions"] == {"recovery": "lower_is_better"}
    passive_mechanic_ids = set(unified_capacity["passive_mechanic_ids"])
    assert passive_mechanic_ids and passive_mechanic_ids <= set(mechanic_ids), "unified passive source IDs must exist in the class mechanic catalog"
    for dimension in unified_dimensions:
        source_range = unified_capacity["source_ranges"][dimension]
        assert float(source_range["minimum"]) < float(source_range["maximum"]), f"unified {dimension} source range must have positive width"
        assert unified_capacity["source_bindings"][dimension], f"unified {dimension} requires an explicit source binding"
        effect = unified_capacity["runtime_effects"][dimension]
        if "output_range" in effect:
            assert float(effect["output_range"]["minimum"]) < float(effect["output_range"]["maximum"])
        if "change_per_point" in effect:
            assert effect["change_per_point"] >= 0.0
            assert 0.5 <= effect["minimum_multiplier"] <= effect["maximum_multiplier"] <= 1.5
        if "economy_change_per_point" in effect:
            assert effect["economy_change_per_point"] >= 0.0
            assert 0.5 <= effect["minimum_economy_multiplier"] <= effect["maximum_economy_multiplier"] <= 1.5

    trial_loadout = competitive_trial["borrowed_loadout"]
    assert competitive_trial["schema_version"] == 1 and competitive_trial["competitive_status"] == "unranked_prototype"
    assert competitive_trial["rules_version"] == "0.2.0"
    assert competitive_trial["format"] == {"type": "single_match", "match_mode": "duel_1v1", "opponent": "local_ai"}
    assert set(trial_loadout["creature_ids"]) == {fighter["id"] for fighter in roster_data["fighters"]}
    assert set(trial_loadout["class_ids"]) == class_ids and set(trial_loadout["element_ids"]) == element_ids
    assert trial_loadout["class_fusions_allowed"] is True and trial_loadout["element_fusions_allowed"] is True and trial_loadout["evolution_forms_allowed"] is False
    assert set(trial_loadout["class_fusion_ids"]) == {fusion["id"] for fusion in class_fusions}
    assert set(trial_loadout["element_fusion_ids"]) == {fusion["id"] for fusion in element_fusions}
    sources_by_id = {item["id"]: item for item in competitive_loadout_sources["equipment"]}
    assert len(sources_by_id) == len(competitive_loadout_sources["equipment"]) == 6
    assert set(trial_loadout["equipment_ids"]) == set(sources_by_id)
    assert competitive_loadout_sources["schema_version"] == 1 and competitive_loadout_sources["source_version"]
    assert competitive_loadout_sources["equipment_slot_count"] == 1
    assert competitive_loadout_sources["maximum_progression_level"] == progression_rules["max_level"]
    modifier_bounds = competitive_loadout_sources["rating_modifier_bounds"]
    dimension_ids = set(unified_dimensions)
    for item in competitive_loadout_sources["equipment"]:
        assert item["slot"] == "focus_charm" and item["rarity"] in {"uncommon", "rare", "epic"}
        assert set(item["capacity_modifiers"]) <= dimension_ids
        assert all(float(modifier_bounds["minimum"]) <= float(value) <= float(modifier_bounds["maximum"]) for value in item["capacity_modifiers"].values())
    strata = competitive_loadout_sources["progression_strata"]
    assert len(strata) == 4 and strata[0]["minimum_level"] == 1 and strata[-1]["maximum_level"] == progression_rules["max_level"]
    assert len({stratum["id"] for stratum in strata}) == len(strata)
    next_level = 1
    for stratum in strata:
        assert stratum["minimum_level"] == next_level and stratum["minimum_level"] <= stratum["maximum_level"]
        assert set(stratum["capacity_modifiers"]) <= dimension_ids
        assert all(float(modifier_bounds["minimum"]) <= float(value) <= float(modifier_bounds["maximum"]) for value in stratum["capacity_modifiers"].values())
        next_level = int(stratum["maximum_level"]) + 1
    assert next_level == int(progression_rules["max_level"]) + 1
    assert competitive_loadout_sources["competitive_policy"] == {
        "equipment_selection": "borrowed_and_mirrored",
        "progression_level": "matched_to_selected_creature_and_mirrored",
        "projector": "bounded_water_filling",
        "budget_unchanged": True,
    }
    assert trial_loadout["equipment_policy"] == "borrowed_and_mirrored"
    assert trial_loadout["progression_policy"] == "selected_creature_level_stratum_mirrored"
    assert competitive_trial["capacity"]["dimensions"] == unified_dimensions and competitive_trial["capacity"]["total_points"] == 45
    assert competitive_trial["progression"] == {"progression_stats_used": True, "xp_rewards": False, "record_rewards": False, "ranked_rating_changes": False}

    economy_items = equipment_economy["equipment"]
    competitive_equipment_ids = {item["id"] for item in competitive_loadout_sources["equipment"]}
    validate_unique_ids(economy_items, "economy equipment")
    assert equipment_economy["schema_version"] == 1 and equipment_economy["rules_version"]
    assert equipment_economy["currency_id"] == "grove_tokens" and equipment_economy["starting_balance"] == 0
    assert {item["id"] for item in economy_items} == competitive_equipment_ids, "economy and competitive equipment catalogs must match"
    for item in economy_items:
        assert item["animal_compatible"] is True, "all current charms must fit animal anatomy"
        assert 1 <= item["purchase_price"] <= 10000
        assert 0 <= item["sell_price"] <= item["purchase_price"]
        assert item["duplicate_reward"] == round(item["purchase_price"] * equipment_economy["duplicate_reward_fraction"])

    assert tournament_rules["schema_version"] == 1 and tournament_rules["rules_version"]
    assert tournament_rules["publication"] == "public_repository"
    assert tournament_rules["competitive_status"] == "unranked_prototype"
    assert tournament_rules["format"] == {
        "type": "single_elimination",
        "entrant_count": 4,
        "match_mode": "duel_1v1",
        "series_first_to": 1,
        "draws_allowed": False,
    }
    assert tournament_rules["seeding"]["algorithm"] == "sha256(seed|participant_id|creature_id)_ascending"
    assert set(tournament_rules["legal_creatures"]) == {fighter["id"] for fighter in roster_data["fighters"]}
    assert tournament_rules["loadout"] == {
        "class_fusions_allowed": False,
        "element_fusions_allowed": False,
        "evolution_forms_allowed": False,
    }
    assert not tournament_rules["progression"]["normalize_stats"]
    assert not tournament_rules["progression"]["ranked_rating_changes"]
    assert not tournament_rules["progression"]["xp_rewards"]
    assert progression_rules["schema_version"] == 1 and progression_rules["max_level"] == 100
    assert progression_rules["xp_curve"] == {
        "base": 75,
        "linear": 25,
        "quadratic": 8,
        "rounding": "nearest_integer",
    }
    assert progression_rules["formula"] == "round(base + linear * L + quadratic * L^2)"
    combat_growth = progression_rules["combat_growth_per_level"]
    assert set(combat_growth) == {"maximum_hp", "base_damage", "special_damage", "speed", "reach"}
    assert all(0.0 <= float(value) <= 5.0 for value in combat_growth.values()), "per-level combat growth must be finite, nonnegative and bounded"
    assert arena_matchmaking["schema_version"] == 1 and arena_matchmaking["rules_version"]
    casual_rules = arena_matchmaking["casual"]
    assert int(casual_rules["experience_band_size"]) >= 1
    assert 0.0 <= float(casual_rules["maximum_power_difference_fraction"]) <= 1.0
    assert casual_rules["fallback"] == "nearest_available_candidate"
    assert casual_rules["candidate_order"] == "experience_band_then_equipment_band_then_power_difference_then_creature_id"
    assert casual_rules["equipment_rarity_bands"] == {"none": 0, "common": 1, "uncommon": 2, "rare": 3, "epic": 4, "legendary": 5}
    assert float(casual_rules["equipment_power_weight"]) > 0.0
    assert arena_matchmaking["free"]["normalization"] == "none"
    assert arena_matchmaking["free"]["requires_warning_confirmation"] is True
    assert arena_matchmaking["free"]["warning_id"] == "free_arena_unnormalized_progression"
    assert set(tournament_rules["result_record"]["required_fields"]) == {
        "rules_id", "rules_version", "rules_sha256", "seed", "participants", "matches", "champion_id"
    }

    assert fusion_data["generator_sha256"] == sha256(ROOT / "tools/generate_fusions.py")
    assert fusion_data["sources"]["classes.json"] == sha256(ROOT / "content/classes.json")
    assert fusion_data["sources"]["elements.json"] == sha256(ROOT / "content/elements.json")
    print("validate_content: PASS (12 classes, 12 elements, 66+66 fusions, four arena roster/RPG fighter profiles, six animal-compatible equipment economy entries, versioned tournament rules)")


if __name__ == "__main__":
    main()
