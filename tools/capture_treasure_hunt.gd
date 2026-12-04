extends SceneTree


func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	var hunt = load("res://scenes/minigames/treasure_hunt.tscn").instantiate()
	hunt.profile_path = "user://treasure_hunt_capture_profile.json"
	hunt.inventory_path = "user://treasure_hunt_capture_inventory.json"
	hunt.record_path = "user://treasure_hunt_capture_records.json"
	hunt.daily_seed = 20261204
	hunt.difficulty = 0
	root.add_child(hunt)
	await process_frame
	hunt.start_hunt()
	hunt.set_process(false)
	hunt.step_clock(14.0)
	hunt.move_to(hunt.cache_locations[0])
	assert(hunt._dig_nearby(), "the capture should reveal one nearby seed cache")
	assert(hunt.find_signal is AudioStreamPlayer and hunt.find_signal.playing, "windowed treasure hunt should play the discovery chime")
	hunt.move_to(hunt.cache_locations[0] + Vector2(32.0, 0.0))
	hunt.queue_redraw()
	await process_frame
	await process_frame
	var output := ProjectSettings.globalize_path("res://.agent/evidence/treasure-hunt-1280x720.png")
	assert(root.get_texture().get_image().save_png(output) == OK, "could not save treasure hunt capture")
	print("capture_treasure_hunt: PASS (animal explorer, proximity clue, discovered cache and chime)")
	hunt.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0)
