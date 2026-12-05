extends SceneTree

const ArenaScene = preload("res://scenes/network_arena.tscn")

var host
var guest
var host_snapshots: Dictionary = {}
var guest_snapshots: Dictionary = {}
var guest_errors: Array[Dictionary] = []
var guest_result: Dictionary = {}
var failed := false
var bundled_server_mode := false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var url := OS.get_environment("ANIMA_WILDS_ARENA_URL")
	bundled_server_mode = url.is_empty()
	host = ArenaScene.instantiate()
	guest = ArenaScene.instantiate()
	if not bundled_server_mode:
		host.set_meta("suppress_server_autostart", true)
		guest.set_meta("suppress_server_autostart", true)
	root.add_child(host)
	root.add_child(guest)
	await process_frame
	if bundled_server_mode:
		if not await _wait_until(func() -> bool: return str(host.url_field.text).begins_with("ws://127.0.0.1:"), 8000):
			_fail("bundled loopback server should become ready from the packaged client")
			_cleanup()
			return
		url = host.url_field.text
		guest.url_field.text = url
	if host.connect_to(url, "arena-scene-host") != OK or guest.connect_to(url, "arena-scene-guest") != OK:
		_fail("both arena scene instances should connect to the temporary loopback server")
		_cleanup()
		return
	host.network_client.event_received.connect(_on_host_event)
	guest.network_client.event_received.connect(_on_guest_event)
	if not await _wait_until(func() -> bool: return host.network_client.state == "ready" and guest.network_client.state == "ready", 8000):
		_fail("both scene clients should complete the lobby handshake")
		_cleanup()
		return
	host.public_room_toggle.button_pressed = true
	if host.create_room() != OK or not await _wait_until(func() -> bool: return not str(host.network_client.room_id).is_empty(), 5000):
		_fail("host scene should create an arena room")
		_cleanup()
		return
	var room_id := str(host.network_client.room_id)
	if guest.browse_public_rooms() != OK or not await _wait_until(func() -> bool: return guest.public_rooms_menu.item_count == 1, 5000):
		_fail("guest scene should discover the host's public room")
		_cleanup()
		return
	guest._on_public_room_selected(0)
	if str(guest.room_field.text) != room_id:
		_fail("selecting a public room should fill the join field")
		_cleanup()
		return
	if guest.join_room() != OK or not await _wait_until(func() -> bool: return not guest_errors.is_empty() or not bool(host.start_button.disabled), 5000):
		_fail("guest scene should join and the host should see a full room")
		_cleanup()
		return
	if not guest_errors.is_empty():
		_fail("server unexpectedly rejected room join: %s" % str(guest_errors.back()))
		_cleanup()
		return
	# A guest may send Start at the protocol layer, but the server must reject
	# it. The scene should surface the authoritative error instead of starting.
	if guest.network_client.start_arena() != OK or not await _wait_until(func() -> bool: return not guest_errors.is_empty(), 4000):
		_fail("server should reject a non-host Start request")
		_cleanup()
		return
	if not guest.status_label.text.to_lower().contains("error") and not guest.status_label.text.to_lower().contains("reject"):
		_fail("scene status should surface the server rejection")
		_cleanup()
		return
	host.start_button.pressed.emit()
	if not await _wait_until(func() -> bool: return host.local_slot == 0 and guest.local_slot == 1 and not host.last_snapshot.is_empty() and not guest.last_snapshot.is_empty(), 5000):
		_fail("host Start should launch both scene clients with assigned slots and snapshots")
		_cleanup()
		return
	if host.get_viewport().gui_get_focus_owner() != null or guest.get_viewport().gui_get_focus_owner() != null:
		_fail("arena start should release lobby text/button focus so combat controls receive keys")
		_cleanup()
		return
	if host.arena_visual == null or guest.arena_visual == null or host.arena_visual.find_children("*", "Sprite2D", true, false).size() < 2 or guest.arena_visual.find_children("*", "Sprite2D", true, false).size() < 2:
		_fail("each scene should render the two approved animal sprites")
		_cleanup()
		return
	if host.submit_action("east") != OK or guest.submit_action("west") != OK:
		_fail("each scene should submit one legal arena input")
		_cleanup()
		return
	if not await _wait_until(Callable(self, "_clients_share_authoritative_ack"), 5000):
		_fail("scene clients should render matching authoritative snapshots and acknowledge both inputs")
		_cleanup()
		return
	var shared_hash := _common_snapshot_hash()
	var old_reconnect_token: String = str(host.network_client.reconnect_token)
	host.network_client.close()
	if not await _wait_until(func() -> bool: return guest.status_label.text.contains("match paused"), 5000):
		_fail("remaining scene should be told that the match is paused for reconnect")
		_cleanup()
		return
	if host.connect_to(url, "arena-scene-host-reconnected") != OK:
		_fail("disconnected scene should reconnect through its existing arena client")
		_cleanup()
		return
	if not await _wait_until(func() -> bool: return host.match_started and host.local_slot == 0 and host.last_snapshot.get("state_hash", "") == guest.last_snapshot.get("state_hash", ""), 5000):
		_fail("scene should automatically resume its saved fighter slot and shared authoritative state")
		_cleanup()
		return
	if host.network_client.reconnect_token == old_reconnect_token:
		_fail("scene resume should rotate the one-time reconnect token")
		_cleanup()
		return
	var next_input_id := int(host.last_snapshot.input_ids[0]) + 1
	if host.submit_action("east") != OK or not await _wait_until(func() -> bool: return int(host.last_snapshot.input_ids[0]) >= next_input_id, 5000):
		_fail("resumed scene should submit the next authoritative input sequence")
		_cleanup()
		return
	guest.network_client.close()
	_cleanup()
	print("network_arena_scene_smoke: PASS (%s, host rejection, animal rendering, shared ACK %s, paused disconnect and same-slot reconnect)" % ["bundled packaged server" if bundled_server_mode else "two arena scenes", shared_hash])
	quit(0)


