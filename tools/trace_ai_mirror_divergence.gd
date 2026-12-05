extends SceneTree

const MAX_TICKS := 7200
const CENTER_X := 320.0

var pair_reports: Array[Dictionary] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var roster_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/arena_roster.json"))
	var roster: Array = roster_data.get("fighters", [])
	var cases := [[0, 2], [0, 3], [2, 3]]
	for pair in cases:
		pair_reports.append(await _trace_pair(roster, int(pair[0]), int(pair[1])))
	var report := {
		"schema_version":1,
		"simulation":"fixed_60_hz",
		"style":"aggressive",
		"seed":2026,
		"max_ticks":MAX_TICKS,
		"canonical_comparison":"per-creature; horizontal position and facing reflected by team side",
		"pairs":pair_reports
	}
	var output_path := "res://.agent/evidence/ai-mirror-divergence-trace-v3.json"
	for argument in OS.get_cmdline_user_args():
		if str(argument).begins_with("--output="):
			output_path = str(argument).trim_prefix("--output=")
	assert(output_path.begins_with("res://.agent/evidence/"), "divergence trace output must remain versioned under .agent/evidence")
	var output := FileAccess.open(output_path, FileAccess.WRITE)
	assert(output != null, "could not write paired AI mirror divergence trace")
	output.store_string(JSON.stringify(report, "\t") + "\n")
	output.close()
	print("ai_mirror_divergence_trace: ", JSON.stringify(pair_reports.map(func(item: Dictionary) -> Dictionary: return {"creatures":[item.creature_a,item.creature_b], "first_divergence":item.first_divergence.tick if not item.first_divergence.is_empty() else -1, "different_fields":item.first_divergence.fields.keys() if not item.first_divergence.is_empty() else [], "forward_match":item.forward_match, "reverse_match":item.reverse_match})))
	quit(0)


func _trace_pair(roster: Array, creature_a: int, creature_b: int) -> Dictionary:
	var forward = await _make_arena("mirror_trace_forward_%d_%d" % [creature_a, creature_b], creature_a, creature_b)
	var reverse = await _make_arena("mirror_trace_reverse_%d_%d" % [creature_b, creature_a], creature_b, creature_a)
	var ids := [str(roster[creature_a].id), str(roster[creature_b].id)]
	var initial_forward := _canonical_state(forward, ids)
	var initial_reverse := _canonical_state(reverse, ids)
	assert(JSON.stringify(initial_forward) == JSON.stringify(initial_reverse), "paired matchups must begin in equivalent per-creature states")
	var history: Array[Dictionary] = []
	var divergence: Dictionary = {}
	var tail: Array[Dictionary] = []
	for _step in MAX_TICKS:
		if forward.ended and reverse.ended:
			break
		var tick := mini(int(forward.simulation_tick), int(reverse.simulation_tick)) + 1
		var before_forward: Dictionary = forward.match_telemetry.duplicate(true)
		var before_reverse: Dictionary = reverse.match_telemetry.duplicate(true)
		var forward_phase_start: int = forward.ai_special_phase_trace.size()
		var reverse_phase_start: int = reverse.ai_special_phase_trace.size()
		if not forward.ended:
			forward._simulate_tick(forward.COMBAT_TICK_DELTA, {"move":Vector2.ZERO,"run":false,"guard":false})
		if not reverse.ended:
			reverse._simulate_tick(reverse.COMBAT_TICK_DELTA, {"move":Vector2.ZERO,"run":false,"guard":false})
		var state_forward := _canonical_state(forward, ids)
		var state_reverse := _canonical_state(reverse, ids)
		var record := {
			"tick":tick,
			"forward":state_forward,
			"reverse":state_reverse,
			"forward_decisions":_decisions_at(forward, tick, ids[0], ids[1]),
			"reverse_decisions":_decisions_at(reverse, tick, ids[1], ids[0]),
			"forward_special_phases":_special_phases_since(forward, forward_phase_start),
			"reverse_special_phases":_special_phases_since(reverse, reverse_phase_start),
			"forward_events":_events_delta(before_forward, forward.match_telemetry, ids, true),
			"reverse_events":_events_delta(before_reverse, reverse.match_telemetry, ids, false)
		}
		history.append(record)
		if divergence.is_empty() and history.size() > 4:
			history.pop_front()
		if divergence.is_empty() and JSON.stringify(state_forward) != JSON.stringify(state_reverse):
			var fields := _diff_fields(state_forward,state_reverse)
			divergence = {"tick":tick,"fields":fields,"forward_decisions":record.forward_decisions,"reverse_decisions":record.reverse_decisions,"forward_special_phases":record.forward_special_phases,"reverse_special_phases":record.reverse_special_phases,"forward_events":record.forward_events,"reverse_events":record.reverse_events}
			for prior_index in range(maxi(0, history.size() - 4), history.size()):
				tail.append(history[prior_index])
		elif not divergence.is_empty() and tail.size() < 8:
			tail.append(record)
	var result := {
		"creature_a":ids[0],"creature_b":ids[1],
		"forward_match":_match_result(forward),
		"reverse_match":_match_result(reverse),
		"first_divergence":divergence,
		"context":tail
	}
	await _cleanup_arena(forward)
	await _cleanup_arena(reverse)
	return result


func _make_arena(suffix: String, blue_index: int, red_index: int):
	var arena = load("res://scenes/arena.tscn").instantiate()
	arena.profile_path = "user://%s_profile.json" % suffix
	arena.telemetry_path = "user://%s_telemetry.jsonl" % suffix
	arena.telemetry_enabled = false
	arena.combat_benchmark_fast_mode = true
	arena.ai_decision_trace_enabled = true
	arena.ai_special_phase_trace_enabled = true
	arena.set_process(false)
	arena.set_physics_process(false)
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	arena._set_ai_only_mode(blue_index, red_index, "aggressive", "aggressive", 2026)
	arena.simulation_tick = 0
	arena.command_log.clear()
	arena.ai_decision_trace.clear()
	arena.ai_special_phase_trace.clear()
	return arena


