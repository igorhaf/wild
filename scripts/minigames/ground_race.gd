extends Node2D

const ProfileStoreScript = preload("res://scripts/profile_store.gd")
const EquipmentInventoryScript = preload("res://scripts/equipment_inventory.gd")
const FINISH_DISTANCE := 4800.0
const TRACK_SEED := 47021
const LANE_NAMES := ["left", "center", "right"]
const HAZARDS := [
	{"distance": 360.0, "lane": 1, "kind": "log"}, {"distance": 610.0, "lane": 0, "kind": "berries"},
	{"distance": 860.0, "lane": 2, "kind": "roots"}, {"distance": 1110.0, "lane": 1, "kind": "berries"},
	{"distance": 1360.0, "lane": 0, "kind": "log"}, {"distance": 1610.0, "lane": 2, "kind": "berries"},
	{"distance": 1860.0, "lane": 1, "kind": "roots"}, {"distance": 2110.0, "lane": 0, "kind": "berries"},
	{"distance": 2360.0, "lane": 2, "kind": "log"}, {"distance": 2610.0, "lane": 1, "kind": "berries"},
	{"distance": 2860.0, "lane": 0, "kind": "roots"}, {"distance": 3110.0, "lane": 2, "kind": "berries"},
	{"distance": 3360.0, "lane": 1, "kind": "log"}, {"distance": 3610.0, "lane": 0, "kind": "berries"},
	{"distance": 3860.0, "lane": 2, "kind": "roots"}, {"distance": 4110.0, "lane": 1, "kind": "berries"},
	{"distance": 4360.0, "lane": 0, "kind": "log"}, {"distance": 4610.0, "lane": 2, "kind": "berries"}
]
const DIFFICULTIES := ["Trilha", "Bosque", "Tempestade"]
const RIVAL_SPEEDS := [163.0, 177.0, 190.0]

var difficulty := 1
var race_started := false
var race_finished := false
var player_won := false
var elapsed := 0.0
var player_distance := 0.0
var rival_distance := 0.0
var lane := 1
var stamina := 100.0
var dodge_timer := 0.0
var dodge_cooldown := 0.0
var score := 0
var hits := 0
var collected: Dictionary = {}
var profile_path := "user://anima_wilds_profile.json"
var inventory_path := "user://anima_wilds_inventory.json"
var record_path := "user://anima_wilds_ground_race.json"
var profile_store
var inventory
var selected_creature_id := "ember_fox"
var selected_creature_name := "Ember Fox"
var status_label: Label
var result_label: Label
var difficulty_label: Label
var stamina_label: Label
var best_time := 0.0
var player_sprite: Sprite2D
var rival_sprite: Sprite2D
var start_signal: AudioStreamPlayer


func _ready() -> void:
	get_node("/root/AudioSettings").stop_ambience_track()
	get_node("/root/AudioSettings").play_music_track("res://assets/audio/music_wildgames_carnival.wav", -12.0)
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		selected_creature_id = game_state.selected_creature_id
	profile_store = ProfileStoreScript.new(profile_path)
	inventory = EquipmentInventoryScript.new(inventory_path)
	selected_creature_name = _creature_name(selected_creature_id)
	best_time = _load_best_time()
	_build_hud()
	_build_racers()
	_build_audio()
	_update_hud()
	queue_redraw()


func _process(delta: float) -> void:
	if race_started and not race_finished:
		step_race(delta, 0, Input.is_key_pressed(KEY_SPACE), false)
		_update_hud()
		queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE:
		get_tree().change_scene_to_file("res://scenes/exploration.tscn")
	elif race_finished and event.keycode == KEY_R:
		_reset_race()
	elif not race_started:
		match event.keycode:
			KEY_1: difficulty = 0
			KEY_2: difficulty = 1
			KEY_3: difficulty = 2
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE: start_race()
		best_time = _load_best_time()
		_update_hud()
		queue_redraw()
	elif not race_finished:
		if event.keycode in [KEY_A, KEY_LEFT]:
			lane = maxi(0, lane - 1)
		elif event.keycode in [KEY_D, KEY_RIGHT]:
			lane = mini(2, lane + 1)
		elif event.keycode == KEY_SHIFT:
			_try_dodge()
		_update_hud()
		queue_redraw()


func _exit_tree() -> void:
	if is_instance_valid(start_signal):
		start_signal.stop()
		start_signal.stream = null


func start_race() -> void:
	if race_started:
		return
	race_started = true
	race_finished = false
	if is_instance_valid(start_signal):
		start_signal.play()


