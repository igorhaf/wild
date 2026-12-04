extends SceneTree


func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://combat_phase_capture_profile.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.player_facing = 1.0
	var attack_profile: Dictionary = arena._current_fighter().attack_profile
	var impact_end := float(attack_profile.windup) + float(attack_profile.impact)
	var phases := [
		{"name":"anticipation", "elapsed":float(attack_profile.windup) * 0.72, "kind":"attack"},
		{"name":"impact", "elapsed":float(attack_profile.windup), "kind":"attack"},
		{"name":"recovery", "elapsed":impact_end + (float(attack_profile.duration) - impact_end) * 0.48, "kind":"attack"},
		{"name":"dash-load", "elapsed":0.02, "kind":"dash"},
		{"name":"dash-burst", "elapsed":0.08, "kind":"dash"},
		{"name":"hit-recoil", "elapsed":0.0, "kind":"hit"},
		{"name":"heavy-impact", "elapsed":float(attack_profile.windup) + 0.12, "kind":"heavy"},
		{"name":"guard", "elapsed":0.0, "kind":"guard"},
		{"name":"strike-up", "elapsed":float(attack_profile.windup), "kind":"directional", "vertical":-1},
		{"name":"strike-down", "elapsed":float(attack_profile.windup), "kind":"directional", "vertical":1},
		{"name":"special-charge", "elapsed":0.16, "kind":"special"},
		{"name":"special-impact", "elapsed":0.24, "kind":"special"},
		{"name":"special-recovery", "elapsed":0.52, "kind":"special"},
		{"name":"combo-two", "elapsed":0.16, "kind":"combo", "step":1},
		{"name":"combo-three", "elapsed":0.16, "kind":"combo", "step":2}
	]
	for phase in phases:
		arena.player_attack_flash = 0.0
		arena.player_dash_animation_timer = 0.0
		arena.player_hit_flash = 0.0
		arena.player_attack_heavy = false
		arena.player_attack_vertical_direction = 0
		arena.player_guarding = false
		arena.special_flash = 0.0
		arena.player_special_pending = false
		match phase.kind:
			"attack":
				arena.player_attack_duration = float(attack_profile.duration)
				arena.player_attack_elapsed = phase.elapsed
				arena.player_attack_flash = arena.player_attack_duration - arena.player_attack_elapsed
			"dash":
				if str(phase.name) == "dash-burst":
					arena.player_dash_animation_timer = 0.18
					arena.player_dash_animation_elapsed = 0.0
					arena.player_dash_direction = Vector2.RIGHT
					arena.player_dash_move_pending = true
					arena._tick_player_dash_animation(0.04)
					arena.player_dash_animation_elapsed = float(phase.elapsed)
					arena.player_dash_animation_timer = 0.18 - float(phase.elapsed)
				else:
					arena.player_dash_animation_timer = 0.18 - float(phase.elapsed)
					arena.player_dash_animation_elapsed = float(phase.elapsed)
			"hit":
				arena.player_hit_flash = 0.18
				arena.player_hit_elapsed = 0.0
			"heavy":
				arena.player_attack_heavy = true
				arena.player_attack_windup = float(attack_profile.windup) + 0.12
				arena.player_attack_impact = float(attack_profile.impact) + 0.03
				arena.player_attack_duration = maxf(float(attack_profile.duration) * 1.4, arena.player_attack_windup + arena.player_attack_impact + 0.08)
				arena.player_attack_elapsed = phase.elapsed
				arena.player_attack_flash = arena.player_attack_duration - arena.player_attack_elapsed
			"guard":
				arena.player_guarding = true
			"directional":
				arena.player_attack_vertical_direction = int(phase.vertical)
				arena.player_attack_windup = float(attack_profile.windup)
				arena.player_attack_impact = float(attack_profile.impact)
				arena.player_attack_duration = float(attack_profile.duration)
				arena.player_attack_elapsed = phase.elapsed
				arena.player_attack_flash = arena.player_attack_duration - arena.player_attack_elapsed
			"special":
				arena.player_special_windup = 0.24
				arena.player_special_impact = 0.09
				arena.player_special_duration = 0.76
				arena.player_special_elapsed = phase.elapsed
				arena.player_special_pending = true
				arena.special_flash = arena.player_special_duration - arena.player_special_elapsed
			"combo":
				arena.player.position = Vector2(280.0, 270.0)
				arena.rival.position = Vector2(375.0, 270.0)
				arena.player_attack_duration = float(attack_profile.duration)
				arena.player_attack_windup = float(attack_profile.windup)
				arena.player_attack_impact = float(attack_profile.impact)
				arena.player_attack_elapsed = phase.elapsed
				arena.player_attack_flash = arena.player_attack_duration - phase.elapsed
				arena.player_attack_resolved = true
				arena.player_attack_connected = true
				arena.player_combo_step = int(phase.step)
				arena.player_attack_damage_scale = float(arena._current_fighter().combo_profile.damage_scaling[arena.player_combo_step])
				arena._update_hud()
		arena._update_fighter_animation(arena.player, arena.player_sprite, 0.0, 0.0)
		arena.queue_redraw()
		await process_frame
		var file_name := "arena-fox-%s-1280x720.png" % str(phase.name)
		var output_path := ProjectSettings.globalize_path("res://.agent/evidence/%s" % file_name)
		assert(root.get_texture().get_image().save_png(output_path) == OK, "could not save combat phase capture")
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena = null
	quit(0)
