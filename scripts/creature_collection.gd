extends Control

const MAIN_MENU_SCENE := "res://scenes/main_menu.tscn"
const ROSTER_PATH := "res://content/arena_roster.json"
const BACKGROUND_TEXTURE := "res://assets/backgrounds/mosslight-grove-background.png"
const ProfileStoreScript := preload("res://scripts/profile_store.gd")

var roster: Array = []
var evolutions: Dictionary = {}
var profile_store
var creature_buttons: Dictionary = {}
var selected_creature: Dictionary = {}
var detail_title: Label
var detail_image: TextureRect
var detail_stats: Label
var detail_evolution: Label
var use_button: Button


func _ready() -> void:
	anchors_preset = Control.PRESET_FULL_RECT
	get_node("/root/AudioSettings").stop_ambience_track()
	get_node("/root/AudioSettings").play_music_track("res://assets/audio/mosslight_theme.wav", -12.0)
	profile_store = ProfileStoreScript.new()
	_load_catalog()
	_build_view()
	var current_id := str(get_node("/root/GameState").selected_creature_id)
	_select_creature(current_id if _find_creature(current_id) != null else str(roster[0].id))


func _load_catalog() -> void:
	var file := FileAccess.open(ROSTER_PATH, FileAccess.READ)
	assert(file != null, "creature collection requires the authored roster catalog")
	var data: Variant = JSON.parse_string(file.get_as_text())
	assert(data is Dictionary and data.get("fighters", []) is Array, "creature roster catalog must be valid")
	roster = data.fighters
	for item in data.get("evolutions", []):
		evolutions[str(item.species_id)] = item


func _build_view() -> void:
	var backdrop := TextureRect.new()
	backdrop.texture = load(BACKGROUND_TEXTURE)
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	backdrop.stretch_mode = TextureRect.STRETCH_SCALE
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	var shade := ColorRect.new()
	shade.color = Color(0.025, 0.045, 0.045, 0.72)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var title := Label.new()
	title.text = "WILD COMPANY"
	title.position = Vector2(30.0, 16.0)
	title.size = Vector2(330.0, 38.0)
	title.add_theme_font_size_override("font_size", 25)
	title.add_theme_color_override("font_color", Color("#f1d89c"))
	add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Four known species · living records"
	subtitle.position = Vector2(32.0, 52.0)
	subtitle.size = Vector2(360.0, 20.0)
	subtitle.add_theme_font_size_override("font_size", 10)
	subtitle.add_theme_color_override("font_color", Color("#d8e9cf"))
	add_child(subtitle)
	var list_card := _panel(Vector2(28.0, 83.0), Vector2(235.0, 258.0))
	list_card.name = "CollectionRoster"
	add_child(list_card)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
	list_card.add_child(list)
	for creature in roster:
		var row := Button.new()
		row.name = "Creature_%s" % str(creature.id)
		row.custom_minimum_size = Vector2(207.0, 50.0)
		row.text = "%s\n%s  ·  %s" % [_short_name(str(creature.id)), str(creature.element_id).to_upper(), str(creature.class_id).to_upper()]
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.add_theme_font_size_override("font_size", 10)
		row.add_theme_color_override("font_color", Color("#f2eddc"))
		row.add_theme_stylebox_override("normal", _style(Color("#1d3b30"), Color("#789c80")))
		row.add_theme_stylebox_override("hover", _style(Color("#d8e9cf"), Color("#f0d69b")))
		row.pressed.connect(_select_creature.bind(str(creature.id)))
		list.add_child(row)
		creature_buttons[str(creature.id)] = row
	var detail_card := _panel(Vector2(275.0, 83.0), Vector2(337.0, 258.0))
	detail_card.name = "CreatureRecord"
	add_child(detail_card)
	var detail := Control.new()
	detail.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	detail_card.add_child(detail)
	detail_title = Label.new()
	detail_title.position = Vector2(12.0, 3.0)
	detail_title.size = Vector2(306.0, 28.0)
	detail_title.add_theme_font_size_override("font_size", 15)
	detail_title.add_theme_color_override("font_color", Color("#f1d89c"))
	detail.add_child(detail_title)
	detail_image = TextureRect.new()
	detail_image.position = Vector2(12.0, 37.0)
	detail_image.size = Vector2(146.0, 126.0)
	detail_image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	detail_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	detail_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	detail.add_child(detail_image)
	detail_stats = Label.new()
	detail_stats.position = Vector2(166.0, 39.0)
	detail_stats.size = Vector2(150.0, 112.0)
	detail_stats.add_theme_font_size_override("font_size", 10)
	detail_stats.add_theme_color_override("font_color", Color("#e8ebd5"))
	detail.add_child(detail_stats)
	detail_evolution = Label.new()
	detail_evolution.position = Vector2(12.0, 168.0)
	detail_evolution.size = Vector2(304.0, 31.0)
	detail_evolution.add_theme_font_size_override("font_size", 10)
	detail_evolution.add_theme_color_override("font_color", Color("#d8e9cf"))
	detail.add_child(detail_evolution)
	use_button = Button.new()
	use_button.position = Vector2(12.0, 210.0)
	use_button.size = Vector2(187.0, 32.0)
	use_button.text = "USE THIS CREATURE"
	use_button.add_theme_font_size_override("font_size", 10)
	use_button.add_theme_color_override("font_color", Color("#f2eddc"))
	use_button.add_theme_stylebox_override("normal", _style(Color("#355c46"), Color("#bdd39d")))
	use_button.pressed.connect(_apply_selection)
	detail.add_child(use_button)
	var back := Button.new()
	back.position = Vector2(208.0, 210.0)
	back.size = Vector2(108.0, 32.0)
	back.text = "MAIN MENU"
	back.add_theme_font_size_override("font_size", 10)
	back.pressed.connect(_return_to_menu)
	detail.add_child(back)
	use_button.call_deferred("grab_focus")


