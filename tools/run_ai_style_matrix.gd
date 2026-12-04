extends SceneTree

const MAX_TICKS := 7200
const CombatAgentScript = preload("res://scripts/combat_agent.gd")

var records: Array[Dictionary] = []
var team_records: Array[Dictionary] = []
var loadout_source_coverage: Dictionary = {}
var agent_seed := 2026


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var seed_override := OS.get_environment("AI_STYLE_MATRIX_SEED")
	if not seed_override.is_empty():
		agent_seed = maxi(1, int(seed_override))
	var roster_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/arena_roster.json"))
	var roster: Array = roster_data.get("fighters", [])
	var class_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/classes.json"))
	var element_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/elements.json"))
	var fusion_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/fusions.generated.json"))
	var class_ids: Array = class_data.get("classes", []).map(func(record: Dictionary) -> String: return str(record.id))
	var element_ids: Array = element_data.get("elements", []).map(func(record: Dictionary) -> String: return str(record.id))
	var class_fusions: Array = fusion_data.get("class_fusions", [])
	var element_fusions: Array = fusion_data.get("element_fusions", [])
	assert(roster.size() == 4, "style matrix expects the current four-creature roster")
	assert(class_ids.size() == 12 and element_ids.size() == 12, "stratified class/element matrix expects twelve IDs in each catalog")
	var arena = load("res://scenes/arena.tscn").instantiate()
	arena.telemetry_enabled = false
	arena.combat_benchmark_fast_mode = true
	arena.class_capacity_normalization_enabled = false
	arena.unified_capacity_normalization_enabled = true
	arena.set_process(false)
	arena.set_physics_process(false)
	root.add_child(arena)
	await process_frame
	arena.set_process(false)
	arena.set_physics_process(false)
	arena.ambience_player.stop()
	arena.impact_player.stop()
	assert(is_equal_approx(float(arena.combat_tuning.unified_competitive_capacity.total_points), 45.0), "AI lab must use the single 15-dimension budget")
	var equipment_ids: Array = [""]
	var available_equipment_ids: Array = arena.competitive_equipment_catalog.keys()
	available_equipment_ids.sort()
	equipment_ids.append_array(available_equipment_ids)
	var progression_levels: Array[int] = [1, 11, 31, 61]
	var batch_offset := maxi(0, agent_seed - 2026)
	for style_index in CombatAgentScript.SUPPORTED_STYLES.size():
		var style_a: String = CombatAgentScript.SUPPORTED_STYLES[style_index]
		var matchup_index := 0
		for first_index in roster.size():
			for second_index in range(first_index + 1, roster.size()):
				var slot := style_index * 6 + matchup_index
				var sample_slot := slot + batch_offset
				var style_b: String = CombatAgentScript.SUPPORTED_STYLES[posmod(style_index + matchup_index + 1 + batch_offset, CombatAgentScript.SUPPORTED_STYLES.size())]
				var equipment_id := str(equipment_ids[posmod(sample_slot, equipment_ids.size())])
				var progression_level: int = progression_levels[posmod(floori(float(sample_slot) / float(equipment_ids.size())), progression_levels.size())]
				var source_stratum: Dictionary = arena._progression_capacity_stratum(progression_level)
				var source_key := "%s|%s" % ["none" if equipment_id.is_empty() else equipment_id, str(source_stratum.id)]
				loadout_source_coverage[source_key] = int(loadout_source_coverage.get(source_key, 0)) + 1
				var class_a: String = class_ids[posmod(sample_slot, class_ids.size())]
				var class_b: String = class_ids[posmod(sample_slot + 6, class_ids.size())]
				var element_slot := posmod(slot * 5 + style_index * 3 + matchup_index * 2 + 1 + batch_offset * 7, element_ids.size())
				var element_a: String = element_ids[element_slot]
				var element_b: String = element_ids[posmod(element_slot + 6, element_ids.size())]
				var forward: Dictionary = _play_match(arena, roster, first_index, second_index, style_a, style_b, class_a, class_b, element_a, element_b, {}, {}, {}, {}, 1, equipment_id, progression_level, agent_seed)
				var reverse: Dictionary = _play_match(arena, roster, second_index, first_index, style_b, style_a, class_b, class_a, element_b, element_a, {}, {}, {}, {}, 1, equipment_id, progression_level, agent_seed)
				arena.particles.clear()
				var forward_winner := _winner_creature(forward)
				var reverse_winner := _winner_creature(reverse)
				records.append({
					"style_id": style_a,
					"style_a": style_a,
					"style_b": style_b,
					"style_pair_id": "%s|%s" % [style_a, style_b],
					"loadout_kind": "base",
					"creature_a": str(roster[first_index].id),
					"creature_b": str(roster[second_index].id),
					"class_a": class_a,
					"class_b": class_b,
					"element_a": element_a,
					"element_b": element_b,
					"equipment_id": equipment_id,
					"progression_level": progression_level,
					"progression_stratum": str(source_stratum.id),
					"a_blue": forward,
					"b_blue": reverse,
					"winner_creature_side_invariant": not forward_winner.is_empty() and forward_winner == reverse_winner,
					"winner_side_flipped": str(forward.winner) != str(reverse.winner)
				})
				var fusion_slot := posmod(slot + batch_offset * 5, class_fusions.size())
				var class_fusion_a: Dictionary = class_fusions[fusion_slot]
				var class_fusion_b: Dictionary = class_fusions[posmod(fusion_slot + 33, class_fusions.size())]
				var element_fusion_a: Dictionary = element_fusions[posmod(fusion_slot * 5 + 7, element_fusions.size())]
				var element_fusion_b: Dictionary = element_fusions[posmod(fusion_slot * 5 + 40, element_fusions.size())]
				var fused_forward: Dictionary = _play_match(arena, roster, first_index, second_index, style_a, style_b, str(class_fusion_a.components[0]), str(class_fusion_b.components[0]), str(element_fusion_a.components[0]), str(element_fusion_b.components[0]), class_fusion_a, class_fusion_b, element_fusion_a, element_fusion_b, 1, equipment_id, progression_level, agent_seed)
				var fused_reverse: Dictionary = _play_match(arena, roster, second_index, first_index, style_b, style_a, str(class_fusion_b.components[0]), str(class_fusion_a.components[0]), str(element_fusion_b.components[0]), str(element_fusion_a.components[0]), class_fusion_b, class_fusion_a, element_fusion_b, element_fusion_a, 1, equipment_id, progression_level, agent_seed)
				arena.particles.clear()
				var fused_winner := _winner_creature(fused_forward)
				var fused_reverse_winner := _winner_creature(fused_reverse)
				records.append({
					"style_id": style_a,
					"style_a": style_a,
					"style_b": style_b,
					"style_pair_id": "%s|%s" % [style_a, style_b],
					"loadout_kind": "fused_class_and_element",
					"creature_a": str(roster[first_index].id),
					"creature_b": str(roster[second_index].id),
					"class_a": str(class_fusion_a.components[0]),
					"class_b": str(class_fusion_b.components[0]),
					"element_a": str(element_fusion_a.components[0]),
					"element_b": str(element_fusion_b.components[0]),
					"class_fusion_a": str(class_fusion_a.id),
					"class_fusion_b": str(class_fusion_b.id),
					"element_fusion_a": str(element_fusion_a.id),
					"element_fusion_b": str(element_fusion_b.id),
					"equipment_id": equipment_id,
					"progression_level": progression_level,
					"progression_stratum": str(source_stratum.id),
					"a_blue": fused_forward,
					"b_blue": fused_reverse,
					"winner_creature_side_invariant": not fused_winner.is_empty() and fused_winner == fused_reverse_winner,
					"winner_side_flipped": str(fused_forward.winner) != str(fused_reverse.winner)
				})
				var team_forward: Dictionary = _play_match(arena, roster, first_index, second_index, style_a, style_b, class_a, class_b, element_a, element_b, {}, {}, {}, {}, 2, equipment_id, progression_level, agent_seed)
				var team_reverse: Dictionary = _play_match(arena, roster, second_index, first_index, style_b, style_a, class_b, class_a, element_b, element_a, {}, {}, {}, {}, 2, equipment_id, progression_level, agent_seed)
				arena.particles.clear()
				team_records.append({
					"style_id": style_a,
					"style_a": style_a,
					"style_b": style_b,
					"style_pair_id": "%s|%s" % [style_a, style_b],
					"creature_a": str(roster[first_index].id),
					"creature_b": str(roster[second_index].id),
					"class_a": class_a,
					"class_b": class_b,
					"element_a": element_a,
					"element_b": element_b,
					"equipment_id": equipment_id,
					"progression_level": progression_level,
					"progression_stratum": str(source_stratum.id),
					"a_blue": team_forward,
					"b_blue": team_reverse,
					"support_actions": int(team_forward.metrics.blue_support_actions) + int(team_forward.metrics.red_support_actions) + int(team_reverse.metrics.blue_support_actions) + int(team_reverse.metrics.red_support_actions),
					"healing": float(team_forward.metrics.blue_healing) + float(team_forward.metrics.red_healing) + float(team_reverse.metrics.blue_healing) + float(team_reverse.metrics.red_healing)
				})
				matchup_index += 1
	var class_summary := _summarize_loadout_dimension("class")
	var element_summary := _summarize_loadout_dimension("element")
	var class_element_summary := _summarize_loadout_dimension("class_element")
	var class_fusion_summary := _summarize_loadout_dimension("class_fusion")
	var element_fusion_summary := _summarize_loadout_dimension("element_fusion")
	var anomaly_report := _build_anomaly_report({"class":class_summary, "element":element_summary, "class_element":class_element_summary, "class_fusion":class_fusion_summary, "element_fusion":element_fusion_summary})
	assert(loadout_source_coverage.size() == equipment_ids.size() * progression_levels.size(), "stratified matrix should cover every borrowed equipment/progression pairing")
	assert(_count_style_pairs() == 72, "matrix should cover twelve styles against six seeded cyclic opponents each")
	var unified_capacity_rule: Dictionary = arena.combat_tuning.unified_competitive_capacity.duplicate(true)
	unified_capacity_rule["runtime_integrated"] = true
	unified_capacity_rule["status"] = "active_in_ai_only_matrix; borrowed_equipment_and_progression_strata_sampled"
	for class_id in class_ids:
		assert(int(class_summary[class_id].matches) == 24, "stratification should give each base class 24 agent bouts")
	for element_id in element_ids:
		assert(int(element_summary[element_id].matches) == 24, "stratification should give each base element 24 agent bouts")
	for pair_id in class_element_summary:
		assert(int(class_element_summary[pair_id].matches) == 6, "stratification should give each class-element pair six agent bouts")
	var class_fusion_coverage := 0
	for fusion in class_fusions:
		if int(class_fusion_summary[str(fusion.id)].matches) > 0:
			class_fusion_coverage += 1
	assert(class_fusion_coverage == class_fusions.size(), "sample should include every class fusion")
	var element_fusion_coverage := 0
	for fusion in element_fusions:
		if int(element_fusion_summary[str(fusion.id)].matches) > 0:
			element_fusion_coverage += 1
	assert(element_fusion_coverage == element_fusions.size(), "sample should include every element fusion")
	var report := {
		"schema_version": 1,
		"simulation": "fixed_60_hz",
		"agent_seed": agent_seed,
		"styles": CombatAgentScript.SUPPORTED_STYLES,
		"style_pair_coverage": _count_style_pairs(),
		"loadout_sampling": "seed_rotated_cross_style_pairings; base_and_cyclic_class_element_fusions; team_support_base_loadouts; deterministic_borrowed_equipment_and_progression_strata; unified_15_dimension_45_point_loadout_capacity",
		"class_capacity_rule": {
			"total_points": float(arena.combat_tuning.class_attribute_capacity.total_points),
			"minimum_rating": float(arena.combat_tuning.class_attribute_capacity.minimum_rating),
			"maximum_rating": float(arena.combat_tuning.class_attribute_capacity.maximum_rating),
			"normalization": str(arena.combat_tuning.class_attribute_capacity.normalization),
			"attributes": arena.combat_tuning.class_attribute_capacity.attributes,
			"scope": "legacy_partial_pool; disabled_in_unified_ai_matrix"
		},
		"creature_profile_capacity_rule": {
			"total_points": float(arena.combat_tuning.creature_profile_capacity.total_points),
			"minimum_rating": float(arena.combat_tuning.creature_profile_capacity.minimum_rating),
			"maximum_rating": float(arena.combat_tuning.creature_profile_capacity.maximum_rating),
			"normalization": str(arena.combat_tuning.creature_profile_capacity.normalization),
			"attributes": arena.combat_tuning.creature_profile_capacity.attributes,
			"scope": "legacy_partial_pool; disabled_in_unified_ai_matrix"
		},
		"unified_capacity_rule": unified_capacity_rule,
		"loadout_source_coverage": {
			"equipment_ids": equipment_ids,
			"progression_levels": progression_levels,
			"pairing_groups": loadout_source_coverage,
			"pairing_count": loadout_source_coverage.size(),
			"mirrored_for_both_orientations": true
		},
		"energy_system": {
			"maximum_energy": float(arena.combat_tuning.energy_system.maximum_energy),
			"regeneration_per_second": float(arena.combat_tuning.energy_system.regeneration_per_second),
			"special_cost": float(arena.combat_tuning.energy_system.special_cost),
			"scope": "runtime_cost_and_regeneration; energy_rating_and_economy_multiplier_are_in_unified_loadout_budget"
		},
		"class_element_pair_coverage": _count_class_element_pairs(),
		"classes": class_ids,
		"elements": element_ids,
		"roster": roster.map(func(fighter: Dictionary) -> String: return str(fighter.id)),
		"max_ticks_per_match": MAX_TICKS,
		"class_fusion_pair_coverage": class_fusion_coverage,
		"element_fusion_pair_coverage": element_fusion_coverage,
		"match_count": records.size() * 2 + team_records.size() * 2,
		"completed_match_count": _count_completed_matches() + _count_team_completed_matches(),
		"unresolved_match_count": records.size() * 2 + team_records.size() * 2 - _count_completed_matches() - _count_team_completed_matches(),
		"team_match_count": team_records.size() * 2,
		"team_completed_match_count": _count_team_completed_matches(),
		"team_support_summary": _summarize_team_support(),
		"side_invariant_pair_count": _count_invariant_pairs(),
		"side_mismatch_pair_count": records.size() - _count_invariant_pairs(),
		"style_summary": _summarize_styles(),
		"class_summary": class_summary,
		"element_summary": element_summary,
		"class_element_summary": class_element_summary,
		"class_fusion_summary": class_fusion_summary,
		"element_fusion_summary": element_fusion_summary,
		"anomaly_summary": anomaly_report.summary,
		"anomalies": anomaly_report.records,
		"records": records,
		"team_records": team_records
	}
	var output_path := OS.get_environment("AI_STYLE_MATRIX_OUTPUT")
	if output_path.is_empty():
		output_path = "res://.agent/evidence/ai-style-matrix-v1.json"
	var output := FileAccess.open(output_path, FileAccess.WRITE)
	assert(output != null, "could not write the reproducible AI style matrix")
	output.store_string(JSON.stringify(report, "\t") + "\n")
	output.close()
	if OS.get_environment("AI_STYLE_MATRIX_QUIET") == "1":
		print("ai_style_matrix: COMPLETED seed=%d matches=%d completed=%d unresolved=%d" % [agent_seed, int(report.match_count), int(report.completed_match_count), int(report.unresolved_match_count)])
	else:
		print("ai_style_matrix: COMPLETED diagnostic report %s" % JSON.stringify(report))
	arena.queue_free()
	quit(0)


