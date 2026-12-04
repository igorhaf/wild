extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var game = load("res://scenes/minigames/aquatic_race.tscn").instantiate()
	game.profile_path = "user://aquatic_race_smoke_profile.json"
	game.inventory_path = "user://aquatic_race_smoke_inventory.json"
	game.record_path = "user://aquatic_race_smoke_records.json"
	root.get_node("GameState").selected_creature_id = "river_otter"
	root.add_child(game)
	await process_frame
	assert(game.player_sprite.texture.resource_path.ends_with("river_otter.png"), "selected aquatic animal should appear in the race")
	assert(game.swim_multiplier > 1.0 and game.oxygen_multiplier < 1.0, "river otter should have a natural swimming and oxygen-efficiency advantage")
	var track_copy: Array = game.track_items.duplicate(true)
	game._build_track()
	assert(game.track_items == track_copy, "the daily aquatic course should regenerate deterministically")
	assert(game.track_items[0].kind == "pearl" and game.track_items[1].kind == "bubble" and game.track_items[2].kind == "kelp", "each course should present pearls, oxygen and an obstacle")
	assert(game.RIVAL_SPEEDS[0] < game.RIVAL_SPEEDS[2], "difficulty should adjust the animal rival pace")
	game.difficulty = 0
	game._build_track()
	game.start_race()
	game.step_race(1.0, 0, true, false)
	assert(game.player_distance > 200.0 and game.oxygen < 100.0, "sprint should advance faster while consuming oxygen")
	var pearl_index := 0
	var pearl: Dictionary = game.track_items[pearl_index]
	game.depth_lane = int(pearl.lane)
	game.collected.erase(pearl_index)
	game.player_distance = float(pearl.distance) - 1.0
	game._resolve_track_items(game.player_distance, float(pearl.distance) + 1.0)
	assert(game.collected.has(pearl_index) and game.score >= 125, "matching a pearl lane should award points")
	var bubble_index := 1
	var bubble: Dictionary = game.track_items[bubble_index]
	game.depth_lane = int(bubble.lane)
	game.player_distance = float(bubble.distance) - 1.0
	game.oxygen = 20.0
	game._resolve_track_items(game.player_distance, float(bubble.distance) + 1.0)
	assert(game.oxygen > 20.0 and game.collected.has(bubble_index), "an oxygen bubble should refill the swimmer")
	var kelp_index := 2
	var kelp: Dictionary = game.track_items[kelp_index]
	game.depth_lane = int(kelp.lane)
	game.player_distance = float(kelp.distance) - 1.0
	var previous_collisions: int = game.collisions
	game._resolve_track_items(game.player_distance, float(kelp.distance) + 1.0)
	assert(game.collisions == previous_collisions + 1 and game.oxygen < 52.0, "kelp should slow the animal and consume oxygen")
	game.oxygen = 100.0
	game.dash_cooldown = 0.0
	game._try_dash()
	assert(game.dash_timer > 0.0 and game.oxygen == 93.0, "a short impulse should spend oxygen and enable a kelp dodge")
	game.player_distance = game.FINISH_DISTANCE - 5.0
	game.rival_distance = game.FINISH_DISTANCE - 20.0
	game.collected.clear()
	game.step_race(0.1)
	assert(game.race_finished and game.player_won, "crossing the finish before the rival should win")
	assert(game.score > 450 and game._best_time() > 0.0, "victory should award score and persist a record")
	var balance: int = game.inventory.balance()
	var rewarded: Dictionary = game.profile_store.get_progress("river_otter").duplicate(true)
	game._finish_race()
	assert(game.profile_store.get_progress("river_otter").xp_total == rewarded.xp_total and game.inventory.balance() == balance, "daily race rewards should be idempotent")
	game._reset_race()
	assert(not game.race_started and game.depth_lane == 1 and game.oxygen == 100.0, "R should restore the starting course state")
	game.start_race()
	game.player_distance = 100.0
	game.rival_distance = game.FINISH_DISTANCE - 10.0
	game.step_race(0.1)
	assert(game.race_finished and not game.player_won, "the animal rival should be able to win")
	print("aquatic_race_smoke: PASS (animal, daily course, anatomy advantage, depth lanes, sprint, oxygen, pickups, rival, win/loss, record, idempotent rewards and replay)")
	game.queue_free()
	await process_frame
	for suffix in ["profile.json", "profile.json.tmp", "inventory.json", "inventory.json.tmp", "records.json"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://aquatic_race_smoke_%s" % suffix))
	root.get_node("GameState").selected_creature_id = "ember_fox"
	var land_animal = load("res://scenes/minigames/aquatic_race.tscn").instantiate()
	land_animal.profile_path = "user://aquatic_race_smoke_land_profile.json"
	land_animal.inventory_path = "user://aquatic_race_smoke_land_inventory.json"
	land_animal.record_path = "user://aquatic_race_smoke_land_records.json"
	root.add_child(land_animal)
	await process_frame
	assert(land_animal.swim_multiplier == 1.0 and land_animal.oxygen_multiplier == 1.0, "other animal anatomies should use the common race baseline")
	land_animal.queue_free()
	await process_frame
	for suffix in ["land_profile.json", "land_profile.json.tmp", "land_inventory.json", "land_inventory.json.tmp", "land_records.json"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://aquatic_race_smoke_%s" % suffix))
	game = null
	land_animal = null
	quit(0)
