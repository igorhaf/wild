extends Control

const MAIN_MENU_SCENE := "res://scenes/main_menu.tscn"
const BACKGROUND_TEXTURE := "res://assets/backgrounds/mosslight-grove-background.png"
const MINIGAMES := [
	{"id":"ground_race", "title":"Seed Sprint", "scene":"res://scenes/minigames/ground_race.tscn"},
	{"id":"treasure_hunt", "title":"Seed Treasure Hunt", "scene":"res://scenes/minigames/treasure_hunt.tscn"},
	{"id":"precision_trial", "title":"Seed Precision Trial", "scene":"res://scenes/minigames/precision_trial.tscn"},
	{"id":"elemental_memory", "title":"Elemental Memory", "scene":"res://scenes/minigames/elemental_memory.tscn"},
	{"id":"aquatic_race", "title":"Bluecurrent Race", "scene":"res://scenes/minigames/aquatic_race.tscn"},
	{"id":"aerial_circuit", "title":"Skywing Circuit", "scene":"res://scenes/minigames/aerial_circuit.tscn"},
	{"id":"obstacle_course", "title":"Wildroot Obstacle Run", "scene":"res://scenes/minigames/obstacle_course.tscn"},
	{"id":"flag_capture", "title":"Seed Banner Scramble", "scene":"res://scenes/minigames/flag_capture.tscn"},
	{"id":"survival_waves", "title":"Rootback Survival", "scene":"res://scenes/minigames/survival_waves.tscn"},
	{"id":"creature_football", "title":"Mossball Match", "scene":"res://scenes/minigames/creature_football.tscn"},
	{"id":"knockout_arena", "title":"Wildring Knockout", "scene":"res://scenes/minigames/knockout_arena.tscn"},
	{"id":"cooperative_expedition", "title":"Mosslight Expedition", "scene":"res://scenes/minigames/cooperative_expedition.tscn"},
]

var minigame_buttons: Dictionary = {}


func _ready() -> void:
	anchors_preset = Control.PRESET_FULL_RECT
	get_node("/root/AudioSettings").stop_ambience_track()
	get_node("/root/AudioSettings").play_music_track("res://assets/audio/music_wildgames_carnival.wav", -12.0)
	_build_hub()


func _build_hub() -> void:
	var backdrop := TextureRect.new()
	backdrop.texture = load(BACKGROUND_TEXTURE)
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	backdrop.stretch_mode = TextureRect.STRETCH_SCALE
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	var shade := ColorRect.new()
	shade.color = Color(0.025, 0.045, 0.045, 0.68)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var title := Label.new()
	title.text = "WILDGAMES"
	title.position = Vector2(30.0, 19.0)
	title.size = Vector2(360.0, 42.0)
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color("#f1d89c"))
	add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Twelve animal challenges · choose a trail"
	subtitle.position = Vector2(32.0, 59.0)
	subtitle.size = Vector2(410.0, 20.0)
	subtitle.add_theme_font_size_override("font_size", 11)
	subtitle.add_theme_color_override("font_color", Color("#d8e9cf"))
	add_child(subtitle)
	var back := Button.new()
	back.name = "BackButton"
	back.text = "MAIN MENU"
	back.position = Vector2(494.0, 23.0)
	back.size = Vector2(116.0, 32.0)
	back.add_theme_font_size_override("font_size", 10)
	back.pressed.connect(_return_to_menu)
	add_child(back)
	var card := PanelContainer.new()
	card.name = "MinigameGridCard"
	card.position = Vector2(28.0, 91.0)
	card.size = Vector2(584.0, 249.0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.025, 0.09, 0.075, 0.92)
	panel_style.border_color = Color("#a1c292")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(9)
	panel_style.content_margin_left = 9.0
	panel_style.content_margin_right = 9.0
	panel_style.content_margin_top = 9.0
	panel_style.content_margin_bottom = 9.0
	card.add_theme_stylebox_override("panel", panel_style)
	add_child(card)
	var grid := GridContainer.new()
	grid.name = "MinigameGrid"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 7)
	grid.add_theme_constant_override("v_separation", 7)
	card.add_child(grid)
	for item in MINIGAMES:
		var button := Button.new()
		button.name = "Minigame_%s" % str(item.id)
		button.text = str(item.title)
		button.custom_minimum_size = Vector2(181.0, 48.0)
		button.focus_mode = Control.FOCUS_ALL
		button.add_theme_font_size_override("font_size", 11)
		button.add_theme_color_override("font_color", Color("#f2eddc"))
		button.add_theme_color_override("font_hover_color", Color("#1c3026"))
		button.pressed.connect(_launch_minigame.bind(str(item.id)))
		button.set_meta("scene_path", str(item.scene))
		grid.add_child(button)
		minigame_buttons[str(item.id)] = button
		if minigame_buttons.size() == 1:
			button.call_deferred("grab_focus")


func _launch_minigame(minigame_id: String) -> void:
	for item in MINIGAMES:
		if str(item.id) == minigame_id:
			get_tree().change_scene_to_file(str(item.scene))
			return


func _return_to_menu() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		_return_to_menu()