func _select_creature(creature_id: String) -> void:
	var creature: Variant = _find_creature(creature_id)
	if creature == null:
		return
	selected_creature = creature
	var progress: Dictionary = profile_store.get_progress(creature_id)
	var evolution: Dictionary = evolutions.get(creature_id, {})
	detail_title.text = str(creature.title)
	detail_image.texture = load(str(creature.texture))
	detail_stats.text = "LEVEL  %d\nXP  %d total\nNEXT  %d XP\n\nMATCHES  %d\nWINS  %d" % [int(progress.level), int(progress.xp_total), profile_store.xp_to_next(int(progress.level)), int(progress.matches), int(progress.wins)]
	if evolution.is_empty():
		detail_evolution.text = "No evolution record in this roster version."
	else:
		var level_needed := int(evolution.get("level", 0))
		var unlocked := int(progress.level) >= level_needed
		detail_evolution.text = "%s  ·  %s at level %d" % ["EVOLUTION READY" if unlocked else "EVOLUTION PATH", str(evolution.get("name", "Unknown")), level_needed]
	for id in creature_buttons:
		creature_buttons[id].set_pressed_no_signal(false)
	use_button.text = "CURRENT CREATURE" if str(get_node("/root/GameState").selected_creature_id) == creature_id else "USE THIS CREATURE"


func _apply_selection() -> void:
	get_node("/root/GameState").selected_creature_id = str(selected_creature.id)
	use_button.text = "CURRENT CREATURE"


func _return_to_menu() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)


func _find_creature(creature_id: String) -> Variant:
	for creature in roster:
		if str(creature.id) == creature_id:
			return creature
	return null


func _short_name(creature_id: String) -> String:
	return creature_id.replace("_", " ").capitalize()


func _panel(position_value: Vector2, size_value: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.position = position_value
	panel.size = size_value
	panel.add_theme_stylebox_override("panel", _style(Color(0.025, 0.09, 0.075, 0.92), Color("#a1c292")))
	return panel


func _style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	style.content_margin_left = 9.0
	style.content_margin_right = 9.0
	style.content_margin_top = 7.0
	style.content_margin_bottom = 7.0
	return style


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		_return_to_menu()
