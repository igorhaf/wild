extends Node2D

const ProfileStoreScript = preload("res://scripts/profile_store.gd")
const EquipmentInventoryScript = preload("res://scripts/equipment_inventory.gd")
const BACKGROUND_PATH := "res://assets/backgrounds/mosslight-grove-background.png"
const DIFFICULTIES := ["Trilha", "Desafio", "Vendaval"]
const WIN_SCORE := 3
const MATCH_SECONDS := 120.0

var difficulty := 1
var started := false
var finished := false
var won := false
var draw_result := false
var elapsed := 0.0
var time_left := MATCH_SECONDS
var player_position := Vector2(110.0, 232.0)
var ally_position := Vector2(78.0, 278.0)
var rival_positions: Array[Vector2] = [Vector2(510.0, 206.0), Vector2(565.0, 272.0)]
var player_score := 0
var rival_score := 0
var player_flag_carried := false
var rival_flag_carried := false
var player_flag_dropped := false
var rival_flag_dropped := false
var player_flag_position := Vector2(80.0, 235.0)
var rival_flag_position := Vector2(560.0, 235.0)
var player_tag_cooldown := 0.0
var rival_tag_cooldown := 0.0
var dash_timer := 0.0
var dash_cooldown := 0.0
var profile_path := "user://anima_wilds_profile.json"
var inventory_path := "user://anima_wilds_inventory.json"
var record_path := "user://anima_wilds_flag_capture.json"
var profile_store
var inventory
var creature_id := "ember_fox"
var creature_name := "Ember Fox"
var status_label: Label
var score_label: Label
var hint_label: Label
var result_label: Label
var animal_nodes: Array[Sprite2D] = []
var start_signal: AudioStreamPlayer
var capture_signal: AudioStreamPlayer
var best_score := 0


func _ready() -> void:
	get_node("/root/AudioSettings").stop_ambience_track()
	get_node("/root/AudioSettings").play_music_track("res://assets/audio/music_wildgames_carnival.wav", -12.0)
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		creature_id = game_state.selected_creature_id
	creature_name = _creature_name(creature_id)
	profile_store = ProfileStoreScript.new(profile_path)
	inventory = EquipmentInventoryScript.new(inventory_path)
	best_score = int(_load_records().get(_record_key(), 0))
	_create_background()
	_create_ui()
	_create_animals()
	_create_audio()
	_update_hud()
	queue_redraw()


func _process(delta: float) -> void:
	if not started or finished:
		return
	var direction := Vector2(
		float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	)
	step_simulation(delta, direction, Input.is_key_pressed(KEY_SPACE), false)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE:
		get_tree().change_scene_to_file("res://scenes/exploration.tscn")
	elif finished and event.keycode == KEY_R:
		_reset_match()
	elif not started:
		match event.keycode:
			KEY_1: difficulty = 0
			KEY_2: difficulty = 1
			KEY_3: difficulty = 2
			KEY_ENTER, KEY_KP_ENTER: start_match()
		_update_hud()
		queue_redraw()
	elif event.keycode == KEY_E:
		_interact_with_flag()
	elif event.keycode == KEY_SPACE:
		_try_dash()


func _exit_tree() -> void:
	for player in [start_signal, capture_signal]:
		if is_instance_valid(player):
			player.stop()
			player.stream = null


func start_match() -> void:
	if started or finished:
		return
	started = true
	time_left = MATCH_SECONDS
	if is_instance_valid(start_signal):
		start_signal.play()
	_update_hud()


