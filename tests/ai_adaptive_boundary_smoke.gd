extends SceneTree

const ArenaScene = preload("res://scenes/arena.tscn")
const CombatAgentScript = preload("res://scripts/combat_agent.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var adaptive: RefCounted = CombatAgentScript.new("adaptive", 2056)
	var retreat_decision: Dictionary = adaptive.decide({
		"direction":Vector2(-1.0, 0.0), "distance":130.0, "in_attack_range":true,
		"attack_ready":true, "opponent_attacking":true, "opponent_recovering":false,
		"retreat_blocked":false, "tick":30
	})
	assert(retreat_decision.move == Vector2.RIGHT and not retreat_decision.attack, "adaptive style should keep retreating while there is room")
	var boundary_decision: Dictionary = adaptive.decide({
		"direction":Vector2(-1.0, 0.0), "distance":130.0, "in_attack_range":true,
		"attack_ready":true, "opponent_attacking":true, "opponent_recovering":false,
		"retreat_blocked":true, "tick":30
	})
	assert(boundary_decision.move == Vector2.ZERO and boundary_decision.attack, "adaptive style should hold position and counter at a blocked retreat boundary")

	var arena = ArenaScene.instantiate()
	arena.name = "AdaptiveBoundaryRepro"
	arena.telemetry_enabled = false
	arena.combat_benchmark_fast_mode = true
	arena.class_capacity_normalization_enabled = false
	arena.unified_capacity_normalization_enabled = true
	arena.ai_decision_trace_enabled = true
	arena.set_process(false)
	arena.set_physics_process(false)
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena._prepare_unified_capacity_roster(3, 0, "illusionist", "assassin", "fire", "light", {}, {}, {}, {}, "gale_thread", 11, 11)
	arena._set_ai_only_mode(3, 0, "adaptive", "defensive", 2056, 1)
	for _tick in 7200:
		if arena.ended:
			break
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.ZERO, "run":false, "guard":false})
	assert(arena.ended and arena.rival_hp <= 0.0 and arena.player_hp > 0.0, "seed-2056 boundary matchup should resolve with adaptive Amber Beetle winning")
	assert(arena.match_telemetry.blue_hits > 0 and arena.match_telemetry.red_hits > 0, "both animals should land hits; no-hit or one-sided stall is a regression")
	var terminal_tick: int = arena.simulation_tick
	var blue_hits := int(arena.match_telemetry.blue_hits)
	var red_hits := int(arena.match_telemetry.red_hits)
	var final_hash: String = arena._simulation_state_hash()
	arena.queue_free()
	await process_frame

	var matrix_arena = ArenaScene.instantiate()
	matrix_arena.name = "AdaptivePartialBoundaryRepro"
	matrix_arena.telemetry_enabled = false
	matrix_arena.combat_benchmark_fast_mode = true
	matrix_arena.class_capacity_normalization_enabled = false
	matrix_arena.unified_capacity_normalization_enabled = true
	matrix_arena.set_process(false)
	matrix_arena.set_physics_process(false)
	root.add_child(matrix_arena)
	await process_frame
	matrix_arena.set_process(false)
	matrix_arena.set_physics_process(false)
	matrix_arena.ambience_player.stop()
	matrix_arena.impact_player.stop()
	matrix_arena._prepare_unified_capacity_roster(0, 3, "controller", "elementalist", "spirit", "ice", {}, {}, {}, {}, "ember_seed", 11, 11)
	matrix_arena._set_ai_only_mode(0, 3, "adaptive", "combo_specialist", 2056, 1)
	for _tick in 7200:
		if matrix_arena.ended:
			break
		matrix_arena._simulate_tick(matrix_arena.COMBAT_TICK_DELTA, {"move":Vector2.ZERO, "run":false, "guard":false})
	assert(matrix_arena.ended, "seed-2056 adaptive/controller vs combo-specialist/elementalist matchup should resolve from a partial boundary retreat")
	assert(matrix_arena.match_telemetry.blue_hits > 0 and matrix_arena.match_telemetry.red_hits > 0, "both creatures should land hits in the partial-boundary matchup")
	var matrix_tick: int = matrix_arena.simulation_tick
	var matrix_blue_hits := int(matrix_arena.match_telemetry.blue_hits)
	var matrix_red_hits := int(matrix_arena.match_telemetry.red_hits)
	var matrix_hash: String = matrix_arena._simulation_state_hash()
	matrix_arena.queue_free()
	await process_frame
	print("ai_adaptive_boundary_smoke: PASS (full-space case tick %d hits=%d/%d hash=%s; partial-boundary matrix case tick %d hits=%d/%d hash=%s)" % [terminal_tick, blue_hits, red_hits, final_hash, matrix_tick, matrix_blue_hits, matrix_red_hits, matrix_hash])
	quit(0)
