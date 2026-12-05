extends SceneTree

const NetworkClientScript = preload("res://scripts/network_client.gd")

var host
var guest
var room_id := ""
var arena_start_sent := false
var guest_connect_attempted := false
var host_started := false
var guest_started := false
var host_input_acknowledged := false
var guest_input_acknowledged := false
var host_hashes: Dictionary = {}
var guest_hashes: Dictionary = {}
var guest_result: Dictionary = {}
var guest_pause_notified := false
var reconnecting := false
var resumed_snapshot: Dictionary = {}
var peer_resumed_snapshot: Dictionary = {}
var host_trace: Array[String] = []
var guest_trace: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var url := OS.get_environment("ANIMA_WILDS_ARENA_URL")
	if url.is_empty():
		_fail("ANIMA_WILDS_ARENA_URL is required")
		return
	host = NetworkClientScript.new()
	guest = NetworkClientScript.new()
	if host.connect_to_loopback(url, "arena-client-host", "arena-host-nonce-012345") != OK:
		_fail("host could not connect to the loopback lobby")
		return
	var deadline := Time.get_ticks_msec() + 8000
	while Time.get_ticks_msec() < deadline and (not host_started or not guest_started or not host_input_acknowledged or not guest_input_acknowledged or _common_hash().is_empty()):
		host.poll()
		while not host.events.is_empty():
			_handle_host_event(host.pop_event())
		if not room_id.is_empty() and not guest_connect_attempted:
			guest_connect_attempted = true
			var err: Error = guest.connect_to_loopback(url, "arena-client-guest", "arena-guest-nonce-012345")
			if err != OK:
				_fail("guest could not connect to the loopback lobby")
				return
		if guest.socket != null:
			guest.poll()
			while not guest.events.is_empty():
				_handle_guest_event(guest.pop_event())
		await process_frame
	if not host_started or not guest_started:
		_fail("both clients did not receive arena start (host=%s, guest=%s)" % [str(host_trace), str(guest_trace)])
		return
	if not host_input_acknowledged or not guest_input_acknowledged:
		_fail("both arena inputs were not acknowledged in snapshots")
		return
	var shared_hash := _common_hash()
	if shared_hash.is_empty():
		_fail("the clients did not observe a matching authoritative snapshot")
		return
	var old_reconnect_token: String = str(host.reconnect_token)
	host.close()
	deadline = Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < deadline and not guest_pause_notified and guest_result.is_empty():
		guest.poll()
		while not guest.events.is_empty():
			_handle_guest_event(guest.pop_event())
		await process_frame
	if not guest_pause_notified or not guest_result.is_empty():
		_fail("disconnect should pause the match and notify the connected animal")
		return
	reconnecting = true
	if host.connect_to_loopback(url, "arena-client-host-reconnected", "arena-reconnect-nonce-012345") != OK:
		_fail("host could not reconnect during the grace window")
		return
	deadline = Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < deadline and (resumed_snapshot.is_empty() or peer_resumed_snapshot.is_empty()):
		host.poll()
		while not host.events.is_empty():
			_handle_host_event(host.pop_event())
		guest.poll()
		while not guest.events.is_empty():
			_handle_guest_event(guest.pop_event())
		if not guest_result.is_empty():
			_fail("match expired while reconnect was within its grace window")
			return
		await process_frame
	if resumed_snapshot.is_empty() or peer_resumed_snapshot.is_empty():
		_fail("both clients should receive the resumed authoritative snapshot")
		return
	if str(resumed_snapshot.state_hash) != str(peer_resumed_snapshot.state_hash) or host.game_slot != 0 or host.reconnect_token == old_reconnect_token:
		_fail("reconnect should preserve the fighter slot/state and rotate the token")
		return
	guest.close()
	host.close()
	print("network_arena_client_smoke: PASS (two Godot clients, shared AW v3 state, paused disconnect, slot-preserving reconnect and token rotation; %s)" % str(resumed_snapshot.state_hash))
	quit(0)


func _handle_host_event(event: Dictionary) -> void:
	var kind := int(event.get("kind", 0))
	var version := int(event.get("version", 0))
	host_trace.append("v%d/k%d %s" % [version, kind, str(event.get("payload", {}))])
	if version == 1 and kind == 2:
		if reconnecting:
			if host.resume_arena() != OK:
				_fail("host could not request arena resume")
		elif host.create_room() != OK:
			_fail("host could not create a room")
	elif version == 1 and kind == 5:
		room_id = str(event.payload.room_id)
		if int(event.payload.member_count) == 2 and not arena_start_sent:
			arena_start_sent = true
			if host.start_arena() != OK:
				_fail("host could not request arena start")
	elif version == 3 and kind == 13:
		host_started = int(event.payload.player_slot) == 0
		if host.send_arena_input("east") != OK:
			_fail("host arena input could not be sent")
	elif version == 3 and kind == 15:
		var snapshot: Dictionary = event.payload
		host_hashes[str(snapshot.tick)] = str(snapshot.state_hash)
		if int(snapshot.input_ids[0]) >= 1:
			host_input_acknowledged = true
	elif version == 3 and kind == 19:
		resumed_snapshot = event.payload.snapshot
	elif kind == 17:
		_fail("host received arena error: %s" % event.payload)


func _handle_guest_event(event: Dictionary) -> void:
	var kind := int(event.get("kind", 0))
	var version := int(event.get("version", 0))
	guest_trace.append("v%d/k%d %s" % [version, kind, str(event.get("payload", {}))])
	if version == 1 and kind == 2:
		if guest.join_room(room_id) != OK:
			_fail("guest could not join the host room")
	elif version == 3 and kind == 13:
		guest_started = int(event.payload.player_slot) == 1
		if guest.send_arena_input("west") != OK:
			_fail("guest arena input could not be sent")
	elif version == 3 and kind == 15:
		var snapshot: Dictionary = event.payload
		guest_hashes[str(snapshot.tick)] = str(snapshot.state_hash)
		if guest_pause_notified:
			peer_resumed_snapshot = snapshot
		if int(snapshot.input_ids[1]) >= 1:
			guest_input_acknowledged = true
	elif version == 3 and kind == 16:
		guest_result = event.payload
	elif version == 3 and kind == 17:
		if str(event.payload.get("code", "")) == "opponent_disconnected":
			guest_pause_notified = true
		else:
			_fail("guest received arena error: %s" % event.payload)


func _common_hash() -> String:
	for tick in host_hashes:
		if guest_hashes.has(tick) and host_hashes[tick] == guest_hashes[tick]:
			return str(host_hashes[tick])
	return ""


func _fail(message: String) -> void:
	push_error("network_arena_client_smoke: " + message)
	if host != null:
		host.close()
	if guest != null:
		guest.close()
	quit(1)
