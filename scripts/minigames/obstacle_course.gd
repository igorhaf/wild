extends Node2D

const ProfileStoreScript = preload("res://scripts/profile_store.gd")
const EquipmentInventoryScript = preload("res://scripts/equipment_inventory.gd")
const FINISH_DISTANCE := 3600.0
const LANES := ["esquerda", "centro", "direita"]
const DIFFICULTIES := ["Trilha", "Desafio", "Vendaval"]
const RIVAL_SPEEDS := [145.0, 159.0, 173.0]

var difficulty := 1
var started := false
var finished := false
var won := false
var elapsed := 0.0
var player_distance := 0.0
var rival_distance := 0.0
var lane := 1
var stamina := 100.0
var jump_timer := 0.0
var jump_cooldown := 0.0
var duck_timer := 0.0
var duck_cooldown := 0.0
var score := 0
var collisions := 0
var track_items: Array[Dictionary] = []
var cleared: Dictionary = {}
var profile_path := "user://anima_wilds_profile.json"
var inventory_path := "user://anima_wilds_inventory.json"
var record_path := "user://anima_wilds_obstacle_course.json"
var profile_store
var inventory
var creature_id := "ember_fox"
var creature_name := "Ember Fox"
var jump_multiplier := 1.0
var obstacle_resistance := 1.0
var status_label: Label
var route_label: Label
var stamina_label: Label
var result_label: Label
var player_sprite: Sprite2D
var rival_sprite: Sprite2D
var start_signal: AudioStreamPlayer
var clear_signal: AudioStreamPlayer


func _ready() -> void:
	get_node("/root/AudioSettings").stop_ambience_track()
	get_node("/root/AudioSettings").play_music_track("res://assets/audio/music_sunmeadow_canopy.wav", -12.0)
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		creature_id = game_state.selected_creature_id
	creature_name = _creature_name(creature_id)
	if creature_id == "river_otter":
		jump_multiplier = 1.2
	if creature_id == "moss_badger":
		obstacle_resistance = 0.72
	profile_store = ProfileStoreScript.new(profile_path)
	inventory = EquipmentInventoryScript.new(inventory_path)
	_build_course()
	_build_ui()
	player_sprite = _create_animal(creature_id, "PlayerObstacleAnimal", Vector2(220.0, 285.0), 0.105)
	rival_sprite = _create_animal("moss_badger", "MossBadgerCourseRival", Vector2(382.0, 250.0), 0.085)
	player_sprite.z_index = 5
	rival_sprite.z_index = 5
	_build_audio()
	_update_hud()
	queue_redraw()


func _process(delta: float) -> void:
	if started and not finished:
		step_course(delta, 0, Input.is_key_pressed(KEY_W), false, false)
		_update_hud()
		queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE:
		get_tree().change_scene_to_file("res://scenes/exploration.tscn")
	elif finished and event.keycode == KEY_R:
		_reset_course()
	elif not started:
		match event.keycode:
			KEY_1: difficulty = 0
			KEY_2: difficulty = 1
			KEY_3: difficulty = 2
			KEY_ENTER, KEY_KP_ENTER: start_course()
		_build_course()
		_update_hud()
		queue_redraw()
	elif not finished:
		if event.keycode in [KEY_A, KEY_LEFT]:
			lane = maxi(0, lane - 1)
		elif event.keycode in [KEY_D, KEY_RIGHT]:
			lane = mini(2, lane + 1)
		elif event.keycode == KEY_SPACE:
			_try_jump()
		elif event.keycode == KEY_SHIFT:
			_try_duck()
		_update_hud()
		queue_redraw()


func _exit_tree() -> void:
	for player in [start_signal, clear_signal]:
		if is_instance_valid(player):
			player.stop()
			player.stream = null


func _build_course() -> void:
	track_items.clear()
	cleared.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = Time.get_date_string_from_system().hash() ^ (difficulty * 55259)
	var kinds := ["log", "gap", "branch", "boulder", "berries"]
	var position_index := 0
	for distance in range(260, int(FINISH_DISTANCE), 175):
		var item_kind: String = kinds[rng.randi_range(0, kinds.size() - 1)]
		track_items.append({"distance": float(distance), "lane": rng.randi_range(0, 2), "kind": item_kind})
		position_index += 1
	if position_index >= 5:
		track_items[0].kind = "log"
		track_items[1].kind = "branch"
		track_items[2].kind = "gap"
		track_items[3].kind = "boulder"
		track_items[4].kind = "berries"


