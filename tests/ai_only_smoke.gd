extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	const CombatAgentScript = preload("res://scripts/combat_agent.gd")
	await _test_ai_target_facing()
	await _test_mirrored_wind_push()
	await _test_mirrored_special_range_boundary()
	await _test_mirrored_special_phase_order()
	var first_run: Dictionary = await _run_ai_match("ai_only_first")
	var second_run: Dictionary = await _run_ai_match("ai_only_second")
	var fast_run: Dictionary = await _run_ai_match("ai_only_fast", 0, 1, "aggressive", "aggressive", true)
	var mirrored_run: Dictionary = await _run_ai_match("ai_only_mirrored", 1, 0)
	var style_run: Dictionary = await _run_ai_match("ai_only_styles_first", 0, 1, "beginner", "opportunistic")
	var style_replay: Dictionary = await _run_ai_match("ai_only_styles_second", 0, 1, "beginner", "opportunistic")
	var defensive_run: Dictionary = await _run_ai_match("ai_only_defensive", 0, 1, "defensive", "aggressive")
	var random_run: Dictionary = await _run_ai_match("ai_only_random_first", 0, 1, "random_controlled", "aggressive")
	var random_replay: Dictionary = await _run_ai_match("ai_only_random_second", 0, 1, "random_controlled", "aggressive")
	var combo_red_run: Dictionary = await _run_ai_match("ai_only_combo_red", 0, 1, "aggressive", "combo_specialist")
	var long_range_run: Dictionary = await _run_ai_match("ai_only_long_range", 0, 1, "long_range", "aggressive")
	var long_range_replay: Dictionary = await _run_ai_match("ai_only_long_range_replay", 0, 1, "long_range", "aggressive")
	var long_range_fast: Dictionary = await _run_ai_match("ai_only_long_range_fast", 0, 1, "long_range", "aggressive", true)
	var long_range_red_run: Dictionary = await _run_ai_match("ai_only_long_range_red", 0, 1, "aggressive", "long_range")
	var fused_run: Dictionary = await _run_ai_match("ai_only_fused", 0, 1, "aggressive", "aggressive", false, "guardian__warrior", "earth__fire")
	var fused_replay: Dictionary = await _run_ai_match("ai_only_fused_replay", 0, 1, "aggressive", "aggressive", false, "guardian__warrior", "earth__fire")
	var style_runs: Dictionary = {}
	for style_id in CombatAgentScript.SUPPORTED_STYLES:
		style_runs[style_id] = await _run_ai_match("ai_style_%s" % style_id, 0, 1, style_id, "aggressive")
	assert(first_run.log.size() == second_run.log.size() and first_run.log == second_run.log, "same AI matchup should produce identical fixed-tick command logs")
	assert(first_run.final_hash == second_run.final_hash and first_run.ended, "AI-only match should end reproducibly")
	assert(first_run.telemetry == second_run.telemetry, "same AI-only replay should produce identical match telemetry")
	assert(fast_run.telemetry == first_run.telemetry and fast_run.final_hash == first_run.final_hash, "benchmark fast mode must preserve the full combat result and final simulation hash")
	assert(first_run.telemetry.winner != mirrored_run.telemetry.winner, "swapping the same matchup's sides should mirror the winner")
	assert(_winner_creature(first_run.telemetry) == _winner_creature(mirrored_run.telemetry), "swapping sides should preserve the winning creature in this deterministic matchup")
	assert(int(first_run.telemetry.metrics.blue_attack_starts) > 0 and int(first_run.telemetry.metrics.red_attack_starts) > 0, "telemetry should count both sides' attack attempts")
	assert(float(first_run.telemetry.metrics.blue_damage) > 0.0 and float(first_run.telemetry.metrics.red_damage) > 0.0, "telemetry should measure damage dealt by both sides")
	assert(int(first_run.telemetry.metrics.blue_special_starts) > 0 and int(first_run.telemetry.metrics.red_special_starts) > 0, "both AI-only sides should use specials under the same cooldown and range policy")
	assert(int(first_run.telemetry.metrics.blue_special_hits) > 0, "blue AI special should resolve against the opposing creature")
	assert(int(first_run.telemetry.metrics.red_special_hits) + int(first_run.telemetry.metrics.red_special_interruptions) > 0, "red AI special should resolve or record a real interrupt")
	assert(first_run.result_text.contains("AI WINS") and first_run.result_text.contains("no profile rewards"), "AI-only result should be explicit and award no progression")
	assert(first_run.progress_before == first_run.progress_after, "AI-only play must not change player match or XP progression")
	assert(style_run.log == style_replay.log and style_run.final_hash == style_replay.final_hash, "mixed agent styles should replay deterministically")
	assert(style_run.telemetry.blue_ai_style == "beginner" and style_run.telemetry.red_ai_style == "opportunistic", "match telemetry should retain both agent styles")
	assert(style_run.log != first_run.log, "different agent styles should produce different decisions in the real arena")
	assert(style_run.ended and defensive_run.ended and random_run.ended and random_replay.ended, "all implemented AI styles should complete this actual matchup")
	assert(random_run.log == random_replay.log and random_run.final_hash == random_replay.final_hash, "controlled-random style should be reproducible from the same seed")
	assert(random_run.log != first_run.log and defensive_run.log != first_run.log, "defensive and controlled-random styles should differ from aggressive play")
	for style_id in CombatAgentScript.SUPPORTED_STYLES:
		var style_record: Dictionary = style_runs[style_id]
		assert(style_record.ended, "style %s should resolve the real AI-only matchup within its tick guard" % style_id)
		assert(style_record.telemetry.blue_ai_style == style_id, "style %s should be retained in match telemetry" % style_id)
	assert(int(style_runs.combo_specialist.max_combo) >= 1, "combo specialist should use a connected in-window chain in the real arena")
	assert(int(combo_red_run.max_rival_combo) >= 1, "red-side combo specialist should use a connected in-window chain symmetrically")
	assert(long_range_run.log == long_range_replay.log and long_range_run.final_hash == long_range_replay.final_hash, "long-range projectile decisions should replay deterministically")
	assert(long_range_fast.telemetry == long_range_run.telemetry and long_range_fast.final_hash == long_range_run.final_hash, "fast benchmark mode should preserve projectile simulation and collision results")
	assert(int(long_range_run.telemetry.metrics.blue_projectile_starts) > 0 and int(long_range_run.telemetry.metrics.blue_projectile_hits) > 0, "long-range style should launch a real projectile that collides and deals damage")
	assert(int(long_range_red_run.telemetry.metrics.red_projectile_starts) > 0 and int(long_range_red_run.telemetry.metrics.red_projectile_hits) > 0, "red long-range style should launch a real projectile that collides and deals damage")
	assert(fused_run.ended and fused_run.final_hash == fused_replay.final_hash and fused_run.telemetry == fused_replay.telemetry, "both sides should replay fused class and element loadouts deterministically")
	assert(fused_run.telemetry.blue_class_fusion_id == "guardian__warrior" and fused_run.telemetry.red_class_fusion_id == "guardian__warrior", "fused class identity should be recorded for both AI sides")
	assert(fused_run.telemetry.blue_element_fusion_id == "earth__fire" and fused_run.telemetry.red_element_fusion_id == "earth__fire", "fused element identity should be recorded for both AI sides")
	print("ai_only_smoke: PASS (deterministic telemetry=%s; mirrored=%s; mixed styles=%s; no profile rewards)" % [JSON.stringify(first_run.telemetry), JSON.stringify(mirrored_run.telemetry), JSON.stringify(style_run.telemetry)])
	quit(0)


