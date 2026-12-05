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
	assert(not Protocol.decode(_mutate(encoded, 2, 4)).ok, "unsupported version should be rejected")
	assert(not Protocol.decode(_mutate(encoded, 3, 0)).ok, "invalid kind should be rejected")
	assert(not Protocol.decode(_mutate(encoded, 7, 0)).ok, "zero sequence should be rejected")
	assert(not Protocol.decode(_mutate(encoded, 8, 4)).ok, "truncated payload should be rejected")
	assert(not Protocol.decode(_mutate(encoded, 8, 4, 1)).ok, "oversized payload should be rejected")
	var game_frame: PackedByteArray = Protocol.encode(8, 1, PackedByteArray([0x7b, 0x7d]), Protocol.GAME_VERSION)
	var game_decoded: Dictionary = Protocol.decode(game_frame)
	assert(bool(game_decoded.get("ok", false)) and game_decoded.frame.version == 2 and game_decoded.frame.kind == 8, "version 2 should admit game message kinds")
	assert(Protocol.decode(Protocol.encode(12, 2, "{}".to_utf8_buffer(), Protocol.GAME_VERSION)).ok, "version 2 should admit one-time resume request kind")
	assert(Protocol.encode(8, 1, PackedByteArray([0x7b, 0x7d])).is_empty(), "version 1 should reject version 2 game kinds")
	var arena_payload := PackedByteArray("{\"input_id\":1,\"action\":\"light\"}".to_utf8_buffer())
	var arena_golden := "4157030e01020304001f7b22696e7075745f6964223a312c22616374696f6e223a226c69676874227d"
	var arena_frame := Protocol.encode(14, 0x01020304, arena_payload, Protocol.ARENA_VERSION)
	assert(arena_frame.hex_encode() == arena_golden, "GDScript arena v3 frame must match the shared golden vector")
	var arena_decoded: Dictionary = Protocol.decode(arena_frame)
	assert(bool(arena_decoded.get("ok", false)) and arena_decoded.frame.version == 3 and arena_decoded.frame.kind == 14, "version 3 arena frame should round trip")
	for kind in [13, 14, 15, 16, 17]:
		assert(Protocol.decode(Protocol.encode(kind, 3, "{}".to_utf8_buffer(), Protocol.ARENA_VERSION)).ok, "version 3 should admit arena kind %d" % kind)
	assert(not Protocol.decode(Protocol.encode(13, 3, "{}".to_utf8_buffer(), Protocol.GAME_VERSION)).ok, "version 2 should reject arena-only kinds")
	assert(Protocol.encode(18, 1, PackedByteArray(), Protocol.ARENA_VERSION).is_empty(), "version 3 should reject kinds outside the arena contract")
	var valid_fighter := {"slot":0,"creature_id":"ember_fox","x":180000,"y":270000,"hp":100,"energy":100000,"facing":1,"input_id":0,"guarding":false,"dash_ticks":0,"dash_cooldown_ticks":0,"invulnerability_ticks":0,"attack_cooldown_ticks":0,"special_cooldown_ticks":0,"energy_remainder":0}
	var second_fighter: Dictionary = valid_fighter.duplicate(true)
	second_fighter.slot = 1
	second_fighter.creature_id = "moss_badger"
	second_fighter.x = 460000
	second_fighter.facing = -1
	var arena_snapshot := {"rules_version":"arena-duel-authority-v1","seed":"0000000000000029","tick":0,"status":"running","fighters":[valid_fighter,second_fighter],"input_ids":[0,0],"state_hash":"a".repeat(64)}
	assert(Protocol.validate_arena_payload(13, {"rules_version":"arena-duel-authority-v1","player_slot":0,"snapshot":arena_snapshot}), "valid arena start response should satisfy strict schema")
	assert(Protocol.validate_arena_payload(14, {"input_id":1,"action":"light"}), "valid arena input should satisfy strict schema")
	assert(not Protocol.validate_arena_payload(14, {"input_id":1,"action":"light","damage":9999}), "client-provided combat stats should be rejected")
	assert(Protocol.validate_arena_payload(15, arena_snapshot), "valid arena snapshot should satisfy strict schema")
	var arena_result := {"rules_version":"arena-duel-authority-v1","seed":"0000000000000029","tick":60,"outcome":"slot_0_wins","winner_slot":0,"state_hash":"b".repeat(64)}
	assert(Protocol.validate_arena_payload(16, arena_result), "valid arena result should satisfy strict schema")
	arena_result.winner_slot = 1
	assert(not Protocol.validate_arena_payload(16, arena_result), "arena result winner must agree with the outcome")
	assert(Protocol.validate_arena_payload(16, {"rules_version":"arena-duel-authority-v1","seed":"0000000000000029","tick":60,"outcome":"aborted","winner_slot":-1,"state_hash":"c".repeat(64)}), "disconnect abort result should satisfy strict schema")
	var invalid_arena_snapshot: Dictionary = arena_snapshot.duplicate(true)
	invalid_arena_snapshot.fighters[0].damage = 9999
	assert(not Protocol.validate_arena_payload(15, invalid_arena_snapshot), "arena snapshots must reject extra client-authored fields")
	assert(Protocol.validate_arena_payload(17, {"code":"input_rejected","message":"invalid action"}), "arena error should satisfy the typed error schema")
	assert(not Protocol.validate_arena_payload(17, {"code":"input_rejected","message":"invalid action","damage":9999}), "arena error should reject unrecognized fields")
	var trailing := encoded.duplicate()
	trailing.append(0)
	assert(not Protocol.decode(trailing).ok, "trailing bytes should be rejected")
	var too_large := PackedByteArray()
	too_large.resize(1025)
	assert(Protocol.encode(1, 1, too_large).is_empty(), "oversized payload should not encode")
	print("network_protocol_smoke: PASS (AW v1/v2/v3 golden contracts, strict arena schemas, roundtrip and malformed/version/kind/sequence/size rejection)")
	quit(0)

func _mutate(source: PackedByteArray, index: int, value: int, second: int = -1) -> PackedByteArray:
	var result := source.duplicate()
	result[index] = value
	if second >= 0:
		result[index + 1] = second
	return result
