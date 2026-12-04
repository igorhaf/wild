extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var trial = load("res://scenes/minigames/precision_trial.tscn").instantiate()
	trial.profile_path = "user://precision_trial_smoke_profile.json"
	trial.inventory_path = "user://precision_trial_smoke_inventory.json"
	trial.record_path = "user://precision_trial_smoke_records.json"
	root.get_node("GameState").selected_creature_id = "ember_fox"
	root.add_child(trial)
	await process_frame
	assert(trial.animal_sprite.texture.resource_path.ends_with("ember_fox.png"), "precision trial should use the selected animal")
	assert(trial.ROUND_SECONDS[0] > trial.ROUND_SECONDS[1] and trial.HIT_RADIUS[0] > trial.HIT_RADIUS[2], "difficulty should adjust time and hit tolerance")
	var first_target: Vector2 = trial.target_position(0)
	trial.elapsed = 1.0
	assert(trial.target_position(0) != first_target, "seed targets should move over the course of the round")
	trial.elapsed = 0.0
	trial.difficulty = 0
	trial.start_trial()
	for index in trial.TARGETS_TO_WIN:
		assert(trial._attempt_shot(trial.target_position(index)), "aiming at the current seed target should hit")
	assert(trial.finished and trial.won and trial.hits == trial.TARGETS_TO_WIN, "eight successful throws should win the challenge")
	assert(trial.score >= 800 and trial.best_accuracy == 1.0, "precise hits should score and save perfect accuracy")
	var progress: Dictionary = trial.profile_store.get_progress("ember_fox").duplicate(true)
	var balance: int = trial.inventory.balance()
	trial._finish_trial(true)
	assert(trial.profile_store.get_progress("ember_fox").xp_total == progress.xp_total and trial.inventory.balance() == balance, "the daily reward claim should be idempotent")
	trial._reset_trial()
	trial.start_trial()
	trial.shots = trial.MAX_SHOTS - 1
	assert(not trial._attempt_shot(Vector2(-100.0, -100.0)), "an inaccurate throw should miss")
	assert(trial.finished and not trial.won and trial.shots == trial.MAX_SHOTS, "sixteen throws without eight hits should lose")
	trial._reset_trial()
	assert(not trial.started and trial.shots == 0 and trial.hits == 0, "R should reset the challenge for replay")
	print("precision_trial_smoke: PASS (animal, aim, moving targets, difficulty, score, win/loss, record, rewards and replay)")
	trial.queue_free()
	await process_frame
	for suffix in ["profile.json", "profile.json.tmp", "inventory.json", "inventory.json.tmp", "records.json"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://precision_trial_smoke_%s" % suffix))
	root.get_node("GameState").selected_creature_id = "ember_fox"
	trial = null
	quit(0)
