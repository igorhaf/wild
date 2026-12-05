extends RefCounted
class_name NetworkProtocol

const VERSION: int = 1
const GAME_VERSION: int = 2
const ARENA_VERSION: int = 3
const TEAM_ARENA_VERSION: int = 4
const HEADER_SIZE: int = 10
const MAX_PAYLOAD: int = 1024
const MIN_MESSAGE_KIND: int = 1
const MAX_MESSAGE_KIND: int = 18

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
	if version != VERSION and version != GAME_VERSION and version != ARENA_VERSION and version != TEAM_ARENA_VERSION:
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
		return kind <= 14
	if version == ARENA_VERSION:
		return kind >= 13 and kind <= 19
	if version == TEAM_ARENA_VERSION:
		return kind >= 20 and kind <= 26
	return false


static func validate_arena_payload(kind: int, payload: Dictionary) -> bool:
	match kind:
		13:
			return _has_exact_keys(payload, ["rules_version", "player_slot", "reconnect_token", "snapshot"]) and str(payload.rules_version) == "arena-duel-authority-v1" and _is_integer_number(payload.player_slot) and int(payload.player_slot) in [0, 1] and _is_hex_string(str(payload.reconnect_token), 32) and _valid_arena_snapshot(payload.snapshot)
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
		18:
			return _has_exact_keys(payload, ["room_id", "reconnect_token"]) and str(payload.room_id).length() == 11 and str(payload.room_id).begins_with("room-") and _is_hex_string(str(payload.reconnect_token), 32)
		19:
			return _has_exact_keys(payload, ["rules_version", "player_slot", "reconnect_token", "snapshot"]) and str(payload.rules_version) == "arena-duel-authority-v1" and _is_integer_number(payload.player_slot) and int(payload.player_slot) in [0, 1] and _is_hex_string(str(payload.reconnect_token), 32) and _valid_arena_snapshot(payload.snapshot)
	return false


static func validate_team_arena_payload(kind: int, payload: Dictionary) -> bool:
	match kind:
		20:
			return payload.is_empty()
		21:
			return _has_exact_keys(payload, ["rules_version", "player_slot", "team", "reconnect_token", "snapshot"]) and str(payload.rules_version) == "arena-team-authority-v1" and _is_integer_number(payload.player_slot) and int(payload.player_slot) in [0, 1, 2, 3] and _is_integer_number(payload.team) and int(payload.team) == int(payload.player_slot) / 2 and _is_hex_string(str(payload.reconnect_token), 32) and _valid_team_arena_snapshot(payload.snapshot)
		22:
			return _has_exact_keys(payload, ["input_id", "action"]) and _is_integer_number(payload.input_id) and int(payload.input_id) > 0 and ["north", "south", "east", "west", "light", "heavy", "special", "guard", "dash", "wait"].has(str(payload.action))
		23:
			return _valid_team_arena_snapshot(payload)
		24:
			if not _has_exact_keys(payload, ["rules_version", "seed", "tick", "outcome", "winner_team", "state_hash"]):
				return false
			var outcome := str(payload.outcome)
			var winner := int(payload.winner_team)
			if str(payload.rules_version) != "arena-team-authority-v1" or typeof(payload.seed) != TYPE_STRING or not _is_hex_string(str(payload.seed), 16) or not _is_integer_number(payload.tick) or int(payload.tick) < 0 or not ["team_0_wins", "team_1_wins", "draw", "timeout", "aborted"].has(outcome) or not _is_integer_number(payload.winner_team) or winner not in [-1, 0, 1] or not _is_hex_string(str(payload.state_hash), 64):
				return false
			if outcome == "team_0_wins":
				return winner == 0
			if outcome == "team_1_wins":
				return winner == 1
			return (outcome == "draw" or outcome == "aborted") and winner == -1 or outcome == "timeout"
		25:
			return _has_exact_keys(payload, ["room_id", "reconnect_token"]) and str(payload.room_id).length() == 11 and str(payload.room_id).begins_with("room-") and _is_hex_string(str(payload.reconnect_token), 32)
		26:
			return _has_exact_keys(payload, ["code", "message"]) and not str(payload.code).is_empty() and str(payload.message).length() <= 256
	return false


static func _valid_team_arena_snapshot(value: Variant) -> bool:
	if not value is Dictionary:
		return false
	var snapshot: Dictionary = value
	if not _has_exact_keys(snapshot, ["rules_version", "seed", "tick", "status", "fighters", "input_ids", "state_hash"]):
		return false
	if str(snapshot.rules_version) != "arena-team-authority-v1" or typeof(snapshot.seed) != TYPE_STRING or not _is_hex_string(str(snapshot.seed), 16) or not _is_integer_number(snapshot.tick) or int(snapshot.tick) < 0 or int(snapshot.tick) > 5400 or not ["running", "team_0_wins", "team_1_wins", "draw", "timeout", "aborted"].has(str(snapshot.status)) or not _is_hex_string(str(snapshot.state_hash), 64):
		return false
	if not snapshot.fighters is Array or snapshot.fighters.size() != 4 or not snapshot.input_ids is Array or snapshot.input_ids.size() != 4:
		return false
	for index in 4:
		if not _is_integer_number(snapshot.input_ids[index]) or int(snapshot.input_ids[index]) < 0:
			return false
		var fighter: Variant = snapshot.fighters[index]
		if not fighter is Dictionary or not _has_exact_keys(fighter, ["slot", "team", "creature_id", "x", "y", "hp", "energy", "facing", "guarding"]):
			return false
		if not _is_integer_number(fighter.slot) or int(fighter.slot) != index or not _is_integer_number(fighter.team) or int(fighter.team) != index / 2 or not ["ember_fox", "moss_badger", "river_otter", "amber_beetle"].has(str(fighter.creature_id)):
			return false
		for field in ["x", "y", "hp", "energy", "facing"]:
			if not _is_integer_number(fighter[field]):
				return false
		if typeof(fighter.guarding) != TYPE_BOOL or int(fighter.x) < 40_000 or int(fighter.x) > 600_000 or int(fighter.y) < 136_000 or int(fighter.y) > 332_000 or int(fighter.hp) < 0 or int(fighter.hp) > 100 or int(fighter.energy) < 0 or int(fighter.energy) > 100_000 or int(fighter.facing) not in [-1, 1]:
			return false
	return true


