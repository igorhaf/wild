extends Control

const ArenaScene: PackedScene = preload("res://scenes/arena.tscn")
const START_AUDIO: AudioStreamWAV = preload("res://assets/audio/survival_start.wav")
const WAVE_CLEAR_AUDIO: AudioStreamWAV = preload("res://assets/audio/survival_wave_clear.wav")
const ProfileStoreScript = preload("res://scripts/profile_store.gd")
const EquipmentInventoryScript = preload("res://scripts/equipment_inventory.gd")
const TARGET_WAVES := 10
const DIFFICULTIES := ["Trilha", "Desafio", "Vendaval"]

var profile_path := "user://anima_wilds_profile.json"
var inventory_path := "user://anima_wilds_inventory.json"
var record_path := "user://anima_wilds_survival_waves.json"
var arena: Node2D
var difficulty := 1
var selected_creature_id := "ember_fox"
var profile_store
var inventory
var started := false
var result_processed := false
var shade: ColorRect
var panel: PanelContainer
var title_label: Label
var details_label: Label
var difficulty_label: Label
var result_label: Label
var start_player: AudioStreamPlayer
var wave_player: AudioStreamPlayer
var last_wave_seen := 1


func _ready() -> void:
	get_node("/root/AudioSettings").stop_ambience_track()
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		selected_creature_id = str(game_state.selected_creature_id)
	profile_store = ProfileStoreScript.new(profile_path)
	inventory = EquipmentInventoryScript.new(inventory_path)
	arena = ArenaScene.instantiate()
	arena.profile_path = profile_path
	arena.survival_minigame_mode = true
	arena.survival_wave_limit = TARGET_WAVES
	arena.survival_minigame_difficulty = difficulty
	arena.set_physics_process(false)
	arena.set_process_unhandled_input(false)
	add_child(arena)
	get_node("/root/AudioSettings").play_music_track("res://assets/audio/music_wildgames_carnival.wav", -12.0)
	arena.set_physics_process(false)
	arena.set_process_unhandled_input(false)
	start_player = AudioStreamPlayer.new()
	start_player.bus = "SFX"
	start_player.name = "SurvivalStartAudio"
	start_player.stream = START_AUDIO
	start_player.volume_db = -7.0
	add_child(start_player)
	wave_player = AudioStreamPlayer.new()
	wave_player.bus = "SFX"
	wave_player.name = "SurvivalWaveAudio"
	wave_player.stream = WAVE_CLEAR_AUDIO
	wave_player.volume_db = -7.0
	add_child(wave_player)
	_build_overlay()
	_show_tutorial()


func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		leave_to_grove()
		return
	if not started:
		match event.keycode:
			KEY_1: _select_difficulty(0)
			KEY_2: _select_difficulty(1)
			KEY_3: _select_difficulty(2)
			KEY_ENTER, KEY_KP_ENTER: start_run()
		get_viewport().set_input_as_handled()
	elif arena.ended and event.keycode == KEY_R:
		start_run(true)
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if started and arena.survival_wave_index > last_wave_seen:
		last_wave_seen = arena.survival_wave_index
		wave_player.play()
	if started and not result_processed and arena.ended:
		_complete_run()


func _exit_tree() -> void:
	for player in [start_player, wave_player]:
		if is_instance_valid(player):
			player.stop()
			player.stream = null


func _build_overlay() -> void:
	shade = ColorRect.new()
	shade.name = "SurvivalOverlay"
	shade.color = Color(0.025, 0.055, 0.09, 0.9)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(shade)
	panel = PanelContainer.new()
	panel.name = "SurvivalPanel"
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-225.0, -135.0)
	panel.size = Vector2(450.0, 270.0)
	shade.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 12)
	panel.add_child(stack)
	title_label = Label.new()
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 25)
	title_label.add_theme_color_override("font_color", Color("#e7f6c6"))
	stack.add_child(title_label)
	details_label = Label.new()
	details_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	details_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details_label.add_theme_font_size_override("font_size", 14)
	details_label.add_theme_color_override("font_color", Color("#d1dfdc"))
	stack.add_child(details_label)
	difficulty_label = Label.new()
	difficulty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	difficulty_label.add_theme_font_size_override("font_size", 13)
	stack.add_child(difficulty_label)
	var choices := HBoxContainer.new()
	choices.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_child(choices)
	for index in DIFFICULTIES.size():
		var button := Button.new()
		button.text = "%d · %s" % [index + 1, DIFFICULTIES[index]]
		button.pressed.connect(_select_difficulty.bind(index))
		choices.add_child(button)
	result_label = Label.new()
	result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_label.add_theme_font_size_override("font_size", 13)
	result_label.add_theme_color_override("font_color", Color("#f1d590"))
	result_label.visible = false
	stack.add_child(result_label)
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_child(actions)
	var start_button := Button.new()
	start_button.name = "SurvivalStart"
	start_button.text = "ENTER  ·  BEGIN"
	start_button.pressed.connect(start_run)
	actions.add_child(start_button)
	var replay_button := Button.new()
	replay_button.name = "SurvivalReplay"
	replay_button.text = "R  ·  REPLAY"
	replay_button.visible = false
	replay_button.pressed.connect(start_run.bind(true))
	actions.add_child(replay_button)
	var exit_button := Button.new()
	exit_button.text = "ESC  ·  GROVE"
	exit_button.pressed.connect(leave_to_grove)
	actions.add_child(exit_button)
	set_meta("replay_button", replay_button)
	set_meta("start_button", start_button)
	_update_tutorial_text()


