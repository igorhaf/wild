extends Node2D

const ProfileStoreScript = preload("res://scripts/profile_store.gd")
const EquipmentInventoryScript = preload("res://scripts/equipment_inventory.gd")
const BACKGROUND_PATH := "res://assets/backgrounds/mosslight-grove-background.png"
const DIFFICULTIES := ["Explorador", "Rastreador", "Naturalista"]
const TIME_LIMITS := [115.0, 95.0, 78.0]
const OBJECTIVE_SECONDS := [1.7, 2.25, 2.8]
const ROUTES := [
	[Vector2(177.0, 103.0), Vector2(323.0, 255.0), Vector2(514.0, 116.0)],
	[Vector2(487.0, 101.0), Vector2(324.0, 255.0), Vector2(132.0, 119.0)]
]
const OBJECTIVE_NAMES := ["Rootglass Shard", "Dewseed Cache", "Windroot Seal", "Moonfern Sprout"]
const OBJECTIVE_COLORS := [Color("#9ed8cf"), Color("#f2d27a"), Color("#b7a0df"), Color("#a7d77e")]

var difficulty := 1
var daily_seed := 0
var route_index := 0
var route_points: Array[Vector2] = []
var objective_kinds: Array[int] = []
var objective_index := 0
var cooperation_progress := 0.0
var started := false
var finished := false
var won := false
var local_coop := false
var elapsed := 0.0
var time_left := 0.0
var score := 0
var objectives_cleared := 0
var player_position := Vector2(79.0, 285.0)
var partner_position := Vector2(48.0, 302.0)
var profile_path := "user://anima_wilds_profile.json"
var inventory_path := "user://anima_wilds_inventory.json"
var record_path := "user://anima_wilds_cooperative_expedition.json"
var selected_creature_id := "ember_fox"
var selected_creature_name := "Ember Fox"
var player_sprite: Sprite2D
var partner_sprite: Sprite2D
var profile_store
var inventory
var best_record := 0
var daily_reward_claimed := false
var start_signal: AudioStreamPlayer
var objective_signal: AudioStreamPlayer
var complete_signal: AudioStreamPlayer
var status_label: Label
var route_label: Label
var hint_label: Label
var result_label: Label
var tutorial_panel: PanelContainer
var difficulty_label: Label
var mode_button: Button


func _ready() -> void:
	get_node("/root/AudioSettings").stop_ambience_track()
	get_node("/root/AudioSettings").play_music_track("res://assets/audio/music_cooperative_expedition.wav", -12.0)
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		selected_creature_id = str(game_state.selected_creature_id)
		if str(game_state.pending_multiplayer_entry) == "local_cooperative_expedition":
			local_coop = true
			game_state.pending_multiplayer_entry = ""
	selected_creature_name = _creature_name(selected_creature_id)
	daily_seed = Time.get_date_string_from_system().hash()
	profile_store = ProfileStoreScript.new(profile_path)
	inventory = EquipmentInventoryScript.new(inventory_path)
	_generate_expedition()
	best_record = int(_read_records().get(_record_key(), 0))
	_create_world()
	_create_animals()
	_create_ui()
	_create_audio()
	_update_hud()
	queue_redraw()


func _process(delta: float) -> void:
	if not started or finished:
		return
	var direction := Vector2(
		float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
		float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
	)
	var partner_direction := Vector2.ZERO
	if local_coop:
		partner_direction = Vector2(
			float(Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_LEFT)),
			float(Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_UP))
		)
	step_simulation(delta, direction, Input.is_key_pressed(KEY_E), partner_direction, Input.is_key_pressed(KEY_ENTER))


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE:
		get_tree().change_scene_to_file("res://scenes/exploration.tscn")
	elif finished and event.keycode == KEY_R:
		_reset_expedition()
	elif not started:
		match event.keycode:
			KEY_1: difficulty = 0
			KEY_2: difficulty = 1
			KEY_3: difficulty = 2
			KEY_TAB: _toggle_local_coop()
			KEY_ENTER, KEY_KP_ENTER: start_expedition()
		_generate_expedition()
		best_record = int(_read_records().get(_record_key(), 0))
		_update_hud()
		queue_redraw()


func _exit_tree() -> void:
	for player in [start_signal, objective_signal, complete_signal]:
		if is_instance_valid(player):
			player.stop()
			player.stream = null


