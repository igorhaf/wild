extends Node2D

const ProfileStoreScript = preload("res://scripts/profile_store.gd")
const EquipmentInventoryScript = preload("res://scripts/equipment_inventory.gd")
const BACKGROUND_PATH := "res://assets/backgrounds/mosslight-grove-background.png"
const DIFFICULTIES := ["Trilha", "Desafio", "Vendaval"]
const WIN_SCORE := 3
const MATCH_SECONDS := 120.0
const FIELD := Rect2(40.0, 86.0, 560.0, 234.0)

var difficulty := 1
var started := false
var finished := false
var player_won := false
var draw_result := false
var elapsed := 0.0
var time_left := MATCH_SECONDS
var player_score := 0
var rival_score := 0
var player_position := Vector2(150.0, 205.0)
var ally_position := Vector2(190.0, 270.0)
var rival_positions: Array[Vector2] = [Vector2(455.0, 202.0), Vector2(545.0, 198.0)]
var ball_position := Vector2(174.0, 205.0)
var ball_velocity := Vector2.ZERO
var ball_owner := 0 # 0 player, 1 ally, 2 runner, 3 keeper, -1 free ball
var ai_kick_cooldown := 0.0
var profile_path := "user://anima_wilds_profile.json"
var inventory_path := "user://anima_wilds_inventory.json"
var record_path := "user://anima_wilds_football.json"
var profile_store
var inventory
var creature_id := "ember_fox"
var creature_name := "Ember Fox"
var animal_nodes: Array[Sprite2D] = []
var status_label: Label
var score_label: Label
var hint_label: Label
var result_label: Label
var start_signal: AudioStreamPlayer
var kick_signal: AudioStreamPlayer
var goal_signal: AudioStreamPlayer
var best_goals := 0
var reward_claimed := false
var reward_xp := 0
var reward_currency := 0


func _ready() -> void:
	get_node("/root/AudioSettings").stop_ambience_track()
	get_node("/root/AudioSettings").play_music_track("res://assets/audio/music_wildgames_carnival.wav", -12.0)
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		creature_id = game_state.selected_creature_id
	creature_name = _creature_name(creature_id)
	profile_store = ProfileStoreScript.new(profile_path)
	inventory = EquipmentInventoryScript.new(inventory_path)
	best_goals = int(_read_records().get(_record_key(), 0))
	_create_animals()
	_create_ui()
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
	step_simulation(delta, direction, Input.is_key_pressed(KEY_SPACE), Input.is_key_pressed(KEY_E))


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
	elif event.keycode == KEY_SPACE:
		_kick_ball()
	elif event.keycode == KEY_E:
		_pass_ball()


func _exit_tree() -> void:
	for player in [start_signal, kick_signal, goal_signal]:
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


func step_simulation(delta: float, direction: Vector2 = Vector2.ZERO, kick: bool = false, pass_ball: bool = false) -> void:
	if not started or finished or delta <= 0.0:
		return
	elapsed += delta
	time_left = maxf(0.0, time_left - delta)
	player_position = _clamp_position(player_position + direction.normalized() * _movement_speed() * delta)
	if ball_owner == 0:
		ball_position = player_position + Vector2(22.0, 4.0)
	if kick:
		_kick_ball()
	elif pass_ball:
		_pass_ball()
	_update_ai(delta)
	_update_free_ball(delta)
	_check_interceptions()
	_check_goal()
	if player_score >= WIN_SCORE or rival_score >= WIN_SCORE:
		_finish_match()
	elif time_left <= 0.0:
		_finish_match()
	_sync_animals()
	_update_hud()
	queue_redraw()


