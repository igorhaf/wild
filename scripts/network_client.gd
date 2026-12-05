extends RefCounted
class_name NetworkClient

signal event_received(event: Dictionary)

const Protocol = preload("res://scripts/network_protocol.gd")
const MAX_PACKET_BACKLOG: int = 16

var socket: WebSocketPeer
var client_id: String = ""
var nonce: String = ""
var state: String = "disconnected"
var session_id: String = ""
var game_slot: int = -1
var room_id: String = ""
var reconnect_token: String = ""
var events: Array[Dictionary] = []
var _hello_sent: bool = false
var _hello_acked: bool = false
var _send_sequence: int = 1
var _receive_sequence: int = 1
var _next_game_input_id: int = 1
var _pending_game_input_id: int = 0
var _next_arena_input_id: int = 1
var _pending_arena_input_id: int = 0


func connect_to_loopback(url: String, requested_client_id: String, client_nonce: String) -> Error:
	if not _is_loopback_url(url) or not _valid_client_id(requested_client_id) or client_nonce.length() < 16 or client_nonce.length() > 64:
		return ERR_INVALID_PARAMETER
	close()
	socket = WebSocketPeer.new()
	socket.inbound_buffer_size = Protocol.HEADER_SIZE + Protocol.MAX_PAYLOAD
	socket.outbound_buffer_size = Protocol.HEADER_SIZE + Protocol.MAX_PAYLOAD
	socket.max_queued_packets = MAX_PACKET_BACKLOG
	client_id = requested_client_id
	nonce = client_nonce
	state = "connecting"
	session_id = ""
	game_slot = -1
	events.clear()
	_hello_sent = false
	_hello_acked = false
	_send_sequence = 1
	_receive_sequence = 1
	_next_game_input_id = 1
	_pending_game_input_id = 0
	_next_arena_input_id = 1
	_pending_arena_input_id = 0
	return socket.connect_to_url(url)


func poll() -> void:
	if socket == null:
		return
	socket.poll()
	var ready_state := socket.get_ready_state()
	if ready_state == WebSocketPeer.STATE_CLOSED:
		state = "disconnected"
		return
	if ready_state != WebSocketPeer.STATE_OPEN:
		return
	if not _hello_sent:
		_hello_sent = _send_json(1, {"client_id": client_id, "nonce": nonce})
		if _hello_sent:
			state = "hello_sent"
	while socket.get_available_packet_count() > 0:
		if socket.was_string_packet():
			_fail("text WebSocket messages are not accepted")
			return
		var result: Dictionary = Protocol.decode(socket.get_packet())
		if not bool(result.get("ok", false)):
			_fail(str(result.get("error", "malformed frame")))
			return
		var frame: Dictionary = result.frame
		if int(frame.version) != Protocol.VERSION and int(frame.version) != Protocol.GAME_VERSION and int(frame.version) != Protocol.ARENA_VERSION:
			_fail("unsupported protocol version")
			return
		if int(frame.sequence) != _receive_sequence:
			_fail("invalid server sequence")
			return
		_receive_sequence += 1
		var payload_bytes: PackedByteArray = frame.payload
		var payload_text := payload_bytes.get_string_from_utf8()
		var json := JSON.new()
		if json.parse(payload_text) != OK or not json.data is Dictionary:
			_fail("invalid JSON payload")
			return
		var payload: Dictionary = json.data
		var kind := int(frame.kind)
		if not _validate_message(kind, payload, int(frame.version)):
			_fail("invalid lobby message schema for kind %d v%d: %s" % [kind, int(frame.version), payload_text])
			return
		if kind == 2:
			_hello_acked = true
			state = "ready"
			session_id = str(payload.session_id)
			_emit_event({"version": int(frame.version), "kind": kind, "payload": payload})
		elif kind == 5 or kind == 6 or kind == 7:
			if kind == 5:
				room_id = str(payload.room_id)
			_emit_event({"version": int(frame.version), "kind": kind, "payload": payload})
		elif int(frame.version) == Protocol.GAME_VERSION and (kind == 8 or kind == 10 or kind == 11):
			if kind == 8:
				game_slot = int(payload.player_slot)
				reconnect_token = str(payload.reconnect_token)
			if kind == 8 or kind == 10:
				var snapshot: Dictionary = payload.snapshot if kind == 8 else payload
				var input_ids: Array = snapshot.input_ids
				if game_slot >= 0 and int(input_ids[game_slot]) >= _pending_game_input_id:
					_pending_game_input_id = 0
			_emit_event({"version": int(frame.version), "kind": kind, "payload": payload})
		elif int(frame.version) == Protocol.ARENA_VERSION and (kind == 13 or kind == 15 or kind == 16 or kind == 17):
			if kind == 13:
				game_slot = int(payload.player_slot)
			if kind == 13 or kind == 15:
				var snapshot: Dictionary = payload.snapshot if kind == 13 else payload
				var input_ids: Array = snapshot.input_ids
				if game_slot >= 0 and int(input_ids[game_slot]) >= _pending_arena_input_id:
					_pending_arena_input_id = 0
			_emit_event({"version": int(frame.version), "kind": kind, "payload": payload})
		else:
			_fail("unexpected server message kind")
			return


