extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var settings: Node = root.get_node("ControlSettings")
	assert(settings.all_actions().size() == 15, "all gameplay and scene actions should be registered for remapping")
	for action in settings.all_actions():
		assert(not InputMap.action_get_events(action).is_empty(), "%s should have keyboard or gamepad defaults" % action)
	assert(_has_gamepad_event("light"), "light attack should have a gamepad default")
	Input.action_press("move_right")
	Input.action_press("move_up")
	var movement := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	Input.action_release("move_right")
	Input.action_release("move_up")
	assert(movement.is_equal_approx(Vector2(1.0, -1.0).normalized()), "movement snapshot should combine remappable digital actions")
	var new_key := InputEventKey.new()
	new_key.keycode = KEY_P
	new_key.physical_keycode = KEY_P
	assert(settings.remap_action("light", new_key), "keyboard binding should be replaceable")
	assert(settings.binding_summary("light").contains("P") and _has_gamepad_event("light"), "keyboard remap should preserve the independent gamepad binding")
	var config := ConfigFile.new()
	assert(config.load(settings.CONFIG_PATH) == OK, "remapped bindings should persist to the user configuration")
	assert(config.has_section_key("bindings", "light"), "persistent controls file should contain action data")
	var gamepad := InputEventJoypadMotion.new()
	gamepad.axis = JOY_AXIS_TRIGGER_RIGHT
	gamepad.axis_value = 1.0
	gamepad.device = -1
	assert(settings.remap_action("light", gamepad), "gamepad binding should be independently replaceable")
	assert(settings.binding_summary("light").contains("P") and _has_gamepad_event("light"), "gamepad remap should preserve keyboard binding")
	var conflicting_key := InputEventKey.new()
	conflicting_key.keycode = KEY_E
	conflicting_key.physical_keycode = KEY_E
	assert(not settings.remap_action("light", conflicting_key), "a binding already assigned to another action should be rejected")
	settings.reset_defaults()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(settings.CONFIG_PATH))
	var arena = load("res://scenes/arena.tscn").instantiate()
	var profile_path := "user://control_settings_smoke_profile.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	arena.profile_path = profile_path
	root.add_child(arena)
	await process_frame
	assert(arena.controls_panel != null and not arena.controls_panel.visible, "arena should expose a closed remapping panel")
	arena._toggle_controls_panel()
	var paused_tick: int = arena.simulation_tick
	arena._physics_process(arena.COMBAT_TICK_DELTA)
	assert(arena.simulation_tick == paused_tick, "combat should pause while the player remaps controls")
	arena._begin_remap("light")
	new_key.pressed = true
	arena._input(new_key)
	assert(arena.remap_action_pending.is_empty() and settings.binding_summary("light").contains("P"), "remapping panel should capture and apply the next keyboard input")
	arena._toggle_controls_panel()
	arena._unhandled_input(new_key)
	assert(arena.combat_commands.size() == 1 and arena.combat_commands[0].action == "light", "the remapped input should route into the simulation command queue")
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile_path + ".tmp"))
	settings.reset_defaults()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(settings.CONFIG_PATH))
	print("control_settings_smoke: PASS (15 actions, keyboard/gamepad defaults, independent remap, persistence, paused UI and routed input)")
	quit(0)


func _has_gamepad_event(action: String) -> bool:
	for event in InputMap.action_get_events(action):
		if event is InputEventJoypadButton or event is InputEventJoypadMotion:
			return true
	return false
