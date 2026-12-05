extends Node2D

const ProfileStoreScript = preload("res://scripts/profile_store.gd")
const EquipmentInventoryScript = preload("res://scripts/equipment_inventory.gd")
const FINISH_DISTANCE := 3200.0
const DEPTH_NAMES := ["superfície", "recife", "fundo"]
const DIFFICULTIES := ["Lago", "Corrente", "Maré"]
const RIVAL_SPEEDS := [145.0, 158.0, 171.0]
const TRACK_SPACING := 190.0

var difficulty := 1
var race_started := false
var race_finished := false
var player_won := false
var elapsed := 0.0
var player_distance := 0.0
var rival_distance := 0.0
var depth_lane := 1
var oxygen := 100.0
var dash_timer := 0.0
var dash_cooldown := 0.0
var score := 0
var collisions := 0
var collected: Dictionary = {}
var track_items: Array[Dictionary] = []
var profile_path := "user://anima_wilds_profile.json"
var inventory_path := "user://anima_wilds_inventory.json"
var record_path := "user://anima_wilds_aquatic_race.json"
var profile_store
var inventory
var selected_creature_id := "ember_fox"
var selected_creature_name := "Ember Fox"
var swim_multiplier := 1.0
var oxygen_multiplier := 1.0
var status_label: Label
var course_label: Label
var oxygen_label: Label
var result_label: Label
var player_sprite: Sprite2D
var rival_sprite: Sprite2D
var start_signal: AudioStreamPlayer
var pearl_signal: AudioStreamPlayer


func _ready() -> void:
	get_node("/root/AudioSettings").stop_ambience_track()
	get_node("/root/AudioSettings").play_music_track("res://assets/audio/music_reedwater_delta.wav", -12.0)
	get_node("/root/AudioSettings").play_ambience_track("res://assets/audio/ambience_water.wav", -17.0)
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		selected_creature_id = game_state.selected_creature_id
	selected_creature_name = _creature_name(selected_creature_id)
	if selected_creature_id == "river_otter":
		swim_multiplier = 1.08
		oxygen_multiplier = 0.82
	profile_store = ProfileStoreScript.new(profile_path)
	inventory = EquipmentInventoryScript.new(inventory_path)
	_build_track()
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
		_build_track()
		_update_hud()
		queue_redraw()
	elif not race_finished:
		if event.keycode in [KEY_A, KEY_LEFT]:
			depth_lane = maxi(0, depth_lane - 1)
		elif event.keycode in [KEY_D, KEY_RIGHT]:
			depth_lane = mini(2, depth_lane + 1)
		elif event.keycode == KEY_SHIFT:
			_try_dash()
		_update_hud()
		queue_redraw()


func _exit_tree() -> void:
	for player in [start_signal, pearl_signal]:
		if is_instance_valid(player):
			player.stop()
			player.stream = null


func _build_track() -> void:
	track_items.clear()
	collected.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = Time.get_date_string_from_system().hash() ^ (difficulty * 17011)
	var kinds := ["pearl", "kelp", "bubble", "current"]
	var count := 0
	for distance in range(260, int(FINISH_DISTANCE), int(TRACK_SPACING)):
		track_items.append({"distance": float(distance), "lane": rng.randi_range(0, 2), "kind": kinds[rng.randi_range(0, kinds.size() - 1)]})
		count += 1
	# Keep a guaranteed pearl, air bubble and kelp obstacle on every daily course.
	if count >= 4:
		track_items[0].kind = "pearl"
		track_items[1].kind = "bubble"
		track_items[2].kind = "kelp"


func start_race() -> void:
	if race_started or race_finished:
		return
	race_started = true
	if is_instance_valid(start_signal):
		start_signal.play()