func _play_match(arena, roster: Array, blue_index: int, red_index: int, blue_style_id: String, red_style_id: String, blue_class_id: String, red_class_id: String, blue_element_id: String, red_element_id: String, blue_class_fusion: Dictionary = {}, red_class_fusion: Dictionary = {}, blue_element_fusion: Dictionary = {}, red_element_fusion: Dictionary = {}, team_size: int = 1, equipment_id: String = "", progression_level: int = 1, match_seed: int = 2026) -> Dictionary:
	var blue_fighter: Dictionary = arena.arena_roster[blue_index]
	blue_fighter.class_id = blue_class_id
	if not blue_class_fusion.is_empty():
		blue_fighter.class_partner_id = str(blue_class_fusion.components[1])
	blue_fighter.element_id = blue_element_id
	if not blue_element_fusion.is_empty():
		blue_fighter.element_partner_id = str(blue_element_fusion.components[1])
	arena.arena_roster[blue_index] = blue_fighter
	var red_fighter: Dictionary = arena.arena_roster[red_index]
	red_fighter.class_id = red_class_id
	if not red_class_fusion.is_empty():
		red_fighter.class_partner_id = str(red_class_fusion.components[1])
	red_fighter.element_id = red_element_id
	if not red_element_fusion.is_empty():
		red_fighter.element_partner_id = str(red_element_fusion.components[1])
	arena.arena_roster[red_index] = red_fighter
	arena.class_fused = false
	arena.element_fused = false
	arena._prepare_unified_capacity_roster(blue_index, red_index, blue_class_id, red_class_id, blue_element_id, red_element_id, blue_class_fusion, red_class_fusion, blue_element_fusion, red_element_fusion, equipment_id, progression_level, progression_level)
	arena._set_ai_only_mode(blue_index, red_index, blue_style_id, red_style_id, match_seed, team_size)
	var unified_rules: Dictionary = arena.combat_tuning.unified_competitive_capacity
	for fighter_index in [blue_index, red_index]:
		var fighter: Dictionary = arena.arena_roster[fighter_index]
		var ratings: Dictionary = fighter._competitive_capacity_ratings
		var rating_total := 0.0
		for dimension in unified_rules.dimensions:
			var rating := float(ratings[str(dimension)])
			assert(rating >= float(unified_rules.minimum_rating) and rating <= float(unified_rules.maximum_rating), "unified loadout ratings must respect bounds")
			rating_total += rating
		assert(is_equal_approx(rating_total, float(unified_rules.total_points)), "both active AI loadouts must conserve the single capacity budget")
		var source_details: Dictionary = fighter._competitive_loadout_sources
		assert(str(source_details.equipment_id) == equipment_id and int(source_details.progression_level) == progression_level, "matrix source strata must reach both active profiles")
	assert(arena.arena_roster[blue_index]._competitive_loadout_sources.equipment_modifiers == arena.arena_roster[red_index]._competitive_loadout_sources.equipment_modifiers, "AI matrix must mirror borrowed equipment modifiers")
	assert(arena.arena_roster[blue_index]._competitive_loadout_sources.progression_modifiers == arena.arena_roster[red_index]._competitive_loadout_sources.progression_modifiers, "AI matrix must mirror progression modifiers")
	assert(is_equal_approx(arena.player_hp, float(arena.arena_roster[blue_index].max_hp)), "AI lab blue starting health must use normalized creature health")
	assert(is_equal_approx(arena.rival_hp, float(arena.arena_roster[red_index].max_hp)), "AI lab red starting health must use normalized creature health")
	assert(is_equal_approx(arena.player_energy, float(arena.arena_roster[blue_index].max_energy)), "AI lab blue starting energy must use normalized creature energy")
	assert(is_equal_approx(arena.rival_energy, float(arena.arena_roster[red_index].max_energy)), "AI lab red starting energy must use normalized creature energy")
	arena.class_fused = not blue_class_fusion.is_empty()
	arena.element_fused = not blue_element_fusion.is_empty()
	arena.rival_class_fused = not red_class_fusion.is_empty()
	arena.rival_element_fused = not red_element_fusion.is_empty()
	arena.simulation_tick = 0
	arena.command_log.clear()
	for _tick in MAX_TICKS:
		if arena.ended:
			break
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move":Vector2.ZERO, "run":false, "guard":false})
	var winner := "blue" if arena.ended and arena._team_total_health(arena.player_team) > 0.0 else ("red" if arena.ended else "timeout")
	var result := {
		"blue_creature": str(roster[blue_index].id),
		"red_creature": str(roster[red_index].id),
		"blue_ai_style": str(arena.ai_blue_agent.style_id),
		"red_ai_style": str(arena.ai_red_agent.style_id),
		"blue_class_id": blue_class_id,
		"red_class_id": red_class_id,
		"blue_element_id": blue_element_id,
		"red_element_id": red_element_id,
		"blue_class_fusion_id": str(blue_class_fusion.get("id", "")),
		"red_class_fusion_id": str(red_class_fusion.get("id", "")),
		"blue_element_fusion_id": str(blue_element_fusion.get("id", "")),
		"red_element_fusion_id": str(red_element_fusion.get("id", "")),
		"equipment_id": equipment_id,
		"progression_level": progression_level,
		"seed": match_seed,
		"progression_stratum": str(arena._progression_capacity_stratum(progression_level).id),
		"winner": winner,
		"ticks": int(arena.match_telemetry.ticks),
		"blue_hp": snappedf(arena.player_hp, 0.001),
		"red_hp": snappedf(arena.rival_hp, 0.001),
		"blue_team_hp": snappedf(arena._team_total_health(arena.player_team), 0.001),
		"red_team_hp": snappedf(arena._team_total_health(arena.rival_team), 0.001),
		"metrics": arena.match_telemetry.duplicate(true),
		"final_hash": arena._simulation_state_hash()
	}
	arena.particles.clear()
	return result


