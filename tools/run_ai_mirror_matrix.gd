extends SceneTree

const MAX_TICKS := 7200

var results: Array[Dictionary] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var roster_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/arena_roster.json"))
	var roster: Array = roster_data.get("fighters", [])
	assert(roster.size() == 4, "mirror matrix expects the current four-creature roster")
	for first_index in roster.size():
		for second_index in range(first_index + 1, roster.size()):
			var forward: Dictionary = await _play_match(roster, first_index, second_index)
			var reverse: Dictionary = await _play_match(roster, second_index, first_index)
			var forward_winner_creature := _winner_creature(forward)
			var reverse_winner_creature := _winner_creature(reverse)
			results.append({
				"creature_a": str(roster[first_index].id),
				"creature_b": str(roster[second_index].id),
				"a_blue": forward,
				"b_blue": reverse,
				"winner_creature_side_invariant": not forward_winner_creature.is_empty() and forward_winner_creature == reverse_winner_creature,
				"winner_side_flipped": str(forward.get("winner", "timeout")) != str(reverse.get("winner", "timeout"))
			})
	var report := {
		"schema_version": 1,
		"simulation": "fixed_60_hz",
		"max_ticks_per_match": MAX_TICKS,
		"match_count": results.size() * 2,
		"completed_match_count": _count_completed_matches(),
		"unresolved_match_count": _count_unresolved_matches(),
		"side_invariant_pair_count": _count_invariant_pairs(),
		"side_mismatch_pair_count": _count_mismatch_pairs(),
		"pairs": results
	}
	var output_path := "res://.agent/evidence/ai-mirror-matrix-v1.json"
	for argument in OS.get_cmdline_user_args():
		if str(argument).begins_with("--output="):
			output_path = str(argument).trim_prefix("--output=")
	assert(output_path.begins_with("res://.agent/evidence/"), "mirror matrix output must remain versioned under .agent/evidence")
	var output := FileAccess.open(output_path, FileAccess.WRITE)
	assert(output != null, "could not write the reproducible mirror matrix evidence")
	output.store_string(JSON.stringify(report, "\t") + "\n")
	output.close()
	print("ai_mirror_matrix: COMPLETED (see unresolved and side-mismatch counts; this is diagnostic, not a balance pass) %s" % JSON.stringify(report))
	quit(0)


func _play_match(roster: Array, blue_index: int, red_index: int) -> Dictionary:
	var arena = load("res://scenes/arena.tscn").instantiate()
	arena.profile_path = "user://ai_mirror_matrix_profile_%d_%d.json" % [blue_index, red_index]
	arena.telemetry_path = "user://ai_mirror_matrix_telemetry_%d_%d.jsonl" % [blue_index, red_index]
	arena.set_process(false)
	arena.set_physics_process(false)
	root.add_child(arena)
	arena.set_process(false)
	arena.set_physics_process(false)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	arena._set_ai_only_mode(blue_index, red_index)
	arena.simulation_tick = 0
	arena.command_log.clear()
	var anomaly_trace: Array[Dictionary] = []
	var blue_id := str(roster[blue_index].id)
	var red_id := str(roster[red_index].id)
	var trace_pair := (blue_id == "ember_fox" and red_id == "amber_beetle") or (blue_id == "amber_beetle" and red_id == "ember_fox")
	for _tick in MAX_TICKS:
		if arena.ended:
			break
		var metrics_before: Dictionary = arena.match_telemetry.duplicate(true)
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.ZERO, "run":false, "guard":false})
		if trace_pair:
			for side in ["blue", "red"]:
				for event_name in ["attack_starts", "hits"]:
					var metric := "%s_%s" % [side, event_name]
					if int(arena.match_telemetry.get(metric, 0)) > int(metrics_before.get(metric, 0)):
						anomaly_trace.append({
							"tick": arena.simulation_tick,
							"event": "%s_%s" % [side, event_name],
							"blue_position": [snappedf(arena.player.position.x, 0.001), snappedf(arena.player.position.y, 0.001)],
							"red_position": [snappedf(arena.rival.position.x, 0.001), snappedf(arena.rival.position.y, 0.001)],
							"blue_hp": snappedf(arena.player_hp, 0.001),
							"red_hp": snappedf(arena.rival_hp, 0.001),
							"blue_attack_elapsed": snappedf(arena.player_attack_elapsed, 0.001),
							"red_attack_elapsed": snappedf(arena.rival_attack_elapsed, 0.001),
							"blue_hitstun": snappedf(arena.player_hitstun_timer, 0.001),
							"red_hitstun": snappedf(arena.rival_hitstun_timer, 0.001)
						})
	var winner := "blue" if arena.ended and arena.player_hp > 0.0 else ("red" if arena.ended else "timeout")
	var result := {
		"blue_creature": str(roster[blue_index].id),
		"red_creature": str(roster[red_index].id),
		"winner": winner,
		"ticks": int(arena.match_telemetry.get("ticks", 0)),
		"blue_hp": snappedf(arena.player_hp, 0.001),
		"red_hp": snappedf(arena.rival_hp, 0.001),
		"metrics": arena.match_telemetry.duplicate(true),
		"final_hash": arena._simulation_state_hash()
	}
	if trace_pair:
		result["anomaly_trace"] = anomaly_trace
	var profile_path := str(arena.profile_path)
	var telemetry_path := str(arena.telemetry_path)
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	for path in [profile_path, profile_path + ".tmp", telemetry_path]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(str(path)))
	return result


func _winner_creature(result: Dictionary) -> String:
	if str(result.get("winner", "timeout")) == "timeout":
		return ""
	return str(result.blue_creature if str(result.winner) == "blue" else result.red_creature)


func _count_completed_matches() -> int:
	var count := 0
	for pair in results:
		for key in ["a_blue", "b_blue"]:
			if str(pair[key].winner) != "timeout":
				count += 1
	return count


func _count_unresolved_matches() -> int:
	return results.size() * 2 - _count_completed_matches()


func _count_invariant_pairs() -> int:
	var count := 0
	for pair in results:
		if bool(pair.winner_creature_side_invariant) and bool(pair.winner_side_flipped):
			count += 1
	return count


func _count_mismatch_pairs() -> int:
	return results.size() - _count_invariant_pairs()
