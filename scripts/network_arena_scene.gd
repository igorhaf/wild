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
var replay_button: Button
var replay_export_button: Button
var replay_seek_slider: HSlider
var replay_speed_option: OptionButton
var connect_button: Button
var create_button: Button
var join_button: Button
var browse_button: Button
var matchmake_button: Button
var spectate_button: Button
var public_room_toggle: CheckButton
var public_rooms_menu: PopupMenu
var back_button: Button
var local_slot := -1
var local_team := -1
var team_mode := false
var is_host := false
var room_member_count := 0
var match_started := false
var is_spectator := false
var last_snapshot: Dictionary = {}
var terminal_result: Dictionary = {}
var previous_snapshot: Dictionary = {}
var opponent_paused := false
var _snapshot_received_at_msec := 0
var _reported_disconnect := false
var replay_playing := false
var replay_frame_index := 0
var replay_accumulator := 0.0
var replay_speed := 1.0
var _setting_replay_seek := false


func _ready() -> void:
	arena_visual = VisualScript.new()
	arena_visual.name = "ArenaVisual"
	add_child(arena_visual)
	_build_ui()
	network_client = ClientScript.new()
	network_client.event_received.connect(_on_network_event)
	var provided_url := OS.get_environment("ANIMA_WILDS_ARENA_URL")
	var game_state := get_node_or_null("/root/GameState")
	if provided_url.is_empty() and game_state != null:
		provided_url = str(game_state.pending_network_arena_url)
		game_state.pending_network_arena_url = ""
	if not provided_url.is_empty():
		url_field.text = provided_url
	if not bool(get_meta("suppress_server_autostart", false)) and provided_url.is_empty():
		_start_local_server()


func _process(delta: float) -> void:
	if network_client == null:
		return
	network_client.poll()
	_advance_online_replay(delta)
	if match_started and not is_spectator and network_client.state == "disconnected" and not _reported_disconnect and terminal_result.is_empty():
		_reported_disconnect = true
		match_started = false
		connect_button.disabled = false
		connect_button.text = "Reconnect"
		url_field.editable = true
		status_label.text = "Connection lost · the match is paused for up to 30 seconds."
		result_label.text = "Reconnect to continue this animal fighter and its current match."
	if matchmake_button != null and matchmake_button.text == "Cancel Queue" and network_client.state == "disconnected":
		matchmake_button.text = "Quick Match"
		matchmake_button.disabled = false
		status_label.text = "Connection lost while queued · reconnect before searching again."
	_update_interpolated_visual()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or not match_started or is_spectator or local_slot < 0 or opponent_paused or not terminal_result.is_empty():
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
	_reported_disconnect = false
	var result: Error = network_client.connect_to_server(url.strip_edges(), chosen_id, nonce)
	if result == OK:
		connect_button.disabled = true
		url_field.editable = false
	status_label.text = "Connecting to the arena server…" if result == OK else "Connection error · use ws:// for loopback or wss:// for a remote server."
	return result


func create_room() -> Error:
	var make_public := public_room_toggle.button_pressed
	var result: Error = network_client.create_room(make_public)
	status_label.text = "Creating %s room…" % ("public" if make_public else "private") if result == OK else "Connection error · connect before creating a room."
	return result


func browse_public_rooms() -> Error:
	var result: Error = network_client.list_public_rooms()
	status_label.text = "Finding public rooms…" if result == OK else "Connection error · connect before browsing rooms."
	return result


func queue_matchmaking() -> Error:
	var result: Error = network_client.join_matchmaking()
	status_label.text = "Finding an arena opponent…" if result == OK else "Connection error · connect before searching."
	return result


func _on_matchmake_pressed() -> void:
	if matchmake_button.text == "Cancel Queue":
		var cancel_error: Error = network_client.cancel_matchmaking()
		if cancel_error != OK:
			status_label.text = "Could not cancel the matchmaking queue."
	else:
		queue_matchmaking()


