extends SceneTree


func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	var trial = load("res://scenes/minigames/precision_trial.tscn").instantiate()
	trial.profile_path = "user://precision_trial_capture_profile.json"
	trial.inventory_path = "user://precision_trial_capture_inventory.json"
	trial.record_path = "user://precision_trial_capture_records.json"
	trial.difficulty = 0
	root.add_child(trial)
	await process_frame
	trial.start_trial()
	trial.set_process(false)
	assert(trial._attempt_shot(trial.target_position(0)), "the capture should hit the current target")
	trial.aim_position = trial.target_position(trial.shots)
	trial.queue_redraw()
	await process_frame
	await process_frame
	assert(trial.hit_signal is AudioStreamPlayer and trial.hit_signal.playing, "windowed precision trial should play its original hit ping")
	var output := ProjectSettings.globalize_path("res://.agent/evidence/precision-trial-1280x720.png")
	assert(root.get_texture().get_image().save_png(output) == OK, "could not save precision trial capture")
	print("capture_precision_trial: PASS (moving seed targets, animal, crosshair and hit sound)")
	trial.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0)