func _winner_creature(result: Dictionary) -> String:
	if str(result.winner) == "timeout":
		return ""
	return str(result.blue_creature if str(result.winner) == "blue" else result.red_creature)


func _count_completed_matches() -> int:
	var count := 0
	for record in records:
		for field in ["a_blue", "b_blue"]:
			if str(record[field].winner) != "timeout":
				count += 1
	return count


func _count_team_completed_matches() -> int:
	var count := 0
	for record in team_records:
		for field in ["a_blue", "b_blue"]:
			if str(record[field].winner) != "timeout":
				count += 1
	return count


func _summarize_team_support() -> Dictionary:
	var summary := {"matches":team_records.size() * 2, "completed":0, "support_actions":0, "healing":0.0, "blue_wins":0, "red_wins":0, "timeouts":0}
	for record in team_records:
		for field in ["a_blue", "b_blue"]:
			var result: Dictionary = record[field]
			var winner := str(result.winner)
			if winner == "timeout":
				summary.timeouts += 1
				continue
			summary.completed += 1
			if winner == "blue":
				summary.blue_wins += 1
			else:
				summary.red_wins += 1
			summary.support_actions += int(result.metrics.blue_support_actions) + int(result.metrics.red_support_actions)
			summary.healing += float(result.metrics.blue_healing) + float(result.metrics.red_healing)
	return summary


