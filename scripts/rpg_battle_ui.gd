extends Control

const BattleScript := preload("res://scripts/rpg_battle.gd")
const BattleLedgerScript := preload("res://scripts/rpg_battle_ledger.gd")
const ProfileStoreScript := preload("res://scripts/profile_store.gd")
const MAIN_MENU_SCENE := "res://scenes/main_menu.tscn"
const BACKGROUND_TEXTURE := "res://assets/backgrounds/mosslight-grove-background.png"
const ROSTER_PATH := "res://content/arena_roster.json"
const ENVIRONMENTS_PATH := "res://content/rpg_environments.json"
const AI_DELAY := 0.16
const DEFAULT_BLUE := ["ember_fox", "moss_badger", "river_otter", "amber_beetle"]
const DEFAULT_RED := ["amber_beetle", "river_otter", "moss_badger", "ember_fox"]

var roster: Array[Dictionary] = []
var environments: Array[Dictionary] = []
var team_size := 4
var blue_selectors: Array[OptionButton] = []
var red_selectors: Array[OptionButton] = []
var size_buttons: Dictionary = {}
var content_root: Control
var battle: RefCounted
var battle_ledger: RefCounted
var profile_store: RefCounted
var blue_team_species: Array[String] = []
var unit_buttons: Dictionary = {}
var unit_labels: Dictionary = {}
var action_buttons: Dictionary = {}
var synergy_picker: OptionButton
var state_label: Label
var initiative_label: Label
var result_label: Label
var return_button: Button
var setup_mode := true
var ai_busy := false
var result_recorded := false
var selected_action := ""
var selected_synergy_id := ""
var selected_partner_id := ""


func _ready() -> void:
	anchors_preset = Control.PRESET_FULL_RECT
	_load_catalogs()
	battle_ledger = BattleLedgerScript.new()
	profile_store = ProfileStoreScript.new()
	get_node("/root/AudioSettings").stop_ambience_track()
	get_node("/root/AudioSettings").play_music_track("res://assets/audio/music_arena_crystal_trial.wav", -12.0)
	_build_shell()
	_show_setup()


func _load_catalogs() -> void:
	var roster_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ROSTER_PATH))
	var environment_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ENVIRONMENTS_PATH))
	for fighter in roster_data.get("fighters", []):
		roster.append(fighter)
	for field in environment_data.get("environments", []):
		environments.append(field)
	assert(roster.size() >= 4 and not environments.is_empty(), "tactical setup requires the authored roster and environment catalog")


func _build_shell() -> void:
	var backdrop := TextureRect.new()
	backdrop.name = "MosslightBackdrop"
	backdrop.texture = load(BACKGROUND_TEXTURE)
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	backdrop.stretch_mode = TextureRect.STRETCH_SCALE
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.035, 0.032, 0.72)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var title := Label.new()
	title.name = "ScreenTitle"
	title.text = "WILD TACTICS"
	title.position = Vector2(24.0, 13.0)
	title.size = Vector2(400.0, 34.0)
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color("#f1d89c"))
	add_child(title)
	var back := _make_button(self, "MAIN MENU  ·  ESC", Vector2(490.0, 14.0), Vector2(136.0, 28.0), 9)
	back.name = "MainMenuButton"
	back.pressed.connect(_return_to_menu)
	content_root = Control.new()
	content_root.name = "ContentRoot"
	content_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(content_root)


