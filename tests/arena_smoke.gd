extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	assert(arena.player != null and arena.rival != null, "fighters should initialize")
	assert(arena.player_hp == 100.0 and arena.rival_hp == 100.0, "fighters should start at full health")
	arena._update_fighter_animation(arena.player, arena.player_sprite, 0.016, 0.0)
	assert(arena.player_animation_state == 0, "an idle creature should use the idle state")
	arena.player_is_moving = true
	arena._update_fighter_animation(arena.player, arena.player_sprite, 0.016, 0.0)
	assert(arena.player_animation_state == 1, "simulated player movement should select locomotion")
	arena.player_is_moving = false
	arena._update_fighter_animation(arena.rival, arena.rival_sprite, 0.016, 1.7)
	assert(arena.rival_animation_state == 1, "a pursuing rival should use locomotion")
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
	arena._update_fighter_animation(arena.player, arena.player_sprite, 0.016, 0.0)
	assert(arena.player_animation_state == 2, "a whiff should still play the attack state")
	arena.player_attack_cd = 0.0
	var initial_rival_x: float = arena.rival.position.x
	arena._update_rival(0.25)
	assert(arena.rival.position.x < initial_rival_x, "rival AI should close distance")
	arena.player.position = Vector2(200.0, 270.0)
	arena.player_facing = 1.0
	arena._player_dash()
	assert(arena.player.position.x > 200.0 and arena.dash_cd > 0.0, "dash should move the player and start cooldown")
	arena._update_fighter_animation(arena.player, arena.player_sprite, 0.016, 0.0)
	assert(arena.player_animation_state == 3, "dash should select its animation state")
	arena._damage_player(8.0)
	assert(arena.player_hp == 100.0, "dash should briefly prevent incoming damage")
	arena.dash_invulnerability_timer = 0.0
	arena.player.position = Vector2(300.0, 270.0)
	arena.rival.position = Vector2(370.0, 270.0)
	arena.rival_attack_cd = 0.0
	arena.player_hp = 100.0
	arena._update_rival(0.016)
	assert(arena.player_hp == 92.0 and arena.player_hit_flash > 0.0, "rival attack hitbox should damage and show hit feedback")
	arena._update_fighter_animation(arena.player, arena.player_sprite, 0.016, 0.0)
	assert(arena.player_animation_state == 4, "taking damage should select the hit state")
	arena.player_hp = 100.0
	arena.player_hit_flash = 0.0

	# Rectangular hitboxes respect facing, range and arena depth.
	arena.player.position = Vector2(300.0, 270.0)
	arena.rival.position = Vector2(365.0, 270.0)
	arena.player_facing = -1.0
	arena.player_attack_cd = 0.0
	arena._player_attack()
	assert(arena.rival_hp == 100.0, "melee should not hit behind the player")
	arena.player.position = Vector2(300.0, 270.0)
	arena.rival.position = Vector2(355.0, 150.0)
	arena.player_facing = 1.0
	arena.player_attack_cd = 0.0
	arena._player_attack()
	assert(arena.rival_hp == 100.0, "melee should not hit a target in another depth lane")
	arena.rival.position = Vector2(365.0, 270.0)
	arena.player_facing = 1.0
	arena.player_attack_cd = 0.0
	arena._player_attack()
	assert(arena.rival_hp == 87.0, "melee strike should deal 13 damage")
	assert(arena.player_attack_cd > 0.0, "melee strike should start cooldown")
	assert(arena.rival_hit_flash > 0.0, "rival should show damage feedback")
	arena._update_fighter_animation(arena.rival, arena.rival_sprite, 0.016, 1.7)
	assert(arena.rival_animation_state == 4, "rival should enter its hit state")

	# Solar Burst deals its own damage and enters cooldown.
	arena._player_special()
	assert(arena.rival_hp == 63.0, "Solar Burst should deal 24 damage in range")
	assert(arena.special_cd == 4.0, "Solar Burst should start cooldown")

	arena.rival_hp = 0.0
	arena._update_fighter_animation(arena.rival, arena.rival_sprite, 0.016, 1.7)
	assert(arena.rival_animation_state == 5, "a zero-health creature should enter knockout state")
	arena._finish_match(true)
	assert(arena.ended and arena.message_label.visible, "match end should show result")
	arena._reset_match()
	assert(not arena.ended and arena.player_hp == 100.0 and arena.rival_hp == 100.0, "rematch should restore the arena")
	arena._update_fighter_animation(arena.rival, arena.rival_sprite, 0.016, 1.7)
	assert(arena.rival_animation_state != 5, "rematch should restore an active animation state")
	print("arena_smoke: PASS (roster, AI attacks, dash immunity, hitboxes, idle/move/attack/dash/hit/KO states, rematch)")
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	arena = null
	quit(0)
