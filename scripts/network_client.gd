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
var team_slot: int = -1
var team_id: int = -1
var room_id: String = ""
var reconnect_token: String = ""
var events: Array[Dictionary] = []
var online_replay_manifest: Dictionary = {}
var online_replay_frames: Array[Dictionary] = []
var online_replay_commands: Array[Dictionary] = []
var online_replay_loading := false
var online_replay_ready := false
var _hello_sent: bool = false
var _hello_acked: bool = false
var _send_sequence: int = 1
var _receive_sequence: int = 1
var _next_game_input_id: int = 1
var _pending_game_input_id: int = 0
var _next_arena_input_id: int = 1
var _pending_arena_input_id: int = 0


func connect_to_loopback(url: String, requested_client_id: String, client_nonce: String) -> Error:
	if not _is_loopback_url(url):
		return ERR_INVALID_PARAMETER
	return connect_to_server(url, requested_client_id, client_nonce)


func connect_to_server(url: String, requested_client_id: String, client_nonce: String) -> Error:
	if not supports_server_url(url) or not _valid_client_id(requested_client_id) or client_nonce.length() < 16 or client_nonce.length() > 64:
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
	team_slot = -1
	team_id = -1
	events.clear()
	_hello_sent = false
	_hello_acked = false
	_send_sequence = 1
	_receive_sequence = 1
	_next_game_input_id = 1
	_pending_game_input_id = 0
	_next_arena_input_id = 1
	_pending_arena_input_id = 0
	online_replay_manifest.clear()
	online_replay_frames.clear()
	online_replay_commands.clear()
	online_replay_loading = false
	online_replay_ready = false
	return socket.connect_to_url(url)


static func supports_server_url(url: String) -> bool:
	if url.is_empty() or url.length() > 2048 or url.contains(" ") or url.contains("\n") or url.contains("\r") or url.contains("\t"):
		return false
	if _is_loopback_url(url):
		return true
	if not url.begins_with("wss://"):
		return false
	var authority := url.substr(6)
	for delimiter in ["/", "?", "#"]:
		var delimiter_index := authority.find(delimiter)
		if delimiter_index >= 0:
			authority = authority.substr(0, delimiter_index)
			break
	return not authority.is_empty() and not authority.begins_with(":") and not authority.ends_with(":") and not authority.contains("@")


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
		if int(frame.version) != Protocol.VERSION and int(frame.version) != Protocol.GAME_VERSION and int(frame.version) != Protocol.ARENA_VERSION and int(frame.version) != Protocol.TEAM_ARENA_VERSION:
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
		elif kind == 5 or kind == 6 or kind == 7 or kind == 9 or (int(frame.version) == Protocol.VERSION and kind == 14):
			if kind == 5:
				room_id = str(payload.room_id)
			elif int(frame.version) == Protocol.VERSION and kind == 14:
				room_id = str(payload.room_id)
			_emit_event({"version": int(frame.version), "kind": kind, "payload": payload})
		elif int(frame.version) == Protocol.VERSION and kind == 11:
			if str(payload.status) == "matched":
				room_id = str(payload.room_id)
			_emit_event({"version": int(frame.version), "kind": kind, "payload": payload})
		elif int(frame.version) == Protocol.VERSION and (kind == 16 or kind == 17 or kind == 18):
			if not _consume_online_replay_page(kind, payload):
				return
			_emit_event({"version": int(frame.version), "kind": kind, "payload": payload})
		elif int(frame.version) == Protocol.GAME_VERSION and (kind == 8 or kind == 10 or kind == 11 or kind == 14):
			if kind == 8 or kind == 14:
				game_slot = int(payload.player_slot)
				reconnect_token = str(payload.reconnect_token)
			if kind == 8 or kind == 10 or kind == 14:
				var snapshot: Dictionary = payload.snapshot if kind == 8 or kind == 14 else payload
				var input_ids: Array = snapshot.input_ids
				if kind == 14 and game_slot >= 0:
					_next_game_input_id = int(input_ids[game_slot]) + 1
					_pending_game_input_id = 0
				if game_slot >= 0 and int(input_ids[game_slot]) >= _pending_game_input_id:
					_pending_game_input_id = 0
			_emit_event({"version": int(frame.version), "kind": kind, "payload": payload})
		elif int(frame.version) == Protocol.ARENA_VERSION and (kind == 13 or kind == 15 or kind == 16 or kind == 17 or kind == 19):
			if kind == 13 or kind == 19:
				game_slot = int(payload.player_slot)
				reconnect_token = str(payload.reconnect_token)
			if kind == 13 or kind == 15 or kind == 19:
				var snapshot: Dictionary = payload.snapshot if kind == 13 or kind == 19 else payload
				var input_ids: Array = snapshot.input_ids
				if kind == 19 and game_slot >= 0:
					_next_arena_input_id = int(input_ids[game_slot]) + 1
					_pending_arena_input_id = 0
				if game_slot >= 0 and int(input_ids[game_slot]) >= _pending_arena_input_id:
					_pending_arena_input_id = 0
			_emit_event({"version": int(frame.version), "kind": kind, "payload": payload})
		elif int(frame.version) == Protocol.TEAM_ARENA_VERSION and (kind == 21 or kind == 23 or kind == 24 or kind == 26):
			if kind == 21:
				team_slot = int(payload.player_slot)
				team_id = int(payload.team)
				reconnect_token = str(payload.reconnect_token)
			if kind == 21 or kind == 23:
				var snapshot: Dictionary = payload.snapshot if kind == 21 else payload
				var input_ids: Array = snapshot.input_ids
				if kind == 21 and team_slot >= 0:
					_next_arena_input_id = int(input_ids[team_slot]) + 1
					_pending_arena_input_id = 0
				if team_slot >= 0 and int(input_ids[team_slot]) >= _pending_arena_input_id:
					_pending_arena_input_id = 0
			_emit_event({"version": int(frame.version), "kind": kind, "payload": payload})
		else:
			_fail("unexpected server message kind")
			return


