extends SceneTree

const Protocol = preload("res://scripts/network_protocol.gd")
const Client = preload("res://scripts/network_client.gd")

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
	assert(not Protocol.decode(_mutate(encoded, 2, 5)).ok, "unsupported version should be rejected")
	assert(not Protocol.decode(_mutate(encoded, 3, 0)).ok, "invalid kind should be rejected")
	assert(not Protocol.decode(_mutate(encoded, 7, 0)).ok, "zero sequence should be rejected")
	assert(not Protocol.decode(_mutate(encoded, 8, 4)).ok, "truncated payload should be rejected")
	assert(not Protocol.decode(_mutate(encoded, 8, 4, 1)).ok, "oversized payload should be rejected")
	var game_frame: PackedByteArray = Protocol.encode(8, 1, PackedByteArray([0x7b, 0x7d]), Protocol.GAME_VERSION)
	var game_decoded: Dictionary = Protocol.decode(game_frame)
	assert(bool(game_decoded.get("ok", false)) and game_decoded.frame.version == 2 and game_decoded.frame.kind == 8, "version 2 should admit game message kinds")
	assert(Protocol.decode(Protocol.encode(12, 2, "{}".to_utf8_buffer(), Protocol.GAME_VERSION)).ok, "version 2 should admit one-time resume request kind")
	assert(Protocol.decode(Protocol.encode(13, 2, "{}".to_utf8_buffer(), Protocol.GAME_VERSION)).ok, "version 2 should admit active co-op resume request kind")
	assert(Protocol.decode(Protocol.encode(14, 2, "{}".to_utf8_buffer(), Protocol.GAME_VERSION)).ok, "version 2 should admit active co-op resume response kind")
	assert(Protocol.decode(Protocol.encode(13, 1, "{}".to_utf8_buffer())).ok and Protocol.decode(Protocol.encode(14, 2, "{}".to_utf8_buffer())).ok, "version 1 should admit spectator join and acknowledgement")
	assert(Protocol.decode(Protocol.encode(8, 1, "{}".to_utf8_buffer())).ok, "version 1 should accept public room listing requests")
	assert(Protocol.decode(Protocol.encode(9, 1, '{"rooms":[],"truncated":false}'.to_utf8_buffer())).ok, "version 1 should accept public room listing responses")
	assert(Protocol.decode(Protocol.encode(10, 1, "{}".to_utf8_buffer())).ok, "version 1 should admit matchmaking requests")
	assert(Protocol.decode(Protocol.encode(12, 1, "{}".to_utf8_buffer())).ok, "version 1 should admit matchmaking cancellation")
	for kind in [15, 16, 17, 18]:
		assert(Protocol.decode(Protocol.encode(kind, 1, "{}".to_utf8_buffer())).ok, "version 1 should admit online replay kind %d" % kind)
	assert(Protocol.encode(19, 1, PackedByteArray()).is_empty(), "version 1 should reject kinds outside the replay contract")
	var arena_payload := PackedByteArray("{\"input_id\":1,\"action\":\"light\"}".to_utf8_buffer())
	var arena_golden := "4157030e01020304001f7b22696e7075745f6964223a312c22616374696f6e223a226c69676874227d"
	var arena_frame := Protocol.encode(14, 0x01020304, arena_payload, Protocol.ARENA_VERSION)
	assert(arena_frame.hex_encode() == arena_golden, "GDScript arena v3 frame must match the shared golden vector")
	var arena_decoded: Dictionary = Protocol.decode(arena_frame)
	assert(bool(arena_decoded.get("ok", false)) and arena_decoded.frame.version == 3 and arena_decoded.frame.kind == 14, "version 3 arena frame should round trip")
	for kind in [13, 14, 15, 16, 17, 18, 19]:
		assert(Protocol.decode(Protocol.encode(kind, 3, "{}".to_utf8_buffer(), Protocol.ARENA_VERSION)).ok, "version 3 should admit arena kind %d" % kind)
	assert(not Protocol.decode(Protocol.encode(15, 3, "{}".to_utf8_buffer(), Protocol.GAME_VERSION)).ok, "version 2 should reject kinds outside the co-op contract")
	assert(Protocol.encode(20, 1, PackedByteArray(), Protocol.ARENA_VERSION).is_empty(), "version 3 should reject kinds outside the arena contract")
	for kind in [20, 21, 22, 23, 24, 25, 26]:
		assert(Protocol.decode(Protocol.encode(kind, 3, "{}".to_utf8_buffer(), Protocol.TEAM_ARENA_VERSION)).ok, "version 4 should admit team arena kind %d" % kind)
	assert(not Protocol.decode(Protocol.encode(19, 3, "{}".to_utf8_buffer(), Protocol.TEAM_ARENA_VERSION)).ok, "version 4 should reject lower non-team kinds")
	assert(not Protocol.decode(Protocol.encode(27, 3, "{}".to_utf8_buffer(), Protocol.TEAM_ARENA_VERSION)).ok, "version 4 should reject kinds outside the team contract")
	assert(Protocol.encode(20, 1, PackedByteArray(), Protocol.ARENA_VERSION).is_empty(), "version 3 should reject team arena kinds")
	var valid_fighter := {"slot":0,"creature_id":"ember_fox","x":180000,"y":270000,"hp":100,"energy":100000,"facing":1,"input_id":0,"guarding":false,"dash_ticks":0,"dash_cooldown_ticks":0,"invulnerability_ticks":0,"attack_cooldown_ticks":0,"special_cooldown_ticks":0,"energy_remainder":0}
	var second_fighter: Dictionary = valid_fighter.duplicate(true)
	second_fighter.slot = 1
	second_fighter.creature_id = "moss_badger"
	second_fighter.x = 460000
	second_fighter.facing = -1
	var arena_snapshot := {"rules_version":"arena-duel-authority-v1","seed":"0000000000000029","tick":0,"status":"running","fighters":[valid_fighter,second_fighter],"input_ids":[0,0],"state_hash":"a".repeat(64)}
	var resume_token := "a".repeat(32)
	assert(Protocol.validate_arena_payload(13, {"rules_version":"arena-duel-authority-v1","player_slot":0,"reconnect_token":resume_token,"snapshot":arena_snapshot}), "valid arena start response should satisfy strict schema")
	assert(Protocol.validate_arena_payload(18, {"room_id":"room-000001","reconnect_token":resume_token}), "valid arena resume request should satisfy strict schema")
	assert(Protocol.validate_arena_payload(19, {"rules_version":"arena-duel-authority-v1","player_slot":0,"reconnect_token":resume_token,"snapshot":arena_snapshot}), "valid arena resume result should satisfy strict schema")
	assert(not Protocol.validate_arena_payload(18, {"room_id":"room-000001","reconnect_token":resume_token,"winner_slot":0}), "arena resume request should reject client-authored state")
	assert(Protocol.validate_arena_payload(14, {"input_id":1,"action":"light"}), "valid arena input should satisfy strict schema")
	assert(not Protocol.validate_arena_payload(14, {"input_id":1,"action":"light","damage":9999}), "client-provided combat stats should be rejected")
	assert(Protocol.validate_arena_payload(15, arena_snapshot), "valid arena snapshot should satisfy strict schema")
	var aborted_arena_snapshot: Dictionary = arena_snapshot.duplicate(true)
	aborted_arena_snapshot.status = "aborted"
	assert(Protocol.validate_arena_payload(15, aborted_arena_snapshot), "terminal aborted arena snapshots should satisfy strict schema")
	var replay_manifest := {"replay_version":1,"room_id":"room-000001","rules_version":"arena-duel-authority-v1","seed":"0000000000000029","final_tick":60,"outcome":"slot_0_wins","winner_slot":0,"state_hash":"b".repeat(64),"frame_rate":10,"frame_count":11,"command_count":2,"verified":true}
	assert(Protocol.validate_arena_replay_payload(16, replay_manifest), "verified online replay manifest should satisfy its bounded schema")
	var invalid_replay_manifest: Dictionary = replay_manifest.duplicate(true)
	invalid_replay_manifest.frame_rate = 10.5
	assert(not Protocol.validate_arena_replay_payload(16, invalid_replay_manifest), "replay manifest numeric fields must be integral")
	invalid_replay_manifest = replay_manifest.duplicate(true)
	invalid_replay_manifest.winner_slot = 1
	assert(not Protocol.validate_arena_replay_payload(16, invalid_replay_manifest), "replay outcome and winner slot must agree")
	assert(Protocol.validate_arena_replay_payload(17, {"room_id":"room-000001","start":0,"total":1,"frames":[arena_snapshot]}), "replay frame page should contain valid authoritative snapshots")
	assert(Protocol.validate_arena_replay_payload(18, {"room_id":"room-000001","start":0,"total":1,"commands":[{"tick":1,"slot":0,"input_id":1,"action":"east"}]}), "replay command page should contain accepted gameplay inputs")
	assert(not Protocol.validate_arena_replay_payload(18, {"room_id":"room-000001","start":0,"total":1,"commands":[{"tick":1,"slot":0,"input_id":1,"action":"east","damage":999}]}), "replay command pages should reject unrecognized fields")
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
	var team_fighters: Array = []
	for slot in 4:
		var fighter: Dictionary = {"slot":slot,"team":slot / 2,"creature_id":["ember_fox", "moss_badger", "river_otter", "amber_beetle"][slot],"x":[140000, 220000, 420000, 500000][slot],"y":[220000, 300000, 220000, 300000][slot],"hp":100,"energy":100000,"facing":1 if slot < 2 else -1,"guarding":false}
		team_fighters.append(fighter)
	var team_snapshot := {"rules_version":"arena-team-authority-v1","seed":"0000000000000029","tick":0,"status":"running","fighters":team_fighters,"input_ids":[0,0,0,0],"state_hash":"d".repeat(64)}
	assert(Protocol.validate_team_arena_payload(20, {}), "empty team arena start request should satisfy schema")
	assert(Protocol.validate_team_arena_payload(21, {"rules_version":"arena-team-authority-v1","player_slot":3,"team":1,"reconnect_token":resume_token,"snapshot":team_snapshot}), "team arena start result should validate slot and team")
	assert(Protocol.validate_team_arena_payload(22, {"input_id":1,"action":"heavy"}), "team arena input should satisfy schema")
	assert(Protocol.validate_team_arena_payload(23, team_snapshot), "four-slot team snapshot should satisfy schema")
	assert(Protocol.validate_team_arena_payload(24, {"rules_version":"arena-team-authority-v1","seed":"0000000000000029","tick":90,"outcome":"team_1_wins","winner_team":1,"state_hash":"e".repeat(64)}), "team result should validate winner")
	assert(Protocol.validate_team_arena_payload(25, {"room_id":"room-000001","reconnect_token":resume_token}), "team reconnect request should satisfy schema")
	assert(Protocol.validate_team_arena_payload(26, {"code":"input_rejected","message":"invalid action"}), "team arena error should satisfy schema")
	var wrong_team_snapshot: Dictionary = team_snapshot.duplicate(true)
	wrong_team_snapshot.fighters[2].team = 0
	assert(not Protocol.validate_team_arena_payload(23, wrong_team_snapshot), "team snapshot must reject slot/team ownership mismatch")
	assert(not Protocol.validate_team_arena_payload(21, {"rules_version":"arena-team-authority-v1","player_slot":2,"team":0,"reconnect_token":resume_token,"snapshot":team_snapshot,"damage":999}), "team start must reject unknown fields")
	var team_client := Client.new()
	assert(team_client.start_team_arena() == ERR_UNAUTHORIZED, "team start must require an acknowledged connection and room")
	assert(team_client.send_team_arena_input("light") == ERR_INVALID_PARAMETER, "team input must require a server-assigned fighter slot")
	assert(team_client._validate_message(21, {"rules_version":"arena-team-authority-v1","player_slot":3,"team":1,"reconnect_token":resume_token,"snapshot":team_snapshot}, Protocol.TEAM_ARENA_VERSION), "network client should validate v4 team start events")
	assert(not team_client._validate_message(21, {"rules_version":"arena-team-authority-v1","player_slot":3,"team":1,"reconnect_token":resume_token,"snapshot":team_snapshot}, Protocol.ARENA_VERSION), "network client must keep team events version-scoped")
	var trailing := encoded.duplicate()
	trailing.append(0)
	assert(not Protocol.decode(trailing).ok, "trailing bytes should be rejected")
	var too_large := PackedByteArray()
	too_large.resize(1025)
	assert(Protocol.encode(1, 1, too_large).is_empty(), "oversized payload should not encode")
	print("network_protocol_smoke: PASS (AW v1/v2/v3/v4 framing, four-slot team schemas, public rooms, spectator/replay, strict malformed/version/kind/sequence/size rejection)")
	quit(0)

func _mutate(source: PackedByteArray, index: int, value: int, second: int = -1) -> PackedByteArray:
	var result := source.duplicate()
	result[index] = value
	if second >= 0:
		result[index + 1] = second
	return result
