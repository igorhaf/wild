extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var audio: Node = root.get_node("AudioSettings")
	var menu = load("res://scenes/main_menu.tscn").instantiate()
	root.add_child(menu)
	current_scene = menu
	await process_frame
	assert(audio._current_music_path.ends_with("music_menu_theme.wav"), "main menu should select its own title theme")
	assert(audio._current_ambience_path.is_empty(), "main menu should not retain exploration ambience")
	for action in ["explore", "arena", "rpg", "race", "minigames", "collection", "credits", "support", "audio", "quit"]:
		assert(menu.buttons.has(action), "main menu action should be available: %s" % action)
	assert(menu.get_node("CreatureShowcase").find_children("*", "TextureRect", true, false).size() == 4, "showcase should contain all four animal portraits")
	assert(menu.buttons.collection.position.y + menu.buttons.collection.size.y <= 360.0, "collection entry should fit inside the virtual viewport: %s + %s" % [menu.buttons.collection.position, menu.buttons.collection.size])
	menu.buttons.credits.pressed.emit()
	await process_frame
	assert(menu.info_overlay != null and menu.info_overlay.find_child("CreditsDetails", true, false) != null, "credits should open a populated project attribution panel")
	assert(menu.info_overlay.find_child("CreditsDetails", true, false).text.contains("Godot Engine 4.6.1"), "credits should report the engine version actually used")
	_send_key(menu, KEY_ESCAPE)
	await process_frame
	assert(menu.info_overlay == null, "Escape should close the credits panel")
	menu.buttons.support.pressed.emit()
	await process_frame
	assert(menu.info_overlay != null and menu.buttons.support_input != null, "support should open a working local feedback form")
	menu.buttons.support_input.text = "Please add more forest creatures."
	menu.buttons.support_save.pressed.emit()
	assert(not menu.last_feedback_path.is_empty() and FileAccess.file_exists(menu.last_feedback_path), "support action should persist feedback locally")
	var saved_feedback := FileAccess.get_file_as_string(menu.last_feedback_path)
	assert(saved_feedback.contains("Please add more forest creatures."), "saved support feedback should retain the entered message")
	menu.buttons.support_close.pressed.emit()
	await process_frame
	assert(menu.info_overlay == null, "support panel should close without replacing the menu")

	menu.buttons.explore.pressed.emit()
	await _wait_for_scene()
	assert(current_scene.name == "MosslightGrove", "continue should open the existing Mosslight exploration scene")
	assert(audio._current_music_path.ends_with("mosslight_theme.wav"), "exploration should replace title music")
	_send_key(current_scene, KEY_ESCAPE)
	await _wait_for_scene()
	assert(current_scene.name == "AnimaWildsMainMenu", "Escape from exploration should return to the main menu")
	menu = current_scene
	menu.buttons.rpg.pressed.emit()
	await _wait_for_scene()
	assert(current_scene.name == "WildTactics" and current_scene.setup_mode, "tactical RPG should open its playable team setup")
	current_scene._return_to_menu()
	await _wait_for_scene()
	assert(current_scene.name == "AnimaWildsMainMenu", "tactical setup should return to the main menu")
	menu = current_scene

	menu.buttons.arena.pressed.emit()
	await _wait_for_scene()
	assert(current_scene.name == "AnimaWildsArena", "quick arena action should open the arena")
	assert(audio._current_music_path.ends_with("music_arena_verdant_ring.wav"), "arena should replace title music")
	_send_key(current_scene, KEY_T)
	await _wait_for_scene()
	assert(current_scene.name == "MosslightGrove", "arena exploration shortcut should remain available")
	_send_key(current_scene, KEY_ESCAPE)
	await _wait_for_scene()

	menu = current_scene
	menu.buttons.race.pressed.emit()
	await _wait_for_scene()
	assert(current_scene.name == "SeedSprint", "ground race action should open the playable minigame")
	assert(audio._current_music_path.ends_with("music_wildgames_carnival.wav"), "ground race should replace title music")
	_send_key(current_scene, KEY_ESCAPE)
	await _wait_for_scene()
	_send_key(current_scene, KEY_ESCAPE)
	await _wait_for_scene()

	menu = current_scene
	menu.buttons.minigames.pressed.emit()
	await _wait_for_scene()
	assert(current_scene.name == "WildgamesHub", "main menu should open the minigame hub")
	assert(current_scene.minigame_buttons.size() == 12, "hub should list all twelve existing minigames")
	for minigame_id in current_scene.minigame_buttons:
		assert(ResourceLoader.exists(str(current_scene.minigame_buttons[minigame_id].get_meta("scene_path"))), "hub destination must be a real scene: %s" % minigame_id)
	current_scene.minigame_buttons.aquatic_race.pressed.emit()
	await _wait_for_scene()
	assert(current_scene.name == "BluecurrentRace", "hub should launch a real minigame")
	_send_key(current_scene, KEY_ESCAPE)
	await _wait_for_scene()
	_send_key(current_scene, KEY_ESCAPE)
	await _wait_for_scene()

	menu = current_scene
	var original_selection := str(root.get_node("GameState").selected_creature_id)
	menu.buttons.collection.pressed.emit()
	await _wait_for_scene()
	assert(current_scene.name == "WildCompanyCollection", "collection action should open the living roster screen")
	assert(current_scene.creature_buttons.size() == 4, "collection should display every roster species")
	current_scene._select_creature("river_otter")
	assert(current_scene.detail_title.text.contains("RIVER OTTER"), "collection detail should use the authored roster entry")
	assert(current_scene.detail_stats.text.contains("LEVEL"), "collection detail should show persisted progression")
	current_scene._apply_selection()
	assert(root.get_node("GameState").selected_creature_id == "river_otter", "collection selection should update the shared active creature")
	root.get_node("GameState").selected_creature_id = original_selection
	_send_key(current_scene, KEY_ESCAPE)
	await _wait_for_scene()
	assert(current_scene.name == "AnimaWildsMainMenu", "Escape from collection should return to menu")
	menu = current_scene
	menu.buttons.audio.pressed.emit()
	assert(audio._panel != null and audio._panel.visible, "audio settings action should open the existing settings panel")
	audio.toggle_panel()
	assert(not audio._panel.visible, "audio settings panel should close independently")
	print("main_menu_smoke: PASS (title music, exploration, arena, tactical RPG, race, twelve minigames, collection, credits, local feedback support, returns and audio settings)")
	quit(0)


func _send_key(scene: Node, keycode: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = true
	scene._unhandled_input(event) if scene.has_method("_unhandled_input") else scene._unhandled_key_input(event)


func _wait_for_scene() -> void:
	await process_frame
	await process_frame
