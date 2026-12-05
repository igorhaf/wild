extends SceneTree

const MAX_TICKS := 7200
const CombatAgentScript = preload("res://scripts/combat_agent.gd")

var records: Array[Dictionary] = []
var seed_value := 1310
var started_usec := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	started_usec = Time.get_ticks_usec()
	var output_path := OS.get_environment("PVE_BALANCE_OUTPUT")
	if output_path.is_empty():
		output_path = "res://.agent/evidence/arena-pve-balance-matrix-v1.json"
	if not OS.get_environment("PVE_BALANCE_SEED").is_empty():
		seed_value = maxi(1, int(OS.get_environment("PVE_BALANCE_SEED")))
	var quick := OS.get_environment("PVE_BALANCE_SMOKE") == "1"
	var roster_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/arena_roster.json"))
	var base_roster: Array = roster_data.get("fighters", [])
	var arena = load("res://scenes/arena.tscn").instantiate()
	arena.telemetry_enabled = false
	arena.combat_benchmark_fast_mode = true
	arena.class_capacity_normalization_enabled = false
	arena.unified_capacity_normalization_enabled = false
	arena.set_process(false)
	arena.set_physics_process(false)
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	arena.ambience_player.stop()
	arena.impact_player.stop()
	var species_pairs: Array[Vector2i] = [Vector2i(0, 1), Vector2i(0, 2), Vector2i(0, 3), Vector2i(1, 2), Vector2i(1, 3), Vector2i(2, 3)]
	var levels: Array[int] = [1, 31, 61]
	var style_pairs: Array[Vector2i] = [Vector2i(0, 1), Vector2i(1, 2), Vector2i(2, 0)]
	var styles: Array[String] = ["aggressive", "defensive", "long_range"]
	var equipment_ids: Array[String] = ["", "quartz_heart", "gale_thread", "deepwater_pearl", "ember_seed", "moss_sigil", "moon_shell"]
	var loadout_pairs: Array[Vector2i] = [Vector2i(0, 0)]
	for equipment_index in range(1, equipment_ids.size()):
		loadout_pairs.append(Vector2i(equipment_index, 0))
	var actual_species_pairs: Array = species_pairs.slice(0, 1) if quick else species_pairs
	var actual_levels: Array = [1] if quick else levels
	var actual_style_pairs: Array = style_pairs.slice(0, 1) if quick else style_pairs
	var actual_loadout_pairs: Array = loadout_pairs.slice(0, 2) if quick else loadout_pairs
	for ruleset in ["casual", "free"]:
		for pair_value in actual_species_pairs:
			var pair: Vector2i = pair_value
			for level in actual_levels:
				for gear_pair_value in actual_loadout_pairs:
					var gear_pair: Vector2i = gear_pair_value
					for styles_pair_value in actual_style_pairs:
						var styles_pair: Vector2i = styles_pair_value
						for mirrored in [false, true]:
							var blue_index: int = pair.x if not mirrored else pair.y
							var red_index: int = pair.y if not mirrored else pair.x
							var blue_gear_index: int = gear_pair.x if not mirrored else gear_pair.y
							var red_gear_index: int = gear_pair.y if not mirrored else gear_pair.x
							var blue_style := styles[styles_pair.x] if not mirrored else styles[styles_pair.y]
							var red_style := styles[styles_pair.y] if not mirrored else styles[styles_pair.x]
							var result := _play_match(arena, base_roster, blue_index, red_index, level, equipment_ids[blue_gear_index], equipment_ids[red_gear_index], blue_style, red_style, ruleset)
							records.append(result)
							arena.particles.clear()
	var canonical := JSON.stringify(records)
	var digest_context := HashingContext.new()
	digest_context.start(HashingContext.HASH_SHA256)
	digest_context.update(canonical.to_utf8_buffer())
	var digest := digest_context.finish().hex_encode()
	var report := {
		"schema_version":1,
		"runner":"arena_pve_balance_matrix_v1",
		"simulation":"fixed_60_hz_ai_only_unnormalized",
		"seed":seed_value,
		"rulesets":["casual", "free"],
		"species_pairs":actual_species_pairs.map(func(pair: Vector2i) -> Array: return [str(base_roster[pair.x].id), str(base_roster[pair.y].id)]),
		"levels":actual_levels,
		"styles":styles,
		"equipment_ids":equipment_ids,
		"max_ticks_per_match":MAX_TICKS,
		"runtime_seconds":float(Time.get_ticks_usec() - started_usec) / 1000000.0,
		"input_sha256":_input_hashes(),
		"match_count":records.size(),
		"completed_count":records.filter(func(record: Dictionary) -> bool: return str(record.winner) != "timeout").size(),
		"timeout_count":records.filter(func(record: Dictionary) -> bool: return str(record.winner) == "timeout").size(),
		"blue_wins":records.filter(func(record: Dictionary) -> bool: return str(record.winner) == "blue").size(),
		"red_wins":records.filter(func(record: Dictionary) -> bool: return str(record.winner) == "red").size(),
		"ruleset_summary":_summarize("ruleset"),
		"equipment_side_summary":_summarize("equipment_side"),
		"progression_summary":_summarize("level"),
		"reproducibility_sha256":digest,
		"records":records
	}
	var output := FileAccess.open(output_path, FileAccess.WRITE)
	assert(output != null, "could not write Casual/Free PVE balance matrix")
	output.store_string(JSON.stringify(report, "\t") + "\n")
	output.close()
	print("arena_pve_balance_matrix: COMPLETED quick=%s matches=%d completed=%d timeouts=%d sha256=%s output=%s" % [str(quick), records.size(), int(report.completed_count), int(report.timeout_count), digest, output_path])
	arena.queue_free()
	quit(0)