func join_room(room_id: String = "") -> Error:
	var requested_room := room_id.strip_edges() if not room_id.strip_edges().is_empty() else room_field.text.strip_edges()
	var result: Error = network_client.join_room(requested_room)
	status_label.text = "Joining room %s…" % requested_room if result == OK else "Connection error · connect and enter a room ID."
	return result


func spectate_room(room_id: String = "") -> Error:
	var requested_room := room_id.strip_edges() if not room_id.strip_edges().is_empty() else room_field.text.strip_edges()
	var result: Error = network_client.spectate_room(requested_room)
	status_label.text = "Joining active arena as spectator…" if result == OK else "Connection error · connect and enter an active room ID."
	return result


func start_match() -> Error:
	team_mode = room_member_count == 4
	var result: Error = network_client.start_team_arena() if team_mode else network_client.start_arena()
	status_label.text = "Waiting for the server to start the team arena…" if result == OK and team_mode else "Waiting for the server to start the match…" if result == OK else "Connection error · connect before starting."
	return result


func submit_action(action: String) -> Error:
	if not match_started or is_spectator or local_slot < 0 or opponent_paused or not terminal_result.is_empty():
		return ERR_UNAVAILABLE
	if local_slot >= 0 and local_slot < last_snapshot.get("fighters", []).size() and int(last_snapshot.fighters[local_slot].get("hp", 1)) <= 0:
		return ERR_UNAVAILABLE
	var result: Error = network_client.send_team_arena_input(action) if team_mode else network_client.send_arena_input(action)
	if result != OK:
		status_label.text = "Input not sent · wait for the next authoritative snapshot."
	return result


