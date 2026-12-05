extends RefCounted
class_name NetworkProtocol

const VERSION: int = 1
const GAME_VERSION: int = 2
const ARENA_VERSION: int = 3
const HEADER_SIZE: int = 10
const MAX_PAYLOAD: int = 1024
const MIN_MESSAGE_KIND: int = 1
const MAX_MESSAGE_KIND: int = 7

static func encode(kind: int, sequence: int, payload: PackedByteArray, version: int = VERSION) -> PackedByteArray:
	if not _valid_kind(version, kind):
		return PackedByteArray()
	if sequence < 1 or sequence > 0xffffffff or payload.size() > MAX_PAYLOAD:
		return PackedByteArray()
	var output := PackedByteArray([
		0x41, 0x57, version, kind,
		(sequence >> 24) & 0xff,
		(sequence >> 16) & 0xff,
		(sequence >> 8) & 0xff,
		sequence & 0xff,
		(payload.size() >> 8) & 0xff,
		payload.size() & 0xff,
	])
	output.append_array(payload)
	return output

static func decode(data: PackedByteArray) -> Dictionary:
	if data.size() < HEADER_SIZE or data[0] != 0x41 or data[1] != 0x57:
		return _failure("malformed frame")
	var version := int(data[2])
	if version != VERSION and version != GAME_VERSION and version != ARENA_VERSION:
		return _failure("unsupported protocol version")
	var kind := int(data[3])
	if not _valid_kind(version, kind):
		return _failure("invalid message kind")
	var sequence := (int(data[4]) << 24) | (int(data[5]) << 16) | (int(data[6]) << 8) | int(data[7])
	if sequence == 0:
		return _failure("invalid sequence")
	var payload_size := (int(data[8]) << 8) | int(data[9])
	if payload_size > MAX_PAYLOAD:
		return _failure("payload too large")
	if data.size() != HEADER_SIZE + payload_size:
		return _failure("malformed frame")
	return {
		"ok": true,
		"frame": {
		"version": version,
			"kind": kind,
			"sequence": sequence,
			"payload": data.slice(HEADER_SIZE),
		},
	}

static func _failure(message: String) -> Dictionary:
	return {"ok": false, "error": message}


static func _valid_kind(version: int, kind: int) -> bool:
	if kind < MIN_MESSAGE_KIND:
		return false
	if version == VERSION:
		return kind <= MAX_MESSAGE_KIND
	if version == GAME_VERSION:
		return kind <= 12
	if version == ARENA_VERSION:
		return kind >= 13 and kind <= 17
	return false


static func validate_arena_payload(kind: int, payload: Dictionary) -> bool:
	match kind:
		13:
			return _has_exact_keys(payload, ["rules_version", "player_slot", "snapshot"]) and str(payload.rules_version) == "arena-duel-authority-v1" and _is_integer_number(payload.player_slot) and int(payload.player_slot) in [0, 1] and _valid_arena_snapshot(payload.snapshot)
		14:
			return _has_exact_keys(payload, ["input_id", "action"]) and _is_integer_number(payload.input_id) and int(payload.input_id) > 0 and ["north", "south", "east", "west", "light", "heavy", "special", "guard", "dash", "wait"].has(str(payload.action))
		15:
			return _valid_arena_snapshot(payload)
		16:
			if not _has_exact_keys(payload, ["rules_version", "seed", "tick", "outcome", "winner_slot", "state_hash"]):
				return false
			var outcome := str(payload.outcome)
			var winner := int(payload.winner_slot)
			if str(payload.rules_version) != "arena-duel-authority-v1" or typeof(payload.seed) != TYPE_STRING or not _is_hex_string(str(payload.seed), 16) or not _is_integer_number(payload.tick) or int(payload.tick) < 0 or not ["slot_0_wins", "slot_1_wins", "draw", "timeout", "aborted"].has(outcome) or not _is_integer_number(payload.winner_slot) or winner not in [-1, 0, 1] or typeof(payload.state_hash) != TYPE_STRING or not _is_hex_string(str(payload.state_hash), 64):
				return false
			if outcome == "slot_0_wins":
				return winner == 0
			if outcome == "slot_1_wins":
				return winner == 1
			return (outcome == "draw" or outcome == "aborted") and winner == -1 or outcome == "timeout"
		17:
			return _has_exact_keys(payload, ["code", "message"]) and not str(payload.code).is_empty() and str(payload.message).length() <= 256
	return false


static func _valid_arena_snapshot(value: Variant) -> bool:
	if not value is Dictionary:
		return false
	var snapshot: Dictionary = value
	if not _has_exact_keys(snapshot, ["rules_version", "seed", "tick", "status", "fighters", "input_ids", "state_hash"]):
		return false
	if str(snapshot.rules_version) != "arena-duel-authority-v1" or typeof(snapshot.seed) != TYPE_STRING or not _is_hex_string(str(snapshot.seed), 16) or not _is_integer_number(snapshot.tick) or int(snapshot.tick) < 0 or not ["running", "slot_0_wins", "slot_1_wins", "draw", "timeout"].has(str(snapshot.status)) or typeof(snapshot.state_hash) != TYPE_STRING or not _is_hex_string(str(snapshot.state_hash), 64):
		return false
	if not snapshot.fighters is Array or snapshot.fighters.size() != 2 or not snapshot.input_ids is Array or snapshot.input_ids.size() != 2:
		return false
	for index in 2:
		if not _is_integer_number(snapshot.input_ids[index]) or int(snapshot.input_ids[index]) < 0:
			return false
		var fighter: Variant = snapshot.fighters[index]
		if not fighter is Dictionary or not _has_exact_keys(fighter, ["slot", "creature_id", "x", "y", "hp", "energy", "facing", "input_id", "guarding", "dash_ticks", "dash_cooldown_ticks", "invulnerability_ticks", "attack_cooldown_ticks", "special_cooldown_ticks", "energy_remainder"]):
			return false
		if not _is_integer_number(fighter.slot) or int(fighter.slot) != index or not ["ember_fox", "moss_badger", "river_otter", "amber_beetle"].has(str(fighter.creature_id)):
			return false
		for field in ["x", "y", "hp", "energy", "facing", "input_id", "dash_ticks", "dash_cooldown_ticks", "invulnerability_ticks", "attack_cooldown_ticks", "special_cooldown_ticks", "energy_remainder"]:
			if not _is_integer_number(fighter[field]):
				return false
		if typeof(fighter.guarding) != TYPE_BOOL or int(fighter.x) < 40_000 or int(fighter.x) > 600_000 or int(fighter.y) < 136_000 or int(fighter.y) > 332_000 or int(fighter.hp) < 0 or int(fighter.hp) > 100 or int(fighter.energy) < 0 or int(fighter.energy) > 100_000 or int(fighter.facing) not in [-1, 1] or int(fighter.energy_remainder) < 0 or int(fighter.energy_remainder) >= 60_000:
			return false
	return true


static func _has_exact_keys(value: Dictionary, required: Array) -> bool:
	if value.size() != required.size():
		return false
	for key in required:
		if not value.has(key):
			return false
	return true


static func _is_integer_number(value: Variant) -> bool:
	if typeof(value) == TYPE_INT:
		return true
	return typeof(value) == TYPE_FLOAT and is_finite(float(value)) and float(value) == floor(float(value))


static func _is_hex_string(value: String, expected_length: int) -> bool:
	if value.length() != expected_length:
		return false
	for character in value.to_lower():
		if not "0123456789abcdef".contains(character):
			return false
	return true
