extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var audio: Node = root.get_node("AudioSettings")
	var world_session: Node = root.get_node("WorldSession")
	world_session.world_path = "user://main_menu_world_smoke_%d.json" % Time.get_ticks_usec()
	world_session.active = false
	world_session.generation = 0
	world_session.world_seed = 0
	var menu = load("res://scenes/main_menu.tscn").instantiate()
	root.add_child(menu)
	current_scene = menu
	await process_frame
	assert(audio._current_music_path.ends_with("music_menu_theme.wav"), "main menu should select its own title theme")
	assert(audio._current_ambience_path.is_empty(), "main menu should not retain exploration ambience")
	for action in ["continue", "new_world", "arena", "competitive_arena", "combat_lab", "multiplayer", "network_coop_lab", "network_arena", "community_servers", "rpg", "race", "minigames", "collection", "credits", "support", "settings", "quit"]:
		assert(menu.buttons.has(action), "main menu action should be available: %s" % action)
	var menu_card: Control = menu.get_node("JourneyMenu")
	var menu_grid: GridContainer = menu_card.get_child(0)
	assert(menu_grid.columns == 2, "main menu destinations should use the compact two-column layout")
	var left_column_x: float = menu.buttons.continue.get_global_rect().position.x
	var right_column_x: float = menu.buttons.new_world.get_global_rect().position.x
	assert(right_column_x > left_column_x, "main menu should expose a second destination column")
	for action in ["continue", "new_world", "arena", "competitive_arena", "combat_lab", "multiplayer", "network_coop_lab", "network_arena", "community_servers", "rpg", "race", "minigames", "credits", "support", "settings", "quit"]:
		var button_rect: Rect2 = menu.buttons[action].get_global_rect()
		assert(button_rect.position.y >= menu_card.get_global_rect().position.y, "%s should remain inside the menu card" % action)
		assert(button_rect.end.y <= menu_card.get_global_rect().end.y, "%s should fit inside the menu card" % action)
	assert(menu.buttons.continue.disabled, "Continue should stay disabled before a world save exists")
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

	menu.buttons.new_world.pressed.emit()
	await _wait_for_scene()
	assert(current_scene.name == "MosslightGrove" and world_session.active, "New World should create and enter a saved Mosslight world")
	var first_world_seed := int(world_session.world_seed)
	var first_generation := int(world_session.generation)
	assert(first_world_seed > 0 and FileAccess.file_exists(world_session.world_path), "new world should persist its seed and generation")
	assert(audio._current_music_path.ends_with("mosslight_theme.wav"), "exploration should replace title music")
	current_scene.player.position = Vector2(31.0, 42.0)
	_send_key(current_scene, KEY_ESCAPE)
	await _wait_for_scene()
	assert(current_scene.name == "AnimaWildsMainMenu", "Escape from exploration should return to the main menu")
	menu = current_scene
	assert(not menu.buttons.continue.disabled, "Continue should be enabled after the world has been saved")
	menu.buttons.continue.pressed.emit()
	await _wait_for_scene()
	assert(current_scene.name == "MosslightGrove" and int(current_scene.world_seed) == first_world_seed, "Continue should reload the saved world seed")
	assert(current_scene.player.position == Vector2(31.0, 42.0), "Continue should restore the last exploration position")
	_send_key(current_scene, KEY_ESCAPE)
	await _wait_for_scene()
	menu = current_scene
	menu.buttons.new_world.pressed.emit()
	await process_frame
	assert(menu.info_overlay != null and menu.buttons.new_world_confirm != null, "replacing a saved world should require confirmation")
	menu.buttons.new_world_cancel.pressed.emit()
	await process_frame
	assert(menu.info_overlay == null and int(world_session.world_seed) == first_world_seed, "canceling new world should preserve the current world")
	menu.buttons.new_world.pressed.emit()
	await process_frame
	menu.buttons.new_world_confirm.pressed.emit()
	await _wait_for_scene()
	assert(current_scene.name == "MosslightGrove" and int(world_session.generation) == first_generation + 1, "confirmed New World should create a new generation")
	assert(int(world_session.world_seed) != first_world_seed, "New World should generate a distinct procedural seed")
	assert(root.get_node("GameState").selected_creature_id == "ember_fox", "creating a new world should preserve the creature profile selection")
	_send_key(current_scene, KEY_ESCAPE)
	await _wait_for_scene()
	menu = current_scene
	assert(int(world_session.world_seed) != 0, "newly generated world should retain a valid independent seed")
	menu.buttons.rpg.pressed.emit()
	await _wait_for_scene()
	assert(current_scene.name == "WildTactics" and current_scene.setup_mode, "tactical RPG should open its playable team setup")
	current_scene._return_to_menu()
	await _wait_for_scene()
	assert(current_scene.name == "AnimaWildsMainMenu", "tactical setup should return to the main menu")
	menu = current_scene
	menu.buttons.combat_lab.pressed.emit()
	await _wait_for_scene()
	assert(current_scene.name == "AnimaWildsArena" and current_scene.free_training_mode, "Combat Lab should enter the existing free-training simulation")
	assert(current_scene.rival_team_label.text == "TRAINING DUMMY" and current_scene.ui.get_node("ArenaModeButton").text == "TRAINING", "lab should visibly load its non-rewarding training dummy")
	var lab_creature_id := str(root.get_node("GameState").selected_creature_id)
	var lab_profile_store = current_scene.profile_store
	var lab_profile_before: Dictionary = lab_profile_store.get_progress(lab_creature_id).duplicate(true)
	_send_key(current_scene, KEY_T)
	await _wait_for_scene()
	_send_key(current_scene, KEY_ESCAPE)
	await _wait_for_scene()
	assert(current_scene.name == "AnimaWildsMainMenu", "Combat Lab should retain the route back through exploration")
	assert(lab_profile_store.get_progress(lab_creature_id) == lab_profile_before, "entering and leaving the lab should not award progression")
	menu = current_scene
	menu.buttons.multiplayer.pressed.emit()
	await _wait_for_scene()
	assert(current_scene.name == "WildseedCooperativeExpedition" and current_scene.local_coop, "Multiplayer should enter the real local two-player cooperative mode")
	assert(current_scene.mode_button.text.contains("LOCAL DUO") and current_scene.tutorial_panel.visible, "local multiplayer should show P1/P2 controls before starting")
	var expedition_buttons: Array = current_scene.tutorial_panel.find_children("*", "Button", true, false)
	for expedition_button in expedition_buttons:
		if str(expedition_button.text) == "ENTER · EXPEDITION":
			expedition_button.pressed.emit()
			break
	await process_frame
	assert(current_scene.started and current_scene.local_coop, "Multiplayer route should launch the playable two-player expedition")
	_send_key(current_scene, KEY_ESCAPE)
	await _wait_for_scene()
	_send_key(current_scene, KEY_ESCAPE)
	await _wait_for_scene()
	assert(current_scene.name == "AnimaWildsMainMenu", "local multiplayer should return to the menu")
	menu = current_scene
	menu.buttons.network_coop_lab.pressed.emit()
	await _wait_for_scene()
	assert(current_scene.name == "NetworkCoopLab", "network co-op lab should be reachable from the menu")
	var server_manager: Node = root.get_node("LocalLobbyServer")
	var server_deadline := Time.get_ticks_msec() + 6000
	while str(current_scene.url_field.text).is_empty() and Time.get_ticks_msec() < server_deadline:
		await process_frame
	assert(str(current_scene.url_field.text).begins_with("ws://127.0.0.1:"), "menu route should start the bundled loopback server and publish its address")
	var local_server_pid := int(server_manager.process_id)
	current_scene.back_button.pressed.emit()
	var menu_return_deadline := Time.get_ticks_msec() + 3000
	while (current_scene == null or current_scene.name != "AnimaWildsMainMenu") and Time.get_ticks_msec() < menu_return_deadline:
		await process_frame
	assert(current_scene.name == "AnimaWildsMainMenu", "network co-op lab should return to the menu")
	var server_still_running := FileAccess.file_exists(server_manager.ready_file_path)
	var server_stop_deadline := Time.get_ticks_msec() + 2000
	while server_still_running and Time.get_ticks_msec() < server_stop_deadline:
		await process_frame
		server_still_running = FileAccess.file_exists(server_manager.ready_file_path)
	assert(local_server_pid > 0 and not server_still_running, "leaving the network co-op lab should stop its local server")
	menu = current_scene
	menu.community_server_directory_path = "user://community_servers_menu_smoke.cfg"
	menu.buttons.community_servers.pressed.emit()
	await process_frame
	assert(menu.info_overlay != null and menu.buttons.community_servers_address != null, "Community Servers should open its saved-address directory")
	var community_panel: Control = menu.info_overlay.get_node("MenuInfoPanel")
	var community_list: Control = menu.buttons.community_servers_rows.get_parent()
	assert(community_list.get_global_rect().position.x >= community_panel.get_global_rect().position.x and community_list.get_global_rect().end.x <= community_panel.get_global_rect().end.x, "Community Servers list should fit inside its panel")
	menu.buttons.community_servers_address.text = "ws://127.0.0.1:9001/ws"
	menu.buttons.community_servers_save.pressed.emit()
	assert(menu.community_server_directory.entries().size() == 1, "Community Servers should save a valid loopback address")
	menu.buttons.community_servers_first_remove.pressed.emit()
	assert(menu.community_server_directory.entries().is_empty(), "Community Servers should remove a saved address from the menu")
	menu.buttons.community_servers_address.text = "ws://127.0.0.1:9001/ws"
	menu.buttons.community_servers_save.pressed.emit()
	menu.buttons.community_servers_first_open.pressed.emit()
	await _wait_for_scene()
	assert(current_scene.name == "NetworkArenaScene", "saved community address should open the online arena")
	assert(current_scene.url_field.text == "ws://127.0.0.1:9001/ws" and current_scene.network_client.state == "disconnected", "the chosen address should be passed to the arena without contacting it")
	current_scene.back_button.pressed.emit()
	await _wait_for_scene()
	menu = current_scene
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://community_servers_menu_smoke.cfg"))
	OS.set_environment("ANIMA_WILDS_ARENA_URL", "ws://127.0.0.1:1/ws")
	menu.buttons.network_arena.pressed.emit()
	await _wait_for_scene()
	assert(current_scene.name == "NetworkArenaScene", "Network Arena menu route should open the authored online arena scene")
	OS.set_environment("ANIMA_WILDS_ARENA_URL", "")
	change_scene_to_file("res://scenes/main_menu.tscn")
	await _wait_for_scene()
	menu = current_scene
	menu.buttons.competitive_arena.pressed.emit()
	await _wait_for_scene()
	assert(current_scene.name == "AnimaWildsArena" and current_scene.competitive_loadout_popup.visible, "Competitive Arena should enter the real normalized loadout draft directly")
	assert(current_scene.competitive_species_option.item_count == 4 and current_scene.competitive_class_option.item_count == 12, "menu competitive route should expose authored creature and class loadouts")
	current_scene.competitive_start_button.pressed.emit()
	assert(current_scene.competitive_trial_active and current_scene.unified_capacity_normalization_enabled, "competitive draft should launch a normalized playable match")
	current_scene.competitive_trial_button.pressed.emit()
	assert(not current_scene.competitive_trial_active and not current_scene.unified_capacity_normalization_enabled, "competitive trial exit should restore ordinary arena rules")
	_send_key(current_scene, KEY_T)
	await _wait_for_scene()
	_send_key(current_scene, KEY_ESCAPE)
	await _wait_for_scene()
	assert(current_scene.name == "AnimaWildsMainMenu", "competitive arena should retain a route back through exploration")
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
	menu.buttons.settings.pressed.emit()
	await process_frame
	assert(menu.info_overlay != null and menu.buttons.settings_sound != null and menu.buttons.settings_controls != null, "main-menu Settings should expose sound and controls")
	menu.buttons.settings_controls.pressed.emit()
	await process_frame
	var control_rows: VBoxContainer = menu.buttons.settings_controls_rows
	assert(control_rows.get_child_count() == root.get_node("ControlSettings").all_actions().size(), "settings should expose every remappable keyboard/gamepad action")
	menu.buttons.settings_controls_rows.get_child(0).get_child(1).pressed.emit()
	assert(menu.remap_action_pending == "move_left", "selecting a binding should enter remap capture")
	var cancel_remap := InputEventKey.new()
	cancel_remap.keycode = KEY_ESCAPE
	cancel_remap.pressed = true
	menu._input(cancel_remap)
	assert(menu.remap_action_pending.is_empty(), "Escape should cancel a pending remap without changing the binding")
	menu.buttons.settings_controls_back.pressed.emit()
	await process_frame
	assert(menu.info_overlay != null and menu.buttons.settings_sound != null, "controls back should return to the settings hub")
	menu.buttons.settings_sound.pressed.emit()
	assert(audio._panel != null and audio._panel.visible and menu.info_overlay == null, "settings sound action should open the existing mixer")
	audio.toggle_panel()
	assert(not audio._panel.visible, "audio settings panel should close independently")
	print("main_menu_smoke: PASS (Continue/New World, quick/competitive arenas, Combat Lab, local P1/P2, bundled co-op lab, saved Community Servers route, RPG, race, twelve minigames, collection, credits, local support, sound and remappable controls)")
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
