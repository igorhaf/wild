extends Node2D

const ProfileStoreScript = preload("res://scripts/profile_store.gd")
const EquipmentInventoryScript = preload("res://scripts/equipment_inventory.gd")
const DIFFICULTIES := ["Trilha", "Desafio", "Vendaval"]
const MATCH_SECONDS := 90.0
const RING_CENTER := Vector2(320.0, 182.0)
const RING_OUT_RADIUS := 143.0
const ROSTER := ["player", "moss_badger", "river_otter", "amber_beetle"]

var difficulty := 1
var started := false
var finished := false
var player_won := false
var draw_result := false
var elapsed := 0.0
var time_left := MATCH_SECONDS
var selected_creature_id := "ember_fox"
var player_position := Vector2(205.0, 210.0)
var fighter_positions: Array[Vector2] = [Vector2(205.0, 210.0), Vector2(430.0, 160.0), Vector2(398.0, 278.0), Vector2(240.0, 285.0)]
var fighter_velocity: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var fighter_facing: Array[Vector2] = [Vector2.RIGHT, Vector2.LEFT, Vector2.LEFT, Vector2.RIGHT]
var fighter_damage: Array[float] = [0.0, 0.0, 0.0, 0.0]
var fighter_alive: Array[bool] = [true, true, true, true]
var last_attacker: Array[int] = [-1, -1, -1, -1]
var attack_cooldowns: Array[float] = [0.0, 0.0, 0.0, 0.0]
var dash_cooldown := 0.0
var dash_timer := 0.0
var ringouts := 0
var animal_nodes: Array[Sprite2D] = []
var profile_path := "user://anima_wilds_profile.json"
var inventory_path := "user://anima_wilds_inventory.json"
var record_path := "user://anima_wilds_knockout.json"
var profile_store
var inventory
var start_player: AudioStreamPlayer
var hit_player: AudioStreamPlayer
var ringout_player: AudioStreamPlayer
var score_label: Label
var status_label: Label
var hint_label: Label
var result_label: Label
var tutorial_panel: PanelContainer
var difficulty_label: Label
var best_record := 0
var daily_reward_claimed := false


func _ready() -> void:
	get_node("/root/AudioSettings").stop_ambience_track()
	get_node("/root/AudioSettings").play_music_track("res://assets/audio/music_arena_crystal_trial.wav", -12.0)
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		selected_creature_id = str(game_state.selected_creature_id)
	fighter_positions[0] = player_position
	profile_store = ProfileStoreScript.new(profile_path)
	inventory = EquipmentInventoryScript.new(inventory_path)
	best_record = int(_read_records().get(_record_key(), 0))
	_create_fighters()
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
	elif event.keycode == KEY_E:
		_try_dash()
	elif event.keycode == KEY_SPACE:
		_attack_player()


func _exit_tree() -> void:
	for player in [start_player, hit_player, ringout_player]:
		if is_instance_valid(player):
			player.stop()
			player.stream = null


func start_match() -> void:
	if started or finished:
		return
	started = true
	time_left = MATCH_SECONDS
	tutorial_panel.visible = false
	if is_instance_valid(start_player):
		start_player.play()
	_update_hud()


