extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var audio_settings: Node = root.get_node("AudioSettings")
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	current_scene = arena
	await process_frame
	assert(audio_settings._current_music_path.ends_with("music_arena_verdant_ring.wav"), "arena should select its original arena theme")
	var switch_key := InputEventKey.new()
	switch_key.keycode = KEY_T
	switch_key.physical_keycode = KEY_T
	switch_key.pressed = true
	arena._unhandled_input(switch_key)
	await process_frame
	await process_frame
	var grove = current_scene
	assert(grove != null and grove.name == "MosslightGrove", "T should switch the arena to exploration")
	assert(audio_settings._current_music_path.ends_with("mosslight_theme.wav"), "exploration should select its grove theme")
	var select_key := InputEventKey.new()
	select_key.keycode = KEY_Q
	select_key.physical_keycode = KEY_Q
	select_key.pressed = true
	grove._unhandled_input(select_key)
	assert(root.get_node("GameState").selected_creature_id == "moss_badger", "creature selection should survive exploration input")
	var race_key := InputEventKey.new()
	race_key.keycode = KEY_M
	race_key.physical_keycode = KEY_M
	race_key.pressed = true
	grove._unhandled_input(race_key)
	await process_frame
	await process_frame
	var race = current_scene
	assert(race != null and race.name == "SeedSprint", "M should enter the terrestrial race minigame")
	assert(audio_settings._current_music_path.ends_with("music_wildgames_carnival.wav"), "ground race should select the minigame theme")
	var escape_key := InputEventKey.new()
	escape_key.keycode = KEY_ESCAPE
	escape_key.physical_keycode = KEY_ESCAPE
	escape_key.pressed = true
	race._unhandled_key_input(escape_key)
	await process_frame
	await process_frame
	grove = current_scene
	assert(grove != null and grove.name == "MosslightGrove", "Escape should return from the minigame to exploration")
	var hunt_key := InputEventKey.new()
	hunt_key.keycode = KEY_N
	hunt_key.physical_keycode = KEY_N
	hunt_key.pressed = true
	grove._unhandled_input(hunt_key)
	await process_frame
	await process_frame
	var hunt = current_scene
	assert(hunt != null and hunt.name == "SeedTreasureHunt", "N should enter the treasure hunt minigame")
	assert(audio_settings._current_music_path.ends_with("music_hollow_community.wav"), "treasure hunt should select its hollow theme")
	hunt._unhandled_key_input(escape_key)
	await process_frame
	await process_frame
	grove = current_scene
	assert(grove != null and grove.name == "MosslightGrove", "Escape should return from treasure hunt to exploration")
	var precision_key := InputEventKey.new()
	precision_key.keycode = KEY_P
	precision_key.physical_keycode = KEY_P
	precision_key.pressed = true
	grove._unhandled_input(precision_key)
	await process_frame
	await process_frame
	var precision = current_scene
	assert(precision != null and precision.name == "SeedPrecisionTrial", "P should enter the seed precision minigame")
	assert(audio_settings._current_music_path.ends_with("music_seedmoon_festival.wav"), "precision trial should select its bright event theme")
	precision._unhandled_input(escape_key)
	await process_frame
	await process_frame
	grove = current_scene
	assert(grove != null and grove.name == "MosslightGrove", "Escape should return from precision trial to exploration")
	var aquatic_key := InputEventKey.new()
	aquatic_key.keycode = KEY_U
	aquatic_key.physical_keycode = KEY_U
	aquatic_key.pressed = true
	grove._unhandled_input(aquatic_key)
	await process_frame
	await process_frame
	var aquatic = current_scene
	assert(aquatic != null and aquatic.name == "BluecurrentRace", "U should enter the aquatic race minigame")
	assert(audio_settings._current_music_path.ends_with("music_reedwater_delta.wav"), "aquatic race should select its water biome theme")
	assert(audio_settings._current_ambience_path.ends_with("ambience_water.wav"), "aquatic race should select its water ambience loop")
	aquatic._unhandled_key_input(escape_key)
	await process_frame
	await process_frame
	grove = current_scene
	assert(grove != null and grove.name == "MosslightGrove", "Escape should return from aquatic race to exploration")
	assert(audio_settings._current_ambience_path.ends_with("ambience_mosslight.wav"), "exploration should restore the Mosslight ambience loop after the aquatic race")
	var aerial_key := InputEventKey.new()
	aerial_key.keycode = KEY_F
	aerial_key.physical_keycode = KEY_F
	aerial_key.pressed = true
	grove._unhandled_input(aerial_key)
	await process_frame
	await process_frame
	var aerial = current_scene
	assert(aerial != null and aerial.name == "SkywingCircuit", "F should enter the aerial circuit minigame")
	assert(audio_settings._current_music_path.ends_with("music_skycanopy_windways.wav"), "aerial circuit should select its sky biome theme")
	assert(audio_settings._current_ambience_path.ends_with("ambience_wind.wav"), "aerial circuit should select its wind ambience loop")
	aerial._unhandled_key_input(escape_key)
	await process_frame
	await process_frame
	grove = current_scene
	assert(grove != null and grove.name == "MosslightGrove", "Escape should return from aerial circuit to exploration")
	var obstacle_key := InputEventKey.new()
	obstacle_key.keycode = KEY_O
	obstacle_key.physical_keycode = KEY_O
	obstacle_key.pressed = true
	grove._unhandled_input(obstacle_key)
	await process_frame
	await process_frame
	var obstacle = current_scene
	assert(obstacle != null and obstacle.name == "RookrootObstacleCourse", "O should enter the obstacle course minigame")
	assert(audio_settings._current_music_path.ends_with("music_sunmeadow_canopy.wav"), "obstacle course should select its meadow theme")
	obstacle._unhandled_key_input(escape_key)
	await process_frame
	await process_frame
	grove = current_scene
	assert(grove != null and grove.name == "MosslightGrove", "Escape should return from obstacle course to exploration")
	var flag_key := InputEventKey.new()
	flag_key.keycode = KEY_C
	flag_key.physical_keycode = KEY_C
	flag_key.pressed = true
	grove._unhandled_input(flag_key)
	await process_frame
	await process_frame
	var flags = current_scene
	assert(flags != null and flags.name == "WildseedFlagCapture", "C should enter the flag capture minigame")
	assert(audio_settings._current_music_path.ends_with("music_wildgames_carnival.wav"), "flag match should select the minigame theme")
	flags._unhandled_key_input(escape_key)
	await process_frame
	await process_frame
	grove = current_scene
	assert(grove != null and grove.name == "MosslightGrove", "Escape should return from flag capture to exploration")
	var survival_key := InputEventKey.new()
	survival_key.keycode = KEY_V
	survival_key.physical_keycode = KEY_V
	survival_key.pressed = true
	grove._unhandled_input(survival_key)
	await process_frame
	await process_frame
	var survival = current_scene
	assert(survival != null and survival.name == "MosslightSurvivalWaves" and survival.arena.survival_mode, "V should enter dedicated survival minigame using the real arena")
	assert(audio_settings._current_music_path.ends_with("music_wildgames_carnival.wav"), "survival waves should select the minigame theme")
	assert(not survival.started, "survival scene should show its tutorial before combat starts")
	survival._input(escape_key)
	await process_frame
	await process_frame
	grove = current_scene
	assert(grove != null and grove.name == "MosslightGrove", "Escape should return from survival waves to exploration")
	var football_key := InputEventKey.new()
	football_key.keycode = KEY_Y
	football_key.physical_keycode = KEY_Y
	football_key.pressed = true
	grove._unhandled_input(football_key)
	await process_frame
	await process_frame
	var football = current_scene
	assert(football != null and football.name == "WildseedCreatureFootball", "Y should enter animal football")
	assert(audio_settings._current_music_path.ends_with("music_wildgames_carnival.wav"), "creature football should select the minigame theme")
	football._unhandled_key_input(escape_key)
	await process_frame
	await process_frame
	grove = current_scene
	assert(grove != null and grove.name == "MosslightGrove", "Escape should return from creature football to exploration")
	var ring_key := InputEventKey.new()
	ring_key.keycode = KEY_K
	ring_key.physical_keycode = KEY_K
	ring_key.pressed = true
	grove._unhandled_input(ring_key)
	await process_frame
	await process_frame
	var ring = current_scene
	assert(ring != null and ring.name == "WildseedRingOutArena" and ring.tutorial_panel.visible, "K should enter the ring-out minigame tutorial")
	assert(audio_settings._current_music_path.ends_with("music_arena_crystal_trial.wav"), "ring-out should select the crystal arena theme")
	ring._unhandled_key_input(escape_key)
	await process_frame
	await process_frame
	grove = current_scene
	assert(grove != null and grove.name == "MosslightGrove", "Escape should return from ring-out to exploration")
	var expedition_key := InputEventKey.new()
	expedition_key.keycode = KEY_J
	expedition_key.physical_keycode = KEY_J
	expedition_key.pressed = true
	grove._unhandled_input(expedition_key)
	await process_frame
	await process_frame
	var expedition = current_scene
	assert(expedition != null and expedition.name == "WildseedCooperativeExpedition" and expedition.tutorial_panel.visible, "J should enter the timed cooperative expedition tutorial")
	assert(audio_settings._current_music_path.ends_with("music_cooperative_expedition.wav"), "cooperative expedition should select its cooperative theme")
	expedition._unhandled_key_input(escape_key)
	await process_frame
	await process_frame
	grove = current_scene
	assert(grove != null and grove.name == "MosslightGrove", "Escape should return from the cooperative expedition")
	var memory_key := InputEventKey.new()
	memory_key.keycode = KEY_L
	memory_key.physical_keycode = KEY_L
	memory_key.pressed = true
	grove._unhandled_input(memory_key)
	await process_frame
	await process_frame
	var memory = current_scene
	assert(memory != null and memory.name == "ElementalMemory", "L should enter the elemental memory minigame")
	assert(audio_settings._current_music_path.ends_with("music_seedmoon_festival.wav"), "elemental memory should select its bright event theme")
	memory._unhandled_key_input(escape_key)
	await process_frame
	await process_frame
	grove = current_scene
	assert(grove != null and grove.name == "MosslightGrove", "Escape should return from elemental memory to exploration")
	grove.player.position = grove.ARENA_GATE
	assert(grove._try_enter_arena(), "the nearby arena portal should change scenes")
	await process_frame
	await process_frame
	arena = current_scene
	assert(arena != null and arena.player_species_index == 1, "arena should restore the creature selected in exploration")
	print("scene_flow_smoke: PASS (arena, exploration, twelve minigames, shared selection and arena portal)")
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	audio_settings.stop_music_track()
	await process_frame
	await create_timer(0.25).timeout
	quit(0)
