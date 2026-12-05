extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://local_mixed_capture_profile.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	arena._toggle_local_duel_mode()
	arena._toggle_local_duel_mode()
	arena.player.position = Vector2(220.0, 276.0)
	arena.rival.position = Vector2(420.0, 276.0)
	arena.player_team[1].node.position = Vector2(132.0, 230.0)
	arena.rival_team[1].node.position = Vector2(508.0, 230.0)
	arena._update_hud()
	arena.queue_redraw()
	await process_frame
	await process_frame
	var output_path := ProjectSettings.globalize_path("res://.agent/evidence/arena-local-mixed-teams-1280x720.png")
	assert(root.get_texture().get_image().save_png(output_path) == OK, "could not save local mixed-team arena capture")
	print("capture_local_mixed_arena: PASS (local mixed 2v2 at the game viewport resolution)")
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	root.get_node("AudioSettings").stop_music_track()
	root.get_node("AudioSettings").stop_ambience_track()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	quit(0)
