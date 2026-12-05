extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	assert(DisplayServer.get_name() != "headless", "ambience runtime smoke requires a windowed audio runtime")
	var settings: Node = root.get_node("AudioSettings")
	var tracks := {
		"grove": "res://assets/audio/ambience_mosslight.wav",
		"water": "res://assets/audio/ambience_water.wav",
		"wind": "res://assets/audio/ambience_wind.wav",
		"rain": "res://assets/audio/ambience_rain.wav",
		"cave": "res://assets/audio/ambience_cave.wav",
		"festival": "res://assets/audio/ambience_festival.wav",
	}
	for event in tracks:
		var player: AudioStreamPlayer = settings.play_ambience_track(str(tracks[event]), -18.0)
		assert(player is AudioStreamPlayer, "%s ambience should create a player" % event)
		assert(player.bus == "Ambience", "%s ambience should use the Ambience bus" % event)
		assert(player.stream is AudioStreamWAV, "%s ambience should be a WAV stream" % event)
		assert((player.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD, "%s ambience should loop" % event)
		assert(player.playing, "%s ambience playback should start" % event)
		assert(settings._current_ambience_path == tracks[event], "%s should become the active environment" % event)
	settings.stop_ambience_track()
	assert(settings._current_ambience_path.is_empty(), "stopping ambience should clear the active context")
	print("audio_ambience_runtime_smoke: PASS (six loops, playback, context replacement and Ambience bus)")
	await create_timer(0.15).timeout
	quit(0)