func step_simulation(delta: float, direction: Vector2 = Vector2.ZERO, attack: bool = false, dash: bool = false) -> void:
	if not started or finished or delta <= 0.0:
		return
	elapsed += delta
	time_left = maxf(0.0, time_left - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	dash_timer = maxf(0.0, dash_timer - delta)
	for index in fighter_positions.size():
		attack_cooldowns[index] = maxf(0.0, attack_cooldowns[index] - delta)
	if not fighter_alive[0]:
		_finish_match()
		return
	if dash:
		_try_dash()
	if not direction.is_zero_approx():
		fighter_facing[0] = direction.normalized()
	var player_speed := _player_move_speed() * (1.7 if dash_timer > 0.0 else 1.0)
	fighter_positions[0] += direction.normalized() * player_speed * delta
	if attack:
		_attack_player()
	_update_bots(delta)
	for index in fighter_positions.size():
		if not fighter_alive[index]:
			continue
		fighter_positions[index] += fighter_velocity[index] * delta
		fighter_velocity[index] = fighter_velocity[index].move_toward(Vector2.ZERO, 230.0 * delta)
		if fighter_positions[index].distance_to(RING_CENTER) > RING_OUT_RADIUS:
			fighter_alive[index] = false
			fighter_velocity[index] = Vector2.ZERO
			if last_attacker[index] == 0:
				ringouts += 1
			if is_instance_valid(ringout_player):
				ringout_player.play()
	_update_fighters()
	_evaluate_match()
	_update_hud()
	queue_redraw()


func _update_bots(delta: float) -> void:
	for index in range(1, fighter_positions.size()):
		if not fighter_alive[index]:
			continue
		var target_index := _nearest_target(index)
		if target_index < 0:
			continue
		var target_position: Vector2 = fighter_positions[target_index]
		var toward := target_position - fighter_positions[index]
		var distance := toward.length()
		if distance > 48.0:
			var speed := 72.0 + difficulty * 19.0 + float(fighter_damage[index]) * 0.03
			fighter_positions[index] += toward.normalized() * speed * delta
			fighter_facing[index] = toward.normalized()
		elif attack_cooldowns[index] <= 0.0:
			_apply_hit(index, target_index)
			attack_cooldowns[index] = maxf(0.48, 1.0 - difficulty * 0.16)


func _nearest_target(attacker: int) -> int:
	var nearest := -1
	var best_distance := INF
	for index in fighter_positions.size():
		if index == attacker or not fighter_alive[index]:
			continue
		var distance := fighter_positions[attacker].distance_squared_to(fighter_positions[index])
		if distance < best_distance:
			best_distance = distance
			nearest = index
	return nearest


func _attack_player() -> void:
	if attack_cooldowns[0] > 0.0 or not fighter_alive[0]:
		return
	var target := -1
	var best_distance := 58.0
	for index in range(1, fighter_positions.size()):
		if not fighter_alive[index]:
			continue
		var offset: Vector2 = fighter_positions[index] - fighter_positions[0]
		var distance := offset.length()
		if distance < best_distance and fighter_facing[0].dot(offset.normalized()) > 0.15:
			target = index
			best_distance = distance
	if target >= 0:
		_apply_hit(0, target)
	attack_cooldowns[0] = 0.62


func _apply_hit(attacker: int, target: int) -> void:
	var direction: Vector2 = (fighter_positions[target] - fighter_positions[attacker]).normalized()
	if direction.is_zero_approx():
		direction = Vector2.RIGHT
	var force := 105.0 + fighter_damage[target] * 2.0
	if target == 0 and selected_creature_id == "moss_badger":
		force *= 0.82
	if attacker == 0 and selected_creature_id == "moss_badger":
		force *= 1.18
	fighter_damage[target] += 14.0 + difficulty * 2.0
	last_attacker[target] = attacker
	fighter_velocity[target] = direction * force
	fighter_positions[target] += direction * 3.0
	if is_instance_valid(hit_player):
		hit_player.play()


func _try_dash() -> void:
	if dash_cooldown > 0.0 or not started or finished:
		return
	dash_timer = 0.18
	dash_cooldown = 1.25 if selected_creature_id != "river_otter" else 0.92
	if fighter_facing[0].is_zero_approx():
		fighter_facing[0] = Vector2.RIGHT
	fighter_velocity[0] = fighter_facing[0].normalized() * 235.0


func _evaluate_match() -> void:
	var remaining: Array[int] = []
	for index in fighter_alive.size():
		if fighter_alive[index]:
			remaining.append(index)
	if remaining.size() <= 1:
		_finish_match()
	elif time_left <= 0.0:
		var best_damage := INF
		var tied := false
		var winner := -1
		for index in remaining:
			if fighter_damage[index] < best_damage:
				best_damage = fighter_damage[index]
				winner = index
				tied = false
			elif is_equal_approx(fighter_damage[index], best_damage):
				tied = true
		player_won = winner == 0 and not tied
		draw_result = tied
		_finish_match()


func _finish_match() -> void:
	if finished:
		return
	finished = true
	player_won = player_won or (fighter_alive[0] and _alive_count() == 1)
	draw_result = draw_result or (_alive_count() > 1 and time_left <= 0.0)
	var score := ringouts * 100 + maxi(0, roundi(time_left))
	var key := _record_key()
	var records := _read_records()
	var previous := int(records.get(key, 0))
	if score > previous:
		records[key] = score
		_write_records(records)
		best_record = score
	profile_store.record_match(selected_creature_id, player_won, elapsed > 0.0)
	var reward_key := "knockout_arena:%s:%s:%s" % [Time.get_date_string_from_system(), selected_creature_id, DIFFICULTIES[difficulty]]
	var reward: Dictionary = inventory.grant_currency(15 + (35 if player_won else 0), reward_key)
	daily_reward_claimed = bool(reward.get("ok", false))
	if daily_reward_claimed:
		profile_store.grant_xp(selected_creature_id, 30 + (70 if player_won else 0))
	_update_hud()
	queue_redraw()


func _alive_count() -> int:
	var count := 0
	for alive in fighter_alive:
		if alive:
			count += 1
	return count


func _reset_match() -> void:
	started = false
	finished = false
	player_won = false
	draw_result = false
	elapsed = 0.0
	time_left = MATCH_SECONDS
	ringouts = 0
	fighter_positions = [Vector2(205.0, 210.0), Vector2(430.0, 160.0), Vector2(398.0, 278.0), Vector2(240.0, 285.0)]
	fighter_velocity = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
	fighter_facing = [Vector2.RIGHT, Vector2.LEFT, Vector2.LEFT, Vector2.RIGHT]
	fighter_damage = [0.0, 0.0, 0.0, 0.0]
	fighter_alive = [true, true, true, true]
	last_attacker = [-1, -1, -1, -1]
	attack_cooldowns = [0.0, 0.0, 0.0, 0.0]
	dash_cooldown = 0.0
	daily_reward_claimed = false
	_update_fighters()
	tutorial_panel.visible = true
	_update_hud()
	queue_redraw()


func _create_fighters() -> void:
	for index in ROSTER.size():
		var creature := selected_creature_id if index == 0 else str(ROSTER[index])
		var sprite := Sprite2D.new()
		sprite.texture = load("res://assets/creatures/%s.png" % creature)
		sprite.position = fighter_positions[index]
		sprite.scale = Vector2(0.13, 0.13) if index == 0 else Vector2(0.12, 0.12)
		sprite.flip_h = index > 1
		sprite.z_index = 5
		add_child(sprite)
		animal_nodes.append(sprite)


func _create_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var panel := Panel.new()
	panel.position = Vector2(20.0, 14.0)
	panel.size = Vector2(600.0, 53.0)
	canvas.add_child(panel)
	var stack := VBoxContainer.new()
	stack.position = Vector2(8.0, 3.0)
	stack.size = Vector2(584.0, 49.0)
	panel.add_child(stack)
	score_label = Label.new()
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_label.add_theme_font_size_override("font_size", 16)
	stack.add_child(score_label)
	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 10)
	stack.add_child(status_label)
	hint_label = Label.new()
	hint_label.position = Vector2(20.0, 330.0)
	hint_label.size = Vector2(600.0, 20.0)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.add_theme_font_size_override("font_size", 10)
	canvas.add_child(hint_label)
	result_label = Label.new()
	result_label.position = Vector2(110.0, 302.0)
	result_label.size = Vector2(420.0, 22.0)
	result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_label.add_theme_font_size_override("font_size", 11)
	canvas.add_child(result_label)
	tutorial_panel = PanelContainer.new()
	tutorial_panel.position = Vector2(126.0, 107.0)
	tutorial_panel.size = Vector2(388.0, 182.0)
	canvas.add_child(tutorial_panel)
	var tutorial := VBoxContainer.new()
	tutorial.add_theme_constant_override("separation", 8)
	tutorial_panel.add_child(tutorial)
	var title := Label.new()
	title.text = "WILDSEED RING-OUT"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 21)
	tutorial.add_child(title)
	var description := Label.new()
	description.text = "Push animal rivals beyond the glowing ring. Impacts raise damage and knockback. Last creature standing wins; the lowest damage wins if time expires."
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tutorial.add_child(description)
	difficulty_label = Label.new()
	difficulty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tutorial.add_child(difficulty_label)
	var choices := HBoxContainer.new()
	choices.alignment = BoxContainer.ALIGNMENT_CENTER
	tutorial.add_child(choices)
	for index in DIFFICULTIES.size():
		var button := Button.new()
		button.text = "%d · %s" % [index + 1, DIFFICULTIES[index]]
		button.pressed.connect(_choose_difficulty.bind(index))
		choices.add_child(button)
	var start_button := Button.new()
	start_button.text = "ENTER · FIGHT"
	start_button.pressed.connect(start_match)
	tutorial.add_child(start_button)


