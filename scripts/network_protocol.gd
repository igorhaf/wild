extends RefCounted
class_name NetworkProtocol

const VERSION: int = 1
const GAME_VERSION: int = 2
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
	if version != VERSION and version != GAME_VERSION:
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
	return false