func _show_tutorial() -> void:
	started = false
	result_processed = false
	shade.visible = true
	title_label.text = "MOSS LIGHT SURVIVAL"
	details_label.text = "Defeat ten growing packs of animal rivals. Your health carries between waves. Move, strike, guard, dodge and use your special through the arena controls."
	result_label.visible = false
	(get_meta("replay_button") as Button).visible = false
	_update_tutorial_text()


func _update_tutorial_text() -> void:
	difficulty_label.text = "Difficulty: %s  ·  Best: wave %d" % [DIFFICULTIES[difficulty], _load_record()]


func _select_difficulty(value: int) -> void:
	difficulty = clampi(value, 0, DIFFICULTIES.size() - 1)
	arena.survival_minigame_difficulty = difficulty
	if arena.survival_mode:
		arena._set_survival_mode()
	_update_tutorial_text()


func start_run(replay: bool = false) -> void:
	if replay or started:
		arena.survival_minigame_difficulty = difficulty
		arena._set_survival_mode()
	last_wave_seen = 1
	started = true
	result_processed = false
	shade.visible = false
	arena.set_process_unhandled_input(true)
	arena.set_physics_process(true)
	if is_instance_valid(start_player):
		start_player.play()


func _complete_run() -> void:
	result_processed = true
	var victory := bool(arena.survival_minigame_completed)
	var cleared := TARGET_WAVES if victory else maxi(0, int(arena.survival_wave_index) - 1)
	var key := "%s:%s" % [selected_creature_id, DIFFICULTIES[difficulty]]
	var records := _read_records()
	var previous := int(records.get(key, 0))
	if cleared > previous:
		records[key] = cleared
		_write_records(records)
	var day := Time.get_date_string_from_system()
	var reward_key := "survival_waves:%s:%s:%s" % [day, selected_creature_id, DIFFICULTIES[difficulty]]
	var currency_reward := 20 + (40 if victory else 0)
	var reward: Dictionary = inventory.grant_currency(currency_reward, reward_key)
	var xp := 0
	if bool(reward.get("ok", false)):
		var progress_reward: Dictionary = profile_store.grant_xp(selected_creature_id, 35 + (75 if victory else 0))
		xp = int(progress_reward.earned)
	arena.message_label.text += "\nDAILY REWARD: +%d XP, +%d GROVE TOKENS%s" % [xp, currency_reward if bool(reward.get("ok", false)) else 0, "" if bool(reward.get("ok", false)) else " · ALREADY CLAIMED"]
	shade.visible = true
	title_label.text = "TEN WAVES CLEARED" if victory else "THE GROVE CALLS YOU BACK"
	details_label.text = "You cleared %d of %d waves. Best record: %d." % [cleared, TARGET_WAVES, maxi(previous, cleared)]
	difficulty_label.text = "Difficulty: %s" % DIFFICULTIES[difficulty]
	result_label.text = "Daily reward claimed: +%d XP and %d Grove Tokens." % [xp, currency_reward] if bool(reward.get("ok", false)) else "Today's reward for this creature and difficulty was already claimed."
	result_label.visible = true
	(get_meta("start_button") as Button).visible = false
	(get_meta("replay_button") as Button).visible = true


func leave_to_grove() -> void:
	get_tree().change_scene_to_file("res://scenes/exploration.tscn")


func _load_record() -> int:
	return int(_read_records().get("%s:%s" % [selected_creature_id, DIFFICULTIES[difficulty]], 0))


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
