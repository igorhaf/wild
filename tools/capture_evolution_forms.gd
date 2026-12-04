extends SceneTree


func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://evolution_capture_profile.json"
	arena.profile_path = profile_path
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	root.add_child(arena)
	await process_frame
	await create_timer(0.25).timeout
	for entry in [
		{"index": 0, "file": "arena-cindercrest-1280x720.png"},
		{"index": 1, "file": "arena-bramblefort-1280x720.png"},
	]:
		arena.player_species_index = entry.index
		arena.player_is_evolved = true
		arena._update_player_appearance()
		arena.queue_redraw()
		await process_frame
		await create_timer(0.08).timeout
		var output_path := ProjectSettings.globalize_path("res://.agent/evidence/%s" % entry.file)
		var error := root.get_texture().get_image().save_png(output_path)
		assert(error == OK, "could not save evolved form capture")
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena = null
	quit(0)
