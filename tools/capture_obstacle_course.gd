extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var game = load("res://scenes/minigames/obstacle_course.tscn").instantiate()
	game.profile_path = "user://obstacle_course_capture_profile.json"
	game.inventory_path = "user://obstacle_course_capture_inventory.json"
	game.record_path = "user://obstacle_course_capture_records.json"
	root.get_node("GameState").selected_creature_id = "river_otter"
	root.add_child(game)
	await process_frame
	game.start_course()
	game.set_process(false)
	game.player_distance = 520.0
	game.rival_distance = 418.0
	game.elapsed = 3.5
	game.track_items[4].lane = game.lane
	game.track_items[4].distance = game.player_distance + 22.0
	game._resolve_hazards(game.player_distance, game.player_distance + 25.0)
	game._update_hud()
	game.queue_redraw()
	await process_frame
	await process_frame
	assert(game.player_sprite.texture.resource_path.ends_with("river_otter.png") and game.rival_sprite.visible, "capture should show the selected runner and animal rival")
	assert(game.start_signal is AudioStreamPlayer and game.start_signal.playing, "windowed course should play its original start cue")
	assert(game.clear_signal is AudioStreamPlayer and game.clear_signal.playing, "windowed course should play its berry sound")
	var output := ProjectSettings.globalize_path("res://.agent/evidence/obstacle-course-1280x720.png")
	assert(root.get_texture().get_image().save_png(output) == OK, "could not save obstacle course capture")
	print("capture_obstacle_course: PASS (forest course, selected animal, badger rival and original start/pickup cues)")
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	quit(0)
