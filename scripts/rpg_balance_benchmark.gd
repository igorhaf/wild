extends RefCounted

const BattleScript := preload("res://scripts/rpg_battle.gd")
const POLICY_VERSION := "mirrored_tactical_heuristic_v1"
const MAX_ACTIONS_PER_MATCH := 500
const WILSON_Z := 1.959963984540054


func run_matrix(team_sizes: Array[int] = [1, 2, 3, 4], environment_ids: Array[String] = [], max_formations_per_side: int = 0) -> Dictionary:
	var seed_battle = BattleScript.new(1)
	var fields := environment_ids.duplicate()
	if fields.is_empty():
		for environment_id in seed_battle.environment_catalog:
			fields.append(str(environment_id))
		fields.sort()
	var species_ids: Array[String] = []
	for species_id in seed_battle.roster:
		species_ids.append(str(species_id))
	species_ids.sort()
	var schedule: Array[Dictionary] = []
	var next_seed := 2408
	for team_size in team_sizes:
		var formations := _team_formations(species_ids, team_size)
		if max_formations_per_side > 0 and formations.size() > max_formations_per_side:
			formations.resize(max_formations_per_side)
		for environment_id in fields:
			for blue_form in formations:
				for red_form in formations:
					schedule.append({
						"seed": next_seed, "team_size": team_size, "environment_id": environment_id,
						"blue": blue_form.duplicate(), "red": red_form.duplicate()
					})
					next_seed += 1
	var report := {
		"schema_version": 1,
		"benchmark_id": "rpg_balance_exhaustive_mirrored_v3",
		"policy_version": POLICY_VERSION,
		"rules_version": str(seed_battle.rules.get("rules_version", "")),
		"synergy_catalog_version": str(seed_battle.synergy_catalog.get("catalog_version", "")),
		"environment_catalog_version": seed_battle.environment_catalog_version,
		"roster_content_version": _roster_content_version(),
		"fighter_profile_catalog_version": seed_battle.fighter_profile_catalog_version,
		"team_sizes": team_sizes.duplicate(), "environment_ids": fields,
		"roster_ids": species_ids, "schedule_kind": "all_ordered_formation_pairs_with_side_swap",
		"schedule_count": schedule.size(), "matches": {"total": 0, "completed": 0, "timeouts": 0, "draws": 0, "blue_wins": 0, "red_wins": 0},
		"action_count": 0, "knockouts": 0, "rounds_sum": 0, "rounds_min": null, "rounds_max": 0,
		"damage_sum": 0, "action_distribution": {}, "by_team_size": {}, "by_environment": {},
		"by_matchup": {}, "paired_matchups": {}, "by_species": {}, "by_species_position": {},
		"by_species_size": {}, "by_species_environment": {}, "records": []
	}
	for item in schedule:
		var match_result := _simulate_match(item)
		_aggregate_match(report, item, match_result)
	_finalize_report(report)
	report["side_fairness_screen"] = _side_fairness_screen(report)
	var overall: Dictionary = report.matches
	report["blue_win_rate_wilson_descriptive"] = _wilson(int(overall.blue_wins), int(overall.completed))
	report["interval_warning"] = "Wilson intervals describe this deterministic finite matrix; they are not inferential confidence intervals for randomized play."
	var report_hash := _hash_without_report_hash(report)
	report["report_sha256"] = report_hash
	return report


func _simulate_match(item: Dictionary) -> Dictionary:
	var battle = BattleScript.new(int(item.seed))
	var blue: Array[String] = []
	var red: Array[String] = []
	for id in item.blue:
		blue.append(str(id))
	for id in item.red:
		red.append(str(id))
	battle.start_match(int(item.team_size), blue, red, str(item.environment_id))
	var actions: Dictionary = {}
	var action_count := 0
	while not battle.result.finished and action_count < MAX_ACTIONS_PER_MATCH:
		action_count += 1
		var actor_id := str(battle.current_actor_id())
		if actor_id.is_empty():
			break
		var move := _choose_move(battle, actor_id)
		var response: Dictionary = battle.submit_action(actor_id, str(move.action), str(move.get("target", "")), str(move.get("synergy_id", "")))
		if not bool(response.get("ok", false)):
			return {"winner": "invalid", "actions": actions, "action_count": action_count, "rounds": battle.round_number, "knockouts": 0, "damage": 0, "final_state_hash": battle.state_hash()}
		var action_id := str(move.action)
		actions[action_id] = int(actions.get(action_id, 0)) + 1
	var knockouts := 0
	var damage := 0
	for event in battle.history:
		if bool(event.get("knockout", false)):
			knockouts += 1
		if str(event.get("action", "")) in ["strike", "synergy"]:
			damage += int(event.get("amount", 0))
	return {
		"winner": str(battle.result.winner) if battle.result.finished else "timeout",
		"actions": actions, "action_count": action_count, "rounds": battle.round_number,
		"knockouts": knockouts, "damage": damage, "final_state_hash": battle.state_hash()
	}