func _count_invariant_pairs() -> int:
	var count := 0
	for record in records:
		if bool(record.winner_creature_side_invariant) and bool(record.winner_side_flipped):
			count += 1
	return count


func _count_style_pairs() -> int:
	var pairs := {}
	for record in records:
		pairs[str(record.style_pair_id)] = true
	return pairs.size()


func _count_class_element_pairs() -> int:
	var pairs := {}
	for record in records:
		if str(record.get("loadout_kind", "base")) != "base":
			continue
		pairs["%s|%s" % [record.class_a, record.element_a]] = true
		pairs["%s|%s" % [record.class_b, record.element_b]] = true
	return pairs.size()


func _summarize_styles() -> Dictionary:
	var summary: Dictionary = {}
	for style_id in CombatAgentScript.SUPPORTED_STYLES:
		var stats := {"matches":0,"completed":0,"timeouts":0,"wins":0,"losses":0,"damage_dealt":0.0,"duration_ticks":0,"hits":0,"projectile_starts":0,"projectile_hits":0,"special_starts":0,"special_hits":0}
		for record in records:
			for field in ["a_blue", "b_blue"]:
				var blue_style := str(record.style_a) if field == "a_blue" else str(record.style_b)
				var red_style := str(record.style_b) if field == "a_blue" else str(record.style_a)
				var match_record: Dictionary = record[field]
				if blue_style == style_id:
					_accumulate_style_result(stats, match_record, "blue")
				if red_style == style_id:
					_accumulate_style_result(stats, match_record, "red")
		var completed: int = int(stats.completed)
		stats["win_rate"] = snappedf(float(stats.wins) / float(maxi(1, completed)), 0.000001)
		stats["win_rate_95_wilson"] = _wilson_interval(int(stats.wins), maxi(1, completed))
		stats["mean_duration_seconds"] = float(stats.duration_ticks) / float(maxi(1, completed)) / 60.0
		stats["mean_damage_per_match"] = float(stats.damage_dealt) / float(maxi(1, completed))
		stats["projectile_hit_rate"] = snappedf(float(stats.projectile_hits) / float(maxi(1, int(stats.projectile_starts))), 0.000001)
		summary[style_id] = stats
	return summary


