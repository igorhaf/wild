extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var audio_settings: Node = root.get_node("AudioSettings")
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://tournament_flow_smoke_profile.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	arena.set_process(false)
	arena.set_physics_process(false)
	root.add_child(arena)
	arena.set_process(false)
	arena.set_physics_process(false)
	await process_frame
	arena.player_species_index = 0
	arena.player_team[0].fighter_index = 0
	var human_id := str(arena.arena_roster[0].id)
	var profile_before: Dictionary = arena.profile_store.get_progress(human_id).duplicate(true)
	arena.ui.get_node("TournamentButton").pressed.emit()
	assert(arena.tournament_active and arena.tournament_current_match_id == "R1-M1", "tournament button should launch the human semifinal in the actual arena")
	assert(audio_settings._current_music_path.ends_with("music_tournament_clash.wav"), "tournament should select its original tournament theme")
	assert(arena.tournament_record.rules_version == "1.1.0" and arena.tournament_record.matches[0].status == "pending", "active match should use the current public rules version")
	assert(arena.tournament_record.matches[0].participant_a == "human_player" or arena.tournament_record.matches[0].participant_b == "human_player", "deterministic seed search should place the human in the opening semifinal")
	assert(not arena.class_fused and not arena.element_fused and not arena.player_is_evolved, "tournament loadout restrictions should be applied before the opening match")
	arena._queue_combat_command({"action":"toggle_class_fusion"})
	arena._queue_combat_command({"action":"toggle_element_fusion"})
	arena._queue_combat_command({"action":"toggle_evolution"})
	arena._consume_combat_commands()
	assert(not arena.class_fused and not arena.element_fused and not arena.player_is_evolved, "tournament loadout restrictions should reject fusion and evolution commands")
	assert(arena.ui.get_node("ArenaModeButton").disabled and arena.ui.get_node("TournamentButton").disabled, "live bracket should lock mode switching while combat runs")
	var first_opponent := str(arena.rival_team[0].id)
	assert(first_opponent != human_id, "opening human semifinal should use an opposing roster creature")
	arena.player.position = Vector2(300.0, 270.0)
	arena.player_facing = 1.0
	arena.rival.position = Vector2(365.0, 270.0)
	arena.rival_hp = 1.0
	arena._player_attack(false, 0)
	for _tick in 90:
		if arena.ended:
			break
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.ZERO, "run":false, "guard":false})
	assert(arena.ended and arena.tournament_record.matches[0].status == "complete", "real arena knockout should be recorded as the human semifinal result")
	assert(arena.profile_store.get_progress(human_id) == profile_before, "tournament match must not change XP, wins or match count")
	assert(arena.ui.get_node("TournamentButton").text == "NEXT MATCH" and not arena.ui.get_node("TournamentButton").disabled, "verified result should enable bracket advancement")
	arena.ui.get_node("TournamentButton").pressed.emit()
	assert(arena.tournament_active and arena.tournament_current_match_id == "R1-M2" and arena.ai_only_mode, "next semifinal should launch as an actual AI-only arena match")
	var ai_ticks := 0
	while not arena.ended and ai_ticks < 6000:
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.ZERO, "run":false, "guard":false})
		ai_ticks += 1
	assert(arena.ended and arena.tournament_record.matches[1].status == "complete", "AI-only semifinal combat should resolve and persist its real knockout")
	arena.ui.get_node("TournamentButton").pressed.emit()
	assert(arena.tournament_current_match_id == "R2-M1" and not arena.ai_only_mode, "human semifinal winner should meet the AI finalist in the real arena")
	assert(arena.tournament_record.matches[2].participant_a == "human_player" or arena.tournament_record.matches[2].participant_b == "human_player", "final must contain the verified opening semifinal winner")
	arena.player.position = Vector2(300.0, 270.0)
	arena.player_facing = 1.0
	arena.rival.position = Vector2(365.0, 270.0)
	arena.rival_hp = 1.0
	arena._player_attack(false, 0)
	for _tick in 90:
		if arena.ended:
			break
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.ZERO, "run":false, "guard":false})
	assert(arena.ended and arena.tournament_record.status == "complete" and arena.tournament_record.champion_id == "human_player", "final arena knockout should produce the real tournament champion")
	assert(arena.tournament_bracket.validate_record(arena.tournament_record).ok, "completed tournament event should pass full rule and bracket verification")
	var saved_file := FileAccess.open(arena.tournament_record_path, FileAccess.READ)
	var parser := JSON.new()
	assert(saved_file != null and parser.parse(saved_file.get_as_text()) == OK and arena.tournament_bracket.validate_record(parser.data).ok, "persisted event record should independently verify after disk reload")
	assert(arena.profile_store.get_progress(human_id) == profile_before, "winning the unranked local tournament must not grant progression rewards")
	arena.ui.get_node("TournamentButton").pressed.emit()
	assert(not arena.tournament_active and arena.ui.get_node("TournamentButton").text == "NEW CUP" and arena.ui.get_node("ArenaModeButton").text == "MODE 1v1", "finished event should restore the duel and allow a new cup")
	assert(audio_settings._current_music_path.ends_with("music_arena_verdant_ring.wav"), "finishing tournament should restore the arena theme")
	var tournament_path := ProjectSettings.globalize_path(arena.tournament_record_path)
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.boss_audio_player.stop()
	arena.queue_free()
	audio_settings.stop_music_track()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(tournament_path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	print("tournament_flow_smoke: PASS (human match, AI-only semifinal, human final, no progression rewards and persisted verified champion)")
	quit(0)
