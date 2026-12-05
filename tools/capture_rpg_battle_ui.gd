extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var flow = load("res://scenes/rpg_battle.tscn").instantiate()
	root.add_child(flow)
	current_scene = flow
	await process_frame
	await process_frame
	var setup_path := ProjectSettings.globalize_path("res://.agent/evidence/rpg-battle-setup-1280x720.png")
	assert(root.get_texture().get_image().save_png(setup_path) == OK, "could not save tactical team-setup capture")
	flow.size_buttons[4].pressed.emit()
	var field_picker: OptionButton = flow.content_root.get_node("TeamSetup/EnvironmentSelect")
	for index in range(field_picker.item_count):
		if str(field_picker.get_item_metadata(index)) == "ember_cairn":
			field_picker.select(index)
	flow.content_root.get_node("TeamSetup/StartBattleButton").pressed.emit()
	await process_frame
	await process_frame
	var battle_path := ProjectSettings.globalize_path("res://.agent/evidence/rpg-battle-formation-1280x720.png")
	assert(root.get_texture().get_image().save_png(battle_path) == OK, "could not save tactical formation capture")
	print("capture_rpg_battle_ui: PASS (team setup and 4v4 formation at 1280x720)")
	flow.queue_free()
	root.get_node("AudioSettings").stop_music_track()
	root.get_node("AudioSettings").stop_ambience_track()
	await process_frame
	await create_timer(0.25).timeout
	quit(0)
