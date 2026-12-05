extends Node

const BUS_NAMES := ["Music", "SFX", "Ambience", "UI"]
const SETTINGS_PATH := "user://audio_settings.cfg"
const DEFAULTS := {"Music": 0.72, "SFX": 0.82, "Ambience": 0.68, "UI": 0.85}
const UI_CONFIRM_PATH := "res://assets/audio/ui_confirm.wav"
const UI_CANCEL_PATH := "res://assets/audio/ui_cancel.wav"

var _config := ConfigFile.new()
var _panel: CanvasLayer
var _sliders: Dictionary = {}
var _music_player: AudioStreamPlayer
var _current_music_path := ""
var _ambience_player: AudioStreamPlayer
var _current_ambience_path := ""
var last_cue_path := ""
var last_cue_bus := ""
var cue_history: Array[Dictionary] = []


func _ready() -> void:
	_ensure_buses()
	_config.load(SETTINGS_PATH)
	for category in BUS_NAMES:
		_apply_volume(category, float(_config.get_value("audio", category, DEFAULTS[category])))


func _exit_tree() -> void:
	if is_instance_valid(_music_player):
		stop_music_track()
		_music_player.bus = "Master"
		_music_player.free()
		_music_player = null
	if is_instance_valid(_ambience_player):
		stop_ambience_track()
		_ambience_player.bus = "Master"
		_ambience_player.free()
		_ambience_player = null
	for bus_index in range(AudioServer.bus_count - 1, 0, -1):
		if BUS_NAMES.has(AudioServer.get_bus_name(bus_index)):
			AudioServer.remove_bus(bus_index)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F2:
		toggle_panel()
		get_viewport().set_input_as_handled()


func set_category_volume(category: String, value: float, persist: bool = true) -> void:
	if not BUS_NAMES.has(category):
		return
	var normalized := clampf(value, 0.0, 1.0)
	_apply_volume(category, normalized)
	if _sliders.has(category) and is_instance_valid(_sliders[category]):
		_sliders[category].set_value_no_signal(normalized)
	if persist:
		_config.set_value("audio", category, normalized)
		_config.save(SETTINGS_PATH)


func get_category_volume(category: String) -> float:
	if not BUS_NAMES.has(category):
		return 0.0
	return float(_config.get_value("audio", category, DEFAULTS[category]))


func play_music_track(resource_path: String, player_volume_db: float = -12.0) -> AudioStreamPlayer:
	if DisplayServer.get_name() == "headless":
		_current_music_path = resource_path
		return null
	if resource_path == _current_music_path and is_instance_valid(_music_player) and _music_player.playing:
		return _music_player
	var source := load(resource_path) as AudioStreamWAV
	if source == null:
		push_warning("Missing music track: %s" % resource_path)
		return null
	if not is_instance_valid(_music_player):
		_music_player = AudioStreamPlayer.new()
		_music_player.name = "ContextMusicPlayer"
		_music_player.bus = "Music"
		add_child(_music_player)
	else:
		_music_player.stop()
	var looping := source.duplicate() as AudioStreamWAV
	looping.loop_mode = AudioStreamWAV.LOOP_FORWARD
	looping.loop_begin = 0
	looping.loop_end = int(looping.get_length() * looping.mix_rate)
	_music_player.stream = looping
	_music_player.volume_db = player_volume_db
	_music_player.play()
	_current_music_path = resource_path
	return _music_player


func stop_music_track() -> void:
	if is_instance_valid(_music_player):
		_music_player.stop()
		_music_player.stream = null
	_current_music_path = ""