func _on_host_event(event: Dictionary) -> void:
	if int(event.get("version", 0)) == 3 and int(event.get("kind", 0)) in [13, 15]:
		var payload: Dictionary = event.get("payload", {})
		var snapshot: Dictionary = payload.get("snapshot", payload)
		host_snapshots[int(snapshot.get("tick", -1))] = snapshot.duplicate(true)


func _on_guest_event(event: Dictionary) -> void:
	if int(event.get("version", 0)) == 3 and int(event.get("kind", 0)) in [13, 15]:
		var payload: Dictionary = event.get("payload", {})
		var snapshot: Dictionary = payload.get("snapshot", payload)
		guest_snapshots[int(snapshot.get("tick", -1))] = snapshot.duplicate(true)
	elif int(event.get("version", 0)) == 3 and int(event.get("kind", 0)) == 16:
		guest_result = event.get("payload", {}).duplicate(true)
	elif int(event.get("version", 0)) == 3 and int(event.get("kind", 0)) == 17:
		guest_errors.append(event.get("payload", {}).duplicate(true))


func _clients_share_authoritative_ack() -> bool:
	for tick_value in host_snapshots.keys():
		var tick := int(tick_value)
		if not guest_snapshots.has(tick):
			continue
		var host_snapshot: Dictionary = host_snapshots[tick]
		var guest_snapshot: Dictionary = guest_snapshots[tick]
		var host_ids: Array = host_snapshot.get("input_ids", [])
		var guest_ids: Array = guest_snapshot.get("input_ids", [])
		if host_ids.size() == 2 and guest_ids.size() == 2 and int(host_ids[0]) >= 1 and int(host_ids[1]) >= 1 and host_snapshot.get("state_hash") == guest_snapshot.get("state_hash") and guest_ids == host_ids:
			return true
	return false


func _common_snapshot_hash() -> String:
	for tick_value in host_snapshots.keys():
		var tick := int(tick_value)
		if guest_snapshots.has(tick) and host_snapshots[tick].get("state_hash") == guest_snapshots[tick].get("state_hash"):
			return str(host_snapshots[tick].get("state_hash", ""))
	return ""


func _wait_until(condition: Callable, timeout_msec: int) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_msec
	while Time.get_ticks_msec() < deadline:
		if condition.call():
			return true
		await process_frame
	return condition.call()


func _cleanup() -> void:
	for arena in [host, guest]:
		if arena != null and is_instance_valid(arena):
			if arena.network_client != null:
				arena.network_client.close()
			arena.queue_free()


func _fail(message: String) -> void:
	if failed:
		return
	failed = true
	push_error("network_arena_scene_smoke: " + message)
	_cleanup()
	quit(1)
