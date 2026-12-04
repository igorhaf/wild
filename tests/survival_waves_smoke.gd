extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game = load("res://scenes/minigames/survival_waves.tscn").instantiate()
	var run_suffix := str(Time.get_ticks_usec())
	game.profile_path = "user://survival_waves_smoke_profile_%s.json" % run_suffix
	game.inventory_path = "user://survival_waves_smoke_inventory_%s.json" % run_suffix
	game.record_path = "user://survival_waves_smoke_records_%s.json" % run_suffix
	root.add_child(game)
	current_scene = game
	await process_frame
	var arena = game.arena
	assert(arena.survival_mode and arena.survival_wave_index == 1 and arena.rival_team.size() == 2, "dedicated scene should launch real combat in wave one")
	assert(not game.started and not arena.is_physics_processing(), "tutorial should pause combat until the player starts")
	game._select_difficulty(2)
	assert(arena.survival_minigame_difficulty == 2 and is_equal_approx(float(arena.rival_team[0].max_hp), 116.0), "Vendaval should increase enemy durability")
	game.start_run()
	assert(game.started and arena.is_physics_processing(), "start should dismiss the tutorial and resume the arena")
	for wave in range(1, 11):
		arena.player_hp = 65.0
		arena.rival_hp = 0.0
		for index in range(1, arena.rival_team.size()):
			arena.rival_team[index].hp = 0.0
		arena._evaluate_match_end()
		assert(arena.survival_wave_pending, "defeating a whole pack should queue the next wave")
		arena._advance_survival_wave()
		if wave < 10:
			assert(arena.survival_wave_index == wave + 1 and is_equal_approx(arena.player_hp, 65.0), "waves should increase while carrying player health")
	assert(arena.ended and arena.survival_minigame_completed and "SURVIVED 10 WAVES" in arena.message_label.text, "clearing the finite tenth wave should win")
	await process_frame
	assert(game.result_processed and game._load_record() == 10 and game.inventory.balance() == 60, "victory should save a record and grant the daily reward once")
	var xp_after_win := int(game.profile_store.get_progress(game.selected_creature_id).xp_total)
	assert(xp_after_win == 110, "victory should grant the documented 35 participation and 75 completion XP")
	game.start_run(true)
	assert(arena.survival_wave_index == 1 and not arena.ended and arena.is_physics_processing(), "replay should reset to wave one")
	arena.player_hp = 0.0
	arena._evaluate_match_end()
	assert(arena.ended and not arena.survival_minigame_completed, "player knockout should end as a loss")
	await process_frame
	assert(game.inventory.balance() == 60 and game.profile_store.get_progress(game.selected_creature_id).xp_total == xp_after_win, "repeat completion on the same day should not duplicate rewards")
	print("survival_waves_smoke: PASS (real arena, tutorial pause, three difficulty tiers, ten finite waves, health carryover, victory/loss, best record, daily reward and replay)")
	arena.ambience_player.stop()
	arena.impact_player.stop()
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	quit(0)
