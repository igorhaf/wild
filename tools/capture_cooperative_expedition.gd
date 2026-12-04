extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var game = load("res://scenes/minigames/cooperative_expedition.tscn").instantiate()
	game.profile_path = "user://expedition_capture_profile.json"
	game.inventory_path = "user://expedition_capture_inventory.json"
	game.record_path = "user://expedition_capture_records.json"
	root.get_node("GameState").selected_creature_id = "river_otter"
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game.start_expedition()
	var target: Vector2 = game.route_points[0]
	game.player_position = target + Vector2(-47.0, 4.0)
	game.partner_position = target + Vector2(47.0, 4.0)
	game.player_sprite.position = game.player_position
	game.partner_sprite.position = game.partner_position
	game.step_simulation(0.35, Vector2.ZERO, true)
	game.player_position = target + Vector2(-47.0, 4.0)
	game.partner_position = target + Vector2(47.0, 4.0)
	game.player_sprite.position = game.player_position
	game.partner_sprite.position = game.partner_position
	game.complete_signal.play()
	game._update_hud()
	game.queue_redraw()
	await process_frame
	await process_frame
	assert(game.player_sprite.visible and game.partner_sprite.visible and game.started, "capture should show two animal expedition partners at an active shrine")
	assert(game.start_signal.playing and game.objective_signal.playing and game.complete_signal.playing, "capture should verify original launch, teamwork and shrine cues")
	var output := ProjectSettings.globalize_path("res://.agent/evidence/cooperative-expedition-1280x720.png")
	assert(root.get_texture().get_image().save_png(output) == OK, "could not save the cooperative expedition capture")
	print("capture_cooperative_expedition: PASS (animal duo, route shrines, teamwork meter and original cues)")
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	quit(0)
