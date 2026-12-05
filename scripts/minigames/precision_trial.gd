extends Node2D

const ProfileStoreScript = preload("res://scripts/profile_store.gd")
const EquipmentInventoryScript = preload("res://scripts/equipment_inventory.gd")
const BACKGROUND_PATH := "res://assets/backgrounds/mosslight-grove-background.png"
const DIFFICULTIES := ["Semente", "Broto", "Copa"]
const ROUND_SECONDS := [50.0, 42.0, 34.0]
const TARGET_SPEED := [0.78, 1.16, 1.6]
const HIT_RADIUS := [25.0, 21.0, 17.0]
const TARGETS_TO_WIN := 8
const MAX_SHOTS := 16

var difficulty := 1
var started := false
var finished := false
var won := false
var elapsed := 0.0
var shots := 0
var hits := 0
var score := 0
var aim_position := Vector2(320.0, 180.0)
var selected_creature_id := "ember_fox"
var selected_creature_name := "Ember Fox"
var profile_path := "user://anima_wilds_profile.json"
var inventory_path := "user://anima_wilds_inventory.json"
var record_path := "user://anima_wilds_precision_records.json"
var profile_store
var inventory
var animal_sprite: Sprite2D
var hit_signal: AudioStreamPlayer
var status_label: Label
var hint_label: Label
var detail_label: Label
var result_label: Label
var best_accuracy := 0.0


func _ready() -> void:
	get_node("/root/AudioSettings").stop_ambience_track()
	get_node("/root/AudioSettings").play_music_track("res://assets/audio/music_seedmoon_festival.wav", -12.0)
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		selected_creature_id = game_state.selected_creature_id
	selected_creature_name = _creature_name(selected_creature_id)
	profile_store = ProfileStoreScript.new(profile_path)
	inventory = EquipmentInventoryScript.new(inventory_path)
	best_accuracy = float(_load_records().get(_record_key(), 0.0))
	_create_field()
	_create_audio()
	_create_hud()
	_update_hud()


func _process(delta: float) -> void:
	if not started or finished:
		return
	elapsed += delta
	aim_position = get_global_mouse_position()
	if elapsed >= ROUND_SECONDS[difficulty]:
		_finish_trial(false)
	_update_hud()
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		aim_position = get_global_mouse_position()
		queue_redraw()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if started and not finished:
			_attempt_shot(get_global_mouse_position())
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			get_tree().change_scene_to_file("res://scenes/exploration.tscn")
		elif finished and event.keycode == KEY_R:
			_reset_trial()
		elif not started:
			match event.keycode:
				KEY_1: difficulty = 0
				KEY_2: difficulty = 1
				KEY_3: difficulty = 2
				KEY_ENTER, KEY_KP_ENTER: start_trial()
			best_accuracy = float(_load_records().get(_record_key(), 0.0))
			_update_hud()
			queue_redraw()


func _exit_tree() -> void:
	if is_instance_valid(hit_signal):
		hit_signal.stop()
		hit_signal.stream = null


func _create_field() -> void:
	var camera := Camera2D.new()
	camera.position = Vector2.ZERO
	add_child(camera)
	camera.make_current()
	var backdrop := Sprite2D.new()
	backdrop.name = "MosslightPrecisionRange"
	backdrop.texture = load(BACKGROUND_PATH)
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	backdrop.z_index = -1
	add_child(backdrop)
	var texture_path := "res://assets/creatures/%s.png" % selected_creature_id
	if get_node_or_null("/root/GameState") != null:
		animal_sprite = Sprite2D.new()
		animal_sprite.name = "PrecisionTrialAnimal"
		animal_sprite.texture = load(texture_path)
		animal_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		animal_sprite.scale = Vector2(0.12, 0.12)
		animal_sprite.position = Vector2(-215.0, 84.0)
		add_child(animal_sprite)


func _create_audio() -> void:
	if DisplayServer.get_name() == "headless":
		return
	hit_signal = AudioStreamPlayer.new()
	hit_signal.bus = "SFX"
	hit_signal.name = "PrecisionHitChime"
	hit_signal.stream = load("res://assets/audio/precision_hit.wav") as AudioStreamWAV
	hit_signal.volume_db = -10.0
	add_child(hit_signal)


