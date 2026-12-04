extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://impact_state_smoke_profile.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	root.add_child(arena)
	await process_frame
	for teammate in arena.player_team + arena.rival_team:
		if not bool(teammate.primary):
			teammate.hp = 0.0
	arena.set_process(false)
	arena.set_physics_process(false)
	arena.simulation_tick = 0
	arena.command_log.clear()
	arena.player.position = Vector2(190.0, 270.0)
	arena.rival.position = Vector2(470.0, 270.0)
	arena.rival_hitstun_timer = 0.0
	arena.rival_attack_pending = true
	arena.rival_attack_flash = 0.4
	arena.rival_hp = 100.0
	arena._damage_rival(13.0, 1.0, 0.2, "light")
	assert(arena.hitstop_ticks_remaining == 3, "light impact should freeze combat for its configured three ticks")
	var expected_defended_damage: float = 13.0 * arena._class_defense_multiplier(arena._rival_class_stats_for_active_fighter())
	assert(is_equal_approx(arena.rival_stagger_meter, expected_defended_damage), "resolved hit should add post-defense damage to the stagger meter")
	var paused_rival_stun: float = arena.rival_hitstun_timer
	var paused_rival_attack: float = arena.rival_attack_flash
	var player_position: Vector2 = arena.player.position
	arena._queue_combat_command({"action": "jump"})
	for _tick in 3:
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.RIGHT, "run": true, "guard": false})
	assert(arena.rival_hitstun_timer == paused_rival_stun and arena.rival_attack_flash == paused_rival_attack, "hitstop should freeze combat timers")
	assert(arena.player.position == player_position and arena.player_jump_velocity == 0.0, "movement and queued actions should wait during hitstop")
	assert(arena.hitstop_ticks_remaining == 0 and arena.command_log[0].commands.is_empty(), "frozen ticks should be logged without consuming commands")
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "run": false, "guard": false})
	assert(arena.player_jump_velocity > 0.0, "queued jump should resolve on the first simulation tick after hitstop")
	assert(arena.command_log[3].commands.size() == 1 and arena.command_log[3].commands[0].action == "jump", "replay log should show when the buffered action resolves")
	assert(arena._simulation_state_hash().length() == 64, "impact state should remain part of the deterministic state hash")

	arena.hitstop_ticks_remaining = 0
	arena.player_air_height = 0.0
	arena.player_jump_velocity = 0.0
	arena.rival_stagger_meter = 24.1
	arena.rival_hitstun_timer = 0.0
	arena.rival_knockdown_timer = 0.0
	arena.rival_recovery_invulnerability_timer = 0.0
	arena.rival_attack_pending = true
	arena.rival_attack_flash = 0.4
	var rival_hp_before_knockdown: float = arena.rival_hp
	arena._damage_rival(13.0, 1.1, 0.16, "heavy")
	assert(arena.rival_knockdown_timer > 0.0 and arena.rival_attack_flash == 0.0, "stagger threshold should knock down and cancel the rival attack")
	assert(arena.rival_hp < rival_hp_before_knockdown and arena.hitstop_ticks_remaining == 5, "heavy impact should deal damage and use its configured hitstop")
	var down_hp: float = arena.rival_hp
	arena._damage_rival(50.0, 1.0)
	assert(arena.rival_hp == down_hp, "downed rival should not take additional hits before recovery")
	arena._update_fighter_animation(arena.rival, arena.rival_sprite, 0.0, 1.7)
	assert(arena.rival_animation_state == 13, "downed rival should use the grounded knockdown state")
	for _tick in 60:
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "run": false, "guard": false})
		if arena.rival_knockdown_timer <= 0.0:
			break
	assert(arena.rival_knockdown_timer == 0.0 and arena.rival_recovery_invulnerability_timer > 0.0, "knockdown should transition into timed recovery invulnerability")
	var recovery_hp: float = arena.rival_hp
	arena._damage_rival(10.0, 1.0)
	assert(arena.rival_hp == recovery_hp, "recovery invulnerability should reject incoming damage")
	for _tick in 18:
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "run": false, "guard": false})
	assert(arena.rival_recovery_invulnerability_timer == 0.0, "recovery invulnerability should expire on fixed ticks")
	arena._update_fighter_animation(arena.rival, arena.rival_sprite, 0.0, 1.7)
	assert(arena.rival_animation_state != 13, "recovered rival should leave the knocked-down state")

	arena.hitstop_ticks_remaining = 0
	arena.player_stagger_meter = 23.0
	arena.player_hp = 100.0
	arena.player_knockdown_timer = 0.0
	arena.player_recovery_invulnerability_timer = 0.0
	arena.player_hitstun_timer = 0.0
	arena.player_attack_flash = 0.0
	arena.player_guarding = false
	arena._damage_player(13.0)
	assert(arena.player_knockdown_timer > 0.0, "player should also enter the configured knockdown state")
	var down_player_position: Vector2 = arena.player.position
	arena.player_input_direction = Vector2.RIGHT
	arena._update_player(arena.COMBAT_TICK_DELTA)
	arena._player_attack()
	assert(arena.player.position == down_player_position and arena.player_attack_flash == 0.0, "knockdown should suppress movement and attacks")
	arena.hitstop_ticks_remaining = 0
	var recovery_input_before: float = arena.player_knockdown_timer
	arena._queue_combat_command({"action": "jump"})
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "run": false, "guard": false})
	assert(arena.player_knockdown_timer < recovery_input_before - 0.08 and arena.player_jump_velocity == 0.0, "jump input while down should shorten recovery instead of starting another jump")
	for _press in 10:
		if arena.player_knockdown_timer <= 0.0:
			break
		arena._queue_combat_command({"action": "jump"})
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "run": false, "guard": false})
	assert(arena.player_knockdown_timer == 0.0 and arena.player_recovery_invulnerability_timer > 0.0, "recovery input should transition into timed invulnerability immediately")
	var player_recovery_hp: float = arena.player_hp
	arena._damage_player(10.0)
	assert(arena.player_hp == player_recovery_hp, "player should be protected during input-triggered recovery")
	for _tick in 18:
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "run": false, "guard": false})
	assert(arena.player_recovery_invulnerability_timer == 0.0, "player recovery protection should expire on fixed ticks")

	for kind in ["aerial", "special", "counter", "blocked"]:
		arena.hitstop_ticks_remaining = 0
		arena._apply_hitstop(kind)
		assert(arena.hitstop_ticks_remaining == int(arena.combat_tuning.hitstop_ticks[kind]), "%s hitstop should use its configured tick count" % kind)
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	print("impact_state_smoke: PASS (hitstop, stagger threshold, knockdown, timer freeze, buffered input and recovery invulnerability)")
	quit(0)
