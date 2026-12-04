extends SceneTree

const MAX_TICKS := 7200

var matches: Array[Dictionary] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var roster_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/arena_roster.json"))
	var roster: Array = roster_data.get("fighters", [])
	var arena = load("res://scenes/arena.tscn").instantiate()
	arena.telemetry_enabled = false
	arena.combat_benchmark_fast_mode = true
	arena.ai_decision_trace_enabled = true
	arena.set_process(false)
	arena.set_physics_process(false)
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	arena.ambience_player.stop()
	arena.impact_player.stop()
	var matchup := [
		{"name":"ember_blue_vs_otter_red", "blue":0, "red":2, "class_blue":"guardian", "class_red":"berserker", "element_blue":"nature", "element_red":"earth"},
		{"name":"otter_blue_vs_ember_red", "blue":2, "red":0, "class_blue":"berserker", "class_red":"guardian", "element_blue":"earth", "element_red":"nature"}
	]
	for config in matchup:
		matches.append(await _trace_match(arena, roster, config))
	var report := {"schema_version":1, "simulation":"fixed_60_hz", "agent_seed":2026, "style":"long_range", "team_size":2, "max_ticks":MAX_TICKS, "decision_columns":["tick", "side", "phase", "actor_id", "actor_team", "target_id", "target_team", "distance", "rng_state", "move_xy", "run", "attack", "special", "ranged", "guard", "support", "toward_target_xy"], "matches":matches}
	var output := FileAccess.open("res://.agent/evidence/ai-team-nearest-target-trace-v1.json", FileAccess.WRITE)
	assert(output != null, "could not write team target trace")
	output.store_string(JSON.stringify(report, "\t") + "\n")
	output.close()
	print("ai_team_target_trace: %s" % JSON.stringify(matches.map(func(item: Dictionary) -> Dictionary: return {"match":item.name, "winner":item.winner, "ticks":item.ticks, "blue":item.blue_totals, "red":item.red_totals, "close_range_disengages":item.close_range_disengages, "event_count":item.events.size()})))
	arena.queue_free()
	quit(0)


func _trace_match(arena, roster: Array, config: Dictionary) -> Dictionary:
	var blue_fighter: Dictionary = arena.arena_roster[int(config.blue)]
	blue_fighter.class_id = str(config.class_blue)
	blue_fighter.element_id = str(config.element_blue)
	arena.arena_roster[int(config.blue)] = blue_fighter
	var red_fighter: Dictionary = arena.arena_roster[int(config.red)]
	red_fighter.class_id = str(config.class_red)
	red_fighter.element_id = str(config.element_red)
	arena.arena_roster[int(config.red)] = red_fighter
	arena._set_ai_only_mode(int(config.blue), int(config.red), "long_range", "long_range", 2026, 2)
	arena.class_fused = false
	arena.element_fused = false
	arena.rival_class_fused = false
	arena.rival_element_fused = false
	arena.simulation_tick = 0
	arena.command_log.clear()
	arena.particles.clear()
	arena.ai_decision_trace.clear()
	var previous_metrics: Dictionary = arena.match_telemetry.duplicate(true)
	var events: Array[Dictionary] = []
	var snapshots: Array[Dictionary] = []
	for _step in MAX_TICKS:
		if arena.ended:
			break
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.ZERO, "run":false, "guard":false})
		var changed: Dictionary = {}
		for key in ["blue_attack_starts", "blue_hits", "blue_special_starts", "blue_special_hits", "blue_projectile_starts", "blue_projectile_hits", "blue_support_actions", "red_attack_starts", "red_hits", "red_special_starts", "red_special_hits", "red_projectile_starts", "red_projectile_hits", "red_support_actions"]:
			var current_value := float(arena.match_telemetry.get(key, 0.0))
			var prior_value := float(previous_metrics.get(key, 0.0))
			if current_value != prior_value:
				changed[key] = current_value - prior_value
		if not changed.is_empty():
			events.append({"tick":arena.simulation_tick, "events":changed, "hp":[snappedf(arena.player_hp, 0.001), snappedf(arena.rival_hp, 0.001)], "team_hp":[snappedf(arena._team_total_health(arena.player_team), 0.001), snappedf(arena._team_total_health(arena.rival_team), 0.001)]})
		previous_metrics = arena.match_telemetry.duplicate(true)
		if arena.simulation_tick % 30 == 0 or not changed.is_empty():
			snapshots.append(_snapshot(arena))
	var blue_total: float = arena._team_total_health(arena.player_team)
	var red_total: float = arena._team_total_health(arena.rival_team)
	var close_range_disengages := 0
	for decision in arena.ai_decision_trace:
		if str(decision[1]) != "red" or str(decision[2]) != "movement" or float(decision[7]) >= 145.0:
			continue
		var intent := Vector2(float(decision[9][0]), float(decision[9][1]))
		var toward := Vector2(float(decision[16][0]), float(decision[16][1]))
		if intent.dot(toward) < -0.5:
			close_range_disengages += 1
	assert(close_range_disengages > 0, "red long-range leader should record at least one close-range disengagement")
	return {
		"name":str(config.name),
		"blue_creature":str(roster[int(config.blue)].id),
		"red_creature":str(roster[int(config.red)].id),
		"blue_loadout":[str(config.class_blue), str(config.element_blue)],
		"red_loadout":[str(config.class_red), str(config.element_red)],
		"winner":"blue" if blue_total > 0.0 and arena.ended else ("red" if arena.ended else "timeout"),
		"ticks":arena.simulation_tick,
		"blue_totals":{"team_hp":snappedf(blue_total, 0.001), "healing":snappedf(float(arena.match_telemetry.blue_healing), 0.001), "support_actions":int(arena.match_telemetry.blue_support_actions), "projectile_starts":int(arena.match_telemetry.blue_projectile_starts), "projectile_hits":int(arena.match_telemetry.blue_projectile_hits), "attack_starts":int(arena.match_telemetry.blue_attack_starts), "hits":int(arena.match_telemetry.blue_hits)},
		"red_totals":{"team_hp":snappedf(red_total, 0.001), "healing":snappedf(float(arena.match_telemetry.red_healing), 0.001), "support_actions":int(arena.match_telemetry.red_support_actions), "projectile_starts":int(arena.match_telemetry.red_projectile_starts), "projectile_hits":int(arena.match_telemetry.red_projectile_hits), "attack_starts":int(arena.match_telemetry.red_attack_starts), "hits":int(arena.match_telemetry.red_hits)},
		"final_hash":arena._simulation_state_hash(),
		"close_range_disengages":close_range_disengages,
		"agent_decisions":arena.ai_decision_trace.duplicate(true),
		"events":events,
		"snapshots":snapshots
	}


