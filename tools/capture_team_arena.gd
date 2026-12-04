extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://team_arena_capture_profile.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	arena.player.position = Vector2(190.0, 270.0)
	arena.rival.position = Vector2(470.0, 270.0)
	arena._update_hud()
	arena.queue_redraw()
	await process_frame
	var output_path := ProjectSettings.globalize_path("res://.agent/evidence/arena-team-2v2-1280x720.png")
	assert(root.get_texture().get_image().save_png(output_path) == OK, "could not save team arena capture")
	arena._set_arena_team_size(4)
	await process_frame
	var four_v_four_path := ProjectSettings.globalize_path("res://.agent/evidence/arena-team-4v4-1280x720.png")
	assert(root.get_texture().get_image().save_png(four_v_four_path) == OK, "could not save 4v4 arena capture")
	arena._set_free_for_all()
	await process_frame
	var ffa_path := ProjectSettings.globalize_path("res://.agent/evidence/arena-free-for-all-1280x720.png")
	assert(root.get_texture().get_image().save_png(ffa_path) == OK, "could not save FFA arena capture")
	arena._set_survival_mode()
	await process_frame
	var survival_path := ProjectSettings.globalize_path("res://.agent/evidence/arena-survival-wave-1-1280x720.png")
	assert(root.get_texture().get_image().save_png(survival_path) == OK, "could not save survival arena capture")
	arena._set_boss_challenge_mode()
	arena.player.position = Vector2(245.0, 285.0)
	arena.rival.position = Vector2(455.0, 285.0)
	arena.boss_attack_cooldown = 0.0
	arena._update_boss_rival(arena.COMBAT_TICK_DELTA)
	arena._update_hud()
	arena.queue_redraw()
	await process_frame
	var boss_path := ProjectSettings.globalize_path("res://.agent/evidence/arena-boss-crowned-rootback-phase-1-1280x720.png")
	assert(root.get_texture().get_image().save_png(boss_path) == OK, "could not save boss challenge capture")
	arena._set_free_training_mode()
	arena.player.position = Vector2(195.0, 285.0)
	arena.rival.position = Vector2(330.0, 285.0)
	arena.training_damage_total = 428.0
	arena.training_best_combo = 3
	arena._update_hud()
	arena.queue_redraw()
	await process_frame
	var training_path := ProjectSettings.globalize_path("res://.agent/evidence/arena-free-training-1280x720.png")
	assert(root.get_texture().get_image().save_png(training_path) == OK, "could not save free training capture")
	arena._set_boss_challenge_mode(true)
	arena.player.position = Vector2(155.0, 285.0)
	arena.player_team[1].node.position = Vector2(385.0, 285.0)
	arena.rival.position = Vector2(475.0, 294.0)
	arena.boss_attack_cooldown = 0.0
	arena._update_boss_rival(arena.COMBAT_TICK_DELTA)
	arena._update_hud()
	arena.queue_redraw()
	await process_frame
	var cooperative_path := ProjectSettings.globalize_path("res://.agent/evidence/arena-coop-boss-1280x720.png")
	assert(root.get_texture().get_image().save_png(cooperative_path) == OK, "could not save cooperative boss capture")
	arena._set_ai_only_mode()
	arena.player.position = Vector2(225.0, 285.0)
	arena.rival.position = Vector2(415.0, 285.0)
	arena._update_hud()
	arena.queue_redraw()
	await process_frame
	var ai_only_path := ProjectSettings.globalize_path("res://.agent/evidence/arena-ai-only-1280x720.png")
	assert(root.get_texture().get_image().save_png(ai_only_path) == OK, "could not save AI-only arena capture")
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	quit(0)
