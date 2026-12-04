extends SceneTree


func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://dual_species_capture_profile.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	root.add_child(arena)
	await process_frame
	arena.player_animation_state = 0
	arena.player_animation_time = 0.24
	arena._update_fighter_animation(arena.player, arena.player_sprite, 0.0, 0.0)
	await process_frame
	await create_timer(0.12).timeout
	var output_path := ProjectSettings.globalize_path("res://.agent/evidence/arena-dual-species-animation-1280x720.png")
	assert(root.get_texture().get_image().save_png(output_path) == OK, "could not save two-species animation capture")
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena = null
	quit(0)
