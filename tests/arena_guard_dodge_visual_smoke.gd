extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	current_scene = arena
	await process_frame
	await process_frame
	var adapter: Node = arena.get_node("AttackAnimationVisuals")
	var ids: Array[String] = []
	var guard_poses: Dictionary = {}
	var dodge_poses: Dictionary = {}
	var rival_guard_poses: Dictionary = {}
	var rival_dodge_poses: Dictionary = {}
	for index in range(arena.arena_roster.size()):
		arena.player_species_index = index
		arena.rival_team[0].fighter_index = index
		var fighter: Dictionary = arena._current_fighter()
		var species_id := str(fighter.id)
		ids.append(species_id)
		arena.player_guarding = true
		arena.rival_guarding = true
		arena.player_dash_animation_timer = 0.0
		arena.player_attack_flash = 0.0
		arena.player_special_pending = false
		arena.player_hit_flash = 0.0
		arena.rival_attack_flash = 0.0
		arena.rival_special_pending = false
		arena.rival_hit_flash = 0.0
		arena._process(0.0)
		var before := str(arena._simulation_state_hash())
		adapter._process(0.0)
		assert(str(arena._simulation_state_hash()) == before, "%s guard presentation must not alter simulation hash" % species_id)
		guard_poses[species_id] = [arena.player_sprite.scale, arena.player_sprite.position, arena.player_sprite.rotation]
		rival_guard_poses[species_id] = [arena.rival_sprite.scale, arena.rival_sprite.position, arena.rival_sprite.rotation]
		arena.player_guarding = false
		arena.rival_guarding = false
		arena.player_dash_animation_timer = 0.18
		arena.player_dash_animation_elapsed = 0.09
		arena.rival_team[0].dash_animation_remaining = 0.18
		arena.rival_team[0].dash_elapsed = 0.09
		arena._process(0.0)
		before = str(arena._simulation_state_hash())
		adapter._process(0.0)
		assert(str(arena._simulation_state_hash()) == before, "%s dodge presentation must not alter simulation hash" % species_id)
		dodge_poses[species_id] = [arena.player_sprite.scale, arena.player_sprite.rotation]
		rival_dodge_poses[species_id] = [arena.rival_sprite.scale, arena.rival_sprite.rotation]
	assert(ids.size() == 4 and guard_poses.size() == 4 and dodge_poses.size() == 4, "all four species should have distinct defense and dodge profiles")
	var guard_signatures: Dictionary = {}
	var dodge_signatures: Dictionary = {}
	var rival_guard_signatures: Dictionary = {}
	var rival_dodge_signatures: Dictionary = {}
	for species_id in ids:
		guard_signatures["%s|%s|%.3f" % [str(guard_poses[species_id][0]), str(guard_poses[species_id][1]), float(guard_poses[species_id][2])]] = true
		dodge_signatures["%s|%.3f" % [str(dodge_poses[species_id][0]), float(dodge_poses[species_id][1])]] = true
		rival_guard_signatures["%s|%s|%.3f" % [str(rival_guard_poses[species_id][0]), str(rival_guard_poses[species_id][1]), float(rival_guard_poses[species_id][2])]] = true
		rival_dodge_signatures["%s|%.3f" % [str(rival_dodge_poses[species_id][0]), float(rival_dodge_poses[species_id][1])]] = true
	assert(guard_signatures.size() == 4, "guard profiles should be species-specific")
	assert(dodge_signatures.size() == 4, "dodge profiles should be species-specific")
	assert(rival_guard_signatures.size() == 4, "rival guard profiles should be species-specific")
	assert(rival_dodge_signatures.size() == 4, "rival dodge profiles should be species-specific")
	print("arena_guard_dodge_visual_smoke: PASS (four species-specific guard/dodge poses on both sides; simulation hash unchanged)")
	current_scene = null
	arena.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0)
