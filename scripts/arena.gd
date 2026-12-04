extends Node2D

enum FighterAnim { IDLE, MOVE, ATTACK, DASH, HIT, KNOCKOUT }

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
const PLAYER_REACH: Array[float] = [96.0, 90.0, 108.0, 100.0]

const ARENA_RECT := Rect2(46.0, 136.0, 548.0, 196.0)
const ENEMY_SPEED := 112.0
const RIVAL_REACH := 88.0
const HURTBOX_SIZE := Vector2(56.0, 82.0)

var player: Node2D
var rival: Node2D
var player_sprite: Sprite2D
var rival_sprite: Sprite2D
var player_hp := 100.0
var rival_hp := 100.0
var player_species_index := 0
var player_facing := 1.0
var player_is_moving := false
var player_attack_cd := 0.0
var rival_attack_cd := 0.0
var dash_cd := 0.0
var dash_invulnerability_timer := 0.0
var player_dash_animation_timer := 0.0
var special_cd := 0.0
var player_attack_flash := 0.0
var rival_attack_flash := 0.0
var player_hit_flash := 0.0
var rival_hit_flash := 0.0
var player_animation_state: FighterAnim = FighterAnim.IDLE
var rival_animation_state: FighterAnim = FighterAnim.IDLE
var player_animation_time := 0.0
var rival_animation_time := 0.0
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
	dash_invulnerability_timer = maxf(0.0, dash_invulnerability_timer - delta)
	player_dash_animation_timer = maxf(0.0, player_dash_animation_timer - delta)
	special_cd = maxf(0.0, special_cd - delta)
	player_attack_flash = maxf(0.0, player_attack_flash - delta)
	rival_attack_flash = maxf(0.0, rival_attack_flash - delta)
	player_hit_flash = maxf(0.0, player_hit_flash - delta)
	rival_hit_flash = maxf(0.0, rival_hit_flash - delta)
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
	player_is_moving = not direction.is_zero_approx()
	player.position += direction * PLAYER_SPEEDS[player_species_index] * delta
	player.position = Vector2(
		clampf(player.position.x, ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0),
		clampf(player.position.y, ARENA_RECT.position.y + 32.0, ARENA_RECT.end.y - 5.0)
	)
	player_sprite.flip_h = player_facing < 0.0


