extends SceneTree

const MAX_TICKS := 7200
const CombatAgentScript = preload("res://scripts/combat_agent.gd")

var records: Array[Dictionary] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var roster_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/arena_roster.json"))
	var roster: Array = roster_data.get("fighters", [])
	assert(roster.size() == 4, "style matrix expects the current four-creature roster")
	for style_id in CombatAgentScript.SUPPORTED_STYLES:
		for first_index in roster.size():
			for second_index in range(first_index + 1, roster.size()):
				var forward: Dictionary = await _play_match(roster, first_index, second_index, style_id)
				var reverse: Dictionary = await _play_match(roster, second_index, first_index, style_id)
				var forward_winner := _winner_creature(forward)
				var reverse_winner := _winner_creature(reverse)
				records.append({
					"style_id": style_id,
					"creature_a": str(roster[first_index].id),
					"creature_b": str(roster[second_index].id),
					"a_blue": forward,
					"b_blue": reverse,
					"winner_creature_side_invariant": not forward_winner.is_empty() and forward_winner == reverse_winner,
					"winner_side_flipped": str(forward.winner) != str(reverse.winner)
				})
	var report := {
		"schema_version": 1,
		"simulation": "fixed_60_hz",
		"agent_seed": 2026,
		"styles": CombatAgentScript.SUPPORTED_STYLES,
		"roster": roster.map(func(fighter: Dictionary) -> String: return str(fighter.id)),
		"max_ticks_per_match": MAX_TICKS,
		"match_count": records.size() * 2,
		"completed_match_count": _count_completed_matches(),
		"unresolved_match_count": records.size() * 2 - _count_completed_matches(),
		"side_invariant_pair_count": _count_invariant_pairs(),
		"side_mismatch_pair_count": records.size() - _count_invariant_pairs(),
		"style_summary": _summarize_styles(),
		"records": records
	}
	var output := FileAccess.open("res://.agent/evidence/ai-style-matrix-v1.json", FileAccess.WRITE)
	assert(output != null, "could not write the reproducible AI style matrix")
	output.store_string(JSON.stringify(report, "\t") + "\n")
	output.close()
	print("ai_style_matrix: COMPLETED diagnostic report %s" % JSON.stringify(report))
	quit(0)


func _play_match(roster: Array, blue_index: int, red_index: int, style_id: String) -> Dictionary:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://ai_style_%s_%d_%d_profile.json" % [style_id, blue_index, red_index]
	var telemetry_path := "user://ai_style_%s_%d_%d_telemetry.jsonl" % [style_id, blue_index, red_index]
	arena.profile_path = profile_path
	arena.telemetry_path = telemetry_path
	arena.set_process(false)
	arena.set_physics_process(false)
	root.add_child(arena)
	arena.set_process(false)
	arena.set_physics_process(false)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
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
		"winner": winner,
		"ticks": int(arena.match_telemetry.ticks),
		"blue_hp": snappedf(arena.player_hp, 0.001),
		"red_hp": snappedf(arena.rival_hp, 0.001),
		"metrics": arena.match_telemetry.duplicate(true),
		"final_hash": arena._simulation_state_hash()
	}
	arena.ambience_player.stop()
	arena.impact_player.stop()
	var stored_profile_path := str(arena.profile_path)
	var stored_telemetry_path := str(arena.telemetry_path)
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	for path in [stored_profile_path, stored_profile_path + ".tmp", stored_telemetry_path]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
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


func _mean(values: Array[float]) -> float:
	if values.is_empty():
		return 0.0
	var total := 0.0
	for value in values:
		total += value
	return snappedf(total / float(values.size()), 0.000001)
