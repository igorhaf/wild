extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var game = load("res://scenes/minigames/creature_football.tscn").instantiate()
	game.profile_path = "user://football_capture_profile.json"
	game.inventory_path = "user://football_capture_inventory.json"
	game.record_path = "user://football_capture_records.json"
	root.get_node("GameState").selected_creature_id = "ember_fox"
	root.add_child(game)
	await process_frame
	game.start_match()
	game.set_process(false)
	game.player_position = Vector2(400.0, 205.0)
	game.ball_position = Vector2(422.0, 209.0)
	game.ball_owner = 0
	game._kick_ball()
	game.ball_position = Vector2(598.0, 203.0)
	game.ball_velocity = Vector2(80.0, 0.0)
	game.ball_owner = -1
	game.rival_positions[1] = Vector2(548.0, 160.0)
	game._check_goal()
	game._sync_animals()
	game._update_hud()
	game.queue_redraw()
	await process_frame
	await process_frame
	assert(game.animal_nodes.size() == 4 and game.player_score == 1, "capture should show both animal teams and a scored goal")
	assert(game.start_signal.playing and game.kick_signal.playing and game.goal_signal.playing, "capture should verify original football cues are playing")
	var output := ProjectSettings.globalize_path("res://.agent/evidence/creature-football-1280x720.png")
	assert(root.get_texture().get_image().save_png(output) == OK, "could not save animal football capture")
	print("capture_creature_football: PASS (animal teams, goal scoreboard and original kickoff/kick/goal cues)")
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	quit(0)
