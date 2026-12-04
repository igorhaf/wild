extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var game = load("res://scenes/minigames/aerial_circuit.tscn").instantiate()
	game.profile_path = "user://aerial_circuit_capture_profile.json"
	game.inventory_path = "user://aerial_circuit_capture_inventory.json"
	game.record_path = "user://aerial_circuit_capture_records.json"
	root.get_node("GameState").selected_creature_id = "amber_beetle"
	root.add_child(game)
	await process_frame
	game.start_circuit()
	game.set_process(false)
	game.player_distance = 520.0
	game.rival_distance = 418.0
	game.elapsed = 3.5
	game.track_items[0].altitude = game.altitude
	game.track_items[0].distance = game.player_distance + 22.0
	game._resolve_course(game.player_distance, game.player_distance + 25.0)
	game._update_hud()
	game.queue_redraw()
	await process_frame
	await process_frame
	assert(game.player_sprite.texture.resource_path.ends_with("amber_beetle.png") and game.rival_sprite.visible, "capture should show the selected animal and autonomous rival")
	assert(game.start_signal is AudioStreamPlayer and game.start_signal.playing, "windowed aerial circuit should play its start cue")
	assert(game.ring_signal is AudioStreamPlayer and game.ring_signal.playing, "windowed aerial circuit should play its ring chime")
	var output := ProjectSettings.globalize_path("res://.agent/evidence/aerial-circuit-1280x720.png")
	assert(root.get_texture().get_image().save_png(output) == OK, "could not save aerial circuit capture")
	print("capture_aerial_circuit: PASS (sky course, flying animals, sky ring and original start/pickup sounds)")
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	quit(0)
