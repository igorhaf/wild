extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var first_run: Dictionary = await _run_scenario("first", false)
	var second_run: Dictionary = await _run_scenario("second", true)
	if first_run.log != second_run.log:
		for entry_index in first_run.log.size():
			if first_run.log[entry_index] != second_run.log[entry_index]:
				push_error("replay mismatch at tick %d: %s != %s" % [entry_index, first_run.log[entry_index].state_hash, second_run.log[entry_index].state_hash])
				break
	assert(first_run.log == second_run.log, "identical fixed-tick input and command streams should produce identical hashes")
	assert(first_run.final_hash == second_run.final_hash, "final combat state should be reproducible")
	assert(first_run.log.size() == 90, "combat log should contain one entry per simulation tick")
	assert(first_run.log[0].commands.size() == 1 and first_run.log[0].commands[0].action == "light", "combat log should preserve the tick and action for replay")
	var jump_was_logged := false
	for entry in first_run.log:
		for command in entry.commands:
			if command.action == "jump" and int(entry.tick) >= 8:
				jump_was_logged = true
	assert(jump_was_logged, "replay log should preserve the buffered jump command after any hitstop")
	assert(str(first_run.final_hash).length() == 64, "simulation state hash should be SHA-256")
	var first_local_duel_run: Dictionary = await _run_local_duel_scenario("local_duel_first")
	var second_local_duel_run: Dictionary = await _run_local_duel_scenario("local_duel_second")
	assert(first_local_duel_run.log == second_local_duel_run.log, "identical P1/P2 local duel inputs should produce identical per-tick replay hashes")
	assert(first_local_duel_run.final_hash == second_local_duel_run.final_hash, "local duel final state should be reproducible")
	var first_local_mixed_run: Dictionary = await _run_local_duel_scenario("local_mixed_first", true)
	var second_local_mixed_run: Dictionary = await _run_local_duel_scenario("local_mixed_second", true)
	assert(first_local_mixed_run.log == second_local_mixed_run.log, "identical P1/P2 plus AI-support inputs should produce identical mixed-team replay hashes")
	assert(first_local_mixed_run.final_hash == second_local_mixed_run.final_hash, "local mixed-team final state should be reproducible")
	for team_size in [3, 4]:
		var first_large_local_run: Dictionary = await _run_local_duel_scenario("local_%dv%d_first" % [team_size, team_size], true, team_size)
		var second_large_local_run: Dictionary = await _run_local_duel_scenario("local_%dv%d_second" % [team_size, team_size], true, team_size)
		assert(first_large_local_run.log == second_large_local_run.log, "identical P1/P2 and AI-support inputs should reproduce local %dv%d tick hashes" % [team_size, team_size])
		assert(first_large_local_run.final_hash == second_large_local_run.final_hash, "local %dv%d final state should be reproducible" % [team_size, team_size])
	var first_ffa_run: Dictionary = await _run_ffa_scenario("ffa_first")
	var second_ffa_run: Dictionary = await _run_ffa_scenario("ffa_second")
	assert(first_ffa_run.log == second_ffa_run.log, "identical eight-participant free-for-all simulations should produce identical hashes")
	assert(first_ffa_run.final_hash == second_ffa_run.final_hash, "free-for-all final state should be reproducible")
	var first_survival_run: Dictionary = await _run_survival_scenario("survival_first")
	var second_survival_run: Dictionary = await _run_survival_scenario("survival_second")
	assert(first_survival_run.log == second_survival_run.log, "identical survival wave simulations should produce identical hashes")
	assert(first_survival_run.final_hash == second_survival_run.final_hash, "survival final state should be reproducible")
	var first_boss_run: Dictionary = await _run_boss_scenario("boss_first")
	var second_boss_run: Dictionary = await _run_boss_scenario("boss_second")
	assert(first_boss_run.log == second_boss_run.log, "identical boss challenge simulations should produce identical hashes")
	assert(first_boss_run.final_hash == second_boss_run.final_hash, "boss challenge final state should be reproducible")
	var first_training_run: Dictionary = await _run_training_scenario("training_first")
	var second_training_run: Dictionary = await _run_training_scenario("training_second")
	assert(first_training_run.log == second_training_run.log, "identical free training damage and dummy recovery should produce identical hashes")
	assert(first_training_run.final_hash == second_training_run.final_hash, "free training final state should be reproducible")
	var first_coop_boss_run: Dictionary = await _run_coop_boss_scenario("coop_boss_first")
	var second_coop_boss_run: Dictionary = await _run_coop_boss_scenario("coop_boss_second")
	if first_coop_boss_run.log != second_coop_boss_run.log:
		for entry_index in first_coop_boss_run.log.size():
			if first_coop_boss_run.log[entry_index] != second_coop_boss_run.log[entry_index]:
				push_error("co-op boss replay mismatch at tick %d: %s != %s" % [entry_index, first_coop_boss_run.log[entry_index].state_hash, second_coop_boss_run.log[entry_index].state_hash])
				break
	assert(first_coop_boss_run.log == second_coop_boss_run.log, "identical cooperative boss simulations should produce identical hashes")
	assert(first_coop_boss_run.final_hash == second_coop_boss_run.final_hash, "cooperative boss final state should be reproducible")
	print("combat_determinism_smoke: PASS (fixed 60 Hz, 90-tick 1v1-team, local P1/P2 and mixed 2v2–4v4, FFA, survival, boss, training and co-op boss replays, per-tick SHA-256)")
	quit(0)