func _show_setup() -> void:
	setup_mode = true
	unit_buttons.clear()
	unit_labels.clear()
	action_buttons.clear()
	_clear_content()
	var card := _make_panel(content_root, "TeamSetup", Rect2(18.0, 60.0, 604.0, 282.0))
	_add_heading(card, "TEAM BLUE  ·  YOU", Vector2(15.0, 12.0), Vector2(270.0, 22.0))
	_add_heading(card, "TEAM RED  ·  TACTICAL AI", Vector2(316.0, 12.0), Vector2(270.0, 22.0))
	blue_selectors.clear()
	red_selectors.clear()
	for index in range(4):
		var blue := _make_roster_selector(card, Vector2(13.0, 39.0 + index * 27.0), DEFAULT_BLUE[index])
		blue.name = "BlueCreatureSlot%d" % index
		blue.item_selected.connect(_refresh_setup_options)
		blue_selectors.append(blue)
		var red := _make_roster_selector(card, Vector2(314.0, 39.0 + index * 27.0), DEFAULT_RED[index])
		red.name = "RedCreatureSlot%d" % index
		red.item_selected.connect(_refresh_setup_options)
		red_selectors.append(red)
	_add_heading(card, "TEAM SIZE", Vector2(15.0, 159.0), Vector2(84.0, 24.0), 10)
	size_buttons.clear()
	for size in range(1, 5):
		var size_button := _make_button(card, "%dv%d" % [size, size], Vector2(94.0 + (size - 1) * 43.0, 159.0), Vector2(39.0, 27.0), 10)
		size_button.toggle_mode = true
		size_button.button_pressed = size == team_size
		size_button.pressed.connect(_set_team_size.bind(size))
		size_buttons[size] = size_button
	_add_heading(card, "FIELD", Vector2(277.0, 159.0), Vector2(68.0, 24.0), 10)
	var field_picker := OptionButton.new()
	field_picker.name = "EnvironmentSelect"
	field_picker.position = Vector2(340.0, 157.0)
	field_picker.size = Vector2(126.0, 29.0)
	field_picker.add_theme_font_size_override("font_size", 9)
	for field_index in range(environments.size()):
		field_picker.add_item(str(environments[field_index].name))
		field_picker.set_item_metadata(field_index, str(environments[field_index].id))
		if str(environments[field_index].id) == "mosslight_grove":
			field_picker.select(field_index)
	card.add_child(field_picker)
	var start := _make_button(card, "BEGIN", Vector2(475.0, 157.0), Vector2(111.0, 29.0), 9)
	start.name = "StartBattleButton"
	start.pressed.connect(_start_battle.bind(field_picker))
	var hint := _add_heading(card, "Choose up to four unique creatures for each side. Red uses deterministic tactical AI.", Vector2(15.0, 203.0), Vector2(565.0, 22.0), 9)
	hint.add_theme_color_override("font_color", Color("#d8e9cf"))
	var controls := _add_heading(card, "Keyboard / controller: focus a legal action, then focus a lit creature. Escape returns to menu.", Vector2(15.0, 226.0), Vector2(565.0, 20.0), 8)
	controls.add_theme_color_override("font_color", Color("#b8c8b0"))
	_refresh_setup_options()
	if not size_buttons.is_empty():
		size_buttons[team_size].call_deferred("grab_focus")


func _make_roster_selector(parent: Control, position: Vector2, selected_species: String) -> OptionButton:
	var selector := OptionButton.new()
	selector.position = position
	selector.size = Vector2(270.0, 24.0)
	selector.add_theme_font_size_override("font_size", 9)
	for index in range(roster.size()):
		var fighter: Dictionary = roster[index]
		selector.add_item(_species_name(str(fighter.id)))
		selector.set_item_metadata(index, str(fighter.id))
		if str(fighter.id) == selected_species:
			selector.select(index)
	parent.add_child(selector)
	return selector


func _refresh_setup_options() -> void:
	for selectors in [blue_selectors, red_selectors]:
		for slot in range(selectors.size()):
			var selector: OptionButton = selectors[slot]
			selector.disabled = slot >= team_size
			for species_index in range(roster.size()):
				var species_id := str(selector.get_item_metadata(species_index))
				var duplicate := false
				if slot < team_size:
					for other_slot in range(team_size):
						if other_slot != slot and str(selectors[other_slot].get_item_metadata(selectors[other_slot].selected)) == species_id:
							duplicate = true
				selector.set_item_disabled(species_index, duplicate)


func _set_team_size(size: int) -> void:
	team_size = clampi(size, 1, 4)
	for button_size in size_buttons:
		size_buttons[button_size].button_pressed = int(button_size) == team_size
	_refresh_setup_options()


