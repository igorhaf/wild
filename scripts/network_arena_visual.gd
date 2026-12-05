extends Node2D
class_name NetworkArenaVisual

const ROSTER_PATH := "res://content/arena_roster.json"
const FIXED_SCALE := 1000.0
const IDLE_FRAME_SECONDS := 0.2
const VIEW_SIZE := Vector2(640.0, 360.0)

var roster_by_id: Dictionary = {}
var fighter_views: Array[Dictionary] = []
var local_player_slot := -1
var animation_clock := 0.0
var snapshot_tick := -1


func _ready() -> void:
	_load_roster()
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	if fighter_views.is_empty():
		return
	animation_clock += delta
	var animation_frame := int(floor(animation_clock / IDLE_FRAME_SECONDS)) % 4
	for fighter_view in fighter_views:
		var sprite: Sprite2D = fighter_view.sprite
		if sprite.hframes > 1:
			sprite.frame = animation_frame
	queue_redraw()


func apply_snapshot(snapshot: Dictionary, local_slot: int) -> void:
	var fighter_count := int(snapshot.get("fighters", []).size()) if snapshot.get("fighters", []) is Array else 0
	local_player_slot = local_slot if local_slot >= 0 and local_slot < fighter_count else -1
	if not _snapshot_has_supported_fighters(snapshot):
		return
	_load_roster()
	var fighters: Array = snapshot.fighters
	_ensure_fighter_views(fighters)
	snapshot_tick = int(snapshot.get("tick", snapshot_tick))
	for slot in fighters.size():
		var fighter: Dictionary = fighters[slot]
		var fighter_view: Dictionary = fighter_views[slot]
		var root: Node2D = fighter_view.root
		var sprite: Sprite2D = fighter_view.sprite
		root.position = Vector2(float(fighter.get("x", 0)) / FIXED_SCALE, float(fighter.get("y", 0)) / FIXED_SCALE)
		var facing := int(fighter.get("facing", 1))
		sprite.flip_h = facing < 0
		fighter_view["hp"] = int(fighter.get("hp", 0))
		fighter_view["energy"] = int(fighter.get("energy", 0))
		fighter_view["creature_id"] = str(fighter.get("creature_id", ""))
		fighter_view["facing"] = facing
		fighter_view["team"] = int(fighter.get("team", slot))
		fighter_views[slot] = fighter_view
	queue_redraw()


func clear_match() -> void:
	for fighter_view in fighter_views:
		var root: Node2D = fighter_view.root
		if is_instance_valid(root):
			remove_child(root)
			root.queue_free()
	fighter_views.clear()
	local_player_slot = -1
	snapshot_tick = -1
	animation_clock = 0.0
	queue_redraw()


func _load_roster() -> void:
	if not roster_by_id.is_empty():
		return
	var file := FileAccess.open(ROSTER_PATH, FileAccess.READ)
	if file == null:
		push_error("NetworkArenaVisual: cannot open approved arena roster")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary or not parsed.get("fighters", []) is Array:
		push_error("NetworkArenaVisual: approved arena roster has an invalid schema")
		return
	for fighter_value in parsed.fighters:
		if not fighter_value is Dictionary:
			continue
		var fighter: Dictionary = fighter_value
		var creature_id := str(fighter.get("id", ""))
		if creature_id.is_empty() or str(fighter.get("texture", "")).is_empty():
			continue
		roster_by_id[creature_id] = fighter.duplicate(true)


func _snapshot_has_supported_fighters(snapshot: Dictionary) -> bool:
	if not snapshot.has("fighters") or not snapshot.fighters is Array or not [2, 4].has(snapshot.fighters.size()):
		return false
	for index in snapshot.fighters.size():
		if not snapshot.fighters[index] is Dictionary:
			return false
	return true


func _ensure_fighter_views(fighters: Array) -> void:
	if fighter_views.size() == fighters.size():
		var unchanged := true
		for slot in fighters.size():
			if str(fighter_views[slot].creature_id) != str(fighters[slot].get("creature_id", "")):
				unchanged = false
				break
		if unchanged:
			return
	clear_match()
	for slot in fighters.size():
		var data: Dictionary = fighters[slot]
		var creature_id := str(data.get("creature_id", ""))
		var profile: Dictionary = roster_by_id.get(creature_id, {})
		var root := Node2D.new()
		root.name = "AnimalSlot%d_%s" % [slot, creature_id]
		add_child(root)
		var sprite := Sprite2D.new()
		var idle_path := str(profile.get("idle_animation", ""))
		var sprite_path := idle_path if not idle_path.is_empty() else str(profile.get("texture", ""))
		var texture := load(sprite_path) as Texture2D
		if texture == null and not profile.is_empty():
			texture = load(str(profile.get("texture", ""))) as Texture2D
		sprite.texture = texture
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.hframes = 4 if not idle_path.is_empty() and texture != null else 1
		var sprite_scale := float(profile.get("idle_scale", 0.24))
		sprite.scale = Vector2.ONE * sprite_scale
		sprite.position = Vector2(0.0, -53.0)
		sprite.flip_h = int(data.get("facing", 1)) < 0
		root.add_child(sprite)
		fighter_views.append({
			"root": root,
			"sprite": sprite,
			"creature_id": creature_id,
			"title": str(profile.get("title", creature_id.replace("_", " ").to_upper())),
			"hp": int(data.get("hp", 100)),
			"energy": int(data.get("energy", 100000)),
			"facing": int(data.get("facing", 1)),
			"slot": slot,
			"team": int(data.get("team", slot)),
		})


