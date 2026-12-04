extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://competitive_borrowed_loadout_smoke_profile.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	var fixture := FileAccess.open(profile_path, FileAccess.WRITE)
	fixture.store_string(JSON.stringify({"schema_version":1, "creatures":{"amber_beetle":{"level":25, "xp_current":0, "xp_total":0, "matches":0, "wins":0}}}))
	fixture.close()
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
	assert(arena.competitive_equipment_option.item_count == 7, "draft should expose no equipment plus every validated borrowed charm")
	_select_metadata(arena.competitive_species_option, selected_id)
	_select_metadata(arena.competitive_class_option, "healer")
	_select_metadata(arena.competitive_element_option, "water")
	_select_metadata(arena.competitive_class_fusion_option, "guardian__warrior")
	_select_metadata(arena.competitive_element_fusion_option, "fire__water")
	_select_metadata(arena.competitive_equipment_option, "quartz_heart")
	arena.competitive_start_button.pressed.emit()
	assert(arena.competitive_trial_active and not arena.ai_only_mode, "draft should start a human-controlled competitive match against AI")
	assert(arena.player_species_index == 3 and str(arena._current_fighter().class_id) == "guardian" and str(arena._current_fighter().element_id) == "fire", "selected creature and borrowed powers should reach the player's loadout")
	assert(str(arena.arena_roster[int(arena.rival_team[0].fighter_index)].class_id) == "guardian" and str(arena.arena_roster[int(arena.rival_team[0].fighter_index)].element_id) == "fire", "opponent should receive the same borrowed class and element configuration")
	assert(arena.class_fused and arena.element_fused and arena.rival_class_fused and arena.rival_element_fused, "both fighters should use the selected class and element fusions")
	assert(arena._current_class_fusion().id == "guardian__warrior" and arena._current_element_fusion().id == "fire__water", "selected fusions should reach the player effective loadout")
	assert(arena._current_fighter()._competitive_loadout_sources.equipment_id == "quartz_heart", "borrowed equipment should enter the player's normalized source profile")
	assert(arena._current_fighter()._competitive_loadout_sources.progression_level == 25 and arena._current_fighter()._competitive_loadout_sources.progression_stratum == "trail", "selected creature's real profile level should map into a deterministic mirrored progression stratum")
	var player_sources: Dictionary = arena._current_fighter()._competitive_loadout_sources
	var rival_sources: Dictionary = arena.arena_roster[int(arena.rival_team[0].fighter_index)]._competitive_loadout_sources
	assert(player_sources.equipment_id == rival_sources.equipment_id and player_sources.progression_level == rival_sources.progression_level and player_sources.progression_stratum == rival_sources.progression_stratum, "equipment and progression strata should match on both sides")
	assert(player_sources.equipment_modifiers == rival_sources.equipment_modifiers and player_sources.progression_modifiers == rival_sources.progression_modifiers, "mirrored competitive source modifiers should match exactly")
	assert(absf(float(arena._current_fighter()._competitive_loadout_sources.equipment_modifiers.life) - 0.25) < 0.000001, "borrowed equipment modifiers should be present in the audited input")
	var neutral_projection: Dictionary = arena._normalize_unified_loadout(arena._base_arena_roster[3], arena.class_fusion_catalog["guardian__warrior"], arena.element_fusion_catalog["fire__water"], "", 1)
	var equipped_projection: Dictionary = arena._normalize_unified_loadout(arena._base_arena_roster[3], arena.class_fusion_catalog["guardian__warrior"], arena.element_fusion_catalog["fire__water"], "quartz_heart", 25)
	var source_effect_observed := false
	for dimension in arena.combat_tuning.unified_competitive_capacity.dimensions:
		if not is_equal_approx(float(neutral_projection._competitive_capacity_ratings[str(dimension)]), float(equipped_projection._competitive_capacity_ratings[str(dimension)])):
			source_effect_observed = true
	assert(source_effect_observed, "equipment/progression source modifiers should change the projected allocation while retaining the fixed budget")
	for level_case in [{"level":1,"stratum":"sprout"},{"level":10,"stratum":"sprout"},{"level":11,"stratum":"trail"},{"level":30,"stratum":"trail"},{"level":31,"stratum":"adept"},{"level":60,"stratum":"adept"},{"level":61,"stratum":"elder"},{"level":100,"stratum":"elder"}]:
		var stratum: Dictionary = arena._progression_capacity_stratum(int(level_case.level))
		assert(stratum.id == level_case.stratum, "progression boundaries should map to the correct capacity strata")
		var projected: Dictionary = arena._normalize_unified_loadout(arena._base_arena_roster[3], arena.class_fusion_catalog["guardian__warrior"], arena.element_fusion_catalog["fire__water"], "quartz_heart", int(level_case.level))
		var projected_total := 0.0
		for rating in projected._competitive_capacity_ratings.values():
			assert(float(rating) >= 1.0 and float(rating) <= 5.0, "equipment/progression projection must remain within rating bounds")
			projected_total += float(rating)
		assert(is_equal_approx(projected_total, 45.0), "every progression stratum must conserve the exact unified budget")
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
	print("competitive_borrowed_loadout_smoke: PASS (borrowed equipment, real progression strata, mirrored fused sources, 45-point profiles, human-vs-AI combat and profile isolation)")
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