func _update_rival(delta: float) -> void:
	var offset: Vector2 = player.position - rival.position
	var distance := offset.length()
	var rival_facing := signf(offset.x) if not is_zero_approx(offset.x) else (-1.0 if rival_sprite.flip_h else 1.0)
	var attack_box := _make_melee_hitbox(rival.position, rival_facing, RIVAL_REACH, 58.0)
	var target_box := _make_hurtbox(player.position)
	var can_strike := attack_box.intersects(target_box)
	if not can_strike and distance > 42.0:
		rival.position += offset.normalized() * ENEMY_SPEED * delta
	elif can_strike and rival_attack_cd <= 0.0:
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
	var is_player := fighter == player
	var moving := false
	if is_player:
		moving = player_is_moving
	else:
		moving = player.position.distance_to(fighter.position) > RIVAL_REACH * 1.5
	var hp := player_hp if is_player else rival_hp
	var hit_time := player_hit_flash if is_player else rival_hit_flash
	var attack_time := player_attack_flash if is_player else rival_attack_flash
	var dash_time := player_dash_animation_timer if is_player else 0.0
	var next_state: FighterAnim = FighterAnim.IDLE
	if hp <= 0.0:
		next_state = FighterAnim.KNOCKOUT
	elif hit_time > 0.0:
		next_state = FighterAnim.HIT
	elif dash_time > 0.0:
		next_state = FighterAnim.DASH
	elif attack_time > 0.0:
		next_state = FighterAnim.ATTACK
	elif moving:
		next_state = FighterAnim.MOVE
	var state: FighterAnim = player_animation_state if is_player else rival_animation_state
	var state_time := player_animation_time if is_player else rival_animation_time
	if state != next_state:
		state = next_state
		state_time = 0.0
	else:
		state_time += delta
	if is_player:
		player_animation_state = state
		player_animation_time = state_time
	else:
		rival_animation_state = state
		rival_animation_time = state_time
	var base_y := -63.0 if is_player else -52.0
	var facing := player_facing if is_player else (-1.0 if rival_sprite.flip_h else 1.0)
	sprite.position = Vector2.ZERO
	sprite.rotation = 0.0
	sprite.scale = Vector2(0.24, 0.24)
	sprite.modulate = Color.WHITE
	match state:
		FighterAnim.IDLE:
			sprite.position.y = base_y + sin(state_time * 3.6 + phase) * 1.5
			sprite.scale.y += sin(state_time * 3.6 + phase) * 0.003
		FighterAnim.MOVE:
			sprite.position = Vector2(0.0, base_y + sin(state_time * 13.0 + phase) * 3.2)
			sprite.scale += Vector2(0.009, -0.009) * sin(state_time * 13.0 + phase)
		FighterAnim.ATTACK:
			var strength := clampf(attack_time / (0.21 if is_player else 0.24), 0.0, 1.0)
			sprite.position = Vector2(facing * 7.0 * strength, base_y - 2.0 * strength)
			sprite.scale += Vector2(0.018, -0.02) * strength
			sprite.rotation = facing * 0.07 * strength
		FighterAnim.DASH:
			var strength := clampf(dash_time / 0.18, 0.0, 1.0)
			sprite.position = Vector2(-facing * 8.0 * strength, base_y + 2.0 * strength)
			sprite.scale += Vector2(0.025, -0.035) * strength
		FighterAnim.HIT:
			var strength := clampf(hit_time / 0.18, 0.0, 1.0)
			sprite.position = Vector2(-facing * 6.0 * strength, base_y + 1.0)
			sprite.modulate = Color(1.0, 1.0 - 0.48 * strength, 1.0 - 0.54 * strength, 1.0)
		FighterAnim.KNOCKOUT:
			sprite.position = Vector2(0.0, base_y + 30.0)
			sprite.scale.y = 0.19
			sprite.rotation = -facing * 1.1


func _player_attack() -> void:
	if ended or player_attack_cd > 0.0:
		return
	player_attack_cd = 0.46
	player_attack_flash = 0.21
	var attack_box := _make_melee_hitbox(player.position, player_facing, PLAYER_REACH[player_species_index], 56.0)
	if attack_box.intersects(_make_hurtbox(rival.position)):
		_damage_rival(PLAYER_MELEE_DAMAGE[player_species_index], 1)
		_spawn_burst(rival.position + Vector2(-player_facing * 20.0, -56.0), Color("#ffd08a"), 9)


func _make_melee_hitbox(position: Vector2, facing: float, reach: float, height: float) -> Rect2:
	var direction := -1.0 if facing < 0.0 else 1.0
	var left := position.x + 8.0 if direction > 0.0 else position.x - reach - 8.0
	return Rect2(left, position.y - 82.0, reach, height)


func _make_hurtbox(position: Vector2) -> Rect2:
	return Rect2(position + Vector2(-HURTBOX_SIZE.x * 0.5, -88.0), HURTBOX_SIZE)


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
	dash_invulnerability_timer = 0.22
	player_dash_animation_timer = 0.18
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
	rival_hit_flash = 0.18
	_play_impact()
	rival.position.x = clampf(rival.position.x + player_facing * 18.0 * knockback, ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0)
	if rival_hp <= 0.0:
		_finish_match(true)


func _damage_player(amount: float) -> void:
	if dash_invulnerability_timer > 0.0:
		return
	player_hp = maxf(0.0, player_hp - amount)
	player_hit_flash = 0.18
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
	dash_invulnerability_timer = 0.0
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