func create_room(make_public: bool = false) -> Error:
	if not _hello_acked:
		return ERR_UNAUTHORIZED
	return OK if _send_json(3, {"visibility": "public"} if make_public else {}) else ERR_CONNECTION_ERROR


func list_public_rooms() -> Error:
	if not _hello_acked:
		return ERR_UNAUTHORIZED
	return OK if _send_json(8, {}) else ERR_CONNECTION_ERROR


func join_matchmaking() -> Error:
	if not _hello_acked:
		return ERR_UNAUTHORIZED
	return OK if _send_json(10, {}) else ERR_CONNECTION_ERROR


func cancel_matchmaking() -> Error:
	if not _hello_acked:
		return ERR_UNAUTHORIZED
	return OK if _send_json(12, {}) else ERR_CONNECTION_ERROR


func join_room(room_id: String) -> Error:
	if not _hello_acked or room_id.is_empty() or room_id.length() > 32:
		return ERR_INVALID_PARAMETER
	return OK if _send_json(4, {"room_id": room_id}) else ERR_CONNECTION_ERROR


func spectate_room(room_id: String) -> Error:
	var chosen_room := room_id.strip_edges()
	if not _hello_acked or chosen_room.length() != 11 or not chosen_room.begins_with("room-"):
		return ERR_INVALID_PARAMETER
	return OK if _send_json(13, {"room_id": chosen_room}) else ERR_CONNECTION_ERROR


func request_arena_replay() -> Error:
	if not _hello_acked or room_id.is_empty() or online_replay_loading:
		return ERR_UNAUTHORIZED
	online_replay_manifest.clear()
	online_replay_frames.clear()
	online_replay_commands.clear()
	online_replay_ready = false
	online_replay_loading = true
	if not _send_json(15, {"room_id": room_id, "stream": "frames", "start": 0}):
		online_replay_loading = false
		return ERR_CONNECTION_ERROR
	return OK


func save_online_replay() -> Dictionary:
	if not online_replay_ready:
		return {"ok": false, "error": "replay is not fully downloaded"}
	var directory := "user://replays"
	var absolute_directory := ProjectSettings.globalize_path(directory)
	if not DirAccess.dir_exists_absolute(absolute_directory) and DirAccess.make_dir_recursive_absolute(absolute_directory) != OK:
		return {"ok": false, "error": "could not create replay directory"}
	var path := "%s/anima-wilds-%s-replay-v1.json" % [directory, str(online_replay_manifest.room_id)]
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "error": "could not open replay file"}
	file.store_string(JSON.stringify({"manifest": online_replay_manifest, "frames": online_replay_frames, "commands": online_replay_commands}, "\t"))
	file.close()
	return {"ok": true, "path": path}