func _accumulate_style_result(stats: Dictionary, match_record: Dictionary, side: String) -> void:
	stats.matches = int(stats.matches) + 1
	var winner := str(match_record.get("winner", "timeout"))
	if winner == "timeout":
		stats.timeouts = int(stats.timeouts) + 1
		return
	stats.completed = int(stats.completed) + 1
	var won := winner == side
	stats.wins = int(stats.wins) + int(won)
	stats.losses = int(stats.losses) + int(not won)
	var prefix := "blue" if side == "blue" else "red"
	var metrics: Dictionary = match_record.metrics
	stats.duration_ticks = int(stats.duration_ticks) + int(metrics.ticks)
	stats.damage_dealt = float(stats.damage_dealt) + float(metrics["%s_damage" % prefix])
	stats.hits = int(stats.hits) + int(metrics["%s_hits" % prefix]) + int(metrics["%s_projectile_hits" % prefix])
	stats.projectile_starts = int(stats.projectile_starts) + int(metrics["%s_projectile_starts" % prefix])
	stats.projectile_hits = int(stats.projectile_hits) + int(metrics["%s_projectile_hits" % prefix])
	stats.special_starts = int(stats.special_starts) + int(metrics["%s_special_starts" % prefix])
	stats.special_hits = int(stats.special_hits) + int(metrics["%s_special_hits" % prefix])