func _snapshot(arena) -> Dictionary:
	var blue_primary: Dictionary = arena.player_team[0]
	var red_primary: Dictionary = arena.rival_team[0]
	var blue_target: Dictionary = arena._nearest_enemy_combatant(blue_primary, arena.player.position)
	var red_target: Dictionary = arena._nearest_enemy_combatant(red_primary, arena.rival.position)
	return {
		"tick":arena.simulation_tick,
		"primary":[_combatant_snapshot(arena.player_team[0], arena), _combatant_snapshot(arena.rival_team[0], arena)],
		"supports":[_combatant_snapshot(arena.player_team[1], arena), _combatant_snapshot(arena.rival_team[1], arena)],
		"primary_targets":[_target_snapshot(blue_primary, blue_target, arena), _target_snapshot(red_primary, red_target, arena)],
		"projectiles":arena.projectiles.map(func(p: Dictionary) -> Array: return [str(p.owner), snappedf(p.position.x, 0.01), snappedf(p.position.y, 0.01), snappedf(p.velocity.x, 0.01), snappedf(p.velocity.y, 0.01), snappedf(float(p.life), 0.01)]),
		"telemetry":[int(arena.match_telemetry.blue_projectile_starts), int(arena.match_telemetry.blue_projectile_hits), int(arena.match_telemetry.red_projectile_starts), int(arena.match_telemetry.red_projectile_hits), int(arena.match_telemetry.blue_support_actions), int(arena.match_telemetry.red_support_actions)]
	}


func _combatant_snapshot(combatant: Dictionary, arena) -> Dictionary:
	return {"id":str(combatant.id), "team":str(combatant.team), "position":[snappedf(combatant.node.position.x, 0.01), snappedf(combatant.node.position.y, 0.01)], "hp":snappedf(arena._combatant_hp(combatant), 0.01), "support_cd":snappedf(float(combatant.get("support_cooldown", 0.0)), 0.01), "attack_cd":snappedf(float(combatant.get("attack_cooldown", 0.0)), 0.01), "windup":snappedf(float(combatant.get("attack_windup", 0.0)), 0.01), "hitstun":snappedf(float(combatant.get("hitstun", 0.0)), 0.01), "statuses":arena._status_signature(arena._status_timers_for_combatant(combatant))}


func _target_snapshot(source: Dictionary, target: Dictionary, arena) -> Dictionary:
	return {"source":str(source.id), "source_team":str(source.team), "target":str(target.id) if not target.is_empty() else "", "target_team":str(target.team) if not target.is_empty() else "", "distance":snappedf(arena._combatant_position(source).distance_to(arena._combatant_position(target)), 0.01) if not target.is_empty() else -1.0}
