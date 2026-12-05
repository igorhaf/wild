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
	var expected_hits := {
		"ember_fox": "ember-fox-hit-reaction-strip-v1.png",
		"moss_badger": "moss-badger-hit-reaction-strip-v1.png",
		"river_otter": "river-otter-hit-reaction-strip-v1.png",
		"amber_beetle": "amber-beetle-hit-reaction-strip-v1.png",
	}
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
		arena.player_attack_flash = 0.35
		arena.player_special_pending = true
		arena.player_special_duration = 0.76
		arena.player_special_windup = 0.24
		arena.player_special_impact = 0.09
		arena.player_hit_flash = 0.18
		arena.player_hit_elapsed = 0.0
		var hash_before_visual := str(arena._simulation_state_hash())
		adapter._process(0.0)
		assert(str(arena.player_sprite.texture.resource_path).ends_with(str(expected_hits[species_id])), "%s hit reaction should override attack and special" % species_id)
		assert(arena.player_sprite.frame == 0 and arena.player_sprite.hframes == 4, "%s initial recoil frame should be selected" % species_id)
		assert(str(arena._simulation_state_hash()) == hash_before_visual, "%s hit presentation must not mutate combat state" % species_id)
		for frame_data in [[0.05, 1], [0.10, 2], [0.15, 3]]:
			arena.player_hit_elapsed = float(frame_data[0])
			hash_before_visual = str(arena._simulation_state_hash())
			adapter._process(0.0)
			assert(arena.player_sprite.frame == int(frame_data[1]), "%s hit reaction should progress through frame %d" % [species_id, int(frame_data[1])])
			assert(str(arena._simulation_state_hash()) == hash_before_visual, "%s hit frame selection must not mutate combat state" % species_id)
		arena.player_hit_flash = 0.0
		adapter._process(0.0)
		assert(str(arena.player_sprite.texture.resource_path).ends_with(str(expected_specials[species_id])), "%s special should resume after hit flash" % species_id)
		arena.player_special_pending = false
		arena.player_attack_flash = 0.0
		adapter._process(0.0)
		assert(str(arena.player_sprite.texture.resource_path) == idle_path, "%s idle should restore after reactions end" % species_id)
		arena.rival_attack_flash = 0.35
		arena.rival_special_pending = true
		arena.rival_special_duration = 0.76
		arena.rival_hit_flash = 0.18
		arena.rival_hit_elapsed = 0.10
		hash_before_visual = str(arena._simulation_state_hash())
		adapter._process(0.0)
		assert(str(arena.rival_sprite.texture.resource_path).ends_with(str(expected_hits[species_id])), "%s rival hit should select its own reaction strip" % species_id)
		assert(arena.rival_sprite.frame == 2, "%s rival hit should select its impact-recoil frame" % species_id)
		assert(str(arena._simulation_state_hash()) == hash_before_visual, "%s rival reaction presentation must not mutate combat state" % species_id)
		arena.rival_hit_flash = 0.0
		arena.rival_special_pending = false
		arena.rival_attack_flash = 0.0
		adapter._process(0.0)
	print("arena_hit_reaction_visual_smoke: PASS (four animal hit strips, four timed frames, player/rival priority, recovery and hash isolation)")
	current_scene = null
	arena.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0)
