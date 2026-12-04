extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var race = load("res://scenes/minigames/ground_race.tscn").instantiate()
	race.profile_path = "user://ground_race_smoke_profile.json"
	race.inventory_path = "user://ground_race_smoke_inventory.json"
	race.record_path = "user://ground_race_smoke_records.json"
	root.get_node("GameState").selected_creature_id = "moss_badger"
	root.add_child(race)
	await process_frame
	assert(race.selected_creature_id == "moss_badger", "race should use the creature selected in exploration")
	assert(race.player_sprite.texture.resource_path.ends_with("moss_badger.png") and race.rival_sprite.texture.resource_path.ends_with("moss_badger.png"), "both racers should remain animal sprites")
	assert(race.RIVAL_SPEEDS[0] < race.RIVAL_SPEEDS[1] and race.RIVAL_SPEEDS[1] < race.RIVAL_SPEEDS[2], "difficulty should change rival pace")
	race.difficulty = 0
	race.best_time = race._load_best_time()
	race.lane = 1
	race.start_race()
	assert(race.race_started and not race.race_finished, "tutorial start should begin a race")
	var steps := 0
	while not race.race_finished and steps < 1000:
		race.step_race(0.1, 0, true, false)
		steps += 1
	assert(race.race_finished and race.player_won, "sprint pacing on Trail difficulty should finish ahead of the animal rival")
	assert(race.score >= 500 and race.elapsed > 0.0 and race.hits >= 0, "the finish should publish score, time and collision results")
	var profile_before: Dictionary = race.profile_store.get_progress("moss_badger").duplicate(true)
	var balance: int = race.inventory.balance()
	race._finish_race()
	assert(race.profile_store.get_progress("moss_badger").xp_total == profile_before.xp_total, "daily reward claims should prevent duplicate XP on the same race result")
	assert(race.inventory.balance() == balance, "daily reward claims should prevent duplicate currency")
	assert(race.best_time > 0.0, "a winning time should be stored locally")
	race._reset_race()
	assert(not race.race_started and not race.race_finished and race.player_distance == 0.0, "R should reset the course for replay")
	race.difficulty = 2
	race.start_race()
	race.rival_distance = race.FINISH_DISTANCE - 10.0
	race.step_race(0.1)
	assert(race.race_finished and not race.player_won, "a faster rival should produce a clear loss result")
	print("ground_race_smoke: PASS (animal racers, difficulty, win/loss, daily rewards, local record and replay)")
	race.queue_free()
	await process_frame
	for suffix in ["profile.json", "profile.json.tmp", "inventory.json", "inventory.json.tmp", "records.json"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://ground_race_smoke_%s" % suffix))
	root.get_node("GameState").selected_creature_id = "ember_fox"
	race = null
	quit(0)
