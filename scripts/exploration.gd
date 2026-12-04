extends Node2D

const ProfileStoreScript = preload("res://scripts/profile_store.gd")
const TILE_SIZE := 32.0
const WORLD_SEED := 48317
const BACKGROUND_PATH := "res://assets/backgrounds/mosslight-grove-background.png"
const BACKGROUND_HALF_SIZE := Vector2(320.0, 180.0)
const ARENA_GATE := Vector2(232.0, -100.0)
const ROSTER_PATH := "res://content/arena_roster.json"

var roster: Array = []
var evolutions: Dictionary = {}
var player_index := 0
var player: Node2D
var player_sprite: Sprite2D
var camera: Camera2D
var npc: Node2D
var npc_sprite: Sprite2D
var npc_velocity := Vector2(36.0, 0.0)
var npc_wander_timer := 2.0
var ui: CanvasLayer
var hint_label: Label
var creature_label: Label
var profile_store
var profile_path := "user://anima_wilds_profile.json"
var world_clock := 0.0


func _ready() -> void:
	profile_store = ProfileStoreScript.new(profile_path)
	var file := FileAccess.open(ROSTER_PATH, FileAccess.READ)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	roster = data.get("fighters", [])
	var game_state := get_node_or_null("/root/GameState")
	for evolution in data.get("evolutions", []):
		evolutions[evolution.id] = evolution
	for index in roster.size():
		if game_state != null and str(roster[index].id) == game_state.selected_creature_id:
			player_index = index
			break
	_create_background()
	_create_player()
	_create_npc()
	_create_hud()
	_update_creature()
	queue_redraw()


func _create_background() -> void:
	var background := Sprite2D.new()
	background.name = "MosslightGroveBackground"
	background.texture = load(BACKGROUND_PATH)
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	background.position = Vector2.ZERO
	background.z_index = -1
	add_child(background)


func _create_player() -> void:
	player = Node2D.new()
	player.name = "ExplorerCreature"
	player.position = Vector2(-150.0, 0.0)
	add_child(player)
	player_sprite = Sprite2D.new()
	player_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	player_sprite.scale = Vector2(0.19, 0.19)
	player_sprite.position.y = -14.0
	player.add_child(player_sprite)
	camera = Camera2D.new()
	camera.position = Vector2.ZERO
	camera.zoom = Vector2(1.0, 1.0)
	player.add_child(camera)
	camera.make_current()


func _create_npc() -> void:
	npc = Node2D.new()
	npc.name = "WanderingMossBadger"
	npc.position = Vector2(112.0, -90.0)
	add_child(npc)
	npc_sprite = Sprite2D.new()
	npc_sprite.texture = load("res://assets/creatures/moss_badger.png")
	npc_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	npc_sprite.scale = Vector2(0.14, 0.14)
	npc_sprite.position.y = -10.0
	npc.add_child(npc_sprite)


func _create_hud() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	var panel := PanelContainer.new()
	panel.position = Vector2(18.0, 15.0)
	panel.size = Vector2(385.0, 72.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#12251fdf")
	style.border_color = Color("#87aa81")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)
	ui.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	creature_label = Label.new()
	creature_label.add_theme_color_override("font_color", Color("#f0d69b"))
	creature_label.add_theme_font_size_override("font_size", 12)
	stack.add_child(creature_label)
	hint_label = Label.new()
	hint_label.text = "WASD move  |  Q creature  |  ENTER gate  |  T quick arena"
	hint_label.add_theme_color_override("font_color", Color("#d7e5d2"))
	hint_label.add_theme_font_size_override("font_size", 9)
	stack.add_child(hint_label)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_Q:
				player_index = (player_index + 1) % roster.size()
				_update_creature()
			KEY_ENTER, KEY_KP_ENTER:
				_try_enter_arena()
			KEY_T:
				_enter_arena()


func _process(delta: float) -> void:
	world_clock += delta
	var direction := Vector2(
		float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	)
	_move_player(direction, delta)
	_update_npc(delta)
	if _near_gate():
		hint_label.text = "WASD move  |  Q creature  |  ENTER enter arena  |  T quick arena"
	else:
		hint_label.text = "WASD move  |  Q creature  |  ENTER gate  |  T quick arena"
	queue_redraw()


func _move_player(direction: Vector2, delta: float) -> void:
	if direction.length_squared() > 0.0:
		direction = direction.normalized()
		player.position += direction * 170.0 * delta
		if absf(direction.x) > 0.05:
			player_sprite.flip_h = direction.x < 0.0
		player_sprite.position.y = -14.0 + sin(world_clock * 12.0) * 1.5
	else:
		player_sprite.position.y = -14.0 + sin(world_clock * 3.2) * 1.0


