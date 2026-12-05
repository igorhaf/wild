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
	var expected_attacks := [
		"ember-fox-bite-attack-strip-v1.png",
		"moss-badger-shoulder-ram-strip-v1.png",
		"river-otter-water-tail-sweep-strip-v1.png",
		"amber-beetle-horn-thrust-strip-v1.png",
	]
	for species_index in range(arena.arena_roster.size()):
		arena.player_species_index = species_index
		var fighter: Dictionary = arena._current_fighter()
		var species_id := str(fighter.id)
		arena.player_attack_duration = 0.4
		arena.player_attack_windup = 0.1
		arena.player_attack_impact = 0.1
		arena.player_attack_elapsed = 0.16
		arena.player_attack_flash = 0.4
		arena._update_hud()
		adapter._process(0.0)
		await process_frame
		await process_frame
		if not str(arena.player_sprite.texture.resource_path).ends_with(str(expected_attacks[species_index])) or arena.player_sprite.frame != 2:
			push_error("runtime attack capture did not select impact frame for %s" % species_id)
			arena.queue_free()
			await process_frame
			quit(1)
			return
		var output := ProjectSettings.globalize_path("res://.agent/evidence/arena-%s-attack-impact-1280x720.png" % species_id)
		if root.get_texture().get_image().save_png(output) != OK:
			push_error("could not save runtime attack capture for %s" % species_id)
			arena.queue_free()
			await process_frame
			quit(1)
			return
		arena.player_attack_flash = 0.0
		adapter._process(0.0)
	print("capture_roster_species_attack_visuals: PASS (four OpenGL runtime attack impact captures)")
	arena.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0)
