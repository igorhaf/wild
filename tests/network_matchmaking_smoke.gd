extends SceneTree

const ArenaScene = preload("res://scenes/network_arena.tscn")

var host: Node2D
var guest: Node2D

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var url := OS.get_environment("ANIMA_WILDS_LOBBY_URL")
	if url.is_empty():
		_fail("ANIMA_WILDS_LOBBY_URL is required")
		return
	host = ArenaScene.instantiate()
	guest = ArenaScene.instantiate()
	host.set_meta("suppress_server_autostart", true)
	guest.set_meta("suppress_server_autostart", true)
	root.add_child(host)
	root.add_child(guest)
	await process_frame
	if host.connect_to(url, "matchmaking-ui-host") != OK or guest.connect_to(url, "matchmaking-ui-guest") != OK:
		_fail("arena scene clients could not connect")
		return
	if not await _wait_until(func() -> bool: return host.network_client.state == "ready" and guest.network_client.state == "ready", 5000):
		_fail("arena scene clients should complete the lobby handshake")
		return
	assert(host.matchmake_button.text == "Quick Match", "arena scene should expose the quick-match action")
	if host.queue_matchmaking() != OK or not await _wait_until(func() -> bool: return host.status_label.text.contains("searching"), 5000):
		_fail("first arena scene should enter the matchmaking queue")
		return
	if guest.queue_matchmaking() != OK:
		_fail("second arena scene should enter the matchmaking queue")
		return
	if not await _wait_until(func() -> bool: return host.network_client.room_id == guest.network_client.room_id and not host.network_client.room_id.is_empty() and not host.start_button.disabled and guest.start_button.disabled, 5000):
		_fail("queue match should assign a private room and host role to the oldest client")
		return
	var matched_room := str(host.network_client.room_id)
	if host.start_match() != OK or not await _wait_until(func() -> bool: return host.match_started and guest.match_started, 5000):
		_fail("matched host should start the authoritative arena for both scenes")
		return
	if not await _wait_until(Callable(self, "_clients_share_snapshot"), 5000):
		_fail("matched arena scenes should converge on one authoritative snapshot tick")
		return
	assert(host.room_field.text == matched_room and guest.room_field.text == matched_room, "both scenes should display the matched room")
	assert(host.local_slot == 0 and guest.local_slot == 1, "matched scenes should receive stable arena slots")
	assert(str(host.last_snapshot.state_hash) == str(guest.last_snapshot.state_hash), "matched scenes should render the same authoritative initial state")
	host.network_client.close()
	guest.network_client.close()
	host.free()
	guest.free()
	print("network_matchmaking_smoke: PASS (arena UI FIFO queue, private room match, host role, authoritative start and shared state)")
	quit(0)

func _wait_until(predicate: Callable, timeout_msec: int) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_msec
	while Time.get_ticks_msec() < deadline:
		if predicate.call():
			return true
		await create_timer(0.01).timeout
	return predicate.call()

func _clients_share_snapshot() -> bool:
	if host.last_snapshot.is_empty() or guest.last_snapshot.is_empty():
		return false
	return int(host.last_snapshot.get("tick", -1)) == int(guest.last_snapshot.get("tick", -2)) and str(host.last_snapshot.get("state_hash", "")) == str(guest.last_snapshot.get("state_hash", ""))

func _fail(message: String) -> void:
	push_error("network_matchmaking_smoke: %s" % message)
	quit(1)