func _build_ui() -> void:
	var hud := CanvasLayer.new()
	hud.name = "ArenaHUD"
	add_child(hud)
	var top := PanelContainer.new()
	top.position = Vector2(10, 8)
	top.size = Vector2(800, 149)
	top.add_theme_stylebox_override("panel", _panel_style("#10241feF", "#9bbd83"))
	hud.add_child(top)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3)
	top.add_child(column)

	var heading := HBoxContainer.new()
	column.add_child(heading)
	var title := Label.new()
	title.text = "WILDS ARENA  ·  ONLINE ANIMAL FIGHT"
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
	url_field.placeholder_text = "ws://127.0.0.1:port/ws · remote servers require wss://"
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
	public_room_toggle = CheckButton.new()
	public_room_toggle.name = "PublicRoom"
	public_room_toggle.text = "Public"
	public_room_toggle.add_theme_font_size_override("font_size", 10)
	room_row.add_child(public_room_toggle)
	room_field = LineEdit.new()
	room_field.name = "RoomId"
	room_field.placeholder_text = "room-000001"
	room_field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	room_row.add_child(room_field)
	join_button = _make_button("Join", "#3d6448")
	join_button.pressed.connect(join_room)
	room_row.add_child(join_button)
	spectate_button = _make_button("Watch", "#315c46")
	spectate_button.pressed.connect(spectate_room)
	room_row.add_child(spectate_button)
	browse_button = _make_button("Browse", "#315c46")
	browse_button.pressed.connect(browse_public_rooms)
	room_row.add_child(browse_button)
	matchmake_button = _make_button("Quick Match", "#315c46")
	matchmake_button.pressed.connect(_on_matchmake_pressed)
	room_row.add_child(matchmake_button)
	start_button = _make_button("Start Duel", "#7b5e2e")
	start_button.disabled = true
	start_button.pressed.connect(start_match)
	room_row.add_child(start_button)
	var replay_row := HBoxContainer.new()
	replay_row.name = "ReplayControls"
	replay_row.add_theme_constant_override("separation", 5)
	column.add_child(replay_row)
	replay_button = _make_button("Download Replay", "#315c46")
	replay_button.disabled = true
	replay_button.pressed.connect(_on_replay_pressed)
	replay_row.add_child(replay_button)
	replay_seek_slider = HSlider.new()
	replay_seek_slider.name = "ReplaySeek"
	replay_seek_slider.min_value = 0
	replay_seek_slider.max_value = 0
	replay_seek_slider.step = 1
	replay_seek_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	replay_seek_slider.custom_minimum_size.x = 180
	replay_seek_slider.editable = false
	replay_seek_slider.value_changed.connect(_on_replay_seek_changed)
	replay_row.add_child(replay_seek_slider)
	replay_speed_option = OptionButton.new()
	replay_speed_option.name = "ReplaySpeed"
	replay_speed_option.add_item("0.5×")
	replay_speed_option.add_item("1×")
	replay_speed_option.add_item("2×")
	replay_speed_option.select(1)
	replay_speed_option.item_selected.connect(_on_replay_speed_selected)
	replay_speed_option.disabled = true
	replay_row.add_child(replay_speed_option)
	replay_export_button = _make_button("Export JSON", "#4b4540")
	replay_export_button.disabled = true
	replay_export_button.pressed.connect(_on_replay_export_pressed)
	replay_row.add_child(replay_export_button)
	public_rooms_menu = PopupMenu.new()
	public_rooms_menu.name = "PublicRoomsMenu"
	public_rooms_menu.id_pressed.connect(_on_public_room_selected)
	add_child(public_rooms_menu)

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
				if local_slot >= 0 and terminal_result.is_empty() and not network_client.reconnect_token.is_empty():
					status_label.text = "Connected · resuming the paused match…"
					var resume_error: Error = network_client.resume_team_arena() if team_mode else network_client.resume_arena()
					if resume_error != OK:
						status_label.text = "Reconnect failed · the match token or grace period is no longer valid."
			5:
				room_field.text = str(payload.get("room_id", ""))
				room_member_count = int(payload.get("member_count", 0))
				is_host = bool(payload.get("host", false))
				status_label.text = "Room %s · %d members · %s" % [room_field.text, room_member_count, "host" if is_host else "guest"]
				_update_start_button()
			14:
				is_spectator = true
				local_slot = -1
				match_started = true
				start_button.disabled = true
				matchmake_button.disabled = true
				status_label.text = "Watching active arena · %d spectator(s)" % int(payload.spectator_count)
				_update_start_button()
			16:
				status_label.text = "Replay manifest received · downloading verified snapshots and commands…"
			17, 18:
				if network_client.online_replay_ready:
					_on_online_replay_ready()
				else:
					status_label.text = "Downloading authoritative replay · %d snapshots · %d commands" % [network_client.online_replay_frames.size(), network_client.online_replay_commands.size()]
			9:
				_show_public_rooms(payload)
			11:
				match payload.get("status", ""):
					"queued":
						matchmake_button.text = "Cancel Queue"
						status_label.text = "Matchmaking · searching for an arena opponent…"
					"cancelled":
						matchmake_button.text = "Quick Match"
						status_label.text = "Matchmaking queue cancelled."
					"matched":
						room_field.text = str(payload.room_id)
						room_member_count = int(payload.member_count)
						is_host = bool(payload.host)
						matchmake_button.disabled = true
						_update_start_button()
						status_label.text = "Opponent found · room %s · %s" % [room_field.text, "host can start" if is_host else "waiting for host"]
			6:
				status_label.text = "Lobby error · %s: %s" % [str(payload.get("code", "error")), str(payload.get("message", ""))]
		return
	if version == 4:
		match kind:
			21:
				team_mode = true
				local_slot = int(payload.player_slot)
				local_team = int(payload.team)
				match_started = true
				opponent_paused = false
				_reported_disconnect = false
				terminal_result.clear()
				get_viewport().gui_release_focus()
				start_button.disabled = true
				last_snapshot = payload.snapshot.duplicate(true)
				previous_snapshot = last_snapshot.duplicate(true)
				_snapshot_received_at_msec = Time.get_ticks_msec()
				status_label.text = "Team arena · team %d · fighter slot %d" % [local_team + 1, local_slot + 1]
				result_label.text = "Tick %d · hash %s" % [int(last_snapshot.tick), str(last_snapshot.state_hash).left(16)]
				arena_visual.apply_snapshot(last_snapshot, local_slot)
			23:
				team_mode = true
				opponent_paused = false
				var team_incoming: Dictionary = payload
				if not last_snapshot.is_empty():
					previous_snapshot = last_snapshot.duplicate(true)
				else:
					previous_snapshot = team_incoming.duplicate(true)
				last_snapshot = team_incoming.duplicate(true)
				_snapshot_received_at_msec = Time.get_ticks_msec()
				match_started = true
				if is_spectator:
					status_label.text = "Spectating team arena · tick %d" % int(last_snapshot.tick)
				else:
					status_label.text = "Team %d · fighter slot %d · tick %d" % [local_team + 1, local_slot + 1, int(last_snapshot.tick)]
				result_label.text = "Team HP %d · %d · hash %s" % [_team_hp_total(last_snapshot, 0), _team_hp_total(last_snapshot, 1), str(last_snapshot.state_hash).left(16)]
				arena_visual.apply_snapshot(last_snapshot, local_slot)
			24:
				terminal_result = payload.duplicate(true)
				match_started = false
				var outcome := str(payload.outcome).replace("_", " ").to_upper()
				var winner := int(payload.winner_team)
				result_label.text = "%s · winner team %d · %s" % [outcome, winner + 1 if winner >= 0 else 0, str(payload.state_hash).left(16)]
				status_label.text = "Authoritative team result received · replay export is not yet available for AW v4."
			26:
				if str(payload.get("code", "")) == "teammate_disconnected":
					opponent_paused = true
					status_label.text = "A teammate disconnected · team match paused for reconnect."
				else:
					status_label.text = "Team arena error · %s: %s" % [str(payload.get("code", "error")), str(payload.get("message", ""))]
		return
	if version != 3:
		return
	match kind:
		13:
			local_slot = int(payload.player_slot)
			match_started = true
			opponent_paused = false
			get_viewport().gui_release_focus()
			start_button.disabled = true
			last_snapshot = payload.snapshot.duplicate(true)
			previous_snapshot = last_snapshot.duplicate(true)
			_snapshot_received_at_msec = Time.get_ticks_msec()
			status_label.text = "Authoritative duel running · Fighter %d" % (local_slot + 1)
			result_label.text = "Tick %d · hash %s" % [int(last_snapshot.tick), str(last_snapshot.state_hash).left(16)]
			arena_visual.apply_snapshot(last_snapshot, local_slot)
		19:
			local_slot = int(payload.player_slot)
			match_started = true
			opponent_paused = false
			_reported_disconnect = false
			terminal_result.clear()
			start_button.disabled = true
			var resumed_snapshot: Dictionary = payload.snapshot.duplicate(true)
			previous_snapshot = resumed_snapshot.duplicate(true)
			last_snapshot = resumed_snapshot
			_snapshot_received_at_msec = Time.get_ticks_msec()
			status_label.text = "Match resumed · Fighter %d" % (local_slot + 1)
			result_label.text = "Tick %d · hash %s" % [int(last_snapshot.tick), str(last_snapshot.state_hash).left(16)]
			arena_visual.apply_snapshot(last_snapshot, local_slot)
		15:
			opponent_paused = false
			var incoming: Dictionary = payload
			if not last_snapshot.is_empty():
				previous_snapshot = last_snapshot.duplicate(true)
			else:
				previous_snapshot = incoming.duplicate(true)
			last_snapshot = incoming.duplicate(true)
			_snapshot_received_at_msec = Time.get_ticks_msec()
			if is_spectator:
				status_label.text = "Spectating · server tick %d" % int(last_snapshot.tick)
				result_label.text = "HP %d · HP %d · hash %s" % [int(last_snapshot.fighters[0].hp), int(last_snapshot.fighters[1].hp), str(last_snapshot.state_hash).left(16)]
				arena_visual.apply_snapshot(last_snapshot, -1)
			else:
				status_label.text = "Server tick %d · input IDs %s" % [int(last_snapshot.tick), str(last_snapshot.input_ids)]
				result_label.text = "HP %d · opponent %d · hash %s" % [int(last_snapshot.fighters[local_slot].hp), int(last_snapshot.fighters[1 - local_slot].hp), str(last_snapshot.state_hash).left(16)]
				arena_visual.apply_snapshot(last_snapshot, local_slot)
		16:
			terminal_result = payload.duplicate(true)
			match_started = false
			replay_button.disabled = false
			replay_button.text = "Download Replay"
			var outcome := str(payload.outcome).replace("_", " ").to_upper()
			result_label.text = "%s · tick %d · winner slot %d · %s" % [outcome, int(payload.tick), int(payload.winner_slot), str(payload.state_hash).left(16)]
			status_label.text = "Authoritative result received."
		17:
			if str(payload.get("code", "")) == "opponent_disconnected":
				opponent_paused = true
				status_label.text = "Opponent disconnected · match paused while they reconnect."
			else:
				status_label.text = "Arena error · %s: %s" % [str(payload.get("code", "error")), str(payload.get("message", ""))]