func _create_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(16.0, 14.0)
	panel.size = Vector2(608.0, 82.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#14251fe8")
	style.border_color = Color("#9dbb85")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	status_label = _new_label(stack, 12, Color("#f4e7c3"))
	hint_label = _new_label(stack, 10, Color("#b8d3a9"))
	detail_label = _new_label(stack, 10, Color("#e8d38d"))
	result_label = _new_label(stack, 11, Color("#f5d889"))


func _new_label(parent: Control, size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", size)
	parent.add_child(label)
	return label


func start_trial() -> void:
	if started or finished:
		return
	started = true


func target_position(index: int) -> Vector2:
	var phase: float = elapsed * TARGET_SPEED[difficulty] + float(index) * 1.71
	var x := 84.0 + fposmod(float(index) * 79.0 + elapsed * (42.0 + 9.0 * difficulty), 470.0)
	var y := 156.0 + sin(phase) * 46.0 + cos(phase * 0.63) * 17.0
	return Vector2(x - 320.0, y - 180.0)


func _attempt_shot(position: Vector2) -> bool:
	if not started or finished or shots >= MAX_SHOTS:
		return false
	var index := shots % 12
	shots += 1
	var distance := position.distance_to(target_position(index))
	if distance <= HIT_RADIUS[difficulty]:
		hits += 1
		score += 100 + roundi((HIT_RADIUS[difficulty] - distance) * 3.0)
		if is_instance_valid(hit_signal):
			hit_signal.play()
		if hits >= TARGETS_TO_WIN:
			_finish_trial(true)
	elif shots >= MAX_SHOTS:
		_finish_trial(false)
	_update_hud()
	queue_redraw()
	return distance <= HIT_RADIUS[difficulty]


func _finish_trial(victory: bool) -> void:
	if finished:
		return
	finished = true
	won = victory
	var accuracy := float(hits) / maxf(1.0, float(shots))
	if won and accuracy > best_accuracy:
		best_accuracy = accuracy
		var records := _load_records()
		records[_record_key()] = snappedf(accuracy, 0.001)
		_save_records(records)
	var claim_key := "precision_trial:%s:%s:%s" % [Time.get_date_string_from_system(), selected_creature_id, DIFFICULTIES[difficulty]]
	var reward: Dictionary = inventory.grant_currency(10 + (40 if won else 0), claim_key)
	if bool(reward.get("ok", false)):
		profile_store.grant_xp(selected_creature_id, 15 + (50 if won else 0))
	_update_hud()
	queue_redraw()


func _reset_trial() -> void:
	started = false
	finished = false
	won = false
	elapsed = 0.0
	shots = 0
	hits = 0
	score = 0
	_update_hud()
	queue_redraw()


func _update_hud() -> void:
	if not is_instance_valid(status_label):
		return
	if not started:
		status_label.text = "MIRA DE SEMENTES  ·  %s" % selected_creature_name
		hint_label.text = "1 Semente  ·  2 Broto  ·  3 Copa  ·  ENTER começar"
		detail_label.text = "Mire com o mouse e clique nos alvos dourados  ·  8 acertos em até 16 disparos  ·  ESC bosque"
		result_label.text = "Melhor precisão: %d%%" % roundi(best_accuracy * 100.0)
	elif not finished:
		status_label.text = "DESAFIO  ·  %.0f s  ·  %s" % [maxf(0.0, ROUND_SECONDS[difficulty] - elapsed), selected_creature_name]
		hint_label.text = "Alvos %d/%d  ·  Disparos %d/%d  ·  Precisão %d%%" % [hits, TARGETS_TO_WIN, shots, MAX_SHOTS, roundi(float(hits) / maxf(1.0, float(shots)) * 100.0)]
		detail_label.text = "Clique para lançar sementes  ·  Pontos %d  ·  Mira o anel" % score
		result_label.text = ""
	else:
		status_label.text = "DESAFIO CONCLUÍDO" if won else "FIM DA RODADA"
		hint_label.text = "%s  ·  %d/%d acertos em %d disparos  ·  %d pontos" % [DIFFICULTIES[difficulty], hits, TARGETS_TO_WIN, shots, score]
		detail_label.text = "Recompensa diária de XP e Grove Tokens: uma por criatura/dificuldade"
		result_label.text = "R repetir  ·  ESC bosque  ·  Melhor precisão %d%%" % roundi(best_accuracy * 100.0)


func _draw() -> void:
	if started and not finished:
		for offset in range(12):
			var index := (shots + offset) % 12
			var target := target_position(index)
			var active_target := index == shots % 12
			var target_color := Color("#f5df84") if active_target else Color("#bd9f51")
			draw_circle(target, 13.0 if active_target else 9.0, target_color)
			draw_circle(target, 4.0, Color("#fff1bd"))
			draw_arc(target, HIT_RADIUS[difficulty], 0.0, TAU, 32, Color("#ecf2bc", 0.95 if active_target else 0.55), 2.5 if active_target else 1.5)
		draw_line(aim_position - Vector2(12.0, 0.0), aim_position + Vector2(12.0, 0.0), Color("#fff0bb"), 1.5)
		draw_line(aim_position - Vector2(0.0, 12.0), aim_position + Vector2(0.0, 12.0), Color("#fff0bb"), 1.5)
		draw_arc(aim_position, 7.0, 0.0, TAU, 24, Color("#fff0bb"), 1.0)
	else:
		draw_string(ThemeDB.fallback_font, Vector2(190.0, 194.0), "MOSS LIGHT  ·  SEED RANGE", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("#f1e2b4"))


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
		push_warning("Could not save the precision trial record.")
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
