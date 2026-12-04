extends Node2D

const FOX_TEXTURE: Texture2D = preload("res://assets/creatures/ember_fox.png")
const BADGER_TEXTURE: Texture2D = preload("res://assets/creatures/moss_badger.png")
const OTTER_TEXTURE: Texture2D = preload("res://assets/creatures/river_otter.png")
const BEETLE_TEXTURE: Texture2D = preload("res://assets/creatures/amber_beetle.png")
const AMBIENCE_AUDIO: AudioStreamWAV = preload("res://assets/audio/arena_ambience.wav")
const IMPACT_AUDIO: AudioStreamWAV = preload("res://assets/audio/creature_impact.wav")

const PLAYER_TEXTURES: Array[Texture2D] = [FOX_TEXTURE, BADGER_TEXTURE, OTTER_TEXTURE, BEETLE_TEXTURE]
const PLAYER_TITLES = ["CINDERPAW  ·  EMBER FOX", "BRAMBLEBACK  ·  MOSS BADGER", "RILL  ·  RIVER OTTER", "GILT  ·  AMBER BEETLE"]
const PLAYER_COLORS: Array[Color] = [Color("#ff9a50"), Color("#a8c879"), Color("#7ed7ec"), Color("#ffcb58")]
const PLAYER_MELEE_DAMAGE: Array[float] = [13.0, 14.0, 11.0, 16.0]
const PLAYER_SPECIAL_DAMAGE: Array[float] = [24.0, 22.0, 19.0, 27.0]
const PLAYER_SPEEDS: Array[float] = [170.0, 145.0, 205.0, 132.0]

const ARENA_RECT := Rect2(46.0, 136.0, 548.0, 196.0)
const PLAYER_SPEED := 170.0
const ENEMY_SPEED := 112.0
const MELEE_RANGE := 96.0

var player: Node2D
var rival: Node2D
var player_sprite: Sprite2D
var rival_sprite: Sprite2D
var player_hp := 100.0
var rival_hp := 100.0
var player_species_index := 0
var player_facing := 1.0
var player_attack_cd := 0.0
var rival_attack_cd := 0.0
var dash_cd := 0.0
var special_cd := 0.0
var player_attack_flash := 0.0
var rival_attack_flash := 0.0
var special_flash := 0.0
var elapsed := 0.0
var ended := false
var particles: Array[Dictionary] = []
var ui: CanvasLayer
var player_bar: ColorRect
var rival_bar: ColorRect
var player_hp_label: Label
var player_title_label: Label
var rival_hp_label: Label
var message_label: Label
var cooldown_label: Label
var ambience_player: AudioStreamPlayer
var impact_player: AudioStreamPlayer


func _ready() -> void:
	_create_fighters()
	_create_hud()
	_create_audio()
	queue_redraw()


func _exit_tree() -> void:
	if is_instance_valid(ambience_player):
		ambience_player.stop()
		ambience_player.stream = null
	if is_instance_valid(impact_player):
		impact_player.stop()
		impact_player.stream = null


func _process(delta: float) -> void:
	elapsed += delta
	player_attack_cd = maxf(0.0, player_attack_cd - delta)
	rival_attack_cd = maxf(0.0, rival_attack_cd - delta)
	dash_cd = maxf(0.0, dash_cd - delta)
	special_cd = maxf(0.0, special_cd - delta)
	player_attack_flash = maxf(0.0, player_attack_flash - delta)
	rival_attack_flash = maxf(0.0, rival_attack_flash - delta)
	special_flash = maxf(0.0, special_flash - delta)
	_update_particles(delta)
	if not ended:
		_update_player(delta)
		_update_rival(delta)
	_update_fighter_animation(player, player_sprite, delta, 0.0)
	_update_fighter_animation(rival, rival_sprite, delta, 1.7)
	_update_hud()
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE:
				_player_attack()
			KEY_E:
				_player_special()
			KEY_SHIFT:
				_player_dash()
			KEY_Q:
				_cycle_player_creature()
			KEY_ENTER, KEY_KP_ENTER:
				if ended:
					_reset_match()


