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
	var states := ["jump", "fall", "landing"]
	for index in range(arena.arena_roster.size()):
		arena.player_species_index = index
		var fighter: Dictionary = arena._current_fighter()
		var jump_profile: Dictionary = fighter.jump_profile
		var jump_peak: float = float(jump_profile.velocity) * float(jump_profile.velocity) / (2.0 * float(jump_profile.gravity))
		arena.player_sprite.texture = load(str(fighter.idle_animation))
		arena.player_sprite.hframes = 4
		arena.player_sprite.frame = 0
		for state in states:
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
			adapter._process(0.0)
			await process_frame
			var output := ProjectSettings.globalize_path("res://.agent/evidence/arena-%s-%s-1280x720.png" % [fighter.id, state])
			if root.get_texture().get_image().save_png(output) != OK:
				push_error("could not save %s visual capture for %s" % [state, fighter.id])
				arena.queue_free()
				await process_frame
				quit(1)
				return
	print("capture_airborne_visuals: PASS (twelve 1280x720 OpenGL captures)")
	current_scene = null
	arena.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0)