func _generate_expedition() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = daily_seed ^ (difficulty * 3947)
	route_index = rng.randi_range(0, ROUTES.size() - 1)
	route_points.clear()
	for point in ROUTES[route_index]:
		route_points.append(point)
	objective_kinds.clear()
	for index in route_points.size():
		objective_kinds.append(rng.randi_range(0, OBJECTIVE_NAMES.size() - 1))
	objective_index = 0


func start_expedition() -> void:
	if started or finished:
		return
	started = true
	time_left = TIME_LIMITS[difficulty]
	tutorial_panel.visible = false
	if is_instance_valid(start_signal):
		start_signal.play()
	_update_hud()


func step_simulation(delta: float, direction: Vector2 = Vector2.ZERO, interact: bool = false, partner_direction: Vector2 = Vector2.ZERO, partner_interact: bool = false) -> void:
	if not started or finished or delta <= 0.0:
		return
	elapsed += delta
	time_left = maxf(0.0, time_left - delta)
	var move_direction := direction.normalized()
	var speed := 118.0 if selected_creature_id != "river_otter" else 130.0
	player_position = _clamp_to_world(player_position + move_direction * speed * delta)
	if local_coop:
		partner_position = _clamp_to_world(partner_position + partner_direction.normalized() * 118.0 * delta)
	else:
		_update_partner(delta, move_direction)
	if is_instance_valid(player_sprite):
		player_sprite.position = player_position
		player_sprite.flip_h = move_direction.x < -0.05
	if is_instance_valid(partner_sprite):
		partner_sprite.position = partner_position
		partner_sprite.flip_h = partner_position.x > player_position.x
	var target := _current_target()
	var player_near := player_position.distance_to(target) <= 54.0
	var partner_near := partner_position.distance_to(target) <= 68.0
	var team_interacting := interact and (not local_coop or partner_interact)
	if team_interacting and player_near:
		var teamwork_rate := 1.0 if partner_near else (0.34 if not local_coop else 0.0)
		cooperation_progress = minf(OBJECTIVE_SECONDS[difficulty], cooperation_progress + delta * teamwork_rate)
		if is_instance_valid(objective_signal) and not objective_signal.playing:
			objective_signal.play()
		if cooperation_progress >= OBJECTIVE_SECONDS[difficulty]:
			_complete_objective()
	else:
		cooperation_progress = maxf(0.0, cooperation_progress - delta * 0.6)
	if time_left <= 0.0 and not finished:
		_finish_expedition(false)
	_update_hud()
	queue_redraw()


func _update_partner(delta: float, move_direction: Vector2) -> void:
	var follow_offset := -move_direction * 50.0 if not move_direction.is_zero_approx() else Vector2(-46.0, 14.0)
	var destination := _clamp_to_world(player_position + follow_offset)
	var speed := 126.0 + difficulty * 8.0
	partner_position = partner_position.move_toward(destination, speed * delta)


func _complete_objective() -> void:
	if objective_index >= route_points.size():
		return
	objectives_cleared += 1
	score += 250 + roundi(cooperation_progress * 80.0)
	objective_index += 1
	cooperation_progress = 0.0
	if is_instance_valid(complete_signal):
		complete_signal.play()
	if objective_index >= route_points.size():
		_finish_expedition(true)
	_update_hud()
	queue_redraw()


func _finish_expedition(success: bool) -> void:
	if finished:
		return
	finished = true
	won = success and objectives_cleared == route_points.size()
	if won:
		score += maxi(0, roundi(time_left * 8.0))
	var key := _record_key()
	var records := _read_records()
	var previous := int(records.get(key, 0))
	if score > previous:
		records[key] = score
		_write_records(records)
		best_record = score
	profile_store.record_match(selected_creature_id, won, elapsed > 0.0)
	var reward_key := "cooperative_expedition:%s:%s:%s" % [Time.get_date_string_from_system(), selected_creature_id, DIFFICULTIES[difficulty]]
	var reward: Dictionary = inventory.grant_currency(20 + (40 if won else 0), reward_key)
	daily_reward_claimed = bool(reward.get("ok", false))
	if daily_reward_claimed:
		profile_store.grant_xp(selected_creature_id, 35 + (85 if won else 0))
	_update_hud()
	queue_redraw()