func _test_ai_target_facing() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	arena.profile_path = "user://ai_only_facing_profile.json"
	arena.telemetry_path = "user://ai_only_facing_telemetry.jsonl"
	arena.set_process(false)
	arena.set_physics_process(false)
	root.add_child(arena)
	arena.set_process(false)
	arena.set_physics_process(false)
	await process_frame
	arena._set_ai_only_mode(0, 1)
	arena.player.position = Vector2(410.0, 270.0)
	arena.rival.position = Vector2(300.0, 270.0)
	arena.ai_only_player_snapshot_position = arena.player.position
	arena.ai_only_rival_snapshot_position = arena.rival.position
	arena.player_facing = 1.0
	arena._capture_ai_only_input()
	assert(arena.player_facing == -1.0, "blue AI must face its current target after actors cross")
	arena.player.position = Vector2(300.0, 270.0)
	arena.rival.position = Vector2(410.0, 270.0)
	arena.ai_only_player_snapshot_position = arena.player.position
	arena.ai_only_rival_snapshot_position = arena.rival.position
	arena.player_facing = -1.0
	arena._capture_ai_only_input()
	assert(arena.player_facing == 1.0, "blue AI must face right again when the target crosses back")
	var profile_path := str(arena.profile_path)
	var telemetry_path := str(arena.telemetry_path)
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	for path in [profile_path, profile_path + ".tmp", telemetry_path]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(str(path)))


