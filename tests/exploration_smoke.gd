extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var scene = load("res://scenes/exploration.tscn").instantiate()
	var profile_path := "user://exploration_smoke_profile.json"
	root.get_node("GameState").selected_creature_id = "moss_badger"
	scene.profile_path = profile_path
	root.add_child(scene)
	await process_frame
	assert(scene.player != null and scene.npc != null and scene.camera.is_current(), "exploration should create player, autonomous animal and camera")
	assert(scene.roster.size() == 4 and scene.player_index == 1, "exploration should share the four-creature roster and current selection")
	assert(scene.player_sprite.texture.resource_path.ends_with("moss_badger.png"), "selected creature should keep the same visual across scenes")
	var audio_settings: Node = root.get_node("AudioSettings")
	assert(audio_settings._current_ambience_path == "res://assets/audio/ambience_mosslight.wav", "Mosslight should select its forest ambience on the independent Ambience bus")
	if DisplayServer.get_name() == "headless":
		assert(scene.grove_ambience == null, "headless checks should not create an ambience playback resource")
	else:
		assert(scene.grove_ambience is AudioStreamPlayer and scene.grove_ambience.bus == "Ambience" and scene.grove_ambience.playing, "Mosslight ambience should play on the Ambience bus")
	var backdrop: Sprite2D = scene.get_node("MosslightGroveBackground")
	assert(backdrop.texture.resource_path.ends_with("mosslight-grove-background.png"), "Mosslight should use its authored 2D backdrop")
	assert(backdrop.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "the backdrop should use nearest-neighbor sampling")
	if DisplayServer.get_name() == "headless":
		assert(scene.grove_music == null, "headless checks should not create an audio playback resource")
	else:
		assert(scene.grove_music.stream is AudioStreamWAV, "Mosslight exploration should load its original music loop")
		assert((scene.grove_music.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD, "the exploration music should loop")
	assert(scene._tile_kind(0, 0) == 100, "the deterministic grove trail should pass through the arena gate")
	var twin = load("res://scenes/exploration.tscn").instantiate()
	assert(scene._tile_kind(19, 7) == twin._tile_kind(19, 7), "world tile generation should be deterministic at fixed coordinates")
	twin.free()
	assert(not scene._near_gate(), "the starting point should be outside the arena gate")
	var starting_position: Vector2 = scene.player.position
	scene._move_player(Vector2.RIGHT, 1.0)
	assert(scene.player.position.x > starting_position.x, "exploration movement should update the animal position")
	scene._move_player(scene.ARENA_GATE - scene.player.position, 1.0)
	assert(scene._near_gate(), "the player should be able to reach the arena gate")
	var npc_start: Vector2 = scene.npc.position
	scene._update_npc(2.5)
	assert(scene.npc.position.distance_to(npc_start) > 0.0, "the grove animal should wander autonomously")
	print("exploration_smoke: PASS (deterministic grove, movement, shared roster, arena gate, autonomous animal)")
	scene.queue_free()
	await process_frame
	assert(audio_settings._current_ambience_path.is_empty(), "leaving Mosslight should stop and clear its forest ambience")
	await create_timer(0.1).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	root.get_node("GameState").selected_creature_id = "ember_fox"
	scene = null
	quit(0)
