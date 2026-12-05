extends SceneTree

const BenchmarkScript := preload("res://scripts/rpg_balance_benchmark.gd")


func _initialize() -> void:
	_test_seeded_round_priority()
	var benchmark = BenchmarkScript.new()
	var fields: Array[String] = ["ember_cairn", "floodplain", "mosslight_grove"]
	var first: Dictionary = benchmark.run_matrix([1, 2, 3, 4], fields, 1)
	var repeated: Dictionary = benchmark.run_matrix([1, 2, 3, 4], fields, 1)
	assert(int(first.schedule_count) == 144 and int(first.matches.total) == 144, "smoke schedule should cover same-seed mirrored self-play and cross-policy schedules")
	assert(str(first.fighter_profile_catalog_version) == "0.1.0", "benchmark report should pin the RPG-only fighter profile catalog")
	assert(int(first.matches.completed) == 144 and int(first.matches.timeouts) == 0 and int(first.matches.draws) == 0, "smoke battles should terminate without draws/timeouts")
	assert(first.by_team_size.size() == 4 and first.by_environment.size() == 12, "summary should retain team-size and environment strata")
	assert(first.by_species.size() == 4 and not first.by_species_position.is_empty(), "summary should retain species and formation-position exposure")
	assert(first.by_species_size.size() >= 4 and first.by_species_environment.size() >= 12, "summary should stratify species outcomes by team size and environment")
	assert(first.paired_matchups.size() == 72 and first.by_matchup.size() == 108, "summary should retain policy-paired matchups and directional outcomes")
	assert(first.by_policy.size() == 3 and first.by_policy_matchup.size() == 9 and first.by_policy_species.size() > 0, "summary should stratify performance by distinct policy and species")
	assert(first.by_policy_pair_species.size() > first.by_policy_species.size(), "summary should preserve species outcomes within policy-pairing, size and environment strata")
	assert(first.side_fairness_screen.by_team_size.size() == 4, "report should include a side-fairness screen for each team size")
	assert(first.blue_win_rate_wilson_descriptive.n == 144 and first.interval_warning.contains("not inferential"), "report should disclose the descriptive scope of Wilson intervals")
	for matchup in first.paired_matchups.values():
		assert(bool(matchup.same_lineup_mirror), "identical lineups should be reported as side-bias mirrors, not composition wins")
		assert(int(matchup.same_lineup_blue_wins) + int(matchup.same_lineup_red_wins) == int(matchup.matches), "same-lineup policy mirrors should retain every winning side")
	assert(str(first.report_sha256) == str(repeated.report_sha256), "identical matrix inputs should reproduce the report hash")
	print("rpg_battle_balance_smoke: PASS (1v1–4v4, three environments, terminal outcomes, stratified exposure and deterministic report hash)")
	quit(0)


func _test_seeded_round_priority() -> void:
	var blue_first = load("res://scripts/rpg_battle.gd").new(2409)
	var red_first = load("res://scripts/rpg_battle.gd").new(2408)
	var mirror_team: Array[String] = ["ember_fox", "moss_badger"]
	blue_first.start_match(2, mirror_team, mirror_team, "mosslight_grove")
	red_first.start_match(2, mirror_team, mirror_team, "mosslight_grove")
	assert(blue_first.current_actor_id() == "blue:0", "seed parity should choose Blue for the first equal-speed initiative priority")
	assert(red_first.current_actor_id() == "red:0", "adjacent seed parity should choose Red for the first equal-speed initiative priority")
	var blue_replay = load("res://scripts/rpg_battle.gd").new(2409)
	blue_replay.start_match(2, mirror_team, mirror_team, "mosslight_grove")
	while not blue_first.result.finished:
		var actor_id := str(blue_first.current_actor_id())
		var target := _first_living_enemy(blue_first, actor_id)
		assert(blue_first.submit_action(actor_id, "strike", target).ok, "seeded side-priority replay should only submit legal strikes")
	while not blue_replay.result.finished:
		var actor_id := str(blue_replay.current_actor_id())
		var target := _first_living_enemy(blue_replay, actor_id)
		assert(blue_replay.submit_action(actor_id, "strike", target).ok, "replayed seeded battle should only submit legal strikes")
	assert(blue_first.state_hash() == blue_replay.state_hash(), "seeded alternating initiative should preserve exact deterministic replay")


func _first_living_enemy(battle, actor_id: String) -> String:
	var enemy_side := "red" if actor_id.begins_with("blue:") else "blue"
	var targets: Array[String] = battle.legal_targets(actor_id, "strike")
	for target_id in targets:
		if str(battle.combatants[target_id].team_id) == enemy_side:
			return target_id
	return ""