func _start_battle(field_picker: OptionButton) -> void:
	var blue_team := _selected_team(blue_selectors)
	var red_team := _selected_team(red_selectors)
	if blue_team.size() != team_size or red_team.size() != team_size:
		return
	var field_id := str(field_picker.get_item_metadata(field_picker.selected))
	battle = BattleScript.new(1)
	blue_team_species = blue_team.duplicate()
	result_recorded = false
	set_meta("earned_profile_xp", 0)
	battle.start_match(team_size, blue_team, red_team, field_id)
	setup_mode = false
	selected_action = ""
	selected_synergy_id = ""
	selected_partner_id = ""
	_build_battle_view(field_id)
	_refresh_battle_view()
	_schedule_ai_if_needed()


func _selected_team(selectors: Array[OptionButton]) -> Array[String]:
	var team: Array[String] = []
	for slot in range(team_size):
		team.append(str(selectors[slot].get_item_metadata(selectors[slot].selected)))
	return team


func _build_battle_view(field_id: String) -> void:
	_clear_content()
	var field_name := _environment_name(field_id)
	_add_heading(content_root, "ROUND 1  ·  %s" % field_name.to_upper(), Vector2(20.0, 53.0), Vector2(420.0, 24.0), 11)
	var blue_panel := _make_panel(content_root, "BlueFormation", Rect2(12.0, 79.0, 188.0, 160.0))
	var red_panel := _make_panel(content_root, "RedFormation", Rect2(440.0, 79.0, 188.0, 160.0))
	_add_heading(blue_panel, "BLUE  ·  PLAYER", Vector2(7.0, 4.0), Vector2(170.0, 18.0), 9)
	_add_heading(red_panel, "RED  ·  CPU", Vector2(7.0, 4.0), Vector2(170.0, 18.0), 9)
	for unit_id in battle.combatants:
		var unit: Dictionary = battle.combatants[unit_id]
		var side_x := 7.0 if str(unit.team_id) == "blue" else 7.0
		var panel: Control = blue_panel if str(unit.team_id) == "blue" else red_panel
		var slot := int(unit.formation_slot)
		var card_button := _make_button(panel, "", Vector2(side_x + (slot % 2) * 87.0, 25.0 + (slot / 2) * 63.0), Vector2(82.0, 58.0), 8)
		card_button.name = "Unit_%s" % str(unit_id).replace(":", "_")
		var portrait := TextureRect.new()
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.custom_minimum_size = Vector2.ZERO
		portrait.texture = load(_species_texture(str(unit.species_id)))
		portrait.position = Vector2(2.0, 3.0)
		portrait.size = Vector2(33.0, 50.0)
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_button.add_child(portrait)
		var unit_label := Label.new()
		unit_label.position = Vector2(36.0, 3.0)
		unit_label.size = Vector2(43.0, 51.0)
		unit_label.add_theme_font_size_override("font_size", 7)
		unit_label.add_theme_color_override("font_color", Color("#f3f0df"))
		unit_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		unit_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		unit_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_button.add_child(unit_label)
		card_button.pressed.connect(_on_unit_card_pressed.bind(str(unit_id)))
		unit_buttons[str(unit_id)] = card_button
		unit_labels[str(unit_id)] = unit_label
	var center := _make_panel(content_root, "InitiativePanel", Rect2(208.0, 79.0, 224.0, 160.0))
	_add_heading(center, "INITIATIVE  ·  2×2 FORMATION", Vector2(8.0, 5.0), Vector2(210.0, 18.0), 9)
	initiative_label = Label.new()
	initiative_label.name = "InitiativeOrder"
	initiative_label.position = Vector2(9.0, 27.0)
	initiative_label.size = Vector2(207.0, 126.0)
	initiative_label.add_theme_font_size_override("font_size", 9)
	initiative_label.add_theme_color_override("font_color", Color("#e8ebd5"))
	initiative_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	center.add_child(initiative_label)
	var action_panel := _make_panel(content_root, "ActionPanel", Rect2(12.0, 247.0, 616.0, 99.0))
	var actions := ["strike", "guard", "protect", "heal", "swap", "synergy", "pass"]
	var captions := ["STRIKE", "GUARD", "PROTECT", "HEAL", "SWAP", "SYNERGY", "PASS"]
	for index in range(actions.size()):
		var action_id := str(actions[index])
		var button := _make_button(action_panel, str(captions[index]), Vector2(8.0 + index * 86.0, 7.0), Vector2(80.0, 27.0), 8)
		button.name = "Action_%s" % action_id.capitalize()
		button.pressed.connect(_on_action_requested.bind(action_id))
		action_buttons[action_id] = button
	synergy_picker = OptionButton.new()
	synergy_picker.name = "SynergyRecipeSelect"
	synergy_picker.position = Vector2(9.0, 39.0)
	synergy_picker.size = Vector2(205.0, 23.0)
	synergy_picker.add_theme_font_size_override("font_size", 8)
	action_panel.add_child(synergy_picker)
	state_label = Label.new()
	state_label.name = "BattleState"
	state_label.position = Vector2(221.0, 39.0)
	state_label.size = Vector2(377.0, 23.0)
	state_label.add_theme_font_size_override("font_size", 9)
	state_label.add_theme_color_override("font_color", Color("#f1d89c"))
	state_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	action_panel.add_child(state_label)
	result_label = _add_heading(action_panel, "", Vector2(221.0, 64.0), Vector2(218.0, 20.0), 10)
	return_button = _make_button(action_panel, "MENU", Vector2(506.0, 61.0), Vector2(92.0, 25.0), 8)
	return_button.name = "BattleReturnButton"
	return_button.visible = false
	return_button.pressed.connect(_return_to_menu)
	var restart_button := _make_button(action_panel, "TEAM SETUP", Vector2(406.0, 61.0), Vector2(94.0, 25.0), 8)
	restart_button.name = "BattleSetupButton"
	restart_button.visible = false
	restart_button.pressed.connect(_show_setup)
	set_meta("restart_button", restart_button)
	var hint := _add_heading(action_panel, "Select an action, then a lit target. Controller focus navigation is supported.", Vector2(8.0, 67.0), Vector2(390.0, 17.0), 7)
	hint.add_theme_color_override("font_color", Color("#bdc9b2"))


