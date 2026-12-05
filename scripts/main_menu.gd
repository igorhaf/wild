extends Control

const MENU_MUSIC := "res://assets/audio/music_menu_theme.wav"
const EXPLORATION_SCENE := "res://scenes/exploration.tscn"
const ARENA_SCENE := "res://scenes/arena.tscn"
const RPG_SCENE := "res://scenes/rpg_battle.tscn"
const GROUND_RACE_SCENE := "res://scenes/minigames/ground_race.tscn"
const MINIGAMES_HUB_SCENE := "res://scenes/minigames_hub.tscn"
const CREATURE_COLLECTION_SCENE := "res://scenes/creature_collection.tscn"
const COMMUNITY_SERVERS_SCENE := "res://scenes/network_arena.tscn"
const CommunityServerDirectoryScript = preload("res://scripts/community_server_directory.gd")
const BACKGROUND_TEXTURE := "res://assets/backgrounds/mosslight-grove-background.png"
const CREATURES := [
	{"name":"Ember Fox", "texture":"res://assets/creatures/ember_fox.png"},
	{"name":"Moss Badger", "texture":"res://assets/creatures/moss_badger.png"},
	{"name":"River Otter", "texture":"res://assets/creatures/river_otter.png"},
	{"name":"Amber Beetle", "texture":"res://assets/creatures/amber_beetle.png"},
]

var buttons: Dictionary = {}
var info_overlay: Control
var feedback_input: TextEdit
var feedback_status: Label
var last_feedback_path := ""
var community_server_directory_path := CommunityServerDirectoryScript.DEFAULT_PATH
var community_server_directory
var remap_action_pending := ""


func _ready() -> void:
	anchors_preset = Control.PRESET_FULL_RECT
	get_node("/root/AudioSettings").stop_ambience_track()
	get_node("/root/AudioSettings").play_music_track(MENU_MUSIC, -12.0)
	_build_menu()


