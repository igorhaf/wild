extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	current_scene = arena
	await process_frame
	await process_frame
	arena.set_physics_process(false)
	var adapter: Node = arena.get_node("AttackAnimationVisuals")
	var expected_specials := {
		"ember_fox": "ember-fox-fireburst-special-strip-v1.png",
		"moss_badger": "moss-badger-rootwave-special-strip-v1.png",
		"river_otter": "river-otter-water-ring-special-strip-v1.png",
		"amber_beetle": "amber-beetle-amber-pulse-special-strip-v1.png",
	}
	for species_index in range(arena.arena_roster.size()):
		arena.player_species_index = species_index
		arena.rival_team[0].fighter_index = species_index
		var fighter: Dictionary = arena._current_fighter()
		var species_id := str(fighter.id)
		var idle_path := str(fighter.idle_animation)
		arena.player_attack_flash = 0.4
		arena.player_attack_elapsed = 0.16
		arena.player_special_pending = true
		arena.player_special_duration = 0.76
		arena.player_special_windup = 0.24
		arena.player_special_impact = 0.09
		arena.player_special_elapsed = 0.0
		var state_before_visual := str(arena._simulation_state_hash())
		adapter._process(0.0)
		assert(str(arena._simulation_state_hash()) == state_before_visual, "%s special visual selection must not mutate deterministic combat state" % species_id)
		assert(str(arena.player_sprite.texture.resource_path).ends_with(str(expected_specials[species_id])), "%s special must take presentation priority over basic attack" % species_id)
		assert(arena.player_sprite.hframes == 4 and arena.player_sprite.frame == 0, "%s special charge should show frame 0" % species_id)
		arena.player_special_elapsed = 0.20
		state_before_visual = str(arena._simulation_state_hash())
		adapter._process(0.0)
		assert(str(arena._simulation_state_hash()) == state_before_visual, "%s special preparation frame must not mutate combat state" % species_id)
		assert(arena.player_sprite.frame == 1, "%s special release preparation should show frame 1" % species_id)
		arena.player_special_elapsed = 0.30
		state_before_visual = str(arena._simulation_state_hash())
		adapter._process(0.0)
		assert(str(arena._simulation_state_hash()) == state_before_visual, "%s special impact frame must not mutate combat state" % species_id)
		assert(arena.player_sprite.frame == 2, "%s special impact should show frame 2" % species_id)
		arena.player_special_elapsed = 0.50
		state_before_visual = str(arena._simulation_state_hash())
		adapter._process(0.0)
		assert(str(arena._simulation_state_hash()) == state_before_visual, "%s special recovery frame must not mutate combat state" % species_id)
		assert(arena.player_sprite.frame == 3, "%s special recovery should show frame 3" % species_id)
		arena.player_special_pending = false
		arena.player_attack_flash = 0.0
		adapter._process(0.0)
		assert(str(arena.player_sprite.texture.resource_path) == idle_path and arena.player_sprite.hframes == 4, "%s should restore its idle strip after special" % species_id)
		arena.rival_special_pending = true
		arena.rival_special_elapsed = 0.30
		state_before_visual = str(arena._simulation_state_hash())
		adapter._process(0.0)
		assert(str(arena._simulation_state_hash()) == state_before_visual, "%s rival special impact frame must not mutate combat state" % species_id)
		assert(str(arena.rival_sprite.texture.resource_path).ends_with(str(expected_specials[species_id])), "%s rival special should select its own strip" % species_id)
		assert(arena.rival_sprite.frame == 2, "%s rival special impact should show frame 2" % species_id)
		arena.rival_special_pending = false
		adapter._process(0.0)
	print("arena_special_visual_smoke: PASS (four species-specific special strips, charge/release/impact/recovery, player and rival selection, idle restore, unchanged simulation hashes)")
	current_scene = null
	arena.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0)
