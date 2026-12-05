extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	current_scene = arena
	await process_frame
	assert(str(arena._current_fighter().id) == "ember_fox", "capture expects the default Ember Fox player")
	arena.set_physics_process(false)
	arena.set_process(false)
	arena.player_attack_duration = 0.4
	arena.player_attack_windup = 0.1
	arena.player_attack_impact = 0.1
	arena.player_attack_elapsed = 0.16
	arena.player_attack_flash = 0.4
	arena.get_node("AttackAnimationVisuals")._process(0.0)
	await process_frame
	await process_frame
	if arena.player_sprite.frame != 2:
		push_error("capture should show bite contact frame; got %d" % arena.player_sprite.frame)
		arena.queue_free()
		await process_frame
		quit(1)
		return
	var output := ProjectSettings.globalize_path("res://.agent/evidence/arena-ember-fox-bite-impact-1280x720.png")
	assert(root.get_texture().get_image().save_png(output) == OK, "could not save Ember Fox bite capture")
	print("capture_ember_fox_bite_attack: PASS (OpenGL runtime attack pose)")
	arena.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0)