func _build_menu() -> void:
	var backdrop := TextureRect.new()
	backdrop.name = "MosslightBackdrop"
	backdrop.texture = load(BACKGROUND_TEXTURE)
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	backdrop.stretch_mode = TextureRect.STRETCH_SCALE
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var shade := ColorRect.new()
	shade.color = Color(0.025, 0.045, 0.045, 0.62)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var brand := Label.new()
	brand.name = "GameTitle"
	brand.text = "ANIMA WILDS"
	brand.position = Vector2(38.0, 24.0)
	brand.size = Vector2(370.0, 52.0)
	brand.add_theme_font_size_override("font_size", 34)
	brand.add_theme_color_override("font_color", Color("#f1d89c"))
	brand.add_theme_color_override("font_shadow_color", Color(0.02, 0.04, 0.035, 0.9))
	brand.add_theme_constant_override("shadow_offset_x", 2)
	brand.add_theme_constant_override("shadow_offset_y", 2)
	add_child(brand)

	var tagline := Label.new()
	tagline.text = "EXPLORE  ·  EVOLVE  ·  FUSE  ·  FIGHT"
	tagline.position = Vector2(42.0, 73.0)
	tagline.size = Vector2(370.0, 24.0)
	tagline.add_theme_font_size_override("font_size", 12)
	tagline.add_theme_color_override("font_color", Color("#d8e9cf"))
	add_child(tagline)

	var menu_card := PanelContainer.new()
	menu_card.name = "JourneyMenu"
	menu_card.position = Vector2(34.0, 102.0)
	menu_card.size = Vector2(330.0, 250.0)
	menu_card.add_theme_stylebox_override("panel", _make_panel_style(Color(0.025, 0.09, 0.075, 0.92), Color("#a1c292")))
	add_child(menu_card)
	var menu_grid := GridContainer.new()
	menu_grid.columns = 2
	menu_grid.add_theme_constant_override("h_separation", 4)
	menu_grid.add_theme_constant_override("v_separation", 2)
	menu_card.add_child(menu_grid)
	_add_menu_button(menu_grid, "Continue", "continue", "ContinueButton")
	_add_menu_button(menu_grid, "New World", "new_world", "NewWorldButton")
	_add_menu_button(menu_grid, "Quick Arena", "arena", "ArenaButton")
	_add_menu_button(menu_grid, "Competitive Arena", "competitive_arena", "CompetitiveArenaButton")
	_add_menu_button(menu_grid, "Combat Lab", "combat_lab", "CombatLabButton")
	_add_menu_button(menu_grid, "Multiplayer · Local Co-op", "multiplayer", "MultiplayerButton")
	_add_menu_button(menu_grid, "Network Co-op Lab · Local", "network_coop_lab", "NetworkCoopLabButton")
	_add_menu_button(menu_grid, "Network Arena · Local", "network_arena", "NetworkArenaButton")
	_add_menu_button(menu_grid, "Community Servers", "community_servers", "CommunityServersButton")
	_add_menu_button(menu_grid, "Tactical RPG  ·  4×4", "rpg", "RpgButton")
	_add_menu_button(menu_grid, "Ground Race", "race", "GroundRaceButton")
	_add_menu_button(menu_grid, "Mini-games  ·  12 trails", "minigames", "MinigamesButton")
	_add_menu_button(menu_grid, "Credits", "credits", "CreditsButton")
	_add_menu_button(menu_grid, "Support the project", "support", "SupportButton")
	_add_menu_button(menu_grid, "Settings  ·  Sound + Controls", "settings", "SettingsButton")
	_add_menu_button(menu_grid, "Quit", "quit", "QuitButton")
	var world_session := get_node_or_null("/root/WorldSession")
	buttons["continue"].disabled = world_session == null or not world_session.has_saved_world()
	buttons["continue"].tooltip_text = "Continue your saved world" if not buttons["continue"].disabled else "Create a world to enable Continue"

	var roster_card := PanelContainer.new()
	roster_card.name = "CreatureShowcase"
	roster_card.position = Vector2(392.0, 112.0)
	roster_card.size = Vector2(216.0, 214.0)
	roster_card.add_theme_stylebox_override("panel", _make_panel_style(Color(0.025, 0.09, 0.075, 0.86), Color("#789c80")))
	add_child(roster_card)
	var roster_column := VBoxContainer.new()
	roster_column.add_theme_constant_override("separation", 3)
	roster_card.add_child(roster_column)
	var roster_title := Label.new()
	roster_title.text = "YOUR WILD COMPANY"
	roster_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	roster_title.add_theme_font_size_override("font_size", 11)
	roster_title.add_theme_color_override("font_color", Color("#f0d69b"))
	roster_column.add_child(roster_title)
	var roster_grid := GridContainer.new()
	roster_grid.columns = 2
	roster_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	roster_grid.add_theme_constant_override("h_separation", 4)
	roster_grid.add_theme_constant_override("v_separation", 0)
	roster_column.add_child(roster_grid)
	for creature in CREATURES:
		var cell := VBoxContainer.new()
		cell.custom_minimum_size = Vector2(96.0, 87.0)
		cell.add_theme_constant_override("separation", 0)
		var portrait := TextureRect.new()
		portrait.texture = load(str(creature.texture))
		portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.custom_minimum_size = Vector2(88.0, 64.0)
		cell.add_child(portrait)
		var name_label := Label.new()
		name_label.text = str(creature.name)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.add_theme_font_size_override("font_size", 9)
		name_label.add_theme_color_override("font_color", Color("#e8ebd5"))
		cell.add_child(name_label)
		roster_grid.add_child(cell)
	var collection_button := Button.new()
	collection_button.name = "CollectionButton"
	collection_button.text = "OPEN CREATURE COLLECTION"
	collection_button.position = Vector2(392.0, 328.0)
	collection_button.size = Vector2(216.0, 21.0)
	collection_button.add_theme_font_size_override("font_size", 9)
	collection_button.add_theme_color_override("font_color", Color("#f2eddc"))
	collection_button.add_theme_stylebox_override("normal", _make_panel_style(Color("#1d3b30"), Color("#789c80")))
	collection_button.add_theme_stylebox_override("hover", _make_panel_style(Color("#d8e9cf"), Color("#f0d69b")))
	collection_button.pressed.connect(_on_menu_action.bind("collection"))
	add_child(collection_button)
	buttons["collection"] = collection_button

