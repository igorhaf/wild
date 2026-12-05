extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	current_scene = arena
	await process_frame
	var adapter: Node = arena.get_node("AttackAnimationVisuals")
	var heavy_signatures: Dictionary = {}
	for index in range(arena.arena_roster.size()):
		arena.player_species_index = index
		arena.rival_team[0].fighter_index = index
		var fighter: Dictionary = arena._current_fighter()
		var species_id := str(fighter.id)
		arena.player_attack_flash = 0.6
		arena.player_attack_elapsed = 0.25
		arena.player_attack_duration = 0.6
		arena.player_attack_windup = 0.2
		arena.player_attack_impact = 0.1
		arena.player_attack_heavy = false
		arena.rival_attack_flash = 0.6
		arena.rival_attack_elapsed = 0.25
		arena.rival_attack_duration = 0.6
		arena.rival_team[0].attack_heavy = false
		arena._process(0.0)
		adapter._process(0.0)
		var light_player_scale: Vector2 = arena.player_sprite.scale
		var light_player_rotation: float = arena.player_sprite.rotation
		var light_rival_scale: Vector2 = arena.rival_sprite.scale
		var light_rival_rotation: float = arena.rival_sprite.rotation
		arena.player_attack_heavy = true
		arena.rival_team[0].attack_heavy = true
		arena._process(0.0)
		var before := str(arena._simulation_state_hash())
		adapter._process(0.0)
		assert(str(arena._simulation_state_hash()) == before, "%s heavy attack pose must not change simulation hash" % species_id)
		assert(not arena.player_sprite.scale.is_equal_approx(light_player_scale) or not is_equal_approx(arena.player_sprite.rotation, light_player_rotation), "%s heavy attack must visibly differ from its light attack pose on Blue" % species_id)
		assert(not arena.rival_sprite.scale.is_equal_approx(light_rival_scale) or not is_equal_approx(arena.rival_sprite.rotation, light_rival_rotation), "%s heavy attack must visibly differ from its light attack pose on Red" % species_id)
		heavy_signatures["%s|%.3f|%s|%s|%.3f" % [str(arena.player_sprite.scale), arena.player_sprite.rotation, str(arena.rival_sprite.scale), str(arena.rival_sprite.position), arena.rival_sprite.rotation]] = true
	assert(heavy_signatures.size() == 4, "heavy attack poses should differ by species")
	print("arena_heavy_attack_visual_smoke: PASS (species-specific heavy anticipation/impact/recovery on both sides; distinct from light; simulation hash unchanged)")
	current_scene = null
	arena.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0)
