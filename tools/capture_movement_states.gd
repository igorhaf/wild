extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://movement_state_capture_profile.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	var states := [
		{"name":"run", "height":0.0, "velocity":0.0, "run":true},
		{"name":"jump", "height":62.0, "velocity":88.0, "run":false},
		{"name":"fall", "height":42.0, "velocity":-118.0, "run":false},
		{"name":"counter", "height":0.0, "velocity":0.0, "run":false}
	]
	for state in states:
		arena.player_is_moving = true
		arena.player_is_running = bool(state.run)
		arena.player_air_height = float(state.height)
		arena.player_jump_velocity = float(state.velocity)
		arena.player_guarding = false
		arena.counter_attack_flash = 0.24 if state.name == "counter" else 0.0
		arena.player_animation_state = arena.FighterAnim.IDLE
		arena.player_animation_time = 0.2
		arena._update_fighter_animation(arena.player, arena.player_sprite, 0.0, 0.0)
		arena.queue_redraw()
		await process_frame
		var output_path := ProjectSettings.globalize_path("res://.agent/evidence/arena-fox-%s-1280x720.png" % str(state.name))
		assert(root.get_texture().get_image().save_png(output_path) == OK, "could not save movement state capture")
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	quit(0)
