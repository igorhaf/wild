extends Control
class_name NetworkCoopLab

const Client = preload("res://scripts/network_client.gd")
const GRID_SIZE := 8

var network_client: RefCounted
var url_field: LineEdit
var room_field: LineEdit
var status_label: Label
var result_label: Label
var grid: GridContainer
var back_button: Button
var reconnect_button: Button
var reconnect_pending: bool = false
var had_active_match: bool = false


func _ready() -> void:
	_build_ui()
	network_client = Client.new()
	network_client.event_received.connect(_on_network_event)
	if not bool(get_meta("suppress_server_autostart", false)):
		_start_local_server()


func _process(_delta: float) -> void:
	if network_client != null:
		network_client.poll()
		if had_active_match and network_client.state == "disconnected" and reconnect_button != null:
			reconnect_button.visible = true
			status_label.text = "Connection lost · reconnect within 30 seconds to continue this co-op match."


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or network_client == null:
		return
	var actions := {
		KEY_W: "north", KEY_UP: "north",
		KEY_S: "south", KEY_DOWN: "south",
		KEY_A: "west", KEY_LEFT: "west",
		KEY_D: "east", KEY_RIGHT: "east",
		KEY_SPACE: "wait",
	}
	if actions.has(event.keycode):
		var send_error: int = network_client.send_game_input(actions[event.keycode])
		if send_error == OK:
			status_label.text = "Input sent; waiting for authoritative snapshot…"
		get_viewport().set_input_as_handled()


func _build_ui() -> void:
	var background := ColorRect.new()
	background.color = Color("#0b211d")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	margin.add_child(column)

	var title := Label.new()
	title.text = "LOCAL CO-OP NETWORK LAB"
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color("#f4d99d"))
	column.add_child(title)
	var notice := Label.new()
	notice.text = "Loopback only · no saves or rewards · this lab starts the bundled local server"
	notice.add_theme_color_override("font_color", Color("#a9c7b5"))
	column.add_child(notice)

	var connect_row := HBoxContainer.new()
	connect_row.add_theme_constant_override("separation", 8)
	column.add_child(connect_row)
	url_field = LineEdit.new()
	url_field.placeholder_text = "Local server address (or paste another local player's address)"
	url_field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	connect_row.add_child(url_field)
	var connect_button := _button("Connect", "#315947")
	connect_button.pressed.connect(_connect_to_server)
	connect_row.add_child(connect_button)

	var room_row := HBoxContainer.new()
	room_row.add_theme_constant_override("separation", 8)
	column.add_child(room_row)
	var create_button := _button("Create Room", "#3b5b48")
	create_button.pressed.connect(_create_room)
	room_row.add_child(create_button)
	room_field = LineEdit.new()
	room_field.placeholder_text = "room-000001"
	room_field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	room_row.add_child(room_field)
	var join_button := _button("Join Room", "#3b5b48")
	join_button.pressed.connect(_join_room)
	room_row.add_child(join_button)
	reconnect_button = _button("Reconnect", "#775f31")
	reconnect_button.visible = false
	reconnect_button.pressed.connect(_reconnect_to_match)
	room_row.add_child(reconnect_button)
	var start_button := _button("Start Co-op", "#775f31")
	start_button.pressed.connect(_start_game)
	room_row.add_child(start_button)
	back_button = _button("Back to Menu", "#4b4540")
	back_button.pressed.connect(_return_to_menu)
	room_row.add_child(back_button)

	status_label = Label.new()
	status_label.text = "Starting the bundled loopback server…"
	status_label.add_theme_color_override("font_color", Color("#d6e5db"))
	column.add_child(status_label)
	result_label = Label.new()
	result_label.text = "The server owns movement, seed collection, timeout and result."
	result_label.add_theme_color_override("font_color", Color("#f4d99d"))
	column.add_child(result_label)

	grid = GridContainer.new()
	grid.columns = GRID_SIZE
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 3)
	grid.add_theme_constant_override("v_separation", 3)
	column.add_child(grid)
	_render_snapshot({})

	var controls := Label.new()
	controls.text = "Move with WASD or arrow keys · Space waits · each input resolves on the next 60 Hz server tick"
	controls.add_theme_color_override("font_color", Color("#a9c7b5"))
	column.add_child(controls)


func _start_local_server() -> void:
	var result: Dictionary = await get_node("/root/LocalLobbyServer").start_server()
	if bool(result.get("ok", false)):
		url_field.text = str(result.get("url", ""))
		status_label.text = "Local server ready · Connect to create or join a room."
	else:
		status_label.text = "Local server unavailable · %s" % str(result.get("error", "unknown error"))