func _add_menu_button(parent: Container, caption: String, action: String, node_name: String) -> void:
	var button := Button.new()
	button.name = node_name
	button.text = caption
	button.custom_minimum_size = Vector2(142.0, 15.5)
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 9)
	button.add_theme_color_override("font_color", Color("#f2eddc"))
	button.add_theme_color_override("font_hover_color", Color("#1c3026"))
	button.add_theme_color_override("font_pressed_color", Color("#f3dfaa"))
	button.add_theme_stylebox_override("normal", _make_menu_button_style(Color("#1d3b30"), Color("#789c80")))
	button.add_theme_stylebox_override("hover", _make_menu_button_style(Color("#d8e9cf"), Color("#f0d69b")))
	button.add_theme_stylebox_override("pressed", _make_menu_button_style(Color("#385b46"), Color("#f0d69b")))
	button.pressed.connect(_on_menu_action.bind(action))
	parent.add_child(button)
	buttons[action] = button
	if buttons.size() == 1:
		button.call_deferred("grab_focus")


func _make_panel_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 5.0
	style.content_margin_bottom = 5.0
	return style


func _make_menu_button_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := _make_panel_style(background, border)
	style.content_margin_top = 1.0
	style.content_margin_bottom = 1.0
	return style


func _on_menu_action(action: String) -> void:
	match action:
		"continue":
			_continue_world()
		"new_world":
			_request_new_world()
		"explore":
			get_tree().change_scene_to_file(EXPLORATION_SCENE)
		"arena":
			get_tree().change_scene_to_file(ARENA_SCENE)
		"competitive_arena":
			get_node("/root/GameState").pending_arena_entry_mode = "competitive_trial"
			get_tree().change_scene_to_file(ARENA_SCENE)
		"combat_lab":
			get_node("/root/GameState").pending_arena_entry_mode = "combat_lab"
			get_tree().change_scene_to_file(ARENA_SCENE)
		"multiplayer":
			get_node("/root/GameState").pending_multiplayer_entry = "local_cooperative_expedition"
			get_tree().change_scene_to_file("res://scenes/minigames/cooperative_expedition.tscn")
		"network_coop_lab":
			get_tree().change_scene_to_file("res://scenes/network_coop_lab.tscn")
		"network_arena":
			get_tree().change_scene_to_file("res://scenes/network_arena.tscn")
		"community_servers":
			_open_community_servers()
		"rpg":
			get_tree().change_scene_to_file(RPG_SCENE)
		"race":
			get_tree().change_scene_to_file(GROUND_RACE_SCENE)
		"minigames":
			get_tree().change_scene_to_file(MINIGAMES_HUB_SCENE)
		"collection":
			get_tree().change_scene_to_file(CREATURE_COLLECTION_SCENE)
		"credits":
			_open_credits()
		"support":
			_open_support()
		"settings":
			_open_settings()
		"quit":
			get_tree().quit()


func _continue_world() -> void:
	var world_session := get_node_or_null("/root/WorldSession")
	if world_session != null and world_session.continue_saved_world():
		get_tree().change_scene_to_file(EXPLORATION_SCENE)
	else:
		if buttons.has("continue"):
			buttons["continue"].disabled = true


func _request_new_world() -> void:
	var world_session := get_node_or_null("/root/WorldSession")
	if world_session != null and world_session.has_saved_world():
		_open_new_world_confirmation()
	else:
		_start_new_world()


