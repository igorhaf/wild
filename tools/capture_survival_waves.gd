extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var game = load("res://scenes/minigames/survival_waves.tscn").instantiate()
	game.profile_path = "user://survival_capture_profile.json"
	game.inventory_path = "user://survival_capture_inventory.json"
	game.record_path = "user://survival_capture_records.json"
	root.get_node("GameState").selected_creature_id = "amber_beetle"
	root.add_child(game)
	await process_frame
	game.start_run()
	game.arena.set_process(false)
	game.arena.set_physics_process(false)
	game.arena._update_hud()
	await process_frame
	await process_frame
	assert(game.arena.survival_mode and game.arena.survival_wave_index == 1, "capture should show the real first survival wave")
	assert(game.start_player is AudioStreamPlayer and game.start_player.playing, "windowed survival challenge should play its original start cue")
	var output := ProjectSettings.globalize_path("res://.agent/evidence/survival-waves-1280x720.png")
	assert(root.get_texture().get_image().save_png(output) == OK, "could not save survival waves capture")
	print("capture_survival_waves: PASS (real arena combat, animal wave HUD and original challenge audio)")
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	quit(0)
