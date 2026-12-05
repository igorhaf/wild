extends SceneTree

const MAX_TICKS := 7200
const CENTER_X := 320.0

var pair_reports: Array[Dictionary] = []
var style_a := "aggressive"
var style_b := "aggressive"
var ruleset_id := "competitive"
var progression_level := 1
var equipment_a := "none"
var equipment_b := "none"
var class_a := ""
var class_b := ""
var element_a := ""
var element_b := ""
var seed_value := 2026


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var roster_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/arena_roster.json"))
	var roster: Array = roster_data.get("fighters", [])
	var cases := [[0, 2], [0, 3], [2, 3]]
	style_a = OS.get_environment("AI_MIRROR_STYLE_A") if not OS.get_environment("AI_MIRROR_STYLE_A").is_empty() else style_a
	style_b = OS.get_environment("AI_MIRROR_STYLE_B") if not OS.get_environment("AI_MIRROR_STYLE_B").is_empty() else style_b
	var requested_ruleset := OS.get_environment("AI_MIRROR_RULESET")
	if requested_ruleset in ["casual", "free"]:
		ruleset_id = requested_ruleset
	progression_level = maxi(1, int(OS.get_environment("AI_MIRROR_LEVEL"))) if not OS.get_environment("AI_MIRROR_LEVEL").is_empty() else progression_level
	equipment_a = OS.get_environment("AI_MIRROR_EQUIPMENT_A") if not OS.get_environment("AI_MIRROR_EQUIPMENT_A").is_empty() else equipment_a
	equipment_b = OS.get_environment("AI_MIRROR_EQUIPMENT_B") if not OS.get_environment("AI_MIRROR_EQUIPMENT_B").is_empty() else equipment_b
	class_a = OS.get_environment("AI_MIRROR_CLASS_A")
	class_b = OS.get_environment("AI_MIRROR_CLASS_B")
	element_a = OS.get_environment("AI_MIRROR_ELEMENT_A")
	element_b = OS.get_environment("AI_MIRROR_ELEMENT_B")
	seed_value = maxi(1, int(OS.get_environment("AI_MIRROR_SEED"))) if not OS.get_environment("AI_MIRROR_SEED").is_empty() else seed_value
	var requested_a := OS.get_environment("AI_MIRROR_SPECIES_A")
	var requested_b := OS.get_environment("AI_MIRROR_SPECIES_B")
	if not requested_a.is_empty() and not requested_b.is_empty():
		var index_a := -1
		var index_b := -1
		for index in roster.size():
			if str(roster[index].id) == requested_a:
				index_a = index
			if str(roster[index].id) == requested_b:
				index_b = index
		assert(index_a >= 0 and index_b >= 0 and index_a != index_b, "requested mirror species must be two distinct roster IDs")
		cases = [[index_a, index_b]]
	for pair in cases:
		pair_reports.append(await _trace_pair(roster, int(pair[0]), int(pair[1])))
	var report := {
		"schema_version":1,
		"simulation":"fixed_60_hz",
		"styles_by_creature":{"a":style_a,"b":style_b},
		"ruleset":ruleset_id,
		"progression_level":progression_level,
		"equipment_by_creature":{"a":equipment_a,"b":equipment_b},
		"class_by_creature":{"a":class_a,"b":class_b},
		"element_by_creature":{"a":element_a,"b":element_b},
		"seed":seed_value,
		"max_ticks":MAX_TICKS,
		"canonical_comparison":"per-creature; horizontal position and facing reflected by team side; position quantized to 0.01 px to ignore sub-hundredth-pixel float noise",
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
	var forward = await _make_arena("mirror_trace_forward_%d_%d" % [creature_a, creature_b], creature_a, creature_b, style_a, style_b, equipment_a, equipment_b, class_a, class_b, element_a, element_b)
	var reverse = await _make_arena("mirror_trace_reverse_%d_%d" % [creature_b, creature_a], creature_b, creature_a, style_b, style_a, equipment_b, equipment_a, class_b, class_a, element_b, element_a)
	var ids := [str(roster[creature_a].id), str(roster[creature_b].id)]
	var initial_forward := _canonical_state(forward, ids)
	var initial_reverse := _canonical_state(reverse, ids)
	assert(JSON.stringify(initial_forward) == JSON.stringify(initial_reverse), "paired matchups must begin in equivalent per-creature states: forward=%s reverse=%s" % [JSON.stringify(initial_forward), JSON.stringify(initial_reverse)])
	var history: Array[Dictionary] = []
	var divergence: Dictionary = {}
	var tail: Array[Dictionary] = []
	var forward_blue_combo := 0
	var forward_red_combo := 0
	var reverse_blue_combo := 0
	var reverse_red_combo := 0
	var combo_trace: Array[Dictionary] = []
	var sampled_states: Array[Dictionary] = []
	for _step in MAX_TICKS:
		if forward.ended and reverse.ended:
			break
		var tick := maxi(int(forward.simulation_tick), int(reverse.simulation_tick)) + 1
		var before_forward: Dictionary = forward.match_telemetry.duplicate(true)
		var before_reverse: Dictionary = reverse.match_telemetry.duplicate(true)
		var forward_phase_start: int = forward.ai_special_phase_trace.size()
		var reverse_phase_start: int = reverse.ai_special_phase_trace.size()
		if not forward.ended:
			forward._simulate_tick(forward.COMBAT_TICK_DELTA, {"move":Vector2.ZERO,"run":false,"guard":false})
		if not reverse.ended:
			reverse._simulate_tick(reverse.COMBAT_TICK_DELTA, {"move":Vector2.ZERO,"run":false,"guard":false})
		forward_blue_combo = maxi(forward_blue_combo, forward.player_combo_step)
		forward_red_combo = maxi(forward_red_combo, forward.rival_combo_step)
		reverse_blue_combo = maxi(reverse_blue_combo, reverse.player_combo_step)
		reverse_red_combo = maxi(reverse_red_combo, reverse.rival_combo_step)
		if style_a == "combo_specialist" or style_b == "combo_specialist":
			combo_trace.append({"tick":tick,"forward":{"a":_fighter_combo_state(forward, ids[0]),"b":_fighter_combo_state(forward, ids[1]),"positions":_raw_positions(forward)},"reverse":{"a":_fighter_combo_state(reverse, ids[0]),"b":_fighter_combo_state(reverse, ids[1]),"positions":_raw_positions(reverse)}})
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
		if tick == 1 or tick == 16 or tick % 600 == 0:
			sampled_states.append({
				"tick":tick,
				"forward":state_forward,
				"reverse":state_reverse,
				"forward_decisions":record.forward_decisions,
				"reverse_decisions":record.reverse_decisions,
				"forward_events":record.forward_events,
				"reverse_events":record.reverse_events
			})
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
		"forward_max_combo":{"blue":forward_blue_combo,"red":forward_red_combo},
		"reverse_max_combo":{"blue":reverse_blue_combo,"red":reverse_red_combo},
		"combo_trace":combo_trace,
		"sampled_states":sampled_states,
		"forward_terminal_state":_canonical_state(forward, ids),
		"reverse_terminal_state":_canonical_state(reverse, ids),
		"first_divergence":divergence,
		"context":tail
	}
	await _cleanup_arena(forward)
	await _cleanup_arena(reverse)
	return result


