extends SceneTree

const LabScene = preload("res://scenes/network_coop_lab.tscn")

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var lab: Control = LabScene.instantiate()
	lab.set_meta("suppress_server_autostart", true)
	root.add_child(lab)
	await process_frame
	assert(lab.grid.get_child_count() == 64, "2D network lab should display its bounded 8x8 board")
	var snapshot := {
		"rules_version": "coop-seed-grove-v1",
		"seed": "0000000000000007",
		"tick": 42,
		"status": "running",
		"players": [
			{"slot": 0, "x": 1, "y": 2, "collected": 1},
			{"slot": 1, "x": 6, "y": 5, "collected": 0},
		],
		"seeds": [{"id": 2, "x": 3, "y": 4}],
		"input_ids": [8, 7],
		"state_hash": "b".repeat(64),
	}
	lab._render_snapshot(snapshot)
	assert(lab.grid.get_child(17).text == "FOX", "snapshot should render animal player one at server coordinates")
	assert(lab.grid.get_child(46).text == "OTTER", "snapshot should render animal player two at server coordinates")
	assert(lab.grid.get_child(35).text == "SEED", "snapshot should render the authoritative collectible position")
	assert(not lab.reconnect_button.visible, "reconnect control should be hidden before an active match disconnects")
	lab._on_network_event({"kind": 14, "payload": {"player_slot": 1, "snapshot": snapshot}})
	assert(lab.had_active_match and lab.status_label.text.contains("Co-op resumed"), "lab should expose the restored active match state")
	lab._on_network_event({"kind": 11, "payload": {"outcome": "success", "tick": 51, "state_hash": "a".repeat(64)}})
	assert(lab.result_label.text.contains("SUCCESS"), "2D lab should display the authoritative result")
	lab.free()
	print("network_coop_lab_smoke: PASS (2D board renders server coordinates and terminal result)")
	quit(0)
