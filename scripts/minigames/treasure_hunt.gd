extends Node2D

const ProfileStoreScript = preload("res://scripts/profile_store.gd")
const EquipmentInventoryScript = preload("res://scripts/equipment_inventory.gd")
const BACKGROUND_PATH := "res://assets/backgrounds/mosslight-grove-background.png"
const DIFFICULTIES := ["Explorador", "Rastreador", "Naturalista"]
const CACHE_COUNTS := [3, 4, 5]
const TIME_LIMITS := [105.0, 85.0, 70.0]
const FIELD_BOUNDS := Rect2(Vector2(-275.0, -145.0), Vector2(550.0, 290.0))

var difficulty := 1
var daily_seed := 0
var cache_locations: Array[Vector2] = []
var found_caches: Dictionary = {}
var player_position := Vector2.ZERO
var started := false
var finished := false
var won := false
var remaining_time := 0.0
var score := 0
var digs := 0
var profile_path := "user://anima_wilds_profile.json"
var inventory_path := "user://anima_wilds_inventory.json"
var record_path := "user://anima_wilds_treasure_records.json"
var selected_creature_id := "ember_fox"
var selected_creature_name := "Ember Fox"
var profile_store
var inventory
var animal_sprite: Sprite2D
var find_signal: AudioStreamPlayer
var hud_status: Label
var hud_hint: Label
var hud_detail: Label
var hud_result: Label
var best_time := 0.0


func _ready() -> void:
	get_node("/root/AudioSettings").stop_ambience_track()
	get_node("/root/AudioSettings").play_music_track("res://assets/audio/music_hollow_community.wav", -12.0)
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		selected_creature_id = game_state.selected_creature_id
	selected_creature_name = _creature_name(selected_creature_id)
	daily_seed = Time.get_date_string_from_system().hash()
	profile_store = ProfileStoreScript.new(profile_path)
	inventory = EquipmentInventoryScript.new(inventory_path)
	cache_locations = generate_cache_locations(daily_seed, difficulty)
	best_time = _load_records().get(_record_key(), 0.0)
	_create_field()
	_create_audio()
	_create_hud()
	_update_hud()
	queue_redraw()


func _process(delta: float) -> void:
	if not started or finished:
		return
	var direction := Vector2(
		float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	)
	if direction.length_squared() > 0.0:
		player_position += direction.normalized() * 155.0 * delta
		player_position.x = clampf(player_position.x, FIELD_BOUNDS.position.x, FIELD_BOUNDS.end.x)
		player_position.y = clampf(player_position.y, FIELD_BOUNDS.position.y, FIELD_BOUNDS.end.y)
		animal_sprite.position = player_position
	remaining_time = maxf(0.0, remaining_time - delta)
	if remaining_time <= 0.0:
		_finish_hunt(false)
	_update_hud()
	queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE:
		get_tree().change_scene_to_file("res://scenes/exploration.tscn")
	elif finished and event.keycode == KEY_R:
		_reset_hunt()
	elif not started:
		match event.keycode:
			KEY_1: difficulty = 0
			KEY_2: difficulty = 1
			KEY_3: difficulty = 2
			KEY_ENTER, KEY_KP_ENTER: start_hunt()
		cache_locations = generate_cache_locations(daily_seed, difficulty)
		best_time = _load_records().get(_record_key(), 0.0)
		_update_hud()
		queue_redraw()
	elif not finished and event.keycode in [KEY_SPACE, KEY_E]:
		_dig_nearby()


func _exit_tree() -> void:
	if is_instance_valid(find_signal):
		find_signal.stop()
		find_signal.stream = null


func _create_field() -> void:
	var camera := Camera2D.new()
	camera.position = Vector2.ZERO
	add_child(camera)
	camera.make_current()
	var backdrop := Sprite2D.new()
	backdrop.name = "TreasureHuntGrove"
	backdrop.texture = load(BACKGROUND_PATH)
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	backdrop.position = Vector2.ZERO
	backdrop.z_index = -1
	add_child(backdrop)
	var game_state := get_node_or_null("/root/GameState")
	var texture_path := "res://assets/creatures/%s.png" % selected_creature_id
	if game_state != null and game_state.get("selected_creature_id") == selected_creature_id:
		animal_sprite = Sprite2D.new()
		animal_sprite.name = "TreasureHunterAnimal"
		animal_sprite.texture = load(texture_path)
		animal_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		animal_sprite.scale = Vector2(0.13, 0.13)
		animal_sprite.position = player_position
		add_child(animal_sprite)