func _test_mirrored_wind_push() -> void:
	var forward = await _make_ai_push_arena("ai_wind_push_forward", 0, 3)
	forward.player.position = Vector2(240.0, 270.0)
	forward.rival.position = Vector2(400.0, 270.0)
	forward._apply_rival_element_status("push")
	var forward_ember_canonical_x: float = forward.player.position.x - 320.0
	assert(is_equal_approx(forward.player.position.x, 210.0), "red Amber wind push must move Ember away from its source")
	await _free_ai_push_arena(forward)
	var reverse = await _make_ai_push_arena("ai_wind_push_reverse", 3, 0)
	reverse.player.position = Vector2(240.0, 270.0)
	reverse.rival.position = Vector2(400.0, 270.0)
	reverse.player_facing = 1.0
	var ember: Dictionary = reverse._combatant_for_node(reverse.rival)
	reverse._apply_element_status_to_combatant(ember, "push")
	var reverse_ember_canonical_x: float = -(reverse.rival.position.x - 320.0)
	assert(is_equal_approx(reverse.rival.position.x, 430.0), "blue Amber wind push must move Ember away from its source")
	assert(is_equal_approx(forward_ember_canonical_x, reverse_ember_canonical_x), "Amber wind push must produce the same per-creature displacement on either side")
	await _free_ai_push_arena(reverse)


func _test_mirrored_special_range_boundary() -> void:
	var blue_amber = await _make_ai_push_arena("ai_special_boundary_blue", 3, 0)
	var blue_range: float = blue_amber._special_range()
	blue_amber.player.position = Vector2(200.0, 270.0)
	blue_amber.rival.position = Vector2(200.0 + blue_range, 270.0)
	blue_amber.player_special_pending = true
	blue_amber._resolve_player_special_impact()
	assert(int(blue_amber.match_telemetry.blue_special_hits) == 1, "blue special must hit exactly at its inclusive range boundary")
	await _free_ai_push_arena(blue_amber)
	var red_amber = await _make_ai_push_arena("ai_special_boundary_red", 0, 3)
	var amber: Dictionary = red_amber.arena_roster[int(red_amber.rival_team[0].fighter_index)]
	var red_range: float = red_amber._rival_special_range(amber)
	red_amber.player.position = Vector2(200.0, 270.0)
	red_amber.rival.position = Vector2(200.0 + red_range, 270.0)
	red_amber.rival_special_pending = true
	red_amber._resolve_rival_special_impact()
	assert(int(red_amber.match_telemetry.red_special_hits) == 1, "red special must hit at its inclusive range boundary")
	await _free_ai_push_arena(red_amber)


func _test_mirrored_special_phase_order() -> void:
	await _assert_simultaneous_special_impacts("ai_special_order_amber_blue", 3, 0)
	await _assert_simultaneous_special_impacts("ai_special_order_amber_red", 0, 3)


func _assert_simultaneous_special_impacts(suffix: String, blue_index: int, red_index: int) -> void:
	var arena = await _make_ai_push_arena(suffix, blue_index, red_index)
	arena.ai_special_phase_trace_enabled = true
	arena.player.position = Vector2(240.0, 270.0)
	arena.rival.position = Vector2(340.0, 270.0)
	arena.player_status_timers.clear()
	arena.rival_status_timers.clear()
	arena.player_special_pending = true
	arena.player_special_elapsed = 0.233
	arena.player_special_windup = 0.24
	arena.player_special_duration = 0.76
	arena.rival_special_pending = true
	arena.rival_special_elapsed = 0.233
	arena.rival_special_duration = 0.76
	arena._tick_ai_only_specials(1.0 / 60.0)
	assert(arena.ai_special_phase_trace.size() == 4, "paired specials must record both windups before their impacts")
	assert(str(arena.ai_special_phase_trace[0].phase) == "before_impact" and str(arena.ai_special_phase_trace[1].phase) == "before_impact", "both paired specials must reach impact before either resolves: %s" % JSON.stringify(arena.ai_special_phase_trace))
	assert(str(arena.ai_special_phase_trace[2].phase) == "after_impact" and str(arena.ai_special_phase_trace[3].phase) == "after_impact", "both paired impacts must resolve after both windups")
	assert(int(arena.match_telemetry.blue_special_hits) == 1 and int(arena.match_telemetry.red_special_hits) == 1, "simultaneous paired specials must both connect in either team orientation")
	assert(int(arena.match_telemetry.blue_special_interruptions) == 0 and int(arena.match_telemetry.red_special_interruptions) == 0, "same-tick impacts must not interrupt each other")
	await _free_ai_push_arena(arena)