func _open_new_world_confirmation() -> void:
	_clear_info_overlay()
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	content.add_child(_dialog_title("CREATE A NEW WORLD?"))
	var details := Label.new()
	details.text = "This replaces the current local world save and creates a fresh Mosslight seed. Your creature collection and progression profile stay untouched."
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.custom_minimum_size = Vector2(420.0, 100.0)
	details.add_theme_color_override("font_color", Color("#e8ebd5"))
	content.add_child(details)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 10)
	var confirm := _make_dialog_button("Create world", "ConfirmNewWorldButton")
	confirm.pressed.connect(_start_new_world)
	actions.add_child(confirm)
	var cancel := _make_dialog_button("Cancel", "CancelNewWorldButton")
	cancel.pressed.connect(_clear_info_overlay)
	actions.add_child(cancel)
	content.add_child(actions)
	_show_info_overlay(content, "")
	buttons["new_world_confirm"] = confirm
	buttons["new_world_cancel"] = cancel


func _start_new_world() -> void:
	var world_session := get_node_or_null("/root/WorldSession")
	if world_session == null:
		return
	var created: Dictionary = world_session.start_new_world()
	if bool(created.get("ok", false)):
		_clear_info_overlay()
		get_tree().change_scene_to_file(EXPLORATION_SCENE)


func _open_community_servers() -> void:
	_clear_info_overlay()
	community_server_directory = CommunityServerDirectoryScript.new(community_server_directory_path)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 5)
	content.add_child(_dialog_title("COMMUNITY SERVERS"))
	var explanation := Label.new()
	explanation.text = "Save community server addresses on this computer. Use ws:// for loopback and wss:// for remote servers."
	explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	explanation.custom_minimum_size = Vector2(420.0, 32.0)
	explanation.add_theme_color_override("font_color", Color("#d8e9cf"))
	content.add_child(explanation)
	var add_row := HBoxContainer.new()
	add_row.add_theme_constant_override("separation", 6)
	var address_input := LineEdit.new()
	address_input.name = "CommunityServerAddress"
	address_input.placeholder_text = "wss://server.example/ws"
	address_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_row.add_child(address_input)
	var save_button := _make_dialog_button("Save address", "CommunityServerSaveButton")
	save_button.pressed.connect(_save_community_server.bind(address_input))
	add_row.add_child(save_button)
	content.add_child(add_row)
	var status := Label.new()
	status.name = "CommunityServerStatus"
	status.add_theme_color_override("font_color", Color("#d8e9cf"))
	content.add_child(status)
	var server_scroll := ScrollContainer.new()
	server_scroll.name = "CommunityServerList"
	server_scroll.custom_minimum_size = Vector2(430.0, 126.0)
	server_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var server_rows := VBoxContainer.new()
	server_rows.name = "CommunityServerRows"
	server_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	server_scroll.add_child(server_rows)
	content.add_child(server_scroll)
	var close_button := _make_dialog_button("Back", "CloseCommunityServersButton")
	close_button.pressed.connect(_clear_info_overlay)
	content.add_child(close_button)
	_show_info_overlay(content, "")
	buttons["community_servers_save"] = save_button
	buttons["community_servers_address"] = address_input
	buttons["community_servers_status"] = status
	buttons["community_servers_rows"] = server_rows
	buttons["community_servers_close"] = close_button
	_refresh_community_server_rows()


func _save_community_server(address_input: LineEdit) -> void:
	var result: Dictionary = community_server_directory.add_server(address_input.text)
	var status: Label = buttons.get("community_servers_status")
	if status != null:
		status.text = "Address saved." if bool(result.get("ok", false)) else str(result.get("error", "Could not save address."))
	if bool(result.get("ok", false)):
		address_input.clear()
		_refresh_community_server_rows()