func _reset_expedition() -> void:
	started = false
	finished = false
	won = false
	elapsed = 0.0
	time_left = 0.0
	score = 0
	objectives_cleared = 0
	cooperation_progress = 0.0
	player_position = Vector2(79.0, 285.0)
	partner_position = Vector2(48.0, 302.0)
	daily_reward_claimed = false
	_generate_expedition()
	best_record = int(_read_records().get(_record_key(), 0))
	if is_instance_valid(player_sprite):
		player_sprite.position = player_position
	if is_instance_valid(partner_sprite):
		partner_sprite.position = partner_position
	tutorial_panel.visible = true
	_update_hud()
	queue_redraw()


func _create_world() -> void:
	var background := Sprite2D.new()
	background.name = "MosslightExpedition"
	background.texture = load(BACKGROUND_PATH)
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	background.position = Vector2(320.0, 180.0)
	background.z_index = -10
	add_child(background)


func _create_animals() -> void:
	player_sprite = _create_animal(selected_creature_id, "ExpeditionLeader", player_position, 0.11)
	partner_sprite = _create_animal("moss_badger", "MossBadgerExpeditionPartner", partner_position, 0.10)
	player_sprite.z_index = 5
	partner_sprite.z_index = 5


func _create_animal(creature_id: String, node_name: String, position_value: Vector2, scale_value: float) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = node_name
	sprite.texture = load("res://assets/creatures/%s.png" % creature_id)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = position_value
	sprite.scale = Vector2(scale_value, scale_value)
	add_child(sprite)
	return sprite


func _create_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var panel := PanelContainer.new()
	panel.position = Vector2(16.0, 12.0)
	panel.size = Vector2(608.0, 80.0)
	canvas.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	status_label = _new_label(stack, 14)
	route_label = _new_label(stack, 10)
	hint_label = Label.new()
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.position = Vector2(10.0, 330.0)
	hint_label.size = Vector2(620.0, 18.0)
	hint_label.add_theme_font_size_override("font_size", 10)
	canvas.add_child(hint_label)
	result_label = Label.new()
	result_label.position = Vector2(110.0, 301.0)
	result_label.size = Vector2(420.0, 22.0)
	result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_label.add_theme_font_size_override("font_size", 11)
	canvas.add_child(result_label)
	tutorial_panel = PanelContainer.new()
	tutorial_panel.position = Vector2(110.0, 92.0)
	tutorial_panel.size = Vector2(420.0, 212.0)
	canvas.add_child(tutorial_panel)
	var tutorial := VBoxContainer.new()
	tutorial.add_theme_constant_override("separation", 7)
	tutorial_panel.add_child(tutorial)
	var title := Label.new()
	title.text = "MOSSlight · COOPERATIVE EXPEDITION"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	tutorial.add_child(title)
	var description := Label.new()
	description.text = "Travel together through the daily grove route. Clear three seed shrines before time runs out. Choose an autonomous Moss Badger partner or local two-player co-op."
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tutorial.add_child(description)
	difficulty_label = _new_label(tutorial, 11)
	difficulty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var choices := HBoxContainer.new()
	choices.alignment = BoxContainer.ALIGNMENT_CENTER
	tutorial.add_child(choices)
	for index in DIFFICULTIES.size():
		var button := Button.new()
		button.text = "%d · %s" % [index + 1, DIFFICULTIES[index]]
		button.pressed.connect(_choose_difficulty.bind(index))
		choices.add_child(button)
	var start_button := Button.new()
	start_button.text = "ENTER · EXPEDITION"
	start_button.pressed.connect(start_expedition)
	tutorial.add_child(start_button)
	mode_button = Button.new()
	mode_button.pressed.connect(_toggle_local_coop)
	tutorial.add_child(mode_button)
	_update_mode_button()


func _create_audio() -> void:
	start_signal = _add_audio("ExpeditionStart", preload("res://assets/audio/expedition_start.wav"), -7.0)
	objective_signal = _add_audio("ExpeditionPulse", preload("res://assets/audio/expedition_pulse.wav"), -11.0)
	complete_signal = _add_audio("ExpeditionClear", preload("res://assets/audio/expedition_clear.wav"), -8.0)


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
	_generate_expedition()
	best_record = int(_read_records().get(_record_key(), 0))
	_update_hud()
	queue_redraw()


func _toggle_local_coop() -> void:
	if started or finished:
		return
	local_coop = not local_coop
	if not local_coop:
		partner_position = player_position + Vector2(-46.0, 14.0)
	_update_mode_button()
	_update_hud()
	queue_redraw()


