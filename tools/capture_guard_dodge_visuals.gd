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
	var state_names := ["guard", "dodge"]
	for index in range(arena.arena_roster.size()):
		arena.player_species_index = index
		arena.rival_team[0].fighter_index = index
		var fighter: Dictionary = arena._current_fighter()
		arena.player_sprite.texture = load(str(fighter.idle_animation))
		arena.player_sprite.hframes = 4
		arena.player_sprite.frame = 0
		arena.rival_sprite.texture = load(str(fighter.idle_animation))
		arena.rival_sprite.hframes = 4
		arena.rival_sprite.frame = 0
		for state_name in state_names:
			arena.player_guarding = state_name == "guard"
			arena.rival_guarding = state_name == "guard"
			arena.player_dash_animation_timer = 0.18 if state_name == "dodge" else 0.0
			arena.player_dash_animation_elapsed = 0.09 if state_name == "dodge" else 0.0
			arena.rival_team[0].dash_animation_remaining = 0.18 if state_name == "dodge" else 0.0
			arena.rival_team[0].dash_elapsed = 0.09 if state_name == "dodge" else 0.0
			arena._process(0.0)
			adapter._process(0.0)
			await process_frame
			var output := ProjectSettings.globalize_path("res://.agent/evidence/arena-%s-%s-1280x720.png" % [fighter.id, state_name])
			if root.get_texture().get_image().save_png(output) != OK:
				push_error("could not save %s visual capture for %s" % [state_name, fighter.id])
				arena.queue_free()
				await process_frame
				quit(1)
				return
	print("capture_guard_dodge_visuals: PASS (eight 1280x720 OpenGL captures)")
	arena.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0)
