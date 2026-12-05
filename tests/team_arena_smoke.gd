extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for requested_team_size in range(1, 5):
		var probe = load("res://scenes/arena.tscn").instantiate()
		var probe_profile := "user://team_size_%d_smoke_profile.json" % requested_team_size
		DirAccess.remove_absolute(ProjectSettings.globalize_path(probe_profile))
		probe.arena_team_size = requested_team_size
		probe.profile_path = probe_profile
		root.add_child(probe)
		await process_frame
		probe.set_process(false)
		probe.set_physics_process(false)
		assert(probe.player_team.size() == requested_team_size and probe.rival_team.size() == requested_team_size, "team setup should honor the requested size from 1v1 through 4v4")
		assert(probe._team_max_health(probe.player_team) == requested_team_size * 100.0, "team health capacity should scale with team size")
		probe._reset_match()
		assert(probe._team_total_health(probe.rival_team) == requested_team_size * 100.0, "team reset should restore all members for each supported size")
		probe.ambience_player.stop()
		probe.impact_player.stop()
		probe.queue_free()
		await process_frame
		await create_timer(0.25).timeout
		DirAccess.remove_absolute(ProjectSettings.globalize_path(probe_profile))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(probe_profile + ".tmp"))

	var arena = load("res://scenes/arena.tscn").instantiate()
	arena.player_species_index = 2
	assert(arena.player_team.is_empty() and arena.player_species_index == 2, "species selection should retain its fallback value before primary team creation")
	arena.player_species_index = 0
	var profile_path := "user://team_arena_smoke_profile.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	assert(arena.player_team.size() == 2 and arena.rival_team.size() == 2, "the arena should initialize two independent combatants per team")
	assert(arena.player_team[0].primary and not arena.player_team[1].primary, "each team should retain one primary fighter and one autonomous teammate")
	assert(arena.player_species_index == int(arena.player_team[0].fighter_index), "species index reads should alias the primary combatant record")
	var species_state_hash: String = arena._simulation_state_hash()
	var original_species_index: int = arena.player_species_index
	arena.player_species_index = (original_species_index + 1) % arena.arena_roster.size()
	assert(int(arena.player_team[0].fighter_index) == arena.player_species_index, "species index writes should update the primary combatant record")
	assert(arena._simulation_state_hash() != species_state_hash, "primary species selection should affect deterministic simulation state")
	arena.player_team[0].fighter_index = original_species_index
	assert(arena.player_species_index == original_species_index, "primary combatant species writes should be reflected by the compatibility property")
	assert(not arena.player_has_engaged and not arena.player_team[0].engaged, "primary engagement should start false in the combatant record")
	var engagement_state_hash: String = arena._simulation_state_hash()
	arena.player_has_engaged = true
	assert(arena.player_team[0].engaged and arena.player_has_engaged, "engagement property writes should update the primary combatant record")
	assert(arena._simulation_state_hash() != engagement_state_hash, "primary engagement should affect deterministic simulation state")
	arena.player_team[0].engaged = false
	assert(not arena.player_has_engaged, "primary engagement record writes should be reflected by the compatibility property")
	assert(not arena.guard_input_held and not arena.player_team[0].guard_input_held, "guard input latch should start false in the primary combatant record")
	var guard_latch_hash: String = arena._simulation_state_hash()
	arena.guard_input_held = true
	assert(arena.player_team[0].guard_input_held, "guard input latch property writes should update the primary combatant record")
	assert(arena._simulation_state_hash() != guard_latch_hash, "guard input latch should affect deterministic simulation state")
	arena.player_team[0].guard_input_held = false
	assert(not arena.guard_input_held, "primary guard input latch writes should be reflected by the compatibility property")
	assert(arena._team_total_health(arena.player_team) == 200.0 and arena._team_total_health(arena.rival_team) == 200.0, "team health should aggregate four independent health pools")
	assert(arena._combatant_hp(arena.player_team[0]) == arena.player_hp and arena._combatant_hp(arena.rival_team[0]) == arena.rival_hp, "primary combatant records should be the health source for team totals")
	arena.player_hp = 73.0
	arena.rival_hp = 61.0
	assert(arena.player_team[0].hp == 73.0 and arena.rival_team[0].hp == 61.0, "legacy health writes should update primary combatant records")
	arena.player_team[0].hp = 68.0
	arena.rival_team[0].hp = 57.0
	assert(arena.player_hp == 68.0 and arena.rival_hp == 57.0, "legacy health reads should reflect primary combatant records")
	arena.player_energy = 73.0
	arena.rival_energy = 61.0
	assert(arena.player_team[0].energy == 73.0 and arena.rival_team[0].energy == 61.0, "legacy energy writes should update primary combatant records")
	arena.player_team[0].energy = 68.0
	arena.rival_team[0].energy = 57.0
	assert(arena.player_energy == 68.0 and arena.rival_energy == 57.0, "legacy energy reads should reflect primary combatant records")
	arena.player_attack_cd = 1.2
	arena.rival_attack_cd = 0.8
	assert(arena.player_team[0].attack_cooldown == 1.2 and arena.rival_team[0].attack_cooldown == 0.8, "legacy attack cooldown writes should update primary combatant records")
	var cooldown_state_hash: String = arena._simulation_state_hash()
	arena.player_team[0].attack_cooldown = 0.7
	arena.rival_team[0].attack_cooldown = 0.4
	assert(arena.player_attack_cd == 0.7 and arena.rival_attack_cd == 0.4, "legacy attack cooldown reads should reflect primary combatant records")
	assert(arena._simulation_state_hash() != cooldown_state_hash, "primary attack cooldown records should affect deterministic simulation state")
	arena.player_attack_elapsed = 0.12
	arena.player_attack_duration = 0.6
	arena.player_attack_windup = 0.2
	arena.player_attack_impact = 0.08
	arena.rival_attack_elapsed = 0.18
	arena.rival_attack_duration = 0.7
	assert(arena.player_team[0].attack_elapsed == 0.12 and arena.player_team[0].attack_duration == 0.6 and arena.player_team[0].attack_startup == 0.2 and arena.player_team[0].attack_active == 0.08, "blue attack timing writes should update the primary combatant record")
	assert(arena.rival_team[0].attack_elapsed == 0.18 and arena.rival_team[0].attack_duration == 0.7, "red attack timing writes should update the primary combatant record")
	var attack_timing_hash: String = arena._simulation_state_hash()
	arena.player_team[0].attack_elapsed = 0.15
	arena.player_team[0].attack_duration = 0.65
	arena.player_team[0].attack_startup = 0.22
	arena.player_team[0].attack_active = 0.09
	arena.rival_team[0].attack_elapsed = 0.2
	arena.rival_team[0].attack_duration = 0.75
	assert(arena.player_attack_elapsed == 0.15 and arena.player_attack_duration == 0.65 and arena.player_attack_windup == 0.22 and arena.player_attack_impact == 0.09, "blue attack timing reads should reflect the primary combatant record")
	assert(arena.rival_attack_elapsed == 0.2 and arena.rival_attack_duration == 0.75, "red attack timing reads should reflect the primary combatant record")
	assert(arena._simulation_state_hash() != attack_timing_hash, "primary attack timing records should affect deterministic simulation state")
	arena.player_attack_pending = true
	arena.player_attack_resolved = true
	arena.player_attack_connected = true
	arena.player_attack_heavy = true
	arena.player_attack_vertical_direction = -1
	arena.player_attack_damage_scale = 0.82
	arena.player_combo_step = 1
	arena.rival_attack_pending = true
	arena.rival_attack_resolved = true
	arena.rival_attack_connected = true
	arena.rival_attack_damage_scale = 0.91
	arena.rival_combo_step = 1
	assert(arena.player_team[0].attack_pending and arena.player_team[0].attack_resolved and arena.player_team[0].attack_connected and arena.player_team[0].attack_heavy and arena.player_team[0].attack_vertical_direction == -1 and arena.player_team[0].attack_damage_scale == 0.82 and arena.player_team[0].attack_combo_step == 1, "blue attack flags and combo writes should update the primary combatant record")
	assert(arena.rival_team[0].attack_pending and arena.rival_team[0].attack_resolved and arena.rival_team[0].attack_connected and arena.rival_team[0].attack_damage_scale == 0.91 and arena.rival_team[0].attack_combo_step == 1, "red attack flags and combo writes should update the primary combatant record")
	var attack_flags_hash: String = arena._simulation_state_hash()
	arena.player_team[0].attack_pending = false
	arena.player_team[0].attack_resolved = false
	arena.player_team[0].attack_connected = false
	arena.player_team[0].attack_heavy = false
	arena.player_team[0].attack_vertical_direction = 1
	arena.player_team[0].attack_damage_scale = 1.1
	arena.player_team[0].attack_combo_step = 2
	arena.rival_team[0].attack_pending = false
	arena.rival_team[0].attack_resolved = false
	arena.rival_team[0].attack_connected = false
	arena.rival_team[0].attack_damage_scale = 1.05
	arena.rival_team[0].attack_combo_step = 2
	assert(not arena.player_attack_pending and not arena.player_attack_resolved and not arena.player_attack_connected and not arena.player_attack_heavy and arena.player_attack_vertical_direction == 1 and arena.player_attack_damage_scale == 1.1 and arena.player_combo_step == 2, "blue attack flag and combo reads should reflect the primary combatant record")
	assert(not arena.rival_attack_pending and not arena.rival_attack_resolved and not arena.rival_attack_connected and arena.rival_attack_damage_scale == 1.05 and arena.rival_combo_step == 2, "red attack flag and combo reads should reflect the primary combatant record")
	assert(arena._simulation_state_hash() != attack_flags_hash, "primary attack flags and combo records should affect deterministic simulation state")
	arena.player_guarding = true
	arena.player_hitstun_timer = 0.25
	arena.rival_hitstun_timer = 0.3
	arena.player_stagger_meter = 8.0
	arena.rival_stagger_meter = 9.0
	arena.player_knockdown_timer = 0.4
	arena.rival_knockdown_timer = 0.5
	arena.player_recovery_invulnerability_timer = 0.6
	arena.rival_recovery_invulnerability_timer = 0.7
	arena.player_status_timers = {"root": 1.25, "burn": 0.75}
	arena.rival_status_timers = {"slow": 1.5, "armor": 2.0}
	assert(arena.player_team[0].guarding and arena.player_team[0].hitstun == 0.25 and arena.player_team[0].stagger_meter == 8.0 and arena.player_team[0].knockdown == 0.4 and arena.player_team[0].recovery_invulnerability == 0.6 and arena.player_team[0].status_timers.root == 1.25, "blue defense, impact and status writes should update the primary combatant record")
	assert(arena.rival_team[0].hitstun == 0.3 and arena.rival_team[0].stagger_meter == 9.0 and arena.rival_team[0].knockdown == 0.5 and arena.rival_team[0].recovery_invulnerability == 0.7 and arena.rival_team[0].status_timers.slow == 1.5, "red impact and status writes should update the primary combatant record")
	var defense_state_hash: String = arena._simulation_state_hash()
	arena.player_team[0].guarding = false
	arena.player_team[0].hitstun = 0.15
	arena.player_team[0].stagger_meter = 3.0
	arena.player_team[0].knockdown = 0.2
	arena.player_team[0].recovery_invulnerability = 0.1
	arena.player_team[0].status_timers = {"root": 0.5}
	arena.rival_team[0].hitstun = 0.18
	arena.rival_team[0].stagger_meter = 4.0
	arena.rival_team[0].knockdown = 0.25
	arena.rival_team[0].recovery_invulnerability = 0.12
	arena.rival_team[0].status_timers = {"slow": 0.6}
	assert(not arena.player_guarding and arena.player_hitstun_timer == 0.15 and arena.player_stagger_meter == 3.0 and arena.player_knockdown_timer == 0.2 and arena.player_recovery_invulnerability_timer == 0.1 and arena.player_status_timers.root == 0.5, "blue defense, impact and status reads should reflect the primary combatant record")
	assert(arena.rival_hitstun_timer == 0.18 and arena.rival_stagger_meter == 4.0 and arena.rival_knockdown_timer == 0.25 and arena.rival_recovery_invulnerability_timer == 0.12 and arena.rival_status_timers.slow == 0.6, "red impact and status reads should reflect the primary combatant record")
	assert(arena._simulation_state_hash() != defense_state_hash, "primary defense and status records should affect deterministic simulation state")
	arena.special_cd = 3.5
	arena.player_special_elapsed = 0.15
	arena.player_special_duration = 0.8
	arena.player_special_windup = 0.24
	arena.player_special_impact = 0.09
	arena.player_special_pending = true
	arena.special_flash = 0.65
	arena.rival_special_cd = 2.5
	arena.rival_special_elapsed = 0.16
	arena.rival_special_duration = 0.76
	arena.rival_special_pending = true
	assert(arena.player_team[0].special_cooldown == 3.5 and arena.player_team[0].special_elapsed == 0.15 and arena.player_team[0].special_duration == 0.8 and arena.player_team[0].special_startup == 0.24 and arena.player_team[0].special_active == 0.09 and arena.player_team[0].special_pending and arena.player_team[0].special_flash == 0.65, "blue special phase writes should update the primary combatant record")
	assert(arena.rival_team[0].special_cooldown == 2.5 and arena.rival_team[0].special_elapsed == 0.16 and arena.rival_team[0].special_duration == 0.76 and arena.rival_team[0].special_pending, "red special phase writes should update the primary combatant record")
	var special_state_hash: String = arena._simulation_state_hash()
	arena.player_team[0].special_cooldown = 1.5
	arena.player_team[0].special_elapsed = 0.2
	arena.player_team[0].special_duration = 0.9
	arena.player_team[0].special_startup = 0.25
	arena.player_team[0].special_active = 0.1
	arena.player_team[0].special_pending = false
	arena.player_team[0].special_flash = 0.7
	arena.rival_team[0].special_cooldown = 1.25
	arena.rival_team[0].special_elapsed = 0.22
	arena.rival_team[0].special_duration = 0.85
	arena.rival_team[0].special_pending = false
	assert(arena.special_cd == 1.5 and arena.player_special_elapsed == 0.2 and arena.player_special_duration == 0.9 and arena.player_special_windup == 0.25 and arena.player_special_impact == 0.1 and not arena.player_special_pending and arena.special_flash == 0.7, "blue special phase reads should reflect the primary combatant record")
	assert(arena.rival_special_cd == 1.25 and arena.rival_special_elapsed == 0.22 and arena.rival_special_duration == 0.85 and not arena.rival_special_pending, "red special phase reads should reflect the primary combatant record")
	assert(arena._simulation_state_hash() != special_state_hash, "primary special records should affect deterministic simulation state")
	arena.dash_cd = 0.9
	arena.dash_invulnerability_timer = 0.2
	arena.player_dash_animation_timer = 0.14
	arena.player_dash_animation_elapsed = 0.04
	arena.player_dash_direction = Vector2(0.8, -0.6)
	arena.player_dash_move_pending = true
	arena.player_projectile_cd = 1.6
	arena.rival_projectile_cd = 1.9
	assert(arena.player_team[0].dash_cooldown == 0.9 and arena.player_team[0].dash_invulnerability == 0.2 and arena.player_team[0].dash_animation_remaining == 0.14 and arena.player_team[0].dash_elapsed == 0.04 and arena.player_team[0].dash_direction == Vector2(0.8, -0.6) and arena.player_team[0].dash_move_pending and arena.player_team[0].projectile_cooldown == 1.6, "blue dash and projectile cooldown writes should update the primary combatant record")
	assert(arena.rival_team[0].projectile_cooldown == 1.9, "red projectile cooldown writes should update the primary combatant record")
	var movement_state_hash: String = arena._simulation_state_hash()
	arena.player_team[0].dash_cooldown = 0.7
	arena.player_team[0].dash_invulnerability = 0.12
	arena.player_team[0].dash_animation_remaining = 0.1
	arena.player_team[0].dash_elapsed = 0.08
	arena.player_team[0].dash_direction = Vector2(-1.0, 0.0)
	arena.player_team[0].dash_move_pending = false
	arena.player_team[0].projectile_cooldown = 1.2
	arena.rival_team[0].projectile_cooldown = 1.3
	assert(arena.dash_cd == 0.7 and arena.dash_invulnerability_timer == 0.12 and arena.player_dash_animation_timer == 0.1 and arena.player_dash_animation_elapsed == 0.08 and arena.player_dash_direction == Vector2(-1.0, 0.0) and not arena.player_dash_move_pending and arena.player_projectile_cd == 1.2 and arena.rival_projectile_cd == 1.3, "dash and projectile cooldown reads should reflect primary combatant records")
	assert(arena._simulation_state_hash() != movement_state_hash, "primary dash and projectile state should affect deterministic simulation state")
	arena.player_is_running = true
	arena.player_air_height = 22.0
	arena.player_jump_velocity = 155.0
	arena.player_jump_gravity = 860.0
	arena.player_landing_timer = 0.08
	arena.counter_window_timer = 0.12
	arena.counter_attack_flash = 0.2
	assert(arena.player_team[0].is_running and arena.player_team[0].air_height == 22.0 and arena.player_team[0].jump_velocity == 155.0 and arena.player_team[0].jump_gravity == 860.0 and arena.player_team[0].landing_timer == 0.08 and arena.player_team[0].counter_window == 0.12 and arena.player_team[0].counter_flash == 0.2, "locomotion and counter writes should update the primary combatant record")
	var locomotion_state_hash: String = arena._simulation_state_hash()
	arena.player_team[0].is_running = false
	arena.player_team[0].air_height = 18.0
	arena.player_team[0].jump_velocity = -40.0
	arena.player_team[0].jump_gravity = 900.0
	arena.player_team[0].landing_timer = 0.04
	arena.player_team[0].counter_window = 0.05
	arena.player_team[0].counter_flash = 0.1
	assert(not arena.player_is_running and arena.player_air_height == 18.0 and arena.player_jump_velocity == -40.0 and arena.player_jump_gravity == 900.0 and arena.player_landing_timer == 0.04 and arena.counter_window_timer == 0.05 and arena.counter_attack_flash == 0.1, "locomotion and counter reads should reflect the primary combatant record")
	assert(arena._simulation_state_hash() != locomotion_state_hash, "primary locomotion and counter records should affect deterministic simulation state")
	arena.player_facing = -1.0
	arena.rival_facing = 1.0
	arena.player_attack_flash = 0.42
	arena.rival_attack_flash = 0.5
	arena.player_hit_flash = 0.18
	arena.rival_hit_flash = 0.16
	arena.player_hit_elapsed = 0.05
	arena.rival_hit_elapsed = 0.06
	arena.player_animation_state = 4
	arena.rival_animation_state = 3
	arena.player_animation_time = 0.12
	arena.rival_animation_time = 0.14
	assert(arena.player_team[0].facing == -1.0 and arena.rival_team[0].facing == 1.0 and arena.player_team[0].attack_flash == 0.42 and arena.rival_team[0].attack_flash == 0.5 and arena.player_team[0].hit_flash == 0.18 and arena.rival_team[0].hit_flash == 0.16 and arena.player_team[0].animation_state == 4 and arena.rival_team[0].animation_state == 3, "facing and animation writes should update primary combatant records")
	var presentation_state_hash: String = arena._simulation_state_hash()
	arena.player_team[0].facing = 1.0
	arena.rival_team[0].facing = -1.0
	arena.player_team[0].attack_flash = 0.32
	arena.rival_team[0].attack_flash = 0.4
	arena.player_team[0].hit_flash = 0.1
	arena.rival_team[0].hit_flash = 0.11
	arena.player_team[0].hit_elapsed = 0.08
	arena.rival_team[0].hit_elapsed = 0.09
	arena.player_team[0].animation_state = 2
	arena.rival_team[0].animation_state = 1
	arena.player_team[0].animation_time = 0.2
	arena.rival_team[0].animation_time = 0.22
	assert(arena.player_facing == 1.0 and arena.rival_facing == -1.0 and arena.player_attack_flash == 0.32 and arena.rival_attack_flash == 0.4 and arena.player_hit_flash == 0.1 and arena.rival_hit_flash == 0.11 and arena.player_hit_elapsed == 0.08 and arena.rival_hit_elapsed == 0.09 and arena.player_animation_state == 2 and arena.rival_animation_state == 1 and arena.player_animation_time == 0.2 and arena.rival_animation_time == 0.22, "facing and animation reads should reflect primary combatant records")
	assert(arena._simulation_state_hash() != presentation_state_hash, "primary facing and animation records should affect deterministic simulation state")
	arena.player_burn_tick = 0.99
	arena.rival_burn_tick = 0.99
	assert(arena.player_team[0].burn_tick == 0.99 and arena.rival_team[0].burn_tick == 0.99, "burn accumulators should be stored on both primary combatant records")
	var burn_state_hash: String = arena._simulation_state_hash()
	arena.player_team[0].burn_tick = 0.98
	arena.rival_team[0].burn_tick = 0.97
	assert(arena.player_burn_tick == 0.98 and arena.rival_burn_tick == 0.97, "burn accumulator reads should reflect primary combatant records")
	assert(arena._simulation_state_hash() != burn_state_hash, "primary burn accumulators should affect deterministic simulation state")
	arena.player_status_timers["burn"] = 2.0
	arena.rival_status_timers["burn"] = 2.0
	arena.player_burn_tick = 0.99
	arena.rival_burn_tick = 0.99
	var player_hp_before_burn: float = arena.player_hp
	var rival_hp_before_burn: float = arena.rival_hp
	arena._tick_statuses(arena.COMBAT_TICK_DELTA)
	assert(arena.player_hp == player_hp_before_burn - 2.0 and arena.rival_hp == rival_hp_before_burn - 2.0, "primary burn accumulators should preserve one-second damage cadence for both sides")
	arena.berserker_stacks = 2
	arena.rival_berserker_stacks = 3
	assert(arena.player_team[0].class_stacks == 2 and arena.rival_team[0].class_stacks == 3, "class stack writes should update both primary combatant records")
	var class_stack_hash: String = arena._simulation_state_hash()
	arena.player_team[0].class_stacks = 1
	arena.rival_team[0].class_stacks = 2
	assert(arena.berserker_stacks == 1 and arena.rival_berserker_stacks == 2, "class stack reads should reflect primary combatant records")
	assert(arena._simulation_state_hash() != class_stack_hash, "primary class stacks should affect deterministic simulation state")
	arena.player_is_evolved = true
	arena.class_fused = true
	arena.element_fused = true
	arena.rival_class_fused = true
	arena.rival_element_fused = true
	assert(arena.player_team[0].evolved and arena.player_team[0].class_fused and arena.player_team[0].element_fused and arena.rival_team[0].class_fused and arena.rival_team[0].element_fused, "evolution and fusion writes should update the owning primary combatant records")
	var loadout_flag_hash: String = arena._simulation_state_hash()
	arena.player_team[0].evolved = false
	arena.player_team[0].class_fused = false
	arena.player_team[0].element_fused = false
	arena.rival_team[0].class_fused = false
	arena.rival_team[0].element_fused = false
	assert(not arena.player_is_evolved and not arena.class_fused and not arena.element_fused and not arena.rival_class_fused and not arena.rival_element_fused, "evolution and fusion reads should reflect primary combatant records")
	assert(arena._simulation_state_hash() != loadout_flag_hash, "primary evolution and fusion flags should affect deterministic simulation state")
	arena._reset_match()
	assert(arena.player_hp == 100.0 and arena.rival_hp == 100.0 and arena.player_energy == 100.0 and arena.rival_energy == 100.0, "reset should restore primary record health and energy through the compatibility properties")
	assert(arena.player_attack_cd == 0.0 and arena.rival_attack_cd == 0.0, "reset should restore primary attack cooldown records")
	assert(arena.player_attack_elapsed == 0.0 and arena.player_attack_duration == 0.0 and arena.player_attack_windup == 0.0 and arena.player_attack_impact == 0.0 and arena.rival_attack_elapsed == 0.0 and arena.rival_attack_duration == 0.0, "reset should restore primary attack timing records")
	assert(not arena.player_attack_pending and not arena.player_attack_resolved and not arena.player_attack_connected and not arena.player_attack_heavy and arena.player_attack_vertical_direction == 0 and arena.player_attack_damage_scale == 1.0 and arena.player_combo_step == 0, "reset should restore blue attack flags and combo state")
	assert(not arena.rival_attack_pending and not arena.rival_attack_resolved and not arena.rival_attack_connected and arena.rival_attack_damage_scale == 1.0 and arena.rival_combo_step == 0, "reset should restore red attack flags and combo state")
	assert(not arena.player_guarding and arena.player_hitstun_timer == 0.0 and arena.rival_hitstun_timer == 0.0 and arena.player_stagger_meter == 0.0 and arena.rival_stagger_meter == 0.0 and arena.player_knockdown_timer == 0.0 and arena.rival_knockdown_timer == 0.0 and arena.player_recovery_invulnerability_timer == 0.0 and arena.rival_recovery_invulnerability_timer == 0.0 and arena.player_status_timers.is_empty() and arena.rival_status_timers.is_empty(), "reset should restore primary defense, impact and status state")
	assert(arena.special_cd == 0.0 and arena.rival_special_cd == 0.0 and arena.player_special_elapsed == 0.0 and arena.player_special_duration == 0.0 and arena.player_special_windup == 0.0 and arena.player_special_impact == 0.0 and not arena.player_special_pending and arena.special_flash == 0.0 and arena.rival_special_elapsed == 0.0 and arena.rival_special_duration == 0.0 and not arena.rival_special_pending, "reset should restore primary special phase state")
	assert(arena.dash_cd == 0.0 and arena.dash_invulnerability_timer == 0.0 and arena.player_dash_animation_timer == 0.0 and arena.player_dash_animation_elapsed == 0.0 and arena.player_dash_direction == Vector2.ZERO and not arena.player_dash_move_pending and arena.player_projectile_cd == 0.0 and arena.rival_projectile_cd == 0.0, "reset should restore primary dash and projectile state")
	assert(not arena.player_is_running and arena.player_air_height == 0.0 and arena.player_jump_velocity == 0.0 and arena.player_jump_gravity == 920.0 and arena.player_landing_timer == 0.0 and arena.counter_window_timer == 0.0 and arena.counter_attack_flash == 0.0, "reset should restore primary locomotion and counter state")
	assert(arena.player_facing == 1.0 and arena.rival_facing == -1.0 and arena.player_attack_flash == 0.0 and arena.rival_attack_flash == 0.0 and arena.player_hit_flash == 0.0 and arena.rival_hit_flash == 0.0 and arena.player_hit_elapsed == 0.0 and arena.rival_hit_elapsed == 0.0 and arena.player_animation_state == 0 and arena.rival_animation_state == 0 and arena.player_animation_time == 0.0 and arena.rival_animation_time == 0.0, "reset should restore primary facing and animation state")
	assert(arena.player_burn_tick == 0.0 and arena.rival_burn_tick == 0.0, "reset should clear primary burn tick accumulators")
	assert(arena.berserker_stacks == 0 and arena.rival_berserker_stacks == 0, "reset should clear both primary class stack counters")
	assert(not arena.player_is_evolved and not arena.class_fused and not arena.element_fused and not arena.rival_class_fused and not arena.rival_element_fused, "reset should clear primary evolution and fusion flags")
	assert(not arena.player_has_engaged and not arena.player_team[0].engaged, "reset should clear primary engagement state")
	assert(not arena.guard_input_held and not arena.player_team[0].guard_input_held, "reset should clear the primary guard input latch")

	var blue_support: Dictionary = arena.player_team[1]
	var red_support: Dictionary = arena.rival_team[1]
	assert(arena.ui.get_node("ArenaModeButton").text == "MODE 2v2", "the local arena should expose its current team mode")
	arena.player.position = Vector2(80.0, 100.0)
	arena.rival.position = Vector2(580.0, 100.0)
	blue_support.node.position = Vector2(290.0, 250.0)
	red_support.node.position = Vector2(330.0, 250.0)
	blue_support.attack_cooldown = 0.0
	red_support.attack_cooldown = 4.0
	for _tick in 60:
		arena._update_team_combatants(arena.COMBAT_TICK_DELTA)
	assert(red_support.hp < 100.0, "a teammate should independently wind up and land its own hitbox")
	assert(arena.rival_hp == 100.0, "support damage should stay on the struck teammate's health pool")
	assert(blue_support.support_agent.style_id == "support", "autonomous teammates should use a deterministic support policy")
	arena.player.position = Vector2(205.0, 250.0)
	arena.rival.position = Vector2(575.0, 145.0)
	blue_support.node.position = Vector2(265.0, 250.0)
	arena.player_hp = 60.0
	blue_support.support_cooldown = 0.0
	blue_support.attack_windup = 0.0
	arena._update_team_combatants(arena.COMBAT_TICK_DELTA)
	assert(arena.player_hp > 60.0 and arena.player_hp <= 80.0, "blue teammate support should heal its injured primary fighter")
	assert(arena.player_status_timers.has("armor") and arena.player_status_timers["armor"] == 3.0, "team support should grant temporary armor to the healed ally")
	assert(int(arena.match_telemetry["blue_support_actions"]) == 1 and float(arena.match_telemetry["blue_healing"]) > 0.0, "team support healing should be represented in blue telemetry")
	var support_state_hash: String = arena._simulation_state_hash()
	assert(arena._simulation_state_hash() == support_state_hash, "support state should hash reproducibly within a simulation tick")
	blue_support.support_cooldown = 4.0
	assert(arena._simulation_state_hash() != support_state_hash, "support cooldown should participate in deterministic team state")
	blue_support.support_cooldown = 0.0
	arena.rival.position = Vector2(420.0, 250.0)
	red_support.node.position = Vector2(475.0, 250.0)
	arena.rival_hp = 62.0
	red_support.support_cooldown = 0.0
	arena._update_team_combatants(arena.COMBAT_TICK_DELTA)
	assert(arena.rival_hp > 62.0 and arena.rival_status_timers.has("armor"), "red teammate support should heal and protect its injured primary fighter")
	assert(int(arena.match_telemetry["red_support_actions"]) == 1 and float(arena.match_telemetry["red_healing"]) > 0.0, "team support healing should be represented in red telemetry")
	var healed_player_hp: float = arena.player_hp
	blue_support.support_cooldown = 5.0
	arena._update_team_combatants(arena.COMBAT_TICK_DELTA)
	assert(arena.player_hp == healed_player_hp, "support cooldown should prevent consecutive heals")
	arena.player_hp = 100.0
	arena.rival_hp = 100.0
	arena.player_status_timers.clear()
	arena.rival_status_timers.clear()

	red_support.hp = 0.0
	assert(not arena.ended, "one teammate knockout should not end a team fight")
	red_support.hp = 100.0
	arena._damage_rival(110.0, 1.0)
	assert(arena.rival_hp == 0.0 and not arena.ended, "the primary fighter knockout should leave the surviving teammate in the match")
	arena._damage_combatant(red_support, 100.0, 1.0, 0.0, "light")
	assert(arena.ended, "eliminating the final teammate should end the match")

	arena._reset_match()
	assert(not arena.ended and arena._team_total_health(arena.player_team) == 200.0 and arena._team_total_health(arena.rival_team) == 200.0, "rematch should restore every fighter")
	assert(red_support.node.position == Vector2(535.0, 220.0), "rematch should restore each teammate spawn")
	arena._damage_player(100.0)
	assert(arena.player_hp == 0.0 and not arena.ended, "the player's primary knockout should leave its teammate in the match")
	arena._player_attack()
	assert(arena.player_attack_flash == 0.0, "a knocked-out primary should not keep acting while its teammate remains")
	arena._damage_combatant(blue_support, 100.0, 1.0, 0.0, "light")
	assert(arena.ended, "eliminating the player's final teammate should end the match")
	arena._set_arena_team_size(4)
	assert(arena.player_team.size() == 4 and arena.rival_team.size() == 4 and arena.ui.get_node("ArenaModeButton").text == "MODE 4v4", "switching local mode should rebuild the arena as 4v4")
	arena._set_arena_team_size(1)
	assert(arena.player_team.size() == 1 and arena.rival_team.size() == 1 and arena.ui.get_node("ArenaModeButton").text == "MODE 1v1", "switching local mode should rebuild the arena as 1v1")
	arena._set_arena_team_size(4)
	arena.ui.get_node("ArenaModeButton").pressed.emit()
	assert(arena.free_for_all_mode and arena.player_team.size() == 1 and arena.rival_team.size() == 7 and arena.all_combatants.size() == 8, "FFA should assemble eight individual participants")
	assert(arena.ui.get_node("ArenaModeButton").text == "MODE FFA" and arena._team_max_health(arena.rival_team) == 700.0, "FFA should expose its mode and seven-opponent health pool")
	assert(arena.rival_team_label.text == "RIVALS · 7 / 7", "FFA should count adversaries without including the player")
	var ffa_player: Dictionary = arena._combatant_for_node(arena.player)
	var ffa_target: Dictionary = arena._nearest_enemy_combatant(ffa_player, arena.player.position)
	assert(not ffa_target.is_empty() and ffa_target.team != ffa_player.team, "FFA target selection should choose another individual participant")
	ffa_target.node.position = arena.player.position + Vector2(70.0, 0.0)
	var ffa_target_hp: float = arena._combatant_hp(ffa_target)
	arena.player_special_pending = true
	arena._resolve_player_special_impact()
	assert(arena._combatant_hp(ffa_target) < ffa_target_hp, "the player's special should hit its nearest FFA opponent, including an AI participant")
	var first_eliminated: Dictionary = arena.rival_team[1]
	arena._damage_combatant(first_eliminated, 110.0, 0.0, 0.0, "light")
	assert(not arena.ended and arena._active_combatants(arena.all_combatants).size() == 7, "one FFA elimination should leave the match running")
	for opponent_index in range(2, arena.rival_team.size()):
		arena._damage_combatant(arena.rival_team[opponent_index], 110.0, 0.0, 0.0, "light")
	assert(not arena.ended, "FFA should continue while two participants remain")
	arena._damage_rival(110.0, 0.0)
	assert(arena.ended and "YOU WIN" in arena.message_label.text, "the final surviving participant should win the FFA")
	arena.ui.get_node("ArenaModeButton").pressed.emit()
	assert(arena.survival_mode and arena.survival_wave_index == 1, "cycling from FFA should begin survival at wave one")
	assert(arena.player_team.size() == 1 and arena.rival_team.size() == 2 and arena._team_max_health(arena.rival_team) == 200.0, "the first survival wave should start with the player and two enemies")
	assert(arena.ui.get_node("ArenaModeButton").text == "SURVIVAL 01" and not arena.controls_hint_label.visible, "survival mode should expose its wave and hide local control hints")
	arena.player_hp = 72.0
	var first_wave_damage: float = arena.rival_team[1].attack_damage
	for enemy in arena.rival_team.duplicate():
		arena._damage_combatant(enemy, 999.0, 0.0, 0.0, "light")
	assert(arena.survival_wave_pending and arena.survival_wave_index == 1, "clearing a wave should queue the next wave outside combatant iteration")
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "run": false, "guard": false})
	assert(arena.survival_wave_index == 2 and arena.rival_team.size() == 3, "wave two should add a third enemy")
	assert(arena.player_hp == 72.0 and arena._combatant_hp(arena.rival_team[0]) == 110.0, "survival should carry player health forward while increasing enemy health")
	assert(float(arena.rival_team[1].attack_damage) > first_wave_damage, "survival enemy attack strength should scale between waves")
	for enemy in arena.rival_team.duplicate():
		arena._damage_combatant(enemy, 999.0, 0.0, 0.0, "light")
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "run": false, "guard": false})
	assert(arena.survival_wave_index == 3 and arena.rival_team.size() == 4, "wave three should fill the maximum four-enemy group")
	arena._damage_player(999.0)
	assert(arena.ended and "SURVIVED 2 WAVES" in arena.message_label.text, "survival defeat should report the number of cleared waves")
	arena._reset_match()
	assert(arena.survival_mode and arena.survival_wave_index == 1 and arena.player_hp == 100.0 and arena.rival_team.size() == 2, "survival rematch should reset to wave one and restore health")
	arena.ui.get_node("ArenaModeButton").pressed.emit()
	assert(arena.boss_challenge_mode and arena.rival_hp == 520.0 and arena.rival_team.size() == 1, "cycling from survival should launch the original Crowned Rootback boss challenge")
	assert(arena.rival_sprite.texture.resource_path == "res://assets/bosses/crowned-rootback.png" and arena.rival_team_label.text == "CROWNED ROOTBACK · PHASE 1", "the boss should have its own visual identity and phase HUD")
	arena.player.position = arena.rival.position + Vector2(-130.0, 0.0)
	arena.boss_attack_cooldown = 0.0
	arena._update_boss_rival(arena.COMBAT_TICK_DELTA)
	arena._update_hud()
	assert(arena.boss_telegraph_pattern == "ROOT SWEEP" and arena.boss_telegraph_remaining > 0.0 and arena.boss_warning_label.visible, "boss attacks should expose a readable telegraph before resolving")
	var boss_hp_before_interrupt: float = arena.rival_hp
	arena._damage_rival(10.0, 0.0)
	assert(arena.boss_telegraph_remaining == 0.0 and arena.boss_vulnerable_timer > 0.0, "hitting during a boss telegraph should interrupt the attack and open its weakness")
	arena.boss_vulnerable_timer = 90.0
	arena._damage_rival(70.0, 0.0)
	assert(arena.rival_hp < boss_hp_before_interrupt - 50.0, "the boss should take increased damage during its exposed recovery")
	arena.boss_vulnerable_timer = 90.0
	arena._damage_rival(30.0, 0.0)
	assert(arena.boss_phase == 2, "the boss should enter its second phase below the first health threshold")
	arena.boss_vulnerable_timer = 90.0
	arena._damage_rival(50.0, 0.0)
	assert(arena.boss_phase == 2, "the boss should remain in its second phase above the final threshold")
	arena.boss_vulnerable_timer = 90.0
	arena._damage_rival(50.0, 0.0)
	assert(arena.boss_phase == 3, "the boss should enter its final phase below the second health threshold")
	arena.boss_vulnerable_timer = 90.0
	arena._damage_rival(100.0, 0.0)
	assert(arena.ended and "CROWNED ROOTBACK DEFEATED" in arena.message_label.text and "+%d XP" % 250 in arena.message_label.text, "boss victory should award its dedicated progression reward")
	arena._reset_match()
	assert(arena.boss_challenge_mode and arena.boss_phase == 1 and arena.rival_hp == 520.0, "boss rematch should restore phase one and full health")
	arena.ui.get_node("ArenaModeButton").pressed.emit()
	assert(arena.free_training_mode and not arena.boss_challenge_mode and arena.rival_hp == 100.0, "cycling from boss mode should enter free training with a standard creature dummy")
	assert(arena.ui.get_node("ArenaModeButton").text == "TRAINING" and arena.boss_warning_label.visible and "ENTER RESET" in arena.boss_warning_label.text, "training should expose practice metrics and its reset control")
	var dummy_start: Vector2 = arena.rival.position
	arena._update_rival(1.0)
	assert(arena.rival.position == dummy_start and not arena.rival_attack_pending, "the training dummy should remain passive and stationary")
	arena.player_hp = 25.0
	arena._damage_player(500.0)
	assert(arena.player_hp == 25.0 and not arena.ended, "training should prevent player damage and match end")
	arena._damage_rival(60.0, 0.0)
	arena._damage_rival(60.0, 0.0)
	assert(arena.rival_hp == 0.0 and arena.training_dummy_recovery_timer == 1.0 and arena.training_damage_total == 120.0 and not arena.ended, "dummy knockouts should record damage and recover without ending practice")
	arena._damage_rival(50.0, 0.0)
	arena._update_training_dummy(0.99)
	assert(arena.rival_hp == 0.0, "the dummy should stay unavailable during its recovery timer")
	arena._update_training_dummy(0.02)
	assert(arena.rival_hp == 100.0 and arena.training_damage_total == 120.0, "the dummy should restore its health while retaining session metrics (HP %s, damage %s)" % [arena.rival_hp, arena.training_damage_total])
	arena.hitstop_ticks_remaining = 0
	arena._queue_combat_command({"action": "rematch"})
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "run": false, "guard": false})
	assert(arena.player_hp == 100.0 and arena.training_damage_total == 0.0 and arena.training_best_combo == 0, "the rematch input should reset the free training session")
	arena.ui.get_node("ArenaModeButton").pressed.emit()
	assert(arena.cooperative_boss_mode and arena.boss_challenge_mode and arena.player_team.size() == 2 and arena.rival_team.size() == 1 and arena.rival_hp == 700.0, "training should lead to a co-op boss fight with one AI companion")
	var coop_ally: Dictionary = arena.player_team[1]
	coop_ally.node.position = arena.rival.position + Vector2(-70.0, 0.0)
	coop_ally.attack_cooldown = 0.0
	for _tick in 60:
		arena._update_team_combatants(arena.COMBAT_TICK_DELTA)
	assert(arena.rival_hp < 700.0 and not arena.ended, "the AI companion should independently attack the boss")
	arena.player.position = Vector2(150.0, 270.0)
	coop_ally.node.position = arena.rival.position + Vector2(-55.0, 0.0)
	arena.boss_attack_cooldown = 0.0
	arena._update_boss_rival(arena.COMBAT_TICK_DELTA)
	assert(arena.boss_telegraph_pattern == "ROOT SWEEP", "the boss should target the nearest active co-op teammate")
	arena._update_boss_rival(1.0)
	assert(float(coop_ally.hp) < 100.0 and arena.player_hp == 100.0, "boss telegraphs should damage the targeted AI companion independently")
	arena._damage_combatant(coop_ally, 999.0, 0.0, 0.0, "light")
	assert(not arena.ended and arena.player_hp > 0.0, "losing the companion should not end a co-op boss encounter")
	arena.player_has_engaged = false
	arena._finish_match(true)
	assert(arena.ended and "+%d XP" % 350 in arena.message_label.text, "co-op boss victory should grant its dedicated progression reward")
	arena._reset_match()
	assert(arena.cooperative_boss_mode and arena.player_team.size() == 2 and arena.rival_hp == 700.0, "co-op rematch should restore the companion and boss")
	arena.ui.get_node("ArenaModeButton").pressed.emit()
	assert(arena.ai_only_mode and arena.ui.get_node("ArenaModeButton").text == "AI ONLY", "co-op boss should cycle into AI-only exhibition")
	arena.ui.get_node("ArenaModeButton").pressed.emit()
	assert(not arena.free_for_all_mode and not arena.survival_mode and not arena.boss_challenge_mode and not arena.cooperative_boss_mode and not arena.ai_only_mode and not arena.free_training_mode and arena.all_combatants.size() == 2, "switching back should release special-mode state and restore duel mode")
	assert(arena.ui.get_node("ArenaModeButton").text == "MODE 1v1" and arena.rival_sprite.texture.resource_path != "res://assets/bosses/crowned-rootback.png", "cycling from AI-only should restore the standard duel fighter")
	arena.ui.get_node("LocalDuelButton").pressed.emit()
	assert(arena.local_duel_mode and arena.arena_team_size == 1 and arena.ai_red_agent == null and arena.ui.get_node("ArenaModeButton").text == "LOCAL 1v1 · 2P", "local duel should enter a dedicated human-versus-human mode")
	var local_duel_start: Vector2 = arena.rival.position
	for _tick in range(60):
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.ZERO, "run":false, "guard":false, "rival_move":Vector2.LEFT})
	assert(arena.rival.position.x < local_duel_start.x and arena.rival_input_direction == Vector2.LEFT, "P2 movement should update and move only the red primary combatant")
	arena.player.position = Vector2(280.0, 270.0)
	arena.rival.position = Vector2(350.0, 270.0)
	arena.rival_facing = -1.0
	var p2_light := InputEventKey.new()
	p2_light.keycode = KEY_J
	p2_light.physical_keycode = KEY_J
	p2_light.pressed = true
	arena._unhandled_input(p2_light)
	var player_hp_before_p2_attack: float = arena.player_hp
	for _tick in range(30):
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.ZERO, "run":false, "guard":false, "rival_move":Vector2.ZERO})
	assert(arena.player_hp < player_hp_before_p2_attack and _has_recorded_rival_command(arena.command_log, "light"), "P2 attack input should resolve damage and be recorded in the local replay log")
	arena._reset_match()
	arena.player.position = Vector2(280.0, 270.0)
	arena.rival.position = Vector2(350.0, 270.0)
	arena.rival_facing = -1.0
	var p2_heavy := InputEventKey.new()
	p2_heavy.keycode = KEY_K
	p2_heavy.physical_keycode = KEY_K
	p2_heavy.pressed = true
	arena._unhandled_input(p2_heavy)
	var player_hp_before_p2_heavy: float = arena.player_hp
	for _tick in range(40):
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.ZERO, "run":false, "guard":false, "rival_move":Vector2.ZERO})
	assert(arena.player_hp < player_hp_before_p2_heavy and _has_recorded_rival_command(arena.command_log, "heavy"), "P2 heavy attack should use a slower, stronger active hit")
	arena._reset_match()
	arena.player.position = Vector2(300.0, 270.0)
	arena.rival.position = Vector2(370.0, 270.0)
	arena.rival_facing = -1.0
	var p2_special := InputEventKey.new()
	p2_special.keycode = KEY_L
	p2_special.physical_keycode = KEY_L
	p2_special.pressed = true
	arena._unhandled_input(p2_special)
	var player_hp_before_p2_special: float = arena.player_hp
	var p2_energy_before_special: float = arena.rival_energy
	for _tick in range(20):
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.ZERO, "run":false, "guard":false, "rival_move":Vector2.ZERO})
	assert(arena.player_hp < player_hp_before_p2_special and arena.rival_energy < p2_energy_before_special, "P2 special should spend red energy and resolve against P1")
	arena._reset_match()
	arena.rival.position = Vector2(370.0, 270.0)
	var rival_dash_start: Vector2 = arena.rival.position
	var p2_dash := InputEventKey.new()
	p2_dash.keycode = KEY_U
	p2_dash.physical_keycode = KEY_U
	p2_dash.pressed = true
	arena._unhandled_input(p2_dash)
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.ZERO, "run":false, "guard":false, "rival_move":Vector2.LEFT})
	assert(arena.rival.position.x < rival_dash_start.x and arena.rival_dash_invulnerability_timer > 0.0, "P2 dash should move and grant brief hit immunity")
	arena._reset_match()
	arena.player.position = Vector2(300.0, 270.0)
	arena.rival.position = Vector2(370.0, 270.0)
	arena.rival_facing = -1.0
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.ZERO, "run":false, "guard":false, "rival_move":Vector2.ZERO, "rival_guard":true})
	var guarded_hp_before: float = arena.rival_hp
	arena._damage_rival(20.0, 1.0)
	assert(arena.rival_hp > guarded_hp_before - 20.0 and arena.rival_guarding, "P2 guard should reduce damage from the opponent it faces")
	arena._reset_match()
	var local_duel_wins_before: int = int(arena.profile_store.get_progress(str(arena._current_fighter().id)).wins)
	arena._finish_match(true)
	assert("PLAYER 1 WINS" in arena.message_label.text and int(arena.profile_store.get_progress(str(arena._current_fighter().id)).wins) == local_duel_wins_before, "local duel should show a local result without granting single-player profile progression")
	arena._reset_match()
	arena.ui.get_node("LocalDuelButton").pressed.emit()
	assert(arena.local_duel_mode and arena.arena_team_size == 2 and arena.player_team.size() == 2 and arena.rival_team.size() == 2 and arena.ui.get_node("ArenaModeButton").text == "LOCAL 2v2", "local mixed mode should add one autonomous teammate to both human-controlled sides")
	var mixed_blue_support: Dictionary = arena.player_team[1]
	var mixed_red_support: Dictionary = arena.rival_team[1]
	assert(mixed_blue_support.get("support_agent") != null and mixed_red_support.get("support_agent") != null, "both mixed teams should have deterministic AI support agents")
	arena.player.position = Vector2(150.0, 270.0)
	arena.rival.position = Vector2(500.0, 270.0)
	mixed_blue_support.node.position = Vector2(445.0, 260.0)
	mixed_red_support.node.position = Vector2(205.0, 280.0)
	mixed_blue_support.attack_cooldown = 0.0
	mixed_red_support.attack_cooldown = 0.0
	var p1_position_before_mixed_tick: Vector2 = arena.player.position
	var p2_position_before_mixed_tick: Vector2 = arena.rival.position
	for _tick in 60:
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.RIGHT, "run":false, "guard":false, "rival_move":Vector2.LEFT})
	assert(arena.player.position.x > p1_position_before_mixed_tick.x and arena.rival.position.x < p2_position_before_mixed_tick.x, "P1/P2 primary controls should remain independent in local mixed teams")
	assert(float(mixed_blue_support.attack_cooldown) > 0.0 or float(mixed_blue_support.attack_windup) > 0.0 or arena.rival_hp < float(arena.rival_team[0].max_hp), "blue AI teammate should autonomously engage the red side")
	assert(float(mixed_red_support.attack_cooldown) > 0.0 or float(mixed_red_support.attack_windup) > 0.0 or arena.player_hp < float(arena.player_team[0].max_hp), "red AI teammate should autonomously engage the blue side")
	var mixed_team_wins_before: int = int(arena.profile_store.get_progress(str(arena._current_fighter().id)).wins)
	arena._finish_match(true)
	assert("PLAYER 1 WINS" in arena.message_label.text and int(arena.profile_store.get_progress(str(arena._current_fighter().id)).wins) == mixed_team_wins_before, "local mixed-team results should not grant single-player profile progression")
	var mixed_hash_before_reset: String = arena._simulation_state_hash()
	arena._reset_match()
	assert(arena.local_duel_mode and arena.arena_team_size == 2 and arena.player_team.size() == 2 and arena.rival_team.size() == 2 and arena._simulation_state_hash() != mixed_hash_before_reset, "mixed-team rematch should preserve the mode and reset both AI supports")
	arena.ui.get_node("LocalDuelButton").pressed.emit()
	assert(arena.local_duel_mode and arena.arena_team_size == 3 and arena.player_team.size() == 3 and arena.rival_team.size() == 3 and arena.ui.get_node("ArenaModeButton").text == "LOCAL 3v3", "local mixed teams should expand to 3v3 with two human primaries and deterministic AI support slots")
	for team in [arena.player_team, arena.rival_team]:
		for slot in range(1, team.size()):
			assert(team[slot].get("support_agent") != null and not team[slot].primary, "every non-primary local slot should be filled by an autonomous teammate")
	arena.ui.get_node("ArenaModeButton").pressed.emit()
	assert(arena.local_duel_mode and arena.arena_team_size == 4 and arena.player_team.size() == 4 and arena.rival_team.size() == 4 and arena.ui.get_node("ArenaModeButton").text == "LOCAL 4v4", "the local mode selector should reach mixed 4v4")
	var p1_before_4v4: Vector2 = arena.player.position
	var p2_before_4v4: Vector2 = arena.rival.position
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.RIGHT, "run":false, "guard":false, "rival_move":Vector2.LEFT})
	assert(arena.player.position.x > p1_before_4v4.x and arena.rival.position.x < p2_before_4v4.x, "P1 and P2 should retain independent primary control in 4v4")
	arena.ui.get_node("LocalDuelButton").pressed.emit()
	assert(not arena.local_duel_mode and arena.arena_team_size == 1 and not arena.ui.get_node("ArenaRulesetOption").disabled, "local mode exit should restore standard arena controls after 4v4")
	print("team_arena_smoke: PASS (1v1–4v4, FFA, survival, boss/co-op, AI-only, local P1/P2 duel and mixed 2v2–4v4)")
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	quit(0)


func _has_recorded_rival_command(records: Array, expected_action: String) -> bool:
	for record in records:
		for command in record.get("rival_commands", []):
			if str(command.get("action", "")) == expected_action:
				return true
	return false
