extends SceneTree

const NetworkClientScript = preload("res://scripts/network_client.gd")

var host
var guest
var terminal: Dictionary = {}
var terminal_seen := [false, false]
var last_action_tick := [-1, -1]
var latest_snapshots: Array[Dictionary] = [{}, {}]
var room_created := false
var host_room_ready := false
var guest_joined := false
var arena_started := false
var replay_requested := [false, false]
var error_message := ""

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var url := OS.get_environment("ANIMA_WILDS_LOBBY_URL")
	if url.is_empty():
		_fail("ANIMA_WILDS_LOBBY_URL is required")
		return
	host = NetworkClientScript.new()
	guest = NetworkClientScript.new()
	if host.connect_to_loopback(url, "replay-download-host", "replay-download-host-nonce") != OK or guest.connect_to_loopback(url, "replay-download-guest", "replay-download-guest-nonce") != OK:
		_fail("two replay clients could not connect")
		return
	var deadline := Time.get_ticks_msec() + 45_000
	while Time.get_ticks_msec() < deadline:
		host.poll()
		guest.poll()
		while not host.events.is_empty():
			_handle_event(host, host.pop_event(), 0)
		while not guest.events.is_empty():
			_handle_event(guest, guest.pop_event(), 1)
		if error_message != "":
			_fail(error_message)
			return
		if host.state == "ready" and not room_created:
			room_created = host.create_room() == OK
			if not room_created:
				_fail("host could not create a replay room")
				return
		if host_room_ready and guest.state == "ready" and not guest_joined:
			guest_joined = guest.join_room(host.room_id) == OK
			if not guest_joined:
				_fail("guest could not join the replay room")
				return
		if terminal_seen[0] and terminal_seen[1] and not replay_requested[0]:
			replay_requested[0] = host.request_arena_replay() == OK
			if not replay_requested[0]:
				_fail("host could not request its verified replay")
				return
		if terminal_seen[0] and terminal_seen[1] and not replay_requested[1]:
			replay_requested[1] = guest.request_arena_replay() == OK
			if not replay_requested[1]:
				_fail("guest could not request its verified replay")
				return
		if host.online_replay_ready and guest.online_replay_ready:
			break
		await process_frame
	if error_message != "":
		_fail(error_message)
		return
	if not host.online_replay_ready or not guest.online_replay_ready or terminal.is_empty():
		_fail("two Godot clients did not finish downloading the terminal replay; started=%s room=%s/%s terminal=%s/%s replay=%s/%s snapshots=%s/%s" % [str(arena_started), host.room_id, guest.room_id, str(terminal_seen), str(replay_requested), str(host.online_replay_ready)+":"+str(host.online_replay_frames.size()), str(guest.online_replay_ready)+":"+str(guest.online_replay_frames.size()), str(latest_snapshots[0]), str(latest_snapshots[1])])
		return
	for client in [host, guest]:
		assert(client.online_replay_manifest.verified, "server should mark only verified replay data ready")
		assert(client.online_replay_frames.size() == int(client.online_replay_manifest.frame_count), "all replay frame pages should be received")
		assert(client.online_replay_commands.size() == int(client.online_replay_manifest.command_count), "all replay command pages should be received")
		assert(int(client.online_replay_frames[0].tick) == 0, "download should include the initial snapshot")
		assert(str(client.online_replay_frames.back().state_hash) == str(terminal.state_hash), "download should end at the authoritative result hash")
		assert(str(client.online_replay_manifest.state_hash) == str(terminal.state_hash), "manifest should match the received terminal result")
	assert(host.online_replay_frames == guest.online_replay_frames and host.online_replay_commands == guest.online_replay_commands, "both members should download identical replay streams")
	var export_result: Dictionary = host.save_online_replay()
	assert(bool(export_result.get("ok", false)), "a real online replay download should export as JSON")
	var saved := FileAccess.open(str(export_result.path), FileAccess.READ)
	assert(saved != null and saved.get_as_text().contains("\"manifest\""), "exported replay should contain its verified manifest")
	saved.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(str(export_result.path)))
	host.close()
	guest.close()
	print("network_replay_download_smoke: PASS (two Godot NetworkClient WebSockets, authoritative match, paginated verified replay, matching streams and JSON export)")
	quit(0)

func _handle_event(client, event: Dictionary, slot: int) -> void:
	var version := int(event.get("version", 0))
	var kind := int(event.get("kind", 0))
	var payload: Dictionary = event.get("payload", {})
	if version == 1 and kind == 5 and slot == 0:
		if int(payload.get("member_count", 0)) == 1:
			host_room_ready = true
		elif int(payload.get("member_count", 0)) == 2 and not arena_started:
			arena_started = true
			if host.start_arena() != OK:
				error_message = "host could not start the authoritative arena"
		return
	if version == 3 and (kind == 13 or kind == 15):
		var snapshot: Dictionary = payload.snapshot if kind == 13 else payload
		latest_snapshots[slot] = snapshot.duplicate(true)
		_schedule_next_input(client, snapshot, slot)
		return
	if version == 3 and kind == 16:
		if not terminal.is_empty() and terminal != payload:
			error_message = "arena participants received different terminal results"
			return
		terminal = payload.duplicate(true)
		terminal_seen[slot] = true
		return
	if version == 1 and kind == 6:
		error_message = "lobby rejected a replay smoke operation: %s" % str(payload)

func _schedule_next_input(client, snapshot: Dictionary, slot: int) -> void:
	var tick := int(snapshot.get("tick", -1))
	if tick <= last_action_tick[slot] or client.game_slot not in [0, 1]:
		return
	last_action_tick[slot] = tick
	var fighters: Array = snapshot.fighters
	var own: Dictionary = fighters[client.game_slot]
	var rival: Dictionary = fighters[1 - client.game_slot]
	var dx := int(rival.x) - int(own.x)
	var dy := int(rival.y) - int(own.y)
	var action := "light"
	if abs(dx) > 60_000:
		action = "east" if dx > 0 else "west"
	elif abs(dy) > 42_000:
		action = "south" if dy > 0 else "north"
	if client.send_arena_input(action) != OK:
		error_message = "arena client could not submit the next deterministic input"

func _fail(message: String) -> void:
	if host != null:
		host.close()
	if guest != null:
		guest.close()
	push_error("network_replay_download_smoke: %s" % message)
	quit(1)
