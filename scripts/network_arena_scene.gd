extends Node2D
class_name NetworkArenaScene

const ClientScript = preload("res://scripts/network_client.gd")
const VisualScript = preload("res://scripts/network_arena_visual.gd")
const TICK_MSEC := 1000.0 / 60.0

var network_client: RefCounted
var arena_visual: Node2D
var url_field: LineEdit
var room_field: LineEdit
var status_label: Label
var result_label: Label
var start_button: Button
var connect_button: Button
var create_button: Button
var join_button: Button
var back_button: Button
var local_slot := -1
var is_host := false
var room_member_count := 0
var match_started := false
var last_snapshot: Dictionary = {}
var terminal_result: Dictionary = {}
var previous_snapshot: Dictionary = {}
var _snapshot_received_at_msec := 0
var _reported_disconnect := false


func _ready() -> void:
	arena_visual = VisualScript.new()
	arena_visual.name = "ArenaVisual"
	add_child(arena_visual)
	_build_ui()
	network_client = ClientScript.new()
	network_client.event_received.connect(_on_network_event)
	var provided_url := OS.get_environment("ANIMA_WILDS_ARENA_URL")
	if not provided_url.is_empty():
		url_field.text = provided_url
	if not bool(get_meta("suppress_server_autostart", false)) and provided_url.is_empty():
		_start_local_server()


func _process(_delta: float) -> void:
	if network_client == null:
		return
	network_client.poll()
	if match_started and network_client.state == "disconnected" and not _reported_disconnect and terminal_result.is_empty():
		_reported_disconnect = true
		status_label.text = "Connection error · server connection was lost."
		result_label.text = "Match state is unavailable until the connection is restored."
	_update_interpolated_visual()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or not match_started or not terminal_result.is_empty():
		return
	var actions := {
		KEY_W: "north", KEY_UP: "north",
		KEY_S: "south", KEY_DOWN: "south",
		KEY_A: "west", KEY_LEFT: "west",
		KEY_D: "east", KEY_RIGHT: "east",
		KEY_J: "light", KEY_K: "heavy", KEY_L: "special",
		KEY_SPACE: "guard", KEY_SHIFT: "dash",
	}
	if actions.has(event.keycode):
		submit_action(str(actions[event.keycode]))
		get_viewport().set_input_as_handled()


func connect_to(url: String, client_id: String = "") -> Error:
	var chosen_id := client_id.strip_edges()
	if chosen_id.is_empty():
		chosen_id = "arena-%d" % (Time.get_ticks_usec() % 2_000_000_000)
	var crypto := Crypto.new()
	var nonce := crypto.generate_random_bytes(24).hex_encode()
	var result: Error = network_client.connect_to_loopback(url.strip_edges(), chosen_id, nonce)
	status_label.text = "Connecting to the local arena server…" if result == OK else "Connection error · use a valid loopback ws:// address."
	return result


func create_room() -> Error:
	var result: Error = network_client.create_room()
	status_label.text = "Creating private room…" if result == OK else "Connection error · connect before creating a room."
	return result


func join_room(room_id: String = "") -> Error:
	var requested_room := room_id.strip_edges() if not room_id.strip_edges().is_empty() else room_field.text.strip_edges()
	var result: Error = network_client.join_room(requested_room)
	status_label.text = "Joining room %s…" % requested_room if result == OK else "Connection error · connect and enter a room ID."
	return result


func start_match() -> Error:
	var result: Error = network_client.start_arena()
	status_label.text = "Waiting for the server to start the match…" if result == OK else "Connection error · connect before starting."
	return result


func submit_action(action: String) -> Error:
	if not match_started or not terminal_result.is_empty():
		return ERR_UNAVAILABLE
	var result: Error = network_client.send_arena_input(action)
	if result != OK:
		status_label.text = "Input not sent · wait for the next authoritative snapshot."
	return result