func _make_arena(suffix: String, blue_index: int, red_index: int, blue_style: String, red_style: String, blue_equipment: String, red_equipment: String, blue_class: String = "", red_class: String = "", blue_element: String = "", red_element: String = ""):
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
	var has_borrowed_matrix_loadout := not blue_class.is_empty() and not red_class.is_empty() and not blue_element.is_empty() and not red_element.is_empty()
	if has_borrowed_matrix_loadout:
		arena.class_capacity_normalization_enabled = false
		arena.unified_capacity_normalization_enabled = true
		arena._prepare_unified_capacity_roster(blue_index, red_index, blue_class, red_class, blue_element, red_element, {}, {}, {}, {}, blue_equipment if blue_equipment == red_equipment else "", progression_level, progression_level)
	arena._set_ai_only_mode(blue_index, red_index, blue_style, red_style, seed_value)
	if ruleset_id in ["casual", "free"]:
		arena.casual_arena_mode = ruleset_id == "casual"
		arena.free_arena_mode = ruleset_id == "free"
		arena.active_arena_ruleset = ruleset_id
		var blue_profile: Dictionary = arena._growth_adjusted_fighter(roster_for_index(arena, blue_index), progression_level, false)
		var red_profile: Dictionary = arena._growth_adjusted_fighter(roster_for_index(arena, red_index), progression_level, false)
		blue_profile = arena._apply_pve_equipment(blue_profile, arena.competitive_equipment_catalog.get(blue_equipment, {}))
		red_profile = arena._apply_pve_equipment(red_profile, arena.competitive_equipment_catalog.get(red_equipment, {}))
		arena.arena_roster[blue_index] = blue_profile
		arena.arena_roster[red_index] = red_profile
		arena.player_team[0].max_hp = float(blue_profile.max_hp)
		arena.rival_team[0].max_hp = float(red_profile.max_hp)
		arena.player_hp = float(blue_profile.max_hp)
		arena.rival_hp = float(red_profile.max_hp)
		arena.player_energy = float(blue_profile.get("max_energy", 100.0))
		arena.rival_energy = float(red_profile.get("max_energy", 100.0))
	arena.simulation_tick = 0
	arena.command_log.clear()
	arena.ai_decision_trace.clear()
	arena.ai_special_phase_trace.clear()
	return arena


