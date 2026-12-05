extends RefCounted

const SCHEMA_VERSION := 2
const DEFAULT_SAVE_PATH := "user://anima_wilds_rpg_battle_ledger.json"
const BattleScript := preload("res://scripts/rpg_battle.gd")
const ACTIONS := ["strike", "guard", "protect", "swap", "heal", "synergy", "pass"]
const RULES_PATH := "res://content/rpg_rules.json"
const SYNERGY_PATH := "res://content/rpg_synergies.json"
const ENVIRONMENT_PATH := "res://content/rpg_environments.json"
const DERIVED_EVENTS := ["status_tick", "environment_tick"]

var save_path := DEFAULT_SAVE_PATH
var matches: Array[Dictionary] = []
var load_error := ""


func _init(path: String = DEFAULT_SAVE_PATH) -> void:
	save_path = path
	_load()


func record_completed_match(state: Dictionary) -> Dictionary:
	var result: Dictionary = state.get("result", {})
	if not bool(result.get("finished", false)):
		return {"ok": false, "error": "match_not_finished"}
	var record := _build_record(state)
	var validation_error := _validate_record(record)
	if not validation_error.is_empty():
		return {"ok": false, "error": validation_error}
	var existing_index := _index_for_id(str(record.match_id))
	if existing_index >= 0:
		return {"ok": true, "recorded": false, "record": matches[existing_index].duplicate(true)}
	matches.append(record)
	var save_error := _save()
	if not save_error.is_empty():
		matches.pop_back()
		return {"ok": false, "error": save_error}
	return {"ok": true, "recorded": true, "record": record.duplicate(true)}


func replay_record(record: Dictionary) -> Dictionary:
	var validation_error := _validate_record(record)
	if not validation_error.is_empty():
		return {"ok": false, "error": validation_error}
	var teams: Dictionary = record.teams
	var blue_ids: Array[String] = []
	var red_ids: Array[String] = []
	for species_id in teams.blue:
		blue_ids.append(str(species_id))
	for species_id in teams.red:
		red_ids.append(str(species_id))
	var engine = BattleScript.new(int(record.seed))
	engine.start_match(blue_ids.size(), blue_ids, red_ids, str(record.environment_id))
	for event_value in record.events:
		var event: Dictionary = event_value
		var action_id := str(event.get("action", ""))
		if DERIVED_EVENTS.has(action_id):
			continue
		var actor_id := str(event.get("actor", ""))
		var target_id := str(event.get("requested_target", event.get("target", "")))
		var synergy_id := str(event.get("synergy_id", ""))
		var action_result: Dictionary = engine.submit_action(actor_id, action_id, target_id, synergy_id)
		if not bool(action_result.get("ok", false)):
			return {"ok": false, "error": "replay_action_rejected", "event": event.duplicate(true), "detail": str(action_result.get("error", ""))}
	var replay_hash := engine.state_hash()
	return {
		"ok": replay_hash == str(record.final_state_hash) and engine.result == record.result,
		"state_hash": replay_hash,
		"result": engine.result.duplicate(true),
		"state": engine.get_state()
	}


func get_record(match_id: String) -> Dictionary:
	var index := _index_for_id(match_id)
	return matches[index].duplicate(true) if index >= 0 else {}


func _build_record(state: Dictionary) -> Dictionary:
	var teams := {"blue": [], "red": []}
	for unit_value in state.get("combatants", {}).values():
		var unit: Dictionary = unit_value
		teams[str(unit.team_id)].append({"slot": int(unit.slot), "species_id": str(unit.species_id)})
	for side in ["blue", "red"]:
		teams[side].sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.slot) < int(b.slot))
		var species: Array[String] = []
		for entry in teams[side]:
			species.append(str(entry.species_id))
		teams[side] = species
	var stable_record := {
		"seed": int(state.seed),
		"rules_version": str(state.rules_version),
		"fighter_profile_catalog_version": str(state.fighter_profile_catalog_version),
		"synergy_catalog_version": str(state.synergy_catalog_version),
		"environment_catalog_version": str(state.environment_catalog_version),
		"environment_id": str(state.environment_id),
		"teams": teams,
		"events": state.get("history", []).duplicate(true),
		"result": state.get("result", {}).duplicate(true),
		"final_state_hash": _state_hash(state)
	}
	var record := stable_record.duplicate(true)
	record["schema_version"] = SCHEMA_VERSION
	record["match_id"] = _hash_stable_value(stable_record)
	return record


func _state_hash(state: Dictionary) -> String:
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(JSON.stringify(state, "", true).to_utf8_buffer())
	return context.finish().hex_encode()