func _refresh_battle_view() -> void:
	if battle == null:
		return
	if battle.result.finished:
		_record_battle_progress()
	var actor_id := str(battle.current_actor_id())
	var actor: Dictionary = battle.combatants.get(actor_id, {})
	var player_turn: bool = not actor.is_empty() and str(actor.get("team_id", "")) == "blue" and not bool(battle.result.finished)
	var legal_targets: Array[String] = []
	if player_turn and not selected_action.is_empty():
		legal_targets = battle.legal_targets(actor_id, selected_action, selected_synergy_id)
		if selected_action == "heal":
			var healable_targets: Array[String] = []
			for target_id in legal_targets:
				if int(battle.combatants[target_id].hp) < int(battle.combatants[target_id].max_hp):
					healable_targets.append(target_id)
			legal_targets = healable_targets
	for unit_id in unit_buttons:
		var unit: Dictionary = battle.combatants[unit_id]
		var card_button: Button = unit_buttons[unit_id]
		var status_text := ""
		for status in unit.statuses:
			status_text += " %s:%d" % [str(status.id).to_upper(), int(status.remaining)]
		unit_labels[str(unit_id)].text = "%s\nHP %d\nE%d %s" % [_species_name(str(unit.species_id)), int(unit.hp), int(unit.energy), status_text.strip_edges()]
		card_button.disabled = int(unit.hp) <= 0 or not player_turn or selected_action.is_empty() or not legal_targets.has(str(unit_id))
		var fill := Color("#6d4b36") if str(unit.team_id) == "red" else Color("#315342")
		var border := Color("#f1d89c") if str(unit_id) == actor_id else Color("#81957c")
		if not selected_action.is_empty() and legal_targets.has(str(unit_id)):
			border = Color("#87d4aa")
		card_button.add_theme_stylebox_override("normal", _panel_style(fill, border))
		card_button.add_theme_stylebox_override("hover", _panel_style(fill.lightened(0.18), Color("#f1d89c")))
		card_button.add_theme_stylebox_override("disabled", _panel_style(Color("#262e2a"), Color("#4b5a4e")))
	initiative_label.text = _format_initiative(actor_id)
	var field_id := str(battle.environment.get("id", ""))
	var heading: Label = content_root.get_child(0) if content_root.get_child_count() > 0 and content_root.get_child(0) is Label else null
	if heading != null:
		heading.text = "ROUND %d  ·  %s" % [int(battle.round_number), _environment_name(field_id).to_upper()]
	if state_label != null:
		state_label.text = _battle_prompt(actor_id, player_turn)
	var options: Array[Dictionary] = []
	if player_turn:
		options = battle.available_synergies(actor_id)
	synergy_picker.clear()
	for index in range(options.size()):
		var recipe: Dictionary = options[index]
		synergy_picker.add_item("%s · %s" % [str(recipe.name), _species_name(str(battle.combatants[str(recipe.partner_id)].species_id))])
		synergy_picker.set_item_metadata(index, {"id": str(recipe.id), "partner_id": str(recipe.partner_id)})
	synergy_picker.disabled = not player_turn or options.is_empty()
	if not selected_synergy_id.is_empty():
		for index in range(synergy_picker.item_count):
			var meta: Dictionary = synergy_picker.get_item_metadata(index)
			if str(meta.id) == selected_synergy_id and str(meta.partner_id) == selected_partner_id:
				synergy_picker.select(index)
	for action_id in action_buttons:
		var button: Button = action_buttons[action_id]
		button.disabled = not player_turn
		if player_turn:
			if action_id == "strike" or action_id == "protect" or action_id == "swap":
				button.disabled = battle.legal_targets(actor_id, action_id).is_empty()
			elif action_id == "heal":
				button.disabled = not _has_healable_target(actor_id)
			elif action_id == "synergy":
				button.disabled = options.is_empty()
			button.add_theme_stylebox_override("normal", _panel_style(Color("#6b592f") if action_id == selected_action else Color("#1d3b30"), Color("#f1d89c") if action_id == selected_action else Color("#789c80")))
	if battle.result.finished:
		selected_action = ""
		selected_synergy_id = ""
		result_label.text = "%s WINS · +%d ACTIVE XP" % [str(battle.result.winner).to_upper(), int(get_meta("earned_profile_xp", 0))]
		return_button.visible = true
		get_meta("restart_button").visible = true
		for button in action_buttons.values():
			button.disabled = true
		if not return_button.has_focus():
			return_button.grab_focus()
	elif player_turn and selected_action.is_empty() and not action_buttons.strike.disabled:
		if get_viewport().gui_get_focus_owner() not in action_buttons.values():
			action_buttons.strike.grab_focus()


