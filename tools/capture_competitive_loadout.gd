extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://competitive_loadout_capture_profile.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	arena.telemetry_enabled = false
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	arena.ui.get_node("CompetitiveTrialButton").pressed.emit()
	await process_frame
	await process_frame
	var output_path := ProjectSettings.globalize_path("res://.agent/evidence/arena-competitive-loadout-1280x720.png")
	assert(root.get_texture().get_image().save_png(output_path) == OK, "could not save competitive loadout capture")
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.boss_audio_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	quit(0)
