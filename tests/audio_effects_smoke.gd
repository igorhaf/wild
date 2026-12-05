extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var settings: Node = root.get_node("AudioSettings")
	settings.cue_history.clear()
	settings.toggle_panel()
	assert(_has_cue(settings, "ui_confirm.wav", "UI"), "opening the settings overlay should play a UI confirm")
	settings.toggle_panel()
	assert(_has_cue(settings, "ui_cancel.wav", "UI"), "closing the settings overlay should play a UI cancel")
	settings.play_ambience_track("res://assets/audio/ambience_water.wav", -17.0)
	assert(settings._current_ambience_path.ends_with("ambience_water.wav"), "water ambience should be selectable independently")
	settings.stop_ambience_track()
	assert(settings._current_ambience_path.is_empty(), "stopping an environment should clear its active loop")

	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://audio_effects_smoke_profile.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	arena.profile_path = profile_path
	root.add_child(arena)
	await process_frame
	arena._player_attack()
	assert(settings.last_cue_path.ends_with("attack_swipe.wav") and settings.last_cue_bus == "SFX", "valid attack should play an attack cue")
	arena.player_attack_flash = 0.0
	arena._simulate_tick(arena.COMBAT_TICK_DELTA, {"move": Vector2.ZERO, "guard": true})
	assert(settings.last_cue_path.ends_with("guard_deflect.wav"), "entering guard should play a defense cue")
	arena.player_guarding = false
	arena.player_attack_flash = 0.0
	arena.dash_cd = 0.0
	arena._player_dash()
	assert(settings.last_cue_path.ends_with("dodge_whoosh.wav"), "valid dash should play a dodge cue")
	arena.player_dash_animation_timer = 0.0
	arena.dash_cd = 0.0
	arena.player_input_direction = Vector2.UP
	arena._player_dash()
	assert(settings.last_cue_path.ends_with("dodge_up.wav"), "upward dodge should play its cue")
	arena.player_dash_animation_timer = 0.0
	arena.dash_cd = 0.0
	arena.player_input_direction = Vector2.DOWN
	arena._player_dash()
	assert(settings.last_cue_path.ends_with("dodge_down.wav"), "downward dodge should play its cue")
	arena.player_input_direction = Vector2.ZERO
	arena.player_dash_animation_timer = 0.0
	arena.dash_cd = 0.0
	arena._player_special()
	assert(settings.last_cue_path.ends_with("power_charge.wav"), "valid special should play a power cue")
	arena._resolve_player_special_impact()
	assert(settings.last_cue_path.ends_with("element_fire_cast.wav"), "fire special impact should play its elemental cue")
	for element_id in ["fire", "water", "earth", "wind", "ice", "electricity", "light", "shadow", "nature", "metal", "spirit", "gravity"]:
		var expected_element_cue := "element_%s_cast.wav" % element_id
		assert(arena._element_cast_cue_file(element_id) == expected_element_cue, "each element should map to its authored cue")
		arena._play_cue(expected_element_cue, -9.0)
		assert(settings.last_cue_path.ends_with(expected_element_cue), "each element cue should be routed through SFX")
	arena.special_flash = 0.0
	arena.player_special_pending = false
	arena.combat_commands.append({"action": "toggle_class_fusion"})
	arena._consume_combat_commands()
	assert(settings.last_cue_path.ends_with("fusion_class.wav"), "activating class fusion should play its cue")
	arena.combat_commands.append({"action": "toggle_element_fusion"})
	arena._consume_combat_commands()
	assert(settings.last_cue_path.ends_with("fusion_element.wav"), "activating element fusion should play its cue")
	arena._perform_counterattack()
	assert(settings.last_cue_path.ends_with("counter_bloom.wav"), "timed counter should play its defense cue")
	var fighter_id := str(arena._current_fighter().id)
	var evolution: Dictionary = arena.evolution_catalog[str(arena._current_fighter().evolution_id)]
	while arena.profile_store.level_for(fighter_id) < int(evolution.level):
		var level: int = arena.profile_store.level_for(fighter_id)
		arena.profile_store.grant_xp(fighter_id, arena.profile_store.xp_to_next(level))
	arena.player_attack_flash = 0.0
	arena.player_dash_animation_timer = 0.0
	arena.special_flash = 0.0
	arena.player_guarding = false
	arena._toggle_evolution_form()
	assert(settings.last_cue_path.ends_with("evolution_call.wav"), "unlocked evolution should play an evolution cue")
	arena._finish_match(false)
	assert(_has_cue(settings, "defeat_chime.wav", "SFX"), "loss should play a defeat cue")
	assert(_has_cue(settings, "vocal_%s.wav" % fighter_id, "SFX"), "the creature should vocalize at the result")
	arena.ended = false
	arena._finish_match(true)
	assert(_has_cue(settings, "victory_chime.wav", "SFX"), "win should play a victory cue")
	assert(settings.cue_history.size() <= 128, "cue history should remain bounded")
	print("audio_effects_smoke: PASS (UI, attack, defense, dodge, power, element, fusion, evolution, victory/defeat and species vocalization)")
	for player in arena.find_children("*", "AudioStreamPlayer", true, false):
		player.stop()
		player.stream = null
	arena.free()
	settings.stop_music_track()
	settings.stop_ambience_track()
	for child in settings.get_children():
		if child is AudioStreamPlayer and child != settings._music_player and child != settings._ambience_player:
			child.stop()
			child.stream = null
			child.free()
	var overlay: CanvasLayer = settings.get("_panel")
	if is_instance_valid(overlay):
		overlay.free()
	settings.set("_panel", null)
	await process_frame
	await create_timer(0.75).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	quit(0)


func _has_cue(settings: Node, suffix: String, bus: String) -> bool:
	for cue in settings.cue_history:
		if str(cue.path).ends_with(suffix) and str(cue.bus) == bus:
			return true
	return false