func _request_arena_replay_page(stream: String, start: int) -> bool:
	return _send_json(15, {"room_id": room_id, "stream": stream, "start": start})


func _consume_online_replay_page(kind: int, payload: Dictionary) -> bool:
	if kind == 16:
		if not online_replay_loading or str(payload.room_id) != room_id:
			_fail("replay manifest does not match the requested room")
			return false
		online_replay_manifest = payload.duplicate(true)
		online_replay_frames.clear()
		online_replay_commands.clear()
		online_replay_loading = true
		online_replay_ready = false
		return true
	if not online_replay_loading or online_replay_manifest.is_empty() or str(payload.room_id) != room_id:
		_fail("replay page arrived without its manifest")
		return false
	if kind == 17:
		if int(payload.start) != online_replay_frames.size() or int(payload.total) != int(online_replay_manifest.frame_count):
			_fail("replay frame pages are missing or out of order")
			return false
		for replay_frame in payload.frames:
			online_replay_frames.append(replay_frame.duplicate(true))
		if online_replay_frames.size() < int(online_replay_manifest.frame_count):
			if not _request_arena_replay_page("frames", online_replay_frames.size()):
				_fail("could not request the next replay frame page")
				return false
			return true
		if int(online_replay_frames[0].tick) != 0 or int(online_replay_frames.back().tick) != int(online_replay_manifest.final_tick) or str(online_replay_frames.back().state_hash) != str(online_replay_manifest.state_hash):
			_fail("replay frames do not match the terminal manifest")
			return false
		if not _request_arena_replay_page("commands", 0):
			_fail("could not request the replay command stream")
			return false
		return true
	if int(payload.start) != online_replay_commands.size() or int(payload.total) != int(online_replay_manifest.command_count):
		_fail("replay command pages are missing or out of order")
		return false
	for replay_command in payload.commands:
		online_replay_commands.append(replay_command.duplicate(true))
	if online_replay_commands.size() < int(online_replay_manifest.command_count):
		if not _request_arena_replay_page("commands", online_replay_commands.size()):
			_fail("could not request the next replay command page")
			return false
		return true
	online_replay_loading = false
	online_replay_ready = true
	return true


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


func start_team_arena() -> Error:
	if not _hello_acked or room_id.is_empty():
		return ERR_UNAUTHORIZED
	return OK if _send_json(20, {}, Protocol.TEAM_ARENA_VERSION) else ERR_CONNECTION_ERROR


func resume_arena() -> Error:
	if not _hello_acked or room_id.is_empty() or reconnect_token.length() != 32:
		return ERR_INVALID_PARAMETER
	var payload := {"room_id": room_id, "reconnect_token": reconnect_token}
	if not Protocol.validate_arena_payload(18, payload):
		return ERR_INVALID_PARAMETER
	return OK if _send_json(18, payload, Protocol.ARENA_VERSION) else ERR_CONNECTION_ERROR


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


func send_team_arena_input(action: String) -> Error:
	var payload := {"input_id": _next_arena_input_id, "action": action}
	if not _hello_acked or team_slot < 0 or _pending_arena_input_id > 0 or not Protocol.validate_team_arena_payload(22, payload):
		return ERR_INVALID_PARAMETER
	var result := _send_json(22, payload, Protocol.TEAM_ARENA_VERSION)
	if result:
		_pending_arena_input_id = _next_arena_input_id
		_next_arena_input_id += 1
	return OK if result else ERR_CONNECTION_ERROR


func resume_team_arena() -> Error:
	if not _hello_acked or room_id.is_empty() or reconnect_token.length() != 32:
		return ERR_INVALID_PARAMETER
	var payload := {"room_id": room_id, "reconnect_token": reconnect_token}
	if not Protocol.validate_team_arena_payload(25, payload):
		return ERR_INVALID_PARAMETER
	return OK if _send_json(25, payload, Protocol.TEAM_ARENA_VERSION) else ERR_CONNECTION_ERROR