static func validate_arena_replay_payload(kind: int, payload: Dictionary) -> bool:
	match kind:
		16:
			if not _has_exact_keys(payload, ["replay_version", "room_id", "rules_version", "seed", "final_tick", "outcome", "winner_slot", "state_hash", "frame_rate", "frame_count", "command_count", "verified"]):
				return false
			if not _is_integer_number(payload.replay_version) or int(payload.replay_version) != 1 or str(payload.room_id).length() != 11 or not str(payload.room_id).begins_with("room-") or str(payload.rules_version) != "arena-duel-authority-v1" or not _is_hex_string(str(payload.seed), 16) or not _is_integer_number(payload.final_tick) or int(payload.final_tick) < 0 or int(payload.final_tick) > 5400 or not ["slot_0_wins", "slot_1_wins", "draw", "timeout", "aborted"].has(str(payload.outcome)) or not _is_integer_number(payload.winner_slot) or int(payload.winner_slot) not in [-1, 0, 1] or not _is_hex_string(str(payload.state_hash), 64) or not _is_integer_number(payload.frame_rate) or int(payload.frame_rate) != 10 or not _is_integer_number(payload.frame_count) or int(payload.frame_count) < 1 or int(payload.frame_count) > 902 or not _is_integer_number(payload.command_count) or int(payload.command_count) < 0 or int(payload.command_count) > 10_800 or typeof(payload.verified) != TYPE_BOOL or not payload.verified:
				return false
			var outcome := str(payload.outcome)
			var winner := int(payload.winner_slot)
			if outcome == "slot_0_wins":
				return winner == 0
			if outcome == "slot_1_wins":
				return winner == 1
			return (outcome == "draw" or outcome == "aborted") and winner == -1 or outcome == "timeout"
		17:
			if not _has_exact_keys(payload, ["room_id", "start", "total", "frames"]) or str(payload.room_id).length() != 11 or not str(payload.room_id).begins_with("room-") or not _is_integer_number(payload.start) or not _is_integer_number(payload.total) or not payload.frames is Array or payload.frames.size() > 8:
				return false
			if int(payload.total) < 1 or int(payload.total) > 902 or int(payload.start) < 0 or int(payload.start) + payload.frames.size() > int(payload.total) or payload.frames.is_empty():
				return false
			for frame in payload.frames:
				if not frame is Dictionary or not validate_arena_payload(15, frame):
					return false
			return true
		18:
			if not _has_exact_keys(payload, ["room_id", "start", "total", "commands"]) or str(payload.room_id).length() != 11 or not str(payload.room_id).begins_with("room-") or not _is_integer_number(payload.start) or not _is_integer_number(payload.total) or not payload.commands is Array or payload.commands.size() > 32:
				return false
			if int(payload.total) < 0 or int(payload.total) > 10_800 or int(payload.start) < 0 or int(payload.start) + payload.commands.size() > int(payload.total) or (int(payload.total) > 0 and payload.commands.is_empty()):
				return false
			for command in payload.commands:
				if not command is Dictionary or not _has_exact_keys(command, ["tick", "slot", "input_id", "action"]) or not _is_integer_number(command.tick) or int(command.tick) < 1 or int(command.tick) > 5400 or not _is_integer_number(command.slot) or int(command.slot) not in [0, 1] or not _is_integer_number(command.input_id) or int(command.input_id) < 1 or not ["north", "south", "east", "west", "light", "heavy", "special", "guard", "dash", "wait"].has(str(command.action)):
					return false
			return true
	return false


static func _valid_arena_snapshot(value: Variant) -> bool:
	if not value is Dictionary:
		return false
	var snapshot: Dictionary = value
	if not _has_exact_keys(snapshot, ["rules_version", "seed", "tick", "status", "fighters", "input_ids", "state_hash"]):
		return false
	if str(snapshot.rules_version) != "arena-duel-authority-v1" or typeof(snapshot.seed) != TYPE_STRING or not _is_hex_string(str(snapshot.seed), 16) or not _is_integer_number(snapshot.tick) or int(snapshot.tick) < 0 or not ["running", "slot_0_wins", "slot_1_wins", "draw", "timeout", "aborted"].has(str(snapshot.status)) or typeof(snapshot.state_hash) != TYPE_STRING or not _is_hex_string(str(snapshot.state_hash), 64):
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
