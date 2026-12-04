extends SceneTree

const MAX_TICKS := 7200
const CombatAgentScript = preload("res://scripts/combat_agent.gd")

var records: Array[Dictionary] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var roster_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/arena_roster.json"))
	var roster: Array = roster_data.get("fighters", [])
	var class_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/classes.json"))
	var element_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/elements.json"))
	var class_ids: Array = class_data.get("classes", []).map(func(record: Dictionary) -> String: return str(record.id))
	var element_ids: Array = element_data.get("elements", []).map(func(record: Dictionary) -> String: return str(record.id))
	assert(roster.size() == 4, "style matrix expects the current four-creature roster")
	assert(class_ids.size() == 12 and element_ids.size() == 12, "stratified class/element matrix expects twelve IDs in each catalog")
	var arena = load("res://scenes/arena.tscn").instantiate()
	arena.telemetry_enabled = false
	arena.combat_benchmark_fast_mode = true
	arena.set_process(false)
	arena.set_physics_process(false)
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	arena.ambience_player.stop()
	arena.impact_player.stop()
	for style_index in CombatAgentScript.SUPPORTED_STYLES.size():
		var style_id: String = CombatAgentScript.SUPPORTED_STYLES[style_index]
		var matchup_index := 0
		for first_index in roster.size():
			for second_index in range(first_index + 1, roster.size()):
				var slot := style_index * 6 + matchup_index
				var class_a: String = class_ids[posmod(slot, class_ids.size())]
				var class_b: String = class_ids[posmod(slot + 6, class_ids.size())]
				var element_slot := posmod(slot * 5 + style_index * 3 + matchup_index * 2 + 1, element_ids.size())
				var element_a: String = element_ids[element_slot]
				var element_b: String = element_ids[posmod(element_slot + 6, element_ids.size())]
				var forward: Dictionary = _play_match(arena, roster, first_index, second_index, style_id, class_a, class_b, element_a, element_b)
				var reverse: Dictionary = _play_match(arena, roster, second_index, first_index, style_id, class_b, class_a, element_b, element_a)
				arena.particles.clear()
				var forward_winner := _winner_creature(forward)
				var reverse_winner := _winner_creature(reverse)
				records.append({
					"style_id": style_id,
					"creature_a": str(roster[first_index].id),
					"creature_b": str(roster[second_index].id),
					"class_a": class_a,
					"class_b": class_b,
					"element_a": element_a,
					"element_b": element_b,
					"a_blue": forward,
					"b_blue": reverse,
					"winner_creature_side_invariant": not forward_winner.is_empty() and forward_winner == reverse_winner,
					"winner_side_flipped": str(forward.winner) != str(reverse.winner)
				})
				matchup_index += 1
	var class_summary := _summarize_loadout_dimension("class")
	var element_summary := _summarize_loadout_dimension("element")
	var class_element_summary := _summarize_loadout_dimension("class_element")
	for class_id in class_ids:
		assert(int(class_summary[class_id].matches) == 24, "stratification should give each base class 24 agent bouts")
	for element_id in element_ids:
		assert(int(element_summary[element_id].matches) == 24, "stratification should give each base element 24 agent bouts")
	for pair_id in class_element_summary:
		assert(int(class_element_summary[pair_id].matches) == 6, "stratification should give each class-element pair six agent bouts")
	var report := {
		"schema_version": 1,
		"simulation": "fixed_60_hz",
		"agent_seed": 2026,
		"styles": CombatAgentScript.SUPPORTED_STYLES,
		"loadout_sampling": "balanced_cyclic_base_classes_and_elements_no_fusions_yet",
		"class_element_pair_coverage": _count_class_element_pairs(),
		"classes": class_ids,
		"elements": element_ids,
		"roster": roster.map(func(fighter: Dictionary) -> String: return str(fighter.id)),
		"max_ticks_per_match": MAX_TICKS,
		"match_count": records.size() * 2,
		"completed_match_count": _count_completed_matches(),
		"unresolved_match_count": records.size() * 2 - _count_completed_matches(),
		"side_invariant_pair_count": _count_invariant_pairs(),
		"side_mismatch_pair_count": records.size() - _count_invariant_pairs(),
		"style_summary": _summarize_styles(),
		"class_summary": class_summary,
		"element_summary": element_summary,
		"class_element_summary": class_element_summary,
		"records": records
	}
	var output := FileAccess.open("res://.agent/evidence/ai-style-matrix-v1.json", FileAccess.WRITE)
	assert(output != null, "could not write the reproducible AI style matrix")
	output.store_string(JSON.stringify(report, "\t") + "\n")
	output.close()
	print("ai_style_matrix: COMPLETED diagnostic report %s" % JSON.stringify(report))
	arena.queue_free()
	quit(0)


