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
	assert(is_equal_approx(arena._class_defense_multiplier({"defense":3.0}), 1.0), "neutral defense should preserve incoming damage")
	assert(is_equal_approx(arena._class_defense_multiplier({"defense":5.0}), 0.92), "high class defense should reduce incoming damage by the configured amount")
	assert(is_equal_approx(arena._class_defense_multiplier({"defense":1.0}), 1.08), "low class defense should retain a bounded vulnerability tradeoff")
	assert(is_equal_approx(arena._class_control_duration(2.0, {"control":5.0}), 2.2), "high class control should extend status duration")
	assert(is_equal_approx(arena._class_control_duration(2.0, {"control":1.0}), 1.8), "low class control should shorten status duration")
	assert(is_equal_approx(arena._class_healing_amount(10.0, {"support":5.0}), 11.0), "high class support should increase healing")
	assert(is_equal_approx(arena._class_healing_amount(10.0, {"support":1.0}), 9.0), "low class support should reduce healing")
	arena.class_capacity_normalization_enabled = true
	var normalized_warrior: Dictionary = arena._class_stats_with_capacity({"attack":5.0,"defense":3.0,"mobility":3.0,"control":2.0,"support":1.0})
	var normalized_total := 0.0
	for attribute in normalized_warrior.values():
		normalized_total += float(attribute)
	assert(is_equal_approx(normalized_total, 15.0), "competitive class normalization should conserve the configured 15-point budget")
	for attribute in normalized_warrior.values():
		assert(float(attribute) >= 1.0 and float(attribute) <= 5.0, "normalized class ratings must stay within their schema bounds")
	var profile_capacity: Dictionary = arena.combat_tuning.creature_profile_capacity
	var recovery_adjusted := false
	var combo_adjusted := false
	for fighter in arena.arena_roster:
		var normalized_profile: Dictionary = arena._normalize_creature_profile(fighter)
		var profile_total := 0.0
		for attribute in profile_capacity.attributes:
			var attribute_id := str(attribute)
			var attribute_range: Dictionary = profile_capacity.input_ranges[attribute_id]
			var source_value: float = arena._creature_capacity_source_value(normalized_profile, attribute_id)
			assert(source_value >= float(attribute_range.minimum) - 0.000001 and source_value <= float(attribute_range.maximum) + 0.000001, "normalized creature profile must stay within source bounds")
			var normalized_input: float = (source_value - float(attribute_range.minimum)) / (float(attribute_range.maximum) - float(attribute_range.minimum))
			if str(profile_capacity.directions.get(attribute_id, "higher_is_better")) == "lower_is_better":
				normalized_input = 1.0 - normalized_input
			var rating := lerpf(float(profile_capacity.minimum_rating), float(profile_capacity.maximum_rating), normalized_input)
			profile_total += rating
		assert(is_equal_approx(profile_total, float(profile_capacity.total_points)), "competitive creature profile normalization must conserve the configured budget")
		assert(normalized_profile == arena._normalize_creature_profile(fighter), "creature profile normalization must be deterministic")
		recovery_adjusted = recovery_adjusted or not is_equal_approx(float(normalized_profile.attack_profile.duration), float(fighter.attack_profile.duration))
		combo_adjusted = combo_adjusted or normalized_profile.combo_profile.damage_scaling != fighter.combo_profile.damage_scaling
	assert(recovery_adjusted, "creature capacity budget must apply its recovery rating to active attack duration")
	assert(combo_adjusted, "creature capacity budget must apply combo potential to follow-up hit scaling")
	arena.class_capacity_normalization_enabled = false
	var active_fighter: Dictionary = arena.arena_roster[arena.player_species_index]
	active_fighter.class_id = "guardian"
	arena.arena_roster[arena.player_species_index] = active_fighter
	arena.player_hp = 100.0
	arena.player_status_timers.clear()
	arena.dash_invulnerability_timer = 0.0
	arena.player_knockdown_timer = 0.0
	arena.player_recovery_invulnerability_timer = 0.0
	arena._damage_player(20.0)
	assert(is_equal_approx(arena.player_hp, 81.6), "actual incoming combat damage should use the active defender class rating")
	active_fighter = arena.arena_roster[arena.player_species_index]
	active_fighter.class_id = "controller"
	arena.arena_roster[arena.player_species_index] = active_fighter
	arena._apply_element_status("rival", "root")
	assert(is_equal_approx(float(arena.rival_status_timers.root), 2.2), "actual elemental control duration should use the active class rating")
	arena.rival_status_timers.erase("root")
	var rival_fighter: Dictionary = arena.arena_roster[int(arena.rival_team[0].fighter_index)]
	rival_fighter.class_id = "controller"
	arena.arena_roster[int(arena.rival_team[0].fighter_index)] = rival_fighter
	arena._apply_rival_element_status("root")
	assert(is_equal_approx(float(arena.player_status_timers.root), 2.2), "red-side elemental control should use its own class rating")
	arena.player_status_timers.erase("root")
	rival_fighter.class_id = "guardian"
	arena.arena_roster[int(arena.rival_team[0].fighter_index)] = rival_fighter
	var support_provider: Dictionary = arena.player_team[1]
	var support_fighter: Dictionary = arena.arena_roster[int(support_provider.fighter_index)]
	support_fighter.class_id = "healer"
	arena.arena_roster[int(support_provider.fighter_index)] = support_fighter
	arena.player_hp = 50.0
	arena._apply_team_support(support_provider, arena.player_team[0])
	assert(is_equal_approx(arena.player_hp, 61.0), "actual teammate healing should use the provider class support rating")
	active_fighter = arena.arena_roster[arena.player_species_index]
	active_fighter.class_id = "guardian"
	arena.arena_roster[arena.player_species_index] = active_fighter
	var effects: Dictionary = {}
	for class_id in arena.class_catalog:
		var mechanic: Dictionary = arena.class_catalog[class_id].special_mechanic
		effects[str(mechanic.id)] = mechanic
	assert(effects.size() == 12, "all twelve base classes should define a unique special mechanic")
	arena.rival_hp = 100.0
	arena._apply_class_mechanic(effects.impact_surge, true)
	assert(is_equal_approx(arena.rival_hp, 96.32) and arena.rival.position.x > 370.0, "Warrior impact should add damage and knockback after defender class mitigation")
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
	assert(is_equal_approx(arena.rival_hp, before_echo - 7.36), "Summoner echo should add a companion strike after defender class mitigation")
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
	arena.class_fused = false
	arena.player_hp = 100.0
	arena.player_hitstun_timer = 0.0
	arena.player_attack_flash = 0.0
	arena.player_dash_animation_timer = 0.0
	arena.player_guarding = false
	arena.counter_attack_flash = 0.0
	arena.player_knockdown_timer = 0.0
	arena.player_status_timers.clear()
	arena.special_cd = 0.0
	arena.player_energy = 100.0
	arena._player_special()
	assert(is_equal_approx(arena.player_energy, 70.0) and arena.player_special_pending, "player Element Burst should spend its configured energy cost on start")
	arena.player_special_pending = false
	arena.special_flash = 0.0
	arena.player_energy = 20.0
	arena._player_special()
	assert(is_equal_approx(arena.player_energy, 20.0) and not arena.player_special_pending, "insufficient energy should reject Element Burst without spending energy")
	arena._tick_energy_resources(5.0)
	assert(is_equal_approx(arena.player_energy, 45.0), "energy should regenerate at the configured rate and remain capped")
	arena.player_energy = 99.0
	arena._tick_energy_resources(1.0)
	assert(is_equal_approx(arena.player_energy, 100.0), "energy regeneration must not exceed the configured maximum")
	arena.rival_energy = 100.0
	assert(arena._spend_special_energy("red") and is_equal_approx(arena.rival_energy, 70.0), "red-side AI specials should spend the same base energy cost")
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