func _update_mode_button() -> void:
	if mode_button != null:
		mode_button.text = "MODE · LOCAL DUO (P1 WASD/E · P2 ARROWS/ENTER)" if local_coop else "MODE · SOLO WITH AUTONOMOUS MOSS BADGER"


func _update_hud() -> void:
	if status_label == null:
		return
	if not started:
		status_label.text = "%s  ·  DAILY TEAM ROUTE  ·  BEST %d" % [selected_creature_name.to_upper(), best_record]
		route_label.text = "DIFFICULTY %s  ·  THREE SHRINES  ·  ANIMAL PARTNER: MOSS BADGER" % DIFFICULTIES[difficulty].to_upper()
		difficulty_label.text = "Difficulty: %s  ·  Record: %d" % [DIFFICULTIES[difficulty], best_record]
		hint_label.text = "1–3 difficulty  ·  TAB / button: AI or local duo  ·  ENTER start  ·  ESC grove"
	elif finished:
		status_label.text = "%s  ·  %d/3 SHRINES  ·  SCORE %d" % [DIFFICULTIES[difficulty].to_upper(), objectives_cleared, score]
		route_label.text = "TIME LEFT %03d SEC  ·  BEST %d" % [ceili(time_left), best_record]
		hint_label.text = "R replay  ·  ESC grove"
		result_label.text = ("EXPEDITION COMPLETE" if won else "TIME EXPIRED · RETREAT") + (" · DAILY REWARD" if daily_reward_claimed else " · DAILY REWARD CLAIMED")
	else:
		var name: String = OBJECTIVE_NAMES[objective_kinds[objective_index]] if objective_index < objective_kinds.size() else "Complete"
		var team := "TEAM ASSIST" if partner_position.distance_to(_current_target()) <= 68.0 else "PARTNER CATCHING UP"
		status_label.text = "%s  ·  %03d SEC  ·  %d/3 SHRINES" % [DIFFICULTIES[difficulty].to_upper(), ceili(time_left), objectives_cleared]
		route_label.text = "%s  ·  %s  ·  COOP %02d%%" % [name.to_upper(), team, roundi(cooperation_progress / OBJECTIVE_SECONDS[difficulty] * 100.0)]
		hint_label.text = ("P1 WASD + E  ·  P2 arrows + hold ENTER  ·  " if local_coop else "WASD travel  ·  HOLD E with Moss Badger nearby  ·  ") + "ESC grove"
		result_label.text = ""


func _draw() -> void:
	if route_points.is_empty():
		return
	var route: PackedVector2Array = [Vector2(79.0, 285.0)]
	for point in route_points:
		route.append(point)
	for index in range(route.size() - 1):
		draw_line(route[index], route[index + 1], Color("#e6dfaa88"), 4.0, true)
	for index in route_points.size():
		var point := route_points[index]
		var color: Color = OBJECTIVE_COLORS[objective_kinds[index]]
		var cleared := index < objective_index
		draw_circle(point, 22.0, Color(0.05, 0.11, 0.10, 0.52))
		draw_circle(point, 16.0, color.darkened(0.45) if cleared else color)
		draw_circle(point, 8.0, Color("#f7edca") if not cleared else Color("#7caa81"))
		if started and not finished and index == objective_index:
			draw_arc(point, 29.0, 0.0, TAU, 32, Color("#fff2bd"), 2.0)
	if started and not finished and cooperation_progress > 0.0:
		var fraction: float = cooperation_progress / OBJECTIVE_SECONDS[difficulty]
		draw_arc(_current_target(), 35.0, -PI * 0.5, -PI * 0.5 + TAU * fraction, 32, Color("#ecf0a5"), 4.0)


func _current_target() -> Vector2:
	if objective_index >= route_points.size():
		return route_points.back() if not route_points.is_empty() else Vector2(320.0, 180.0)
	return route_points[objective_index]


func _clamp_to_world(value: Vector2) -> Vector2:
	return Vector2(clampf(value.x, 28.0, 612.0), clampf(value.y, 102.0, 325.0))


func _record_key() -> String:
	return "%s:%s" % [selected_creature_id, DIFFICULTIES[difficulty]]


func _creature_name(id: String) -> String:
	match id:
		"ember_fox": return "Ember Fox"
		"moss_badger": return "Moss Badger"
		"river_otter": return "River Otter"
		"amber_beetle": return "Amber Beetle"
	return "Wildseed"


func _new_label(parent: Node, size: int) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	parent.add_child(label)
	return label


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
