extends SceneTree


func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	var race = load("res://scenes/minigames/ground_race.tscn").instantiate()
	race.profile_path = "user://ground_race_capture_profile.json"
	race.inventory_path = "user://ground_race_capture_inventory.json"
	race.record_path = "user://ground_race_capture_records.json"
	race.difficulty = 1
	root.add_child(race)
	await process_frame
	race.start_race()
	assert(race.start_signal is AudioStreamPlayer and race.start_signal.playing, "windowed ground race should play its original start signal")
	race.set_process(false)
	for index in 90:
		race.step_race(0.1, 0, index % 3 == 0, index % 29 == 0)
	race.queue_redraw()
	await process_frame
	await process_frame
	var output := ProjectSettings.globalize_path("res://.agent/evidence/ground-race-1280x720.png")
	assert(root.get_texture().get_image().save_png(output) == OK, "could not save ground race capture")
	print("capture_ground_race: PASS (animal racers, course HUD and start audio playback)")
	race.queue_free()
	await process_frame
	await create_timer(0.15).timeout
	quit(0)
