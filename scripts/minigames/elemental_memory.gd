extends Node2D

const ProfileStoreScript = preload("res://scripts/profile_store.gd")
const EquipmentInventoryScript = preload("res://scripts/equipment_inventory.gd")
const BACKGROUND_PATH := "res://assets/backgrounds/mosslight-grove-background.png"
const ELEMENT_IDS := ["fire", "water", "earth", "wind"]
const ELEMENT_NAMES := ["FOGO", "ÁGUA", "TERRA", "VENTO"]
const ELEMENT_COLORS := [Color("#f07b50"), Color("#55b9e5"), Color("#c5a076"), Color("#a9d7c1")]
const DIFFICULTIES := ["Broto", "Bosque", "Ancião"]
const ROUND_LENGTHS := [[3, 4, 5], [4, 5, 6, 6], [5, 6, 7, 7, 8]]
const ROUND_TIME_LIMITS := [12.0, 10.0, 8.0]
const TOTAL_TIME_LIMITS := [100.0, 95.0, 90.0]
const ELEMENTS_PATH := "res://content/elements.json"

var difficulty := 1
var daily_seed := 0
var sequences: Array = []
var round_index := 0
var input_index := 0
var phase := "ready"
var reveal_index := -1
var phase_timer := 0.0
var round_time_left := 0.0
var total_time_left := 0.0
var started := false
var finished := false
var won := false
var score := 0
var mistakes := 0
var selected_creature_id := "ember_fox"
var selected_creature_name := "Ember Fox"
var profile_path := "user://anima_wilds_profile.json"
var inventory_path := "user://anima_wilds_inventory.json"
var record_path := "user://anima_wilds_elemental_memory.json"
var profile_store
var inventory
var animal_sprite: Sprite2D
var correct_signal: AudioStreamPlayer
var hud_status: Label
var hud_hint: Label
var hud_detail: Label
var hud_result: Label
var element_display: Label
var choice_buttons: Array[Button] = []
var best_score := 0


func _ready() -> void:
	get_node("/root/AudioSettings").stop_ambience_track()
	get_node("/root/AudioSettings").play_music_track("res://assets/audio/music_seedmoon_festival.wav", -12.0)
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		selected_creature_id = game_state.selected_creature_id
	selected_creature_name = _creature_name(selected_creature_id)
	daily_seed = Time.get_date_string_from_system().hash()
	profile_store = ProfileStoreScript.new(profile_path)
	inventory = EquipmentInventoryScript.new(inventory_path)
	best_score = int(_load_records().get(_record_key(), 0))
	_generate_sequences()
	_create_field()
	_create_audio()
	_create_hud()
	_update_hud()


func _process(delta: float) -> void:
	step_simulation(delta)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE:
		get_tree().change_scene_to_file("res://scenes/exploration.tscn")
	elif finished and event.keycode == KEY_R:
		_reset_game()
	elif not started:
		match event.keycode:
			KEY_1: difficulty = 0
			KEY_2: difficulty = 1
			KEY_3: difficulty = 2
			KEY_ENTER, KEY_KP_ENTER: start_game()
		_generate_sequences()
		best_score = int(_load_records().get(_record_key(), 0))
		_update_hud()
	elif started and not finished:
		if event.keycode in [KEY_1, KEY_2, KEY_3, KEY_4]:
			submit_element(int(event.keycode) - int(KEY_1))


func _exit_tree() -> void:
	if is_instance_valid(correct_signal):
		correct_signal.stop()
		correct_signal.stream = null


func _create_field() -> void:
	var camera := Camera2D.new()
	camera.position = Vector2.ZERO
	add_child(camera)
	camera.make_current()
	var backdrop := Sprite2D.new()
	backdrop.name = "MosslightElementalPuzzleField"
	backdrop.texture = load(BACKGROUND_PATH)
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	backdrop.z_index = -1
	add_child(backdrop)
	if get_node_or_null("/root/GameState") != null:
		animal_sprite = Sprite2D.new()
		animal_sprite.name = "ElementalMemoryAnimal"
		animal_sprite.texture = load("res://assets/creatures/%s.png" % selected_creature_id)
		animal_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		animal_sprite.scale = Vector2(0.105, 0.105)
		animal_sprite.position = Vector2(-235.0, 90.0)
		add_child(animal_sprite)


func _create_audio() -> void:
	if DisplayServer.get_name() == "headless":
		return
	correct_signal = AudioStreamPlayer.new()
	correct_signal.bus = "SFX"
	correct_signal.name = "ElementalPatternChime"
	correct_signal.stream = load("res://assets/audio/precision_hit.wav") as AudioStreamWAV
	correct_signal.volume_db = -11.0
	add_child(correct_signal)


