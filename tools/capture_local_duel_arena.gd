extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://local_duel_capture_profile.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	arena._toggle_local_duel_mode()
	arena.player.position = Vector2(238.0, 274.0)
	arena.rival.position = Vector2(402.0, 274.0)
	arena.rival_facing = -1.0
	arena._update_hud()
	arena.queue_redraw()
	await process_frame
	await process_frame
	var output_path := ProjectSettings.globalize_path("res://.agent/evidence/arena-local-duel-1280x720.png")
	assert(root.get_texture().get_image().save_png(output_path) == OK, "could not save local duel arena capture")
	print("capture_local_duel_arena: PASS (local P1/P2 mode at the game viewport resolution)")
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
