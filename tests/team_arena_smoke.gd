extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://team_arena_smoke_profile.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	assert(arena.player_team.size() == 2 and arena.rival_team.size() == 2, "the arena should initialize two independent combatants per team")
	assert(arena.player_team[0].primary and not arena.player_team[1].primary, "each team should retain one primary fighter and one autonomous teammate")
	assert(arena._team_total_health(arena.player_team) == 200.0 and arena._team_total_health(arena.rival_team) == 200.0, "team health should aggregate four independent health pools")

	var blue_support: Dictionary = arena.player_team[1]
	var red_support: Dictionary = arena.rival_team[1]
	arena.player.position = Vector2(80.0, 100.0)
	arena.rival.position = Vector2(580.0, 100.0)
	blue_support.node.position = Vector2(290.0, 250.0)
	red_support.node.position = Vector2(330.0, 250.0)
	blue_support.attack_cooldown = 0.0
	red_support.attack_cooldown = 4.0
	for _tick in 60:
		arena._update_team_combatants(arena.COMBAT_TICK_DELTA)
	assert(red_support.hp < 100.0, "a teammate should independently wind up and land its own hitbox")
	assert(arena.rival_hp == 100.0, "support damage should stay on the struck teammate's health pool")

	red_support.hp = 0.0
	assert(not arena.ended, "one teammate knockout should not end a team fight")
	red_support.hp = 100.0
	arena._damage_rival(100.0, 1.0)
	assert(arena.rival_hp == 0.0 and not arena.ended, "the primary fighter knockout should leave the surviving teammate in the match")
	arena._damage_combatant(red_support, 100.0, 1.0, 0.0, "light")
	assert(arena.ended, "eliminating the final teammate should end the match")

	arena._reset_match()
	assert(not arena.ended and arena._team_total_health(arena.player_team) == 200.0 and arena._team_total_health(arena.rival_team) == 200.0, "rematch should restore every fighter")
	assert(red_support.node.position == Vector2(520.0, 235.0), "rematch should restore each teammate spawn")
	arena._damage_player(100.0)
	assert(arena.player_hp == 0.0 and not arena.ended, "the player's primary knockout should leave its teammate in the match")
	arena._player_attack()
	assert(arena.player_attack_flash == 0.0, "a knocked-out primary should not keep acting while its teammate remains")
	arena._damage_combatant(blue_support, 100.0, 1.0, 0.0, "light")
	assert(arena.ended, "eliminating the player's final teammate should end the match")
	print("team_arena_smoke: PASS (2v2 teams, independent support AI and hitbox, team elimination and rematch)")
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	quit(0)
