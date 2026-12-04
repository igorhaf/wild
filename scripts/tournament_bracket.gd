extends RefCounted
class_name TournamentBracket

const RULES_PATH := "res://content/tournament_rules.json"


func load_rules() -> Dictionary:
	var file := FileAccess.open(RULES_PATH, FileAccess.READ)
	if file == null:
		return {}
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK:
		return {}
	return parser.data if parser.data is Dictionary else {}


func create_tournament(entrants: Array[Dictionary], seed: int) -> Dictionary:
	var rules := load_rules()
	var validation := _validate_entrants(entrants, rules)
	if not bool(validation.ok):
		return {"ok":false, "error":str(validation.error)}
	var ordered := entrants.duplicate(true)
	ordered.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var a_key := _seed_key(seed, a)
		var b_key := _seed_key(seed, b)
		return a_key < b_key if a_key != b_key else str(a.participant_id) < str(b.participant_id)
	)
	var seeded_ids: Array[String] = []
	var participant_records: Array[Dictionary] = []
	var by_id: Dictionary = {}
	for index in ordered.size():
		var entrant: Dictionary = ordered[index]
		var participant_id := str(entrant.participant_id)
		seeded_ids.append(participant_id)
		var record := {"participant_id":participant_id, "creature_id":str(entrant.creature_id), "kind":str(entrant.kind), "seed":index + 1}
		participant_records.append(record)
		by_id[participant_id] = record
	var rules_sha256 := _rules_sha256()
	var semifinal_a := {"match_id":"R1-M1", "participant_a":seeded_ids[0], "participant_b":seeded_ids[3], "score_a":null, "score_b":null, "winner_id":"", "status":"pending"}
	var semifinal_b := {"match_id":"R1-M2", "participant_a":seeded_ids[1], "participant_b":seeded_ids[2], "score_a":null, "score_b":null, "winner_id":"", "status":"pending"}
	var final_match := {"match_id":"R2-M1", "participant_a":"", "participant_b":"", "score_a":null, "score_b":null, "winner_id":"", "status":"locked"}
	return {
		"ok":true,
		"record":{
			"rules_id":str(rules.rules_id),
			"rules_version":str(rules.rules_version),
			"rules_sha256":rules_sha256,
			"seed":seed,
			"seed_algorithm":str(rules.seeding.algorithm),
			"participants":participant_records,
			"rounds":[[semifinal_a, semifinal_b], [final_match]],
			"matches":[semifinal_a, semifinal_b, final_match],
			"champion_id":"",
			"status":"in_progress"
		}
	}


func record_match(record: Dictionary, match_id: String, winner_id: String, score_a: int, score_b: int) -> Dictionary:
	if not bool(_record_uses_current_rules(record).ok):
		return {"ok":false, "error":"record rule version or SHA-256 does not match the current public rules"}
	var match_index := _find_match_index(record, match_id)
	if match_index < 0:
		return {"ok":false, "error":"unknown match id"}
	var tournament_match: Dictionary = record.matches[match_index]
	if str(tournament_match.status) != "pending":
		return {"ok":false, "error":"match is not ready to resolve"}
	var first_to := int(load_rules().format.series_first_to)
	if score_a < 0 or score_b < 0 or score_a > first_to or score_b > first_to or (score_a == first_to) == (score_b == first_to):
		return {"ok":false, "error":"score must have exactly one participant reach the series win target"}
	var expected_winner := str(tournament_match.participant_a) if score_a > score_b else str(tournament_match.participant_b)
	if winner_id != expected_winner:
		return {"ok":false, "error":"winner does not match the submitted score"}
	tournament_match.score_a = score_a
	tournament_match.score_b = score_b
	tournament_match.winner_id = winner_id
	tournament_match.status = "complete"
	var rounds: Array = record.rounds
	if match_id == "R1-M1":
		rounds[1][0].participant_a = winner_id
	elif match_id == "R1-M2":
		rounds[1][0].participant_b = winner_id
	var final_match: Dictionary = rounds[1][0]
	if not bool(final_match.participant_a.is_empty()) and not bool(final_match.participant_b.is_empty()) and str(final_match.status) == "locked":
		final_match.status = "pending"
	if match_id == "R2-M1":
		record.champion_id = winner_id
		record.status = "complete"
	return {"ok":true, "record":record}


func save_record(record: Dictionary, output_path: String) -> bool:
	if not bool(_record_uses_current_rules(record).ok) or not bool(_record_complete_or_in_progress(record)):
		return false
	var file := FileAccess.open(output_path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(record, "\t") + "\n")
	return file.get_error() == OK