func resume_game() -> Error:
	if not _hello_acked or room_id.is_empty() or reconnect_token.length() != 32:
		return ERR_INVALID_PARAMETER
	return OK if _send_json(12, {"room_id": room_id, "reconnect_token": reconnect_token}, Protocol.GAME_VERSION) else ERR_CONNECTION_ERROR


func resume_active_game() -> Error:
	if not _hello_acked or room_id.is_empty() or reconnect_token.length() != 32:
		return ERR_INVALID_PARAMETER
	return OK if _send_json(13, {"room_id": room_id, "reconnect_token": reconnect_token}, Protocol.GAME_VERSION) else ERR_CONNECTION_ERROR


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
		9:
			if version != Protocol.VERSION or not payload.get("rooms", []) is Array or payload.rooms.size() > 16 or payload.get("truncated") is not bool:
				return false
			for room_value in payload.rooms:
				if not room_value is Dictionary or str(room_value.get("room_id", "")).length() != 11 or not str(room_value.get("room_id", "")).begins_with("room-") or int(room_value.get("member_count", 0)) != 1:
					return false
			return true
		6:
			return not str(payload.get("code", "")).is_empty() and not str(payload.get("message", "")).is_empty()
		7:
			return version == Protocol.VERSION and not str(payload.get("nonce", "")).is_empty() and str(payload.get("nonce", "")).length() <= 64
		8:
			return version == Protocol.GAME_VERSION and str(payload.get("rules_version", "")) == "coop-seed-grove-v1" and int(payload.get("player_slot", -1)) in [0, 1] and str(payload.get("reconnect_token", "")).length() == 32 and _valid_snapshot(payload.get("snapshot", {}))
		10:
			return version == Protocol.GAME_VERSION and _valid_snapshot(payload)
		11:
			if version == Protocol.VERSION:
				var status := str(payload.get("status", ""))
				if status == "queued" or status == "cancelled":
					return payload.size() == 1
				return status == "matched" and payload.size() == 4 and str(payload.get("room_id", "")).length() == 11 and str(payload.room_id).begins_with("room-") and payload.get("host") is bool and int(payload.get("member_count", 0)) == 2
			return version == Protocol.GAME_VERSION and str(payload.get("rules_version", "")) == "coop-seed-grove-v1" and ["success", "timeout", "aborted"].has(str(payload.get("outcome", ""))) and str(payload.get("state_hash", "")).length() == 64
		14:
			if version == Protocol.VERSION:
				return str(payload.get("room_id", "")).length() == 11 and str(payload.room_id).begins_with("room-") and str(payload.get("role", "")) == "spectator" and int(payload.get("spectator_count", 0)) >= 1 and int(payload.get("spectator_count", 0)) <= 6
			return version == Protocol.GAME_VERSION and str(payload.get("rules_version", "")) == "coop-seed-grove-v1" and int(payload.get("player_slot", -1)) in [0, 1] and str(payload.get("reconnect_token", "")).length() == 32 and _valid_snapshot(payload.get("snapshot", {}))
		16, 17:
			if version == Protocol.VERSION:
				return Protocol.validate_arena_replay_payload(kind, payload)
			return version == Protocol.ARENA_VERSION and Protocol.validate_arena_payload(kind, payload)
		18:
			return version == Protocol.VERSION and Protocol.validate_arena_replay_payload(kind, payload)
		13, 15, 19:
			return version == Protocol.ARENA_VERSION and Protocol.validate_arena_payload(kind, payload)
		20, 21, 22, 23, 24, 25, 26:
			return version == Protocol.TEAM_ARENA_VERSION and Protocol.validate_team_arena_payload(kind, payload)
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


static func _is_loopback_url(url: String) -> bool:
	return url.begins_with("ws://127.0.0.1:") or url.begins_with("ws://[::1]:") or url.begins_with("ws://localhost:")


func _valid_client_id(value: String) -> bool:
	if value.is_empty() or value.length() > 32:
		return false
	for character in value:
		var code := character.unicode_at(0)
		if not ((code >= 48 and code <= 57) or (code >= 65 and code <= 90) or (code >= 97 and code <= 122) or code == 45 or code == 95):
			return false
	return true