func _refresh_community_server_rows() -> void:
	var rows: VBoxContainer = buttons.get("community_servers_rows")
	if rows == null or not is_instance_valid(rows):
		return
	buttons.erase("community_servers_first_open")
	buttons.erase("community_servers_first_remove")
	for child in rows.get_children():
		child.queue_free()
	var entries: Array[Dictionary] = community_server_directory.entries()
	if entries.is_empty():
		var empty := Label.new()
		empty.text = "No saved servers yet. Add a loopback or secure remote address above."
		empty.add_theme_color_override("font_color", Color("#bed1b7"))
		rows.add_child(empty)
		return
	for index in entries.size():
		var server: Dictionary = entries[index]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 5)
		var address := Label.new()
		address.text = str(server.url)
		address.tooltip_text = address.text
		address.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		address.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		address.add_theme_color_override("font_color", Color("#e8ebd5"))
		row.add_child(address)
		var use_button := _make_dialog_button("Open", "CommunityServerOpen%d" % index)
		use_button.pressed.connect(_use_community_server.bind(str(server.url)))
		row.add_child(use_button)
		var remove_button := _make_dialog_button("Remove", "CommunityServerRemove%d" % index)
		remove_button.pressed.connect(_remove_community_server.bind(index))
		row.add_child(remove_button)
		rows.add_child(row)
		if index == 0:
			buttons["community_servers_first_open"] = use_button
			buttons["community_servers_first_remove"] = remove_button


func _remove_community_server(index: int) -> void:
	if community_server_directory.remove_server(index):
		var status: Label = buttons.get("community_servers_status")
		if status != null:
			status.text = "Saved address removed."
		_refresh_community_server_rows()


func _use_community_server(url: String) -> void:
	get_node("/root/GameState").pending_network_arena_url = url
	_clear_info_overlay()
	get_tree().change_scene_to_file(COMMUNITY_SERVERS_SCENE)


func _open_credits() -> void:
	_clear_info_overlay()
	var copy := VBoxContainer.new()
	copy.add_child(_dialog_title("CREDITS"))
	var details := Label.new()
	details.name = "CreditsDetails"
	details.text = "Anima Wilds is an original creature adventure maintained in this project.\n\nGame engine: Godot Engine 4.6.1.\n\nProject code, game data, original creature/world assets and audio live in this repository. Asset provenance and generation records are kept alongside the source files."
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.custom_minimum_size = Vector2(420.0, 150.0)
	details.add_theme_color_override("font_color", Color("#e8ebd5"))
	copy.add_child(details)
	_show_info_overlay(copy, "CloseCreditsButton")


func _open_settings() -> void:
	_clear_info_overlay()
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	content.add_child(_dialog_title("SETTINGS"))
	var description := Label.new()
	description.text = "Adjust the sound mix or remap keyboard and gamepad controls. Bindings are saved locally."
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.custom_minimum_size = Vector2(420.0, 32.0)
	content.add_child(description)
	var sound_button := _make_dialog_button("Sound mixer", "OpenSoundSettingsButton")
	sound_button.pressed.connect(_open_sound_settings)
	content.add_child(sound_button)
	var controls_button := _make_dialog_button("Keyboard + gamepad controls", "OpenControlSettingsButton")
	controls_button.pressed.connect(_open_control_settings)
	content.add_child(controls_button)
	_show_info_overlay(content, "CloseSettingsButton")
	buttons["settings_sound"] = sound_button
	buttons["settings_controls"] = controls_button


func _open_sound_settings() -> void:
	_clear_info_overlay()
	get_node("/root/AudioSettings").toggle_panel()