func step_race(delta: float, lane_delta: int = 0, sprint: bool = false, dodge: bool = false) -> void:
	if not race_started or race_finished or delta <= 0.0:
		return
	lane = clampi(lane + lane_delta, 0, 2)
	if dodge:
		_try_dodge()
	var step := delta
	var previous_distance := player_distance
	elapsed += step
	if sprint and stamina > 0.0:
		stamina = maxf(0.0, stamina - 42.0 * step)
		player_distance += 224.0 * step
	else:
		stamina = minf(100.0, stamina + 32.0 * step)
		player_distance += 169.0 * step
	rival_distance += RIVAL_SPEEDS[difficulty] * step
	dodge_timer = maxf(0.0, dodge_timer - step)
	dodge_cooldown = maxf(0.0, dodge_cooldown - step)
	_resolve_track_items(previous_distance, player_distance)
	if player_distance >= FINISH_DISTANCE or rival_distance >= FINISH_DISTANCE:
		_finish_race()


func _try_dodge() -> void:
	if dodge_cooldown <= 0.0:
		dodge_timer = 0.52
		dodge_cooldown = 2.1


func _resolve_track_items(previous: float, current: float) -> void:
	for index in HAZARDS.size():
		if collected.has(index):
			continue
		var item: Dictionary = HAZARDS[index]
		if float(item.distance) <= previous or float(item.distance) > current:
			continue
		collected[index] = true
		if int(item.lane) != lane:
			continue
		if str(item.kind) == "berries":
			score += 100
		elif dodge_timer <= 0.0:
			hits += 1
			player_distance = maxf(previous + 18.0, current - 115.0)


func _finish_race() -> void:
	race_finished = true
	player_won = player_distance >= FINISH_DISTANCE and player_distance >= rival_distance
	if player_won:
		score += 500 + maxi(0, 1800 - roundi(elapsed * 30.0))
	var record_key := "%s:%s" % [DIFFICULTIES[difficulty], selected_creature_id]
	var old_record := _load_records()
	var old_best := float(old_record.get(record_key, 0.0))
	if player_won and (old_best <= 0.0 or elapsed < old_best):
		old_record[record_key] = snappedf(elapsed, 0.01)
		_save_records(old_record)
		best_time = elapsed
	var day := Time.get_date_string_from_system()
	var reward_key := "ground_race:%s:%s:%s" % [day, selected_creature_id, DIFFICULTIES[difficulty]]
	var currency_reward := 25 + (25 if player_won else 0)
	var reward: Dictionary = inventory.grant_currency(currency_reward, reward_key)
	if bool(reward.get("ok", false)):
		profile_store.grant_xp(selected_creature_id, 35 + (40 if player_won else 0))
	_update_hud()
	queue_redraw()


