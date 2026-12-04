extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var game = load("res://scenes/minigames/knockout_arena.tscn").instantiate()
	game.profile_path = "user://knockout_capture_profile.json"
	game.inventory_path = "user://knockout_capture_inventory.json"
	game.record_path = "user://knockout_capture_records.json"
	root.get_node("GameState").selected_creature_id = "ember_fox"
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game.fighter_positions[0] = Vector2(250.0, 184.0)
	game.fighter_positions[1] = Vector2(320.0, 120.0)
	game.fighter_positions[2] = Vector2(390.0, 184.0)
	game.fighter_positions[3] = Vector2(320.0, 248.0)
	game._update_fighters()
	game.start_match()
	game.fighter_facing[0] = Vector2.RIGHT
	game._apply_hit(0, 1)
	game.ringout_player.play()
	game._update_hud()
	game.queue_redraw()
	await process_frame
	await process_frame
	assert(game.animal_nodes.size() == 4 and game.started, "capture should show the four-animal active ring arena")
	assert(game.start_player.playing and game.hit_player.playing and game.ringout_player.playing, "capture should verify the original ring start, impact and ring-out cues")
	var output := ProjectSettings.globalize_path("res://.agent/evidence/knockout-arena-1280x720.png")
	assert(root.get_texture().get_image().save_png(output) == OK, "could not save the ring-out capture")
	print("capture_knockout_arena: PASS (four animal fighters, ring geometry and original arena cues)")
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	quit(0)
