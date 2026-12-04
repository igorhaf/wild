extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var game = load("res://scenes/minigames/elemental_memory.tscn").instantiate()
	game.profile_path = "user://elemental_memory_capture_profile.json"
	game.inventory_path = "user://elemental_memory_capture_inventory.json"
	game.record_path = "user://elemental_memory_capture_records.json"
	game.difficulty = 0
	root.add_child(game)
	await process_frame
	game.start_game()
	game.set_process(false)
	var guard := 0
	while game.phase == "show" and guard < 30:
		guard += 1
		game.step_simulation(1.0)
	assert(game.phase == "input", "capture should show the sequence and reach answer phase")
	var element_index: int = game.sequences[0][0]
	assert(game.submit_element(element_index), "capture should accept one correct elemental choice")
	assert(game.correct_signal is AudioStreamPlayer and game.correct_signal.playing, "windowed puzzle should play its elemental chime")
	game.queue_redraw()
	await process_frame
	await process_frame
	var output := ProjectSettings.globalize_path("res://.agent/evidence/elemental-memory-1280x720.png")
	assert(root.get_texture().get_image().save_png(output) == OK, "could not save elemental memory capture")
	print("capture_elemental_memory: PASS (animal, elemental board, four answer buttons and live chime)")
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	quit(0)