func _play_match(arena, roster: Array, blue_index: int, red_index: int, style_id: String, blue_class_id: String, red_class_id: String, blue_element_id: String, red_element_id: String) -> Dictionary:
	var blue_fighter: Dictionary = arena.arena_roster[blue_index]
	blue_fighter.class_id = blue_class_id
	blue_fighter.element_id = blue_element_id
	arena.arena_roster[blue_index] = blue_fighter
	var red_fighter: Dictionary = arena.arena_roster[red_index]
	red_fighter.class_id = red_class_id
	red_fighter.element_id = red_element_id
	arena.arena_roster[red_index] = red_fighter
	arena.class_fused = false
	arena.element_fused = false
	arena._set_ai_only_mode(blue_index, red_index, style_id, style_id, 2026)
	arena.simulation_tick = 0
	arena.command_log.clear()
	for _tick in MAX_TICKS:
		if arena.ended:
			break
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.ZERO, "run":false, "guard":false})
	var winner := "blue" if arena.ended and arena.player_hp > 0.0 else ("red" if arena.ended else "timeout")
	var result := {
		"blue_creature": str(roster[blue_index].id),
		"red_creature": str(roster[red_index].id),
		"blue_ai_style": str(arena.ai_blue_agent.style_id),
		"red_ai_style": str(arena.ai_red_agent.style_id),
		"blue_class_id": blue_class_id,
		"red_class_id": red_class_id,
		"blue_element_id": blue_element_id,
		"red_element_id": red_element_id,
		"winner": winner,
		"ticks": int(arena.match_telemetry.ticks),
		"blue_hp": snappedf(arena.player_hp, 0.001),
		"red_hp": snappedf(arena.rival_hp, 0.001),
		"metrics": arena.match_telemetry.duplicate(true),
		"final_hash": arena._simulation_state_hash()
	}
	arena.particles.clear()
	return result


func _winner_creature(result: Dictionary) -> String:
	if str(result.winner) == "timeout":
		return ""
	return str(result.blue_creature if str(result.winner) == "blue" else result.red_creature)


func _count_completed_matches() -> int:
	var count := 0
	for record in records:
		for field in ["a_blue", "b_blue"]:
			if str(record[field].winner) != "timeout":
				count += 1
	return count


func _count_invariant_pairs() -> int:
	var count := 0
	for record in records:
		if bool(record.winner_creature_side_invariant) and bool(record.winner_side_flipped):
			count += 1
	return count


func _count_class_element_pairs() -> int:
	var pairs := {}
	for record in records:
		pairs["%s|%s" % [record.class_a, record.element_a]] = true
		pairs["%s|%s" % [record.class_b, record.element_b]] = true
	return pairs.size()


func _summarize_styles() -> Dictionary:
	var summary: Dictionary = {}
	for style_id in CombatAgentScript.SUPPORTED_STYLES:
		var style_records: Array = records.filter(func(record: Dictionary) -> bool: return str(record.style_id) == style_id)
		var wins: Dictionary = {}
		var durations: Array[float] = []
		var total_damage := 0.0
		var total_hits := 0
		var completed := 0
		for record in style_records:
			for field in ["a_blue", "b_blue"]:
				var match_record: Dictionary = record[field]
				if str(match_record.winner) == "timeout":
					continue
				completed += 1
				var winner := _winner_creature(match_record)
				wins[winner] = int(wins.get(winner, 0)) + 1
				durations.append(float(match_record.metrics.ticks) / 60.0)
				total_damage += float(match_record.metrics.blue_damage) + float(match_record.metrics.red_damage)
				total_hits += int(match_record.metrics.blue_hits) + int(match_record.metrics.red_hits)
		summary[style_id] = {
			"match_count": style_records.size() * 2,
			"completed_count": completed,
			"timeout_count": style_records.size() * 2 - completed,
			"creature_wins": wins,
			"mean_duration_seconds": _mean(durations),
			"mean_damage_per_match": total_damage / float(maxi(1, completed)),
			"mean_geometric_hits_per_match": float(total_hits) / float(maxi(1, completed))
		}
	return summary