func _update_ai(delta: float) -> void:
	ai_kick_cooldown = maxf(0.0, ai_kick_cooldown - delta)
	var chase_speed := 91.0 + float(difficulty) * 16.0
	if ball_owner == 1:
		ally_position = _move_towards(ally_position, Vector2(558.0, 203.0), 105.0 * delta)
		ball_position = ally_position + Vector2(20.0, 0.0)
		if ally_position.x > 430.0 and ai_kick_cooldown <= 0.0:
			ball_owner = -1
			ball_velocity = (Vector2(598.0, 203.0) - ball_position).normalized() * 355.0
			ai_kick_cooldown = 0.75
	elif ball_owner in [2, 3]:
		var carrier_index := ball_owner - 2
		rival_positions[carrier_index] = _move_towards(rival_positions[carrier_index], Vector2(82.0, 203.0), chase_speed * delta)
		ball_position = rival_positions[carrier_index] + Vector2(-20.0, 0.0)
		if rival_positions[carrier_index].x < 210.0 and ai_kick_cooldown <= 0.0:
			ball_owner = -1
			ball_velocity = (Vector2(42.0, 203.0) - ball_position).normalized() * (290.0 + difficulty * 32.0)
			ai_kick_cooldown = 0.9
	else:
		if ball_owner == -1:
			rival_positions[0] = _move_towards(rival_positions[0], ball_position, chase_speed * delta)
			ally_position = _move_towards(ally_position, ball_position, 106.0 * delta)
		else:
			ally_position = _move_towards(ally_position, player_position + Vector2(-42.0, 48.0), 90.0 * delta)
		var keeper_target := Vector2(548.0, clampf(ball_position.y, 156.0, 250.0))
		rival_positions[1] = _move_towards(rival_positions[1], keeper_target, (78.0 + difficulty * 20.0) * delta)
func _update_free_ball(delta: float) -> void:
	if ball_owner != -1:
		return
	ball_position += ball_velocity * delta
	ball_velocity = ball_velocity.move_toward(Vector2.ZERO, 170.0 * delta)
	if ball_position.y < FIELD.position.y + 8.0 or ball_position.y > FIELD.end.y - 8.0:
		ball_position.y = clampf(ball_position.y, FIELD.position.y + 8.0, FIELD.end.y - 8.0)
		ball_velocity.y *= -0.72
	if ball_position.x < FIELD.position.x - 20.0 or ball_position.x > FIELD.end.x + 20.0:
		ball_position.x = clampf(ball_position.x, FIELD.position.x - 20.0, FIELD.end.x + 20.0)
		ball_velocity.x *= -0.55
	if rival_positions[1].distance_to(ball_position) < 22.0 and ball_position.x > 500.0:
		ball_velocity.x = -absf(ball_velocity.x) * 0.7
		ball_velocity.y += (ball_position.y - rival_positions[1].y) * 2.0


func _check_interceptions() -> void:
	if ball_owner != -1 or ball_velocity.length() > 115.0:
		return
	if player_position.distance_to(ball_position) < 22.0:
		ball_owner = 0
		ball_velocity = Vector2.ZERO
	elif ally_position.distance_to(ball_position) < 22.0:
		ball_owner = 1
		ball_velocity = Vector2.ZERO
	elif rival_positions[0].distance_to(ball_position) < 21.0:
		ball_owner = 2
		ball_velocity = Vector2.ZERO
	elif rival_positions[1].distance_to(ball_position) < 25.0:
		ball_owner = 3
		ball_velocity = Vector2.ZERO


func _check_goal() -> void:
	if ball_position.x >= 597.0 and ball_position.y >= 157.0 and ball_position.y <= 249.0:
		player_score += 1
		_reset_ball(0)
		if is_instance_valid(goal_signal):
			goal_signal.play()
	elif ball_position.x <= 43.0 and ball_position.y >= 157.0 and ball_position.y <= 249.0:
		rival_score += 1
		_reset_ball(2)
		if is_instance_valid(goal_signal):
			goal_signal.play()


func _kick_ball() -> void:
	if not started or finished or ball_owner != 0:
		return
	ball_owner = -1
	var power_bonus := 1.12 if creature_id == "moss_badger" else 1.0
	ball_velocity = (Vector2(598.0, 203.0) - ball_position).normalized() * (330.0 + difficulty * 18.0) * power_bonus
	if is_instance_valid(kick_signal):
		kick_signal.play()


func _pass_ball() -> void:
	if not started or finished or ball_owner != 0:
		return
	ball_owner = 1
	ball_position = ally_position + Vector2(20.0, 0.0)
	ball_velocity = Vector2.ZERO
	if is_instance_valid(kick_signal):
		kick_signal.play()


func _reset_ball(owner: int) -> void:
	ball_owner = owner
	ball_velocity = Vector2.ZERO
	if owner == 0:
		player_position = Vector2(150.0, 205.0)
		ball_position = player_position + Vector2(22.0, 4.0)
	else:
		rival_positions[0] = Vector2(475.0, 200.0)
		ball_position = rival_positions[0] + Vector2(-20.0, 0.0)
	_update_hud()


