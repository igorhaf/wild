extends SceneTree

const ArenaScene = preload("res://scenes/network_arena.tscn")
const ReplayClientProbe = preload("res://tests/network_replay_client_probe.gd")

var arena: Node2D

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	arena = ArenaScene.instantiate()
	arena.set_meta("suppress_server_autostart", true)
	root.add_child(arena)
	await process_frame
	var first := _snapshot(0, "running", 180000, 460000)
	var middle := _snapshot(6, "running", 181500, 458500)
	var last := _snapshot(12, "timeout", 183000, 457000)
	var client = arena.network_client
	var manifest := {
		"replay_version": 1,
		"room_id": "room-000001",
		"rules_version": "arena-duel-authority-v1",
		"seed": "00000000000000a5",
		"final_tick": 12,
		"outcome": "timeout",
		"winner_slot": -1,
		"state_hash": str(last.state_hash),
		"frame_rate": 10,
		"frame_count": 3,
		"command_count": 1,
		"verified": true,
	}
	var probe = ReplayClientProbe.new()
	probe.room_id = "room-000001"
	probe._hello_acked = true
	assert(probe.request_arena_replay() == OK, "connected replay client should request the first frame page")
	assert(probe._consume_online_replay_page(16, manifest), "replay downloader should accept a verified manifest")
	assert(probe._consume_online_replay_page(17, {"room_id":"room-000001", "start":0, "total":3, "frames":[first, middle]}), "first replay frame page should append in order")
	assert(probe.replay_requests.size() == 2 and int(probe.replay_requests[1].payload.start) == 2 and str(probe.replay_requests[1].payload.stream) == "frames", "downloader should request the next contiguous frame page")
	assert(probe._consume_online_replay_page(17, {"room_id":"room-000001", "start":2, "total":3, "frames":[last]}), "terminal replay frame page should complete the frame stream")
	assert(probe.replay_requests.size() == 3 and str(probe.replay_requests[2].payload.stream) == "commands" and int(probe.replay_requests[2].payload.start) == 0, "downloader should request the command stream after frames")
	assert(probe._consume_online_replay_page(18, {"room_id":"room-000001", "start":0, "total":1, "commands":[{"tick":1,"slot":0,"input_id":1,"action":"east"}]}), "command page should complete the downloaded replay")
	assert(probe.online_replay_ready and probe.online_replay_frames.size() == 3 and probe.online_replay_commands.size() == 1, "downloader should expose the complete ordered replay")
	client.online_replay_manifest = probe.online_replay_manifest.duplicate(true)
	client.online_replay_frames = probe.online_replay_frames.duplicate(true)
	client.online_replay_commands = probe.online_replay_commands.duplicate(true)
	client.online_replay_ready = true
	arena._on_online_replay_ready()
	assert(arena.replay_button.text == "Play Replay" and arena.replay_export_button.disabled == false, "downloaded replay should expose playback and export controls")
	assert(arena.local_slot == -1 and arena.arena_visual.find_children("*", "Sprite2D", true, false).size() >= 2, "replay should render both animal fighters without a player slot")
	arena._on_replay_speed_selected(2)
	assert(arena.replay_speed == 2.0, "replay speed should support 2x playback")
	arena._on_replay_pressed()
	arena._advance_online_replay(0.06)
	assert(arena.replay_playing and int(arena.last_snapshot.tick) == 6, "replay playback should advance using recorded snapshots")
	arena.replay_seek_slider.value = 0
	assert(not arena.replay_playing and int(arena.last_snapshot.tick) == 0, "timeline seek should pause and restore the selected replay state")
	var saved: Dictionary = client.save_online_replay()
	assert(bool(saved.get("ok", false)), "a verified downloaded replay should export as JSON")
	var saved_file := FileAccess.open(str(saved.path), FileAccess.READ)
	assert(saved_file != null and saved_file.get_as_text().contains("\"commands\""), "export should include its command log as well as snapshots")
	saved_file.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(str(saved.path)))
	arena.network_client.close()
	arena.free()
	print("network_replay_playback_smoke: PASS (ordered replay page downloads, animal playback, 2x speed, seek, verified JSON export)")
	quit(0)

func _snapshot(tick: int, status: String, first_x: int, second_x: int) -> Dictionary:
	var first := _fighter(0, "ember_fox", first_x, 1)
	var second := _fighter(1, "moss_badger", second_x, -1)
	return {
		"rules_version": "arena-duel-authority-v1",
		"seed": "00000000000000a5",
		"tick": tick,
		"status": status,
		"fighters": [first, second],
		"input_ids": [1 if tick > 0 else 0, 0],
		"state_hash": ("a" if tick == 0 else "b").repeat(64),
	}

func _fighter(slot: int, creature_id: String, x: int, facing: int) -> Dictionary:
	return {
		"slot": slot,
		"creature_id": creature_id,
		"x": x,
		"y": 270000,
		"hp": 100,
		"energy": 100000,
		"facing": facing,
		"input_id": 0,
		"guarding": false,
		"dash_ticks": 0,
		"dash_cooldown_ticks": 0,
		"invulnerability_ticks": 0,
		"attack_cooldown_ticks": 0,
		"special_cooldown_ticks": 0,
		"energy_remainder": 0,
	}