func create_room() -> Error:
	if not _hello_acked:
		return ERR_UNAUTHORIZED
	return OK if _send_json(3, {}) else ERR_CONNECTION_ERROR


func join_room(room_id: String) -> Error:
	if not _hello_acked or room_id.is_empty() or room_id.length() > 32:
		return ERR_INVALID_PARAMETER
	return OK if _send_json(4, {"room_id": room_id}) else ERR_CONNECTION_ERROR


func ping(ping_nonce: String) -> Error:
	if not _hello_acked or ping_nonce.is_empty() or ping_nonce.length() > 64:
		return ERR_INVALID_PARAMETER
	return OK if _send_json(7, {"nonce": ping_nonce}) else ERR_CONNECTION_ERROR


func start_game() -> Error:
	if not _hello_acked:
		return ERR_UNAUTHORIZED
	return OK if _send_json(8, {}, Protocol.GAME_VERSION) else ERR_CONNECTION_ERROR


func start_arena() -> Error:
	if not _hello_acked:
		return ERR_UNAUTHORIZED
	return OK if _send_json(13, {}, Protocol.ARENA_VERSION) else ERR_CONNECTION_ERROR


func send_game_input(action: String) -> Error:
	if not _hello_acked or game_slot < 0 or _pending_game_input_id > 0 or not ["north", "south", "east", "west", "wait"].has(action):
		return ERR_INVALID_PARAMETER
	var result := _send_json(9, {"input_id": _next_game_input_id, "action": action}, Protocol.GAME_VERSION)
	if result:
		_pending_game_input_id = _next_game_input_id
		_next_game_input_id += 1
	return OK if result else ERR_CONNECTION_ERROR


func send_arena_input(action: String) -> Error:
	var payload := {"input_id": _next_arena_input_id, "action": action}
	if not _hello_acked or game_slot < 0 or _pending_arena_input_id > 0 or not Protocol.validate_arena_payload(14, payload):
		return ERR_INVALID_PARAMETER
	var result := _send_json(14, payload, Protocol.ARENA_VERSION)
	if result:
		_pending_arena_input_id = _next_arena_input_id
		_next_arena_input_id += 1
	return OK if result else ERR_CONNECTION_ERROR


func resume_game() -> Error:
	if not _hello_acked or room_id.is_empty() or reconnect_token.length() != 32:
		return ERR_INVALID_PARAMETER
	return OK if _send_json(12, {"room_id": room_id, "reconnect_token": reconnect_token}, Protocol.GAME_VERSION) else ERR_CONNECTION_ERROR