func _build_ui() -> void:
	var hud := CanvasLayer.new()
	hud.name = "ArenaHUD"
	add_child(hud)
	var top := PanelContainer.new()
	top.position = Vector2(10, 8)
	top.size = Vector2(620, 113)
	top.add_theme_stylebox_override("panel", _panel_style("#10241feF", "#9bbd83"))
	hud.add_child(top)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3)
	top.add_child(column)

	var heading := HBoxContainer.new()
	column.add_child(heading)
	var title := Label.new()
	title.text = "WILDS ARENA  ·  ONLINE DUEL"
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", Color("#f1d89c"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	status_label = Label.new()
	status_label.text = "Local server only · waiting for connection"
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.add_theme_color_override("font_color", Color("#bed1b7"))
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	heading.add_child(status_label)

	var server_row := HBoxContainer.new()
	server_row.add_theme_constant_override("separation", 5)
	column.add_child(server_row)
	url_field = LineEdit.new()
	url_field.name = "ServerAddress"
	url_field.placeholder_text = "ws://127.0.0.1:port/ws"
	url_field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	server_row.add_child(url_field)
	connect_button = _make_button("Connect", "#315c46")
	connect_button.pressed.connect(_on_connect_pressed)
	server_row.add_child(connect_button)
	back_button = _make_button("Back", "#4b4540")
	back_button.pressed.connect(_return_to_menu)
	server_row.add_child(back_button)

	var room_row := HBoxContainer.new()
	room_row.add_theme_constant_override("separation", 5)
	column.add_child(room_row)
	create_button = _make_button("Create Room", "#3d6448")
	create_button.pressed.connect(create_room)
	room_row.add_child(create_button)
	room_field = LineEdit.new()
	room_field.name = "RoomId"
	room_field.placeholder_text = "room-000001"
	room_field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	room_row.add_child(room_field)
	join_button = _make_button("Join", "#3d6448")
	join_button.pressed.connect(join_room)
	room_row.add_child(join_button)
	start_button = _make_button("Start Duel", "#7b5e2e")
	start_button.disabled = true
	start_button.pressed.connect(start_match)
	room_row.add_child(start_button)

	var bottom := PanelContainer.new()
	bottom.position = Vector2(10, 293)
	bottom.size = Vector2(620, 57)
	bottom.add_theme_stylebox_override("panel", _panel_style("#10241feF", "#9bbd83"))
	hud.add_child(bottom)
	var bottom_column := VBoxContainer.new()
	bottom_column.add_theme_constant_override("separation", 1)
	bottom.add_child(bottom_column)
	result_label = Label.new()
	result_label.text = "WASD/arrows move · J light · K heavy · L special · Shift dash · Space guard"
	result_label.add_theme_font_size_override("font_size", 10)
	result_label.add_theme_color_override("font_color", Color("#f1d89c"))
	bottom_column.add_child(result_label)
	var hint := Label.new()
	hint.text = "Server-owned combat · no progression or rewards in this network test"
	hint.add_theme_font_size_override("font_size", 9)
	hint.add_theme_color_override("font_color", Color("#bed1b7"))
	bottom_column.add_child(hint)


func _make_button(label: String, color: String) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size = Vector2(78, 28)
	button.add_theme_font_size_override("font_size", 10)
	button.add_theme_color_override("font_color", Color("#f5efdf"))
	var style := StyleBoxFlat.new()
	style.bg_color = Color(color)
	style.set_corner_radius_all(5)
	style.content_margin_left = 7
	style.content_margin_right = 7
	button.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate()
	hover.bg_color = Color(color).lightened(0.13)
	button.add_theme_stylebox_override("hover", hover)
	return button


func _panel_style(fill: String, border: String) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(fill)
	style.border_color = Color(border)
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	style.content_margin_left = 7
	style.content_margin_right = 7
	style.content_margin_top = 5
	style.content_margin_bottom = 4
	return style


func _start_local_server() -> void:
	var result: Dictionary = await get_node("/root/LocalLobbyServer").start_server()
	if bool(result.get("ok", false)):
		url_field.text = str(result.get("url", ""))
		status_label.text = "Bundled local server ready · connect and create/join a room."
	else:
		status_label.text = "Local server unavailable · %s" % str(result.get("error", "unknown error"))