func _run_scenario(suffix: String, render_at_144_hz: bool) -> Dictionary:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://combat_determinism_%s.json" % suffix
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	arena.simulation_tick = 0
	arena.command_log.clear()
	arena.combat_commands.clear()
	arena.player.position = Vector2(300.0, 270.0)
	arena.rival.position = Vector2(365.0, 270.0)
	for teammate in arena.player_team + arena.rival_team:
		if not bool(teammate.primary):
			teammate.hp = 100.0
			teammate.attack_cooldown = 0.6
			teammate.attack_windup = 0.0
			teammate.hitstun = 0.0
			teammate.node.position = Vector2(145.0, 304.0) if str(teammate.team) == "blue" else Vector2(520.0, 235.0)
	arena.player_facing = 1.0
	for tick in 90:
		if tick == 0 or tick == 18 or tick == 35:
			var attack_key := InputEventKey.new()
			attack_key.keycode = KEY_SPACE
			attack_key.physical_keycode = KEY_SPACE
			attack_key.pressed = true
			arena._unhandled_input(attack_key)
		elif tick == 66:
			var dash_key := InputEventKey.new()
			dash_key.keycode = KEY_SHIFT
			dash_key.physical_keycode = KEY_SHIFT
			dash_key.pressed = true
			arena._unhandled_input(dash_key)
		elif tick == 80:
			var special_key := InputEventKey.new()
			special_key.keycode = KEY_E
			special_key.physical_keycode = KEY_E
			special_key.pressed = true
			arena._unhandled_input(special_key)
		elif tick == 8:
			var jump_key := InputEventKey.new()
			jump_key.keycode = KEY_C
			jump_key.physical_keycode = KEY_C
			jump_key.pressed = true
			arena._unhandled_input(jump_key)
		var movement := Vector2.RIGHT if (tick >= 10 and tick < 16) or (tick >= 70 and tick < 75) else Vector2.ZERO
		var running := tick >= 10 and tick < 16
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": movement, "run": running, "guard": false})
		var render_steps: int = (3 if tick % 5 == 2 or tick % 5 == 4 else 2) if render_at_144_hz else 1
		var render_delta: float = (1.0 / 144.0) if render_at_144_hz else arena.COMBAT_TICK_DELTA
		for _render_step in render_steps:
			arena._process(render_delta)
	var result := {"log": arena.command_log.duplicate(true), "final_hash": arena._simulation_state_hash()}
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	return result


func _run_local_duel_scenario(suffix: String, mixed_teams: bool = false, team_size: int = 2) -> Dictionary:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://combat_determinism_%s.json" % suffix
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	arena._toggle_local_duel_mode()
	if mixed_teams:
		for _slot in range(team_size - 1):
			arena._toggle_local_duel_mode()
	arena.simulation_tick = 0
	arena.command_log.clear()
	arena.combat_commands.clear()
	arena.rival_combat_commands.clear()
	arena.player.position = Vector2(280.0, 270.0)
	arena.rival.position = Vector2(370.0, 270.0)
	arena.rival_facing = -1.0
	if mixed_teams:
		for slot in range(1, team_size):
			var blue_support: Dictionary = arena.player_team[slot]
			var red_support: Dictionary = arena.rival_team[slot]
			blue_support.node.position = Vector2(345.0 - slot * 15.0, 245.0 + slot * 8.0)
			red_support.node.position = Vector2(305.0 + slot * 15.0, 295.0 - slot * 8.0)
			blue_support.attack_cooldown = 0.0
			red_support.attack_cooldown = 0.0
	for tick in 90:
		if tick == 4 or tick == 48:
			var light_key := InputEventKey.new()
			light_key.keycode = KEY_J
			light_key.physical_keycode = KEY_J
			light_key.pressed = true
			arena._unhandled_input(light_key)
		elif tick == 22:
			var special_key := InputEventKey.new()
			special_key.keycode = KEY_L
			special_key.physical_keycode = KEY_L
			special_key.pressed = true
			arena._unhandled_input(special_key)
		var rival_move := Vector2.LEFT if tick >= 65 and tick < 72 else Vector2.ZERO
		var rival_guard := tick >= 30 and tick < 38
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.ZERO, "run":false, "guard":false, "rival_move":rival_move, "rival_guard":rival_guard})
		var render_steps: int = 3 if tick % 5 == 2 or tick % 5 == 4 else 2
		for _render_step in render_steps:
			arena._process(1.0 / 144.0)
	var result := {"log":arena.command_log.duplicate(true), "final_hash":arena._simulation_state_hash()}
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	return result