func start_course() -> void:
	if started or finished:
		return
	started = true
	if is_instance_valid(start_signal):
		start_signal.play()


func step_course(delta: float, lane_delta: int = 0, sprint: bool = false, jump: bool = false, duck: bool = false) -> void:
	if not started or finished or delta <= 0.0:
		return
	lane = clampi(lane + lane_delta, 0, 2)
	if jump:
		_try_jump()
	if duck:
		_try_duck()
	var previous_distance := player_distance
	elapsed += delta
	if sprint and stamina > 0.0:
		stamina = maxf(0.0, stamina - 37.0 * delta)
		player_distance += 198.0 * delta
	else:
		stamina = minf(100.0, stamina + 19.0 * delta)
		player_distance += 148.0 * delta
	jump_timer = maxf(0.0, jump_timer - delta)
	jump_cooldown = maxf(0.0, jump_cooldown - delta)
	duck_timer = maxf(0.0, duck_timer - delta)
	duck_cooldown = maxf(0.0, duck_cooldown - delta)
	rival_distance += RIVAL_SPEEDS[difficulty] * delta
	_resolve_hazards(previous_distance, player_distance)
	if player_distance >= FINISH_DISTANCE or rival_distance >= FINISH_DISTANCE:
		_finish_course()


func _try_jump() -> void:
	if jump_cooldown <= 0.0 and stamina >= 6.0:
		jump_timer = 0.52 * jump_multiplier
		jump_cooldown = 1.0
		stamina = maxf(0.0, stamina - 6.0)


func _try_duck() -> void:
	if duck_cooldown <= 0.0 and stamina >= 5.0:
		duck_timer = 0.58
		duck_cooldown = 0.95
		stamina = maxf(0.0, stamina - 5.0)


func _resolve_hazards(previous: float, current: float) -> void:
	for index in track_items.size():
		if cleared.has(index):
			continue
		var item: Dictionary = track_items[index]
		if float(item.distance) <= previous or float(item.distance) > current:
			continue
		cleared[index] = true
		if int(item.lane) != lane:
			continue
		var avoided := false
		match str(item.kind):
			"log", "gap": avoided = jump_timer > 0.0
			"branch": avoided = duck_timer > 0.0
			"boulder": avoided = jump_timer > 0.0 or duck_timer > 0.0
			"berries":
				score += 100
				if is_instance_valid(clear_signal):
					clear_signal.play()
		if str(item.kind) != "berries" and not avoided:
			collisions += 1
			var loss := 105.0 * obstacle_resistance
			player_distance = maxf(previous + 15.0, player_distance - loss)
			stamina = maxf(0.0, stamina - 18.0 * obstacle_resistance)


func _finish_course() -> void:
	if finished:
		return
	finished = true
	won = player_distance >= FINISH_DISTANCE and player_distance >= rival_distance
	if won:
		score += 500 + roundi(stamina * 3.0) + maxi(0, 1300 - roundi(elapsed * 23.0))
	var key := "%s:%s" % [DIFFICULTIES[difficulty], creature_id]
	var records := _load_records()
	var best := float(records.get(key, 0.0))
	if won and (best <= 0.0 or elapsed < best):
		records[key] = snappedf(elapsed, 0.01)
		_save_records(records)
	var claim := "obstacle_course:%s:%s:%s" % [Time.get_date_string_from_system(), creature_id, DIFFICULTIES[difficulty]]
	var reward: Dictionary = inventory.grant_currency(25 + (25 if won else 0), claim)
	if bool(reward.get("ok", false)):
		profile_store.grant_xp(creature_id, 35 + (40 if won else 0))
	_update_hud()
	queue_redraw()


