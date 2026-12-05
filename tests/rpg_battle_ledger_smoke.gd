extends SceneTree

const BattleScript := preload("res://scripts/rpg_battle.gd")
const LedgerScript := preload("res://scripts/rpg_battle_ledger.gd")
const ProfileStoreScript := preload("res://scripts/profile_store.gd")


func _initialize() -> void:
	_run()


func _run() -> void:
	var ledger_path := "user://rpg_battle_ledger_smoke.json"
	var profile_path := "user://rpg_battle_ledger_profile_smoke.json"
	_remove_save(ledger_path)
	_remove_save(profile_path)
	var battle = BattleScript.new(2408)
	var blue: Array[String] = ["ember_fox", "amber_beetle"]
	var red: Array[String] = ["moss_badger", "river_otter"]
	battle.start_match(2, blue, red, "ember_cairn")
	var protect_used := false
	var synergy_used := false
	var action_limit := 250
	while not battle.result.finished and action_limit > 0:
		action_limit -= 1
		var actor_id := str(battle.current_actor_id())
		assert(not actor_id.is_empty(), "unfinished replayable match must have an active actor")
		var response: Dictionary = {}
		if actor_id == "red:1" and not protect_used and battle.legal_targets(actor_id, "protect").has("red:0"):
			response = battle.submit_action(actor_id, "protect", "red:0")
			protect_used = true
		elif actor_id == "blue:0" and not synergy_used and not battle.available_synergies(actor_id).is_empty():
			response = battle.submit_action(actor_id, "synergy", "red:0", "cinder_squall")
			synergy_used = true
		else:
			var targets: Array[String] = battle.legal_targets(actor_id, "strike")
			if not targets.is_empty():
				response = battle.submit_action(actor_id, "strike", targets[0])
			else:
				response = battle.submit_action(actor_id, "pass")
		assert(bool(response.get("ok", false)), "ledger test actions should be accepted by the battle engine")
	assert(action_limit > 0 and protect_used and synergy_used, "scripted team tactics should reach a terminal 2v2 result")
	var redirected_synergy := false
	for event in battle.history:
		if str(event.get("action", "")) == "synergy" and str(event.get("requested_target", "")) == "red:0":
			redirected_synergy = bool(event.get("protected_ally", false)) and str(event.get("target", "")) == "red:1"
	assert(redirected_synergy, "event log should preserve the requested target separately from protection redirection")

	var ledger = LedgerScript.new(ledger_path)
	var saved: Dictionary = ledger.record_completed_match(battle.get_state())
	assert(bool(saved.ok) and bool(saved.recorded), "terminal match should persist to the local ledger")
	var record: Dictionary = saved.record
	assert(ledger._validate_record(record).is_empty(), "newly built records should validate before persistence")
	assert(int(record.schema_version) == 2, "ledger schema v2 should persist RPG fighter-profile provenance")
	assert(str(record.rules_version) == "0.5.0" and str(record.fighter_profile_catalog_version) == "0.1.0" and str(record.environment_id) == "ember_cairn", "record should pin tactical rules, fighter profile and environment")
	assert(record.events.size() == battle.history.size() and str(record.final_state_hash) == battle.state_hash(), "record should keep ordered engine events and final state hash")
	var replay: Dictionary = ledger.replay_record(record)
	if not bool(replay.get("ok", false)):
		print("ledger replay diagnostic: ", JSON.stringify(replay, "\t"))
		quit(1)
		return
	assert(str(replay.state_hash) == battle.state_hash(), "ledger replay should reproduce the exact terminal state hash")
	var duplicate: Dictionary = ledger.record_completed_match(battle.get_state())
	assert(bool(duplicate.ok) and not bool(duplicate.recorded) and ledger.matches.size() == 1, "same deterministic match should be deduplicated")
	var reloaded = LedgerScript.new(ledger_path)
	var loaded_record: Dictionary = reloaded.get_record(str(record.match_id))
	if reloaded.matches.size() != 1 or loaded_record.is_empty():
		print("ledger reload diagnostic: count=", reloaded.matches.size(), " error=", reloaded.load_error)
		var parsed_ledger: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ledger_path))
		var disk_record: Dictionary = parsed_ledger.matches[0]
		for field in ["seed", "rules_version", "synergy_catalog_version", "environment_catalog_version", "environment_id", "teams", "events", "result", "final_state_hash"]:
			if JSON.stringify(ledger._canonicalize(record[field])) != JSON.stringify(ledger._canonicalize(disk_record[field])):
				print("record field differs after disk roundtrip: ", field)
		quit(1)
		return
	assert(str(loaded_record.get("final_state_hash", "")) == str(record.final_state_hash) and loaded_record.get("events", []).size() == record.events.size() and loaded_record.get("teams", {}) == record.teams, "reloaded ledger should preserve match state, teams and ordered event count")
	assert(bool(reloaded.replay_record(loaded_record).ok), "reloaded match should remain replayable")
	var malformed := record.duplicate(true)
	malformed.teams.blue = []
	assert(str(reloaded.replay_record(malformed).error) == "invalid_team_size", "malformed records should be rejected before replay")
	var stale_version := record.duplicate(true)
	stale_version.rules_version = "0.0.0"
	assert(str(reloaded.replay_record(stale_version).error) == "record_catalog_version_mismatch", "records from incompatible tactical content versions should be rejected")
	var altered_record := record.duplicate(true)
	altered_record.seed += 1
	assert(str(reloaded.replay_record(altered_record).error) == "match_id_integrity_mismatch", "tampered stable record payload should be rejected")

	var fixture := FileAccess.open(profile_path, FileAccess.WRITE)
	fixture.store_string(JSON.stringify({"schema_version": 1, "creatures": {"ember_fox": {"level": 1, "xp_current": 0, "xp_total": 0, "matches": 0, "wins": 0}}}))
	fixture.close()
	var profile = ProfileStoreScript.new(profile_path)
	var match_id := str(record.match_id)
	var first_claim: Dictionary = profile.record_match_once(match_id, "ember_fox", true, true)
	assert(bool(first_claim.recorded) and int(first_claim.earned) == 125, "migrated profile should atomically claim a match reward once")
	profile = ProfileStoreScript.new(profile_path)
	var duplicate_claim: Dictionary = profile.record_match_once(match_id, "ember_fox", true, true)
	assert(not bool(duplicate_claim.recorded) and int(profile.get_progress("ember_fox").matches) == 1, "persisted reward claim should survive reload without duplicating XP or wins")
	var stored_profile: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(profile_path))
	assert(int(stored_profile.schema_version) == 2, "profile save should migrate the legacy schema and persist reward claims")
	_remove_save(ledger_path)
	_remove_save(profile_path)
	print("rpg_battle_ledger_smoke: PASS (versioned match record, requested/redirected targets, exact replay hash, reload, dedupe and profile migration/idempotency)")
	quit(0)


func _remove_save(path: String) -> void:
	var absolute := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(absolute)
	if FileAccess.file_exists(path + ".tmp"):
		DirAccess.remove_absolute(absolute + ".tmp")
