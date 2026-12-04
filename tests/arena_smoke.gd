extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	assert(arena.player != null and arena.rival != null, "fighters should initialize")
	assert(arena.player_hp == 100.0 and arena.rival_hp == 100.0, "fighters should start at full health")
	var select_key := InputEventKey.new()
	select_key.keycode = KEY_Q
	select_key.pressed = true
	arena._unhandled_input(select_key)
	assert(arena.player_species_index == 1 and arena.player_title_label.text == arena.PLAYER_TITLES[1], "Q should select the next creature and update HUD")
	for _index in range(3):
		arena._cycle_player_creature()
	assert(arena.player_species_index == 0, "roster should cycle through all four creatures")
	arena._player_attack()
	assert(arena.rival_hp == 100.0, "melee strike should not hit outside its range")
	arena.player_attack_cd = 0.0
	var initial_rival_x: float = arena.rival.position.x
	arena._update_rival(0.25)
	assert(arena.rival.position.x < initial_rival_x, "rival AI should close distance")
	arena.player.position = Vector2(200.0, 270.0)
	arena.player_facing = 1.0
	arena._player_dash()
	assert(arena.player.position.x > 200.0 and arena.dash_cd > 0.0, "dash should move the player and start cooldown")

	# A strike at its valid range damages the rival and starts a cooldown.
	arena.player.position = Vector2(300.0, 270.0)
	arena.rival.position = Vector2(365.0, 270.0)
	arena.player_facing = 1.0
	arena._player_attack()
	assert(arena.rival_hp == 87.0, "melee strike should deal 13 damage")
	assert(arena.player_attack_cd > 0.0, "melee strike should start cooldown")

	# Solar Burst deals its own damage and enters cooldown.
	arena._player_special()
	assert(arena.rival_hp == 63.0, "Solar Burst should deal 24 damage in range")
	assert(arena.special_cd == 4.0, "Solar Burst should start cooldown")

	arena._finish_match(true)
	assert(arena.ended and arena.message_label.visible, "match end should show result")
	arena._reset_match()
	assert(not arena.ended and arena.player_hp == 100.0 and arena.rival_hp == 100.0, "rematch should restore the arena")
	print("arena_smoke: PASS (setup, four-creature selection, AI, dash, melee, special, result, rematch)")
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	arena = null
	quit(0)
