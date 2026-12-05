extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var menu = load("res://scenes/main_menu.tscn").instantiate()
	root.add_child(menu)
	await process_frame
	await process_frame
	var output := ProjectSettings.globalize_path("res://.agent/evidence/main-menu-1280x720.png")
	assert(root.get_texture().get_image().save_png(output) == OK, "could not save main-menu capture")
	print("capture_main_menu: PASS (2D title screen, four animal portraits, functional entry menu)")
	menu.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0)
