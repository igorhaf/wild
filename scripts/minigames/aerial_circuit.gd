extends Node2D

const ProfileStoreScript = preload("res://scripts/profile_store.gd")
const EquipmentInventoryScript = preload("res://scripts/equipment_inventory.gd")
const FINISH_DISTANCE := 3200.0
const ALTITUDE_NAMES := ["baixa", "média", "alta"]
const DIFFICULTIES := ["Brisa", "Rajada", "Tempestade"]
const RIVAL_SPEEDS := [145.0, 159.0, 172.0]

var difficulty := 1
var started := false
var finished := false
var won := false
var elapsed := 0.0
var player_distance := 0.0
var rival_distance := 0.0
var altitude := 1
var wing_energy := 100.0
var tuck_timer := 0.0
var tuck_cooldown := 0.0
var score := 0
var collisions := 0
var track_items: Array[Dictionary] = []
var collected: Dictionary = {}
var profile_path := "user://anima_wilds_profile.json"
var inventory_path := "user://anima_wilds_inventory.json"
var record_path := "user://anima_wilds_aerial_circuit.json"
var profile_store
var inventory
var creature_id := "ember_fox"
var creature_name := "Ember Fox"
var flight_multiplier := 1.0
var wing_efficiency := 1.0
var status_label: Label
var route_label: Label
var energy_label: Label
var result_label: Label
var player_sprite: Sprite2D
var rival_sprite: Sprite2D
var start_signal: AudioStreamPlayer
var ring_signal: AudioStreamPlayer


func _ready() -> void:
	get_node("/root/AudioSettings").stop_ambience_track()
	get_node("/root/AudioSettings").play_music_track("res://assets/audio/music_skycanopy_windways.wav", -12.0)
	get_node("/root/AudioSettings").play_ambience_track("res://assets/audio/ambience_wind.wav", -18.0)
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		creature_id = game_state.selected_creature_id
	creature_name = _creature_name(creature_id)
	if creature_id == "amber_beetle":
		flight_multiplier = 1.08
		wing_efficiency = 0.84
	profile_store = ProfileStoreScript.new(profile_path)
	inventory = EquipmentInventoryScript.new(inventory_path)
	_build_course()
	_build_ui()
	player_sprite = _create_racer(creature_id, "PlayerSkywing", Vector2(210.0, 180.0), 0.105)
	rival_sprite = _create_racer("amber_beetle", "AmberBeetleRival", Vector2(385.0, 170.0), 0.085)
	player_sprite.z_index = 5
	rival_sprite.z_index = 5
	_build_audio()
	_update_hud()
	queue_redraw()


func _process(delta: float) -> void:
	if started and not finished:
		step_circuit(delta, 0, Input.is_key_pressed(KEY_SPACE), false)
		_update_hud()
		queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE:
		get_tree().change_scene_to_file("res://scenes/exploration.tscn")
	elif finished and event.keycode == KEY_R:
		_reset_circuit()
	elif not started:
		match event.keycode:
			KEY_1: difficulty = 0
			KEY_2: difficulty = 1
			KEY_3: difficulty = 2
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE: start_circuit()
		_build_course()
		_update_hud()
		queue_redraw()
	elif not finished:
		if event.keycode in [KEY_A, KEY_LEFT]:
			altitude = maxi(0, altitude - 1)
		elif event.keycode in [KEY_D, KEY_RIGHT]:
			altitude = mini(2, altitude + 1)
		elif event.keycode == KEY_SHIFT:
			_try_tuck()
		_update_hud()
		queue_redraw()


func _exit_tree() -> void:
	for player in [start_signal, ring_signal]:
		if is_instance_valid(player):
			player.stop()
			player.stream = null


func _build_course() -> void:
	track_items.clear()
	collected.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = Time.get_date_string_from_system().hash() ^ (difficulty * 32831)
	var kinds := ["ring", "thermal", "cloud", "updraft"]
	var index := 0
	for distance in range(260, int(FINISH_DISTANCE), 190):
		track_items.append({"distance": float(distance), "altitude": rng.randi_range(0, 2), "kind": kinds[rng.randi_range(0, kinds.size() - 1)]})
		index += 1
	if index >= 4:
		track_items[0].kind = "ring"
		track_items[1].kind = "thermal"
		track_items[2].kind = "cloud"


func start_circuit() -> void:
	if started or finished:
		return
	started = true
	if is_instance_valid(start_signal):
		start_signal.play()