func _record_battle_progress() -> void:
	if result_recorded or not battle.result.finished:
		return
	var active_units: Dictionary = {}
	for event in battle.history:
		var actor_id := str(event.get("actor", ""))
		if actor_id.begins_with("blue:"):
			active_units[actor_id] = true
		for participant_id in event.get("participants", []):
			if str(participant_id).begins_with("blue:"):
				active_units[str(participant_id)] = true
	var earned_xp := 0
	var player_won := str(battle.result.winner) == "blue"
	var ledger_result: Dictionary = battle_ledger.record_completed_match(battle.get_state())
	if not bool(ledger_result.get("ok", false)):
		push_warning("Could not save the tactical battle record: %s" % str(ledger_result.get("error", "unknown")))
		return
	var match_id := str(ledger_result.record.match_id)
	result_recorded = true
	set_meta("battle_match_id", match_id)
	for slot in range(blue_team_species.size()):
		var engaged := active_units.has("blue:%d" % slot)
		var reward: Dictionary = profile_store.record_match_once(match_id, blue_team_species[slot], player_won, engaged)
		earned_xp += int(reward.get("earned", 0))
	set_meta("earned_profile_xp", earned_xp)


func _format_initiative(actor_id: String) -> String:
	var active_name := _species_name(str(battle.combatants[actor_id].species_id)) if battle.combatants.has(actor_id) else "battle complete"
	var lines: PackedStringArray = ["Current: %s" % active_name, "Speed order:"]
	for index in range(0, battle.initiative.size(), 2):
		var row: PackedStringArray = []
		for column in range(index, mini(index + 2, battle.initiative.size())):
			var unit_id: String = battle.initiative[column]
			var unit: Dictionary = battle.combatants[unit_id]
			var marker := "▶" if str(unit_id) == actor_id else "·"
			var side := "B" if str(unit.team_id) == "blue" else "R"
			row.append("%s%s %s %d" % [marker, side, _species_name(str(unit.species_id)).split(" ")[0], int(unit.speed)])
		lines.append("%-21s %s" % [row[0], row[1] if row.size() > 1 else ""])
	return "\n".join(lines)