func _summarize_loadout_dimension(dimension: String) -> Dictionary:
	var ids: Array = []
	if dimension == "class":
		var content: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/classes.json"))
		ids = content.get("classes", []).map(func(record: Dictionary) -> String: return str(record.id))
	elif dimension == "element":
		var content: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/elements.json"))
		ids = content.get("elements", []).map(func(record: Dictionary) -> String: return str(record.id))
	elif dimension == "class_fusion":
		var content: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/fusions.generated.json"))
		ids = content.get("class_fusions", []).map(func(record: Dictionary) -> String: return str(record.id))
	elif dimension == "element_fusion":
		var content: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/fusions.generated.json"))
		ids = content.get("element_fusions", []).map(func(record: Dictionary) -> String: return str(record.id))
	else:
		var pair_ids := {}
		for record in records:
			if str(record.get("loadout_kind", "base")) != "base":
				continue
			pair_ids["%s|%s" % [record.class_a, record.element_a]] = true
			pair_ids["%s|%s" % [record.class_b, record.element_b]] = true
		ids = pair_ids.keys()
	var output: Dictionary = {}
	for id in ids:
		output[id] = {"matches":0, "wins":0, "win_rate":0.0, "win_rate_95_wilson":[], "damage_dealt":0.0, "damage_dealt_per_match":0.0, "healing":0.0, "special_starts":0, "special_hits":0, "special_interruptions":0, "projectile_starts":0, "projectile_hits":0}
	for pair_record in records:
		var fused_dimension := dimension in ["class_fusion", "element_fusion"]
		if fused_dimension != (str(pair_record.get("loadout_kind", "base")) == "fused_class_and_element"):
			continue
		for field in ["a_blue", "b_blue"]:
			var match_record: Dictionary = pair_record[field]
			if str(match_record.winner) == "timeout":
				continue
			for side in ["blue", "red"]:
				var loadout_id := ""
				if dimension == "class_fusion" or dimension == "element_fusion":
					var fusion_type := "class" if dimension == "class_fusion" else "element"
					loadout_id = str(match_record["%s_%s_fusion_id" % [side, fusion_type]])
				elif dimension == "class_element":
					loadout_id = "%s|%s" % [match_record["%s_class_id" % side], match_record["%s_element_id" % side]]
				else:
					var id_field := "%s_%s_id" % [side, dimension]
					loadout_id = str(match_record[id_field])
				if not output.has(loadout_id):
					continue
				var stats: Dictionary = output[loadout_id]
				stats.matches = int(stats.matches) + 1
				var won: bool = str(match_record.winner) == side
				if won:
					stats.wins = int(stats.wins) + 1
				stats.damage_dealt = float(stats.damage_dealt) + float(match_record.metrics["%s_damage" % side])
				stats.healing = float(stats.healing) + float(match_record.metrics["%s_healing" % side])
				stats.special_starts = int(stats.special_starts) + int(match_record.metrics["%s_special_starts" % side])
				stats.special_hits = int(stats.special_hits) + int(match_record.metrics["%s_special_hits" % side])
				stats.special_interruptions = int(stats.special_interruptions) + int(match_record.metrics["%s_special_interruptions" % side])
				stats.projectile_starts = int(stats.projectile_starts) + int(match_record.metrics["%s_projectile_starts" % side])
				stats.projectile_hits = int(stats.projectile_hits) + int(match_record.metrics["%s_projectile_hits" % side])
				output[loadout_id] = stats
	for id in ids:
		var stats: Dictionary = output[id]
		var n := maxi(1, int(stats.matches))
		stats.win_rate = snappedf(float(stats.wins) / float(n), 0.000001)
		stats.win_rate_95_wilson = _wilson_interval(int(stats.wins), n)
		stats.damage_dealt_per_match = snappedf(float(stats.damage_dealt) / float(n), 0.001)
		stats.projectile_hit_rate = snappedf(float(stats.projectile_hits) / float(maxi(1, int(stats.projectile_starts))), 0.000001)
		output[id] = stats
	return output


