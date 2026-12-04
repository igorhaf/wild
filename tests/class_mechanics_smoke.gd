extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://class_mechanics_smoke_profile.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	arena.profile_path = profile_path
	root.add_child(arena)
	await process_frame
	arena.player.position = Vector2(300.0, 270.0)
	arena.rival.position = Vector2(370.0, 270.0)
	arena.player_facing = 1.0
	var effects: Dictionary = {}
	for class_id in arena.class_catalog:
		var mechanic: Dictionary = arena.class_catalog[class_id].special_mechanic
		effects[str(mechanic.id)] = mechanic
	assert(effects.size() == 12, "all twelve base classes should define a unique special mechanic")
	arena.rival_hp = 100.0
	arena._apply_class_mechanic(effects.impact_surge, true)
	assert(arena.rival_hp == 96.0 and arena.rival.position.x > 370.0, "Warrior impact should add damage and knockback")
	arena._apply_class_mechanic(effects.guard_pulse, false)
	assert(arena.player_status_timers.has("armor"), "Guardian pulse should protect the player")
	arena._apply_class_mechanic(effects.precision_mark, true)
	assert(arena.rival_status_timers.has("reveal"), "Assassin mark should expose the rival")
	arena._apply_class_mechanic(effects.attunement, false)
	assert(arena.player_status_timers.has("attuned"), "Mystic attunement should buff the next attack")
	arena.player_hp = 60.0
	arena._apply_class_mechanic(effects.renewal_pulse, false)
	assert(arena.player_hp == 78.0, "Healer pulse should restore health")
	var before_echo: float = arena.rival_hp
	# Isolate the echo's base contribution from the Assassin mark applied above.
	arena.rival_status_timers.erase("reveal")
	arena._apply_class_mechanic(effects.companion_echo, true)
	assert(arena.rival_hp == before_echo - 8.0, "Summoner echo should add a companion strike")
	arena.berserker_stacks = 0
	arena._apply_class_mechanic(effects.momentum_rush, true)
	assert(arena.berserker_stacks == 1, "Berserker should build momentum on a special hit")
	var player_x: float = arena.player.position.x
	arena._apply_class_mechanic(effects.feint_step, true)
	assert(arena.player.position.x != player_x and arena.dash_invulnerability_timer > 0.0, "Illusionist feint should reposition and evade")
	arena._apply_class_mechanic(effects.zone_shift, true)
	assert(arena.rival_status_timers.has("root"), "Controller shift should root the rival")
	arena._apply_class_mechanic(effects.adaptive_hide, false)
	assert(arena.player_status_timers.has("adaptive"), "Shapeshifter hide should activate its adaptive state")
	arena.player_species_index = 3
	arena.class_fused = true
	assert(arena._special_range() > 300.0, "Elementalist and Sharpshooter should combine area and ranged special reach")
	assert(is_equal_approx(arena._special_damage_multiplier(), 0.9), "Sharpshooter range should carry its damage tradeoff")
	print("class_mechanics_smoke: PASS (12 unique signatures; Warrior, Guardian, Assassin, Elementalist, Mystic, Healer, Summoner, Berserker, Illusionist, Controller, Sharpshooter, Shapeshifter)")
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena = null
	quit(0)
