extends Control

const MENU_MUSIC := "res://assets/audio/music_menu_theme.wav"
const EXPLORATION_SCENE := "res://scenes/exploration.tscn"
const ARENA_SCENE := "res://scenes/arena.tscn"
const RPG_SCENE := "res://scenes/rpg_battle.tscn"
const GROUND_RACE_SCENE := "res://scenes/minigames/ground_race.tscn"
const MINIGAMES_HUB_SCENE := "res://scenes/minigames_hub.tscn"
const CREATURE_COLLECTION_SCENE := "res://scenes/creature_collection.tscn"
const BACKGROUND_TEXTURE := "res://assets/backgrounds/mosslight-grove-background.png"
const CREATURES := [
	{"name":"Ember Fox", "texture":"res://assets/creatures/ember_fox.png"},
	{"name":"Moss Badger", "texture":"res://assets/creatures/moss_badger.png"},
	{"name":"River Otter", "texture":"res://assets/creatures/river_otter.png"},
	{"name":"Amber Beetle", "texture":"res://assets/creatures/amber_beetle.png"},
]

var buttons: Dictionary = {}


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
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	menu_card.add_child(column)
	_add_menu_button(column, "Explore Mosslight", "explore", "ExploreButton")
	_add_menu_button(column, "Quick Arena", "arena", "ArenaButton")
	_add_menu_button(column, "Tactical RPG  ·  4×4", "rpg", "RpgButton")
	_add_menu_button(column, "Ground Race", "race", "GroundRaceButton")
	_add_menu_button(column, "Mini-games  ·  12 trails", "minigames", "MinigamesButton")
	_add_menu_button(column, "Sound Settings  ·  F2", "audio", "AudioButton")
	_add_menu_button(column, "Quit", "quit", "QuitButton")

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

func _add_menu_button(parent: VBoxContainer, caption: String, action: String, node_name: String) -> void:
	var button := Button.new()
	button.name = node_name
	button.text = caption
	button.custom_minimum_size = Vector2(294.0, 29.0)
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 13)
	button.add_theme_color_override("font_color", Color("#f2eddc"))
	button.add_theme_color_override("font_hover_color", Color("#1c3026"))
	button.add_theme_color_override("font_pressed_color", Color("#f3dfaa"))
	button.add_theme_stylebox_override("normal", _make_panel_style(Color("#1d3b30"), Color("#789c80")))
	button.add_theme_stylebox_override("hover", _make_panel_style(Color("#d8e9cf"), Color("#f0d69b")))
	button.add_theme_stylebox_override("pressed", _make_panel_style(Color("#385b46"), Color("#f0d69b")))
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


func _on_menu_action(action: String) -> void:
	match action:
		"explore":
			get_tree().change_scene_to_file(EXPLORATION_SCENE)
		"arena":
			get_tree().change_scene_to_file(ARENA_SCENE)
		"rpg":
			get_tree().change_scene_to_file(RPG_SCENE)
		"race":
			get_tree().change_scene_to_file(GROUND_RACE_SCENE)
		"minigames":
			get_tree().change_scene_to_file(MINIGAMES_HUB_SCENE)
		"collection":
			get_tree().change_scene_to_file(CREATURE_COLLECTION_SCENE)
		"audio":
			get_node("/root/AudioSettings").toggle_panel()
		"quit":
			get_tree().quit()