func _show_public_rooms(payload: Dictionary) -> void:
	public_rooms_menu.clear()
	var rooms: Array = payload.get("rooms", [])
	for index in rooms.size():
		var entry: Dictionary = rooms[index]
		public_rooms_menu.add_item("%s · %d members" % [str(entry.room_id), int(entry.member_count)], index)
	if rooms.is_empty():
		status_label.text = "No joinable public rooms on this server."
		return
	status_label.text = "%d public room(s) found%s." % [rooms.size(), " · list is partial" if bool(payload.get("truncated", false)) else ""]
	public_rooms_menu.position = Vector2i(browse_button.global_position + Vector2(0, browse_button.size.y))
	public_rooms_menu.popup()


func _update_start_button() -> void:
	var can_start_duel := room_member_count == 2
	var can_start_team := room_member_count == 4
	start_button.text = "Start 2v2" if can_start_team else "Start Duel" if can_start_duel else "Waiting (%d/4)" % room_member_count
	start_button.disabled = not is_host or is_spectator or match_started or not (can_start_duel or can_start_team)


func _team_hp_total(snapshot: Dictionary, team: int) -> int:
	var total := 0
	for fighter_value in snapshot.get("fighters", []):
		var fighter: Dictionary = fighter_value
		if int(fighter.get("team", int(fighter.get("slot", -1)) / 2)) == team:
			total += int(fighter.get("hp", 0))
	return total


