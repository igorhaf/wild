extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var manager: Node = root.get_node("LocalLobbyServer")
	var started: Dictionary = await manager.start_server()
	assert(bool(started.get("ok", false)), "bundled Go server should start and pass /healthz readiness: %s" % str(started))
	assert(str(started.url).begins_with("ws://127.0.0.1:"), "managed server must bind to loopback with an ephemeral port")
	var pid := int(manager.process_id)
	assert(pid > 0 and FileAccess.file_exists(manager.ready_file_path), "managed process should publish readiness while alive")
	manager.stop_server()
	var deadline := Time.get_ticks_msec() + 2000
	var ready_still_present := FileAccess.file_exists(manager.ready_file_path)
	while ready_still_present and Time.get_ticks_msec() < deadline:
		await create_timer(0.025).timeout
		ready_still_present = FileAccess.file_exists(manager.ready_file_path)
	assert(manager.last_shutdown_accepted and not ready_still_present, "managed server should stop through its token-protected graceful shutdown route: %s" % manager.last_shutdown_debug)
	assert(manager.websocket_url.is_empty(), "stopped server should clear its published address")
	print("local_lobby_server_smoke: PASS (bundled Linux binary, loopback health readiness, managed process start/stop)")
	quit(0)