func _canonical_state(arena, ids: Array) -> Dictionary:
	var state := {}
	for fighter_id in ids:
		var actor := _actor_for_id(arena, str(fighter_id))
		var blue := str(actor.team) == "blue"
		var side_sign := 1.0 if blue else -1.0
		var node: Node2D = actor.node
		var facing := float(arena.player_facing) if blue else (-1.0 if arena.rival_sprite.flip_h else 1.0)
		var agent = arena.ai_blue_agent if blue else arena.ai_red_agent
		var snapshot := {
			"position":[snappedf((node.position.x - CENTER_X) * side_sign,0.001),snappedf(node.position.y,0.001)],
			"facing_toward_enemy":snappedf(facing * side_sign,0.001),
			"hp":snappedf(float(arena.player_hp if blue else arena.rival_hp),0.001),
			"energy":snappedf(float(arena.player_energy if blue else arena.rival_energy),0.001),
			"attack":[snappedf(float(arena.player_attack_cd if blue else arena.rival_attack_cd),0.001),snappedf(float(arena.player_attack_flash if blue else arena.rival_attack_flash),0.001),snappedf(float(arena.player_attack_elapsed if blue else arena.rival_attack_elapsed),0.001),bool(arena.player_attack_pending if blue else arena.rival_attack_pending),bool(arena.player_attack_resolved if blue else arena.rival_attack_resolved),bool(arena.player_attack_connected if blue else arena.rival_attack_connected),int(arena.player_combo_step if blue else arena.rival_combo_step)],
			"special":[snappedf(float(arena.special_cd if blue else arena.rival_special_cd),0.001),bool(arena.player_special_pending if blue else arena.rival_special_pending),snappedf(float(arena.player_special_elapsed if blue else arena.rival_special_elapsed),0.001)],
			"impact":[snappedf(float(arena.player_hitstun_timer if blue else arena.rival_hitstun_timer),0.001),snappedf(float(arena.player_knockdown_timer if blue else arena.rival_knockdown_timer),0.001),snappedf(float(arena.player_recovery_invulnerability_timer if blue else arena.rival_recovery_invulnerability_timer),0.001)],
			"statuses":arena._status_signature(arena.player_status_timers if blue else arena.rival_status_timers),
			"agent_rng":int(agent.rng.state),
			"metrics":[int(arena.match_telemetry.blue_attack_starts if blue else arena.match_telemetry.red_attack_starts),int(arena.match_telemetry.blue_hits if blue else arena.match_telemetry.red_hits),int(arena.match_telemetry.blue_special_starts if blue else arena.match_telemetry.red_special_starts),int(arena.match_telemetry.blue_special_hits if blue else arena.match_telemetry.red_special_hits)]
		}
		state[str(fighter_id)] = snapshot
	return state


func _actor_for_id(arena, fighter_id: String) -> Dictionary:
	if str(arena.arena_roster[arena.player_species_index].id) == fighter_id:
		return {"team":"blue","node":arena.player}
	return {"team":"red","node":arena.rival}


func _decisions_at(arena, tick: int, blue_id: String, red_id: String) -> Array:
	var decisions: Array = []
	for row in arena.ai_decision_trace:
		if int(row[0]) != tick:
			continue
		var fighter_id := blue_id if str(row[1]) == "blue" else red_id
		decisions.append({"creature":fighter_id,"phase":str(row[2]),"target_creature":str(row[5]),"distance":float(row[7]),"rng":int(row[8]),"move":row[9],"run":bool(row[10]),"attack":bool(row[11]),"special":bool(row[12]),"ranged":bool(row[13])})
	return decisions


func _events_delta(before: Dictionary, after: Dictionary, ids: Array, forward: bool) -> Dictionary:
	var events := {}
	var metric_names := ["attack_starts","hits","special_starts","special_hits","special_interruptions","projectile_starts","projectile_hits"]
	for side in ["blue","red"]:
		var fighter_id := str(ids[0]) if (side == "blue") == forward else str(ids[1])
		for metric in metric_names:
			var key := "%s_%s" % [side,metric]
			var delta := int(after.get(key,0)) - int(before.get(key,0))
			if delta != 0:
				events["%s.%s" % [fighter_id,metric]] = delta
	return events


func _special_phases_since(arena, start_index: int) -> Array:
	return arena.ai_special_phase_trace.slice(start_index)


func _diff_fields(first: Dictionary, second: Dictionary) -> Dictionary:
	var differences := {}
	for fighter_id in first:
		var first_state: Dictionary = first[fighter_id]
		var second_state: Dictionary = second[fighter_id]
		for field in first_state:
			if JSON.stringify(first_state[field]) != JSON.stringify(second_state.get(field)):
				differences["%s.%s" % [fighter_id,field]] = {"forward":first_state[field],"reverse":second_state.get(field)}
	return differences


func _match_result(arena) -> Dictionary:
	return {"winner":"blue" if arena.ended and arena.player_hp > 0.0 else ("red" if arena.ended else "timeout"),"ticks":int(arena.match_telemetry.ticks),"blue_hp":snappedf(float(arena.player_hp),0.001),"red_hp":snappedf(float(arena.rival_hp),0.001),"hash":arena._simulation_state_hash()}


func _cleanup_arena(arena) -> void:
	var paths := [str(arena.profile_path),str(arena.profile_path)+".tmp",str(arena.telemetry_path)]
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	for path in paths:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