func close() -> void:
	if socket != null:
		socket.close(1000, "client closed")
		socket = null
	state = "disconnected"
	_hello_sent = false
	_hello_acked = false


func pop_event() -> Dictionary:
	if events.is_empty():
		return {}
	return events.pop_front()


func _send_json(kind: int, payload: Dictionary, version: int = Protocol.VERSION) -> bool:
	if socket == null or socket.get_ready_state() != WebSocketPeer.STATE_OPEN:
		return false
	var bytes: PackedByteArray = JSON.stringify(payload).to_utf8_buffer()
	var frame: PackedByteArray = Protocol.encode(kind, _send_sequence, bytes, version)
	if frame.is_empty() or socket.send(frame, WebSocketPeer.WRITE_MODE_BINARY) != OK:
		return false
	_send_sequence += 1
	return true


func _validate_message(kind: int, payload: Dictionary, version: int) -> bool:
	match kind:
		2:
			return version == Protocol.VERSION and str(payload.get("client_id", "")) == client_id and str(payload.get("nonce", "")) == nonce and str(payload.get("session_id", "")).length() == 32 and int(payload.get("server_version", 0)) == Protocol.VERSION
		5:
			return version == Protocol.VERSION and str(payload.get("room_id", "")).begins_with("room-") and payload.get("host") is bool and int(payload.get("member_count", 0)) >= 1 and int(payload.get("member_count", 0)) <= 8
		6:
			return not str(payload.get("code", "")).is_empty() and not str(payload.get("message", "")).is_empty()
		7:
			return version == Protocol.VERSION and not str(payload.get("nonce", "")).is_empty() and str(payload.get("nonce", "")).length() <= 64
		8:
			return version == Protocol.GAME_VERSION and str(payload.get("rules_version", "")) == "coop-seed-grove-v1" and int(payload.get("player_slot", -1)) in [0, 1] and str(payload.get("reconnect_token", "")).length() == 32 and _valid_snapshot(payload.get("snapshot", {}))
		10:
			return version == Protocol.GAME_VERSION and _valid_snapshot(payload)
		11:
			return version == Protocol.GAME_VERSION and str(payload.get("rules_version", "")) == "coop-seed-grove-v1" and ["success", "timeout", "aborted"].has(str(payload.get("outcome", ""))) and str(payload.get("state_hash", "")).length() == 64
		13, 15, 16, 17:
			return version == Protocol.ARENA_VERSION and Protocol.validate_arena_payload(kind, payload)
	return false


func _valid_snapshot(value: Variant) -> bool:
	if not value is Dictionary:
		return false
	var snapshot: Dictionary = value
	if str(snapshot.get("rules_version", "")) != "coop-seed-grove-v1" or str(snapshot.get("state_hash", "")).length() != 64:
		return false
	if not snapshot.get("players", []) is Array or snapshot.players.size() != 2 or not snapshot.get("seeds", []) is Array or snapshot.get("input_ids", []).size() != 2:
		return false
	return ["running", "success", "timeout", "aborted"].has(str(snapshot.get("status", "")))


func _emit_event(event: Dictionary) -> void:
	if events.size() >= MAX_PACKET_BACKLOG:
		events.pop_front()
	events.append(event)
	event_received.emit(event)


func _fail(message: String) -> void:
	_emit_event({"version": 0, "kind": 6, "payload": {"code": "protocol_error", "message": message}})
	state = "error"
	if socket != null:
		socket.close(1002, message.left(120))


func _is_loopback_url(url: String) -> bool:
	return url.begins_with("ws://127.0.0.1:") or url.begins_with("ws://[::1]:") or url.begins_with("ws://localhost:")


func _valid_client_id(value: String) -> bool:
	if value.is_empty() or value.length() > 32:
		return false
	for character in value:
		var code := character.unicode_at(0)
		if not ((code >= 48 and code <= 57) or (code >= 65 and code <= 90) or (code >= 97 and code <= 122) or code == 45 or code == 95):
			return false
	return true