func _input_hashes() -> Dictionary:
	var paths := [
		"res://tools/run_arena_pve_balance_matrix.gd",
		"res://scripts/arena.gd",
		"res://scripts/combat_agent.gd",
		"res://content/arena_roster.json",
		"res://content/combat_tuning.json",
		"res://content/progression_rules.json",
		"res://content/competitive_loadout_sources.json",
		"res://content/arena_matchmaking_rules.json",
		"res://content/classes.json",
		"res://content/elements.json"
	]
	var output: Dictionary = {}
	for path in paths:
		var hashing := HashingContext.new()
		hashing.start(HashingContext.HASH_SHA256)
		hashing.update(FileAccess.get_file_as_bytes(path))
		output[path] = hashing.finish().hex_encode()
	return output


func _play_match(arena, base_roster: Array, blue_index: int, red_index: int, level: int, blue_equipment_id: String, red_equipment_id: String, blue_style: String, red_style: String, ruleset: String) -> Dictionary:
	arena._set_ai_only_mode(blue_index, red_index, blue_style, red_style, seed_value, 1)
	arena.casual_arena_mode = ruleset == "casual"
	arena.free_arena_mode = ruleset == "free"
	arena.active_arena_ruleset = ruleset
	var blue_profile: Dictionary = arena._growth_adjusted_fighter(base_roster[blue_index], level, false)
	var red_profile: Dictionary = arena._growth_adjusted_fighter(base_roster[red_index], level, false)
	blue_profile = arena._apply_pve_equipment(blue_profile, arena.competitive_equipment_catalog.get(blue_equipment_id, {}))
	red_profile = arena._apply_pve_equipment(red_profile, arena.competitive_equipment_catalog.get(red_equipment_id, {}))
	arena.arena_roster[blue_index] = blue_profile
	arena.arena_roster[red_index] = red_profile
	arena.player_species_index = blue_index
	arena.player_team[0].fighter_index = blue_index
	arena.player_team[0].id = str(blue_profile.id)
	arena.player_team[0].max_hp = float(blue_profile.max_hp)
	arena.rival_team[0].fighter_index = red_index
	arena.rival_team[0].id = str(red_profile.id)
	arena.rival_team[0].max_hp = float(red_profile.max_hp)
	arena.player_hp = float(blue_profile.max_hp)
	arena.rival_hp = float(red_profile.max_hp)
	arena.player_energy = float(blue_profile.get("max_energy", 100.0))
	arena.rival_energy = float(red_profile.get("max_energy", 100.0))
	arena._reset_match()
	arena.simulation_tick = 0
	arena.command_log.clear()
	for _tick in MAX_TICKS:
		if arena.ended:
			break
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.ZERO, "run":false, "guard":false})
	var winner := "blue" if arena.ended and arena._team_total_health(arena.player_team) > 0.0 else ("red" if arena.ended else "timeout")
	return {
		"ruleset":ruleset,
		"blue_creature":str(blue_profile.id),
		"red_creature":str(red_profile.id),
		"blue_level":level,
		"red_level":level,
		"blue_equipment":blue_equipment_id if not blue_equipment_id.is_empty() else "none",
		"red_equipment":red_equipment_id if not red_equipment_id.is_empty() else "none",
		"blue_style":blue_style,
		"red_style":red_style,
		"seed":seed_value,
		"winner":winner,
		"ticks":int(arena.match_telemetry.ticks),
		"blue_hp":snappedf(arena.player_hp, 0.001),
		"red_hp":snappedf(arena.rival_hp, 0.001),
		"blue_damage":snappedf(float(arena.match_telemetry.blue_damage), 0.001),
		"red_damage":snappedf(float(arena.match_telemetry.red_damage), 0.001),
		"blue_attack_starts":int(arena.match_telemetry.blue_attack_starts),
		"red_attack_starts":int(arena.match_telemetry.red_attack_starts),
		"final_hash":arena._simulation_state_hash()
	}


func _summarize(dimension: String) -> Dictionary:
	var summary: Dictionary = {}
	for record in records:
		var keys: Array[String] = []
		if dimension == "ruleset":
			keys.append(str(record.ruleset))
		elif dimension == "level":
			keys.append(str(record.blue_level))
		else:
			keys.append(str(record.blue_equipment) if str(record.blue_equipment) != "none" else "red:%s" % str(record.red_equipment))
		for key in keys:
			if not summary.has(key):
				summary[key] = {"matches":0,"blue_wins":0,"red_wins":0,"timeouts":0,"ticks_sum":0,"blue_damage_sum":0.0,"red_damage_sum":0.0}
			var group: Dictionary = summary[key]
			group.matches = int(group.matches) + 1
			group.blue_wins = int(group.blue_wins) + int(str(record.winner) == "blue")
			group.red_wins = int(group.red_wins) + int(str(record.winner) == "red")
			group.timeouts = int(group.timeouts) + int(str(record.winner) == "timeout")
			group.ticks_sum = int(group.ticks_sum) + int(record.ticks)
			group.blue_damage_sum = float(group.blue_damage_sum) + float(record.blue_damage)
			group.red_damage_sum = float(group.red_damage_sum) + float(record.red_damage)
	return summary