func _on_connect_pressed() -> void:
	connect_to(url_field.text)


func _on_network_event(event: Dictionary) -> void:
	var version := int(event.get("version", 0))
	var kind := int(event.get("kind", 0))
	var payload: Dictionary = event.get("payload", {})
	if version == 1:
		match kind:
			2:
				status_label.text = "Connected · session %s" % str(payload.get("session_id", "")).left(8)
				connect_button.disabled = true
				url_field.editable = false
			5:
				room_field.text = str(payload.get("room_id", ""))
				room_member_count = int(payload.get("member_count", 0))
				is_host = bool(payload.get("host", false))
				status_label.text = "Room %s · %d/2 · %s" % [room_field.text, room_member_count, "host" if is_host else "guest"]
				start_button.disabled = not is_host or room_member_count != 2
			6:
				status_label.text = "Lobby error · %s: %s" % [str(payload.get("code", "error")), str(payload.get("message", ""))]
		return
	if version != 3:
		return
	match kind:
		13:
			local_slot = int(payload.player_slot)
			match_started = true
			get_viewport().gui_release_focus()
			start_button.disabled = true
			last_snapshot = payload.snapshot.duplicate(true)
			previous_snapshot = last_snapshot.duplicate(true)
			_snapshot_received_at_msec = Time.get_ticks_msec()
			status_label.text = "Authoritative duel running · Fighter %d" % (local_slot + 1)
			result_label.text = "Tick %d · hash %s" % [int(last_snapshot.tick), str(last_snapshot.state_hash).left(16)]
			arena_visual.apply_snapshot(last_snapshot, local_slot)
		15:
			var incoming: Dictionary = payload
			if not last_snapshot.is_empty():
				previous_snapshot = last_snapshot.duplicate(true)
			else:
				previous_snapshot = incoming.duplicate(true)
			last_snapshot = incoming.duplicate(true)
			_snapshot_received_at_msec = Time.get_ticks_msec()
			status_label.text = "Server tick %d · input IDs %s" % [int(last_snapshot.tick), str(last_snapshot.input_ids)]
			result_label.text = "HP %d · opponent %d · hash %s" % [int(last_snapshot.fighters[local_slot].hp), int(last_snapshot.fighters[1 - local_slot].hp), str(last_snapshot.state_hash).left(16)]
			arena_visual.apply_snapshot(last_snapshot, local_slot)
		16:
			terminal_result = payload.duplicate(true)
			match_started = false
			var outcome := str(payload.outcome).replace("_", " ").to_upper()
			result_label.text = "%s · tick %d · winner slot %d · %s" % [outcome, int(payload.tick), int(payload.winner_slot), str(payload.state_hash).left(16)]
			status_label.text = "Authoritative result received."
		17:
			status_label.text = "Arena error · %s: %s" % [str(payload.get("code", "error")), str(payload.get("message", ""))]


func _update_interpolated_visual() -> void:
	if last_snapshot.is_empty() or arena_visual == null or local_slot < 0:
		return
	if previous_snapshot.is_empty() or previous_snapshot.get("fighters", []).size() != 2:
		arena_visual.apply_snapshot(last_snapshot, local_slot)
		return
	var age := float(Time.get_ticks_msec() - _snapshot_received_at_msec)
	var alpha := clampf(age / TICK_MSEC, 0.0, 1.0)
	var render_snapshot := last_snapshot.duplicate(true)
	var prior_fighters: Array = previous_snapshot.fighters
	var current_fighters: Array = render_snapshot.fighters
	for index in 2:
		current_fighters[index].x = lerpf(float(prior_fighters[index].x), float(current_fighters[index].x), alpha)
		current_fighters[index].y = lerpf(float(prior_fighters[index].y), float(current_fighters[index].y), alpha)
	arena_visual.apply_snapshot(render_snapshot, local_slot)


func _return_to_menu() -> void:
	if network_client != null:
		network_client.close()
	await get_node("/root/LocalLobbyServer").stop_server()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
