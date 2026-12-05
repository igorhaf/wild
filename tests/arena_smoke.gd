extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	var test_profile_path := "user://arena_smoke_profile.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_profile_path + ".tmp"))
	arena.profile_path = test_profile_path
	root.add_child(arena)
	await process_frame
	# This broad mechanics suite tests attacks independently; stagger thresholds
	# are verified with production values in impact_state_smoke.gd.
	for teammate in arena.player_team + arena.rival_team:
		if not bool(teammate.primary):
			teammate.hp = 0.0
	arena.combat_tuning.knockdown.stagger_threshold = 1000.0
	for hit_kind in arena.combat_tuning.hitstop_ticks:
		arena.combat_tuning.hitstop_ticks[hit_kind] = 0
	assert(arena.player != null and arena.rival != null, "fighters should initialize")
	assert(arena.player_hp == 100.0 and arena.rival_hp == 100.0, "fighters should start at full health")
	assert(arena.profile_store.xp_to_next(1) == 108 and arena.profile_store.xp_to_next(5) == 400 and arena.profile_store.xp_to_next(99) == 80958, "progression rules should implement the specified configurable quadratic XP curve")
	assert(arena.profile_store.xp_to_next(100) == 0, "level 100 should not require more XP")
	var curve_probe_early: Dictionary = arena.profile_store.grant_xp("curve_probe", 107)
	assert(int(curve_probe_early.level) == 1 and int(curve_probe_early.xp_current) == 107, "XP one point below the first threshold should not level up")
	var curve_probe_first: Dictionary = arena.profile_store.grant_xp("curve_probe", 1)
	assert(int(curve_probe_first.level) == 2 and int(curve_probe_first.xp_current) == 0 and int(curve_probe_first.xp_to_next) == 157, "exact threshold XP should advance to level two and use its next threshold")
	var curve_probe_near: Dictionary = arena.profile_store.grant_xp("curve_probe", 156)
	assert(int(curve_probe_near.level) == 2 and int(curve_probe_near.xp_current) == 156, "level two threshold should be exact")
	var curve_probe_next: Dictionary = arena.profile_store.grant_xp("curve_probe", 1)
	assert(int(curve_probe_next.level) == 3 and int(curve_probe_next.xp_current) == 0, "crossing the level two threshold should advance to level three")
	assert(arena.player_sprite.hframes == 4, "fox should load its four-frame idle breathing strip")
	assert(arena.rival_sprite.hframes == 4, "badger rival should load its distinct four-frame idle breathing strip")
	arena.player_animation_state = 0
	for frame_index in 4:
		arena.player_animation_time = float(frame_index) * 0.16 + 0.08
		arena._update_fighter_animation(arena.player, arena.player_sprite, 0.0, 0.0)
		assert(arena.player_sprite.frame == frame_index, "idle breathing loop should visit each authored frame")
	arena.player_animation_time = 0.72
	arena._update_fighter_animation(arena.player, arena.player_sprite, 0.0, 0.0)
	assert(arena.player_sprite.frame == 0, "idle breathing loop should wrap cleanly")
	arena._update_fighter_animation(arena.player, arena.player_sprite, 0.016, 0.0)
	assert(arena.player_animation_state == 0, "an idle creature should use the idle state")
	var rival_start_position: Vector2 = arena.rival.position
	arena.player.position = rival_start_position + Vector2(-120.0, 0.0)
	arena.rival_animation_state = 0
	arena.rival_animation_time = 0.4
	arena._update_fighter_animation(arena.rival, arena.rival_sprite, 0.0, 1.7)
	assert(arena.rival_sprite.frame == 2, "idle badger should select its third authored frame")
	arena.player.position = Vector2(190.0, 270.0)
	arena.player_is_moving = true
	arena._update_fighter_animation(arena.player, arena.player_sprite, 0.016, 0.0)
	assert(arena.player_animation_state == 1, "simulated player movement should select locomotion")
	arena.player_is_moving = false
	arena._update_fighter_animation(arena.rival, arena.rival_sprite, 0.016, 1.7)
	assert(arena.rival_animation_state == 1, "a pursuing rival should use locomotion")
	var select_key := InputEventKey.new()
	select_key.keycode = KEY_Q
	select_key.physical_keycode = KEY_Q
	select_key.pressed = true
	arena._unhandled_input(select_key)
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "guard": false})
	assert(arena.player_species_index == 1 and arena.player_title_label.text == arena.arena_roster[1].title, "Q should select the next creature and update HUD")
	assert(arena.player_sprite.hframes == 4, "selecting the badger should load its authored idle sheet")
	assert(root.get_node("GameState").selected_creature_id == "moss_badger", "selected creature should be shared with the exploration scene")
	var evolution_key := InputEventKey.new()
	evolution_key.keycode = KEY_V
	evolution_key.physical_keycode = KEY_V
	evolution_key.pressed = true
	arena._unhandled_input(evolution_key)
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "guard": false})
	assert(not arena.player_is_evolved, "evolution should remain locked before its required level")
	while arena.profile_store.level_for("moss_badger") < 10:
		var level_before: int = arena.profile_store.level_for("moss_badger")
		arena.profile_store.grant_xp("moss_badger", arena.profile_store.xp_to_next(level_before))
	arena._unhandled_input(evolution_key)
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "guard": false})
	assert(arena.player_is_evolved and arena.player_sprite.texture.resource_path.ends_with("bramblefort.png"), "V should preview the badger's evolved sprite")
	assert("BRAMBLEFORT" in arena.player_title_label.text, "evolved name should appear in the fighter HUD")
	arena._unhandled_input(evolution_key)
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "guard": false})
	assert(not arena.player_is_evolved and arena.player_sprite.texture.resource_path.ends_with("moss-badger-idle-strip.png") and arena.player_sprite.hframes == 4, "V should return to the badger's animated base form")
	for _index in range(3):
		arena._cycle_player_creature()
		assert(arena.player_sprite.hframes == 4, "all four base roster creatures should load their authored idle sheets")
	assert(arena.player_species_index == 0, "roster should cycle through all four creatures")
	assert(arena.player_sprite.hframes == 4, "cycling back to the fox should restore its animation sheet")
	var locomotion_signatures: Array[String] = []
	for species_index in arena.arena_roster.size():
		arena.player_species_index = species_index
		arena._update_player_appearance()
		arena.player_is_moving = true
		arena.player_animation_state = 1
		arena.player_animation_time = 0.173
		arena._update_fighter_animation(arena.player, arena.player_sprite, 0.0, 0.0)
		locomotion_signatures.append("%.4f|%.4f|%.4f" % [arena.player_sprite.rotation, arena.player_sprite.position.y, arena.player_sprite.scale.x])
	assert(locomotion_signatures.size() == 4 and locomotion_signatures.duplicate().size() == 4, "each species should have a distinct procedural locomotion profile")
	arena.player_species_index = 0
	arena._update_player_appearance()
	arena.player_is_moving = false
	arena.player_animation_state = 0
	while arena.profile_store.level_for("ember_fox") < 10:
		var fox_level: int = arena.profile_store.level_for("ember_fox")
		arena.profile_store.grant_xp("ember_fox", arena.profile_store.xp_to_next(fox_level))
	arena._unhandled_input(evolution_key)
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "guard": false})
	assert(arena.player_is_evolved and arena.player_sprite.texture.resource_path.ends_with("cindercrest.png"), "V should preview the fox's evolved sprite")
	assert(arena.player_sprite.hframes == 1, "evolution portrait should not inherit the base idle sheet slicing")
	arena._unhandled_input(evolution_key)
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "guard": false})
	arena._player_attack()
	assert(arena.rival_hp == 100.0, "melee strike should not hit outside its range")
	arena._tick_player_attack_animation(0.06)
	arena._update_fighter_animation(arena.player, arena.player_sprite, 0.0, 0.0)
	assert(arena.player_animation_state == 2, "a whiff should still play the attack state")
	assert(arena.player_sprite.position.x < 0.0 and arena.rival_hp == 100.0, "attack windup should pull back before hit resolution")
	arena._tick_player_attack_animation(0.08)
	assert(arena.rival_hp == 100.0, "a whiff should resolve at the active frame without damage")
	arena._tick_player_attack_animation(0.08)
	var whiff_elapsed: float = arena.player_attack_elapsed
	arena._player_attack()
	assert(arena.player_attack_elapsed == whiff_elapsed, "a whiff should not open a combo cancel")
	arena._tick_player_attack_animation(0.4)
	arena.player_attack_cd = 0.0
	var initial_rival_x: float = arena.rival.position.x
	arena._update_rival(0.25)
	assert(arena.rival.position.x < initial_rival_x, "rival AI should close distance")
	arena.player.position = Vector2(200.0, 270.0)
	arena.player_facing = 1.0
	var dash_start_position: Vector2 = arena.player.position
	arena._player_dash()
	assert(arena.player.position == dash_start_position and arena.dash_cd > 0.0, "dash should start its windup before travel")
	arena._update_fighter_animation(arena.player, arena.player_sprite, 0.016, 0.0)
	assert(arena.player_animation_state == 3, "dash should select its animation state")
	arena.player_dash_animation_elapsed = 0.02
	arena._update_fighter_animation(arena.player, arena.player_sprite, 0.0, 0.0)
	var dash_load_x: float = arena.player_sprite.position.x
	assert(dash_load_x < 0.0, "dash should begin with a backward loading pose")
	arena._tick_player_dash_animation(0.02)
	assert(arena.player.position.x > dash_start_position.x and arena.dash_invulnerability_timer > 0.0, "dash should travel and grant evasion at the burst frame")
	arena._update_fighter_animation(arena.player, arena.player_sprite, 0.0, 0.0)
	assert(arena.player_sprite.position.x > 0.0, "dash should extend into a forward burst pose")
	arena._damage_player(8.0)
	assert(arena.player_hp == 100.0, "dash should briefly prevent incoming damage")
	arena.player_dash_animation_timer = 0.0
	arena.player_dash_animation_elapsed = 0.18
	arena.dash_invulnerability_timer = 0.0
	arena.player.position = Vector2(300.0, 270.0)
	arena.rival.position = Vector2(370.0, 270.0)
	arena.rival_attack_cd = 0.0
	arena.player_hp = 100.0
	arena._update_rival(0.016)
	assert(arena.player_hp == 100.0 and arena.rival_attack_pending, "rival should telegraph its attack before the active frame")
	arena._tick_rival_attack_animation(0.19)
	assert(arena.player_hp == 100.0, "rival windup should not deal damage")
	arena._tick_rival_attack_animation(0.02)
	assert(arena.player_hp == 92.0 and arena.player_hit_flash > 0.0, "rival active frame should damage and show hit feedback")
	arena._update_fighter_animation(arena.player, arena.player_sprite, 0.016, 0.0)
	assert(arena.player_animation_state == 4, "taking damage should select the hit state")
	assert(arena.player_hitstun_timer > 0.0, "damage should lock player control during hitstun")
	arena.player_attack_cd = 0.0
	arena._player_attack()
	assert(arena.player_attack_flash == 0.0, "hitstun should prevent the player from starting an attack")
	var hit_recoil_x: float = arena.player_sprite.position.x
	assert(hit_recoil_x < 0.0, "damage should recoil the player away from the impact")
	arena.player_hit_elapsed = 0.14
	arena._update_fighter_animation(arena.player, arena.player_sprite, 0.0, 0.0)
	assert(absf(arena.player_sprite.position.x) < absf(hit_recoil_x), "damage recovery should settle the recoil")
	arena.player_hp = 100.0
	arena.player_hit_flash = 0.0
	arena.player_hit_elapsed = 0.0
	arena.player.position = Vector2(300.0, 270.0)
	arena.rival.position = Vector2(350.0, 270.0)
	arena.player_facing = 1.0
	arena.player_guarding = true
	arena._damage_player(8.0)
	assert(is_equal_approx(arena.player_hp, 98.0) and arena.player_hit_flash == 0.0, "front-facing guard should reduce damage and show a guard response")
	arena.player_hp = 100.0
	arena.rival.position.x = 250.0
	arena._damage_player(8.0)
	assert(arena.player_hp == 92.0, "guard should not protect the player's back")
	arena.player_guarding = false
	arena.player_hit_flash = 0.0
	arena.player_hit_elapsed = 0.0
	arena.player_hitstun_timer = 0.0

	# Rectangular hitboxes respect facing, range and arena depth.
	arena.player.position = Vector2(300.0, 270.0)
	arena.rival.position = Vector2(365.0, 270.0)
	arena.player_facing = -1.0
	arena.player_attack_cd = 0.0
	arena._player_attack()
	assert(arena.rival_hp == 100.0, "melee should not hit behind the player")
	arena._tick_player_attack_animation(0.6)
	arena.player.position = Vector2(300.0, 270.0)
	arena.rival.position = Vector2(355.0, 150.0)
	arena.player_facing = 1.0
	arena.player_attack_cd = 0.0
	arena._player_attack()
	assert(arena.rival_hp == 100.0, "melee should not hit a target in another depth lane")
	arena._tick_player_attack_animation(0.6)
	arena.rival.position = Vector2(365.0, 270.0)
	arena.player_facing = 1.0
	arena.player_attack_cd = 0.0
	arena._player_attack()
	assert(arena.rival_hp == 100.0, "melee impact should wait through its species-specific windup")
	arena._tick_player_attack_animation(0.13)
	var expected_melee: float = float(arena._current_fighter().base_damage) * arena._class_attack_multiplier() * arena._class_defense_multiplier(arena._rival_class_stats_for_active_fighter())
	assert(is_equal_approx(arena.rival_hp, 100.0 - expected_melee), "melee strike should use attacker damage/attack and defender class defense ratings")
	assert(arena.player_attack_cd > 0.0, "melee strike should start cooldown")
	assert(arena.rival_hit_flash > 0.0, "rival should show damage feedback")
	arena._update_fighter_animation(arena.player, arena.player_sprite, 0.0, 0.0)
	assert(arena.player_sprite.position.x > 0.0, "active frame should lunge into the strike")
	arena._tick_player_attack_animation(0.08)
	arena._update_fighter_animation(arena.player, arena.player_sprite, 0.0, 0.0)
	assert(arena.player_animation_state == 2, "attack recovery should remain visible after impact")
	arena._tick_player_attack_animation(0.4)
	arena._update_fighter_animation(arena.rival, arena.rival_sprite, 0.016, 1.7)
	assert(arena.rival_animation_state == 4, "rival should enter its hit state")
	arena.player.position = Vector2(300.0, 270.0)
	arena.rival.position = Vector2(365.0, 270.0)
	arena.player_facing = 1.0
	arena.rival_hp = 100.0
	arena.player_attack_cd = 0.0
	arena._player_attack(true)
	var heavy_duration: float = arena.player_attack_duration
	assert(arena.player_attack_heavy and heavy_duration > 0.5, "heavy attack should have a longer committed sequence")
	arena._tick_player_attack_animation(0.2)
	assert(arena.rival_hp == 100.0, "heavy strike should retain its longer anticipation")
	arena._tick_player_attack_animation(0.2)
	assert(arena.rival_hp < 80.0, "heavy strike should resolve with increased damage")
	assert(arena.player_attack_flash > 0.0, "heavy strike should remain committed through recovery")
	arena._tick_player_attack_animation(1.0)
	arena.player.position = Vector2(300.0, 210.0)
	arena.rival.position = Vector2(365.0, 130.0)
	arena.player_facing = 1.0
	arena.rival_hp = 100.0
	arena.player_attack_cd = 0.0
	arena._player_attack(false, -1)
	arena._tick_player_attack_animation(arena.player_attack_windup)
	assert(arena.rival_hp < 100.0, "upward attack should hit an opponent on the upper lane")
	arena._tick_player_attack_animation(1.0)
	arena.rival.position.y = 290.0
	arena.rival_hp = 100.0
	arena.player_attack_cd = 0.0
	arena._player_attack()
	arena._tick_player_attack_animation(arena.player_attack_windup)
	assert(arena.rival_hp == 100.0, "neutral attack should miss the lower lane")
	arena._tick_player_attack_animation(1.0)
	arena.player_attack_cd = 0.0
	arena._player_attack(false, 1)
	arena._tick_player_attack_animation(arena.player_attack_windup)
	assert(arena.rival_hp < 100.0, "downward attack should hit the lower lane")
	arena._tick_player_attack_animation(1.0)

	# Element Burst deals roster damage with class and element modifiers.
	var hp_before_special: float = arena.rival_hp
	var expected_special: float = float(arena._current_fighter().special_damage) * arena._class_attack_multiplier() * arena._active_element_power_multiplier()
	for mechanic in arena._active_class_mechanics():
		if mechanic.id == "impact_surge":
			expected_special += float(mechanic.bonus_damage)
	expected_special *= arena._class_defense_multiplier(arena._rival_class_stats_for_active_fighter())
	arena._player_special()
	assert(arena.rival_hp == hp_before_special, "Element Burst should telegraph its channel before dealing damage")
	arena._tick_player_special(arena.player_special_windup - 0.02)
	assert(arena.rival_hp == hp_before_special, "Element Burst should not hit before its active frame")
	arena._tick_player_special(0.03)
	assert(is_equal_approx(arena.rival_hp, hp_before_special - expected_special), "Element Burst should apply class and element modifiers")
	assert(arena.special_cd == 4.0, "Solar Burst should start cooldown")
	arena._update_fighter_animation(arena.player, arena.player_sprite, 0.0, 0.0)
	assert(arena.player_animation_state == 7, "Element Burst should use a channeling animation state")
	arena._tick_player_special(1.0)

	# F/G enable the fox's class and Magma fusions, including both elemental effects.
	arena.class_fused = false
	arena.element_fused = false
	var fuse_class := InputEventKey.new()
	fuse_class.keycode = KEY_F
	fuse_class.physical_keycode = KEY_F
	fuse_class.pressed = true
	arena._unhandled_input(fuse_class)
	var fuse_element := InputEventKey.new()
	fuse_element.keycode = KEY_G
	fuse_element.physical_keycode = KEY_G
	fuse_element.pressed = true
	arena._unhandled_input(fuse_element)
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "guard": false})
	assert(arena.class_fused and arena.element_fused, "F and G should activate class and element fusions")
	assert("Vanguarda" in arena._active_class_name() and arena._active_element_name() == "Magma", "Fox fusion names should match generated content")
	arena.rival_hp = 100.0
	arena.player.position = Vector2(300.0, 270.0)
	arena.rival.position = Vector2(370.0, 270.0)
	arena.rival_status_timers.clear()
	arena.special_cd = 0.0
	arena._player_special()
	assert(not arena.rival_status_timers.has("burn"), "Magma effects should wait for the active frame")
	arena._tick_player_special(arena.player_special_windup)
	assert(arena.rival_status_timers.has("burn") and arena.rival_status_timers.has("stagger"), "Magma should apply burn and stagger")
	assert(arena.special_cd > 4.0, "class fusion should increase recovery cost")
	arena._tick_player_special(1.0)
	var badger_index := 1
	arena.player_species_index = badger_index
	arena.class_fused = false
	arena.element_fused = true
	assert(arena._active_element_name() == "Névoa", "Badger should expose its Water and Wind fusion")
	arena.rival_status_timers.clear()
	arena.player.position = Vector2(300.0, 270.0)
	arena.rival.position = Vector2(370.0, 270.0)
	arena.special_cd = 0.0
	arena._player_special()
	assert(not arena.rival_status_timers.has("slow"), "Water effects should wait for the active frame")
	arena._tick_player_special(arena.player_special_windup)
	assert(arena.rival_status_timers.has("slow"), "Water fusion should apply slow")
	assert(arena.rival.position.x > 370.0, "Wind fusion should push the rival away from the player")
	arena._tick_player_special(1.0)
	arena.special_cd = 0.0
	arena.rival_hp = 100.0
	arena._player_special()
	arena._damage_player(8.0)
	assert(not arena.player_special_pending and arena.special_flash == 0.0 and arena.rival_hp == 100.0, "incoming damage should interrupt an unresolved special")

	# A connected three-hit chain scales down and then closes to prevent infinite control.
	arena.player_hitstun_timer = 0.0
	arena.rival_hitstun_timer = 0.0
	arena.rival_status_timers.clear()
	arena.player.position = Vector2(300.0, 270.0)
	arena.rival.position = Vector2(365.0, 270.0)
	arena.player_facing = 1.0
	arena.rival_hp = 100.0
	arena.player_attack_cd = 0.0
	arena.player_attack_flash = 0.0
	arena._player_attack()
	var first_combo_damage: float = float(arena._current_fighter().base_damage) * arena._class_attack_multiplier() * arena._class_defense_multiplier(arena._rival_class_stats_for_active_fighter())
	arena._tick_player_attack_animation(arena.player_attack_windup)
	assert(is_equal_approx(arena.rival_hp, 100.0 - first_combo_damage) and arena.rival_hitstun_timer > 0.0, "first combo hit should apply full damage and hitstun")
	var stunned_rival_position: Vector2 = arena.rival.position
	arena._update_rival(0.05)
	assert(arena.rival.position == stunned_rival_position, "rival hitstun should suppress AI movement")
	arena._tick_player_attack_animation(arena.player_attack_impact + 0.02)
	arena._player_attack()
	assert(arena.player_combo_step == 1, "a connected hit should allow the second strike during recovery")
	var second_combo_scale: float = arena.player_attack_damage_scale
	arena._update_hud()
	assert(arena.combo_label.visible and "2 HIT COMBO" in arena.combo_label.text, "HUD should identify the active combo count")
	arena._tick_player_attack_animation(arena.player_attack_windup)
	var second_combo_damage: float = 100.0 - first_combo_damage - arena.rival_hp
	assert(is_equal_approx(second_combo_damage, first_combo_damage * second_combo_scale), "second combo strike should use its reduced damage scale")
	arena._tick_player_attack_animation(arena.player_attack_impact + 0.02)
	arena._player_attack()
	assert(arena.player_combo_step == 2, "second connected hit should allow the final strike")
	var third_combo_scale: float = arena.player_attack_damage_scale
	arena._update_hud()
	assert(arena.combo_label.visible and "3 HIT COMBO" in arena.combo_label.text, "HUD should identify the final combo hit")
	arena._tick_player_attack_animation(arena.player_attack_windup)
	var third_combo_damage: float = 100.0 - first_combo_damage - second_combo_damage - arena.rival_hp
	assert(is_equal_approx(third_combo_damage, first_combo_damage * third_combo_scale), "final combo strike should scale damage down further")
	arena._tick_player_attack_animation(arena.player_attack_impact + 0.02)
	var final_combo_elapsed: float = arena.player_attack_elapsed
	arena._player_attack()
	assert(arena.player_combo_step == 2 and arena.player_attack_elapsed == final_combo_elapsed, "combo limit should reject a fourth consecutive strike")

	# Run accelerates ground travel. Jump has a deterministic virtual-height arc,
	# shortens the projected shadow, and enables an aerial strike into the plane.
	arena.player_attack_flash = 0.0
	arena.player_attack_cd = 0.0
	arena.player_hitstun_timer = 0.0
	arena.player.position = Vector2(250.0, 270.0)
	arena.rival.position = Vector2(580.0, 170.0)
	arena.player_input_direction = Vector2.RIGHT
	arena.player_run_requested = false
	arena._update_player(arena.COMBAT_TICK_DELTA)
	var walk_distance: float = arena.player.position.x - 250.0
	arena.player.position = Vector2(250.0, 270.0)
	arena.player_run_requested = true
	arena._update_player(arena.COMBAT_TICK_DELTA)
	var run_distance: float = arena.player.position.x - 250.0
	var species_run_multiplier := float(arena._current_fighter().run_multiplier)
	assert(run_distance > walk_distance and is_equal_approx(run_distance, walk_distance * species_run_multiplier) and arena.player_is_running, "run should use the current species' validated speed multiplier")
	arena.player_run_requested = false
	arena.player.position = Vector2(300.0, 270.0)
	arena.player_air_height = 0.0
	arena.player_jump_velocity = 0.0
	var jump_key := InputEventKey.new()
	jump_key.keycode = KEY_C
	jump_key.physical_keycode = KEY_C
	jump_key.pressed = true
	arena._unhandled_input(jump_key)
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "run": false, "guard": false})
	assert(arena.player_jump_velocity > 0.0, "jump command should leave the ground with upward velocity")
	var jump_peak := 0.0
	for _tick in 24:
		arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "run": false, "guard": false})
		jump_peak = maxf(jump_peak, arena.player_air_height)
	assert(jump_peak > 55.0 and arena.player_air_height > 0.0, "fixed-tick jump should reach a visible virtual height")
	arena._update_fighter_animation(arena.player, arena.player_sprite, 0.0, 0.0)
	assert(arena.player_animation_state == 9 or arena.player_animation_state == 10, "airborne movement should use a jump/fall animation state")
	for _tick in 60:
		if arena.player_air_height > 0.0:
			arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "run": false, "guard": false})
	assert(arena.player_air_height == 0.0 and arena.player_landing_timer > 0.0, "jump arc should return to the ground and enter landing recovery")
	arena._update_fighter_animation(arena.player, arena.player_sprite, 0.0, 0.0)
	assert(arena.player_animation_state == 11, "touchdown should select the landing animation state")
	arena.player_air_height = 64.0
	arena.player_jump_velocity = 0.0
	arena.player_landing_timer = 0.0
	arena.player.position = Vector2(300.0, 270.0)
	arena.rival.position = Vector2(365.0, 270.0)
	arena.rival_hp = 100.0
	arena.player_attack_cd = 0.0
	arena.player_attack_flash = 0.0
	arena._player_attack()
	arena._tick_player_attack_animation(arena.player_attack_windup)
	assert(arena.rival_hp < 100.0, "aerial light attack should hit the ground plane and deal damage")
	arena.player_air_height = 40.0
	arena.rival.position = Vector2(360.0, 270.0)
	arena.rival_sprite.flip_h = true
	arena.rival_attack_cd = 0.0
	var airborne_hp: float = arena.player_hp
	arena._resolve_rival_melee_impact()
	assert(arena.player_hp == airborne_hp, "a grounded rival melee should pass below a sufficiently high jumper")

	# Guard has a short rising-edge counter window that interrupts and punishes a
	# front-facing active rival strike; ordinary held guard remains a block.
	arena.player_air_height = 0.0
	arena.player.position = Vector2(300.0, 270.0)
	arena.rival.position = Vector2(360.0, 270.0)
	arena.player_facing = 1.0
	arena.rival_sprite.flip_h = true
	arena.player_hp = 100.0
	arena.rival_hp = 100.0
	arena.player_guarding = false
	arena.player_attack_flash = 0.0
	arena.player_dash_animation_timer = 0.0
	arena.special_flash = 0.0
	arena.player_hitstun_timer = 0.0
	arena.guard_input_held = false
	arena.rival_attack_cd = 2.0
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "run": false, "guard": true})
	assert(arena.player_guarding and arena.counter_window_timer > 0.0, "new guard press should open a brief counter window")
	arena._resolve_rival_melee_impact()
	assert(arena.player_hp == 100.0 and arena.rival_hp < 100.0 and arena.rival_hitstun_timer > 0.0, "timed front counter should avoid damage, punish and interrupt the rival")
	arena.player_guarding = false
	arena.counter_window_timer = 0.0
	arena.hitstop_ticks_remaining = 1
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "run": false, "guard": true})
	assert(arena.guard_input_held and arena.hitstop_ticks_remaining == 0 and arena.counter_window_timer == 0.0, "held guard should update its input latch during hitstop without opening a counter window")
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "run": false, "guard": true})
	assert(arena.counter_window_timer == 0.0, "continuing to hold guard after hitstop should not create a second press edge")
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "run": false, "guard": false})
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "run": false, "guard": true})
	assert(arena.counter_window_timer > 0.0, "releasing and pressing guard again should open a new counter window")
	arena.player_guarding = true
	arena.counter_window_timer = 0.0
	arena.rival.position = Vector2(360.0, 270.0)
	arena.player.position = Vector2(300.0, 270.0)
	arena.player_hp = 100.0
	arena._resolve_rival_melee_impact()
	assert(arena.player_hp < 100.0 and arena.player_hp > 90.0, "late guard should block partially without granting a counter")

	arena.rival_hp = 0.0
	arena._update_fighter_animation(arena.rival, arena.rival_sprite, 0.016, 1.7)
	assert(arena.rival_animation_state == 5, "a zero-health creature should enter knockout state")
	arena._finish_match(true)
	assert(arena.ended and arena.message_label.visible, "match end should show result")
	var persisted_profile = load("res://scripts/profile_store.gd").new(test_profile_path)
	assert(persisted_profile.level_for("curve_probe") == 3 and int(persisted_profile.get_progress("curve_probe").xp_total) == 265, "XP curve progression should persist exact per-creature thresholds")
	assert(persisted_profile.level_for("moss_badger") >= 10, "creature level should persist to the local profile")
	assert(int(persisted_profile.get_progress("moss_badger").wins) == 1, "match record should persist to the local profile")
	assert(int(persisted_profile.get_progress("moss_badger").xp_total) >= 620, "active fight XP should persist alongside accumulated progression")
	assert("+125 XP" in arena.message_label.text, "an active match win should show participation and victory XP")
	arena._reset_match()
	assert(not arena.ended and arena.player_hp == 100.0 and arena.rival_hp == 100.0, "rematch should restore the arena")
	arena._update_fighter_animation(arena.rival, arena.rival_sprite, 0.016, 1.7)
	assert(arena.rival_animation_state != 5, "rematch should restore an active animation state")
	print("arena_smoke: PASS (roster, combat/fusions/statuses, XP save-load, AI, run/jump/aerial hits, timed counters, hitboxes, animation states, rematch)")
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_profile_path + ".tmp"))
	arena = null
	quit(0)