func _create_fighters() -> void:
	player = Node2D.new()
	player.name = "Cinderpaw"
	player.position = Vector2(190.0, 270.0)
	add_child(player)
	player_sprite = Sprite2D.new()
	player_sprite.texture = PLAYER_TEXTURES[player_species_index]
	player_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	player_sprite.scale = Vector2(0.24, 0.24)
	player_sprite.position = Vector2(0.0, -54.0)
	player.add_child(player_sprite)

	rival = Node2D.new()
	rival.name = "Brambleback"
	rival.position = Vector2(470.0, 270.0)
	add_child(rival)
	rival_sprite = Sprite2D.new()
	rival_sprite.texture = BADGER_TEXTURE
	rival_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rival_sprite.scale = Vector2(0.24, 0.24)
	rival_sprite.flip_h = true
	rival_sprite.position = Vector2(0.0, -52.0)
	rival.add_child(rival_sprite)


func _create_audio() -> void:
	ambience_player = AudioStreamPlayer.new()
	ambience_player.name = "ArenaAmbience"
	var looping_ambience: AudioStreamWAV = AMBIENCE_AUDIO.duplicate()
	looping_ambience.loop_mode = AudioStreamWAV.LOOP_FORWARD
	looping_ambience.loop_begin = 0
	looping_ambience.loop_end = int(looping_ambience.get_length() * looping_ambience.mix_rate)
	ambience_player.stream = looping_ambience
	ambience_player.volume_db = -16.0
	add_child(ambience_player)
	ambience_player.play()
	impact_player = AudioStreamPlayer.new()
	impact_player.name = "CombatImpact"
	impact_player.stream = IMPACT_AUDIO
	impact_player.volume_db = -7.0
	add_child(impact_player)