func _summarize_loadout_dimension(dimension: String) -> Dictionary:
	var ids: Array = []
	if dimension == "class":
		var content: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/classes.json"))
		ids = content.get("classes", []).map(func(record: Dictionary) -> String: return str(record.id))
	elif dimension == "element":
		var content: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/elements.json"))
		ids = content.get("elements", []).map(func(record: Dictionary) -> String: return str(record.id))
	else:
		var pair_ids := {}
		for record in records:
			pair_ids["%s|%s" % [record.class_a, record.element_a]] = true
			pair_ids["%s|%s" % [record.class_b, record.element_b]] = true
		ids = pair_ids.keys()
	var output: Dictionary = {}
	for id in ids:
		output[id] = {"matches":0, "wins":0, "win_rate":0.0, "win_rate_95_wilson":[], "damage_dealt":0.0, "damage_dealt_per_match":0.0, "healing":0.0, "special_starts":0, "special_hits":0, "special_interruptions":0}
	for pair_record in records:
		for field in ["a_blue", "b_blue"]:
			var match_record: Dictionary = pair_record[field]
			if str(match_record.winner) == "timeout":
				continue
			for side in ["blue", "red"]:
				var loadout_id := ""
				if dimension == "class_element":
					loadout_id = "%s|%s" % [match_record["%s_class_id" % side], match_record["%s_element_id" % side]]
				else:
					var id_field := "%s_%s_id" % [side, dimension]
					loadout_id = str(match_record[id_field])
				if not output.has(loadout_id):
					continue
				var stats: Dictionary = output[loadout_id]
				stats.matches = int(stats.matches) + 1
				var won: bool = str(match_record.winner) == side
				if won:
					stats.wins = int(stats.wins) + 1
				stats.damage_dealt = float(stats.damage_dealt) + float(match_record.metrics["%s_damage" % side])
				stats.healing = float(stats.healing) + float(match_record.metrics["%s_healing" % side])
				stats.special_starts = int(stats.special_starts) + int(match_record.metrics["%s_special_starts" % side])
				stats.special_hits = int(stats.special_hits) + int(match_record.metrics["%s_special_hits" % side])
				stats.special_interruptions = int(stats.special_interruptions) + int(match_record.metrics["%s_special_interruptions" % side])
				output[loadout_id] = stats
	for id in ids:
		var stats: Dictionary = output[id]
		var n := maxi(1, int(stats.matches))
		stats.win_rate = snappedf(float(stats.wins) / float(n), 0.000001)
		stats.win_rate_95_wilson = _wilson_interval(int(stats.wins), n)
		stats.damage_dealt_per_match = snappedf(float(stats.damage_dealt) / float(n), 0.001)
		output[id] = stats
	return output


func _wilson_interval(wins: int, sample_count: int) -> Array[float]:
	var z := 1.96
	var n := float(maxi(1, sample_count))
	var rate := float(wins) / n
	var denominator := 1.0 + z * z / n
	var center := (rate + z * z / (2.0 * n)) / denominator
	var margin := z * sqrt((rate * (1.0 - rate) / n) + (z * z / (4.0 * n * n))) / denominator
	return [snappedf(clampf(center - margin, 0.0, 1.0), 0.000001), snappedf(clampf(center + margin, 0.0, 1.0), 0.000001)]


func _mean(values: Array[float]) -> float:
	if values.is_empty():
		return 0.0
	var total := 0.0
	for value in values:
		total += value
	return snappedf(total / float(values.size()), 0.000001)