func roster_for_index(arena, fighter_index: int) -> Dictionary:
	return arena.arena_roster[fighter_index].duplicate(true)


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
			"profile":[str(arena.arena_roster[int(actor.get("fighter_index", arena.player_species_index if blue else arena.rival_team[0].fighter_index))].get("_pve_equipment_id", "")),int(arena.arena_roster[int(actor.get("fighter_index", arena.player_species_index if blue else arena.rival_team[0].fighter_index))].get("_arena_progression_level", 1))],
			"position":[snappedf((node.position.x - CENTER_X) * side_sign,0.01),snappedf(node.position.y,0.01)],
			"facing_toward_enemy":snappedf(facing * side_sign,0.001),
			"hp":snappedf(float(arena.player_hp if blue else arena.rival_hp),0.001),
			"energy":snappedf(float(arena.player_energy if blue else arena.rival_energy),0.001),
			"attack":[snappedf(float(arena.player_attack_cd if blue else arena.rival_attack_cd),0.001),snappedf(float(arena.player_attack_flash if blue else arena.rival_attack_flash),0.001),snappedf(float(arena.player_attack_elapsed if blue else arena.rival_attack_elapsed),0.001),bool(arena.player_attack_pending if blue else arena.rival_attack_pending),bool(arena.player_attack_resolved if blue else arena.rival_attack_resolved),bool(arena.player_attack_connected if blue else arena.rival_attack_connected),int(arena.player_combo_step if blue else arena.rival_combo_step),snappedf(float(arena.player_attack_damage_scale if blue else arena.rival_attack_damage_scale),0.001)],
			"special":[snappedf(float(arena.special_cd if blue else arena.rival_special_cd),0.001),bool(arena.player_special_pending if blue else arena.rival_special_pending),snappedf(float(arena.player_special_elapsed if blue else arena.rival_special_elapsed),0.001)],
			"impact":[snappedf(float(arena.player_hitstun_timer if blue else arena.rival_hitstun_timer),0.001),snappedf(float(arena.player_knockdown_timer if blue else arena.rival_knockdown_timer),0.001),snappedf(float(arena.player_recovery_invulnerability_timer if blue else arena.rival_recovery_invulnerability_timer),0.001)],
			"stagger_meter":snappedf(float(arena.player_stagger_meter if blue else arena.rival_stagger_meter),0.001),
			"statuses":arena._status_signature(arena.player_status_timers if blue else arena.rival_status_timers),
			"agent_rng":int(agent.rng.state),
			"metrics":[int(arena.match_telemetry.blue_attack_starts if blue else arena.match_telemetry.red_attack_starts),int(arena.match_telemetry.blue_hits if blue else arena.match_telemetry.red_hits),int(arena.match_telemetry.blue_special_starts if blue else arena.match_telemetry.red_special_starts),int(arena.match_telemetry.blue_special_hits if blue else arena.match_telemetry.red_special_hits)]
		}
		state[str(fighter_id)] = snapshot
	return state


func _fighter_combo_state(arena, fighter_id: String) -> Dictionary:
	var actor := _actor_for_id(arena, fighter_id)
	var blue := str(actor.team) == "blue"
	return {
		"combo_step":arena.player_combo_step if blue else arena.rival_combo_step,
		"attack_flash":snappedf(float(arena.player_attack_flash if blue else arena.rival_attack_flash),0.001),
		"attack_elapsed":snappedf(float(arena.player_attack_elapsed if blue else arena.rival_attack_elapsed),0.001),
		"attack_cooldown":snappedf(float(arena.player_attack_cd if blue else arena.rival_attack_cd),0.001),
		"attack_resolved":bool(arena.player_attack_resolved if blue else arena.rival_attack_resolved),
		"attack_connected":bool(arena.player_attack_connected if blue else arena.rival_attack_connected),
		"attack_damage_scale":snappedf(float(arena.player_attack_damage_scale if blue else arena.rival_attack_damage_scale),0.001),
		"combo_ready":bool(arena._ai_player_combo_ready() if blue else arena._ai_rival_combo_ready())
	}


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


func _raw_positions(arena) -> Dictionary:
	return {"blue":[snappedf(arena.player.position.x,0.01),snappedf(arena.player.position.y,0.01)],"red":[snappedf(arena.rival.position.x,0.01),snappedf(arena.rival.position.y,0.01)],"blue_move":[snappedf(arena.player_input_direction.x,0.01),snappedf(arena.player_input_direction.y,0.01)],"blue_attack_starts":int(arena.match_telemetry.blue_attack_starts),"red_attack_starts":int(arena.match_telemetry.red_attack_starts),"blue_hits":int(arena.match_telemetry.blue_hits),"red_hits":int(arena.match_telemetry.red_hits)}
