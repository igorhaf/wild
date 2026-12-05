extends SceneTree

const DirectoryScript = preload("res://scripts/community_server_directory.gd")


func _initialize() -> void:
	_run()


func _run() -> void:
	var path := "user://community_servers_smoke.cfg"
	var absolute_path := ProjectSettings.globalize_path(path)
	DirAccess.remove_absolute(absolute_path)
	var directory = DirectoryScript.new(path)
	assert(not directory.add_server("ws://community.example/ws").ok, "remote plaintext WebSocket should be rejected")
	assert(not directory.add_server("wss://user@community.example/ws").ok, "URL credentials should be rejected")
	var local_result: Dictionary = directory.add_server("ws://127.0.0.1:9001/ws")
	assert(local_result.ok, "loopback server address should be saveable")
	var remote_result: Dictionary = directory.add_server("wss://wilds.example/ws")
	assert(remote_result.ok, "secure remote server address should be saveable")
	assert(not directory.add_server("wss://wilds.example/ws").ok, "duplicate server address should be rejected")
	var reloaded = DirectoryScript.new(path)
	assert(reloaded.entries().size() == 2, "saved server addresses should persist across store instances")
	assert(reloaded.entries()[1].url == "wss://wilds.example/ws", "saved server address should be preserved")
	assert(reloaded.remove_url("ws://127.0.0.1:9001/ws"), "saved server can be removed by address")
	assert(DirectoryScript.new(path).entries().size() == 1, "server removal should persist")
	DirAccess.remove_absolute(absolute_path)
	print("community_server_directory_smoke: PASS (loopback and wss save; unsafe, duplicate and malformed addresses rejected; persistence/removal verified)")
	quit(0)