func _choose_move(battle, actor_id: String) -> Dictionary:
	for recipe in battle.available_synergies(actor_id):
		var recipe_id := str(recipe.id)
		var targets: Array[String] = battle.legal_targets(actor_id, "synergy", recipe_id)
		if str(recipe.target_side) == "enemy" and not targets.is_empty():
			return {"action": "synergy", "target": _lowest_health_target(battle, targets), "synergy_id": recipe_id}
		if str(recipe.target_side) == "ally":
			for ally_id in targets:
				var ally: Dictionary = battle.combatants[ally_id]
				if int(ally.hp) < int(ally.max_hp) or int(ally.guard) == 0:
					return {"action": "synergy", "target": ally_id, "synergy_id": recipe_id}
	var actor: Dictionary = battle.combatants[actor_id]
	if int(actor.heal_charges) > 0:
		for ally_id in battle.legal_targets(actor_id, "heal"):
			var ally: Dictionary = battle.combatants[ally_id]
			if int(ally.hp) < int(ally.max_hp) * 0.62:
				return {"action": "heal", "target": ally_id}
	var enemies: Array[String] = battle.legal_targets(actor_id, "strike")
	if not enemies.is_empty():
		return {"action": "strike", "target": _lowest_health_target(battle, enemies)}
	for ally_id in battle.legal_targets(actor_id, "swap"):
		if int(battle.combatants[ally_id].formation_slot) < 2:
			return {"action": "swap", "target": ally_id}
	if int(actor.hp) < 55 and int(actor.guard) == 0:
		return {"action": "guard"}
	return {"action": "pass"}


func _lowest_health_target(battle, targets: Array[String]) -> String:
	var chosen := targets[0]
	for target_id in targets:
		if int(battle.combatants[target_id].hp) < int(battle.combatants[chosen].hp):
			chosen = target_id
	return chosen


