extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var game = load("res://scenes/minigames/obstacle_course.tscn").instantiate()
	game.profile_path = "user://obstacle_course_smoke_profile.json"
	game.inventory_path = "user://obstacle_course_smoke_inventory.json"
	game.record_path = "user://obstacle_course_smoke_records.json"
	root.get_node("GameState").selected_creature_id = "river_otter"
	root.add_child(game)
	await process_frame
	assert(game.player_sprite.texture.resource_path.ends_with("river_otter.png"), "selected animal should run the obstacle course")
	assert(game.jump_multiplier > 1.0, "river otter anatomy should extend its agile jump")
	var daily_course: Array = game.track_items.duplicate(true)
	game._build_course()
	assert(game.track_items == daily_course, "daily obstacle course should regenerate deterministically")
	assert(["log", "branch", "gap", "boulder", "berries"] == [game.track_items[0].kind, game.track_items[1].kind, game.track_items[2].kind, game.track_items[3].kind, game.track_items[4].kind], "course should guarantee varied obstacles and rewards")
	assert(game.RIVAL_SPEEDS[0] < game.RIVAL_SPEEDS[2], "difficulty should change animal rival speed")
	game.difficulty = 0
	game._build_course()
	game.start_course()
	game.step_course(1.0, 0, true)
	assert(game.player_distance > 190.0 and game.stamina < 100.0, "sprint should increase progress while using stamina")
	var log_item: Dictionary = game.track_items[0]
	game.lane = int(log_item.lane)
	game.player_distance = float(log_item.distance) - 1.0
	game._try_jump()
	game._resolve_hazards(game.player_distance, float(log_item.distance) + 1.0)
	assert(game.cleared.has(0) and game.collisions == 0, "jumping the log should avoid a collision")
	var branch: Dictionary = game.track_items[1]
	game.lane = int(branch.lane)
	game.player_distance = float(branch.distance) - 1.0
	game.duck_cooldown = 0.0
	game._try_duck()
	game._resolve_hazards(game.player_distance, float(branch.distance) + 1.0)
	assert(game.cleared.has(1) and game.collisions == 0, "ducking under the branch should avoid a collision")
	var gap: Dictionary = game.track_items[2]
	game.lane = int(gap.lane)
	game.player_distance = float(gap.distance) - 1.0
	game.jump_cooldown = 0.0
	game._try_jump()
	game._resolve_hazards(game.player_distance, float(gap.distance) + 1.0)
	assert(game.collisions == 0, "jumping the gap should be safe")
	var berries: Dictionary = game.track_items[4]
	game.lane = int(berries.lane)
	game.player_distance = float(berries.distance) - 1.0
	var old_score: int = game.score
	game._resolve_hazards(game.player_distance, float(berries.distance) + 1.0)
	assert(game.score == old_score + 100, "collecting trail berries should award score")
	var rock: Dictionary = game.track_items[3]
	game.lane = int(rock.lane)
	game.player_distance = float(rock.distance) - 1.0
	game.jump_timer = 0.0
	game.duck_timer = 0.0
	game._resolve_hazards(game.player_distance, float(rock.distance) + 1.0)
	assert(game.collisions == 1 and game.stamina < 82.0, "a missed boulder dodge should cost time and stamina")
	game.player_distance = game.FINISH_DISTANCE - 5.0
	game.rival_distance = game.FINISH_DISTANCE - 20.0
	game.cleared.clear()
	game.step_course(0.1)
	assert(game.finished and game.won and game._best_time() > 0.0, "finishing first should win and save a record")
	var coins: int = game.inventory.balance()
	var xp: int = game.profile_store.get_progress("river_otter").xp_total
	game._finish_course()
	assert(game.inventory.balance() == coins and game.profile_store.get_progress("river_otter").xp_total == xp, "daily rewards should be idempotent")
	game._reset_course()
	assert(not game.started and game.stamina == 100.0 and game.lane == 1, "R should quickly reset the course")
	game.start_course()
	game.player_distance = 100.0
	game.rival_distance = game.FINISH_DISTANCE - 10.0
	game.step_course(0.1)
	assert(game.finished and not game.won, "the rival should be able to finish first")
	print("obstacle_course_smoke: PASS (animal, daily course, anatomy-aware jump, stamina, log/gap/branch/boulder/berries, rival, win/loss, record, idempotent reward and replay)")
	game.queue_free()
	await process_frame
	for suffix in ["profile.json", "profile.json.tmp", "inventory.json", "inventory.json.tmp", "records.json"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://obstacle_course_smoke_%s" % suffix))
	root.get_node("GameState").selected_creature_id = "moss_badger"
	var badger = load("res://scenes/minigames/obstacle_course.tscn").instantiate()
	badger.profile_path = "user://obstacle_course_smoke_badger_profile.json"
	badger.inventory_path = "user://obstacle_course_smoke_badger_inventory.json"
	badger.record_path = "user://obstacle_course_smoke_badger_records.json"
	root.add_child(badger)
	await process_frame
	assert(badger.obstacle_resistance < 1.0, "moss badger should have a natural burrowing resistance")
	badger.queue_free()
	await process_frame
	for suffix in ["badger_profile.json", "badger_profile.json.tmp", "badger_inventory.json", "badger_inventory.json.tmp", "badger_records.json"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://obstacle_course_smoke_%s" % suffix))
	root.get_node("GameState").selected_creature_id = "ember_fox"
	badger = null
	game = null
	quit(0)
