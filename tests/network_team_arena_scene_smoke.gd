extends SceneTree

const Scene = preload("res://scenes/network_arena.tscn")

var players: Array = []
var spectator
var action_ticks := [-1, -1, -1, -1]
var failure := ""


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var url := OS.get_environment("ANIMA_WILDS_LOBBY_URL")
	if url.is_empty():
		_fail("ANIMA_WILDS_LOBBY_URL is required")
		return
	for slot in 4:
		var scene: Node2D = Scene.instantiate()
		scene.set_meta("suppress_server_autostart", true)
		players.append(scene)
		root.add_child(scene)
	await process_frame
	for slot in 4:
		if players[slot].connect_to(url, "team-scene-%d" % slot) != OK:
			_fail("scene client %d could not connect" % slot)
			return
	if not await _wait_until(func() -> bool: return _all_ready(players), 8000):
		_fail("four arena scenes did not complete their server handshakes")
		return
	if players[0].create_room() != OK or not await _wait_until(func() -> bool: return not players[0].network_client.room_id.is_empty(), 5000):
		_fail("first arena scene could not create a room")
		return
	var room_id: String = players[0].network_client.room_id
	for slot in range(1, 4):
		players[slot].room_field.text = room_id
		if players[slot].join_room() != OK or not await _wait_until(func() -> bool: return players[0].room_member_count == slot + 1, 5000):
			_fail("scene %d could not join the four-member room" % slot)
			return
	if players[0].start_button.disabled or players[0].start_button.text != "Start 2v2":
		_fail("four-member lobby should expose Start 2v2; host=%s count=%d label=%s disabled=%s" % [str(players[0].is_host), players[0].room_member_count, players[0].start_button.text, str(players[0].start_button.disabled)])
		return
	if players[0].start_match() != OK:
		_fail("host scene could not start the authoritative 2v2")
		return
	if not await _wait_until(func() -> bool: return _all_started(players), 5000):
		_fail("four arena scenes did not receive stable team slots and snapshots")
		return
	for slot in 4:
		var scene: Node2D = players[slot]
		if scene.arena_visual.fighter_views.size() != 4:
			_fail("scene %d did not render all four approved animal fighters" % slot)
			return
		if scene.local_team != scene.local_slot / 2:
			_fail("scene %d did not retain the server-assigned team" % slot)
	spectator = Scene.instantiate()
	spectator.set_meta("suppress_server_autostart", true)
	root.add_child(spectator)
	await process_frame
	if spectator.connect_to(url, "team-scene-spectator") != OK or not await _wait_until(func() -> bool: return spectator.network_client.state == "ready", 5000):
		_fail("arena spectator scene could not connect")
		return
	if spectator.spectate_room(room_id) != OK or not await _wait_until(func() -> bool: return spectator.is_spectator and spectator.last_snapshot.get("fighters", []).size() == 4, 5000):
		_fail("spectator scene did not receive the four-fighter opening snapshot")
		return
	var deadline := Time.get_ticks_msec() + 80_000
	while Time.get_ticks_msec() < deadline and (not _all_terminal(players) or spectator.terminal_result.is_empty()):
		for slot in 4:
			var scene: Node2D = players[slot]
			if scene.match_started and not scene.last_snapshot.is_empty() and int(scene.last_snapshot.tick) > action_ticks[slot]:
				var action := _next_action(scene.last_snapshot, scene.local_slot)
				if not action.is_empty() and scene.submit_action(action) == OK:
					action_ticks[slot] = int(scene.last_snapshot.tick)
		await process_frame
	if not _all_terminal(players) or spectator.terminal_result.is_empty():
		_fail("four scene clients and spectator did not receive the same terminal match result")
		return
	var expected: Dictionary = players[0].terminal_result
	for slot in 4:
		assert(players[slot].terminal_result == expected, "all animal arena scenes must display the shared terminal result")
	assert(spectator.terminal_result == expected, "team spectator scene must display the shared terminal result")
	assert(_all_true(action_ticks.map(func(value: int) -> bool: return value > 0)), "each player scene must submit at least one team input")
	for scene in players:
		scene.network_client.close()
		scene.queue_free()
	spectator.network_client.close()
	spectator.queue_free()
	print("network_team_arena_scene_smoke: PASS (four rendered animal fighters per client scene, host 2v2 flow, spectator scene, terminal hash %s)" % str(expected.state_hash))
	quit(0)


func _next_action(snapshot: Dictionary, own_slot: int) -> String:
	var fighters: Array = snapshot.fighters
	var own: Dictionary = fighters[own_slot]
	if int(own.hp) <= 0:
		return ""
	var target: Dictionary = {}
	var best_distance: int = 0x7fffffffffffffff
	for index in 4:
		if index / 2 == own_slot / 2:
			continue
		var candidate: Dictionary = fighters[index]
		if int(candidate.hp) <= 0:
			continue
		var distance: int = abs(int(candidate.x) - int(own.x)) + abs(int(candidate.y) - int(own.y))
		if distance < best_distance:
			best_distance = distance
			target = candidate
	if target.is_empty():
		return "wait"
	var dx := int(target.x) - int(own.x)
	var dy := int(target.y) - int(own.y)
	if abs(dx) > 78_000:
		return "east" if dx > 0 else "west"
	if abs(dy) > 30_000:
		return "south" if dy > 0 else "north"
	return "light"


func _all_ready(scenes: Array) -> bool:
	for scene in scenes:
		if scene.network_client.state != "ready": return false
	return true


func _all_started(scenes: Array) -> bool:
	for scene in scenes:
		if not scene.match_started or scene.local_slot < 0 or scene.last_snapshot.get("fighters", []).size() != 4: return false
	return true


func _all_terminal(scenes: Array) -> bool:
	for scene in scenes:
		if scene.terminal_result.is_empty(): return false
	return true


func _all_true(values: Array) -> bool:
	for value in values:
		if not bool(value): return false
	return true


func _wait_until(predicate: Callable, timeout_ms: int) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline:
		if predicate.call(): return true
		await process_frame
	return predicate.call()


func _fail(message: String) -> void:
	push_error("network_team_arena_scene_smoke: %s" % message)
	for scene in players:
		if is_instance_valid(scene):
			if scene.network_client != null: scene.network_client.close()
			root.remove_child(scene)
			scene.queue_free()
	if spectator != null and is_instance_valid(spectator):
		if spectator.network_client != null: spectator.network_client.close()
		root.remove_child(spectator)
		spectator.queue_free()
	quit(1)
