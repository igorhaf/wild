extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game = load("res://scenes/minigames/creature_football.tscn").instantiate()
	var suffix := str(Time.get_ticks_usec())
	game.profile_path = "user://football_smoke_profile_%s.json" % suffix
	game.inventory_path = "user://football_smoke_inventory_%s.json" % suffix
	game.record_path = "user://football_smoke_records_%s.json" % suffix
	root.get_node("GameState").selected_creature_id = "ember_fox"
	root.add_child(game)
	current_scene = game
	await process_frame
	assert(game.animal_nodes.size() == 4 and game.ball_owner == 0, "football should field four animal players and give the kickoff to the selected creature")
	game.creature_id = "river_otter"
	assert(is_equal_approx(game._movement_speed(), 138.6), "River Otter should gain an anatomy-aware agility advantage")
	game.creature_id = "moss_badger"
	assert(is_equal_approx(game._movement_speed(), 119.7), "Moss Badger should trade speed for a stronger kick")
	game.creature_id = "ember_fox"
	var hard := InputEventKey.new()
	hard.keycode = KEY_3
	hard.pressed = true
	game._unhandled_key_input(hard)
	assert(game.difficulty == 2, "difficulty keys should select Vendaval")
	game.start_match()
	var pass_event := InputEventKey.new()
	pass_event.keycode = KEY_E
	pass_event.pressed = true
	game.step_simulation(0.05, Vector2.ZERO, false, true)
	assert(game.ball_owner == 1, "E should pass the ball to the Moss Badger teammate")
	game.ball_owner = 2
	game.rival_positions[0] = Vector2(200.0, 203.0)
	game.step_simulation(0.1)
	assert(game.ball_owner == -1 and game.ball_velocity.x < 0.0, "rival ball carrier should shoot toward the player's goal")
	game.player_score = 2
	game.rival_score = 0
	game.ball_owner = -1
	game.ball_position = Vector2(596.0, 203.0)
	game.ball_velocity = Vector2(80.0, 0.0)
	game.rival_positions[1] = Vector2(550.0, 160.0)
	game.step_simulation(0.05)
	assert(game.finished and game.player_won and game.player_score == 3, "the third goal should finish a victory")
	assert(game._read_records().get(game._record_key(), 0) == 3 and game.inventory.balance() == 50, "victory should save the best score and award daily currency")
	var xp_after_win := int(game.profile_store.get_progress(game.creature_id).xp_total)
	assert(xp_after_win == 225, "victory should award match XP and the idempotent completion bonus")
	game._unhandled_key_input(_key(KEY_R))
	assert(not game.finished and game.started == false and game.player_score == 0, "R should quickly reset a finished match")
	game.start_match()
	game.time_left = 0.05
	game.step_simulation(0.1)
	assert(game.finished and game.draw_result, "equal score at time expiration should be a draw")
	assert(game.inventory.balance() == 50 and game.profile_store.get_progress(game.creature_id).xp_total == xp_after_win, "daily rewards should not duplicate on the same creature/difficulty")
	print("creature_football_smoke: PASS (animal teams, difficulty, pass, rival shooting, goal/victory, draw, record, daily reward idempotency and replay)")
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	quit(0)


func _key(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	return event
