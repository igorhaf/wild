extends SceneTree

const ProfileStoreScript := preload("res://scripts/profile_store.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var profile_path := "user://rpg_battle_ui_smoke_profile.json"
	var profile_absolute := ProjectSettings.globalize_path(profile_path)
	if FileAccess.file_exists(profile_path):
		DirAccess.remove_absolute(profile_absolute)
	var flow = load("res://scenes/rpg_battle.tscn").instantiate()
	root.add_child(flow)
	current_scene = flow
	await process_frame
	flow.profile_store = ProfileStoreScript.new(profile_path)
	assert(flow.setup_mode and flow.blue_selectors.size() == 4 and flow.red_selectors.size() == 4, "tactical RPG should expose four configurable creature slots per team")
	assert(flow.size_buttons.size() == 4, "setup should offer every supported 1v1–4v4 team size")
	flow.size_buttons[1].pressed.emit()
	assert(flow.team_size == 1 and flow.blue_selectors[1].disabled and flow.red_selectors[1].disabled, "team-size selection should expose only active formation slots")
	var field_picker: OptionButton = flow.content_root.get_node("TeamSetup/EnvironmentSelect")
	for index in range(field_picker.item_count):
		if str(field_picker.get_item_metadata(index)) == "ember_cairn":
			field_picker.select(index)
	flow.content_root.get_node("TeamSetup/StartBattleButton").pressed.emit()
	await process_frame
	assert(not flow.setup_mode and flow.battle != null, "setup should start the tactical match")
	assert(str(flow.battle.environment.id) == "ember_cairn" and flow.battle.combatants.size() == 2, "selected field and 1v1 teams should reach the rules engine")
	assert(flow.battle.current_actor_id() == "blue:0", "default human team should receive its faster opening activation")
	assert(flow.action_buttons.size() == 7 and flow.unit_buttons.size() == 2, "battle UI should expose tactical actions and both creature cards")
	assert(flow.unit_buttons["red:0"].disabled, "creature cards should be targetable only after an action is selected")
	flow.action_buttons.strike.pressed.emit()
	assert(flow.selected_action == "strike", "choosing an action should enter target-selection mode")
	assert(not flow.unit_buttons["red:0"].disabled and flow.unit_buttons["red:0"].has_focus(), "legal targets should light up and receive controller focus")
	flow.unit_buttons["red:0"].pressed.emit()
	assert(flow.battle.history.back().action == "strike" and flow.battle.history.back().target == "red:0", "clicking a legal lit target should resolve a real engine action")
	await _wait_for_player_turn(flow)
	assert(flow.battle.history.size() >= 2 and str(flow.battle.history[1].actor) == "red:0", "red tactical AI should take a deterministic legal turn")
	var player_actions := 1
	while not flow.battle.result.finished and player_actions < 16:
		assert(str(flow.battle.current_actor_id()).begins_with("blue:"), "UI should return control to the player after the AI activation")
		flow.action_buttons.strike.pressed.emit()
		var legal_targets: Array[String] = flow.battle.legal_targets(str(flow.battle.current_actor_id()), "strike")
		assert(not legal_targets.is_empty(), "1v1 UI test should always expose a legal strike target")
		flow.unit_buttons[legal_targets[0]].pressed.emit()
		player_actions += 1
		if not flow.battle.result.finished:
			await _wait_for_player_turn(flow)
	assert(flow.battle.result.finished and flow.result_label.text.contains("WINS"), "local tactical battle should resolve a terminal winner")
	var persisted_profile = ProfileStoreScript.new(profile_path)
	var persisted_fox: Dictionary = persisted_profile.get_progress("ember_fox")
	assert(int(persisted_fox.matches) == 1 and int(persisted_fox.wins) == 1 and int(persisted_fox.xp_total) > 0, "battle result should persist the active creature's match, win and XP progression")
	assert(int(flow.get_meta("earned_profile_xp")) == 125 and flow.result_recorded, "one engaged winning creature should receive the profile store's declared RPG match reward")
	flow._refresh_battle_view()
	persisted_profile = ProfileStoreScript.new(profile_path)
	assert(int(persisted_profile.get_progress("ember_fox").matches) == 1, "refreshing the result screen must not duplicate persistent match rewards")
	assert(flow.return_button.visible, "result state should expose a route back to the main menu")
	flow.return_button.pressed.emit()
	await process_frame
	await process_frame
	if FileAccess.file_exists(profile_path):
		DirAccess.remove_absolute(profile_absolute)
	assert(current_scene.name == "AnimaWildsMainMenu", "battle result should return to the game's main menu")
	flow = load("res://scenes/rpg_battle.tscn").instantiate()
	root.add_child(flow)
	current_scene = flow
	await process_frame
	field_picker = flow.content_root.get_node("TeamSetup/EnvironmentSelect")
	for index in range(field_picker.item_count):
		if str(field_picker.get_item_metadata(index)) == "ember_cairn":
			field_picker.select(index)
	flow.content_root.get_node("TeamSetup/StartBattleButton").pressed.emit()
	await process_frame
	assert(flow.battle.combatants.size() == 8 and str(flow.battle.current_actor_id()) == "blue:2", "4v4 battle should load all eight creatures with the speed-ordered first actor")
	assert(flow.synergy_picker.item_count > 0 and not flow.action_buttons.synergy.disabled, "legal partner combinations should reach the synergy selector")
	flow.action_buttons.synergy.pressed.emit()
	var synergy_target: String = flow.battle.legal_targets("blue:2", "synergy", flow.selected_synergy_id)[0]
	flow.unit_buttons[synergy_target].pressed.emit()
	assert(str(flow.battle.history.back().action) == "synergy" and flow.battle.history.back().participants.size() == 2, "battle UI synergy choice should submit both contributors to the engine")
	await _wait_for_player_turn(flow)
	flow._return_to_menu()
	await process_frame
	await process_frame
	print("rpg_battle_ui_smoke: PASS (team/environment setup, legal targets, engine actions, deterministic tactical AI, terminal result and menu return)")
	quit(0)


func _wait_for_player_turn(flow: Control) -> void:
	for attempt in range(500):
		if flow.battle.result.finished or str(flow.battle.current_actor_id()).begins_with("blue:"):
			return
		await create_timer(0.01).timeout
	assert(false, "tactical AI should return initiative to the player or finish the battle")