func _create_hud() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	var top := PanelContainer.new()
	top.position = Vector2(17.0, 13.0)
	top.size = Vector2(606.0, 65.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("101b2be8")
	style.border_color = Color("64768e")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	top.add_theme_stylebox_override("panel", style)
	ui.add_child(top)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	top.add_child(row)
	var player_stack := _make_health_stack(PLAYER_TITLES[player_species_index], PLAYER_COLORS[player_species_index], true)
	row.add_child(player_stack)
	var center := Label.new()
	center.text = "VS"
	center.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	center.add_theme_color_override("font_color", Color("dce4ed"))
	center.add_theme_font_size_override("font_size", 17)
	row.add_child(center)
	var rival_stack := _make_health_stack("BRAMBLEBACK  ·  MOSS BADGER", Color("a8c879"), false)
	row.add_child(rival_stack)

	var controls := Label.new()
	controls.text = "MOVE  WASD / ARROWS    STRIKE  SPACE    DASH  SHIFT    SOLAR BURST  E    CREATURE  Q"
	controls.position = Vector2(25.0, 327.0)
	controls.size = Vector2(590.0, 18.0)
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls.add_theme_color_override("font_color", Color("d5dce2"))
	controls.add_theme_font_size_override("font_size", 9)
	ui.add_child(controls)

	message_label = Label.new()
	message_label.position = Vector2(0.0, 100.0)
	message_label.size = Vector2(640.0, 28.0)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.add_theme_color_override("font_color", Color("#ffe4b3"))
	message_label.add_theme_font_size_override("font_size", 18)
	message_label.visible = false
	ui.add_child(message_label)

	cooldown_label = Label.new()
	cooldown_label.position = Vector2(20.0, 300.0)
	cooldown_label.size = Vector2(600.0, 17.0)
	cooldown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cooldown_label.add_theme_color_override("font_color", Color("#c4d8e6"))
	cooldown_label.add_theme_font_size_override("font_size", 10)
	ui.add_child(cooldown_label)


func _make_health_stack(title: String, accent: Color, is_player: bool) -> VBoxContainer:
	var stack := VBoxContainer.new()
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation", 2)
	var title_label := Label.new()
	title_label.text = title
	title_label.add_theme_color_override("font_color", accent)
	title_label.add_theme_font_size_override("font_size", 10)
	stack.add_child(title_label)
	var bar_back := ColorRect.new()
	bar_back.custom_minimum_size = Vector2(0.0, 12.0)
	bar_back.color = Color("#303c4d")
	stack.add_child(bar_back)
	var bar := ColorRect.new()
	bar.color = accent
	bar.size = Vector2(260.0, 12.0)
	bar_back.add_child(bar)
	var hp_label := Label.new()
	hp_label.add_theme_color_override("font_color", Color("#eef2f6"))
	hp_label.add_theme_font_size_override("font_size", 9)
	stack.add_child(hp_label)
	if is_player:
		player_bar = bar
		player_hp_label = hp_label
		player_title_label = title_label
	else:
		rival_bar = bar
		rival_hp_label = hp_label
	return stack


func _update_player(delta: float) -> void:
	var direction := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		direction.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		direction.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		direction.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		direction.y += 1.0
	if direction.length_squared() > 0.0:
		direction = direction.normalized()
		if absf(direction.x) > 0.05:
			player_facing = signf(direction.x)
	player.position += direction * PLAYER_SPEEDS[player_species_index] * delta
	player.position = Vector2(
		clampf(player.position.x, ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0),
		clampf(player.position.y, ARENA_RECT.position.y + 32.0, ARENA_RECT.end.y - 5.0)
	)
	player_sprite.flip_h = player_facing < 0.0


func _update_rival(delta: float) -> void:
	var offset: Vector2 = player.position - rival.position
	var distance := offset.length()
	if distance > MELEE_RANGE * 1.38:
		rival.position += offset.normalized() * ENEMY_SPEED * delta
	else:
		if rival_attack_cd <= 0.0 and absf(offset.y) < 55.0:
			rival_attack_cd = 1.25
			rival_attack_flash = 0.24
			_damage_player(8.0)
	if absf(offset.x) > 2.0:
		rival_sprite.flip_h = offset.x < 0.0
	rival.position = Vector2(
		clampf(rival.position.x, ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0),
		clampf(rival.position.y, ARENA_RECT.position.y + 32.0, ARENA_RECT.end.y - 5.0)
	)


func _update_fighter_animation(fighter: Node2D, sprite: Sprite2D, delta: float, phase: float) -> void:
	var moving := false
	if fighter == player:
		moving = Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_DOWN)
	else:
		moving = player.position.distance_to(fighter.position) > MELEE_RANGE * 0.8
	var bob := sin(elapsed * (13.0 if moving else 3.6) + phase) * (3.2 if moving else 1.5)
	sprite.position.y = -63.0 + bob
	var squash := sin(elapsed * (13.0 if moving else 3.6) + phase) * (0.01 if moving else 0.003)
	sprite.scale = Vector2(0.24 + squash, 0.24 - squash)
	if fighter == rival:
		sprite.position.y = -52.0 + bob


func _player_attack() -> void:
	if ended or player_attack_cd > 0.0:
		return
	player_attack_cd = 0.46
	player_attack_flash = 0.21
	var offset: Vector2 = rival.position - player.position
	if absf(offset.x) < MELEE_RANGE and absf(offset.y) < 44.0 and signf(offset.x) == player_facing:
		_damage_rival(PLAYER_MELEE_DAMAGE[player_species_index], 1)
		_spawn_burst(rival.position + Vector2(-player_facing * 20.0, -56.0), Color("#ffd08a"), 9)


func _player_special() -> void:
	if ended or special_cd > 0.0:
		return
	special_cd = 4.0
	special_flash = 0.42
	var special_color: Color = PLAYER_COLORS[player_species_index]
	_spawn_burst(player.position + Vector2(player_facing * 55.0, -58.0), special_color, 22)
	if player.position.distance_to(rival.position) < 160.0:
		_damage_rival(PLAYER_SPECIAL_DAMAGE[player_species_index], 1)
		_spawn_burst(rival.position + Vector2(0.0, -60.0), special_color.lightened(0.16), 17)


