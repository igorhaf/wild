extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game = load("res://scenes/minigames/knockout_arena.tscn").instantiate()
	var suffix := str(Time.get_ticks_usec())
	game.profile_path = "user://knockout_smoke_profile_%s.json" % suffix
	game.inventory_path = "user://knockout_smoke_inventory_%s.json" % suffix
	game.record_path = "user://knockout_smoke_records_%s.json" % suffix
	root.get_node("GameState").selected_creature_id = "ember_fox"
	root.add_child(game)
	current_scene = game
	await process_frame
	assert(game.animal_nodes.size() == 4 and game.tutorial_panel.visible, "ring-out tutorial should introduce a four-animal match")
	assert(game.start_player.stream != null and game.hit_player.stream != null and game.ringout_player.stream != null, "ring-out should load original start, impact and elimination cues")
	var hard := InputEventKey.new()
	hard.keycode = KEY_3
	hard.pressed = true
	game._unhandled_key_input(hard)
	assert(game.difficulty == 2, "difficulty keys should select Vendaval")
	game.start_match()
	assert(game.started and not game.tutorial_panel.visible, "starting should dismiss the tutorial")
	game.fighter_positions[0] = game.RING_CENTER + Vector2(-55.0, 0.0)
	game.fighter_positions[1] = game.RING_CENTER + Vector2(-15.0, 0.0)
	game.fighter_facing[0] = Vector2.RIGHT
	game.fighter_damage[1] = 45.0
	game._attack_player()
	assert(game.last_attacker[1] == 0 and game.fighter_damage[1] > 45.0 and game.fighter_velocity[1].x > 0.0, "player strike should raise damage and knock the rival outward")
	game.fighter_positions[1] = game.RING_CENTER + Vector2(142.0, 0.0)
	game.fighter_velocity[1] = Vector2(235.0, 0.0)
	game.step_simulation(0.08)
	assert(not game.fighter_alive[1] and game.ringouts == 1, "a player-caused ring-out should eliminate and score the rival")
	game.fighter_alive[2] = false
	game.fighter_alive[3] = false
	game.step_simulation(0.01)
	assert(game.finished and game.player_won and game._alive_count() == 1, "last animal standing should end in victory")
	var earned_tokens: int = game.inventory.balance()
	var earned_xp := int(game.profile_store.get_progress("ember_fox").xp_total)
	assert(game._read_records().get(game._record_key(), 0) == game.best_record and earned_tokens > 0, "victory should persist a record and daily currency")
	assert(earned_xp >= 200 and game.daily_reward_claimed, "victory should grant profile progression and its daily bonus")
	game._unhandled_key_input(_key(KEY_R))
	assert(not game.started and not game.finished and game.tutorial_panel.visible, "R should reset the match for quick replay")
	game.start_match()
	for index in game.fighter_alive.size():
		game.fighter_alive[index] = false
	game.step_simulation(0.01)
	assert(game.finished and not game.player_won, "player elimination should end in defeat")
	assert(game.inventory.balance() == earned_tokens, "same-day replay should not duplicate currency")
	game._reset_match()
	game.start_match()
	game.time_left = 0.05
	game.step_simulation(0.1)
	assert(game.finished and game.draw_result, "equal damage at the timer should be a draw")
	assert(game.inventory.balance() == earned_tokens, "same-day repeated matches should keep the reward idempotent")
	print("knockout_arena_smoke: PASS (animal roster, tutorial, difficulty, strike, knockback, ring-out, victory, defeat, timer draw, record, daily reward and replay)")
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	quit(0)


func _key(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	return event
