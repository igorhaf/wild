extends SceneTree

const Client = preload("res://scripts/network_client.gd")

var players: Array = []
var connected := [false, false, false, false]
var joined := [false, false, false, false]
var started := [false, false, false, false]
var assigned_slots := [-1, -1, -1, -1]
var results: Array[Dictionary] = [{}, {}, {}, {}]
var input_ticks := [-1, -1, -1, -1]
var host_room_ready := false
var team_start_requested := false
var spectator: RefCounted
var spectator_connecting := false
var spectator_joined := false
var spectator_saw_live_snapshot := false
var spectator_result: Dictionary = {}
var room_id := ""
var failure := ""


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var url := OS.get_environment("ANIMA_WILDS_LOBBY_URL")
	if url.is_empty():
		_fail("ANIMA_WILDS_LOBBY_URL is required")
		return
	for slot in 4:
		var client: RefCounted = Client.new()
		players.append(client)
		var client_id := "team-player-%d" % slot
		var nonce := "team-player-nonce-%02d-long" % slot
		if client.connect_to_loopback(url, client_id, nonce) != OK:
			_fail("player %d could not begin connecting" % slot)
			return
	var deadline := Time.get_ticks_msec() + 80_000
	while Time.get_ticks_msec() < deadline:
		for slot in 4:
			var client: RefCounted = players[slot]
			client.poll()
			while not client.events.is_empty():
				_handle_player_event(slot, client, client.pop_event())
		if spectator != null:
			spectator.poll()
			while not spectator.events.is_empty():
				_handle_spectator_event(spectator.pop_event())
		if not failure.is_empty():
			_fail(failure)
			return
		if host_room_ready:
			for slot in range(1, 4):
				var client: RefCounted = players[slot]
				if client.state == "ready" and not connected[slot]:
					if client.join_room(room_id) != OK:
						_fail("player %d could not join the 2v2 room" % slot)
						return
					connected[slot] = true
		if _all_flags(joined) and not team_start_requested:
			var host: RefCounted = players[0]
			if host.start_team_arena() != OK:
				_fail("host could not request the four-player team arena")
				return
			team_start_requested = true
		if _all_flags(started) and spectator == null and not spectator_connecting:
			spectator = Client.new()
			spectator_connecting = true
			if spectator.connect_to_loopback(url, "team-spectator", "team-spectator-nonce-long") != OK:
				_fail("team spectator could not begin connecting")
				return
		if results.all(func(result: Dictionary) -> bool: return not result.is_empty()) and not spectator_result.is_empty():
			break
		await process_frame
	if not results.all(func(result: Dictionary) -> bool: return not result.is_empty()):
		_fail("four participants did not receive terminal team result; started=%s joined=%s results=%s room=%s" % [str(started), str(joined), str(results), room_id])
		return
	if not spectator_joined or not spectator_saw_live_snapshot or spectator_result.is_empty():
		_fail("team spectator did not receive acknowledgement, live snapshots and terminal result")
		return
	var expected_hash := str(results[0].get("state_hash", ""))
	assert(expected_hash.length() == 64, "team result must include a terminal state hash")
	assert(str(results[0].get("rules_version", "")) == "arena-team-authority-v1", "terminal result must identify team ruleset")
	for slot in 4:
		assert(results[slot] == results[0], "all four clients must receive identical team results")
		assert(started[slot] and players[slot].team_slot == assigned_slots[slot] and players[slot].team_id == assigned_slots[slot] / 2, "server assigned slot and client ownership must remain stable")
	for fighter_slot in 4:
		assert(assigned_slots.count(fighter_slot) == 1, "server must assign each fighter slot exactly once")
	assert(spectator_result == results[0], "spectator must receive the same terminal result")
	assert(input_ticks.all(func(tick: int) -> bool: return tick > 0), "every participant must send authoritative inputs")
	for client in players:
		client.close()
	spectator.close()
	print("network_team_arena_smoke: PASS (four Godot clients, 2v2 authoritative match, per-slot inputs, spectator stream, terminal hash %s)" % expected_hash)
	quit(0)


func _handle_player_event(slot: int, client: RefCounted, event: Dictionary) -> void:
	var version := int(event.get("version", 0))
	var kind := int(event.get("kind", 0))
	var payload: Dictionary = event.get("payload", {})
	if version == 1 and kind == 2:
		if slot == 0 and not connected[0]:
			if client.create_room() != OK:
				failure = "host could not create a private team room"
			else:
				connected[0] = true
			return
	if version == 1 and kind == 5:
		if slot == 0:
			room_id = str(payload.get("room_id", ""))
			if int(payload.get("member_count", 0)) == 1:
				host_room_ready = not room_id.is_empty()
			elif int(payload.get("member_count", 0)) == 4:
				joined[0] = true
		else:
			joined[slot] = true
		return
	if version == 4 and kind == 21:
		started[slot] = true
		assigned_slots[slot] = int(payload.get("player_slot", -1))
		if int(payload.get("player_slot", -1)) != client.team_slot or int(payload.get("team", -1)) != client.team_id or client.team_id != client.team_slot / 2:
			failure = "server assigned a wrong team slot to client %d: %s" % [slot, str(payload)]
		return
	if version == 4 and kind == 23:
		var snapshot: Dictionary = payload
		if not started[slot] or snapshot.get("fighters", []).size() != 4:
			failure = "client %d received a malformed team snapshot" % slot
			return
		var tick := int(snapshot.get("tick", -1))
		if tick > input_ticks[slot]:
			var action := _next_action(snapshot, client.team_slot)
			if not action.is_empty() and client.send_team_arena_input(action) == OK:
				input_ticks[slot] = tick
		return
	if version == 4 and kind == 24:
		results[slot] = payload.duplicate(true)
		return
	if kind == 6 or (version == 4 and kind == 26):
		failure = "player %d received server error: %s" % [slot, str(payload)]


func _handle_spectator_event(event: Dictionary) -> void:
	var version := int(event.get("version", 0))
	var kind := int(event.get("kind", 0))
	var payload: Dictionary = event.get("payload", {})
	if version == 1 and kind == 2:
		if spectator.spectate_room(room_id) != OK:
			failure = "spectator could not join the active team arena"
		return
	if version == 1 and kind == 14:
		spectator_joined = str(payload.get("role", "")) == "spectator"
		return
	if version == 4 and kind == 23:
		spectator_saw_live_snapshot = int(payload.get("tick", -1)) > 0 or spectator_saw_live_snapshot
		return
	if version == 4 and kind == 24:
		spectator_result = payload.duplicate(true)
		return
	if kind == 6 or (version == 4 and kind == 26):
		failure = "spectator received server error: %s" % str(payload)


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


func _fail(message: String) -> void:
	push_error("network_team_arena_smoke: %s" % message)
	for client in players:
		client.close()
	if spectator != null:
		spectator.close()
	quit(1)


func _all_flags(values: Array) -> bool:
	for value in values:
		if not bool(value):
			return false
	return true