func _reset_race() -> void:
	race_started = false
	race_finished = false
	player_won = false
	elapsed = 0.0
	player_distance = 0.0
	rival_distance = 0.0
	lane = 1
	stamina = 100.0
	dodge_timer = 0.0
	dodge_cooldown = 0.0
	score = 0
	hits = 0
	collected.clear()
	_update_hud()
	queue_redraw()


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(16.0, 14.0)
	panel.size = Vector2(608.0, 78.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#14251fe8")
	style.border_color = Color("#9dbb85")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	status_label = Label.new()
	status_label.add_theme_color_override("font_color", Color("#f4e7c3"))
	status_label.add_theme_font_size_override("font_size", 12)
	stack.add_child(status_label)
	difficulty_label = Label.new()
	difficulty_label.add_theme_color_override("font_color", Color("#b8d3a9"))
	difficulty_label.add_theme_font_size_override("font_size", 10)
	stack.add_child(difficulty_label)
	stamina_label = Label.new()
	stamina_label.add_theme_color_override("font_color", Color("#e8d38d"))
	stamina_label.add_theme_font_size_override("font_size", 10)
	stack.add_child(stamina_label)
	result_label = Label.new()
	result_label.add_theme_color_override("font_color", Color("#f5d889"))
	result_label.add_theme_font_size_override("font_size", 11)
	stack.add_child(result_label)


func _build_racers() -> void:
	player_sprite = Sprite2D.new()
	player_sprite.name = "PlayerRaceAnimal"
	player_sprite.texture = load("res://assets/creatures/%s.png" % selected_creature_id)
	player_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	player_sprite.scale = Vector2(0.105, 0.105)
	player_sprite.position = Vector2(374.0, 286.0)
	add_child(player_sprite)
	rival_sprite = Sprite2D.new()
	rival_sprite.name = "MossBadgerRival"
	rival_sprite.texture = load("res://assets/creatures/moss_badger.png")
	rival_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rival_sprite.scale = Vector2(0.075, 0.075)
	rival_sprite.position = Vector2(374.0, 250.0)
	add_child(rival_sprite)


func _build_audio() -> void:
	if DisplayServer.get_name() == "headless":
		return
	start_signal = AudioStreamPlayer.new()
	start_signal.bus = "SFX"
	start_signal.name = "GroundRaceStartSignal"
	start_signal.stream = load("res://assets/audio/ground_race_start.wav") as AudioStreamWAV
	start_signal.volume_db = -8.0
	add_child(start_signal)


func _update_hud() -> void:
	if not race_started:
		status_label.text = "SEMENTES NO VENTO  ·  %s" % selected_creature_name
		difficulty_label.text = "1 Trilha  ·  2 Bosque  ·  3 Tempestade  ·  ENTER iniciar"
		stamina_label.text = "Tutorial: A/D troca de faixa  ·  SEGURE ESPAÇO para correr  ·  SHIFT esquiva  ·  ESC bosque"
		result_label.text = "Recorde: %s" % _format_time(best_time)
	elif not race_finished:
		status_label.text = "CORRIDA  %s  ·  %.0f m / %.0f m  ·  Rivais %.0f m" % [selected_creature_name, player_distance, FINISH_DISTANCE, rival_distance]
		difficulty_label.text = "Faixa %s  ·  Pontos %d  ·  Obstáculos %d" % [LANE_NAMES[lane], score, hits]
		stamina_label.text = "Fôlego %d%%  ·  A/D faixa  ·  Espaço correr  ·  Shift esquiva" % roundi(stamina)
		result_label.text = ""
	else:
		status_label.text = "CHEGADA — %s" % ("VOCÊ VENCEU" if player_won else "O RIVAL CHEGOU PRIMEIRO")
		difficulty_label.text = "%s  ·  %.2f s  ·  %d pontos  ·  %d colisões" % [DIFFICULTIES[difficulty], elapsed, score, hits]
		stamina_label.text = "Recompensa diária: XP e Grove Tokens (uma reivindicação por criatura/dificuldade)"
		result_label.text = "R para nova corrida  ·  ESC voltar ao bosque  ·  Recorde %s" % _format_time(best_time)


func _draw() -> void:
	var background := Color("#17352e")
	draw_rect(Rect2(Vector2.ZERO, Vector2(640.0, 360.0)), background)
	for y in range(118, 361, 32):
		draw_rect(Rect2(Vector2(42.0, float(y)), Vector2(556.0, 2.0)), Color("#6c8b5b"))
	for lane_index in range(3):
		var x := 170.0 + lane_index * 150.0
		draw_rect(Rect2(Vector2(x, 115.0), Vector2(1.0, 245.0)), Color("#45664a"))
	var offset := fposmod(player_distance, 32.0)
	for y in range(128, 361, 32):
		var marker_y := float(y) + offset
		draw_rect(Rect2(Vector2(304.0, marker_y), Vector2(32.0, 2.0)), Color("#d8c99c"))
	for index in HAZARDS.size():
		if collected.has(index):
			continue
		var item: Dictionary = HAZARDS[index]
		var relative := float(item.distance) - player_distance
		if relative < -40.0 or relative > 700.0:
			continue
		var hazard_x := 170.0 + int(item.lane) * 150.0
		var hazard_y := 340.0 - relative * 0.32
		var color := Color("#d4ad52") if str(item.kind) == "berries" else Color("#89624a")
		draw_circle(Vector2(hazard_x + 54.0, hazard_y), 9.0 if str(item.kind) == "berries" else 15.0, color)
	if is_instance_valid(player_sprite):
		player_sprite.position.x = 224.0 + lane * 150.0
		player_sprite.modulate = Color("#ffd68d") if dodge_timer > 0.0 else Color.WHITE
	if is_instance_valid(rival_sprite):
		rival_sprite.position.y = clampf(286.0 - (rival_distance - player_distance) * 0.24, 160.0, 338.0)
	draw_rect(Rect2(Vector2(30.0, 344.0), Vector2(580.0, 5.0)), Color("#d4cb9e"))
	if not race_started:
		draw_string(ThemeDB.fallback_font, Vector2(212.0, 186.0), "MOSS TRAIL RACE", HORIZONTAL_ALIGNMENT_LEFT, -1, 23, Color("#f4e6bd"))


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


func _load_best_time() -> float:
	return float(_load_records().get("%s:%s" % [DIFFICULTIES[difficulty], selected_creature_id], 0.0))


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
		push_warning("Could not save the local ground race record.")
		return
	file.store_string(JSON.stringify(records, "\t") + "\n")
	file.close()


func _format_time(value: float) -> String:
	return "—" if value <= 0.0 else "%.2f s" % value