func _reset_course() -> void:
	started = false
	finished = false
	won = false
	elapsed = 0.0
	player_distance = 0.0
	rival_distance = 0.0
	lane = 1
	stamina = 100.0
	jump_timer = 0.0
	jump_cooldown = 0.0
	duck_timer = 0.0
	duck_cooldown = 0.0
	score = 0
	collisions = 0
	_build_course()
	_update_hud()
	queue_redraw()


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(16.0, 14.0)
	panel.size = Vector2(608.0, 82.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#282b26ec")
	style.border_color = Color("#a2c28a")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	status_label = _new_label(stack, 12, Color("#f4e7c3"))
	route_label = _new_label(stack, 10, Color("#c1d5aa"))
	stamina_label = _new_label(stack, 10, Color("#e8d38d"))
	result_label = _new_label(stack, 11, Color("#f5d889"))


func _new_label(parent: Control, size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", size)
	parent.add_child(label)
	return label


func _create_animal(id: String, node_name: String, at: Vector2, scale_value: float) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = node_name
	sprite.texture = load("res://assets/creatures/%s.png" % id)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2.ONE * scale_value
	sprite.position = at
	add_child(sprite)
	return sprite


func _build_audio() -> void:
	if DisplayServer.get_name() == "headless":
		return
	start_signal = AudioStreamPlayer.new()
	start_signal.bus = "SFX"
	start_signal.name = "ObstacleCourseStartSignal"
	start_signal.stream = load("res://assets/audio/obstacle_course_start.wav") as AudioStreamWAV
	start_signal.volume_db = -9.0
	add_child(start_signal)
	clear_signal = AudioStreamPlayer.new()
	clear_signal.bus = "SFX"
	clear_signal.name = "ObstacleCourseBerrySignal"
	clear_signal.stream = load("res://assets/audio/obstacle_clear.wav") as AudioStreamWAV
	clear_signal.volume_db = -11.0
	add_child(clear_signal)


func _update_hud() -> void:
	if not is_instance_valid(status_label):
		return
	var specialty := "  ·  Salto ágil" if creature_id == "river_otter" else ("  ·  Escavação firme" if creature_id == "moss_badger" else "")
	if not started:
		status_label.text = "TRILHA DE OBSTÁCULOS  ·  %s%s" % [creature_name, specialty]
		route_label.text = "1 Trilha  ·  2 Desafio  ·  3 Vendaval  ·  ENTER largar  ·  ESC bosque"
		stamina_label.text = "Tutorial: A/D faixa  ·  ESPAÇO salto  ·  SHIFT abaixar/rolar  ·  W sprint  ·  desvie ou supere a trilha"
		result_label.text = "Recorde: %s" % _format_time(_best_time())
	elif not finished:
		status_label.text = "PROVA  ·  %s  ·  %.0f / %.0f m  ·  Texugo %.0f m" % [creature_name, player_distance, FINISH_DISTANCE, rival_distance]
		route_label.text = "Faixa %s  ·  Coletas %d  ·  Choques %d  ·  Pontos %d" % [LANES[lane], _berry_count(), collisions, score]
		stamina_label.text = "Fôlego %d%%  ·  A/D faixa  ·  Espaço salto  ·  Shift abaixar  ·  W sprint" % roundi(stamina)
		result_label.text = ""
	else:
		status_label.text = "CHEGADA  ·  %s" % ("VOCÊ VENCEU" if won else "O TEXUGO CHEGOU PRIMEIRO")
		route_label.text = "%s  ·  %.2f s  ·  %d pontos  ·  %d choques" % [DIFFICULTIES[difficulty], elapsed, score, collisions]
		stamina_label.text = "Recompensa diária de XP e Grove Tokens; recorde por criatura/dificuldade"
		result_label.text = "R repetir  ·  ESC voltar ao bosque  ·  Recorde %s" % _format_time(_best_time())


func _berry_count() -> int:
	var count := 0
	for index in cleared:
		if str(track_items[int(index)].kind) == "berries":
			count += 1
	return count


func _draw() -> void:
	var scroll := fposmod(player_distance, 28.0)
	draw_rect(Rect2(Vector2.ZERO, Vector2(640.0, 360.0)), Color("#33523e"))
	for y in range(0, 360, 3):
		var tint := float(y) / 360.0
		draw_rect(Rect2(Vector2(0.0, float(y)), Vector2(640.0, 3.0)), Color("#59724c").lerp(Color("#6f543e"), tint * 0.62))
	draw_colored_polygon(PackedVector2Array([Vector2(0.0, 100.0), Vector2(120.0, 120.0), Vector2(130.0, 250.0), Vector2(0.0, 280.0)]), Color("#2e463a", 0.56))
	draw_colored_polygon(PackedVector2Array([Vector2(640.0, 82.0), Vector2(514.0, 122.0), Vector2(505.0, 260.0), Vector2(640.0, 285.0)]), Color("#2c483c", 0.62))
	for lane_index in range(3):
		var lane_y := 154.0 + lane_index * 82.0
		draw_line(Vector2(132.0, lane_y + 52.0), Vector2(520.0, lane_y + 52.0), Color("#c1ad79", 0.42), 2.0)
	for index in range(16):
		var leaf_x := fposmod(float(index * 71) - scroll, 690.0) - 22.0
		var leaf_y := 128.0 + float((index * 43) % 205)
		draw_line(Vector2(leaf_x, leaf_y + 12.0), Vector2(leaf_x + 7.0, leaf_y - 12.0), Color("#9bb474", 0.7), 2.5)
	for index in track_items.size():
		if cleared.has(index):
			continue
		var item: Dictionary = track_items[index]
		var relative := float(item.distance) - player_distance
		if relative < -50.0 or relative > 740.0:
			continue
		var x := 170.0 + int(item.lane) * 145.0
		var y := 329.0 - relative * 0.29
		match str(item.kind):
			"log":
				draw_rect(Rect2(Vector2(x - 17.0, y - 8.0), Vector2(34.0, 16.0)), Color("#915d3d"))
				draw_circle(Vector2(x - 13.0, y), 8.0, Color("#c28d58"))
			"gap":
				draw_rect(Rect2(Vector2(x - 25.0, y - 8.0), Vector2(50.0, 18.0)), Color("#182826"))
			"branch":
				draw_line(Vector2(x - 22.0, y - 18.0), Vector2(x + 22.0, y - 18.0), Color("#825c42"), 10.0)
			"boulder": draw_circle(Vector2(x, y - 3.0), 17.0, Color("#aaa58b"))
			"berries":
				for berry in 3:
					draw_circle(Vector2(x + berry * 8.0 - 8.0, y - 2.0), 6.0, Color("#cf6b64"))
	if is_instance_valid(player_sprite):
		player_sprite.position.x = 185.0 + lane * 145.0
		player_sprite.position.y = 285.0 - (18.0 if jump_timer > 0.0 else 0.0) + sin(elapsed * 8.0) * 2.0
		player_sprite.scale.y = 0.075 if duck_timer > 0.0 else 0.105
		player_sprite.modulate = Color("#ffe09b") if jump_timer > 0.0 or duck_timer > 0.0 else Color.WHITE
	if is_instance_valid(rival_sprite):
		rival_sprite.position.y = clampf(250.0 - (rival_distance - player_distance) * 0.08, 135.0, 326.0)
	for x in range(36, 640, 36):
		draw_rect(Rect2(Vector2(float(x) - scroll, 346.0), Vector2(20.0, 3.0)), Color("#d2bd81", 0.55))
	if not started:
		draw_string(ThemeDB.fallback_font, Vector2(174.0, 190.0), "ROOKROOT OBSTACLE RUN", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("#f1e4bd"))


func _creature_name(id: String) -> String:
	var file := FileAccess.open("res://content/arena_roster.json", FileAccess.READ)
	if file == null:
		return id.replace("_", " ").capitalize()
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	for fighter in data.get("fighters", []):
		if str(fighter.get("id", "")) == id:
			var title := str(fighter.get("title", id)).split("·")
			return str(title[title.size() - 1]).strip_edges() if title.size() > 1 else str(title[0]).strip_edges()
	return id.replace("_", " ").capitalize()


func _best_time() -> float:
	return float(_load_records().get("%s:%s" % [DIFFICULTIES[difficulty], creature_id], 0.0))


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
		push_warning("Could not save the local obstacle course record.")
		return
	file.store_string(JSON.stringify(records, "\t") + "\n")
	file.close()


func _format_time(value: float) -> String:
	return "—" if value <= 0.0 else "%.2f s" % value