func _make_ai_push_arena(suffix: String, blue_index: int, red_index: int):
	var arena = load("res://scenes/arena.tscn").instantiate()
	arena.profile_path = "user://%s_profile.json" % suffix
	arena.telemetry_path = "user://%s_telemetry.jsonl" % suffix
	arena.combat_benchmark_fast_mode = true
	arena.set_process(false)
	arena.set_physics_process(false)
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	arena._set_ai_only_mode(blue_index, red_index)
	return arena


func _free_ai_push_arena(arena) -> void:
	var paths := [str(arena.profile_path),str(arena.profile_path)+".tmp",str(arena.telemetry_path)]
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	for path in paths:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _run_ai_match(suffix: String, blue_fighter_index: int = 0, red_fighter_index: int = 1, blue_style: String = "aggressive", red_style: String = "aggressive", fast_mode: bool = false, class_fusion_id: String = "", element_fusion_id: String = "") -> Dictionary:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://%s_profile.json" % suffix
	var telemetry_path := "user://%s_telemetry.jsonl" % suffix
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(telemetry_path))
	arena.profile_path = profile_path
	arena.telemetry_path = telemetry_path
	arena.combat_benchmark_fast_mode = fast_mode
	arena.set_process(false)
	arena.set_physics_process(false)
	root.add_child(arena)
	arena.set_process(false)
	arena.set_physics_process(false)
	await process_frame
	arena._set_ai_only_mode(blue_fighter_index, red_fighter_index, blue_style, red_style, 1234)
	if not class_fusion_id.is_empty():
		var class_fusion: Dictionary = arena.class_fusion_catalog[class_fusion_id]
		for fighter_index in [blue_fighter_index, red_fighter_index]:
			var fighter: Dictionary = arena.arena_roster[fighter_index]
			fighter.class_id = str(class_fusion.components[0])
			fighter.class_partner_id = str(class_fusion.components[1])
			arena.arena_roster[fighter_index] = fighter
		arena.class_fused = true
		arena.rival_class_fused = true
	if not element_fusion_id.is_empty():
		var element_fusion: Dictionary = arena.element_fusion_catalog[element_fusion_id]
		for fighter_index in [blue_fighter_index, red_fighter_index]:
			var fighter: Dictionary = arena.arena_roster[fighter_index]
			fighter.element_id = str(element_fusion.components[0])
			fighter.element_partner_id = str(element_fusion.components[1])
			arena.arena_roster[fighter_index] = fighter
		arena.element_fused = true
		arena.rival_element_fused = true
	arena.simulation_tick = 0
	arena.command_log.clear()
	var progress_before: Dictionary = arena.profile_store.get_progress(str(arena.arena_roster[arena.player_species_index].id)).duplicate(true)
	var attack_input := InputEventKey.new()
	attack_input.keycode = KEY_SPACE
	attack_input.physical_keycode = KEY_SPACE
	attack_input.pressed = true
	arena._unhandled_input(attack_input)
	assert(arena.combat_commands.is_empty(), "human combat input must be ignored in AI-only mode")
	var max_combo := 0
	var max_rival_combo := 0
	for _tick in 3600:
		if arena.ended:
			break
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.ZERO, "run":false, "guard":false})
		max_combo = maxi(max_combo, arena.player_combo_step)
		max_rival_combo = maxi(max_rival_combo, arena.rival_combo_step)
	var result := {
		"log":arena.command_log.duplicate(true),
		"final_hash":arena._simulation_state_hash(),
		"ended":arena.ended,
		"max_combo":max_combo,
		"max_rival_combo":max_rival_combo,
		"result_text":arena.message_label.text,
		"progress_before":progress_before,
		"progress_after":arena.profile_store.get_progress(str(arena.arena_roster[arena.player_species_index].id)).duplicate(true),
		"telemetry":_read_telemetry(telemetry_path)
	}
	assert(result.telemetry != null, "completed match should append one local telemetry record")
	assert(int(result.telemetry.schema_version) == 1 and str(result.telemetry.simulation) == "fixed_60_hz", "telemetry should carry a versioned simulation contract")
	assert(arena.ai_only_mode and arena.ui.get_node("ArenaModeButton").text == "AI ONLY", "mode cycle should expose AI ONLY")
	assert(arena.player_team[0].fighter_index != arena.rival_team[0].fighter_index, "AI-only teams should use separate roster creatures")
	arena.ui.get_node("ArenaModeButton").pressed.emit()
	assert(not arena.ai_only_mode and arena.ui.get_node("ArenaModeButton").text == "MODE 1v1", "mode cycle should return to the player duel")
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(telemetry_path))
	return result


func _read_telemetry(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	var record: Variant = JSON.parse_string(file.get_line())
	file.close()
	return record


func _winner_creature(record: Dictionary) -> String:
	return str(record.blue_creature if str(record.winner) == "blue" else record.red_creature)