func _on_public_room_selected(index: int) -> void:
	if index >= 0 and index < public_rooms_menu.item_count:
		room_field.text = public_rooms_menu.get_item_text(index).split(" · ")[0]


func _update_interpolated_visual() -> void:
	if last_snapshot.is_empty() or arena_visual == null:
		return
	if previous_snapshot.is_empty() or not [2, 4].has(previous_snapshot.get("fighters", []).size()):
		arena_visual.apply_snapshot(last_snapshot, local_slot)
		return
	var age := float(Time.get_ticks_msec() - _snapshot_received_at_msec)
	var alpha := clampf(age / TICK_MSEC, 0.0, 1.0)
	var render_snapshot := last_snapshot.duplicate(true)
	var prior_fighters: Array = previous_snapshot.fighters
	var current_fighters: Array = render_snapshot.fighters
	for index in current_fighters.size():
		current_fighters[index].x = lerpf(float(prior_fighters[index].x), float(current_fighters[index].x), alpha)
		current_fighters[index].y = lerpf(float(prior_fighters[index].y), float(current_fighters[index].y), alpha)
	arena_visual.apply_snapshot(render_snapshot, local_slot)


func _on_replay_pressed() -> void:
	if network_client.online_replay_ready:
		replay_playing = not replay_playing
		if replay_playing and replay_frame_index >= network_client.online_replay_frames.size() - 1:
			replay_frame_index = 0
			_apply_online_replay_frame(replay_frame_index)
		replay_button.text = "Pause Replay" if replay_playing else "Play Replay"
		return
	if terminal_result.is_empty():
		status_label.text = "Replay becomes available after the authoritative match result."
		return
	replay_button.disabled = true
	replay_button.text = "Loading Replay…"
	status_label.text = "Requesting verified replay from the arena server…"
	if network_client.request_arena_replay() != OK:
		replay_button.disabled = false
		replay_button.text = "Download Replay"
		status_label.text = "Replay request could not be sent."