func step_circuit(delta: float, altitude_delta: int = 0, flap: bool = false, tuck: bool = false) -> void:
	if not started or finished or delta <= 0.0:
		return
	altitude = clampi(altitude + altitude_delta, 0, 2)
	if tuck:
		_try_tuck()
	var previous_distance := player_distance
	elapsed += delta
	if flap and wing_energy > 0.0:
		wing_energy = maxf(0.0, wing_energy - 25.0 * wing_efficiency * delta)
		player_distance += 207.0 * flight_multiplier * delta
	else:
		wing_energy = minf(100.0, wing_energy + 12.0 * delta)
		player_distance += 145.0 * flight_multiplier * delta
	# Gliding naturally loses height; thermal rings restore control when collected.
	if not flap and int(elapsed * 0.48) > int((elapsed - delta) * 0.48):
		altitude = maxi(0, altitude - 1)
	rival_distance += RIVAL_SPEEDS[difficulty] * delta
	tuck_timer = maxf(0.0, tuck_timer - delta)
	tuck_cooldown = maxf(0.0, tuck_cooldown - delta)
	_resolve_course(previous_distance, player_distance)
	if player_distance >= FINISH_DISTANCE or rival_distance >= FINISH_DISTANCE:
		_finish_circuit()


func _try_tuck() -> void:
	if tuck_cooldown <= 0.0 and wing_energy >= 8.0:
		tuck_timer = 0.5
		tuck_cooldown = 1.7
		wing_energy = maxf(0.0, wing_energy - 8.0)


func _resolve_course(previous: float, current: float) -> void:
	for index in track_items.size():
		if collected.has(index):
			continue
		var item: Dictionary = track_items[index]
		if float(item.distance) <= previous or float(item.distance) > current:
			continue
		collected[index] = true
		if int(item.altitude) != altitude:
			continue
		match str(item.kind):
			"ring":
				score += 150
				if is_instance_valid(ring_signal):
					ring_signal.play()
			"thermal":
				wing_energy = minf(100.0, wing_energy + 35.0)
				altitude = mini(2, altitude + 1)
				score += 45
			"updraft":
				player_distance += 75.0
				altitude = mini(2, altitude + 1)
				score += 60
			"cloud":
				if tuck_timer <= 0.0:
					collisions += 1
					player_distance = maxf(previous + 15.0, player_distance - 115.0)
					wing_energy = maxf(0.0, wing_energy - 15.0)


func _finish_circuit() -> void:
	if finished:
		return
	finished = true
	won = player_distance >= FINISH_DISTANCE and player_distance >= rival_distance
	if won:
		score += 500 + roundi(wing_energy * 3.0) + maxi(0, 1250 - roundi(elapsed * 22.0))
	var key := "%s:%s" % [DIFFICULTIES[difficulty], creature_id]
	var records := _load_records()
	var best := float(records.get(key, 0.0))
	if won and (best <= 0.0 or elapsed < best):
		records[key] = snappedf(elapsed, 0.01)
		_save_records(records)
	var claim := "aerial_circuit:%s:%s:%s" % [Time.get_date_string_from_system(), creature_id, DIFFICULTIES[difficulty]]
	var reward: Dictionary = inventory.grant_currency(25 + (25 if won else 0), claim)
	if bool(reward.get("ok", false)):
		profile_store.grant_xp(creature_id, 35 + (40 if won else 0))
	_update_hud()
	queue_redraw()


func _reset_circuit() -> void:
	started = false
	finished = false
	won = false
	elapsed = 0.0
	player_distance = 0.0
	rival_distance = 0.0
	altitude = 1
	wing_energy = 100.0
	tuck_timer = 0.0
	tuck_cooldown = 0.0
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
	style.bg_color = Color("#1b2940eb")
	style.border_color = Color("#ddca92")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	status_label = _new_label(stack, 12, Color("#fff0d2"))
	route_label = _new_label(stack, 10, Color("#d4deea"))
	energy_label = _new_label(stack, 10, Color("#f2db9a"))
	result_label = _new_label(stack, 11, Color("#e8cf91"))


