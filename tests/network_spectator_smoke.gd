extends SceneTree

const ArenaScene = preload("res://scenes/network_arena.tscn")

var host: Node2D
var guest: Node2D
var spectator: Node2D

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var url := OS.get_environment("ANIMA_WILDS_LOBBY_URL")
	if url.is_empty():
		_fail("ANIMA_WILDS_LOBBY_URL is required")
		return
	host = _make_scene()
	guest = _make_scene()
	spectator = _make_scene()
	root.add_child(host)
	root.add_child(guest)
	root.add_child(spectator)
	await process_frame
	if host.connect_to(url, "spectator-ui-host") != OK or guest.connect_to(url, "spectator-ui-guest") != OK or spectator.connect_to(url, "spectator-ui-viewer") != OK:
		_fail("three arena scene clients should connect")
		_cleanup()
		return
	if not await _wait_until(func() -> bool: return host.network_client.state == "ready" and guest.network_client.state == "ready" and spectator.network_client.state == "ready", 5000):
		_fail("all arena scene clients should complete Hello")
		_cleanup()
		return
	if host.create_room() != OK or not await _wait_until(func() -> bool: return not host.network_client.room_id.is_empty(), 5000):
		_fail("host should create an arena room")
		_cleanup()
		return
	var room_id := str(host.network_client.room_id)
	if guest.join_room(room_id) != OK or not await _wait_until(func() -> bool: return not host.start_button.disabled, 5000):
		_fail("second player should fill the duel room")
		_cleanup()
		return
	if host.start_match() != OK or not await _wait_until(func() -> bool: return host.match_started and guest.match_started, 5000):
		_fail("host should start the authoritative duel before the viewer joins")
		_cleanup()
		return
	if spectator.spectate_room(room_id) != OK or not await _wait_until(func() -> bool: return spectator.is_spectator and not spectator.last_snapshot.is_empty(), 5000):
		_fail("viewer should join the active match and receive an immediate snapshot")
		_cleanup()
		return
	var initial_tick := int(spectator.last_snapshot.tick)
	if spectator.local_slot != -1 or spectator.network_client.game_slot != -1 or spectator.start_button.disabled == false:
		_fail("viewer must have no fighter slot and cannot start the match")
		_cleanup()
		return
	if spectator.submit_action("east") != ERR_UNAVAILABLE:
		_fail("spectator scene must reject local combat actions")
		_cleanup()
		return
	if not await _wait_until(func() -> bool: return int(spectator.last_snapshot.get("tick", initial_tick)) > initial_tick and int(host.last_snapshot.get("tick", -1)) == int(spectator.last_snapshot.tick) and int(guest.last_snapshot.get("tick", -1)) == int(spectator.last_snapshot.tick), 5000):
		_fail("spectator and players should render the same subsequent authoritative tick")
		_cleanup()
		return
	if spectator.arena_visual == null or spectator.arena_visual.find_children("*", "Sprite2D", true, false).size() < 2:
		_fail("spectator should render both animal fighters")
		_cleanup()
		return
	var shared_hash := str(spectator.last_snapshot.state_hash)
	_cleanup()
	print("network_spectator_smoke: PASS (active room join, read-only UI, two animal fighters, shared tick/hash %s)" % shared_hash)
	quit(0)

func _make_scene() -> Node2D:
	var instance: Node2D = ArenaScene.instantiate()
	instance.set_meta("suppress_server_autostart", true)
	return instance

func _wait_until(predicate: Callable, timeout_msec: int) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_msec
	while Time.get_ticks_msec() < deadline:
		if predicate.call():
			return true
		await create_timer(0.01).timeout
	return predicate.call()

func _cleanup() -> void:
	for instance in [host, guest, spectator]:
		if instance == null:
			continue
		if instance.network_client != null:
			instance.network_client.close()
		instance.free()

func _fail(message: String) -> void:
	push_error("network_spectator_smoke: %s" % message)
	quit(1)
