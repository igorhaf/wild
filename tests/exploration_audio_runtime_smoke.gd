extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var scene = load("res://scenes/exploration.tscn").instantiate()
	var profile_path := "user://exploration_audio_runtime_smoke_profile.json"
	root.get_node("GameState").selected_creature_id = "moss_badger"
	scene.profile_path = profile_path
	root.add_child(scene)
	await process_frame
	assert(scene.grove_music is AudioStreamPlayer, "windowed exploration should create an audio player")
	assert(scene.grove_music.stream is AudioStreamWAV, "windowed exploration should load the Mosslight loop")
	assert(scene.grove_music.bus == "Music", "Mosslight loop should use the independent Music bus")
	assert((scene.grove_music.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD, "Mosslight music should loop")
	assert(scene.grove_music.playing, "Mosslight music should start in the windowed runtime")
	print("exploration_audio_runtime_smoke: PASS (shared Music bus, original Mosslight loop and playback started)")
	scene.queue_free()
	await process_frame
	await create_timer(0.1).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	root.get_node("GameState").selected_creature_id = "ember_fox"
	scene = null
	quit(0)
