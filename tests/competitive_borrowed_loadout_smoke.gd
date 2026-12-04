extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://competitive_borrowed_loadout_smoke_profile.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	arena.telemetry_enabled = false
	arena.set_process(false)
	arena.set_physics_process(false)
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	arena.class_fused = true
	arena.element_fused = true
	var species_before: int = arena.player_species_index
	var team_size_before: int = arena.arena_team_size
	var selected_id := str(arena.arena_roster[3].id)
	var profile_before: Dictionary = arena.profile_store.get_progress(selected_id).duplicate(true)
	arena.ui.get_node("CompetitiveTrialButton").pressed.emit()
	assert(arena.competitive_loadout_popup.visible, "competitive button should open the borrowable loadout draft")
	assert(arena.competitive_species_option.item_count == 4, "starter draft should provide all four available creatures")
	assert(arena.competitive_class_option.item_count == 12 and arena.competitive_element_option.item_count == 12, "starter draft should provide all twelve borrowed classes and elements")
	assert(arena.competitive_class_fusion_option.item_count == 67 and arena.competitive_element_fusion_option.item_count == 67, "draft should expose all sixty-six class and element fusions plus base-only choices")
	_select_metadata(arena.competitive_species_option, selected_id)
	_select_metadata(arena.competitive_class_option, "healer")
	_select_metadata(arena.competitive_element_option, "water")
	_select_metadata(arena.competitive_class_fusion_option, "guardian__warrior")
	_select_metadata(arena.competitive_element_fusion_option, "fire__water")
	arena.competitive_start_button.pressed.emit()
	assert(arena.competitive_trial_active and not arena.ai_only_mode, "draft should start a human-controlled competitive match against AI")
	assert(arena.player_species_index == 3 and str(arena._current_fighter().class_id) == "guardian" and str(arena._current_fighter().element_id) == "fire", "selected creature and borrowed powers should reach the player's loadout")
	assert(str(arena.arena_roster[int(arena.rival_team[0].fighter_index)].class_id) == "guardian" and str(arena.arena_roster[int(arena.rival_team[0].fighter_index)].element_id) == "fire", "opponent should receive the same borrowed class and element configuration")
	assert(arena.class_fused and arena.element_fused and arena.rival_class_fused and arena.rival_element_fused, "both fighters should use the selected class and element fusions")
	assert(arena._current_class_fusion().id == "guardian__warrior" and arena._current_element_fusion().id == "fire__water", "selected fusions should reach the player effective loadout")
	assert(arena.ai_red_agent != null and arena.ai_blue_agent == null, "the opponent should run the real red-side combat agent while player controls remain human")
	var rules: Dictionary = arena.combat_tuning.unified_competitive_capacity
	for fighter_index in [arena.player_species_index, int(arena.rival_team[0].fighter_index)]:
		var fighter: Dictionary = arena.arena_roster[fighter_index]
		var ratings: Dictionary = fighter._competitive_capacity_ratings
		var total := 0.0
		assert(ratings.size() == 15, "both client loadouts should be projected through all fifteen dimensions")
		for dimension in rules.dimensions:
			var rating := float(ratings[str(dimension)])
			assert(rating >= 1.0 and rating <= 5.0, "borrowed competitive ratings must respect the configured bounds")
			total += rating
		assert(is_equal_approx(total, 45.0), "each borrowed client loadout must receive the exact 45-point budget")
	assert(is_equal_approx(arena.player_hp, float(arena._current_fighter().max_hp)) and is_equal_approx(arena.rival_hp, float(arena.arena_roster[int(arena.rival_team[0].fighter_index)].max_hp)), "both sides should start with normalized maximum health")
	assert(is_equal_approx(arena.player_energy, float(arena._current_fighter().max_energy)) and is_equal_approx(arena.rival_energy, float(arena.arena_roster[int(arena.rival_team[0].fighter_index)].max_energy)), "both sides should start with normalized energy reserves")
	assert(arena._simulation_state_hash() == arena._simulation_state_hash(), "competitive rules and both borrowed profiles should hash deterministically")
	var player_profile: Dictionary = arena._current_fighter().duplicate(true)
	arena.player.position = Vector2(300.0, 270.0)
	arena.rival.position = Vector2(365.0, 270.0)
	arena._queue_combat_command({"action":"light", "vertical":0})
	for _tick in 120:
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.ZERO, "run":false, "guard":false})
	assert(int(arena.match_telemetry.blue_attack_starts) > 0 and int(arena.match_telemetry.red_attack_starts) > 0, "player and AI should execute real combat actions in the normalized trial")
	assert(arena._current_fighter() == player_profile, "the draft must keep the selected player combat profile active through combat")
	assert(arena.profile_store.get_progress(selected_id) == profile_before, "the competitive trial must not grant XP, wins or profile progression")
	arena._finish_match(true)
	assert(arena.profile_store.get_progress(selected_id) == profile_before, "finishing the trial must leave progression untouched")
	assert(arena.ui.get_node("CompetitiveTrialButton").text == "EXIT TRIAL" and not arena.ui.get_node("CompetitiveTrialButton").disabled, "trial exit should be available after a result")
	arena.ui.get_node("CompetitiveTrialButton").pressed.emit()
	assert(not arena.competitive_trial_active and not arena.unified_capacity_normalization_enabled, "exiting should restore ordinary arena mode")
	assert(arena.player_species_index == species_before and arena.arena_team_size == team_size_before, "exit should restore the previous creature selection and team size")
	assert(arena.class_fused and arena.element_fused, "exit should restore the player's prior fusion selection")
	assert(arena.arena_roster[arena.player_species_index] == arena._base_arena_roster[arena.player_species_index], "exit should restore the canonical unnormalized roster profile")
	assert(arena.profile_store.get_progress(selected_id) == profile_before, "entering and leaving a trial must not mutate player progression")
	print("competitive_borrowed_loadout_smoke: PASS (draft choices, mirrored borrowed base/fused powers, 45-point profiles, human-vs-AI combat and progression isolation)")
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.boss_audio_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	quit(0)


func _select_metadata(option: OptionButton, desired: String) -> void:
	for index in option.item_count:
		if str(option.get_item_metadata(index)) == desired:
			option.select(index)
			return
	assert(false, "competitive draft metadata is missing the requested option: %s" % desired)