func _create_audio() -> void:
	if DisplayServer.get_name() == "headless":
		return
	find_signal = AudioStreamPlayer.new()
	find_signal.bus = "SFX"
	find_signal.name = "TreasureFoundChime"
	find_signal.stream = load("res://assets/audio/treasure_found.wav") as AudioStreamWAV
	find_signal.volume_db = -10.0
	add_child(find_signal)


func _create_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(16.0, 14.0)
	panel.size = Vector2(608.0, 80.0)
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


func _new_label(parent: Control, size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", size)
	parent.add_child(label)
	return label


func generate_cache_locations(seed_value: int, selected_difficulty: int) -> Array[Vector2]:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var count: int = CACHE_COUNTS[clampi(selected_difficulty, 0, CACHE_COUNTS.size() - 1)]
	var points: Array[Vector2] = []
	var attempts := 0
	while points.size() < count and attempts < 400:
		attempts += 1
		var candidate := Vector2(rng.randf_range(-230.0, 230.0), rng.randf_range(-110.0, 110.0))
		if candidate.length() < 92.0:
			continue
		var spaced := true
		for point in points:
			if candidate.distance_to(point) < 105.0:
				spaced = false
				break
		if spaced:
			points.append(candidate)
	return points


func start_hunt() -> void:
	if started or finished:
		return
	started = true
	remaining_time = TIME_LIMITS[difficulty]
	player_position = Vector2.ZERO
	if is_instance_valid(animal_sprite):
		animal_sprite.position = player_position


func move_to(position: Vector2) -> void:
	if not started or finished:
		return
	player_position = Vector2(
		clampf(position.x, FIELD_BOUNDS.position.x, FIELD_BOUNDS.end.x),
		clampf(position.y, FIELD_BOUNDS.position.y, FIELD_BOUNDS.end.y)
	)
	if is_instance_valid(animal_sprite):
		animal_sprite.position = player_position


func step_clock(delta: float) -> void:
	if not started or finished or delta <= 0.0:
		return
	remaining_time = maxf(0.0, remaining_time - delta)
	if remaining_time <= 0.0:
		_finish_hunt(false)
	_update_hud()


func _dig_nearby() -> bool:
	if not started or finished:
		return false
	digs += 1
	var nearest_index := -1
	var nearest_distance := 35.0
	for index in cache_locations.size():
		if found_caches.has(index):
			continue
		var distance := player_position.distance_to(cache_locations[index])
		if distance <= nearest_distance:
			nearest_distance = distance
			nearest_index = index
	if nearest_index < 0:
		_update_hud()
		return false
	found_caches[nearest_index] = true
	if is_instance_valid(find_signal):
		find_signal.play()
	score += 250 + roundi(remaining_time * 2.0)
	if found_caches.size() == cache_locations.size():
		_finish_hunt(true)
	_update_hud()
	queue_redraw()
	return true


func _finish_hunt(victory: bool) -> void:
	if finished:
		return
	finished = true
	won = victory
	if won:
		score += roundi(remaining_time * 15.0)
		var records := _load_records()
		var old_best := float(records.get(_record_key(), 0.0))
		if old_best <= 0.0 or elapsed_time() < old_best:
			records[_record_key()] = snappedf(elapsed_time(), 0.01)
			_save_records(records)
			best_time = elapsed_time()
	var claim_key := "treasure_hunt:%s:%s:%s" % [Time.get_date_string_from_system(), selected_creature_id, DIFFICULTIES[difficulty]]
	var reward: Dictionary = inventory.grant_currency(15 + (35 if won else 0), claim_key)
	if bool(reward.get("ok", false)):
		profile_store.grant_xp(selected_creature_id, 20 + (45 if won else 0))
	_update_hud()
	queue_redraw()


func elapsed_time() -> float:
	return TIME_LIMITS[difficulty] - remaining_time


func _reset_hunt() -> void:
	started = false
	finished = false
	won = false
	remaining_time = 0.0
	score = 0
	digs = 0
	player_position = Vector2.ZERO
	found_caches.clear()
	cache_locations = generate_cache_locations(daily_seed, difficulty)
	if is_instance_valid(animal_sprite):
		animal_sprite.position = player_position
	_update_hud()
	queue_redraw()


func _update_hud() -> void:
	if not is_instance_valid(hud_status):
		return
	if not started:
		hud_status.text = "CAÇA ÀS SEMENTES  ·  %s" % selected_creature_name
		hud_hint.text = "1 Explorador  ·  2 Rastreador  ·  3 Naturalista  ·  ENTER iniciar"
		hud_detail.text = "WASD move  ·  Aproxime-se do brilho e pressione ESPAÇO para escavar  ·  ESC bosque"
		hud_result.text = "Recorde: %s" % _format_time(best_time)
	elif not finished:
		var nearest := _nearest_unfound_distance()
		var warmth := "muito longe" if nearest > 150.0 else ("morno" if nearest > 70.0 else "quente")
		hud_status.text = "SEMENTES %d/%d  ·  %.0f s  ·  %s" % [found_caches.size(), cache_locations.size(), remaining_time, selected_creature_name]
		hud_hint.text = "Pista: %s  ·  direção %s  ·  distância %.0f passos" % [warmth, _nearest_cache_direction(), nearest / 25.0]
		hud_detail.text = "WASD move  ·  ESPAÇO escava  ·  Pontos %d  ·  Escavações %d" % [score, digs]
		hud_result.text = ""
	else:
		hud_status.text = "EXPEDIÇÃO CONCLUÍDA" if won else "O TEMPO ACABOU"
		hud_hint.text = "%s  ·  %d pontos  ·  %.1f s" % [DIFFICULTIES[difficulty], score, elapsed_time()]
		hud_detail.text = "Recompensa diária de XP e Grove Tokens: uma por criatura/dificuldade"
		hud_result.text = "R repetir  ·  ESC bosque  ·  Melhor: %s" % _format_time(best_time)


func _nearest_unfound_distance() -> float:
	var nearest := FIELD_BOUNDS.size.length()
	for index in cache_locations.size():
		if found_caches.has(index):
			continue
		nearest = minf(nearest, player_position.distance_to(cache_locations[index]))
	return nearest


func _nearest_cache_direction() -> String:
	var nearest_vector := Vector2.ZERO
	var nearest := INF
	for index in cache_locations.size():
		if found_caches.has(index):
			continue
		var vector: Vector2 = cache_locations[index] - player_position
		if vector.length() < nearest:
			nearest = vector.length()
			nearest_vector = vector
	if absf(nearest_vector.x) > absf(nearest_vector.y) * 1.8:
		return "Leste" if nearest_vector.x > 0.0 else "Oeste"
	if absf(nearest_vector.y) > absf(nearest_vector.x) * 1.8:
		return "Sul" if nearest_vector.y > 0.0 else "Norte"
	if nearest_vector.x >= 0.0:
		return "Sudeste" if nearest_vector.y >= 0.0 else "Nordeste"
	return "Sudoeste" if nearest_vector.y >= 0.0 else "Noroeste"


func _draw() -> void:
	for index in cache_locations.size():
		if found_caches.has(index):
			draw_circle(cache_locations[index], 7.0, Color("#dfc46a"))
			draw_arc(cache_locations[index], 13.0, 0.0, TAU, 24, Color("#fbf0bd", 0.9), 2.0)
	var nearest_index := -1
	var nearest_distance := INF
	for index in cache_locations.size():
		if found_caches.has(index):
			continue
		var distance := player_position.distance_to(cache_locations[index])
		if distance < nearest_distance:
			nearest_index = index
			nearest_distance = distance
	if started and nearest_index >= 0 and nearest_distance < 58.0:
		var location := cache_locations[nearest_index]
		var warmth := 1.0 - nearest_distance / 58.0
		var radius := 5.0 + warmth * 7.0
		draw_circle(location, radius, Color("#e6ca70", 0.55 + warmth * 0.4))
		draw_arc(location, radius + 8.0, 0.0, TAU, 28, Color("#f4e3a1", 0.85), 2.0)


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
		push_warning("Could not save treasure hunt records.")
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


func _format_time(value: float) -> String:
	return "—" if value <= 0.0 else "%.1f s" % value
