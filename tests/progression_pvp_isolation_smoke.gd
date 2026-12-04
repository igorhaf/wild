extends SceneTree

const ProfileStoreScript = preload("res://scripts/profile_store.gd")
const MAX_TICKS := 7200


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var level_one := await _play_at_profile_level("progression_pvp_level_one", 1)
	var level_one_replay := await _play_at_profile_level("progression_pvp_level_one_replay", 1)
	var level_one_hundred := await _play_at_profile_level("progression_pvp_level_one_hundred", 100)
	assert(level_one.ended and level_one_hundred.ended, "progression isolation duels must finish")
	assert(level_one.final_hash == level_one_replay.final_hash, "level-one baseline must replay deterministically")
	assert(level_one.final_hash == level_one_hundred.final_hash, "profile level alone must not change AI-only combat state")
	assert(level_one.telemetry == level_one_hundred.telemetry, "profile level alone must not change AI-only combat telemetry")
	var evidence := {
		"schema_version": 1,
		"status": "diagnostic_only",
		"case": "same_base_loadout_level_1_vs_level_100",
		"profile_levels": {"blue": [1, 100], "red": [1, 100]},
		"combat_level_scaling": "not_present_in_current_ai_only_simulation",
		"competitive_capacity_budget": "not_implemented; this probe does not establish normalization",
		"results": {"level_1": level_one, "level_1_replay": level_one_replay, "level_100": level_one_hundred},
		"same_hash_level_1_vs_100": level_one.final_hash == level_one_hundred.final_hash,
		"same_telemetry_level_1_vs_100": level_one.telemetry == level_one_hundred.telemetry
	}
	var json_file := FileAccess.open("res://.agent/evidence/progression-pvp-isolation-v1.json", FileAccess.WRITE)
	assert(json_file != null, "could not write progression isolation evidence")
	json_file.store_string(JSON.stringify(evidence, "\t") + "\n")
	json_file.close()
	var markdown := FileAccess.open("res://.agent/evidence/progression-pvp-isolation-v1.md", FileAccess.WRITE)
	assert(markdown != null, "could not write progression isolation report")
	markdown.store_string("""# Progression PvP isolation probe v1

- Status: diagnostic only; no balance or normalization gate.
- Match: same Ember Fox × Moss Badger AI-only base loadout, same seed, level 1 versus level 100 profiles.
- Determinism: two independent level-1 runs and the level-100 run have identical combat telemetry and final simulation hash.
- Interpretation: the current AI-only simulation does not read profile level as a combat multiplier for this unevolved base loadout.
- Limit: competitive capacity normalization is not implemented. This probe does not cover evolution, equipment, fusion, teams, human matches, or the specification's full capacity dimensions.
- Machine evidence: `progression-pvp-isolation-v1.json`.
""")
	markdown.close()
	print("progression_pvp_isolation_smoke: PASS level1=%s level100=%s" % [level_one.final_hash, level_one_hundred.final_hash])
	quit(0)


func _play_at_profile_level(suffix: String, requested_level: int) -> Dictionary:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://%s.json" % suffix
	var telemetry_path := "user://%s.jsonl" % suffix
	for path in [profile_path, profile_path + ".tmp", telemetry_path]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	arena.profile_path = profile_path
	arena.telemetry_path = telemetry_path
	arena.combat_benchmark_fast_mode = true
	arena.set_process(false)
	arena.set_physics_process(false)
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	var progression = ProfileStoreScript.new(profile_path)
	if requested_level >= ProfileStoreScript.MAX_LEVEL:
		progression.grant_xp("ember_fox", 100000000)
		progression.grant_xp("moss_badger", 100000000)
	assert(progression.level_for("ember_fox") == requested_level and progression.level_for("moss_badger") == requested_level, "fixture profile must reach requested level")
	arena.profile_store = progression
	arena._set_ai_only_mode(0, 1, "aggressive", "aggressive", 1234)
	arena.simulation_tick = 0
	arena.command_log.clear()
	for _tick in MAX_TICKS:
		if arena.ended:
			break
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.ZERO, "run":false, "guard":false})
	var result := {
		"profile_level": requested_level,
		"winner": "blue" if arena.ended and arena._team_total_health(arena.player_team) > 0.0 else ("red" if arena.ended else "timeout"),
		"ticks": int(arena.match_telemetry.ticks),
		"telemetry": arena.match_telemetry.duplicate(true),
		"final_hash": arena._simulation_state_hash(),
		"ended": arena.ended
	}
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.boss_audio_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	for path in [profile_path, profile_path + ".tmp", telemetry_path]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	return result
