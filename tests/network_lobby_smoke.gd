extends SceneTree

const Client = preload("res://scripts/network_client.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var url := OS.get_environment("ANIMA_WILDS_LOBBY_URL")
	if url.is_empty():
		_fail("ANIMA_WILDS_LOBBY_URL is required")
		return
	var rejected: RefCounted = Client.new()
	assert(rejected.connect_to_loopback("ws://192.0.2.1:9000/ws", "outside", "invalid-url-nonce-123") == ERR_INVALID_PARAMETER, "client must refuse non-loopback URLs")
	var host: RefCounted = Client.new()
	var guest: RefCounted = Client.new()
	if host.connect_to_loopback(url, "smoke-host", "host-nonce-01234567") != OK:
		_fail("host connection could not start")
		return
	var guest_connected := false
	var room_id := ""
	var host_room_ready := false
	var guest_room_ready := false
	var ping_echoed := false
	var start_sent := false
	var host_started := false
	var guest_started := false
	var host_input_id := 0
	var guest_input_id := 0
	var host_snapshot: Dictionary = {}
	var guest_snapshot: Dictionary = {}
	var host_result: Dictionary = {}
	var guest_result: Dictionary = {}
	var deadline := Time.get_ticks_msec() + 10000
	while Time.get_ticks_msec() < deadline and (host_result.is_empty() or guest_result.is_empty()):
		host.poll()
		while not host.events.is_empty():
			var host_event: Dictionary = host.pop_event()
			match int(host_event.kind):
				2:
					assert(host.create_room() == OK, "host should create after HelloAck")
				5:
					room_id = str(host_event.payload.room_id)
					host_room_ready = true
					assert(host.ping("round-trip-01") == OK, "host should ping after room creation")
				7:
					assert(str(host_event.payload.nonce) == "round-trip-01", "ping response should echo nonce")
					ping_echoed = true
				8:
					host_started = true
					host_snapshot = host_event.payload.snapshot
				10:
					host_snapshot = host_event.payload
				11:
					host_result = host_event.payload
				6:
					_fail("host server error: %s" % host_event.payload)
					return
		if host_room_ready and not guest_connected:
			if guest.connect_to_loopback(url, "smoke-guest", "guest-nonce-0123456") != OK:
				_fail("guest connection could not start")
				return
			guest_connected = true
		if guest_connected:
			guest.poll()
			while not guest.events.is_empty():
				var guest_event: Dictionary = guest.pop_event()
				match int(guest_event.kind):
					2:
						assert(guest.join_room(room_id) == OK, "guest should join the host room after HelloAck")
					5:
						guest_room_ready = true
					8:
						guest_started = true
						guest_snapshot = guest_event.payload.snapshot
					10:
						guest_snapshot = guest_event.payload
					11:
						guest_result = guest_event.payload
					6:
						_fail("guest server error: %s" % guest_event.payload)
						return
		if not start_sent and guest_room_ready and ping_echoed:
			assert(host.start_game() == OK, "host should start a full room")
			start_sent = true
		if host_started and not host_snapshot.is_empty() and host_input_id == int(host_snapshot.input_ids[host.game_slot]):
			var host_action := _next_action(host_snapshot, host.game_slot)
			if not host_action.is_empty():
				assert(host.send_game_input(host_action) == OK, "host input should be sent")
				host_input_id += 1
		if guest_started and not guest_snapshot.is_empty() and guest_input_id == int(guest_snapshot.input_ids[guest.game_slot]):
			var guest_action := _next_action(guest_snapshot, guest.game_slot)
			if not guest_action.is_empty():
				assert(guest.send_game_input(guest_action) == OK, "guest input should be sent")
				guest_input_id += 1
		await create_timer(0.01).timeout
	host.close()
	guest.close()
	if host_result.is_empty() or guest_result.is_empty():
		print("timeout host=", host.state, " slot=", host.game_slot, " inputs=", host_input_id, " snapshot=", host_snapshot)
		print("timeout guest=", guest.state, " slot=", guest.game_slot, " inputs=", guest_input_id, " snapshot=", guest_snapshot)
		_fail("cooperative objective timed out before both clients received Result")
		return
	assert(str(host_result.outcome) == "success" and str(guest_result.outcome) == "success", "authoritative result should be success")
	assert(str(host_result.state_hash) == str(guest_result.state_hash), "both clients should receive the same terminal state hash")
	assert(host_input_id > 0 and guest_input_id > 0, "both animal players must submit inputs")
	print("network_lobby_smoke: PASS (two Godot clients, fixed-tick inputs, authoritative snapshots/result, shared hash %s)" % str(host_result.state_hash))
	quit(0)


func _next_action(snapshot: Dictionary, slot: int) -> String:
	var players: Array = snapshot.get("players", [])
	var seeds: Array = snapshot.get("seeds", [])
	var player: Dictionary = players[slot]
	for seed_value in seeds:
		var seed: Dictionary = seed_value
		if int(seed.id) % 2 != slot:
			continue
		if int(player.x) < int(seed.x):
			return "east"
		if int(player.x) > int(seed.x):
			return "west"
		if int(player.y) < int(seed.y):
			return "south"
		if int(player.y) > int(seed.y):
			return "north"
		return "wait"
	return ""


func _fail(message: String) -> void:
	push_error("network_lobby_smoke: %s" % message)
	quit(1)
