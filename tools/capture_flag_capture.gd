extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var game = load("res://scenes/minigames/flag_capture.tscn").instantiate()
	game.profile_path = "user://flag_capture_capture_profile.json"
	game.inventory_path = "user://flag_capture_capture_inventory.json"
	game.record_path = "user://flag_capture_capture_records.json"
	root.get_node("GameState").selected_creature_id = "ember_fox"
	root.add_child(game)
	await process_frame
	game.start_match()
	game.set_process(false)
	var interact := InputEventKey.new()
	interact.keycode = KEY_E
	interact.pressed = true
	game.player_position = Vector2(560.0, 235.0)
	game._unhandled_key_input(interact)
	game.player_position = Vector2(80.0, 235.0)
	game._unhandled_key_input(interact)
	game._sync_sprites()
	game._update_hud()
	game.queue_redraw()
	await process_frame
	await process_frame
	assert(game.animal_nodes.size() == 4 and game.animal_nodes[0].texture.resource_path.ends_with("ember_fox.png"), "capture should show four animal team members")
	assert(game.start_signal is AudioStreamPlayer and game.start_signal.playing, "windowed flag match should play its original start cue")
	assert(game.capture_signal is AudioStreamPlayer and game.capture_signal.playing, "windowed flag match should play its capture cue")
	assert(game.player_score == 1, "capture scene should show one scored flag return")
	var output := ProjectSettings.globalize_path("res://.agent/evidence/flag-capture-1280x720.png")
	assert(root.get_texture().get_image().save_png(output) == OK, "could not save flag capture screenshot")
	print("capture_flag_capture: PASS (animal teams, captured banner, scoreboard and original audio cues)")
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	quit(0)
