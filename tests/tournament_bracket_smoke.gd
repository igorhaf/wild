extends SceneTree

const TournamentBracketScript = preload("res://scripts/tournament_bracket.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var bracket = TournamentBracketScript.new()
	var entrants: Array[Dictionary] = [
		{"participant_id":"player-01", "creature_id":"ember_fox", "kind":"human"},
		{"participant_id":"bot-02", "creature_id":"moss_badger", "kind":"ai"},
		{"participant_id":"bot-03", "creature_id":"river_otter", "kind":"ai"},
		{"participant_id":"bot-04", "creature_id":"amber_beetle", "kind":"ai"}
	]
	var created: Dictionary = bracket.create_tournament(entrants, 20261204)
	assert(created.ok, "four legal entrants should create a tournament under the published rules")
	var record: Dictionary = created.record
	var repeated: Dictionary = bracket.create_tournament(entrants, 20261204)
	assert(repeated.ok and repeated.record.participants == record.participants, "same seed and entrants should produce identical seeding")
	var reversed_entrants: Array[Dictionary] = [entrants[3], entrants[2], entrants[1], entrants[0]]
	var input_order_variant: Dictionary = bracket.create_tournament(reversed_entrants, 20261204)
	assert(input_order_variant.ok and input_order_variant.record.participants == record.participants, "seeding should not depend on entrant submission order")
	var illegal_entrants := entrants.duplicate(true)
	illegal_entrants[3].creature_id = "unknown_creature"
	assert(not bracket.create_tournament(illegal_entrants, 20261204).ok, "unlisted creatures should be rejected by public rules")
	assert(record.rules_version == "1.0.0" and str(record.rules_sha256).length() == 64, "record should pin public rule version and exact rules file hash")
	assert(record.matches.size() == 3 and record.matches[0].match_id == "R1-M1" and record.matches[2].status == "locked", "four entrants should generate two semifinals and a locked final")
	var early_final: Dictionary = bracket.record_match(record, "R2-M1", str(record.participants[0].participant_id), 1, 0)
	assert(not early_final.ok, "final should not resolve before both semifinal winners exist")
	var wrong_score: Dictionary = bracket.record_match(record, "R1-M1", str(record.matches[0].participant_a), 0, 0)
	assert(not wrong_score.ok, "a completed match must have one winner according to the published series target")
	var score_over_target: Dictionary = bracket.record_match(record, "R1-M1", str(record.matches[0].participant_a), 2, 0)
	assert(not score_over_target.ok, "a match score cannot exceed the published first-to target")
	var semi_a_winner := str(record.matches[0].participant_a)
	var semi_b_winner := str(record.matches[1].participant_b)
	assert(bracket.record_match(record, "R1-M1", semi_a_winner, 1, 0).ok, "first semifinal should accept a legal result")
	assert(record.matches[2].status == "locked", "one semifinal alone must not unlock the final")
	var second_semifinal: Dictionary = bracket.record_match(record, "R1-M2", semi_b_winner, 0, 1)
	assert(second_semifinal.ok, "second semifinal should accept a legal result: %s" % str(second_semifinal.get("error", "")))
	assert(record.matches[2].status == "pending" and record.matches[2].participant_a == semi_a_winner and record.matches[2].participant_b == semi_b_winner, "final should pair the two verified semifinal winners")
	assert(bracket.record_match(record, "R1-M1", semi_a_winner, 1, 0).ok == false, "a completed semifinal cannot be submitted twice")
	var champion := semi_a_winner
	assert(bracket.record_match(record, "R2-M1", champion, 1, 0).ok, "final should accept a winner from its two participants")
	assert(record.status == "complete" and record.champion_id == champion, "the final winner should become the recorded champion")
	assert(bracket.validate_record(record).ok, "completed bracket record should validate against its pinned rules")
	var tampered := record.duplicate(true)
	tampered.rules_sha256 = "0".repeat(64)
	assert(not bracket.validate_record(tampered).ok, "tampered or stale tournament rules should invalidate the result record")
	var tampered_score := record.duplicate(true)
	tampered_score.matches[2].score_b = 3
	assert(not bracket.validate_record(tampered_score).ok, "result validation should detect a champion inconsistent with the submitted score")
	var output_path := "user://tournament_bracket_smoke_record.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(output_path))
	assert(bracket.save_record(record, output_path), "completed tournament record should save locally")
	var saved_file := FileAccess.open(output_path, FileAccess.READ)
	var parser := JSON.new()
	assert(saved_file != null and parser.parse(saved_file.get_as_text()) == OK, "saved tournament record should be valid JSON")
	assert(bracket.validate_record(parser.data).ok, "saved result should remain verifiable after reload")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(output_path))
	print("tournament_bracket_smoke: PASS (version-pinned rules, seeded four-entrant elimination, legal results, champion and local record validation)")
	quit(0)
