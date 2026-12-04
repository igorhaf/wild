extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://impact_capture_profile.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	arena.rival.position = Vector2(375.0, 270.0)
	arena.player.position = Vector2(275.0, 270.0)
	arena.rival_stagger_meter = 23.0
	arena._damage_rival(13.0, 1.0, 0.18, "heavy")
	arena._update_fighter_animation(arena.rival, arena.rival_sprite, 0.0, 1.7)
	arena.queue_redraw()
	await process_frame
	var down_path := ProjectSettings.globalize_path("res://.agent/evidence/arena-badger-knocked-down-1280x720.png")
	assert(root.get_texture().get_image().save_png(down_path) == OK, "could not save knockdown capture")
	arena.rival_knockdown_timer = 0.0
	arena.rival_recovery_invulnerability_timer = float(arena.combat_tuning.knockdown.recovery_invulnerability)
	arena.rival_animation_state = arena.FighterAnim.KNOCKED_DOWN
	arena._update_fighter_animation(arena.rival, arena.rival_sprite, 0.0, 1.7)
	arena.queue_redraw()
	await process_frame
	var recovery_path := ProjectSettings.globalize_path("res://.agent/evidence/arena-badger-recovery-1280x720.png")
	assert(root.get_texture().get_image().save_png(recovery_path) == OK, "could not save recovery capture")
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	quit(0)
