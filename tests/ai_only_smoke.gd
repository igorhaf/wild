extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var first_run: Dictionary = await _run_ai_match("ai_only_first")
	var second_run: Dictionary = await _run_ai_match("ai_only_second")
	assert(first_run.log.size() == second_run.log.size() and first_run.log == second_run.log, "same AI matchup should produce identical fixed-tick command logs")
	assert(first_run.final_hash == second_run.final_hash and first_run.ended, "AI-only match should end reproducibly")
	assert(first_run.result_text.contains("AI WINS") and first_run.result_text.contains("no profile rewards"), "AI-only result should be explicit and award no progression")
	assert(first_run.progress_before == first_run.progress_after, "AI-only play must not change player match or XP progression")
	print("ai_only_smoke: PASS (two roster-driven AIs, match result, no player input/rewards and deterministic replay)")
	quit(0)


func _run_ai_match(suffix: String) -> Dictionary:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://%s_profile.json" % suffix
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	arena.set_process(false)
	arena.set_physics_process(false)
	root.add_child(arena)
	arena.set_process(false)
	arena.set_physics_process(false)
	await process_frame
	arena._set_ai_only_mode()
	arena.simulation_tick = 0
	arena.command_log.clear()
	var progress_before: Dictionary = arena.profile_store.get_progress(str(arena.arena_roster[arena.player_species_index].id)).duplicate(true)
	var attack_input := InputEventKey.new()
	attack_input.keycode = KEY_SPACE
	attack_input.physical_keycode = KEY_SPACE
	attack_input.pressed = true
	arena._unhandled_input(attack_input)
	assert(arena.combat_commands.is_empty(), "human combat input must be ignored in AI-only mode")
	for _tick in 3600:
		if arena.ended:
			break
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.ZERO, "run":false, "guard":false})
	var result := {
		"log":arena.command_log.duplicate(true),
		"final_hash":arena._simulation_state_hash(),
		"ended":arena.ended,
		"result_text":arena.message_label.text,
		"progress_before":progress_before,
		"progress_after":arena.profile_store.get_progress(str(arena.arena_roster[arena.player_species_index].id)).duplicate(true)
	}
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
	return result