func _player_dash() -> void:
	if ended or dash_cd > 0.0:
		return
	dash_cd = 1.0
	var direction := Vector2(player_facing, 0.0)
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		direction.y -= 0.45
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		direction.y += 0.45
	player.position += direction.normalized() * 72.0
	player.position = Vector2(clampf(player.position.x, ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0), clampf(player.position.y, ARENA_RECT.position.y + 32.0, ARENA_RECT.end.y - 5.0))
	_spawn_burst(player.position + Vector2(0.0, -34.0), Color("#f4b080"), 7)


func _cycle_player_creature() -> void:
	if ended:
		return
	player_species_index = (player_species_index + 1) % PLAYER_TEXTURES.size()
	player_sprite.texture = PLAYER_TEXTURES[player_species_index]
	player_title_label.text = PLAYER_TITLES[player_species_index]
	player_title_label.add_theme_color_override("font_color", PLAYER_COLORS[player_species_index])


func _damage_rival(amount: float, knockback: float) -> void:
	rival_hp = maxf(0.0, rival_hp - amount)
	_play_impact()
	rival.position.x = clampf(rival.position.x + player_facing * 18.0 * knockback, ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0)
	if rival_hp <= 0.0:
		_finish_match(true)


func _damage_player(amount: float) -> void:
	player_hp = maxf(0.0, player_hp - amount)
	_play_impact()
	_spawn_burst(player.position + Vector2(0.0, -50.0), Color("#f18b83"), 5)
	if player_hp <= 0.0:
		_finish_match(false)


func _play_impact() -> void:
	impact_player.play()


func _finish_match(won: bool) -> void:
	ended = true
	message_label.text = ("EMBER WINS THE BOUT" if won else "BRAMBLEBACK TAKES THE ROUND") + "\nPress ENTER to rematch"
	message_label.visible = true


func _reset_match() -> void:
	player_hp = 100.0
	rival_hp = 100.0
	player.position = Vector2(190.0, 270.0)
	rival.position = Vector2(470.0, 270.0)
	player_attack_cd = 0.0
	rival_attack_cd = 0.0
	dash_cd = 0.0
	special_cd = 0.0
	ended = false
	message_label.visible = false


func _spawn_burst(origin: Vector2, color: Color, count: int) -> void:
	for i in count:
		var angle := TAU * float(i) / float(count) + randf_range(-0.2, 0.2)
		var speed := randf_range(26.0, 95.0)
		particles.append({"p": origin, "v": Vector2.RIGHT.rotated(angle) * speed, "life": randf_range(0.18, 0.42), "max": 0.42, "c": color, "s": randf_range(1.5, 3.8)})


func _update_particles(delta: float) -> void:
	for i in range(particles.size() - 1, -1, -1):
		var particle: Dictionary = particles[i]
		particle.p += particle.v * delta
		particle.v *= 0.91
		particle.life -= delta
		if particle.life <= 0.0:
			particles.remove_at(i)
		else:
			particles[i] = particle


func _update_hud() -> void:
	if not is_instance_valid(player_bar):
		return
	player_bar.size.x = 260.0 * player_hp / 100.0
	rival_bar.size.x = 260.0 * rival_hp / 100.0
	player_hp_label.text = "%03d / 100" % int(player_hp)
	rival_hp_label.text = "%03d / 100" % int(rival_hp)
	cooldown_label.text = "DASH %s      SOLAR BURST %s" % ["READY" if dash_cd <= 0.0 else "%.1fs" % dash_cd, "READY" if special_cd <= 0.0 else "%.1fs" % special_cd]