func validate_record(record: Dictionary) -> Dictionary:
	var rules_check := _record_uses_current_rules(record)
	if not bool(rules_check.ok):
		return rules_check
	var rules := load_rules()
	var participants: Array = record.get("participants", [])
	var matches: Array = record.get("matches", [])
	if matches.size() != 3 or participants.size() != int(rules.format.entrant_count):
		return {"ok":false, "error":"record does not contain a complete four-entrant bracket"}
	var entrant_inputs: Array[Dictionary] = []
	var participant_ids: Dictionary = {}
	for entrant in participants:
		var participant_id := str(entrant.get("participant_id", ""))
		if participant_id.is_empty() or participant_id in participant_ids or str(entrant.get("creature_id", "")) not in rules.legal_creatures or str(entrant.get("kind", "")) not in ["human", "ai"]:
			return {"ok":false, "error":"record contains an invalid or duplicate entrant"}
		participant_ids[participant_id] = true
		entrant_inputs.append({"participant_id":participant_id, "creature_id":str(entrant.creature_id), "kind":str(entrant.kind)})
	var seeded := entrant_inputs.duplicate(true)
	var seed := int(record.get("seed", 0))
	seeded.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var a_key := _seed_key(seed, a)
		var b_key := _seed_key(seed, b)
		return a_key < b_key if a_key != b_key else str(a.participant_id) < str(b.participant_id)
	)
	for index in seeded.size():
		if str(participants[index].participant_id) != str(seeded[index].participant_id) or int(participants[index].seed) != index + 1:
			return {"ok":false, "error":"participant order does not match deterministic seeding"}
	if not (str(matches[0].match_id) == "R1-M1" and str(matches[1].match_id) == "R1-M2" and str(matches[2].match_id) == "R2-M1"):
		return {"ok":false, "error":"match ids or round order do not match the published bracket format"}
	if str(matches[0].participant_a) != str(participants[0].participant_id) or str(matches[0].participant_b) != str(participants[3].participant_id) or str(matches[1].participant_a) != str(participants[1].participant_id) or str(matches[1].participant_b) != str(participants[2].participant_id):
		return {"ok":false, "error":"semifinal pairing does not match deterministic seeds"}
	var seen_matches: Dictionary = {}
	var completed_round_one: Array[String] = []
	for tournament_match in matches:
		var match_id := str(tournament_match.get("match_id", ""))
		if match_id in seen_matches:
			return {"ok":false, "error":"duplicate match id"}
		seen_matches[match_id] = true
		if str(tournament_match.get("status", "")) == "complete":
			var score_a := int(tournament_match.get("score_a", -1))
			var score_b := int(tournament_match.get("score_b", -1))
			var first_to := int(rules.format.series_first_to)
			if score_a < 0 or score_b < 0 or score_a > first_to or score_b > first_to or (score_a == first_to) == (score_b == first_to):
				return {"ok":false, "error":"completed match score violates the published win target"}
			var score_winner := str(tournament_match.participant_a) if score_a > score_b else str(tournament_match.participant_b)
			if str(tournament_match.get("winner_id", "")) != score_winner:
				return {"ok":false, "error":"completed match winner was not a participant"}
			if match_id.begins_with("R1-"):
				completed_round_one.append(score_winner)
		elif str(tournament_match.get("status", "")) not in ["pending", "locked"]:
			return {"ok":false, "error":"match status is not recognized"}
	var final_match: Dictionary = matches[2]
	if completed_round_one.size() == 2:
		if str(final_match.participant_a) != completed_round_one[0] or str(final_match.participant_b) != completed_round_one[1] or str(final_match.status) == "locked":
			return {"ok":false, "error":"final participants do not match the two semifinal winners"}
	else:
		if str(final_match.status) != "locked":
			return {"ok":false, "error":"final must remain locked until both semifinals are complete"}
	if str(record.get("status", "")) == "complete":
		if str(final_match.get("status", "")) != "complete" or str(record.get("champion_id", "")) != str(final_match.get("winner_id", "")):
			return {"ok":false, "error":"champion does not match the final result"}
	elif str(record.get("status", "")) != "in_progress" or not str(record.get("champion_id", "")).is_empty():
		return {"ok":false, "error":"tournament status or champion field is invalid"}
	return {"ok":true, "error":""}


func _validate_entrants(entrants: Array[Dictionary], rules: Dictionary) -> Dictionary:
	if rules.is_empty() or entrants.size() != int(rules.format.entrant_count):
		return {"ok":false, "error":"exactly four entrants are required by the current rules"}
	var allowed: Array = rules.legal_creatures
	var ids: Dictionary = {}
	for entrant in entrants:
		var participant_id := str(entrant.get("participant_id", ""))
		var creature_id := str(entrant.get("creature_id", ""))
		if participant_id.is_empty() or participant_id in ids:
			return {"ok":false, "error":"participant ids must be non-empty and unique"}
		if creature_id not in allowed or str(entrant.get("kind", "")) not in ["human", "ai"]:
			return {"ok":false, "error":"entrant creature or participant kind is not legal under the rules"}
		ids[participant_id] = true
	return {"ok":true, "error":""}


func _seed_key(seed: int, entrant: Dictionary) -> String:
	return _sha256("%d|%s|%s" % [seed, str(entrant.participant_id), str(entrant.creature_id)])


func _rules_sha256() -> String:
	var file := FileAccess.open(RULES_PATH, FileAccess.READ)
	if file == null:
		return ""
	var hashing := HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	hashing.update(file.get_buffer(file.get_length()))
	return hashing.finish().hex_encode()


func _sha256(value: String) -> String:
	var hashing := HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	hashing.update(value.to_utf8_buffer())
	return hashing.finish().hex_encode()


func _record_uses_current_rules(record: Dictionary) -> Dictionary:
	if str(record.get("rules_id", "")) != str(load_rules().get("rules_id", "")) or str(record.get("rules_version", "")) != str(load_rules().get("rules_version", "")) or str(record.get("rules_sha256", "")) != _rules_sha256():
		return {"ok":false, "error":"record rule version or SHA-256 does not match the current public rules"}
	return {"ok":true, "error":""}


func _record_complete_or_in_progress(record: Dictionary) -> bool:
	return bool(record.get("status", "") in ["in_progress", "complete"]) and bool(validate_record(record).ok)


func _find_match_index(record: Dictionary, match_id: String) -> int:
	for index in record.matches.size():
		if str(record.matches[index].match_id) == match_id:
			return index
	return -1
