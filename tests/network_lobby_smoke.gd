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
	var room_id := ""
	var created := false
	var joined := false
	var ping_sent := false
	var ping_echoed := false
	var guest_connected := false
	var deadline := Time.get_ticks_msec() + 8000
	while Time.get_ticks_msec() < deadline and (not joined or not ping_echoed):
		host.poll()
		while not host.events.is_empty():
			var host_event: Dictionary = host.pop_event()
			if int(host_event.kind) == 2 and not created:
				assert(host.create_room() == OK, "host should create after HelloAck")
				created = true
			elif int(host_event.kind) == 5:
				room_id = str(host_event.payload.room_id)
				if not ping_sent:
					assert(host.ping("round-trip-01") == OK, "ready host should send ping")
					ping_sent = true
			elif int(host_event.kind) == 7:
				assert(str(host_event.payload.nonce) == "round-trip-01", "ping response should echo nonce")
				ping_echoed = true
			if int(host_event.kind) == 6:
				_fail("host lobby error: %s" % host_event.payload)
				return
		if not room_id.is_empty() and not guest_connected:
			if guest.connect_to_loopback(url, "smoke-guest", "guest-nonce-0123456") != OK:
				_fail("guest connection could not start")
				return
			guest_connected = true
		if guest_connected:
			guest.poll()
			while not guest.events.is_empty():
				var guest_event: Dictionary = guest.pop_event()
				if int(guest_event.kind) == 2:
					assert(guest.join_room(room_id) == OK, "guest should join after HelloAck")
				elif int(guest_event.kind) == 5:
					assert(str(guest_event.payload.room_id) == room_id, "guest should join the host room")
					assert(int(guest_event.payload.member_count) == 2, "room should count both clients")
					joined = true
				elif int(guest_event.kind) == 6:
					_fail("guest lobby error: %s" % guest_event.payload)
					return
		await create_timer(0.01).timeout
	host.close()
	guest.close()
	if not joined:
		_fail("host/guest Hello/CreateRoom/JoinRoom handshake timed out")
		return
	print("network_lobby_smoke: PASS (loopback binary WebSocket hello, create/join, ping echo and clean close)")
	quit(0)


func _fail(message: String) -> void:
	push_error("network_lobby_smoke: %s" % message)
	quit(1)