func _draw() -> void:
	_draw_arena()
	if player != null and rival != null:
		draw_set_transform(player.position + Vector2(0.0, -1.0), 0.0, Vector2(1.45, 0.34))
		draw_circle(Vector2.ZERO, 26.0, Color(0.0, 0.02, 0.04, 0.33))
		draw_set_transform(rival.position + Vector2(0.0, -1.0), 0.0, Vector2(1.5, 0.33))
		draw_circle(Vector2.ZERO, 27.0, Color(0.0, 0.02, 0.04, 0.35))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if player_attack_flash > 0.0:
			var direction := player_facing
			draw_arc(player.position + Vector2(direction * 39.0, -60.0), 42.0, -1.05, 1.05, 16, Color("#ffe0a6"), 4.0, true)
		if rival_attack_flash > 0.0:
			draw_arc(rival.position + Vector2(-15.0, -60.0), 35.0, 1.5, 4.6, 14, Color("#a4d78c"), 3.0, true)
		if special_flash > 0.0:
			draw_arc(player.position + Vector2(player_facing * 47.0, -58.0), 82.0 * (1.0 - special_flash * 0.4), -1.15, 1.15, 24, Color(1.0, 0.43, 0.15, special_flash * 2.0), 5.0, true)
	for particle in particles:
		var color: Color = particle.c
		color.a = clampf(particle.life / particle.max, 0.0, 1.0)
		draw_rect(Rect2(particle.p, Vector2.ONE * particle.s), color)


func _draw_arena() -> void:
	draw_rect(Rect2(0.0, 0.0, 640.0, 360.0), Color("#152337"))
	draw_rect(Rect2(0.0, 0.0, 640.0, 131.0), Color("#202a46"))
	draw_circle(Vector2(516.0, 86.0), 53.0, Color("#d98d70"))
	draw_circle(Vector2(516.0, 86.0), 43.0, Color("#f1bd83"))
	# Layered, original ridge silhouettes establish scale without obscuring fighters.
	draw_colored_polygon(PackedVector2Array([Vector2(0, 165), Vector2(55, 96), Vector2(103, 141), Vector2(165, 75), Vector2(226, 146), Vector2(296, 101), Vector2(369, 160), Vector2(443, 88), Vector2(520, 147), Vector2(585, 101), Vector2(640, 149), Vector2(640, 218), Vector2(0, 218)]), Color("#344159"))
	draw_colored_polygon(PackedVector2Array([Vector2(0, 187), Vector2(76, 135), Vector2(137, 174), Vector2(214, 125), Vector2(297, 184), Vector2(389, 132), Vector2(470, 182), Vector2(555, 129), Vector2(640, 176), Vector2(640, 225), Vector2(0, 225)]), Color("#455368"))
	# A weathered rootstone colonnade frames the bout.
	for x in [31.0, 82.0, 558.0, 609.0]:
		draw_rect(Rect2(x, 102.0, 14.0, 96.0), Color("#766d72"))
		draw_rect(Rect2(x - 5.0, 99.0, 24.0, 7.0), Color("#a48a7c"))
		draw_rect(Rect2(x - 3.0, 191.0, 20.0, 6.0), Color("#574f60"))
	# Arena floor: layered stone, seams and moss accents.
	draw_rect(Rect2(0.0, 198.0, 640.0, 162.0), Color("#35404d"))
	draw_rect(Rect2(0.0, 211.0, 640.0, 149.0), Color("#4a5056"))
	draw_rect(Rect2(0.0, 215.0, 640.0, 4.0), Color("#82917d"))
	for i in range(9):
		var x := float(i * 83 - 16)
		draw_line(Vector2(x, 222.0), Vector2(x + 18.0, 360.0), Color("#3d454e"), 2.0)
	for y in [258.0, 303.0, 345.0]:
		draw_line(Vector2(0.0, y), Vector2(640.0, y + 1.0), Color("#3e454c"), 2.0)
	# Small bioluminescent growths keep the scene alive while preserving contrast.
	for i in range(13):
		var x := float((i * 71 + 29) % 640)
		var y := float(226 + (i * 37) % 120)
		draw_rect(Rect2(x, y, 3.0, 2.0), Color("#93b38a" if i % 2 == 0 else "#8ea9c0"))
	for i in range(9):
		var x := float((i * 79 + 17) % 640)
		var y := float((i * 43 + 18) % 122)
		draw_circle(Vector2(x, y), 1.4, Color(0.81, 0.86, 1.0, 0.35 + 0.2 * sin(elapsed * 2.0 + i)))