func _aggregate_match(report: Dictionary, item: Dictionary, result: Dictionary) -> void:
	var matches: Dictionary = report.matches
	matches.total += 1
	var winner := str(result.winner)
	if winner == "timeout" or winner == "invalid":
		matches.timeouts += 1
	elif winner == "draw":
		matches.draws += 1
	else:
		matches.completed += 1
		matches["%s_wins" % winner] = int(matches.get("%s_wins" % winner, 0)) + 1
	report.action_count = int(report.action_count) + int(result.action_count)
	report.knockouts = int(report.knockouts) + int(result.knockouts)
	report.rounds_sum = int(report.rounds_sum) + int(result.rounds)
	report.rounds_min = int(result.rounds) if report.rounds_min == null else mini(int(report.rounds_min), int(result.rounds))
	report.rounds_max = maxi(int(report.rounds_max), int(result.rounds))
	report.damage_sum = int(report.damage_sum) + int(result.damage)
	for action_id in result.actions:
		report.action_distribution[action_id] = int(report.action_distribution.get(action_id, 0)) + int(result.actions[action_id])
	var size_key := str(item.team_size)
	var size_stats: Dictionary = report.by_team_size.get(size_key, _new_counts())
	_add_counts(size_stats, winner)
	report.by_team_size[size_key] = size_stats
	var environment_key := "%s|%s" % [item.environment_id, size_key]
	var environment_stats: Dictionary = report.by_environment.get(environment_key, _new_counts())
	_add_counts(environment_stats, winner)
	report.by_environment[environment_key] = environment_stats
	var blue_lineup := ",".join(item.blue)
	var red_lineup := ",".join(item.red)
	var matchup_key := "%s|%s|%s|%s" % [item.environment_id, size_key, blue_lineup, red_lineup]
	var matchup_stats: Dictionary = report.by_matchup.get(matchup_key, _new_counts())
	_add_counts(matchup_stats, winner)
	report.by_matchup[matchup_key] = matchup_stats
	var canonical_lineups: Array[String] = [blue_lineup, red_lineup]
	canonical_lineups.sort()
	var paired_key := "%s|%s|%s|%s" % [item.environment_id, size_key, canonical_lineups[0], canonical_lineups[1]]
	var paired_stats: Dictionary = report.paired_matchups.get(paired_key, {"matches": 0, "lineup_a": canonical_lineups[0], "lineup_b": canonical_lineups[1], "lineup_a_wins": 0, "lineup_b_wins": 0, "same_lineup_blue_wins": 0, "same_lineup_red_wins": 0, "draws": 0, "timeouts": 0})
	paired_stats.matches += 1
	if winner == "timeout" or winner == "invalid":
		paired_stats.timeouts += 1
	elif winner == "draw":
		paired_stats.draws += 1
	elif canonical_lineups[0] == canonical_lineups[1]:
		paired_stats["same_lineup_%s_wins" % winner] += 1
	elif winner == "blue":
		paired_stats["lineup_a_wins" if blue_lineup == canonical_lineups[0] else "lineup_b_wins"] += 1
	else:
		paired_stats["lineup_a_wins" if red_lineup == canonical_lineups[0] else "lineup_b_wins"] += 1
	report.paired_matchups[paired_key] = paired_stats
	for side in ["blue", "red"]:
		var team: Array = item[side]
		var won: bool = winner == side
		for slot in range(team.size()):
			var species_id := str(team[slot])
			var species_stats: Dictionary = report.by_species.get(species_id, _new_counts())
			_add_exposure(species_stats, won)
			report.by_species[species_id] = species_stats
			var species_size_key := "%s|size_%d" % [species_id, int(item.team_size)]
			var species_size_stats: Dictionary = report.by_species_size.get(species_size_key, _new_counts())
			_add_exposure(species_size_stats, won)
			report.by_species_size[species_size_key] = species_size_stats
			var species_environment_key := "%s|%s|size_%d" % [species_id, item.environment_id, int(item.team_size)]
			var species_environment_stats: Dictionary = report.by_species_environment.get(species_environment_key, _new_counts())
			_add_exposure(species_environment_stats, won)
			report.by_species_environment[species_environment_key] = species_environment_stats
			var position_key := "%s|size_%d|slot_%d" % [species_id, int(item.team_size), slot]
			var position_stats: Dictionary = report.by_species_position.get(position_key, _new_counts())
			_add_exposure(position_stats, won)
			report.by_species_position[position_key] = position_stats
	var record_key := "%s|%s|%s|%s" % [item.environment_id, item.team_size, blue_lineup, red_lineup]
	report.records.append({
		"key": record_key, "blue_lineup": blue_lineup, "red_lineup": red_lineup, "seed": item.seed, "winner": winner, "actions": result.action_count,
		"rounds": result.rounds, "knockouts": result.knockouts, "damage": result.damage,
		"final_state_hash": result.final_state_hash
	})


func _new_counts() -> Dictionary:
	return {"matches": 0, "completed": 0, "timeouts": 0, "draws": 0, "blue_wins": 0, "red_wins": 0, "exposures": 0, "wins": 0, "losses": 0}


func _add_counts(stats: Dictionary, winner: String) -> void:
	stats.matches += 1
	if winner == "timeout" or winner == "invalid":
		stats.timeouts += 1
	elif winner == "draw":
		stats.draws += 1
	else:
		stats.completed += 1
		stats["%s_wins" % winner] += 1


func _add_exposure(stats: Dictionary, won: bool) -> void:
	stats.exposures += 1
	stats.wins += int(won)
	stats.losses += int(not won)


