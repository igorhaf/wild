extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var game = load("res://scenes/minigames/elemental_memory.tscn").instantiate()
	game.profile_path = "user://elemental_memory_smoke_profile.json"
	game.inventory_path = "user://elemental_memory_smoke_inventory.json"
	game.record_path = "user://elemental_memory_smoke_records.json"
	root.get_node("GameState").selected_creature_id = "moss_badger"
	game.difficulty = 0
	root.add_child(game)
	await process_frame
	assert(game.animal_sprite.texture.resource_path.ends_with("moss_badger.png"), "puzzle should use the selected animal")
	var first_sequences: Array = game.sequences.duplicate(true)
	game._generate_sequences()
	assert(game.sequences == first_sequences, "daily sequence generation should be deterministic")
	assert(game.ROUND_LENGTHS.size() == 3 and game.ROUND_LENGTHS[0].size() < game.ROUND_LENGTHS[2].size(), "difficulty should adjust puzzle length")
	assert(game.ELEMENT_IDS == ["fire", "water", "earth", "wind"], "the four puzzle choices should match the elemental catalog")
	game.start_game()
	var guard := 0
	while not game.finished and guard < 300:
		guard += 1
		if game.phase == "show":
			game.step_simulation(1.0)
		elif game.phase == "input":
			var sequence: Array = game.sequences[game.round_index]
			assert(not game.choice_buttons[0].disabled, "answer buttons should activate during player input")
			for element in sequence:
				assert(game.submit_element(int(element)), "the correct sequence should be accepted")
		else:
			assert(false, "puzzle should remain in a playable phase")
	assert(guard < 300 and game.finished and game.won, "repeating every shown sequence should win")
	assert(game.round_index == game.sequences.size() and game.score > 0 and game.best_score == game.score, "winning should score and save the local record")
	var progress: Dictionary = game.profile_store.get_progress("moss_badger").duplicate(true)
	var balance: int = game.inventory.balance()
	game._finish_game(true)
	assert(game.profile_store.get_progress("moss_badger").xp_total == progress.xp_total and game.inventory.balance() == balance, "daily rewards should be idempotent")
	game._reset_game()
	assert(not game.started and game.phase == "ready", "R should prepare a replay")
	game.start_game()
	guard = 0
	while game.phase == "show" and guard < 30:
		guard += 1
		game.step_simulation(1.0)
	assert(game.phase == "input", "the first sequence should finish showing before input")
	var expected: int = game.sequences[0][0]
	assert(not game.submit_element((expected + 1) % game.ELEMENT_IDS.size()), "an incorrect element should be rejected")
	assert(game.finished and not game.won and game.mistakes == 1, "an incorrect answer should end the round as a loss")
	game._reset_game()
	assert(not game.finished and not game.started and game.score == 0, "replay should clear the previous result")
	print("elemental_memory_smoke: PASS (animal, deterministic pattern, difficulty, input, scoring, win/loss, record, idempotent reward and replay)")
	game.queue_free()
	await process_frame
	for suffix in ["profile.json", "profile.json.tmp", "inventory.json", "inventory.json.tmp", "records.json"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://elemental_memory_smoke_%s" % suffix))
	root.get_node("GameState").selected_creature_id = "ember_fox"
	game = null
	quit(0)