func _create_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(16.0, 14.0)
	panel.size = Vector2(608.0, 122.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#14251fe8")
	style.border_color = Color("#9dbb85")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	hud_status = _new_label(stack, 12, Color("#f4e7c3"))
	hud_hint = _new_label(stack, 10, Color("#b8d3a9"))
	hud_detail = _new_label(stack, 10, Color("#e8d38d"))
	hud_result = _new_label(stack, 11, Color("#f5d889"))
	element_display = _new_label(stack, 18, Color("#fff1bd"))
	element_display.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_child(buttons)
	for index in ELEMENT_IDS.size():
		var button := Button.new()
		button.text = "%d  %s" % [index + 1, ELEMENT_NAMES[index]]
		button.custom_minimum_size = Vector2(116.0, 30.0)
		button.add_theme_color_override("font_color", ELEMENT_COLORS[index])
		button.disabled = true
		button.pressed.connect(submit_element.bind(index))
		buttons.add_child(button)
		choice_buttons.append(button)


func _new_label(parent: Control, size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", size)
	parent.add_child(label)
	return label


func _generate_sequences() -> void:
	sequences.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = daily_seed ^ (difficulty * 104729)
	for round_length in ROUND_LENGTHS[difficulty]:
		var sequence: Array[int] = []
		for _step in round_length:
			var next_element := rng.randi_range(0, ELEMENT_IDS.size() - 1)
			if sequence.size() >= 2 and sequence[-1] == next_element and sequence[-2] == next_element:
				next_element = (next_element + 1 + rng.randi_range(0, ELEMENT_IDS.size() - 2)) % ELEMENT_IDS.size()
			sequence.append(next_element)
		sequences.append(sequence)


func start_game() -> void:
	if started or finished:
		return
	started = true
	finished = false
	round_index = 0
	input_index = 0
	score = 0
	mistakes = 0
	total_time_left = TOTAL_TIME_LIMITS[difficulty]
	_begin_round()
	_update_hud()


func _begin_round() -> void:
	phase = "show"
	reveal_index = 0
	input_index = 0
	phase_timer = 0.65
	round_time_left = ROUND_TIME_LIMITS[difficulty] + float(sequences[round_index].size()) * 0.5
	_update_element_display()
	_update_buttons()
	_update_hud()


func step_simulation(delta: float) -> void:
	if not started or finished or delta <= 0.0:
		return
	total_time_left = maxf(0.0, total_time_left - delta)
	if total_time_left <= 0.0:
		_finish_game(false)
		return
	if phase == "show":
		phase_timer -= delta
		if phase_timer <= 0.0:
			reveal_index += 1
			if reveal_index >= sequences[round_index].size():
				phase = "input"
				reveal_index = -1
				phase_timer = 0.0
			else:
				phase_timer = 0.65
			_update_element_display()
			_update_buttons()
	elif phase == "input":
		round_time_left = maxf(0.0, round_time_left - delta)
		if round_time_left <= 0.0:
			_finish_game(false)
	_update_hud()
	queue_redraw()


func submit_element(element_index: int) -> bool:
	if not started or finished or phase != "input" or element_index < 0 or element_index >= ELEMENT_IDS.size():
		return false
	var sequence: Array = sequences[round_index]
	if int(sequence[input_index]) != element_index:
		mistakes += 1
		_finish_game(false)
		return false
	if is_instance_valid(correct_signal):
		correct_signal.play()
	score += 40 + (10 if input_index == 0 else 0)
	input_index += 1
	if input_index >= sequence.size():
		score += sequence.size() * 55 + roundi(round_time_left * 3.0)
		round_index += 1
		if round_index >= sequences.size():
			_finish_game(true)
		else:
			_begin_round()
	else:
		_update_hud()
	_update_element_display()
	queue_redraw()
	return true


func _finish_game(victory: bool) -> void:
	if finished:
		return
	finished = true
	phase = "done"
	won = victory
	if won and score > best_score:
		best_score = score
		var records := _load_records()
		records[_record_key()] = score
		_save_records(records)
	var claim_key := "elemental_memory:%s:%s:%s" % [Time.get_date_string_from_system(), selected_creature_id, DIFFICULTIES[difficulty]]
	var reward: Dictionary = inventory.grant_currency(10 + (45 if won else 0), claim_key)
	if bool(reward.get("ok", false)):
		profile_store.grant_xp(selected_creature_id, 15 + (55 if won else 0))
	_update_buttons()
	_update_hud()
	queue_redraw()


func _reset_game() -> void:
	started = false
	finished = false
	won = false
	phase = "ready"
	round_index = 0
	input_index = 0
	reveal_index = -1
	phase_timer = 0.0
	round_time_left = 0.0
	total_time_left = 0.0
	score = 0
	mistakes = 0
	_generate_sequences()
	_update_buttons()
	_update_hud()
	queue_redraw()


func _update_element_display() -> void:
	if not is_instance_valid(element_display):
		return
	if phase == "show" and reveal_index >= 0 and reveal_index < sequences[round_index].size():
		var element_index := int(sequences[round_index][reveal_index])
		element_display.text = "✦  %s  ✦" % ELEMENT_NAMES[element_index]
		element_display.add_theme_color_override("font_color", ELEMENT_COLORS[element_index])
	else:
		element_display.text = "REPRODUZA O PADRÃO" if phase == "input" else ""


func _update_buttons() -> void:
	for button in choice_buttons:
		button.disabled = phase != "input" or finished


func _update_hud() -> void:
	if not is_instance_valid(hud_status):
		return
	if not started:
		hud_status.text = "PADRÃO ELEMENTAL  ·  %s" % selected_creature_name
		hud_hint.text = "1 Broto  ·  2 Bosque  ·  3 Ancião  ·  ENTER iniciar"
		hud_detail.text = "Memorize a sequência e repita com 1–4 ou os botões  ·  ESC bosque"
		hud_result.text = "Melhor pontuação: %d" % best_score
	elif not finished:
		var round_lengths: Array = ROUND_LENGTHS[difficulty]
		hud_status.text = "PADRÃO %d/%d  ·  %d s  ·  %s" % [round_index + 1, round_lengths.size(), roundi(total_time_left), selected_creature_name]
		hud_hint.text = "MEMORIZE" if phase == "show" else "SUA VEZ  ·  %d/%d  ·  %.1f s" % [input_index + 1, sequences[round_index].size(), round_time_left]
		hud_detail.text = "Pontos %d  ·  Falhas %d  ·  Sequências sem repetição tripla" % [score, mistakes]
		hud_result.text = ""
	else:
		hud_status.text = "PADRÕES RESOLVIDOS" if won else "A SINTONIA SE PERDEU"
		hud_hint.text = "%s  ·  %d pontos  ·  %d falhas" % [DIFFICULTIES[difficulty], score, mistakes]
		hud_detail.text = "Recompensa diária de XP e Grove Tokens: uma por criatura/dificuldade"
		hud_result.text = "R repetir  ·  ESC bosque  ·  Recorde %d" % best_score


func _draw() -> void:
	if phase == "show" and reveal_index >= 0 and reveal_index < sequences[round_index].size():
		var element_index := int(sequences[round_index][reveal_index])
		var center := Vector2.ZERO
		draw_circle(center, 37.0, ELEMENT_COLORS[element_index])
		draw_arc(center, 51.0, 0.0, TAU, 48, Color("#fff0ba", 0.92), 3.0)
		draw_string(ThemeDB.fallback_font, center + Vector2(-13.0, 9.0), str(element_index + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#17231d"))
	elif not started:
		draw_string(ThemeDB.fallback_font, Vector2(175.0, 190.0), "MEMORIZE OS ELEMENTOS", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#f1e2b4"))


func _record_key() -> String:
	return "%s:%s" % [DIFFICULTIES[difficulty], selected_creature_id]


func _load_records() -> Dictionary:
	if not FileAccess.file_exists(record_path):
		return {}
	var file := FileAccess.open(record_path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	return parsed if parsed is Dictionary else {}


func _save_records(records: Dictionary) -> void:
	var file := FileAccess.open(record_path, FileAccess.WRITE)
	if file == null:
		push_warning("Could not save elemental memory records.")
		return
	file.store_string(JSON.stringify(records, "\t") + "\n")
	file.close()


func _creature_name(creature_id: String) -> String:
	var file := FileAccess.open("res://content/arena_roster.json", FileAccess.READ)
	if file == null:
		return creature_id.replace("_", " ").capitalize()
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	for fighter in data.get("fighters", []):
		if str(fighter.get("id", "")) == creature_id:
			var title := str(fighter.get("title", creature_id)).split("·")
			return str(title[title.size() - 1]).strip_edges() if title.size() > 1 else str(title[0]).strip_edges()
	return creature_id.replace("_", " ").capitalize()