func _update_npc(delta: float) -> void:
	npc_wander_timer -= delta
	if npc_wander_timer <= 0.0:
		var angle := float(_coordinate_hash(int(world_clock * 0.2), int(npc.position.x), 23) % 628) / 100.0
		npc_velocity = Vector2.RIGHT.rotated(angle) * (24.0 + float(_coordinate_hash(int(world_clock), int(npc.position.y), 91) % 18))
		npc_wander_timer = 2.5 + float(_coordinate_hash(int(npc.position.x), int(world_clock), 13) % 25) / 10.0
	npc.position += npc_velocity * delta
	npc_sprite.flip_h = npc_velocity.x < 0.0


func _tile_kind(tile_x: int, tile_y: int) -> int:
	if tile_y == 0 and tile_x >= -6 and tile_x <= 12:
		return 100
	return _coordinate_hash(tile_x, tile_y, 0) % 100


func _coordinate_hash(x: int, y: int, salt: int) -> int:
	var value: int = (x * 73856093) ^ (y * 19349663) ^ (WORLD_SEED * 83492791) ^ (salt * 2654435761)
	value = value & 0x7fffffff
	value = ((value >> 16) ^ value) * 0x45d9f3b
	value = value & 0x7fffffff
	value = ((value >> 16) ^ value) * 0x45d9f3b
	return ((value >> 16) ^ value) & 0x7fffffff


func _update_creature() -> void:
	var fighter: Dictionary = roster[player_index]
	get_node("/root/GameState").selected_creature_id = str(fighter.id)
	var texture_path := str(fighter.texture)
	var progress: Dictionary = profile_store.get_progress(str(fighter.id))
	var evolution: Dictionary = evolutions.get(str(fighter.evolution_id), {})
	if not evolution.is_empty() and int(progress.level) >= int(evolution.get("level", 100)) and ResourceLoader.exists(str(evolution.get("texture", ""))):
		texture_path = str(evolution.texture)
	player_sprite.texture = load(texture_path)
	creature_label.text = "%s  ·  LV %02d  ·  SEED %d" % [str(fighter.title), int(progress.level), WORLD_SEED]


func _try_enter_arena() -> bool:
	if not _near_gate():
		hint_label.text = "Chegue perto do portal de pedra para entrar na arena."
		return false
	_enter_arena()
	return true


func _near_gate() -> bool:
	return player.global_position.distance_to(ARENA_GATE) < 78.0


func _enter_arena() -> void:
	get_tree().change_scene_to_file("res://scenes/arena.tscn")


func _draw() -> void:
	if player == null:
		return
	var center_tile := Vector2i(floori(player.position.x / TILE_SIZE), floori(player.position.y / TILE_SIZE))
	for y in range(center_tile.y - 8, center_tile.y + 9):
		for x in range(center_tile.x - 12, center_tile.x + 13):
			var tile_position := Vector2(x, y) * TILE_SIZE
			var tile_rect := Rect2(tile_position, Vector2.ONE * TILE_SIZE)
			var background_rect := Rect2(-BACKGROUND_HALF_SIZE, BACKGROUND_HALF_SIZE * 2.0)
			if tile_rect.intersects(background_rect):
				continue
			var kind := _tile_kind(x, y)
			var color := Color("#355741")
			if kind == 100:
				color = Color("#887957")
			else:
				color = color.lerp(color.lightened(0.22), float(kind % 19) / 60.0)
			draw_rect(Rect2(tile_position, Vector2.ONE * TILE_SIZE), color)
			if kind == 100:
				draw_line(tile_position + Vector2(0, 16), tile_position + Vector2(TILE_SIZE, 16), Color("#b7a078"), 1.0)
			elif kind % 100 < 3:
				_draw_tree(tile_position + Vector2(26, 28), _coordinate_hash(x, y, 5))
			elif kind % 100 < 7:
				var tuft_color := Color("#96bf72") if kind % 2 == 0 else Color("#d2ba77")
				draw_circle(tile_position + Vector2(15 + kind % 18, 19 + kind % 20), 2.0, tuft_color)
	_draw_arena_gate()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_tree(base: Vector2, variety: int) -> void:
	draw_rect(Rect2(base + Vector2(-5, -2), Vector2(10, 25)), Color("#584333"))
	var leaf := Color("#6f9857") if variety % 2 == 0 else Color("#789f60")
	draw_circle(base + Vector2(0, -10), 20.0, leaf.darkened(0.22))
	draw_circle(base + Vector2(-9, -17), 15.0, leaf)
	draw_circle(base + Vector2(9, -18), 16.0, leaf.lightened(0.08))
	draw_circle(base + Vector2(0, -24), 12.0, leaf.lightened(0.13))
	draw_circle(base + Vector2(-4, -27), 2.0, Color("#d6d58e"))


func _draw_arena_gate() -> void:
	draw_set_transform(ARENA_GATE, 0.0, Vector2.ONE)
	draw_circle(Vector2(0, 1), 25.0 + sin(world_clock * 2.0) * 2.0, Color(0.42, 0.93, 0.73, 0.10))
	draw_circle(Vector2(0, 1), 15.0 + sin(world_clock * 2.0) * 1.2, Color(0.66, 0.98, 0.78, 0.08))
	draw_string(ThemeDB.fallback_font, Vector2(-25, 45), "ARENA", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#f0db9f"))
