extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var menu = load("res://scenes/main_menu.tscn").instantiate()
	root.add_child(menu)
	await process_frame
	await process_frame
	var menu_image: Image = root.get_texture().get_image()
	var menu_path := ProjectSettings.globalize_path("res://.agent/evidence/main-menu-settings-entry-1280x720.png")
	assert(menu_image.save_png(menu_path) == OK, "could not save main-menu settings entry capture")
	menu.buttons.settings.pressed.emit()
	await process_frame
	await process_frame
	var hub_image: Image = root.get_texture().get_image()
	var hub_path := ProjectSettings.globalize_path("res://.agent/evidence/main-menu-settings-1280x720.png")
	assert(hub_image.save_png(hub_path) == OK, "could not save settings hub capture")
	menu.buttons.settings_controls.pressed.emit()
	await process_frame
	await process_frame
	var controls_image: Image = root.get_texture().get_image()
	var controls_path := ProjectSettings.globalize_path("res://.agent/evidence/main-menu-controls-1280x720.png")
	assert(controls_image.save_png(controls_path) == OK, "could not save controls settings capture")
	print("capture_main_menu_settings: PASS (sound/controls hub and remapping panel captured at 1280x720)")
	menu.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0)
