extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	current_scene = arena
	await process_frame
	arena.set_physics_process(false)
	var adapter: Node = arena.get_node("AttackAnimationVisuals")
	for species_index in range(arena.arena_roster.size()):
		arena.player_species_index = species_index
		arena.player_attack_flash = 0.0
		arena.player_special_pending = true
		arena.player_special_duration = 0.76
		arena.player_special_windup = 0.24
		arena.player_special_impact = 0.09
		arena.player_special_elapsed = 0.30
		arena._update_hud()
		adapter._process(0.0)
		await process_frame
		await process_frame
		var species_id := str(arena._current_fighter().id)
		var expected := str(adapter.SPECIES_SPECIAL_STRIPS[species_id].resource_path).get_file()
		if str(arena.player_sprite.texture.resource_path).get_file() != expected or arena.player_sprite.frame != 2:
			push_error("special visual capture did not select impact frame for %s" % species_id)
			arena.queue_free()
			await process_frame
			quit(1)
			return
		var output := ProjectSettings.globalize_path("res://.agent/evidence/arena-%s-special-impact-1280x720.png" % species_id)
		if root.get_texture().get_image().save_png(output) != OK:
			push_error("could not save special impact capture for %s" % species_id)
			arena.queue_free()
			await process_frame
			quit(1)
			return
		arena.player_special_pending = false
		adapter._process(0.0)
	print("capture_roster_species_special_visuals: PASS (four OpenGL runtime special impact captures)")
	arena.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0)