func _create_audio() -> void:
	start_player = _add_audio("RingStart", preload("res://assets/audio/knockout_start.wav"), -7.0)
	hit_player = _add_audio("RingHit", preload("res://assets/audio/knockout_hit.wav"), -9.0)
	ringout_player = _add_audio("RingOut", preload("res://assets/audio/ring_out.wav"), -7.0)


func _add_audio(node_name: String, stream: AudioStreamWAV, volume: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = "SFX"
	player.name = node_name
	player.stream = stream
	player.volume_db = volume
	add_child(player)
	return player


func _choose_difficulty(value: int) -> void:
	difficulty = clampi(value, 0, 2)
	_update_hud()


func _update_hud() -> void:
	if score_label == null:
		return
	var alive := _alive_count()
	var damage := roundi(fighter_damage[0]) if fighter_damage.size() > 0 else 0
	score_label.text = "%s  ·  DAMAGE %03d%%  ·  RING-OUTS %d" % [_creature_name(selected_creature_id).to_upper(), damage, ringouts]
	if not started:
		status_label.text = "DIFFICULTY %s  ·  LAST RECORD %d" % [DIFFICULTIES[difficulty].to_upper(), best_record]
		difficulty_label.text = "Difficulty: %s  ·  Best: %d" % [DIFFICULTIES[difficulty], best_record]
		hint_label.text = "1–3 difficulty  ·  ENTER start  ·  WASD move  ·  SPACE strike  ·  E dash  ·  ESC grove"
	elif finished:
		status_label.text = "TIME %02d  ·  %d CREATURES REMAIN" % [ceili(time_left), alive]
		hint_label.text = "R replay  ·  ESC grove"
		result_label.text = ("VICTORY" if player_won else ("DRAW" if draw_result else "RING-OUT")) + (" · DAILY REWARD CLAIMED" if daily_reward_claimed else " · REWARD ALREADY CLAIMED")
	else:
		status_label.text = "%s  ·  %03d SEC  ·  %d/4 IN RING" % [DIFFICULTIES[difficulty].to_upper(), ceili(time_left), alive]
		hint_label.text = "WASD move  ·  SPACE strike  ·  E dash  ·  ESC grove"
		result_label.text = ""


func _update_fighters() -> void:
	if animal_nodes.size() != fighter_positions.size():
		return
	for index in animal_nodes.size():
		animal_nodes[index].position = fighter_positions[index]
		animal_nodes[index].flip_h = fighter_facing[index].x < 0.0
		animal_nodes[index].modulate = Color.WHITE if fighter_alive[index] else Color(0.42, 0.45, 0.49, 0.56)
		animal_nodes[index].z_index = 4 + roundi(fighter_positions[index].y / 100.0)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(640.0, 360.0)), Color("#1b293e"))
	draw_circle(RING_CENTER + Vector2(0.0, 6.0), RING_OUT_RADIUS + 3.0, Color(0.0, 0.0, 0.0, 0.25))
	draw_circle(RING_CENTER, RING_OUT_RADIUS, Color("#bb7950"))
	draw_circle(RING_CENTER, RING_OUT_RADIUS - 12.0, Color("#f2c16c"))
	draw_circle(RING_CENTER, RING_OUT_RADIUS - 24.0, Color("#537c68"))
	draw_circle(RING_CENTER, RING_OUT_RADIUS - 41.0, Color("#376b57"))
	draw_circle(RING_CENTER, 8.0, Color("#d6d9c0"))
	for index in 16:
		var angle := TAU * float(index) / 16.0
		var point := RING_CENTER + Vector2(cos(angle), sin(angle)) * (RING_OUT_RADIUS - 18.0)
		draw_circle(point, 2.0, Color("#e2d9ad"))
	if started and not finished:
		draw_arc(RING_CENTER, RING_OUT_RADIUS, 0.0, TAU, 96, Color("#ffd882"), 3.0)


func _player_move_speed() -> float:
	return 122.0 if selected_creature_id == "river_otter" else (102.0 if selected_creature_id == "moss_badger" else 112.0)


func _record_key() -> String:
	return "%s:%s" % [selected_creature_id, DIFFICULTIES[difficulty]]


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