func step_race(delta: float, lane_delta: int = 0, sprint: bool = false, dash: bool = false) -> void:
	if not race_started or race_finished or delta <= 0.0:
		return
	depth_lane = clampi(depth_lane + lane_delta, 0, 2)
	if dash:
		_try_dash()
	var previous_distance := player_distance
	elapsed += delta
	var base_speed := 146.0 * swim_multiplier
	if sprint and oxygen > 0.0:
		oxygen = maxf(0.0, oxygen - 27.0 * oxygen_multiplier * delta)
		player_distance += 208.0 * swim_multiplier * delta
	else:
		oxygen = minf(100.0, oxygen + 10.0 * delta)
		player_distance += base_speed * delta
	rival_distance += RIVAL_SPEEDS[difficulty] * delta
	dash_timer = maxf(0.0, dash_timer - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	_resolve_track_items(previous_distance, player_distance)
	if player_distance >= FINISH_DISTANCE or rival_distance >= FINISH_DISTANCE:
		_finish_race()


func _try_dash() -> void:
	if dash_cooldown <= 0.0 and oxygen >= 7.0:
		dash_timer = 0.48
		dash_cooldown = 1.8
		oxygen = maxf(0.0, oxygen - 7.0)


func _resolve_track_items(previous: float, current: float) -> void:
	for index in track_items.size():
		if collected.has(index):
			continue
		var item: Dictionary = track_items[index]
		if float(item.distance) <= previous or float(item.distance) > current:
			continue
		collected[index] = true
		if int(item.lane) != depth_lane:
			continue
		match str(item.kind):
			"pearl":
				score += 125
				if is_instance_valid(pearl_signal):
					pearl_signal.play()
			"bubble":
				oxygen = minf(100.0, oxygen + 32.0)
				score += 35
			"current":
				player_distance += 65.0
				score += 55
			"kelp":
				if dash_timer <= 0.0:
					collisions += 1
					player_distance = maxf(previous + 15.0, player_distance - 105.0)
					oxygen = maxf(0.0, oxygen - 12.0)


func _finish_race() -> void:
	if race_finished:
		return
	race_finished = true
	player_won = player_distance >= FINISH_DISTANCE and player_distance >= rival_distance
	if player_won:
		score += 450 + roundi(oxygen * 3.0) + maxi(0, 1200 - roundi(elapsed * 22.0))
	var record_key := "%s:%s" % [DIFFICULTIES[difficulty], selected_creature_id]
	var records := _load_records()
	var best := float(records.get(record_key, 0.0))
	if player_won and (best <= 0.0 or elapsed < best):
		records[record_key] = snappedf(elapsed, 0.01)
		_save_records(records)
	var day := Time.get_date_string_from_system()
	var claim_key := "aquatic_race:%s:%s:%s" % [day, selected_creature_id, DIFFICULTIES[difficulty]]
	var reward: Dictionary = inventory.grant_currency(25 + (25 if player_won else 0), claim_key)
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
	depth_lane = 1
	oxygen = 100.0
	dash_timer = 0.0
	dash_cooldown = 0.0
	score = 0
	collisions = 0
	_build_track()
	_update_hud()
	queue_redraw()


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(16.0, 14.0)
	panel.size = Vector2(608.0, 82.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#102a36e8")
	style.border_color = Color("#84d2c8")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	status_label = _new_label(stack, 12, Color("#e1f3e9"))
	course_label = _new_label(stack, 10, Color("#a8e4d5"))
	oxygen_label = _new_label(stack, 10, Color("#d8df8d"))
	result_label = _new_label(stack, 11, Color("#f3dc99"))


func _new_label(parent: Control, size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", size)
	parent.add_child(label)
	return label


func _build_racers() -> void:
	player_sprite = _new_racer(selected_creature_id, "PlayerAquaticAnimal", Vector2(220.0, 282.0), 0.105)
	rival_sprite = _new_racer("river_otter", "RiverOtterRival", Vector2(382.0, 250.0), 0.09)
	player_sprite.z_index = 5
	rival_sprite.z_index = 5


func _new_racer(creature_id: String, node_name: String, at: Vector2, scale_value: float) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = node_name
	sprite.texture = load("res://assets/creatures/%s.png" % creature_id)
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
	start_signal.name = "AquaticRaceStartSignal"
	start_signal.stream = load("res://assets/audio/aquatic_race_start.wav") as AudioStreamWAV
	start_signal.volume_db = -9.0
	add_child(start_signal)
	pearl_signal = AudioStreamPlayer.new()
	pearl_signal.bus = "SFX"
	pearl_signal.name = "PearlPickupSignal"
	pearl_signal.stream = load("res://assets/audio/aquatic_pearl.wav") as AudioStreamWAV
	pearl_signal.volume_db = -12.0
	add_child(pearl_signal)


func _update_hud() -> void:
	if not is_instance_valid(status_label):
		return
	var specialization := "  ·  Nado de lontra" if selected_creature_id == "river_otter" else ""
	if not race_started:
		status_label.text = "CORRIDA DAS ÁGUAS  ·  %s%s" % [selected_creature_name, specialization]
		course_label.text = "1 Lago  ·  2 Corrente  ·  3 Maré  ·  ENTER largar  ·  ESC bosque"
		oxygen_label.text = "Tutorial: A/D profundidade  ·  SEGURE ESPAÇO sprint  ·  SHIFT impulso  ·  siga as pérolas e bolhas"
		result_label.text = "Recorde: %s" % _format_time(_best_time())
	elif not race_finished:
		status_label.text = "PROVA  ·  %s  ·  %.0f / %.0f m  ·  Lontra %.0f m" % [selected_creature_name, player_distance, FINISH_DISTANCE, rival_distance]
		course_label.text = "Profundidade: %s  ·  Pérolas %d  ·  Choques %d  ·  Pontos %d" % [DEPTH_NAMES[depth_lane], _pearl_count(), collisions, score]
		oxygen_label.text = "Oxigênio %d%%  ·  A/D mudar profundidade  ·  Espaço sprint  ·  Shift impulso" % roundi(oxygen)
		result_label.text = ""
	else:
		status_label.text = "CHEGADA  ·  %s" % ("VOCÊ VENCEU" if player_won else "A LONTRA CHEGOU PRIMEIRO")
		course_label.text = "%s  ·  %.2f s  ·  %d pontos  ·  %d choques" % [DIFFICULTIES[difficulty], elapsed, score, collisions]
		oxygen_label.text = "Recompensa diária de XP e Grove Tokens; recorde por criatura/dificuldade"
		result_label.text = "R nova prova  ·  ESC voltar ao bosque  ·  Recorde %s" % _format_time(_best_time())


func _pearl_count() -> int:
	var count := 0
	for index in collected:
		if str(track_items[int(index)].kind) == "pearl":
			count += 1
	return count


func _draw() -> void:
	var wave_offset := fposmod(player_distance, 22.0)
	draw_rect(Rect2(Vector2.ZERO, Vector2(640.0, 360.0)), Color("#145065"))
	for y in range(0, 360, 2):
		var depth := float(y) / 360.0
		var water_color := Color("#287d84").lerp(Color("#102e4b"), depth)
		draw_rect(Rect2(Vector2(0.0, float(y)), Vector2(640.0, 2.0)), water_color)
	draw_colored_polygon(PackedVector2Array([Vector2(74.0, 0.0), Vector2(112.0, 0.0), Vector2(206.0, 330.0), Vector2(156.0, 330.0)]), Color("#b8efdc", 0.055))
	draw_colored_polygon(PackedVector2Array([Vector2(484.0, 0.0), Vector2(518.0, 0.0), Vector2(462.0, 330.0), Vector2(422.0, 330.0)]), Color("#b8efdc", 0.05))
	draw_rect(Rect2(Vector2(0.0, 111.0), Vector2(640.0, 4.0)), Color("#a4dfd1", 0.68))
	draw_rect(Rect2(Vector2(0.0, 232.0), Vector2(640.0, 3.0)), Color("#76bdad", 0.45))
	draw_colored_polygon(PackedVector2Array([Vector2(0.0, 333.0), Vector2(103.0, 326.0), Vector2(170.0, 360.0), Vector2(0.0, 360.0)]), Color("#234b4d"))
	draw_colored_polygon(PackedVector2Array([Vector2(493.0, 328.0), Vector2(640.0, 320.0), Vector2(640.0, 360.0), Vector2(455.0, 360.0)]), Color("#234b4d"))
	for branch in 4:
		var left_base := Vector2(40.0 + branch * 15.0, 356.0)
		var right_base := Vector2(600.0 + branch * 12.0, 356.0)
		draw_line(left_base, left_base + Vector2(-8.0 - branch, -30.0 - branch * 4.0), Color("#75aa78"), 4.0)
		draw_line(left_base, left_base + Vector2(9.0, -24.0 - branch * 3.0), Color("#5b9e7b"), 4.0)
		draw_line(right_base, right_base + Vector2(8.0, -27.0 - branch * 3.0), Color("#6fb27e"), 4.0)
		draw_line(right_base, right_base + Vector2(-10.0, -22.0 - branch * 4.0), Color("#5b9e7b"), 4.0)
	for index in range(18):
		var x := fposmod(float(index * 79) + float(player_distance) * 0.15, 680.0) - 20.0
		var y := fposmod(float(index * 53) + wave_offset * 2.0, 344.0) + 8.0
		draw_circle(Vector2(x, y), 2.0 + float(index % 3), Color("#a8e8d9", 0.35))
	for index in track_items.size():
		if collected.has(index):
			continue
		var item: Dictionary = track_items[index]
		var relative := float(item.distance) - player_distance
		if relative < -50.0 or relative > 720.0:
			continue
		var item_x := 190.0 + int(item.lane) * 145.0
		var item_y := 326.0 - relative * 0.30
		match str(item.kind):
			"pearl":
				draw_circle(Vector2(item_x, item_y), 11.0, Color("#fff1c6"))
				draw_arc(Vector2(item_x, item_y), 16.0, 0.0, TAU, 24, Color("#b7f0e4"), 2.0)
			"bubble": draw_circle(Vector2(item_x, item_y), 12.0, Color("#83d9ed", 0.75))
			"current":
				draw_arc(Vector2(item_x, item_y), 19.0, 0.0, TAU, 24, Color("#f1da8e"), 3.0)
			"kelp":
				for frond in 3:
					draw_line(Vector2(item_x + float(frond - 1) * 7.0, item_y + 14.0), Vector2(item_x + float(frond - 1) * 13.0, item_y - 17.0), Color("#78bb78"), 4.0)
	if is_instance_valid(player_sprite):
		player_sprite.position.x = 190.0 + depth_lane * 145.0
		player_sprite.position.y = 282.0 + sin(elapsed * 7.0) * 3.0
		player_sprite.modulate = Color("#c2fff0") if dash_timer > 0.0 else Color.WHITE
	if is_instance_valid(rival_sprite):
		rival_sprite.position.y = clampf(250.0 - (rival_distance - player_distance) * 0.08, 150.0, 320.0)
	for x in range(38, 630, 34):
		draw_line(Vector2(float(x), 359.0), Vector2(float(x) - 9.0, 345.0), Color("#9d9b65"), 2.0)
	if not race_started:
		draw_string(ThemeDB.fallback_font, Vector2(190.0, 190.0), "BLUECURRENT DERBY", HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color("#e0f5dc"))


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


func _best_time() -> float:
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
		push_warning("Could not save the local aquatic race record.")
		return
	file.store_string(JSON.stringify(records, "\t") + "\n")
	file.close()


func _format_time(value: float) -> String:
	return "—" if value <= 0.0 else "%.2f s" % value