func _battle_prompt(actor_id: String, player_turn: bool) -> String:
	if battle.result.finished:
		return "Battle ended · %s" % str(battle.result.reason).replace("_", " ")
	if not player_turn:
		return "Red team is choosing its next move…"
	if not selected_action.is_empty():
		return "Choose a lit target for %s" % selected_action.to_upper()
	return "%s is active · choose an action" % _species_name(str(battle.combatants[actor_id].species_id))


func _on_action_requested(action_id: String) -> void:
	if battle == null or battle.result.finished:
		return
	var actor_id := str(battle.current_actor_id())
	if actor_id.is_empty() or not actor_id.begins_with("blue:"):
		return
	selected_action = action_id
	selected_synergy_id = ""
	selected_partner_id = ""
	if action_id == "guard" or action_id == "pass":
		_submit_player_action(actor_id, action_id)
		return
	if action_id == "synergy":
		if synergy_picker.item_count == 0:
			state_label.text = "No legal partner has the required energy and charge."
			selected_action = ""
			return
		var selection: Dictionary = synergy_picker.get_item_metadata(synergy_picker.selected)
		selected_synergy_id = str(selection.id)
		selected_partner_id = str(selection.partner_id)
	var targets: Array[String] = battle.legal_targets(actor_id, action_id, selected_synergy_id)
	if action_id == "heal":
		var healable: Array[String] = []
		for target_id in targets:
			if int(battle.combatants[target_id].hp) < int(battle.combatants[target_id].max_hp):
				healable.append(target_id)
		targets = healable
	if targets.is_empty():
		state_label.text = "No legal target for this action."
		selected_action = ""
		return
	_refresh_battle_view()
	if not targets.is_empty():
		unit_buttons[targets[0]].grab_focus()


func _on_unit_card_pressed(unit_id: String) -> void:
	if battle == null or selected_action.is_empty():
		return
	var actor_id := str(battle.current_actor_id())
	var targets: Array[String] = battle.legal_targets(actor_id, selected_action, selected_synergy_id)
	if not targets.has(unit_id):
		return
	if selected_action == "heal" and int(battle.combatants[unit_id].hp) >= int(battle.combatants[unit_id].max_hp):
		state_label.text = "Choose a creature that has lost health."
		return
	_submit_player_action(actor_id, selected_action, unit_id, selected_synergy_id)


func _submit_player_action(actor_id: String, action_id: String, target_id: String = "", synergy_id: String = "") -> void:
	var response: Dictionary = battle.submit_action(actor_id, action_id, target_id, synergy_id)
	if not bool(response.get("ok", false)):
		state_label.text = "Action unavailable: %s" % str(response.get("error", "unknown"))
		return
	selected_action = ""
	selected_synergy_id = ""
	selected_partner_id = ""
	_refresh_battle_view()
	_schedule_ai_if_needed()


func _schedule_ai_if_needed() -> void:
	if ai_busy or battle == null or battle.result.finished:
		return
	var actor_id := str(battle.current_actor_id())
	if actor_id.begins_with("red:"):
		_run_ai_turn.call_deferred()


func _run_ai_turn() -> void:
	if ai_busy or battle == null or battle.result.finished:
		return
	ai_busy = true
	while not battle.result.finished and str(battle.current_actor_id()).begins_with("red:"):
		await get_tree().create_timer(AI_DELAY).timeout
		if not is_inside_tree() or battle == null:
			return
		var actor_id := str(battle.current_actor_id())
		if not actor_id.begins_with("red:"):
			break
		var move := _choose_ai_move(actor_id)
		var response: Dictionary = battle.submit_action(actor_id, str(move.action), str(move.get("target", "")), str(move.get("synergy_id", "")))
		assert(bool(response.get("ok", false)), "tactical AI must only submit legal actions: %s" % response)
		_refresh_battle_view()
	ai_busy = false
	_refresh_battle_view()
	_schedule_ai_if_needed()