func _run_ffa_scenario(suffix: String) -> Dictionary:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://combat_determinism_%s_profile.json" % suffix
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	arena._set_free_for_all()
	arena.simulation_tick = 0
	arena.command_log.clear()
	arena.player.position = Vector2(225.0, 270.0)
	arena.rival.position = Vector2(415.0, 270.0)
	for index in range(1, arena.rival_team.size()):
		var actor: Dictionary = arena.rival_team[index]
		actor.node.position = actor.spawn_position
	for tick in 90:
		var movement := Vector2.RIGHT if tick >= 12 and tick < 28 else Vector2.ZERO
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": movement, "run": tick >= 12 and tick < 28, "guard": false})
		var render_steps: int = 3 if tick % 5 == 2 or tick % 5 == 4 else 2
		for _render_step in render_steps:
			arena._process(1.0 / 144.0)
	var result := {"log":arena.command_log.duplicate(true), "final_hash":arena._simulation_state_hash()}
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	return result


func _run_survival_scenario(suffix: String) -> Dictionary:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://combat_determinism_%s_profile.json" % suffix
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	arena._set_survival_mode()
	arena.simulation_tick = 0
	arena.command_log.clear()
	arena.player.position = Vector2(225.0, 270.0)
	arena.rival.position = Vector2(415.0, 270.0)
	for index in range(1, arena.rival_team.size()):
		var actor: Dictionary = arena.rival_team[index]
		actor.node.position = actor.spawn_position
	for tick in 90:
		var movement := Vector2.RIGHT if tick >= 12 and tick < 28 else Vector2.ZERO
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": movement, "run": tick >= 12 and tick < 28, "guard": false})
		var render_steps: int = 3 if tick % 5 == 2 or tick % 5 == 4 else 2
		for _render_step in render_steps:
			arena._process(1.0 / 144.0)
	var result := {"log":arena.command_log.duplicate(true), "final_hash":arena._simulation_state_hash()}
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	return result


func _run_boss_scenario(suffix: String) -> Dictionary:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://combat_determinism_%s_profile.json" % suffix
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	arena._set_boss_challenge_mode()
	arena.simulation_tick = 0
	arena.command_log.clear()
	arena.player.position = Vector2(265.0, 270.0)
	arena.rival.position = Vector2(450.0, 290.0)
	for tick in 90:
		var movement := Vector2.RIGHT if tick >= 12 and tick < 28 else Vector2.ZERO
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": movement, "run": tick >= 12 and tick < 28, "guard": tick >= 52 and tick < 66})
		var render_steps: int = 3 if tick % 5 == 2 or tick % 5 == 4 else 2
		for _render_step in render_steps:
			arena._process(1.0 / 144.0)
	var result := {"log":arena.command_log.duplicate(true), "final_hash":arena._simulation_state_hash()}
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	return result


func _run_training_scenario(suffix: String) -> Dictionary:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://combat_determinism_%s_profile.json" % suffix
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	arena._set_free_training_mode()
	arena.simulation_tick = 0
	arena.command_log.clear()
	arena.player.position = Vector2(225.0, 270.0)
	arena.rival.position = Vector2(385.0, 270.0)
	for tick in 90:
		if tick == 10 or tick == 11:
			arena._damage_rival(50.0, 0.0)
		var movement := Vector2.RIGHT if tick >= 25 and tick < 38 else Vector2.ZERO
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": movement, "run": false, "guard": false})
		var render_steps: int = 3 if tick % 5 == 2 or tick % 5 == 4 else 2
		for _render_step in render_steps:
			arena._process(1.0 / 144.0)
	var result := {"log":arena.command_log.duplicate(true), "final_hash":arena._simulation_state_hash()}
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.boss_audio_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	return result


func _run_coop_boss_scenario(suffix: String) -> Dictionary:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://combat_determinism_%s_profile.json" % suffix
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	arena.set_process(false)
	arena.set_physics_process(false)
	root.add_child(arena)
	arena.set_process(false)
	arena.set_physics_process(false)
	await process_frame
	arena._set_boss_challenge_mode(true)
	arena.simulation_tick = 0
	arena.command_log.clear()
	arena.player.position = Vector2(180.0, 270.0)
	arena.player_team[1].node.position = Vector2(355.0, 300.0)
	arena.player_team[1].attack_cooldown = 0.6
	arena.player_team[1].attack_windup = 0.0
	arena.rival.position = Vector2(470.0, 285.0)
	arena.boss_attack_cooldown = 0.3
	for tick in 90:
		var movement := Vector2.RIGHT if tick >= 20 and tick < 32 else Vector2.ZERO
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": movement, "run": false, "guard": tick >= 55 and tick < 68})
	var result := {"log":arena.command_log.duplicate(true), "final_hash":arena._simulation_state_hash()}
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.boss_audio_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	return result