func step_simulation(delta: float, direction: Vector2 = Vector2.ZERO, dash: bool = false, interact: bool = false) -> void:
	if not started or finished or delta <= 0.0:
		return
	elapsed += delta
	time_left = maxf(0.0, time_left - delta)
	player_tag_cooldown = maxf(0.0, player_tag_cooldown - delta)
	rival_tag_cooldown = maxf(0.0, rival_tag_cooldown - delta)
	dash_timer = maxf(0.0, dash_timer - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	if dash:
		_try_dash()
	var speed := 150.0 * (1.65 if dash_timer > 0.0 else 1.0)
	player_position = _clamp_to_field(player_position + direction.normalized() * speed * delta)
	_update_ai(delta)
	_check_tags()
	_check_score()
	if player_score >= WIN_SCORE or rival_score >= WIN_SCORE:
		_finish_match()
	elif time_left <= 0.0:
		_finish_match()
	_sync_sprites()
	_update_hud()
	queue_redraw()


func _update_ai(delta: float) -> void:
	var ai_speed := 102.0 + difficulty * 15.0
	var player_carrier := player_flag_carried
	var rival_carrier := rival_flag_carried
	if rival_carrier:
		rival_positions[0] = _move_towards(rival_positions[0], Vector2(88.0, 235.0), ai_speed * 1.05 * delta)
	else:
		var enemy_flag_target := player_flag_position if player_flag_dropped else Vector2(80.0, 235.0)
		var guard_point := Vector2(475.0, 225.0)
		var target := player_position if player_carrier or player_position.x > 310.0 else (enemy_flag_target if rival_positions[0].distance_to(enemy_flag_target) < 100.0 else guard_point)
		rival_positions[0] = _move_towards(rival_positions[0], target, ai_speed * delta)
	var ally_target := rival_positions[0] if rival_carrier else (player_position if player_carrier else Vector2(120.0, 280.0))
	ally_position = _move_towards(ally_position, ally_target, 112.0 * delta)
	var rival_runner_target := Vector2(88.0, 235.0) if rival_carrier else (player_position if player_carrier else (player_flag_position if player_flag_dropped else Vector2(80.0, 235.0)))
	rival_positions[1] = _move_towards(rival_positions[1], rival_runner_target, ai_speed * 0.82 * delta)
	if not rival_flag_carried and rival_positions[1].distance_to(Vector2(80.0, 235.0)) < 24.0 and not player_flag_dropped:
		rival_flag_carried = true
		player_flag_dropped = true
		player_flag_position = rival_positions[1]
	if player_flag_dropped and not rival_flag_carried:
		if ally_position.distance_to(player_flag_position) < 22.0:
			player_flag_dropped = false
			player_flag_position = Vector2(80.0, 235.0)
		elif rival_positions[0].distance_to(player_flag_position) < 22.0:
			rival_flag_carried = true
			player_flag_dropped = true
	if rival_flag_dropped and not player_flag_dropped:
		if ally_position.distance_to(rival_flag_position) < 22.0:
			rival_flag_dropped = false
			rival_flag_position = Vector2(560.0, 235.0)
	if player_flag_carried:
		rival_flag_position = player_position
	if rival_flag_carried:
		player_flag_position = rival_positions[1]


func _check_tags() -> void:
	if player_tag_cooldown > 0.0:
		return
	for index in rival_positions.size():
		if player_position.distance_to(rival_positions[index]) < 23.0:
			player_tag_cooldown = 1.0
			if player_flag_carried:
				player_flag_carried = false
				rival_flag_dropped = true
				rival_flag_position = player_position
			player_position = Vector2(110.0, 232.0)
			break
	if rival_tag_cooldown > 0.0:
		return
	if rival_carrier_near_ally():
		rival_tag_cooldown = 1.2
		rival_flag_carried = false
		player_flag_dropped = false
		player_flag_position = Vector2(80.0, 235.0)
		rival_positions[1] = Vector2(508.0, 272.0)


func rival_carrier_near_ally() -> bool:
	return rival_flag_carried and ally_position.distance_to(rival_positions[1]) < 25.0


func _interact_with_flag() -> void:
	if not started or finished:
		return
	if player_flag_carried and player_position.distance_to(Vector2(80.0, 235.0)) < 38.0 and not player_flag_dropped:
		player_score += 1
		player_flag_carried = false
		rival_flag_dropped = false
		rival_flag_position = Vector2(560.0, 235.0)
		if is_instance_valid(capture_signal):
			capture_signal.play()
		_check_score()
		return
	if rival_flag_dropped and player_position.distance_to(rival_flag_position) < 28.0 and not player_flag_carried:
		rival_flag_dropped = false
		rival_flag_position = player_position
		return
	if not player_flag_carried and not rival_flag_carried:
		var target := rival_flag_position if rival_flag_dropped else Vector2(560.0, 235.0)
		if player_position.distance_to(target) < 28.0:
			player_flag_carried = true
			rival_flag_dropped = false
			rival_flag_position = player_position
			if is_instance_valid(capture_signal):
				capture_signal.play()
	_update_hud()
	queue_redraw()


func _check_score() -> void:
	if rival_flag_carried and rival_positions[1].distance_to(Vector2(560.0, 235.0)) < 28.0 and not rival_flag_dropped:
		rival_score += 1
		rival_flag_carried = false
		player_flag_dropped = false
		player_flag_position = Vector2(80.0, 235.0)
		ally_position = Vector2(110.0, 280.0)
	if player_score >= WIN_SCORE or rival_score >= WIN_SCORE:
		_finish_match()


func _finish_match() -> void:
	if finished:
		return
	finished = true
	won = player_score > rival_score
	draw_result = player_score == rival_score
	var records := _load_records()
	var key := _record_key()
	var record: Dictionary = records.get(key, {"wins": 0, "losses": 0, "draws": 0, "best_score": 0})
	if won:
		record.wins = int(record.get("wins", 0)) + 1
	elif draw_result:
		record.draws = int(record.get("draws", 0)) + 1
	else:
		record.losses = int(record.get("losses", 0)) + 1
	record.best_score = maxi(int(record.get("best_score", 0)), player_score)
	records[key] = record
	_save_records(records)
	var claim := "flag_capture:%s:%s:%s" % [Time.get_date_string_from_system(), creature_id, DIFFICULTIES[difficulty]]
	var reward: Dictionary = inventory.grant_currency(20 + (40 if won else 0), claim)
	if bool(reward.get("ok", false)):
		profile_store.grant_xp(creature_id, 25 + (65 if won else 0))
	_update_hud()
	queue_redraw()


func _try_dash() -> void:
	if dash_cooldown <= 0.0:
		dash_timer = 0.32
		dash_cooldown = 1.45


func _reset_match() -> void:
	started = false
	finished = false
	won = false
	draw_result = false
	elapsed = 0.0
	time_left = MATCH_SECONDS
	player_position = Vector2(110.0, 232.0)
	ally_position = Vector2(78.0, 278.0)
	rival_positions = [Vector2(510.0, 206.0), Vector2(565.0, 272.0)]
	player_score = 0
	rival_score = 0
	player_flag_carried = false
	rival_flag_carried = false
	player_flag_dropped = false
	rival_flag_dropped = false
	player_flag_position = Vector2(80.0, 235.0)
	rival_flag_position = Vector2(560.0, 235.0)
	player_tag_cooldown = 0.0
	rival_tag_cooldown = 0.0
	dash_timer = 0.0
	dash_cooldown = 0.0
	_update_hud()
	queue_redraw()


func _create_background() -> void:
	var backdrop := Sprite2D.new()
	backdrop.texture = load(BACKGROUND_PATH)
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	backdrop.position = Vector2(320.0, 180.0)
	backdrop.z_index = -4
	add_child(backdrop)
	var field := ColorRect.new()
	field.position = Vector2(28.0, 132.0)
	field.size = Vector2(584.0, 205.0)
	field.color = Color("#173126b4")
	field.z_index = -2
	add_child(field)


func _create_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(16.0, 14.0)
	panel.size = Vector2(608.0, 86.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#172820ed")
	style.border_color = Color("#e7c36f")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	status_label = _new_label(stack, 12, Color("#f7edcf"))
	score_label = _new_label(stack, 10, Color("#e8d58e"))
	hint_label = _new_label(stack, 10, Color("#c1d7b6"))
	result_label = _new_label(stack, 11, Color("#fff0b8"))


func _new_label(parent: Control, size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", size)
	parent.add_child(label)
	return label


func _create_animals() -> void:
	var ids := [creature_id, "moss_badger", "river_otter", "amber_beetle"]
	var names := ["Player", "Ally", "RivalGuard", "RivalRunner"]
	var positions := [player_position, ally_position, rival_positions[0], rival_positions[1]]
	for index in ids.size():
		var sprite := Sprite2D.new()
		sprite.name = names[index]
		sprite.texture = load("res://assets/creatures/%s.png" % ids[index])
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.scale = Vector2(0.075, 0.075) if index != 0 else Vector2(0.09, 0.09)
		sprite.position = positions[index]
		sprite.z_index = 12
		add_child(sprite)
		animal_nodes.append(sprite)


func _create_audio() -> void:
	if DisplayServer.get_name() == "headless":
		return
	start_signal = AudioStreamPlayer.new()
	start_signal.bus = "SFX"
	start_signal.stream = load("res://assets/audio/flag_capture_start.wav") as AudioStreamWAV
	start_signal.volume_db = -9.0
	add_child(start_signal)
	capture_signal = AudioStreamPlayer.new()
	capture_signal.bus = "SFX"
	capture_signal.stream = load("res://assets/audio/flag_score.wav") as AudioStreamWAV
	capture_signal.volume_db = -10.0
	add_child(capture_signal)


func _sync_sprites() -> void:
	if animal_nodes.size() < 4:
		return
	animal_nodes[0].position = player_position
	animal_nodes[1].position = ally_position
	animal_nodes[2].position = rival_positions[0]
	animal_nodes[3].position = rival_positions[1]
	for sprite in animal_nodes:
		sprite.modulate = Color("#ffe6a8") if sprite == animal_nodes[0] and player_flag_carried else Color.WHITE


func _draw() -> void:
	draw_rect(Rect2(Vector2(28.0, 132.0), Vector2(584.0, 205.0)), Color("#254631", 0.82))
	for y in range(145, 337, 32):
		draw_line(Vector2(36.0, float(y)), Vector2(604.0, float(y)), Color("#b9c786", 0.22), 1.0)
	draw_rect(Rect2(Vector2(44.0, 163.0), Vector2(82.0, 142.0)), Color("#316242"))
	draw_rect(Rect2(Vector2(514.0, 163.0), Vector2(82.0, 142.0)), Color("#713f3b"))
	draw_string(ThemeDB.fallback_font, Vector2(52.0, 158.0), "NINHO VERDE", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#c6e4b8"))
	draw_string(ThemeDB.fallback_font, Vector2(518.0, 158.0), "TOCA RUBRA", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#f4b3a2"))
	_draw_flag(player_positions_for_flag(), Color("#71db8e"), "VERDE")
	_draw_flag(rival_positions_for_flag(), Color("#f07768"), "RUBRA")
	if started:
		draw_line(Vector2(320.0, 142.0), Vector2(320.0, 328.0), Color("#f1e2b5", 0.3), 2.0)
		if dash_timer > 0.0:
			draw_arc(player_position, 24.0, 0.0, TAU, 32, Color("#fff0a8"), 3.0)
	if not started:
		draw_string(ThemeDB.fallback_font, Vector2(186.0, 194.0), "WILDSEED FLAG RUN", HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color("#f4e6be"))


func _draw_flag(position: Vector2, color: Color, label: String) -> void:
	draw_line(position, position + Vector2(0.0, -42.0), Color("#e6d6aa"), 3.0)
	draw_colored_polygon(PackedVector2Array([position + Vector2(2.0, -41.0), position + Vector2(34.0, -32.0), position + Vector2(2.0, -22.0)]), color)
	draw_circle(position, 7.0, Color("#f2e5bc"))
	if label.is_empty():
		return


func player_positions_for_flag() -> Vector2:
	return rival_positions[1] if rival_flag_carried else player_flag_position


func rival_positions_for_flag() -> Vector2:
	return player_position if player_flag_carried else rival_flag_position


func _clamp_to_field(position: Vector2) -> Vector2:
	return Vector2(clampf(position.x, 38.0, 602.0), clampf(position.y, 154.0, 322.0))


func _move_towards(from: Vector2, to: Vector2, amount: float) -> Vector2:
	return from.move_toward(to, amount)


func _update_hud() -> void:
	if not is_instance_valid(status_label):
		return
	if not started:
		status_label.text = "CAPTURA DA BANDEIRA  ·  %s e companheiros animais" % creature_name
		score_label.text = "1 Trilha  ·  2 Desafio  ·  3 Vendaval  ·  2×2  ·  Melhor %d" % best_score
		hint_label.text = "WASD mover  ·  E pegar/devolver bandeira  ·  Espaço arrancada  ·  Escape bosque"
		result_label.text = "Roube a bandeira vermelha e traga-a ao seu ninho; recupere a verde se roubada."
	elif not finished:
		status_label.text = "WILDSEED  ·  %s  ·  %d–%d  ·  %.0f s" % [creature_name, player_score, rival_score, time_left]
		score_label.text = "Sua bandeira %s  ·  Bandeira rival %s" % ["levada" if player_flag_carried else ("fora" if player_flag_dropped else "no ninho"), "levada" if rival_flag_carried else ("fora" if rival_flag_dropped else "no ninho")]
		hint_label.text = "WASD mover  ·  E interagir  ·  Espaço arrancada  ·  toque o rival para recuperar a bandeira"
		result_label.text = ""
	else:
		status_label.text = "FIM  ·  %s" % ("VITÓRIA" if won else ("EMPATE" if draw_result else "DERROTA"))
		score_label.text = "%d–%d  ·  %s  ·  Recorde %d capturas" % [player_score, rival_score, DIFFICULTIES[difficulty], best_score]
		hint_label.text = "Recompensa diária: XP e Grove Tokens  ·  R revanche  ·  Escape bosque"
		result_label.text = ""


func _record_key() -> String:
	return "%s:%s" % [DIFFICULTIES[difficulty], creature_id]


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
		push_warning("Could not save the local flag capture record.")
		return
	file.store_string(JSON.stringify(records, "\t") + "\n")
	file.close()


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
