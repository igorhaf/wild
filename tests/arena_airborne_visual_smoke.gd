extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	current_scene = arena
	await process_frame
	arena.set_physics_process(false)
	var adapter: Node = arena.get_node("AttackAnimationVisuals")
	var signatures := {"jump":{}, "fall":{}, "landing":{}}
	for index in range(arena.arena_roster.size()):
		arena.player_species_index = index
		var fighter: Dictionary = arena._current_fighter()
		var jump_profile: Dictionary = fighter.jump_profile
		var jump_peak: float = float(jump_profile.velocity) * float(jump_profile.velocity) / (2.0 * float(jump_profile.gravity))
		arena.player_sprite.texture = load(str(fighter.idle_animation))
		arena.player_sprite.hframes = 4
		arena.player_sprite.frame = 0
		arena.player_attack_flash = 0.0
		arena.player_hit_flash = 0.0
		arena.player_special_pending = false
		for state in ["jump", "fall", "landing"]:
			match state:
				"jump":
					arena.player_air_height = jump_peak * 0.85
					arena.player_jump_velocity = 200.0
					arena.player_landing_timer = 0.0
				"fall":
					arena.player_air_height = jump_peak * 0.2
					arena.player_jump_velocity = -200.0
					arena.player_landing_timer = 0.0
				"landing":
					arena.player_air_height = 0.0
					arena.player_jump_velocity = 0.0
					arena.player_landing_timer = 0.12
			arena._process(0.0)
			var before := str(arena._simulation_state_hash())
			adapter._process(0.0)
			assert(str(arena._simulation_state_hash()) == before, "%s %s presentation must not alter simulation hash" % [fighter.id, state])
			signatures[state]["%s|%s|%.3f" % [str(arena.player_sprite.scale), str(arena.player_sprite.position), arena.player_sprite.rotation]] = true
	for state in signatures:
		assert(signatures[state].size() == 4, "%s pose must differ across all four animal species" % state)
	print("arena_airborne_visual_smoke: PASS (four species-specific jump/fall/landing poses; simulation hash unchanged)")
	current_scene = null
	arena.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0)
