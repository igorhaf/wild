extends SceneTree

const DIMENSIONS := ["life", "energy", "strength", "speed", "mobility", "defense", "reach", "control", "recovery", "dps", "combo_potential", "invulnerability", "healing", "synergies", "passives"]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	arena.class_capacity_normalization_enabled = false
	arena.unified_capacity_normalization_enabled = true
	arena.telemetry_enabled = false
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	var class_fusion: Dictionary = arena.class_fusion_catalog["assassin__warrior"]
	var element_fusion: Dictionary = arena.element_fusion_catalog["fire__water"]
	arena._prepare_unified_capacity_roster(0, 1, "warrior", "guardian", "fire", "water", class_fusion, arena.class_fusion_catalog["guardian__warrior"], element_fusion, arena.element_fusion_catalog["fire__water"])
	var rules: Dictionary = arena.combat_tuning.unified_competitive_capacity
	for index in [0, 1]:
		var fighter: Dictionary = arena.arena_roster[index]
		var ratings: Dictionary = fighter._competitive_capacity_ratings
		assert(ratings.size() == DIMENSIONS.size(), "every unified loadout must contain exactly fifteen ratings")
		var total := 0.0
		for dimension in DIMENSIONS:
			var rating := float(ratings[dimension])
			assert(rating >= 1.0 and rating <= 5.0, "all runtime loadout ratings must respect the configured bounds")
			total += rating
		assert(is_equal_approx(total, 45.0), "each combatant must conserve the 45-point shared budget")
		assert(fighter.has("_competitive_capacity_source_values"), "each runtime rating must retain its auditable source value")
		assert(fighter.has("_competitive_class_stats"), "class and support ratings must be mapped to runtime stats")
	var blue: Dictionary = arena.arena_roster[0]
	var blue_ratings: Dictionary = blue._competitive_capacity_ratings
	var blue_stats: Dictionary = blue._competitive_class_stats
	assert(is_equal_approx(float(blue.max_hp), arena._capacity_output_value("life", float(blue_ratings.life), rules)), "life rating must set runtime maximum health")
	assert(is_equal_approx(float(blue.max_energy), arena._capacity_output_value("energy", float(blue_ratings.energy), rules)), "energy rating must set runtime reserve")
	assert(is_equal_approx(float(blue.base_damage), arena._capacity_output_value("strength", float(blue_ratings.strength), rules)), "strength rating must set runtime base damage")
	assert(is_equal_approx(float(blue.speed), arena._capacity_output_value("speed", float(blue_ratings.speed), rules)), "speed rating must set runtime movement speed")
	assert(is_equal_approx(float(blue.reach), arena._capacity_output_value("reach", float(blue_ratings.reach), rules)), "reach rating must set runtime attack reach")
	assert(is_equal_approx(float(blue_stats.mobility), float(blue_ratings.mobility)), "mobility rating must reach class runtime stats")
	assert(is_equal_approx(float(blue_stats.defense), float(blue_ratings.defense)), "defense rating must reach class runtime stats")
	assert(is_equal_approx(float(blue_stats.control), float(blue_ratings.control)), "control rating must reach class runtime stats")
	assert(is_equal_approx(float(blue_stats.support), float(blue_ratings.healing)), "healing rating must reach support runtime stats")
	var expected_energy_multiplier: float = arena._capacity_runtime_multiplier("energy", float(blue_ratings.energy), rules)
	assert(is_equal_approx(float(blue.competitive_unified_energy_multiplier), expected_energy_multiplier), "energy rating must change regeneration and special cost")
	assert(is_equal_approx(float(blue.attack_profile.duration), arena._capacity_output_value("recovery", float(blue_ratings.recovery), rules) + float(blue.attack_profile.windup) + float(blue.attack_profile.impact)), "recovery rating must set attack recovery timing")
	assert(blue.combo_profile.damage_scaling != arena._base_arena_roster[0].combo_profile.damage_scaling or is_equal_approx(float(blue_ratings.combo_potential), 3.0), "combo rating must map to follow-up scaling")
	for dimension in ["dps", "invulnerability", "synergies", "passives"]:
		var key := "competitive_unified_%s_multiplier" % dimension
		assert(is_equal_approx(float(blue[key]), arena._capacity_runtime_multiplier(dimension, float(blue_ratings[dimension]), rules)), "%s rating must map to its bounded runtime multiplier" % dimension)
	assert(is_equal_approx(float(blue_stats._capacity_passive_multiplier), float(blue.competitive_unified_passives_multiplier)), "passive rating must modify control and healing mechanics")
	arena.player_species_index = 0
	arena.class_fused = true
	assert(is_equal_approx(arena._maximum_energy_for_team("blue"), float(blue.max_energy)), "runtime energy reserve must use the normalized loadout")
	assert(is_equal_approx(arena._class_healing_amount(10.0, blue_stats), (10.0 * (1.0 + (float(blue_stats.support) - 3.0) * 0.05)) * float(blue.competitive_unified_passives_multiplier)), "healing and passive ratings must affect real healing output")
	assert(float(blue._competitive_capacity_source_values.synergies) == 4.0, "dual class and element fusions must contribute their interaction source")
	assert(float(blue._competitive_capacity_source_values.passives) == 1.0, "fusion passive signature must contribute its mechanic source")
	var second_hash: String = arena._simulation_state_hash()
	assert(second_hash == arena._simulation_state_hash(), "unified loadout runtime state hashing must replay deterministically")
	print("unified_capacity_runtime_smoke: PASS (15 runtime dimensions; base/fused source mapping; combat, healing, energy and state hash)")
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.boss_audio_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	quit(0)
