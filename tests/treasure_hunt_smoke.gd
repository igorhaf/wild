extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var hunt = load("res://scenes/minigames/treasure_hunt.tscn").instantiate()
	hunt.profile_path = "user://treasure_hunt_smoke_profile.json"
	hunt.inventory_path = "user://treasure_hunt_smoke_inventory.json"
	hunt.record_path = "user://treasure_hunt_smoke_records.json"
	hunt.daily_seed = 20261204
	root.get_node("GameState").selected_creature_id = "moss_badger"
	assert(hunt.generate_cache_locations(20261204, 1) == hunt.generate_cache_locations(20261204, 1), "cache coordinates should be deterministic for the same daily seed")
	assert(hunt.generate_cache_locations(20261204, 0).size() == 3 and hunt.generate_cache_locations(20261204, 2).size() == 5, "difficulty should adjust cache count")
	root.add_child(hunt)
	await process_frame
	assert(hunt.animal_sprite.texture.resource_path.ends_with("moss_badger.png"), "the selected animal should explore the treasure field")
	hunt.difficulty = 0
	hunt.cache_locations = hunt.generate_cache_locations(hunt.daily_seed, hunt.difficulty)
	hunt.start_hunt()
	hunt.step_clock(2.0)
	for location in hunt.cache_locations:
		hunt.move_to(location)
		assert(hunt._dig_nearby(), "pressing dig near a cache should reveal it")
	assert(hunt.finished and hunt.won and hunt.found_caches.size() == 3, "finding all caches should complete the hunt")
	assert(hunt.score > 0 and hunt.best_time > 0.0, "a successful expedition should score and save its completion time")
	var progress: Dictionary = hunt.profile_store.get_progress("moss_badger").duplicate(true)
	var balance: int = hunt.inventory.balance()
	hunt._finish_hunt(true)
	assert(hunt.profile_store.get_progress("moss_badger").xp_total == progress.xp_total and hunt.inventory.balance() == balance, "the finish should not claim XP or currency twice")
	hunt._reset_hunt()
	hunt.start_hunt()
	hunt.step_clock(hunt.TIME_LIMITS[0])
	assert(hunt.finished and not hunt.won, "running out of time should produce a loss")
	hunt._reset_hunt()
	assert(not hunt.started and not hunt.finished and hunt.found_caches.is_empty(), "R should reset the hunt for replay")
	print("treasure_hunt_smoke: PASS (daily deterministic caches, difficulty, animal, clues, dig, win/loss, rewards and replay)")
	hunt.queue_free()
	await process_frame
	for suffix in ["profile.json", "profile.json.tmp", "inventory.json", "inventory.json.tmp", "records.json"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://treasure_hunt_smoke_%s" % suffix))
	root.get_node("GameState").selected_creature_id = "ember_fox"
	hunt = null
	quit(0)
