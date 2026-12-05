extends RefCounted

const BattleScript := preload("res://scripts/rpg_battle.gd")
const POLICY_IDS := ["balanced_v1", "burst_v1", "guardian_v1"]
const MAX_ACTIONS_PER_MATCH := 500
const WILSON_Z := 1.959963984540054


func run_matrix(team_sizes: Array[int] = [1, 2, 3, 4], environment_ids: Array[String] = [], max_formations_per_side: int = 0, policy_ids: Array[String] = []) -> Dictionary:
	var seed_battle = BattleScript.new(1, true)
	var selected_policies := policy_ids.duplicate() if not policy_ids.is_empty() else POLICY_IDS.duplicate()
	var unique_policy_set := {}
	for policy_id in selected_policies:
		assert(POLICY_IDS.has(policy_id), "unsupported RPG benchmark policy: %s" % policy_id)
		unique_policy_set[policy_id] = true
	assert(not selected_policies.is_empty() and unique_policy_set.size() == selected_policies.size(), "RPG policy matrix requires unique authored policies")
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
	var formations_by_size := {}
	for team_size in team_sizes:
		var formations := _team_formations(species_ids, team_size)
		if max_formations_per_side == 0 and formations.size() > 4:
			formations = _stratified_formations(species_ids, team_size)
		if max_formations_per_side > 0 and formations.size() > max_formations_per_side:
			formations = _sample_formations(formations, max_formations_per_side)
		formations_by_size[str(team_size)] = formations
		for environment_id in fields:
			for policy_id in selected_policies:
				for blue_index in range(formations.size()):
					for red_index in range(blue_index, formations.size()):
						var pair_seed := next_seed
						if blue_index == red_index:
							schedule.append(_schedule_entry(pair_seed, team_size, environment_id, formations[blue_index], formations[red_index], policy_id, policy_id))
							schedule.append(_schedule_entry(pair_seed + 1, team_size, environment_id, formations[blue_index], formations[red_index], policy_id, policy_id))
							next_seed += 2
						else:
							schedule.append(_schedule_entry(pair_seed, team_size, environment_id, formations[blue_index], formations[red_index], policy_id, policy_id))
							schedule.append(_schedule_entry(pair_seed, team_size, environment_id, formations[red_index], formations[blue_index], policy_id, policy_id))
							next_seed += 1
	for team_size in team_sizes:
		var formations: Array[Array] = formations_by_size[str(team_size)]
		var alternate_index := mini(1, formations.size() - 1)
		for environment_id in fields:
			for blue_policy_index in range(selected_policies.size()):
				for red_policy_index in range(blue_policy_index + 1, selected_policies.size()):
					var lineup_a: Array = formations[0]
					var lineup_b: Array = formations[alternate_index]
					schedule.append(_schedule_entry(next_seed, team_size, environment_id, lineup_a, lineup_b, selected_policies[blue_policy_index], selected_policies[red_policy_index]))
					schedule.append(_schedule_entry(next_seed, team_size, environment_id, lineup_b, lineup_a, selected_policies[red_policy_index], selected_policies[blue_policy_index]))
					next_seed += 1
	var report := {
		"schema_version": 1,
		"benchmark_id": "rpg_balance_exhaustive_mirrored_v4",
		"policy_ids": selected_policies,
		"rules_version": str(seed_battle.rules.get("rules_version", "")),
		"synergy_catalog_version": str(seed_battle.synergy_catalog.get("catalog_version", "")),
		"environment_catalog_version": seed_battle.environment_catalog_version,
		"roster_content_version": _roster_content_version(),
		"fighter_profile_catalog_version": seed_battle.fighter_profile_catalog_version,
		"policy_versions": {"balanced_v1": "1.0.0", "burst_v1": "1.0.0", "guardian_v1": "1.0.0"},
		"team_sizes": team_sizes.duplicate(), "environment_ids": fields,
		"roster_ids": species_ids, "schedule_kind": "stratified_self_play_plus_same_seed_mirrored_cross_policy_pairs_and_opposite_priority_same_lineups",
		"schedule_count": schedule.size(), "matches": {"total": 0, "completed": 0, "timeouts": 0, "draws": 0, "blue_wins": 0, "red_wins": 0},
		"action_count": 0, "knockouts": 0, "rounds_sum": 0, "rounds_min": null, "rounds_max": 0,
		"damage_sum": 0, "action_distribution": {}, "by_team_size": {}, "by_environment": {},
		"by_matchup": {}, "paired_matchups": {}, "by_policy": {}, "by_policy_matchup": {}, "by_policy_species": {}, "by_policy_pair_species": {}, "by_species": {}, "by_species_position": {},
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


func _schedule_entry(seed: int, team_size: int, environment_id: String, blue_form: Array, red_form: Array, blue_policy: String, red_policy: String) -> Dictionary:
	return {"seed": seed, "team_size": team_size, "environment_id": environment_id, "blue": blue_form.duplicate(), "red": red_form.duplicate(), "blue_policy": blue_policy, "red_policy": red_policy}


func _simulate_match(item: Dictionary) -> Dictionary:
	var battle = BattleScript.new(int(item.seed), true)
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
		var policy_id := str(item.blue_policy) if actor_id.begins_with("blue:") else str(item.red_policy)
		var move := _choose_move(battle, actor_id, policy_id)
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


func _choose_move(battle, actor_id: String, policy_id: String) -> Dictionary:
	var synergies: Array[Dictionary] = battle.available_synergies(actor_id)
	if policy_id == "guardian_v1":
		for recipe in synergies:
			var recipe_id := str(recipe.id)
			if str(recipe.target_side) != "ally":
				continue
			for ally_id in battle.legal_targets(actor_id, "synergy", recipe_id):
				var ally: Dictionary = battle.combatants[ally_id]
				if int(ally.hp) < int(ally.max_hp) * 0.55:
					return {"action": "synergy", "target": ally_id, "synergy_id": recipe_id}
		if int(battle.combatants[actor_id].heal_charges) > 0:
			for ally_id in battle.legal_targets(actor_id, "heal"):
				var ally: Dictionary = battle.combatants[ally_id]
				if float(ally.hp) < float(ally.max_hp) * 0.45:
					return {"action": "heal", "target": ally_id}
		var actor: Dictionary = battle.combatants[actor_id]
		if battle.round_number <= 1 and str(actor.class_id) == "guardian" and str(actor.protect_target).is_empty():
			for ally_id in battle.legal_targets(actor_id, "protect"):
				var ally: Dictionary = battle.combatants[ally_id]
				if int(ally.hp) <= int(ally.max_hp) * 0.55 and str(ally.protected_by).is_empty():
					return {"action": "protect", "target": ally_id}
		if int(actor.hp) < 55 and int(actor.guard) == 0:
			return {"action": "guard"}
	if policy_id == "burst_v1":
		for recipe in synergies:
			var recipe_id := str(recipe.id)
			if str(recipe.target_side) == "enemy":
				var targets: Array[String] = battle.legal_targets(actor_id, "synergy", recipe_id)
				if not targets.is_empty():
					return {"action": "synergy", "target": _lowest_health_target(battle, targets), "synergy_id": recipe_id}
		var strike_targets: Array[String] = battle.legal_targets(actor_id, "strike")
		if not strike_targets.is_empty():
			return {"action": "strike", "target": _lowest_health_target(battle, strike_targets)}
		var burst_actor: Dictionary = battle.combatants[actor_id]
		if int(burst_actor.heal_charges) > 0:
			for ally_id in battle.legal_targets(actor_id, "heal"):
				if int(battle.combatants[ally_id].hp) < int(battle.combatants[ally_id].max_hp) * 0.30:
					return {"action": "heal", "target": ally_id}
		if int(burst_actor.hp) < 35:
			return {"action": "guard"}
		return {"action": "pass"}
	for recipe in synergies:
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
	var policy_pair_key := "%s|%s" % [item.blue_policy, item.red_policy]
	var policy_pair_stats: Dictionary = report.by_policy_matchup.get(policy_pair_key, _new_counts())
	_add_counts(policy_pair_stats, winner)
	_add_performance(policy_pair_stats, result)
	report.by_policy_matchup[policy_pair_key] = policy_pair_stats
	var matchup_key := "%s|%s|%s|%s|%s" % [item.environment_id, size_key, item.blue_policy, blue_lineup, "%s:%s" % [item.red_policy, red_lineup]]
	var matchup_stats: Dictionary = report.by_matchup.get(matchup_key, _new_counts())
	_add_counts(matchup_stats, winner)
	report.by_matchup[matchup_key] = matchup_stats
	var canonical_lineups: Array[String] = [blue_lineup, red_lineup]
	canonical_lineups.sort()
	var canonical_policies: Array[String] = [str(item.blue_policy), str(item.red_policy)]
	canonical_policies.sort()
	var paired_key := "%s|%s|%s|%s|%s|%s" % [item.environment_id, size_key, canonical_lineups[0], canonical_lineups[1], canonical_policies[0], canonical_policies[1]]
	var paired_stats: Dictionary = report.paired_matchups.get(paired_key, {"matches": 0, "lineup_a": canonical_lineups[0], "lineup_b": canonical_lineups[1], "policy_a": canonical_policies[0], "policy_b": canonical_policies[1], "lineup_a_wins": 0, "lineup_b_wins": 0, "same_lineup_blue_wins": 0, "same_lineup_red_wins": 0, "policy_a_wins": 0, "policy_b_wins": 0, "draws": 0, "timeouts": 0})
	paired_stats.matches += 1
	if winner == "timeout" or winner == "invalid":
		paired_stats.timeouts += 1
	elif winner == "draw":
		paired_stats.draws += 1
	elif canonical_lineups[0] == canonical_lineups[1]:
		paired_stats["same_lineup_%s_wins" % winner] += 1
		paired_stats["policy_a_wins" if item["%s_policy" % winner] == canonical_policies[0] else "policy_b_wins"] += 1
	elif winner == "blue":
		paired_stats["lineup_a_wins" if blue_lineup == canonical_lineups[0] else "lineup_b_wins"] += 1
		paired_stats["policy_a_wins" if str(item.blue_policy) == canonical_policies[0] else "policy_b_wins"] += 1
	else:
		paired_stats["lineup_a_wins" if red_lineup == canonical_lineups[0] else "lineup_b_wins"] += 1
		paired_stats["policy_a_wins" if str(item.red_policy) == canonical_policies[0] else "policy_b_wins"] += 1
	report.paired_matchups[paired_key] = paired_stats
	for side in ["blue", "red"]:
		var team: Array = item[side]
		var won: bool = winner == side
		var policy_id := str(item["%s_policy" % side])
		var policy_stats: Dictionary = report.by_policy.get(policy_id, _new_counts())
		_add_exposure(policy_stats, won, winner)
		_add_performance(policy_stats, result)
		report.by_policy[policy_id] = policy_stats
		for slot in range(team.size()):
			var species_id := str(team[slot])
			var species_stats: Dictionary = report.by_species.get(species_id, _new_counts())
			_add_exposure(species_stats, won, winner)
			report.by_species[species_id] = species_stats
			var species_size_key := "%s|size_%d" % [species_id, int(item.team_size)]
			var species_size_stats: Dictionary = report.by_species_size.get(species_size_key, _new_counts())
			_add_exposure(species_size_stats, won, winner)
			report.by_species_size[species_size_key] = species_size_stats
			var species_environment_key := "%s|%s|size_%d" % [species_id, item.environment_id, int(item.team_size)]
			var species_environment_stats: Dictionary = report.by_species_environment.get(species_environment_key, _new_counts())
			_add_exposure(species_environment_stats, won, winner)
			report.by_species_environment[species_environment_key] = species_environment_stats
			var policy_species_key := "%s|%s|size_%d|%s" % [policy_id, species_id, int(item.team_size), item.environment_id]
			var policy_species_stats: Dictionary = report.by_policy_species.get(policy_species_key, _new_counts())
			_add_exposure(policy_species_stats, won, winner)
			report.by_policy_species[policy_species_key] = policy_species_stats
			var policy_pair_species_key := "%s|%s|size_%d|%s" % [policy_pair_key, species_id, int(item.team_size), item.environment_id]
			var policy_pair_species_stats: Dictionary = report.by_policy_pair_species.get(policy_pair_species_key, _new_counts())
			_add_exposure(policy_pair_species_stats, won, winner)
			report.by_policy_pair_species[policy_pair_species_key] = policy_pair_species_stats
			var position_key := "%s|size_%d|slot_%d" % [species_id, int(item.team_size), slot]
			var position_stats: Dictionary = report.by_species_position.get(position_key, _new_counts())
			_add_exposure(position_stats, won, winner)
			report.by_species_position[position_key] = position_stats
	var record_key := "%s|%s|%s|%s" % [item.environment_id, item.team_size, blue_lineup, red_lineup]
	report.records.append({
		"key": record_key, "blue_lineup": blue_lineup, "red_lineup": red_lineup, "blue_policy": item.blue_policy, "red_policy": item.red_policy, "seed": item.seed, "winner": winner, "actions": result.action_count,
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


func _add_exposure(stats: Dictionary, won: bool, winner: String) -> void:
	stats.exposures += 1
	stats.wins += int(won)
	stats.losses += int(not won)
	stats.matches += 1
	if winner == "timeout" or winner == "invalid":
		stats.timeouts += 1
	elif winner == "draw":
		stats.draws += 1
	else:
		stats.completed += 1


func _add_performance(stats: Dictionary, result: Dictionary) -> void:
	stats.action_sum = int(stats.get("action_sum", 0)) + int(result.action_count)
	stats.round_sum = int(stats.get("round_sum", 0)) + int(result.rounds)
	stats.knockout_sum = int(stats.get("knockout_sum", 0)) + int(result.knockouts)
	stats.damage_sum = int(stats.get("damage_sum", 0)) + int(result.damage)


func _finalize_report(report: Dictionary) -> void:
	for group in [report.by_team_size, report.by_environment, report.by_matchup, report.by_policy_matchup]:
		for key in group:
			var stats: Dictionary = group[key]
			stats["blue_win_rate_wilson_descriptive"] = _wilson(int(stats.blue_wins), int(stats.completed))
	for group in [report.by_species, report.by_species_position, report.by_species_size, report.by_species_environment, report.by_policy, report.by_policy_species, report.by_policy_pair_species]:
		for key in group:
			var stats: Dictionary = group[key]
			stats["win_rate_wilson_descriptive"] = _wilson(int(stats.wins), int(stats.exposures))
	for group in [report.by_policy, report.by_policy_matchup]:
		for key in group:
			var stats: Dictionary = group[key]
			var exposure_count := maxi(1, int(stats.get("exposures", stats.get("matches", 0))))
			stats["average_actions_per_match"] = float(stats.get("action_sum", 0)) / float(exposure_count)
			stats["average_rounds_per_match"] = float(stats.get("round_sum", 0)) / float(exposure_count)
			stats["average_knockouts_per_match"] = float(stats.get("knockout_sum", 0)) / float(exposure_count)
			stats["average_damage_per_match"] = float(stats.get("damage_sum", 0)) / float(exposure_count)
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
		stats["policy_a_win_rate"] = float(stats.policy_a_wins) / float(completed)
		stats["policy_b_win_rate"] = float(stats.policy_b_wins) / float(completed)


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


func _stratified_formations(species_ids: Array[String], size: int) -> Array[Array]:
	var output: Array[Array] = []
	if species_ids.size() < size or size <= 0:
		return output
	if size == 1:
		for species_id in species_ids:
			output.append([species_id])
	elif size == species_ids.size():
		for offset in range(species_ids.size()):
			var rotated: Array[String] = []
			for index in range(species_ids.size()):
				rotated.append(species_ids[(index + offset) % species_ids.size()])
			output.append(rotated)
	elif size == species_ids.size() - 1:
		for omitted in range(species_ids.size()):
			var lineup: Array[String] = []
			for index in range(species_ids.size()):
				if index != omitted:
					lineup.append(species_ids[index])
			output.append(lineup)
	else:
		for offset in range(species_ids.size()):
			var lineup: Array[String] = []
			for slot in range(size):
				lineup.append(species_ids[(offset + slot) % species_ids.size()])
			output.append(lineup)
	return output


func _sample_formations(formations: Array[Array], maximum: int) -> Array[Array]:
	var output: Array[Array] = []
	if maximum <= 0 or formations.size() <= maximum:
		return formations.duplicate(true)
	for sample_index in range(maximum):
		var source_index := int(floor(float(sample_index) * float(formations.size()) / float(maximum)))
		output.append(formations[source_index].duplicate())
	return output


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
