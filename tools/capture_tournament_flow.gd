extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://tournament_capture_profile.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	arena.set_process(false)
	arena.set_physics_process(false)
	root.add_child(arena)
	arena.set_process(false)
	arena.set_physics_process(false)
	await process_frame
	arena._start_local_tournament()
	assert(arena.tournament_active and arena.tournament_current_match_id == "R1-M1", "tournament capture should show an active human semifinal")
	arena._update_hud()
	arena.queue_redraw()
	await process_frame
	var record_path: String = arena.tournament_record_path
	var output_path := ProjectSettings.globalize_path("res://.agent/evidence/arena-tournament-semifinal-1280x720.png")
	assert(root.get_texture().get_image().save_png(output_path) == OK, "could not save tournament semifinal capture")
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(record_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	quit(0)
