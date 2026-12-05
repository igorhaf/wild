extends RefCounted
class_name CommunityServerDirectory

const NetworkClientScript = preload("res://scripts/network_client.gd")
const DEFAULT_PATH := "user://community_servers.cfg"
const SECTION := "community_servers"
const MAX_SERVERS := 24

var storage_path := DEFAULT_PATH
var _servers: Array[Dictionary] = []


func _init(path: String = DEFAULT_PATH) -> void:
	storage_path = path
	_load()


func entries() -> Array[Dictionary]:
	return _servers.duplicate(true)


func add_server(url: String) -> Dictionary:
	var normalized := url.strip_edges()
	if not NetworkClientScript.supports_server_url(normalized):
		return {"ok":false, "error":"Use ws:// for a loopback address or wss:// for a remote community server."}
	for entry in _servers:
		if str(entry.get("url", "")) == normalized:
			return {"ok":false, "error":"That server address is already saved."}
	if _servers.size() >= MAX_SERVERS:
		return {"ok":false, "error":"The local server list is full."}
	_servers.append({"url":normalized})
	if not _save():
		_servers.pop_back()
		return {"ok":false, "error":"Could not save the local server list."}
	return {"ok":true, "entry":{"url":normalized}}


func remove_server(index: int) -> bool:
	if index < 0 or index >= _servers.size():
		return false
	var removed: Dictionary = _servers.pop_at(index)
	if _save():
		return true
	_servers.insert(index, removed)
	return false


func remove_url(url: String) -> bool:
	for index in _servers.size():
		if str(_servers[index].get("url", "")) == url:
			return remove_server(index)
	return false


func _load() -> void:
	_servers.clear()
	if not FileAccess.file_exists(storage_path):
		return
	var config := ConfigFile.new()
	if config.load(storage_path) != OK:
		push_warning("CommunityServerDirectory: saved list could not be read")
		return
	var saved: Variant = config.get_value(SECTION, "entries", [])
	if not saved is Array:
		push_warning("CommunityServerDirectory: saved list has an invalid schema")
		return
	for item in saved:
		if _servers.size() >= MAX_SERVERS or not item is Dictionary:
			continue
		var url := str(item.get("url", "")).strip_edges()
		if not NetworkClientScript.supports_server_url(url):
			continue
		if _contains_url(url):
			continue
		_servers.append({"url":url})


func _save() -> bool:
	var config := ConfigFile.new()
	config.set_value(SECTION, "entries", _servers)
	return config.save(storage_path) == OK


func _contains_url(url: String) -> bool:
	for entry in _servers:
		if str(entry.get("url", "")) == url:
			return true
	return false
