extends SceneTree

const ArenaScene = preload("res://scenes/network_arena.tscn")


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var scene = ArenaScene.instantiate()
	scene.set_meta("suppress_server_autostart", true)
	root.add_child(scene)
	current_scene = scene
	await process_frame
	await process_frame
	scene.network_client.state = "ready"
	var snapshot := {
		"rules_version": "arena-duel-authority-v1",
		"seed": "00c0ffee1234abcd",
		"tick": 42,
		"status": "running",
		"input_ids": [12, 11],
		"state_hash": "a".repeat(64),
		"fighters": [
			{"slot": 0, "creature_id": "ember_fox", "x": 220000, "y": 258000, "hp": 83, "energy": 84000, "facing": 1, "input_id": 12, "guarding": false, "dash_ticks": 0, "dash_cooldown_ticks": 0, "invulnerability_ticks": 0, "attack_cooldown_ticks": 0, "special_cooldown_ticks": 0, "energy_remainder": 0},
			{"slot": 1, "creature_id": "moss_badger", "x": 420000, "y": 286000, "hp": 67, "energy": 71000, "facing": -1, "input_id": 11, "guarding": false, "dash_ticks": 0, "dash_cooldown_ticks": 0, "invulnerability_ticks": 0, "attack_cooldown_ticks": 0, "special_cooldown_ticks": 0, "energy_remainder": 0},
		],
	}
	scene._on_network_event({"version": 3, "kind": 13, "payload": {"rules_version": "arena-duel-authority-v1", "player_slot": 0, "snapshot": snapshot}})
	scene._on_network_event({"version": 3, "kind": 15, "payload": snapshot})
	for _frame in 4:
		await process_frame
	var output := OS.get_environment("ANIMA_WILDS_CAPTURE_PATH")
	if output.is_empty():
		output = ProjectSettings.globalize_path("res://.agent/evidence/network-arena-scene-1280x720.png")
	var image := root.get_texture().get_image()
	if image.save_png(output) != OK:
		push_error("capture_network_arena: could not save capture to " + output)
		quit(1)
		return
	print("capture_network_arena: PASS (offline composition preview with authoritative animal snapshot, %s)" % output)
	scene.network_client.close()
	quit(0)
