extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var settings: Node = root.get_node("AudioSettings")
	var previous := {}
	for category in ["Music", "SFX", "Ambience", "UI"]:
		assert(AudioServer.get_bus_index(category) >= 0, "%s bus should exist" % category)
		previous[category] = settings.get_category_volume(category)
	settings.set_category_volume("Music", 0.31)
	settings.set_category_volume("SFX", 0.57)
	assert(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")), linear_to_db(0.31)), "music bus should follow its own slider value")
	assert(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("SFX")), linear_to_db(0.57)), "effects bus should follow its own slider value")
	assert(is_equal_approx(settings.get_category_volume("Ambience"), previous["Ambience"]), "changing music/effects must not change ambience")
	var persisted := ConfigFile.new()
	assert(persisted.load(settings.SETTINGS_PATH) == OK, "audio settings should persist locally")
	assert(is_equal_approx(float(persisted.get_value("audio", "Music")), 0.31), "music preference should survive reload")
	settings.toggle_panel()
	await process_frame
	assert(settings._panel.visible, "F2 overlay should expose audio controls")
	assert(settings._sliders.size() == 4, "overlay should expose four independent category sliders")
	settings.toggle_panel()
	for category in previous:
		settings.set_category_volume(category, float(previous[category]))
	var arena = load("res://scenes/arena.tscn").instantiate()
	arena.profile_path = "user://audio_settings_smoke_profile.json"
	root.add_child(arena)
	await process_frame
	assert(arena.ui.get_node_or_null("AudioSettingsButton") != null, "arena should expose a visible audio settings entry point")
	if arena.arena_music_player != null:
		assert(arena.arena_music_player.bus == "Music" and arena.arena_music_player.playing, "arena theme should play through the Music bus")
	assert(settings._current_music_path.ends_with("music_arena_verdant_ring.wav"), "arena should select the Verdant Ring theme")
	assert(arena.ambience_player.bus == "Ambience", "arena ambience should use the independent Ambience bus")
	assert(arena.impact_player.bus == "SFX" and arena.boss_audio_player.bus == "SFX", "combat and boss cues should use SFX")
	arena._set_boss_challenge_mode()
	assert(settings._current_music_path.ends_with("music_rootback_ancient_guardian.wav"), "Rootback challenge should select its original boss theme")
	arena._damage_rival(350.0, 0.0, 0.0)
	assert(arena.boss_phase == 2 and settings._current_music_path.ends_with("music_rootback_awakening.wav"), "Rootback phase change should switch to its awakening theme")
	if arena.arena_music_player != null:
		arena.arena_music_player.stop()
		arena.arena_music_player.stream = null
	arena.ambience_player.stop()
	arena.ambience_player.stream = null
	arena.free()
	await process_frame
	print("audio_settings_smoke: PASS (four buses, persistence, overlay, arena/boss/phase music routing and combat SFX)")
	settings.stop_music_track()
	await create_timer(0.15).timeout
	quit(0)
