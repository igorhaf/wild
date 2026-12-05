extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var hub = load("res://scenes/minigames_hub.tscn").instantiate()
	root.add_child(hub)
	await process_frame
	await process_frame
	assert(hub.minigame_buttons.size() == 12, "hub render should include all available minigames")
	var output := ProjectSettings.globalize_path("res://.agent/evidence/minigames-hub-1280x720.png")
	assert(root.get_texture().get_image().save_png(output) == OK, "could not save minigame-hub capture")
	print("capture_minigames_hub: PASS (12 playable animal minigames)")
	hub.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0)