func _draw() -> void:
	_draw_arena_backdrop()
	_draw_fighter_bars()


func _draw_arena_backdrop() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), Color("#0b211d"))
	# Layered forest silhouettes frame the ring without taking focus from the animals.
	draw_rect(Rect2(0.0, 0.0, 640.0, 104.0), Color("#102c26"))
	for tree_index in 12:
		var x := float(tree_index) * 58.0 - 12.0
		var height := 70.0 + float((tree_index * 37) % 42)
		var canopy := Color("#163a2e") if tree_index % 2 == 0 else Color("#1d4936")
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 24.0, 116.0), Vector2(x + 2.0, 116.0 - height), Vector2(x + 28.0, 116.0),
		]), canopy)
		draw_rect(Rect2(x, 90.0, 5.0, 35.0), Color("#294734"))
	# Arena stone and inlaid verdant ring.
	draw_rect(Rect2(0.0, 124.0, 640.0, 236.0), Color("#182e2a"))
	draw_rect(Rect2(0.0, 132.0, 640.0, 192.0), Color("#345343"))
	draw_rect(Rect2(0.0, 324.0, 640.0, 36.0), Color("#18342d"))
	draw_rect(Rect2(30.0, 326.0, 580.0, 3.0), Color("#64845c", 0.76))
	draw_arc(Vector2(320.0, 270.0), 160.0, PI, TAU, 48, Color("#c2a66d", 0.42), 2.0, true)
	draw_arc(Vector2(320.0, 270.0), 118.0, PI, TAU, 48, Color("#b1c786", 0.2), 1.0, true)
	draw_line(Vector2(320.0, 154.0), Vector2(320.0, 320.0), Color("#d7c48b", 0.28), 1.0, true)
	# Pale, subtle floor slabs give the stage scale and a readable ground plane.
	for row in 4:
		var y := 164.0 + float(row) * 39.0
		draw_line(Vector2(0.0, y), Vector2(640.0, y), Color("#d2c18d", 0.12), 1.0, true)
		for column in 6:
			var x := float(column) * 112.0 + float(row % 2) * 56.0
			draw_line(Vector2(x, y - 39.0), Vector2(x, y), Color("#d2c18d", 0.1), 1.0, true)
	# Three guardian marks anchor the background; all are geometric animal-world motifs.
	for mark_x in [92.0, 320.0, 548.0]:
		draw_circle(Vector2(mark_x, 150.0), 12.0, Color("#a8c17a", 0.24))
		draw_circle(Vector2(mark_x, 150.0), 5.0, Color("#d5bd76", 0.32))


func _draw_fighter_bars() -> void:
	for fighter_view in fighter_views:
		var slot := int(fighter_view.slot)
		var pos: Vector2 = fighter_view.root.position
		var team := int(fighter_view.get("team", slot))
		var side := -1.0 if team == 0 else 1.0
		var center := pos.x
		var width := 70.0 if fighter_views.size() == 2 else 52.0
		var left := center - width * 0.5
		var hp_ratio := clampf(float(fighter_view.hp) / 100.0, 0.0, 1.0)
		var energy_ratio := clampf(float(fighter_view.energy) / 100000.0, 0.0, 1.0)
		var bar_y := pos.y - 120.0
		draw_rect(Rect2(left - 2.0, bar_y - 2.0, width + 4.0, 8.0), Color("#091a16", 0.88))
		draw_rect(Rect2(left, bar_y, width, 4.0), Color("#684c43"))
		var hp_color := Color("#87c98e") if team == 0 else Color("#e58862")
		draw_rect(Rect2(left, bar_y, width * hp_ratio, 4.0), hp_color)
		draw_rect(Rect2(left, bar_y + 6.0, width, 2.0), Color("#24372f"))
		draw_rect(Rect2(left, bar_y + 6.0, width * energy_ratio, 2.0), Color("#d6c878"))
		var title := str(fighter_view.title)
		var font := ThemeDB.fallback_font
		if font != null:
			draw_string(font, Vector2(center - width, bar_y - 5.0), title, HORIZONTAL_ALIGNMENT_CENTER, width * 2.0, 8 if fighter_views.size() == 4 else 9, Color("#f2e6c5"))
		if slot == local_player_slot:
			var halo_color := Color("#8ee2bc", 0.72)
			draw_arc(Vector2(center, pos.y - 4.0), 36.0, 0.0, TAU, 32, halo_color, 1.5, true)
			var pointer_x := center + side * 42.0
			draw_colored_polygon(PackedVector2Array([
				Vector2(pointer_x, pos.y - 22.0), Vector2(pointer_x - side * 5.0, pos.y - 30.0), Vector2(pointer_x + side * 5.0, pos.y - 30.0),
			]), halo_color)