func _open_control_settings() -> void:
	_clear_info_overlay()
	remap_action_pending = ""
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 4)
	content.add_child(_dialog_title("KEYBOARD + GAMEPAD"))
	var controls_settings: Node = get_node("/root/ControlSettings")
	var scroll := ScrollContainer.new()
	scroll.name = "ControlSettingsScroll"
	scroll.custom_minimum_size = Vector2(430.0, 190.0)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(scroll)
	var rows := VBoxContainer.new()
	rows.name = "ControlSettingsRows"
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	for action in controls_settings.all_actions():
		var row := HBoxContainer.new()
		var label := Label.new()
		label.text = controls_settings.label_for(action)
		label.custom_minimum_size = Vector2(132.0, 0.0)
		label.add_theme_font_size_override("font_size", 9)
		row.add_child(label)
		var binding := Button.new()
		binding.name = "Binding_%s" % action
		binding.text = controls_settings.binding_summary(action)
		binding.custom_minimum_size = Vector2(260.0, 22.0)
		binding.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		binding.add_theme_font_size_override("font_size", 8)
		binding.pressed.connect(_begin_control_remap.bind(action))
		row.add_child(binding)
		rows.add_child(row)
	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	var reset_button := _make_dialog_button("Reset defaults", "ResetControlSettingsButton")
	reset_button.pressed.connect(_reset_control_settings)
	footer.add_child(reset_button)
	var back_button := _make_dialog_button("Back", "BackControlSettingsButton")
	back_button.pressed.connect(_open_settings)
	footer.add_child(back_button)
	content.add_child(footer)
	var status := Label.new()
	status.name = "ControlSettingsStatus"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size", 9)
	status.add_theme_color_override("font_color", Color("#d8e9cf"))
	content.add_child(status)
	_show_info_overlay(content, "")
	buttons["settings_controls_rows"] = rows
	buttons["settings_controls_status"] = status
	buttons["settings_controls_reset"] = reset_button
	buttons["settings_controls_back"] = back_button


func _begin_control_remap(action: String) -> void:
	remap_action_pending = action
	var rows: VBoxContainer = buttons.get("settings_controls_rows")
	if rows == null:
		return
	var binding: Button = rows.find_child("Binding_%s" % action, true, false)
	if binding != null:
		binding.text = "PRESS INPUT (Esc cancels)"


func _reset_control_settings() -> void:
	get_node("/root/ControlSettings").reset_defaults()
	remap_action_pending = ""
	_open_control_settings()


func _input(event: InputEvent) -> void:
	if remap_action_pending.is_empty():
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		var canceled_action := remap_action_pending
		remap_action_pending = ""
		_refresh_control_binding(canceled_action)
		get_viewport().set_input_as_handled()
		return
	var axis_input := event is InputEventJoypadMotion and absf(event.axis_value) >= 0.65
	if not ((event is InputEventKey and event.pressed and not event.echo) or (event is InputEventJoypadButton and event.pressed) or axis_input):
		return
	var action := remap_action_pending
	if get_node("/root/ControlSettings").remap_action(action, event):
		remap_action_pending = ""
		_refresh_control_binding(action)
		var status: Label = buttons.get("settings_controls_status")
		if status != null:
			status.text = "Binding saved on this computer."
		get_viewport().set_input_as_handled()
	else:
		var status: Label = buttons.get("settings_controls_status")
		if status != null:
			status.text = "That input is unavailable or already assigned."


func _refresh_control_binding(action: String) -> void:
	var rows: VBoxContainer = buttons.get("settings_controls_rows")
	if rows == null:
		return
	var binding: Button = rows.find_child("Binding_%s" % action, true, false)
	if binding != null:
		binding.text = get_node("/root/ControlSettings").binding_summary(action)


func _open_support() -> void:
	_clear_info_overlay()
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 6)
	content.add_child(_dialog_title("SUPPORT ANIMA WILDS"))
	var instructions := Label.new()
	instructions.text = "Share a note with the project team. Your feedback is saved locally on this computer; no account or network service is required."
	instructions.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	instructions.custom_minimum_size = Vector2(420.0, 36.0)
	instructions.add_theme_color_override("font_color", Color("#e8ebd5"))
	content.add_child(instructions)
	feedback_input = TextEdit.new()
	feedback_input.name = "FeedbackInput"
	feedback_input.placeholder_text = "Bug report, idea or message"
	feedback_input.custom_minimum_size = Vector2(420.0, 96.0)
	content.add_child(feedback_input)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	var save_button := _make_dialog_button("Save feedback", "SaveFeedbackButton")
	save_button.pressed.connect(_save_feedback)
	actions.add_child(save_button)
	var close_button := _make_dialog_button("Close", "CloseSupportButton")
	close_button.pressed.connect(_clear_info_overlay)
	actions.add_child(close_button)
	feedback_status = Label.new()
	feedback_status.name = "FeedbackStatus"
	feedback_status.add_theme_color_override("font_color", Color("#d8e9cf"))
	content.add_child(actions)
	content.add_child(feedback_status)
	_show_info_overlay(content, "")
	buttons["support_save"] = save_button
	buttons["support_close"] = close_button
	buttons["support_input"] = feedback_input
	buttons["support_status"] = feedback_status