func _on_online_replay_ready() -> void:
	replay_button.disabled = false
	replay_button.text = "Play Replay"
	replay_export_button.disabled = false
	replay_seek_slider.editable = true
	replay_speed_option.disabled = false
	replay_seek_slider.max_value = maxf(0.0, float(network_client.online_replay_frames.size() - 1))
	replay_frame_index = 0
	replay_playing = false
	_apply_online_replay_frame(0)
	status_label.text = "Verified replay ready · %d snapshots · %d commands" % [network_client.online_replay_frames.size(), network_client.online_replay_commands.size()]


func _advance_online_replay(delta: float) -> void:
	if not replay_playing or not network_client.online_replay_ready:
		return
	replay_accumulator += delta * replay_speed
	var frame_seconds := 1.0 / float(network_client.online_replay_manifest.get("frame_rate", 10))
	while replay_accumulator >= frame_seconds:
		replay_accumulator -= frame_seconds
		if replay_frame_index + 1 >= network_client.online_replay_frames.size():
			replay_playing = false
			replay_button.text = "Play Replay"
			status_label.text = "Replay finished · final server hash %s" % str(network_client.online_replay_manifest.state_hash).left(16)
			return
		replay_frame_index += 1
		_apply_online_replay_frame(replay_frame_index)


func _apply_online_replay_frame(index: int) -> void:
	if index < 0 or index >= network_client.online_replay_frames.size():
		return
	var replay_snapshot: Dictionary = network_client.online_replay_frames[index]
	previous_snapshot = last_snapshot.duplicate(true) if not last_snapshot.is_empty() else replay_snapshot.duplicate(true)
	last_snapshot = replay_snapshot.duplicate(true)
	_snapshot_received_at_msec = Time.get_ticks_msec()
	local_slot = -1
	arena_visual.apply_snapshot(last_snapshot, -1)
	result_label.text = "Replay tick %d · HP %d / %d · hash %s" % [int(last_snapshot.tick), int(last_snapshot.fighters[0].hp), int(last_snapshot.fighters[1].hp), str(last_snapshot.state_hash).left(16)]
	_setting_replay_seek = true
	replay_seek_slider.value = index
	_setting_replay_seek = false


func _on_replay_seek_changed(value: float) -> void:
	if _setting_replay_seek or not network_client.online_replay_ready:
		return
	replay_playing = false
	replay_button.text = "Play Replay"
	replay_frame_index = roundi(value)
	_apply_online_replay_frame(replay_frame_index)


func _on_replay_speed_selected(index: int) -> void:
	replay_speed = [0.5, 1.0, 2.0][clampi(index, 0, 2)]


func _on_replay_export_pressed() -> void:
	var result: Dictionary = network_client.save_online_replay()
	if bool(result.get("ok", false)):
		status_label.text = "Replay exported · %s" % str(result.get("path", ""))
	else:
		status_label.text = "Replay export failed · %s" % str(result.get("error", "unknown error"))


func _return_to_menu() -> void:
	if network_client != null:
		network_client.close()
	await get_node("/root/LocalLobbyServer").stop_server()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
