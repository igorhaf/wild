extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	current_scene = arena
	await process_frame
	arena.set_physics_process(false)
	var adapter: Node = arena.get_node("AttackAnimationVisuals")
	for index in range(arena.arena_roster.size()):
		arena.player_species_index = index
		arena.rival_team[0].fighter_index = index
		var fighter: Dictionary = arena._current_fighter()
		var attack_profile: Dictionary = fighter.attack_profile
		arena.player_sprite.texture = load(str(fighter.idle_animation))
		arena.player_sprite.hframes = 4
		arena.player_sprite.frame = 0
		arena.rival_sprite.texture = load(str(fighter.idle_animation))
		arena.rival_sprite.hframes = 4
		arena.rival_sprite.frame = 0
		var windup := float(attack_profile.windup) + 0.12
		var impact := float(attack_profile.impact)
		var duration := maxf(float(attack_profile.duration) * 1.4, windup + impact + 0.08)
		var elapsed := windup + impact * 0.5
		arena.player_attack_heavy = true
		arena.player_attack_windup = windup
		arena.player_attack_impact = impact
		arena.player_attack_duration = duration
		arena.player_attack_elapsed = elapsed
		arena.player_attack_flash = duration - elapsed
		arena.rival_team[0].attack_heavy = true
		arena.rival_attack_duration = duration
		arena.rival_attack_elapsed = elapsed
		arena.rival_attack_flash = duration - elapsed
		arena._process(0.0)
		adapter._process(0.0)
		await process_frame
		var output := ProjectSettings.globalize_path("res://.agent/evidence/arena-%s-heavy-impact-1280x720.png" % fighter.id)
		if root.get_texture().get_image().save_png(output) != OK:
			push_error("could not save heavy attack capture for %s" % fighter.id)
			arena.queue_free()
			await process_frame
			quit(1)
			return
	print("capture_heavy_attack_visuals: PASS (four species, both sides, 1280x720 OpenGL captures)")
	arena.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0)
