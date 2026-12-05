extends SceneTree

const Protocol = preload("res://scripts/network_protocol.gd")

func _initialize() -> void:
	var golden := "41570102000000010003616263"
	var payload := PackedByteArray([0x61, 0x62, 0x63])
	var encoded := Protocol.encode(2, 1, payload)
	assert(encoded.hex_encode() == golden, "GDScript frame must match shared golden vector")
	var decoded: Dictionary = Protocol.decode(encoded)
	assert(bool(decoded.get("ok", false)), "valid frame should decode")
	var frame: Dictionary = decoded.frame
	assert(frame.version == 1 and frame.kind == 2 and frame.sequence == 1 and frame.payload == payload, "round trip should preserve typed fields")
	assert(not Protocol.decode(PackedByteArray([0x41, 0x57])).ok, "short header should be rejected")
	assert(not Protocol.decode(_mutate(encoded, 2, 3)).ok, "unsupported version should be rejected")
	assert(not Protocol.decode(_mutate(encoded, 3, 0)).ok, "invalid kind should be rejected")
	assert(not Protocol.decode(_mutate(encoded, 7, 0)).ok, "zero sequence should be rejected")
	assert(not Protocol.decode(_mutate(encoded, 8, 4)).ok, "truncated payload should be rejected")
	assert(not Protocol.decode(_mutate(encoded, 8, 4, 1)).ok, "oversized payload should be rejected")
	var game_frame: PackedByteArray = Protocol.encode(8, 1, PackedByteArray([0x7b, 0x7d]), Protocol.GAME_VERSION)
	var game_decoded: Dictionary = Protocol.decode(game_frame)
	assert(bool(game_decoded.get("ok", false)) and game_decoded.frame.version == 2 and game_decoded.frame.kind == 8, "version 2 should admit game message kinds")
	assert(Protocol.decode(Protocol.encode(12, 2, "{}".to_utf8_buffer(), Protocol.GAME_VERSION)).ok, "version 2 should admit one-time resume request kind")
	assert(Protocol.encode(8, 1, PackedByteArray([0x7b, 0x7d])).is_empty(), "version 1 should reject version 2 game kinds")
	var trailing := encoded.duplicate()
	trailing.append(0)
	assert(not Protocol.decode(trailing).ok, "trailing bytes should be rejected")
	var too_large := PackedByteArray()
	too_large.resize(1025)
	assert(Protocol.encode(1, 1, too_large).is_empty(), "oversized payload should not encode")
	print("network_protocol_smoke: PASS (golden contract, roundtrip, malformed/version/kind/sequence/size rejection)")
	quit(0)

func _mutate(source: PackedByteArray, index: int, value: int, second: int = -1) -> PackedByteArray:
	var result := source.duplicate()
	result[index] = value
	if second >= 0:
		result[index + 1] = second
	return result