func _finalize_report(report: Dictionary) -> void:
	for group in [report.by_team_size, report.by_environment, report.by_matchup]:
		for key in group:
			var stats: Dictionary = group[key]
			stats["blue_win_rate_wilson_descriptive"] = _wilson(int(stats.blue_wins), int(stats.completed))
	for group in [report.by_species, report.by_species_position, report.by_species_size, report.by_species_environment]:
		for key in group:
			var stats: Dictionary = group[key]
			stats["win_rate_wilson_descriptive"] = _wilson(int(stats.wins), int(stats.exposures))
	for key in report.paired_matchups:
		var stats: Dictionary = report.paired_matchups[key]
		var completed := maxi(1, int(stats.matches) - int(stats.draws) - int(stats.timeouts))
		if str(stats.lineup_a) == str(stats.lineup_b):
			stats["same_lineup_mirror"] = true
			stats["blue_win_rate"] = float(stats.same_lineup_blue_wins) / float(completed)
			stats["red_win_rate"] = float(stats.same_lineup_red_wins) / float(completed)
		else:
			stats["same_lineup_mirror"] = false
			stats["lineup_a_win_rate"] = float(stats.lineup_a_wins) / float(completed)
			stats["lineup_b_win_rate"] = float(stats.lineup_b_wins) / float(completed)
			stats["paired_win_margin_a_minus_b"] = stats.lineup_a_win_rate - stats.lineup_b_win_rate


func _side_fairness_screen(report: Dictionary) -> Dictionary:
	var by_size := {}
	var overall_pass := true
	for size_key in report.by_team_size:
		var stats: Dictionary = report.by_team_size[size_key]
		var rate := float(stats.blue_wins) / float(maxi(1, int(stats.completed)))
		var passed := rate >= 0.45 and rate <= 0.55
		by_size[size_key] = {"blue_win_rate": rate, "lower_target": 0.45, "upper_target": 0.55, "pass": passed}
		overall_pass = overall_pass and passed
	return {"description": "screen across this deterministic mirrored schedule only", "by_team_size": by_size, "pass": overall_pass}


func _team_formations(species_ids: Array[String], size: int) -> Array[Array]:
	var output: Array[Array] = []
	var chosen: Array[String] = []
	_combinations(species_ids, size, 0, chosen, output)
	var ordered: Array[Array] = []
	for lineup in output:
		_permutations(lineup, 0, ordered)
	return ordered


func _combinations(items: Array[String], size: int, start: int, chosen: Array[String], output: Array[Array]) -> void:
	if chosen.size() == size:
		output.append(chosen.duplicate())
		return
	for index in range(start, items.size()):
		chosen.append(items[index])
		_combinations(items, size, index + 1, chosen, output)
		chosen.pop_back()


func _permutations(items: Array[String], index: int, output: Array[Array]) -> void:
	if index >= items.size() - 1:
		output.append(items.duplicate())
		return
	for swap_index in range(index, items.size()):
		var original := items[index]
		items[index] = items[swap_index]
		items[swap_index] = original
		_permutations(items, index + 1, output)
		original = items[index]
		items[index] = items[swap_index]
		items[swap_index] = original


func _wilson(wins: int, sample_count: int) -> Dictionary:
	if sample_count <= 0:
		return {"n": 0, "rate": 0.0, "lower_95": 0.0, "upper_95": 1.0}
	var n := float(sample_count)
	var p := float(wins) / n
	var z2 := WILSON_Z * WILSON_Z
	var denominator := 1.0 + z2 / n
	var center := (p + z2 / (2.0 * n)) / denominator
	var half := WILSON_Z * sqrt((p * (1.0 - p) + z2 / (4.0 * n)) / n) / denominator
	return {"n": sample_count, "rate": p, "lower_95": maxf(0.0, center - half), "upper_95": minf(1.0, center + half)}


func _roster_content_version() -> String:
	var file := FileAccess.open("res://content/arena_roster.json", FileAccess.READ)
	if file == null:
		return ""
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	return str(parsed.get("content_version", "")) if parsed is Dictionary else ""


func _hash_without_report_hash(report: Dictionary) -> String:
	var content := report.duplicate(true)
	content.erase("report_sha256")
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(JSON.stringify(_canonicalize(content), "", true).to_utf8_buffer())
	return context.finish().hex_encode()


func _canonicalize(value: Variant) -> Variant:
	if value is int or value is float:
		return float(value)
	if value is Dictionary:
		var result := {}
		var keys: Array = value.keys()
		keys.sort()
		for key in keys:
			result[key] = _canonicalize(value[key])
		return result
	if value is Array:
		var result: Array = []
		for entry in value:
			result.append(_canonicalize(entry))
		return result
	return value
