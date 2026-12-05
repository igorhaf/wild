extends Node

const SAVE_PATH := "user://anima_wilds_world.json"
const SCHEMA_VERSION := 1
const START_AREA := "mosslight_grove"
const DEFAULT_START_POSITION := Vector2(-150.0, 0.0)

var world_path := SAVE_PATH
var active := false
var generation := 0
var world_seed := 0
var area_id := START_AREA
var player_position := DEFAULT_START_POSITION


func _ready() -> void:
	continue_saved_world()


func has_saved_world() -> bool:
	return _read_saved_world().get("ok", false)


func continue_saved_world() -> bool:
	var loaded := _read_saved_world()
	if not bool(loaded.get("ok", false)):
		active = false
		return false
	var data: Dictionary = loaded.data
	generation = int(data.generation)
	world_seed = int(data.world_seed)
	area_id = str(data.area_id)
	var position_data: Array = data.player_position
	player_position = Vector2(float(position_data[0]), float(position_data[1]))
	active = true
	return true


func start_new_world(seed_override: int = 0) -> Dictionary:
	var old_world := _read_saved_world()
	var previous_seed := int(old_world.data.get("world_seed", 0)) if bool(old_world.get("ok", false)) else 0
	generation = int(old_world.data.get("generation", 0)) + 1 if bool(old_world.get("ok", false)) else 1
	world_seed = seed_override if seed_override > 0 else _new_seed()
	if seed_override <= 0 and previous_seed > 0 and world_seed == previous_seed:
		world_seed = (world_seed % 2147483646) + 1
	area_id = START_AREA
	player_position = DEFAULT_START_POSITION
	active = true
	var saved := _write_saved_world()
	if not saved:
		active = false
		return {"ok": false, "error": "world_save_failed"}
	return {"ok": true, "generation": generation, "world_seed": world_seed}


func save_exploration_checkpoint(position: Vector2) -> bool:
	if not active or not _is_finite_position(position):
		return false
	area_id = START_AREA
	player_position = position
	return _write_saved_world()


func start_position() -> Vector2:
	return player_position if active and area_id == START_AREA else DEFAULT_START_POSITION


func _new_seed() -> int:
	var random := RandomNumberGenerator.new()
	random.seed = int(Time.get_ticks_usec()) ^ int(Time.get_unix_time_from_system())
	return random.randi_range(1, 2147483646)


func _read_saved_world() -> Dictionary:
	if not FileAccess.file_exists(world_path):
		return {"ok": false, "error": "world_save_missing"}
	var file := FileAccess.open(world_path, FileAccess.READ)
	if file == null:
		return {"ok": false, "error": "world_save_unreadable"}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		return {"ok": false, "error": "world_save_invalid_json"}
	if int(parsed.get("schema_version", 0)) != SCHEMA_VERSION:
		return {"ok": false, "error": "world_save_schema_unsupported"}
	var position: Variant = parsed.get("player_position", [])
	if not position is Array or position.size() != 2:
		return {"ok": false, "error": "world_save_position_invalid"}
	var checked_position := Vector2(float(position[0]), float(position[1]))
	if int(parsed.get("generation", 0)) <= 0 or int(parsed.get("world_seed", 0)) <= 0:
		return {"ok": false, "error": "world_save_identity_invalid"}
	if str(parsed.get("area_id", "")) != START_AREA or not _is_finite_position(checked_position):
		return {"ok": false, "error": "world_save_location_invalid"}
	return {"ok": true, "data": parsed}


func _write_saved_world() -> bool:
	var payload := {
		"schema_version": SCHEMA_VERSION,
		"generation": generation,
		"world_seed": world_seed,
		"area_id": area_id,
		"player_position": [player_position.x, player_position.y]
	}
	var temporary_path := "%s.tmp" % world_path
	var temporary := FileAccess.open(temporary_path, FileAccess.WRITE)
	if temporary == null:
		return false
	temporary.store_string(JSON.stringify(payload, "\t") + "\n")
	temporary.close()
	var absolute_temporary := ProjectSettings.globalize_path(temporary_path)
	var absolute_final := ProjectSettings.globalize_path(world_path)
	var error := DirAccess.rename_absolute(absolute_temporary, absolute_final)
	if error != OK:
		DirAccess.remove_absolute(absolute_temporary)
		return false
	return true


func _is_finite_position(position: Vector2) -> bool:
	return is_finite(position.x) and is_finite(position.y) and absf(position.x) <= 100000.0 and absf(position.y) <= 100000.0
