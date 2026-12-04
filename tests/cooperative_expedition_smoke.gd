extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game = load("res://scenes/minigames/cooperative_expedition.tscn").instantiate()
	var suffix := str(Time.get_ticks_usec())
	game.profile_path = "user://expedition_smoke_profile_%s.json" % suffix
	game.inventory_path = "user://expedition_smoke_inventory_%s.json" % suffix
	game.record_path = "user://expedition_smoke_records_%s.json" % suffix
	root.get_node("GameState").selected_creature_id = "ember_fox"
	root.add_child(game)
	current_scene = game
	await process_frame
	assert(game.player_sprite.texture.resource_path.ends_with("ember_fox.png") and game.partner_sprite.texture.resource_path.ends_with("moss_badger.png"), "expedition should pair the selected creature with an animal companion")
	assert(game.tutorial_panel.visible and game.route_points.size() == 3, "tutorial should explain a route of three cooperative shrines")
	var daily_route: Array = game.route_points.duplicate()
	game._generate_expedition()
	assert(game.route_points == daily_route, "the daily route should reproduce from its seed")
	var hard := InputEventKey.new()
	hard.keycode = KEY_3
	hard.pressed = true
	game._unhandled_key_input(hard)
	assert(game.difficulty == 2 and is_equal_approx(game.TIME_LIMITS[2], 78.0), "difficulty key should select the shorter Naturalista timer")
	game.start_expedition()
	assert(game.started and not game.tutorial_panel.visible and game.start_signal.stream != null, "start should dismiss the tutorial and load original audio")
	var first_target: Vector2 = game.route_points[0]
	game.player_position = first_target
	game.partner_position = first_target + Vector2(200.0, 0.0)
	game.step_simulation(0.1, Vector2.ZERO, true)
	var solo_progress: float = game.cooperation_progress
	assert(solo_progress > 0.0 and solo_progress < 0.05, "interacting alone should progress more slowly")
	game.player_position = first_target
	game.partner_position = first_target + Vector2(18.0, 0.0)
	game.cooperation_progress = 0.0
	var old_index: int = game.objective_index
	var steps := 0
	while game.objective_index == old_index and steps < 50:
		game.step_simulation(0.1, Vector2.ZERO, true)
		steps += 1
	assert(game.objective_index == old_index + 1 and steps < 50, "a nearby animal companion should clear the first shrine together")
	while not game.finished and game.objective_index < game.route_points.size():
		var target: Vector2 = game.route_points[game.objective_index]
		game.player_position = target
		game.partner_position = target + Vector2(18.0, 0.0)
		var before: int = game.objective_index
		var guard := 0
		while game.objective_index == before and not game.finished and guard < 50:
			game.step_simulation(0.1, Vector2.ZERO, true)
			guard += 1
		assert(guard < 50, "cooperative shrine should complete within the expected assist time")
	assert(game.finished and game.won and game.objectives_cleared == 3, "clearing all three shrines before time should win the expedition")
	var tokens: int = game.inventory.balance()
	var xp: int = int(game.profile_store.get_progress("ember_fox").xp_total)
	assert(tokens > 0 and xp >= 120, "success should award progression and daily Grove Tokens")
	assert(game._read_records().get(game._record_key(), 0) == game.best_record and game.score > 0, "success should persist its best route score")
	game._unhandled_key_input(_key(KEY_R))
	assert(not game.finished and not game.started and game.objective_index == 0, "R should reopen the expedition tutorial for a quick replay")
	game._unhandled_key_input(_key(KEY_TAB))
	assert(game.local_coop and game.mode_button.text.contains("LOCAL DUO"), "TAB should enable local two-player cooperation")
	game.start_expedition()
	var replay_target: Vector2 = game.route_points[0]
	game.player_position = replay_target
	game.partner_position = replay_target + Vector2(18.0, 0.0)
	game.step_simulation(0.1, Vector2.ZERO, true, Vector2.ZERO, false)
	assert(is_zero_approx(game.cooperation_progress), "local co-op should require the second player's interact input")
	game.step_simulation(0.1, Vector2.ZERO, true, Vector2.RIGHT, true)
	assert(game.cooperation_progress > 0.0 and game.partner_position.x > replay_target.x, "P2 arrows and Enter should move and assist the companion")
	game.time_left = 0.05
	game.step_simulation(0.1)
	assert(game.finished and not game.won, "timer expiration before the shrines should be a failed retreat")
	assert(game.inventory.balance() == tokens, "same-day replay should not duplicate daily currency")
	assert(int(game.profile_store.get_progress("ember_fox").xp_total) - xp == 25, "replay may record participation but must not duplicate its daily XP bonus")
	print("cooperative_expedition_smoke: PASS (animal companion, deterministic route, difficulty, slower solo assist, cooperative shrine clearance, victory, timeout, record, daily rewards and replay)")
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	quit(0)


func _key(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	return event
