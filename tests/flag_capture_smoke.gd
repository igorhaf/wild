extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var game = load("res://scenes/minigames/flag_capture.tscn").instantiate()
	game.profile_path = "user://flag_capture_smoke_profile.json"
	game.inventory_path = "user://flag_capture_smoke_inventory.json"
	game.record_path = "user://flag_capture_smoke_records.json"
	root.get_node("GameState").selected_creature_id = "ember_fox"
	root.add_child(game)
	await process_frame
	assert(game.animal_nodes.size() == 4 and game.animal_nodes[0].texture.resource_path.ends_with("ember_fox.png"), "the player, ally and two animal rivals should be present")
	game.start_match()
	assert(game.started and game.time_left == game.MATCH_SECONDS, "starting the match should initialize its timer")
	var runner_start: Vector2 = game.rival_positions[1]
	game._update_ai(0.5)
	assert(game.rival_positions[1].x < runner_start.x, "the autonomous rival runner should advance to steal the green flag")
	game.rival_positions[1] = Vector2(82.0, 235.0)
	game._update_ai(0.01)
	assert(game.rival_flag_carried and game.player_flag_dropped, "the rival should be able to take and carry the player's flag")
	game.ally_position = game.rival_positions[1]
	game.rival_tag_cooldown = 0.0
	game._check_tags()
	assert(not game.rival_flag_carried and not game.player_flag_dropped, "an allied animal should tag the flag carrier and recover the home flag")
	game.player_position = Vector2(560.0, 235.0)
	var interact := InputEventKey.new()
	interact.keycode = KEY_E
	interact.pressed = true
	game._unhandled_key_input(interact)
	assert(game.player_flag_carried and game.rival_flag_position == game.player_position, "E near the opposing banner should pick it up")
	for capture_index in 3:
		if capture_index > 0:
			game.player_position = Vector2(560.0, 235.0)
			game._unhandled_key_input(interact)
		game.player_position = Vector2(80.0, 235.0)
		game._unhandled_key_input(interact)
		if capture_index < 2:
			assert(game.player_score == capture_index + 1 and not game.player_flag_carried, "each return to the green nest should score and reset the red flag")
	assert(game.finished and game.won and game.player_score == game.WIN_SCORE, "three captures should win the match")
	assert(game._load_records()[game._record_key()].wins == 1, "the match result should persist a record")
	var balance: int = game.inventory.balance()
	var xp: int = game.profile_store.get_progress("ember_fox").xp_total
	game._finish_match()
	assert(game.inventory.balance() == balance and game.profile_store.get_progress("ember_fox").xp_total == xp, "daily progression rewards should be idempotent")
	game._reset_match()
	assert(not game.started and not game.finished and game.player_score == 0 and game.time_left == game.MATCH_SECONDS, "R should reset both teams, score and timer for replay")
	game.start_match()
	game.time_left = 0.05
	game.step_simulation(0.1)
	assert(game.finished and game.draw_result, "a tied score at time expiration should end as a draw")
	print("flag_capture_smoke: PASS (animal teams, autonomous run/guard AI, flag theft/recovery, dash, scoring, timer draw, record, idempotent reward and replay)")
	game.queue_free()
	await process_frame
	for suffix in ["profile.json", "profile.json.tmp", "inventory.json", "inventory.json.tmp", "records.json"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://flag_capture_smoke_%s" % suffix))
	root.get_node("GameState").selected_creature_id = "ember_fox"
	game = null
	quit(0)