func _finish_match() -> void:
	finished = true
	player_won = player_score > rival_score
	draw_result = player_score == rival_score
	var record_key := _record_key()
	var records := _read_records()
	var previous := int(records.get(record_key, 0))
	if player_score > previous:
		records[record_key] = player_score
		_write_records(records)
		best_goals = player_score
	profile_store.record_match(creature_id, player_won, player_score + rival_score > 0)
	var day := Time.get_date_string_from_system()
	var reward_key := "creature_football:%s:%s:%s" % [day, creature_id, DIFFICULTIES[difficulty]]
	var currency_reward := 15 + (35 if player_won else 0)
	var reward: Dictionary = inventory.grant_currency(currency_reward, reward_key)
	if bool(reward.get("ok", false)):
		reward_claimed = true
		reward_currency = currency_reward
		var xp_result: Dictionary = profile_store.grant_xp(creature_id, 30 + (70 if player_won else 0))
		reward_xp = int(xp_result.earned)
	_update_hud()
	queue_redraw()


func _reset_match() -> void:
	started = false
	finished = false
	player_won = false
	draw_result = false
	elapsed = 0.0
	time_left = MATCH_SECONDS
	player_score = 0
	rival_score = 0
	player_position = Vector2(150.0, 205.0)
	ally_position = Vector2(190.0, 270.0)
	rival_positions = [Vector2(455.0, 202.0), Vector2(545.0, 198.0)]
	ball_position = player_position + Vector2(22.0, 4.0)
	ball_velocity = Vector2.ZERO
	ball_owner = 0
	reward_claimed = false
	reward_xp = 0
	reward_currency = 0
	_update_hud()
	queue_redraw()


func _create_animals() -> void:
	var roster := [
		{"id":creature_id,"pos":player_position,"flip":false,"scale":Vector2(0.22,0.22)},
		{"id":"moss_badger","pos":ally_position,"flip":false,"scale":Vector2(0.2,0.2)},
		{"id":"river_otter","pos":rival_positions[0],"flip":true,"scale":Vector2(0.2,0.2)},
		{"id":"amber_beetle","pos":rival_positions[1],"flip":true,"scale":Vector2(0.2,0.2)}
	]
	for data in roster:
		var sprite := Sprite2D.new()
		sprite.texture = load("res://assets/creatures/%s.png" % str(data.id))
		sprite.position = data.pos
		sprite.flip_h = data.flip
		sprite.scale = data.scale
		sprite.z_index = 5
		add_child(sprite)
		animal_nodes.append(sprite)


func _create_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var panel := Panel.new()
	panel.position = Vector2(20.0, 15.0)
	panel.size = Vector2(600.0, 56.0)
	canvas.add_child(panel)
	var stack := VBoxContainer.new()
	stack.position = Vector2(10.0, 5.0)
	stack.size = Vector2(580.0, 48.0)
	panel.add_child(stack)
	score_label = Label.new()
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_label.add_theme_font_size_override("font_size", 18)
	stack.add_child(score_label)
	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 10)
	stack.add_child(status_label)
	hint_label = Label.new()
	hint_label.position = Vector2(24.0, 328.0)
	hint_label.size = Vector2(592.0, 22.0)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.add_theme_font_size_override("font_size", 10)
	canvas.add_child(hint_label)
	result_label = Label.new()
	result_label.position = Vector2(118.0, 285.0)
	result_label.size = Vector2(404.0, 26.0)
	result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_label.add_theme_font_size_override("font_size", 12)
	result_label.add_theme_color_override("font_color", Color("#fff0bb"))
	canvas.add_child(result_label)


func _create_audio() -> void:
	for spec in [
		["FootballStart", preload("res://assets/audio/football_start.wav"), -7.0],
		["FootballKick", preload("res://assets/audio/football_kick.wav"), -9.0],
		["FootballGoal", preload("res://assets/audio/football_goal.wav"), -6.0]
	]:
		var player := AudioStreamPlayer.new()
		player.bus = "SFX"
		player.name = spec[0]
		player.stream = spec[1]
		player.volume_db = spec[2]
		add_child(player)
		match str(spec[0]):
			"FootballStart": start_signal = player
			"FootballKick": kick_signal = player
			"FootballGoal": goal_signal = player


