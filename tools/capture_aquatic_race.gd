extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var game = load("res://scenes/minigames/aquatic_race.tscn").instantiate()
	game.profile_path = "user://aquatic_race_capture_profile.json"
	game.inventory_path = "user://aquatic_race_capture_inventory.json"
	game.record_path = "user://aquatic_race_capture_records.json"
	root.get_node("GameState").selected_creature_id = "river_otter"
	root.add_child(game)
	await process_frame
	game.start_race()
	game.set_process(false)
	game.player_distance = 520.0
	game.rival_distance = 418.0
	game.elapsed = 3.5
	game.track_items[0].lane = game.depth_lane
	game.track_items[0].distance = game.player_distance + 22.0
	game._resolve_track_items(game.player_distance, game.player_distance + 25.0)
	game._update_hud()
	game.queue_redraw()
	await process_frame
	await process_frame
	assert(game.start_signal is AudioStreamPlayer and game.start_signal.playing, "windowed aquatic race should play its start cue")
	assert(game.pearl_signal is AudioStreamPlayer and game.pearl_signal.playing, "windowed aquatic race should play its pearl chime")
	var output := ProjectSettings.globalize_path("res://.agent/evidence/aquatic-race-1280x720.png")
	assert(root.get_texture().get_image().save_png(output) == OK, "could not save aquatic race capture")
	print("capture_aquatic_race: PASS (underwater course, otter rival, pearl and original start/pickup sounds)")
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	quit(0)
