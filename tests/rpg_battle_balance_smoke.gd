extends SceneTree

const BenchmarkScript := preload("res://scripts/rpg_balance_benchmark.gd")


func _initialize() -> void:
	var benchmark = BenchmarkScript.new()
	var fields: Array[String] = ["ember_cairn", "floodplain", "mosslight_grove"]
	var first: Dictionary = benchmark.run_matrix([1, 2, 3, 4], fields, 1)
	var repeated: Dictionary = benchmark.run_matrix([1, 2, 3, 4], fields, 1)
	assert(int(first.schedule_count) == 12 and int(first.matches.total) == 12, "smoke schedule should cover all four team sizes across three fields")
	assert(int(first.matches.completed) == 12 and int(first.matches.timeouts) == 0 and int(first.matches.draws) == 0, "smoke battles should terminate without draws/timeouts")
	assert(first.by_team_size.size() == 4 and first.by_environment.size() == 12, "summary should retain team-size and environment strata")
	assert(first.by_species.size() == 4 and not first.by_species_position.is_empty(), "summary should retain species and formation-position exposure")
	assert(first.paired_matchups.size() == 12 and first.by_matchup.size() == 12, "summary should retain paired team matchups and directional outcomes")
	assert(first.blue_win_rate_wilson_descriptive.n == 12 and first.interval_warning.contains("not inferential"), "report should disclose the descriptive scope of Wilson intervals")
	for matchup in first.paired_matchups.values():
		assert(bool(matchup.same_lineup_mirror), "identical lineups should be reported as side-bias mirrors, not composition wins")
		assert(int(matchup.same_lineup_blue_wins) + int(matchup.same_lineup_red_wins) == 1, "self-mirror battle should retain the winning side")
	assert(str(first.report_sha256) == str(repeated.report_sha256), "identical matrix inputs should reproduce the report hash")
	print("rpg_battle_balance_smoke: PASS (1v1–4v4, three environments, terminal outcomes, stratified exposure and deterministic report hash)")
	quit(0)
