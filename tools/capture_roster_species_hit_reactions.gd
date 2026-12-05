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
		arena.player_special_pending = false
		arena.player_hit_flash = 0.18
		arena.player_hit_elapsed = 0.10
		arena._update_hud()
		adapter._process(0.0)
		await process_frame
		await process_frame
		var species_id := str(arena._current_fighter().id)
		var expected := str(adapter.SPECIES_HIT_STRIPS[species_id].resource_path).get_file()
		if str(arena.player_sprite.texture.resource_path).get_file() != expected or arena.player_sprite.frame != 2:
			push_error("hit reaction capture did not select recoil frame for %s" % species_id)
			current_scene = null
			arena.queue_free()
			await process_frame
			quit(1)
			return
		var output := ProjectSettings.globalize_path("res://.agent/evidence/arena-%s-hit-reaction-1280x720.png" % species_id)
		if root.get_texture().get_image().save_png(output) != OK:
			push_error("could not save hit reaction capture for %s" % species_id)
			current_scene = null
			arena.queue_free()
			await process_frame
			quit(1)
			return
	print("capture_roster_species_hit_reactions: PASS (four OpenGL runtime hit-reaction captures)")
	current_scene = null
	arena.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0)