func _validate_record(record: Dictionary) -> String:
	if int(record.get("schema_version", 0)) != SCHEMA_VERSION:
		return "unsupported_record_schema"
	if str(record.get("match_id", "")).length() != 64 or str(record.get("final_state_hash", "")).length() != 64:
		return "invalid_hash_length"
	if not record.get("teams", {}) is Dictionary or not record.get("events", []) is Array or not record.get("result", {}) is Dictionary:
		return "invalid_record_shape"
	var teams: Dictionary = record.teams
	for side in ["blue", "red"]:
		if not teams.get(side, []) is Array or teams[side].is_empty() or teams[side].size() > 4:
			return "invalid_team_size"
		for species_id in teams[side]:
			if not species_id is String or species_id.is_empty():
				return "invalid_team_species"
	if teams.blue.size() != teams.red.size():
		return "invalid_team_size"
	for event_value in record.events:
		if not event_value is Dictionary:
			return "invalid_event"
		var event_action := str(event_value.get("action", ""))
		if not ACTIONS.has(event_action) and not DERIVED_EVENTS.has(event_action):
			return "invalid_event"
		if not DERIVED_EVENTS.has(event_action) and str(event_value.get("actor", "")).is_empty():
			return "invalid_event_actor"
	if not bool(record.result.get("finished", false)) or str(record.result.get("winner", "")) not in ["blue", "red"]:
		return "invalid_match_result"
	if str(record.get("environment_id", "")).is_empty() or str(record.get("rules_version", "")).is_empty() or str(record.get("fighter_profile_catalog_version", "")).is_empty() or str(record.get("synergy_catalog_version", "")).is_empty() or str(record.get("environment_catalog_version", "")).is_empty():
		return "missing_rules_or_environment"
	var rules := _read_catalog(RULES_PATH)
	var fighter_profiles := _read_catalog(BattleScript.FIGHTER_PROFILE_PATH)
	var synergies := _read_catalog(SYNERGY_PATH)
	var environments := _read_catalog(ENVIRONMENT_PATH)
	if rules.is_empty() or fighter_profiles.is_empty() or synergies.is_empty() or environments.is_empty():
		return "current_catalog_unavailable"
	if str(record.rules_version) != str(rules.get("rules_version", "")) or str(record.fighter_profile_catalog_version) != str(fighter_profiles.get("catalog_version", "")) or str(record.synergy_catalog_version) != str(synergies.get("catalog_version", "")) or str(record.environment_catalog_version) != str(environments.get("catalog_version", "")):
		return "record_catalog_version_mismatch"
	var environment_ids: Array[String] = []
	for environment in environments.get("environments", []):
		environment_ids.append(str(environment.get("id", "")))
	if not environment_ids.has(str(record.environment_id)):
		return "unknown_record_environment"
	if str(record.match_id) != _match_id_for(record):
		return "match_id_integrity_mismatch"
	return ""


func _read_catalog(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	return parsed if parsed is Dictionary else {}


func _match_id_for(record: Dictionary) -> String:
	var stable_record := {
		"seed": int(record.seed),
		"rules_version": str(record.rules_version),
		"fighter_profile_catalog_version": str(record.fighter_profile_catalog_version),
		"synergy_catalog_version": str(record.synergy_catalog_version),
		"environment_catalog_version": str(record.environment_catalog_version),
		"environment_id": str(record.environment_id),
		"teams": record.teams,
		"events": record.events,
		"result": record.result,
		"final_state_hash": str(record.final_state_hash)
	}
	return _hash_stable_value(stable_record)


func _hash_stable_value(value: Variant) -> String:
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(JSON.stringify(_canonicalize(value), "", true).to_utf8_buffer())
	return context.finish().hex_encode()


func _canonicalize(value: Variant) -> Variant:
	if value is int or value is float:
		return float(value)
	if value is Dictionary:
		var normalized := {}
		var keys: Array = value.keys()
		keys.sort()
		for key in keys:
			normalized[key] = _canonicalize(value[key])
		return normalized
	if value is Array:
		var normalized: Array = []
		for item in value:
			normalized.append(_canonicalize(item))
		return normalized
	return value


func _index_for_id(match_id: String) -> int:
	for index in range(matches.size()):
		if str(matches[index].get("match_id", "")) == match_id:
			return index
	return -1


func _load() -> void:
	if not FileAccess.file_exists(save_path):
		return
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		load_error = "ledger_unreadable"
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary or int(parsed.get("schema_version", 0)) != SCHEMA_VERSION or not parsed.get("matches", []) is Array:
		load_error = "ledger_schema_or_shape_invalid"
		return
	for record_value in parsed.matches:
		if not record_value is Dictionary:
			load_error = "ledger_record_not_object"
			continue
		var record: Dictionary = record_value
		var validation_error := _validate_record(record)
		if validation_error.is_empty() and _index_for_id(str(record.match_id)) < 0:
			matches.append(record.duplicate(true))
		elif not validation_error.is_empty():
			load_error = validation_error


func _save() -> String:
	var temporary_path := save_path + ".tmp"
	var file := FileAccess.open(temporary_path, FileAccess.WRITE)
	if file == null:
		return "ledger_write_failed"
	file.store_string(JSON.stringify({"schema_version": SCHEMA_VERSION, "matches": matches}, "\t") + "\n")
	file.flush()
	file.close()
	var error := DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary_path), ProjectSettings.globalize_path(save_path))
	if error != OK:
		if FileAccess.file_exists(save_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
		error = DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary_path), ProjectSettings.globalize_path(save_path))
	return "" if error == OK else "ledger_replace_failed"