func _wilson_interval(wins: int, sample_count: int) -> Array[float]:
	var z := 1.96
	var n := float(maxi(1, sample_count))
	var rate := float(wins) / n
	var denominator := 1.0 + z * z / n
	var center := (rate + z * z / (2.0 * n)) / denominator
	var margin := z * sqrt((rate * (1.0 - rate) / n) + (z * z / (4.0 * n * n))) / denominator
	return [snappedf(clampf(center - margin, 0.0, 1.0), 0.000001), snappedf(clampf(center + margin, 0.0, 1.0), 0.000001)]


func _build_anomaly_report(summaries: Dictionary) -> Dictionary:
	var anomalies: Array[Dictionary] = []
	var summary := {"side_mirror_divergences":0, "unresolved_matches":0, "loadout_win_rate_ci_excludes_50pct":0}
	for pair_record in records:
		if not bool(pair_record.winner_creature_side_invariant):
			anomalies.append({"kind":"side_mirror_divergence", "style_a":pair_record.style_a, "style_b":pair_record.style_b, "loadout_kind":pair_record.loadout_kind, "creature_a":pair_record.creature_a, "creature_b":pair_record.creature_b, "class_a":pair_record.class_a, "class_b":pair_record.class_b, "element_a":pair_record.element_a, "element_b":pair_record.element_b, "class_fusion_a":pair_record.get("class_fusion_a", ""), "class_fusion_b":pair_record.get("class_fusion_b", ""), "element_fusion_a":pair_record.get("element_fusion_a", ""), "element_fusion_b":pair_record.get("element_fusion_b", "")})
		for match_key in ["a_blue", "b_blue"]:
			if str(pair_record[match_key].winner) == "timeout":
				anomalies.append({"kind":"unresolved_match", "style_id":pair_record.style_id, "loadout_kind":pair_record.loadout_kind, "creature_a":pair_record.creature_a, "creature_b":pair_record.creature_b, "orientation":match_key})
	for dimension in summaries:
		for loadout_id in summaries[dimension]:
			var stats: Dictionary = summaries[dimension][loadout_id]
			if int(stats.matches) < 6:
				continue
			var interval: Array = stats.win_rate_95_wilson
			if float(interval[0]) > 0.5 or float(interval[1]) < 0.5:
				anomalies.append({"kind":"loadout_win_rate_ci_excludes_50pct", "dimension":dimension, "loadout_id":loadout_id, "matches":stats.matches, "wins":stats.wins, "win_rate":stats.win_rate, "win_rate_95_wilson":interval})
	for anomaly in anomalies:
		match str(anomaly.kind):
			"side_mirror_divergence": summary.side_mirror_divergences += 1
			"unresolved_match": summary.unresolved_matches += 1
			"loadout_win_rate_ci_excludes_50pct": summary.loadout_win_rate_ci_excludes_50pct += 1
	return {"summary":summary, "records":anomalies}


func _mean(values: Array[float]) -> float:
	if values.is_empty():
		return 0.0
	var total := 0.0
	for value in values:
		total += value
	return snappedf(total / float(values.size()), 0.000001)