func _update_hud() -> void:
	if score_label == null:
		return
	score_label.text = "%s  %d  —  %d  WILDSEED RIVALS" % [creature_name.to_upper(), player_score, rival_score]
	if not started:
		status_label.text = "ANIMAL FOOTBALL  ·  DIFFICULTY %s  ·  BEST %d GOALS" % [DIFFICULTIES[difficulty].to_upper(), best_goals]
		hint_label.text = "1–3 difficulty  ·  ENTER kickoff  ·  WASD move  ·  SPACE shoot  ·  E pass  ·  ESC grove"
	elif finished:
		status_label.text = "FULL TIME  ·  %s  ·  BEST %d" % ["DRAW" if draw_result else ("VICTORY" if player_won else "DEFEAT"), best_goals]
		hint_label.text = "R replay  ·  ESC grove"
		result_label.text = "Daily reward: +%d XP · +%d Grove Tokens" % [reward_xp, reward_currency] if reward_claimed else "Daily reward already claimed for this creature and difficulty"
	else:
		status_label.text = "%s  ·  %03d s  ·  BEST %d GOALS" % [DIFFICULTIES[difficulty].to_upper(), ceili(time_left), best_goals]
		hint_label.text = "WASD move  ·  SPACE shoot  ·  E pass to Moss Badger  ·  ESC grove"
		result_label.text = ""


func _sync_animals() -> void:
	if animal_nodes.size() != 4:
		return
	var positions := [player_position, ally_position, rival_positions[0], rival_positions[1]]
	for index in animal_nodes.size():
		animal_nodes[index].position = positions[index]
		animal_nodes[index].z_index = 4 + roundi(positions[index].y / 100.0)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(640.0, 360.0)), Color("#20573f"))
	for row in range(8):
		var y := 82.0 + float(row) * 30.0
		draw_rect(Rect2(Vector2(40.0, y), Vector2(560.0, 15.0)), Color("#3c9164") if row % 2 == 0 else Color("#37865e"))
	draw_rect(FIELD, Color(0.0, 0.0, 0.0, 0.0), false, 2.0)
	draw_line(Vector2(320.0, 86.0), Vector2(320.0, 320.0), Color("#d4ead3"), 2.0)
	draw_arc(Vector2(320.0, 203.0), 42.0, 0.0, TAU, 48, Color("#d4ead3"), 2.0)
	draw_rect(Rect2(40.0, 156.0, 45.0, 94.0), Color("#d4ead3"), false, 2.0)
	draw_rect(Rect2(555.0, 156.0, 45.0, 94.0), Color("#d4ead3"), false, 2.0)
	draw_rect(Rect2(22.0, 166.0, 18.0, 74.0), Color("#dce9df"), false, 3.0)
	draw_rect(Rect2(600.0, 166.0, 18.0, 74.0), Color("#dce9df"), false, 3.0)
	draw_line(Vector2(34.0, 170.0), Vector2(34.0, 236.0), Color("#b8d8c8"), 1.0)
	draw_line(Vector2(606.0, 170.0), Vector2(606.0, 236.0), Color("#b8d8c8"), 1.0)
	draw_circle(ball_position + Vector2(1.0, 5.0), 9.0, Color(0.02, 0.07, 0.04, 0.45))
	draw_circle(ball_position, 8.0, Color("#f6edcf"))
	draw_circle(ball_position, 3.0, Color("#394653"))
	if started and not finished:
		draw_rect(Rect2(Vector2(278.0, 333.0), Vector2(84.0 * time_left / MATCH_SECONDS, 5.0)), Color("#f2c467"))


func _clamp_position(value: Vector2) -> Vector2:
	return Vector2(clampf(value.x, FIELD.position.x + 15.0, FIELD.end.x - 15.0), clampf(value.y, FIELD.position.y + 15.0, FIELD.end.y - 15.0))


func _move_towards(from: Vector2, to: Vector2, amount: float) -> Vector2:
	return from.move_toward(to, amount)


func _movement_speed() -> float:
	if creature_id == "river_otter":
		return 138.6
	if creature_id == "moss_badger":
		return 119.7
	return 126.0


func _record_key() -> String:
	return "%s:%s" % [creature_id, DIFFICULTIES[difficulty]]


func _creature_name(id: String) -> String:
	match id:
		"ember_fox": return "Ember Fox"
		"moss_badger": return "Moss Badger"
		"river_otter": return "River Otter"
		"amber_beetle": return "Amber Beetle"
	return "Wildseed"


func _read_records() -> Dictionary:
	if not FileAccess.file_exists(record_path):
		return {}
	var file := FileAccess.open(record_path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	return parsed if parsed is Dictionary else {}


func _write_records(records: Dictionary) -> void:
	var file := FileAccess.open(record_path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(records, "\t"))
