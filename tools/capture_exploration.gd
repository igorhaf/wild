extends SceneTree


func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	var scene = load("res://scenes/exploration.tscn").instantiate()
	var profile_path := "user://exploration_capture_profile.json"
	scene.profile_path = profile_path
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	root.add_child(scene)
	await process_frame
	scene.player.position = Vector2(0.0, 0.0)
	scene.npc.position = Vector2(-160.0, 75.0)
	scene.queue_redraw()
	await process_frame
	await create_timer(0.2).timeout
	var output_path := ProjectSettings.globalize_path("res://.agent/evidence/exploration-mosslight-1280x720.png")
	assert(root.get_texture().get_image().save_png(output_path) == OK, "could not save exploration capture")
	scene.queue_free()
	await process_frame
	await create_timer(0.1).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	scene = null
	quit(0)
