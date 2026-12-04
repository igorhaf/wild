extends SceneTree


func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://idle_roster_capture_profile.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	root.add_child(arena)
	await process_frame
	for index in arena.arena_roster.size():
		arena.player_species_index = index
		arena.player_is_evolved = false
		arena._update_player_appearance()
		arena.player_is_moving = false
		arena.player_animation_state = 0
		arena.player_animation_time = 0.24
		arena._update_fighter_animation(arena.player, arena.player_sprite, 0.0, 0.0)
		arena.queue_redraw()
		await process_frame
		await create_timer(0.12).timeout
		var fighter_id: String = str(arena.arena_roster[index].id)
		var output_path := ProjectSettings.globalize_path("res://.agent/evidence/arena-%s-idle-1280x720.png" % fighter_id)
		assert(root.get_texture().get_image().save_png(output_path) == OK, "could not save idle roster capture")
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena = null
	quit(0)
