extends RefCounted

const SCHEMA_VERSION := 2
const MAX_LEVEL := 100

var save_path := "user://anima_wilds_profile.json"
var creatures: Dictionary = {}
var rewarded_match_claims: Dictionary = {}
var xp_curve := {"base":75.0, "linear":25.0, "quadratic":8.0}


func _init(path: String = "user://anima_wilds_profile.json") -> void:
	save_path = path
	_load_xp_curve()
	_load()


func get_progress(creature_id: String) -> Dictionary:
	if not creatures.has(creature_id):
		creatures[creature_id] = _new_progress()
	return creatures[creature_id]


func level_for(creature_id: String) -> int:
	return int(get_progress(creature_id).level)


func xp_to_next(level: int) -> int:
	if level >= MAX_LEVEL:
		return 0
	var bounded_level := maxi(1, level)
	var value := float(xp_curve.base) + float(xp_curve.linear) * float(bounded_level) + float(xp_curve.quadratic) * float(bounded_level * bounded_level)
	return roundi(value)


func _load_xp_curve() -> void:
	var file := FileAccess.open("res://content/progression_rules.json", FileAccess.READ)
	if file == null:
		push_warning("Progression rules are unavailable; using the specification curve defaults.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary or int(parsed.get("schema_version", 0)) != 1 or not parsed.get("xp_curve", {}) is Dictionary:
		push_warning("Progression rules are invalid; using the specification curve defaults.")
		return
	var candidate: Dictionary = parsed.xp_curve
	for key in ["base", "linear", "quadratic"]:
		if not candidate.has(key) or not is_finite(float(candidate.get(key, -1.0))) or float(candidate.get(key, -1.0)) < 0.0:
			push_warning("Progression XP curve is invalid; using the specification curve defaults.")
			return
	xp_curve = {"base":float(candidate.base), "linear":float(candidate.linear), "quadratic":float(candidate.quadratic)}


func grant_xp(creature_id: String, amount: int) -> Dictionary:
	var progress := get_progress(creature_id)
	var earned := maxi(0, amount)
	progress.xp_total = int(progress.xp_total) + earned
	if int(progress.level) < MAX_LEVEL:
		progress.xp_current = int(progress.xp_current) + earned
	var levels_gained := 0
	while int(progress.level) < MAX_LEVEL and int(progress.xp_current) >= xp_to_next(int(progress.level)):
		progress.xp_current = int(progress.xp_current) - xp_to_next(int(progress.level))
		progress.level = int(progress.level) + 1
		levels_gained += 1
	if int(progress.level) >= MAX_LEVEL:
		progress.xp_current = 0
	creatures[creature_id] = progress
	_save()
	return {"earned": earned, "levels_gained": levels_gained, "level": int(progress.level), "xp_current": int(progress.xp_current), "xp_to_next": xp_to_next(int(progress.level))}


func record_match(creature_id: String, won: bool, engaged: bool) -> Dictionary:
	var progress := get_progress(creature_id)
	progress.matches = int(progress.matches) + 1
	if won:
		progress.wins = int(progress.wins) + 1
	creatures[creature_id] = progress
	var reward := (25 if engaged else 0) + (100 if won and engaged else 0)
	var result := grant_xp(creature_id, reward)
	result["matches"] = int(get_progress(creature_id).matches)
	result["wins"] = int(get_progress(creature_id).wins)
	return result


func record_match_once(match_id: String, creature_id: String, won: bool, engaged: bool) -> Dictionary:
	if match_id.is_empty() or creature_id.is_empty():
		return {"recorded": false, "error": "match_and_creature_required"}
	var claim_id := "%s|%s" % [match_id, creature_id]
	if rewarded_match_claims.has(claim_id):
		var existing := get_progress(creature_id)
		return {"recorded": false, "earned": 0, "matches": int(existing.matches), "wins": int(existing.wins), "level": int(existing.level)}
	var had_previous_progress := creatures.has(creature_id)
	var previous_progress: Dictionary = creatures[creature_id].duplicate(true) if had_previous_progress else {}
	var progress := get_progress(creature_id)
	progress.matches = int(progress.matches) + 1
	if won:
		progress.wins = int(progress.wins) + 1
	var earned := (25 if engaged else 0) + (100 if won and engaged else 0)
	progress.xp_total = int(progress.xp_total) + earned
	if int(progress.level) < MAX_LEVEL:
		progress.xp_current = int(progress.xp_current) + earned
	var levels_gained := 0
	while int(progress.level) < MAX_LEVEL and int(progress.xp_current) >= xp_to_next(int(progress.level)):
		progress.xp_current = int(progress.xp_current) - xp_to_next(int(progress.level))
		progress.level = int(progress.level) + 1
		levels_gained += 1
	if int(progress.level) >= MAX_LEVEL:
		progress.xp_current = 0
	creatures[creature_id] = progress
	rewarded_match_claims[claim_id] = true
	if not _save():
		if had_previous_progress:
			creatures[creature_id] = previous_progress
		else:
			creatures.erase(creature_id)
		rewarded_match_claims.erase(claim_id)
		return {"recorded": false, "earned": 0, "error": "profile_save_failed"}
	return {
		"recorded": true, "earned": earned, "levels_gained": levels_gained,
		"level": int(progress.level), "xp_current": int(progress.xp_current),
		"xp_to_next": xp_to_next(int(progress.level)), "matches": int(progress.matches), "wins": int(progress.wins)
	}


func _new_progress() -> Dictionary:
	return {"level": 1, "xp_current": 0, "xp_total": 0, "matches": 0, "wins": 0}


func _load() -> void:
	if not FileAccess.file_exists(save_path):
		return
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		push_warning("Could not read local player profile: %s" % save_path)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	var stored_schema := int(parsed.get("schema_version", 0)) if parsed is Dictionary else 0
	if not parsed is Dictionary or stored_schema < 1 or stored_schema > SCHEMA_VERSION or not parsed.get("creatures", {}) is Dictionary:
		push_warning("Local player profile is invalid; starting with a clean profile in memory.")
		return
	var claims_value: Variant = parsed.get("rewarded_match_claims", {})
	if claims_value is Dictionary:
		rewarded_match_claims = claims_value.duplicate(true)
	for creature_id in parsed.creatures:
		var value: Variant = parsed.creatures[creature_id]
		if not value is Dictionary:
			continue
		var progress := _new_progress()
		progress.level = clampi(int(value.get("level", 1)), 1, MAX_LEVEL)
		progress.xp_total = maxi(0, int(value.get("xp_total", 0)))
		progress.xp_current = clampi(int(value.get("xp_current", 0)), 0, maxi(0, xp_to_next(int(progress.level)) - 1))
		progress.matches = maxi(0, int(value.get("matches", 0)))
		progress.wins = clampi(int(value.get("wins", 0)), 0, int(progress.matches))
		creatures[str(creature_id)] = progress


func _save() -> bool:
	var temp_path := save_path + ".tmp"
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		push_warning("Could not write local player profile: %s" % temp_path)
		return false
	file.store_string(JSON.stringify({"schema_version": SCHEMA_VERSION, "creatures": creatures, "rewarded_match_claims": rewarded_match_claims}, "\t") + "\n")
	file.flush()
	file.close()
	var temp_absolute := ProjectSettings.globalize_path(temp_path)
	var destination_absolute := ProjectSettings.globalize_path(save_path)
	var error := DirAccess.rename_absolute(temp_absolute, destination_absolute)
	if error != OK:
		if FileAccess.file_exists(save_path):
			DirAccess.remove_absolute(destination_absolute)
		error = DirAccess.rename_absolute(temp_absolute, destination_absolute)
	if error != OK:
		push_warning("Could not replace local player profile: %s" % save_path)
	return error == OK