func _new_label(parent: Control, size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", size)
	parent.add_child(label)
	return label


func _create_racer(id: String, node_name: String, at: Vector2, scale_value: float) -> Sprite2D:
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
	start_signal.name = "AerialCircuitStartSignal"
	start_signal.stream = load("res://assets/audio/aerial_circuit_start.wav") as AudioStreamWAV
	start_signal.volume_db = -9.0
	add_child(start_signal)
	ring_signal = AudioStreamPlayer.new()
	ring_signal.bus = "SFX"
	ring_signal.name = "SkyRingPickupSignal"
	ring_signal.stream = load("res://assets/audio/aerial_ring.wav") as AudioStreamWAV
	ring_signal.volume_db = -12.0
	add_child(ring_signal)


func _update_hud() -> void:
	if not is_instance_valid(status_label):
		return
	var specialization := "  ·  Voo natural" if creature_id == "amber_beetle" else ""
	if not started:
		status_label.text = "CIRCUITO AÉREO  ·  %s%s" % [creature_name, specialization]
		route_label.text = "1 Brisa  ·  2 Rajada  ·  3 Tempestade  ·  ENTER decolar  ·  ESC bosque"
		energy_label.text = "Tutorial: A/D altitude  ·  SEGURE ESPAÇO bater asas  ·  SHIFT recolher asas  ·  anéis e térmicas"
		result_label.text = "Recorde: %s" % _format_time(_best_time())
	elif not finished:
		status_label.text = "CIRCUITO  ·  %s  ·  %.0f / %.0f m  ·  Besouro %.0f m" % [creature_name, player_distance, FINISH_DISTANCE, rival_distance]
		route_label.text = "Altitude %s  ·  Anéis %d  ·  Choques %d  ·  Pontos %d" % [ALTITUDE_NAMES[altitude], _ring_count(), collisions, score]
		energy_label.text = "Energia das asas %d%%  ·  A/D altitude  ·  Espaço voar  ·  Shift esquiva" % roundi(wing_energy)
		result_label.text = ""
	else:
		status_label.text = "CHEGADA  ·  %s" % ("VOCÊ VENCEU" if won else "O BESOURO CHEGOU PRIMEIRO")
		route_label.text = "%s  ·  %.2f s  ·  %d pontos  ·  %d choques" % [DIFFICULTIES[difficulty], elapsed, score, collisions]
		energy_label.text = "Recompensa diária de XP e Grove Tokens; recorde por criatura/dificuldade"
		result_label.text = "R repetir  ·  ESC voltar ao bosque  ·  Recorde %s" % _format_time(_best_time())


func _ring_count() -> int:
	var count := 0
	for index in collected:
		if str(track_items[int(index)].kind) == "ring":
			count += 1
	return count


func _draw() -> void:
	var scroll := fposmod(player_distance, 34.0)
	draw_rect(Rect2(Vector2.ZERO, Vector2(640.0, 360.0)), Color("#7aaac4"))
	for y in range(0, 360, 3):
		var tint := float(y) / 360.0
		draw_rect(Rect2(Vector2(0.0, float(y)), Vector2(640.0, 3.0)), Color("#91c3d4").lerp(Color("#293a62"), tint))
	draw_colored_polygon(PackedVector2Array([Vector2(40.0, 0.0), Vector2(82.0, 0.0), Vector2(210.0, 342.0), Vector2(147.0, 342.0)]), Color("#fff0be", 0.1))
	draw_colored_polygon(PackedVector2Array([Vector2(470.0, 0.0), Vector2(506.0, 0.0), Vector2(444.0, 342.0), Vector2(402.0, 342.0)]), Color("#fff0be", 0.08))
	for y in [110.0, 226.0]:
		draw_line(Vector2(0.0, y), Vector2(640.0, y), Color("#e4e7d1", 0.35), 2.0)
	for index in range(13):
		var cloud_x := fposmod(float(index * 101) - scroll * 0.28, 740.0) - 50.0
		var cloud_y := 42.0 + float((index * 67) % 275)
		for puff in 3:
			draw_circle(Vector2(cloud_x + puff * 13.0, cloud_y + (puff % 2) * 3.0), 8.0 + float((index + puff) % 4), Color("#f4f1df", 0.34))
	for index in track_items.size():
		if collected.has(index):
			continue
		var item: Dictionary = track_items[index]
		var relative := float(item.distance) - player_distance
		if relative < -45.0 or relative > 710.0:
			continue
		var item_x := 186.0 + int(item.altitude) * 145.0
		var item_y := 325.0 - relative * 0.29
		match str(item.kind):
			"ring":
				draw_arc(Vector2(item_x, item_y), 17.0, 0.0, TAU, 32, Color("#ffe69e"), 4.0)
				draw_arc(Vector2(item_x, item_y), 11.0, 0.0, TAU, 32, Color("#fff9df", 0.8), 1.5)
			"thermal":
				for ribbon in 3:
					draw_line(Vector2(item_x + ribbon * 8.0, item_y + 15.0), Vector2(item_x + ribbon * 8.0 - 5.0, item_y - 15.0), Color("#f5c77a", 0.85), 3.0)
			"updraft": draw_arc(Vector2(item_x, item_y), 15.0, 0.1, TAU * 0.85, 24, Color("#a9eef0"), 3.0)
			"cloud":
				for puff in 3:
					draw_circle(Vector2(item_x + puff * 13.0, item_y + (puff % 2) * 5.0), 11.0, Color("#66738b"))
	if is_instance_valid(player_sprite):
		player_sprite.position.x = 190.0 + altitude * 145.0
		player_sprite.position.y = 178.0 + sin(elapsed * 8.0) * 5.0
		player_sprite.modulate = Color("#fff0c5") if tuck_timer > 0.0 else Color.WHITE
	if is_instance_valid(rival_sprite):
		rival_sprite.position.y = clampf(166.0 - (rival_distance - player_distance) * 0.075, 95.0, 278.0)
	for x in range(0, 640, 44):
		draw_line(Vector2(float(x) - scroll, 355.0), Vector2(float(x + 14) - scroll, 350.0), Color("#e6e2ca", 0.44), 1.0)
	if not started:
		draw_string(ThemeDB.fallback_font, Vector2(212.0, 191.0), "SKYWING DERBY", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#fff2d6"))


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
		push_warning("Could not save the local aerial circuit record.")
		return
	file.store_string(JSON.stringify(records, "\t") + "\n")
	file.close()


func _format_time(value: float) -> String:
	return "—" if value <= 0.0 else "%.2f s" % value