func _dialog_title(caption: String) -> Label:
	var title := Label.new()
	title.text = caption
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color("#f1d89c"))
	return title


func _make_dialog_button(caption: String, node_name: String) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = caption
	button.custom_minimum_size = Vector2(110.0, 28.0)
	button.add_theme_stylebox_override("normal", _make_panel_style(Color("#1d3b30"), Color("#789c80")))
	button.add_theme_stylebox_override("hover", _make_panel_style(Color("#d8e9cf"), Color("#f0d69b")))
	return button


func _show_info_overlay(content: Control, close_name: String) -> void:
	info_overlay = Control.new()
	info_overlay.name = "MenuInfoOverlay"
	info_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	info_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	var shade := ColorRect.new()
	shade.color = Color(0.01, 0.025, 0.02, 0.84)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	info_overlay.add_child(shade)
	var panel := PanelContainer.new()
	panel.name = "MenuInfoPanel"
	panel.position = Vector2(82.0, 38.0)
	panel.size = Vector2(476.0, 284.0)
	panel.add_theme_stylebox_override("panel", _make_panel_style(Color("#123329"), Color("#a1c292")))
	info_overlay.add_child(panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 8)
	panel.add_child(margin)
	margin.add_child(content)
	if not close_name.is_empty():
		var close_button := _make_dialog_button("Close", close_name)
		close_button.pressed.connect(_clear_info_overlay)
		content.add_child(close_button)
		buttons["credits_close"] = close_button
	add_child(info_overlay)


func _save_feedback() -> void:
	var message := feedback_input.text.strip_edges() if feedback_input != null else ""
	if message.is_empty():
		if feedback_status != null:
			feedback_status.text = "Write a note before saving."
		return
	var directory := "user://community/feedback"
	var absolute_directory := ProjectSettings.globalize_path(directory)
	var directory_error := DirAccess.make_dir_recursive_absolute(absolute_directory)
	if directory_error != OK:
		feedback_status.text = "Could not create the local feedback folder."
		return
	var timestamp := str(Time.get_unix_time_from_system())
	last_feedback_path = "%s/anima-wilds-feedback-%s.txt" % [directory, timestamp]
	var file := FileAccess.open(last_feedback_path, FileAccess.WRITE)
	if file == null:
		feedback_status.text = "Could not save feedback locally."
		last_feedback_path = ""
		return
	file.store_string("Anima Wilds feedback\n%s\n" % message)
	file.close()
	feedback_status.text = "Saved locally: %s" % last_feedback_path


func _clear_info_overlay() -> void:
	if is_instance_valid(info_overlay):
		info_overlay.queue_free()
	info_overlay = null
	feedback_input = null
	feedback_status = null
	for key in ["credits_close", "support_save", "support_close", "support_input", "support_status", "new_world_confirm", "new_world_cancel", "community_servers_save", "community_servers_address", "community_servers_status", "community_servers_rows", "community_servers_close", "community_servers_first_open", "community_servers_first_remove", "settings_sound", "settings_controls", "settings_controls_rows", "settings_controls_status", "settings_controls_reset", "settings_controls_back"]:
		buttons.erase(key)
	community_server_directory = null
	remap_action_pending = ""


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE and is_instance_valid(info_overlay):
		_clear_info_overlay()
		get_viewport().set_input_as_handled()