func _choose_ai_move(actor_id: String) -> Dictionary:
	for recipe in battle.available_synergies(actor_id):
		var recipe_id := str(recipe.id)
		var targets: Array[String] = battle.legal_targets(actor_id, "synergy", recipe_id)
		if str(recipe.target_side) == "enemy" and not targets.is_empty():
			var target := _lowest_health_target(targets)
			return {"action": "synergy", "target": target, "synergy_id": recipe_id}
		if str(recipe.target_side) == "ally":
			for ally_id in targets:
				var ally: Dictionary = battle.combatants[ally_id]
				if int(ally.hp) < int(ally.max_hp) or int(ally.guard) == 0:
					return {"action": "synergy", "target": ally_id, "synergy_id": recipe_id}
	if int(battle.combatants[actor_id].heal_charges) > 0:
		var allies: Array[String] = battle.legal_targets(actor_id, "heal")
		for ally_id in allies:
			var ally: Dictionary = battle.combatants[ally_id]
			if int(ally.hp) < int(ally.max_hp) * 0.62:
				return {"action": "heal", "target": ally_id}
	var enemies: Array[String] = battle.legal_targets(actor_id, "strike")
	if not enemies.is_empty():
		return {"action": "strike", "target": _lowest_health_target(enemies)}
	for ally_id in battle.legal_targets(actor_id, "swap"):
		if int(battle.combatants[ally_id].formation_slot) < 2:
			return {"action": "swap", "target": ally_id}
	if int(battle.combatants[actor_id].hp) < 55 and int(battle.combatants[actor_id].guard) == 0:
		return {"action": "guard"}
	return {"action": "pass"}


func _lowest_health_target(targets: Array[String]) -> String:
	var chosen := targets[0]
	for target_id in targets:
		if int(battle.combatants[target_id].hp) < int(battle.combatants[chosen].hp):
			chosen = target_id
	return chosen


func _has_healable_target(actor_id: String) -> bool:
	if int(battle.combatants[actor_id].heal_charges) <= 0:
		return false
	for ally_id in battle.legal_targets(actor_id, "heal"):
		if int(battle.combatants[ally_id].hp) < int(battle.combatants[ally_id].max_hp):
			return true
	return false


func _make_button(parent: Control, caption: String, position: Vector2, size: Vector2, font_size: int) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = position
	button.size = size
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", Color("#f2eddc"))
	button.add_theme_color_override("font_hover_color", Color("#1c3026"))
	button.add_theme_stylebox_override("normal", _panel_style(Color("#1d3b30"), Color("#789c80")))
	button.add_theme_stylebox_override("hover", _panel_style(Color("#d8e9cf"), Color("#f0d69b")))
	button.add_theme_stylebox_override("pressed", _panel_style(Color("#385b46"), Color("#f0d69b")))
	parent.add_child(button)
	return button


func _make_panel(parent: Control, node_name: String, rect: Rect2) -> Panel:
	var panel := Panel.new()
	panel.name = node_name
	panel.position = rect.position
	panel.size = rect.size
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.025, 0.09, 0.075, 0.94), Color("#a1c292")))
	parent.add_child(panel)
	return panel


func _panel_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 5.0
	style.content_margin_right = 5.0
	style.content_margin_top = 3.0
	style.content_margin_bottom = 3.0
	return style


func _add_heading(parent: Control, text: String, position: Vector2, size: Vector2, font_size: int = 11) -> Label:
	var label := Label.new()
	label.text = text
	label.position = position
	label.size = size
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#f1d89c"))
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
	return label


func _clear_content() -> void:
	for child in content_root.get_children():
		content_root.remove_child(child)
		child.queue_free()


func _species_name(species_id: String) -> String:
	return species_id.replace("_", " ").capitalize()


func _species_texture(species_id: String) -> String:
	for fighter in roster:
		if str(fighter.id) == species_id:
			return str(fighter.texture)
	return ""


func _environment_name(environment_id: String) -> String:
	for field in environments:
		if str(field.id) == environment_id:
			return str(field.name)
	return environment_id


func _return_to_menu() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_return_to_menu()