func _button(text: String, color: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(112, 40)
	button.add_theme_color_override("font_color", Color("#f5efdf"))
	var style := StyleBoxFlat.new()
	style.bg_color = Color(color)
	style.set_corner_radius_all(6)
	style.content_margin_left = 10
	style.content_margin_right = 10
	button.add_theme_stylebox_override("normal", style)
	return button


func _connect_to_server() -> void:
	var connect_error: int = network_client.connect_to_loopback(url_field.text.strip_edges(), "lab-%d" % Time.get_ticks_msec(), "local-lab-nonce-%d" % Time.get_ticks_msec())
	status_label.text = "Connecting…" if connect_error == OK else "Connection refused: use a valid loopback ws:// URL."
	if connect_error != OK and had_active_match:
		reconnect_button.visible = true


func _reconnect_to_match() -> void:
	reconnect_pending = true
	reconnect_button.visible = false
	_connect_to_server()


func _return_to_menu() -> void:
	if network_client != null:
		network_client.close()
	await get_node("/root/LocalLobbyServer").stop_server()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _exit_tree() -> void:
	if network_client != null:
		network_client.close()
	get_node("/root/LocalLobbyServer").stop_server()


func _create_room() -> void:
	var create_error: int = network_client.create_room()
	status_label.text = "Creating room…" if create_error == OK else "Connect first, then create a room."


func _join_room() -> void:
	var join_error: int = network_client.join_room(room_field.text.strip_edges())
	status_label.text = "Joining room…" if join_error == OK else "Connect first and enter a room ID."


func _start_game() -> void:
	var start_error: int = network_client.start_game()
	status_label.text = "Waiting for authoritative Start…" if start_error == OK else "Only the host can start a full two-player room."


func _on_network_event(event: Dictionary) -> void:
	var kind := int(event.get("kind", 0))
	var payload: Dictionary = event.get("payload", {})
	match kind:
		2:
			status_label.text = "Connected as %s · session %s" % [str(payload.client_id), str(payload.session_id).left(8)]
			if reconnect_pending:
				var resume_error: int = network_client.resume_active_game()
				if resume_error != OK:
					reconnect_pending = false
					status_label.text = "Connected · active match resume could not be requested."
		5:
			room_field.text = str(payload.room_id)
			status_label.text = "Room %s · %d member(s)%s" % [str(payload.room_id), int(payload.member_count), " · host" if bool(payload.host) else ""]
		8:
			had_active_match = true
			status_label.text = "Authoritative match running · you are animal %d" % (int(payload.player_slot) + 1)
			result_label.text = "Seed %s · rules %s" % [str(payload.snapshot.seed), str(payload.rules_version)]
			_render_snapshot(payload.snapshot)
		14:
			reconnect_pending = false
			had_active_match = true
			status_label.text = "Co-op resumed · tick %d · animal %d" % [int(payload.snapshot.tick), int(payload.player_slot) + 1]
			result_label.text = "Same authoritative match · reconnect token rotated"
			_render_snapshot(payload.snapshot)
		10:
			status_label.text = "Server tick %d · confirmed inputs %s" % [int(payload.tick), str(payload.input_ids)]
			_render_snapshot(payload)
		11:
			result_label.text = "%s · tick %d · state %s" % [str(payload.outcome).to_upper(), int(payload.tick), str(payload.state_hash).left(16)]
		6:
			if reconnect_pending:
				reconnect_pending = false
				reconnect_button.visible = true
			status_label.text = "Network error · %s: %s" % [str(payload.get("code", "error")), str(payload.get("message", ""))]


func _render_snapshot(snapshot: Dictionary) -> void:
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	var cells: Array[Label] = []
	for index in range(GRID_SIZE * GRID_SIZE):
		var cell := Label.new()
		cell.custom_minimum_size = Vector2(52, 43)
		cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cell.add_theme_font_size_override("font_size", 12)
		cell.text = "·"
		cell.add_theme_color_override("font_color", Color("#a9c7b5"))
		var tile := StyleBoxFlat.new()
		tile.bg_color = Color("#173a30") if ((index / GRID_SIZE) + (index % GRID_SIZE)) % 2 == 0 else Color("#1d4337")
		tile.set_corner_radius_all(3)
		cell.add_theme_stylebox_override("normal", tile)
		grid.add_child(cell)
		cells.append(cell)
	var seeds: Array = snapshot.get("seeds", [])
	for item_value in seeds:
		if not item_value is Dictionary:
			continue
		var item: Dictionary = item_value
		var index := int(item.y) * GRID_SIZE + int(item.x)
		cells[index].text = "SEED"
		cells[index].add_theme_color_override("font_color", Color("#ffe29b"))
	var players: Array = snapshot.get("players", [])
	for player_value in players:
		if not player_value is Dictionary:
			continue
		var player: Dictionary = player_value
		var index := int(player.y) * GRID_SIZE + int(player.x)
		cells[index].text = "FOX" if int(player.slot) == 0 else "OTTER"
		cells[index].add_theme_color_override("font_color", Color("#f2d3ad") if int(player.slot) == 0 else Color("#a9def0"))