func play_ambience_track(resource_path: String, player_volume_db: float = -16.0) -> AudioStreamPlayer:
	if DisplayServer.get_name() == "headless":
		_current_ambience_path = resource_path
		return null
	if resource_path == _current_ambience_path and is_instance_valid(_ambience_player) and _ambience_player.playing:
		return _ambience_player
	var source := load(resource_path) as AudioStreamWAV
	if source == null:
		push_warning("Missing ambience loop: %s" % resource_path)
		return null
	if not is_instance_valid(_ambience_player):
		_ambience_player = AudioStreamPlayer.new()
		_ambience_player.name = "ContextAmbiencePlayer"
		_ambience_player.bus = "Ambience"
		add_child(_ambience_player)
	else:
		_ambience_player.stop()
	var looping := source.duplicate() as AudioStreamWAV
	looping.loop_mode = AudioStreamWAV.LOOP_FORWARD
	looping.loop_begin = 0
	looping.loop_end = int(looping.get_length() * looping.mix_rate)
	_ambience_player.stream = looping
	_ambience_player.volume_db = player_volume_db
	_ambience_player.play()
	_current_ambience_path = resource_path
	return _ambience_player


func stop_ambience_track() -> void:
	if is_instance_valid(_ambience_player):
		_ambience_player.stop()
		_ambience_player.stream = null
	_current_ambience_path = ""


func play_cue(resource_path: String, bus_name: String = "SFX", player_volume_db: float = -8.0) -> AudioStreamPlayer:
	if not BUS_NAMES.has(bus_name) or bus_name == "Music":
		return null
	last_cue_path = resource_path
	last_cue_bus = bus_name
	cue_history.append({"path": resource_path, "bus": bus_name})
	if cue_history.size() > 128:
		cue_history.pop_front()
	if DisplayServer.get_name() == "headless":
		return null
	var stream := load(resource_path) as AudioStreamWAV
	if stream == null:
		push_warning("Missing sound cue: %s" % resource_path)
		return null
	var player := AudioStreamPlayer.new()
	player.bus = bus_name
	player.volume_db = player_volume_db
	player.stream = stream
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()
	return player


func toggle_panel() -> void:
	if not is_instance_valid(_panel):
		_build_panel()
	_panel.visible = not _panel.visible
	play_cue(UI_CANCEL_PATH if not _panel.visible else UI_CONFIRM_PATH, "UI", -12.0)


func _ensure_buses() -> void:
	for bus_name in BUS_NAMES:
		var bus_index := AudioServer.get_bus_index(bus_name)
		if bus_index < 0:
			AudioServer.add_bus()
			bus_index = AudioServer.bus_count - 1
			AudioServer.set_bus_name(bus_index, bus_name)
		AudioServer.set_bus_send(bus_index, "Master")


func _apply_volume(category: String, value: float) -> void:
	var bus_index := AudioServer.get_bus_index(category)
	if bus_index < 0:
		return
	AudioServer.set_bus_mute(bus_index, value <= 0.0)
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(maxf(value, 0.0001)))


func _build_panel() -> void:
	_panel = CanvasLayer.new()
	_panel.name = "AudioSettingsOverlay"
	_panel.layer = 100
	get_tree().root.add_child(_panel)
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.025, 0.055, 0.045, 0.84)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.add_child(backdrop)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(360.0, 260.0)
	card.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	card.position = Vector2(-180.0, -130.0)
	_panel.add_child(card)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	card.add_child(column)
	var title := Label.new()
	title.text = "Sound settings  ·  F2 to close"
	title.add_theme_color_override("font_color", Color("#f0d69b"))
	column.add_child(title)
	for category in BUS_NAMES:
		var row := HBoxContainer.new()
		var label := Label.new()
		label.text = category
		label.custom_minimum_size.x = 100.0
		row.add_child(label)
		var slider := HSlider.new()
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.01
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slider.value = get_category_volume(category)
		slider.value_changed.connect(_on_slider_changed.bind(category))
		_sliders[category] = slider
		row.add_child(slider)
		column.add_child(row)
	var hint := Label.new()
	hint.text = "Music, effects, ambience and interface are independent."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(hint)
	_panel.visible = false


func _on_slider_changed(value: float, category: String) -> void:
	set_category_volume(category, value)
