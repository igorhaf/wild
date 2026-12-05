extends Node

const SERVER_ROOT := "res://server/packaged/"
const USER_SERVER_DIR := "user://network_server"
const START_TIMEOUT_SECONDS := 5.0

var process_id := -1
var websocket_url := ""
var startup_error := ""
var ready_file_path := ""
var shutdown_token := ""
var last_shutdown_accepted := false
var last_shutdown_debug := ""
var _starting := false


func start_server() -> Dictionary:
	if process_id > 0 and FileAccess.file_exists(ready_file_path) and not websocket_url.is_empty():
		return {"ok": true, "url": websocket_url}
	if _starting:
		return {"ok": false, "error": "server startup is already in progress"}
	_starting = true
	startup_error = ""
	var binary_resource := _platform_binary_resource()
	if binary_resource.is_empty():
		return _fail("no bundled local-server binary for this operating system or architecture")
	var binary := FileAccess.get_file_as_bytes(binary_resource)
	if binary.is_empty():
		return _fail("bundled local-server binary is missing or empty")
	var directory := ProjectSettings.globalize_path(USER_SERVER_DIR)
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		return _fail("cannot create the local server runtime directory")
	var executable_name := "anima-wilds-lobby.exe" if OS.get_name() == "Windows" else "anima-wilds-lobby"
	var binary_path := directory.path_join(executable_name)
	var ready_path := directory.path_join("ready.json")
	var log_path := directory.path_join("server.log")
	ready_file_path = ready_path
	shutdown_token = Crypto.new().generate_random_bytes(32).hex_encode()
	DirAccess.remove_absolute(ready_path)
	var file := FileAccess.open(binary_path, FileAccess.WRITE)
	if file == null:
		return _fail("cannot write the bundled local server")
	file.store_buffer(binary)
	file.close()
	if OS.get_name() != "Windows":
		var permissions := FileAccess.UNIX_READ_OWNER | FileAccess.UNIX_WRITE_OWNER | FileAccess.UNIX_EXECUTE_OWNER
		if FileAccess.set_unix_permissions(binary_path, permissions) != OK:
			return _fail("cannot mark the local server executable")
	process_id = OS.create_process(binary_path, [
		"-addr=127.0.0.1:0",
		"-ready-file=" + ready_path,
		"-log-file=" + log_path,
		"-shutdown-token=" + shutdown_token,
	])
	if process_id <= 0:
		return _fail("operating system refused to start the local server")
	var deadline := Time.get_ticks_msec() + int(START_TIMEOUT_SECONDS * 1000.0)
	while Time.get_ticks_msec() < deadline:
		if FileAccess.file_exists(ready_path):
			var ready: Variant = JSON.parse_string(FileAccess.get_file_as_string(ready_path))
			if ready is Dictionary:
				var candidate := str(ready.get("ws_url", ""))
				if _is_loopback_url(candidate) and await _health_check(candidate):
					websocket_url = candidate
					_starting = false
					return {"ok": true, "url": websocket_url}
		if not OS.is_process_running(process_id):
			return _fail("local server exited during startup; see user://network_server/server.log")
		await get_tree().create_timer(0.05).timeout
	return _fail("local server did not become healthy within five seconds")


func stop_server() -> void:
	var old_process_id := process_id
	if old_process_id > 0 and FileAccess.file_exists(ready_file_path):
		var accepted := await _request_shutdown()
		last_shutdown_accepted = accepted
		var deadline := Time.get_ticks_msec() + 2000
		while accepted and FileAccess.file_exists(ready_file_path) and Time.get_ticks_msec() < deadline:
			await get_tree().create_timer(0.025).timeout
		if FileAccess.file_exists(ready_file_path):
			OS.kill(old_process_id)
	websocket_url = ""
	process_id = -1
	_starting = false
	shutdown_token = ""


func _exit_tree() -> void:
	if process_id > 0 and FileAccess.file_exists(ready_file_path):
		OS.kill(process_id)


func _platform_binary_resource() -> String:
	if OS.get_name() == "Linux" and OS.has_feature("x86_64"):
		return SERVER_ROOT + "linux-amd64/anima-wilds-lobby.bin"
	if OS.get_name() == "Windows" and OS.has_feature("x86_64"):
		return SERVER_ROOT + "windows-amd64/anima-wilds-lobby.exe"
	return ""


func _is_loopback_url(value: String) -> bool:
	return value.begins_with("ws://127.0.0.1:") or value.begins_with("ws://localhost:") or value.begins_with("ws://[::1]:")


func _health_check(websocket_address: String) -> bool:
	var parts := websocket_address.trim_prefix("ws://").split("/", false, 1)
	if parts.is_empty() or not parts[0].contains(":"):
		return false
	var host_port := parts[0].split(":", false, 1)
	if host_port.size() != 2:
		return false
	var client := HTTPClient.new()
	if client.connect_to_host(host_port[0], int(host_port[1])) != OK:
		return false
	var deadline := Time.get_ticks_msec() + 1000
	while Time.get_ticks_msec() < deadline:
		client.poll()
		if client.get_status() == HTTPClient.STATUS_CONNECTED:
			if client.request(HTTPClient.METHOD_GET, "/healthz", ["Host: " + host_port[0]]) != OK:
				return false
			break
		await get_tree().create_timer(0.01).timeout
	while Time.get_ticks_msec() < deadline:
		client.poll()
		if client.has_response():
			return client.get_response_code() == 200
		await get_tree().create_timer(0.01).timeout
	return false


func _request_shutdown() -> bool:
	last_shutdown_debug = ""
	var parts := websocket_url.trim_prefix("ws://").split("/", false, 1)
	if parts.is_empty():
		last_shutdown_debug = "missing websocket authority"
		return false
	var host_port := parts[0].split(":", false, 1)
	if host_port.size() != 2:
		last_shutdown_debug = "invalid websocket authority"
		return false
	var client := HTTPClient.new()
	var connect_error := client.connect_to_host(host_port[0], int(host_port[1]))
	if connect_error != OK:
		last_shutdown_debug = "connect error %d" % connect_error
		return false
	var deadline := Time.get_ticks_msec() + 1000
	while Time.get_ticks_msec() < deadline:
		client.poll()
		if client.get_status() == HTTPClient.STATUS_CONNECTED:
			var headers := ["Host: " + host_port[0], "Authorization: Bearer " + shutdown_token]
			var request_error := client.request(HTTPClient.METHOD_POST, "/shutdown", headers)
			if request_error != OK:
				last_shutdown_debug = "request error %d" % request_error
				return false
			break
		await get_tree().create_timer(0.01).timeout
	while Time.get_ticks_msec() < deadline:
		client.poll()
		if client.has_response():
			last_shutdown_debug = "HTTP %d" % client.get_response_code()
			return client.get_response_code() == 202
		await get_tree().create_timer(0.01).timeout
	last_shutdown_debug = "response timeout; status %d" % client.get_status()
	return false


func _fail(message: String) -> Dictionary:
	startup_error = message
	_starting = false
	if process_id > 0 and OS.is_process_running(process_id):
		OS.kill(process_id)
	process_id = -1
	websocket_url = ""
	return {"ok": false, "error": message}
