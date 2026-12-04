extends Node

const CONFIG_PATH := "user://anima_wilds_controls.cfg"
const ACTIONS := [
	"move_left", "move_right", "move_up", "move_down", "run", "jump", "light", "heavy", "special", "dash", "guard",
	"cycle_creature", "toggle_class_fusion", "toggle_element_fusion", "toggle_evolution", "exploration", "rematch"
]
const ACTION_LABELS := {
	"move_left": "Move left", "move_right": "Move right", "move_up": "Move up", "move_down": "Move down",
	"run": "Run", "jump": "Jump", "light": "Light attack", "heavy": "Heavy attack", "special": "Element Burst", "dash": "Dash / dodge",
	"guard": "Guard", "cycle_creature": "Next creature", "toggle_class_fusion": "Class fusion",
	"toggle_element_fusion": "Element fusion", "toggle_evolution": "Evolution", "exploration": "Exploration", "rematch": "Rematch"
}

var _defaults: Dictionary = {}


func _ready() -> void:
	_build_defaults()
	for action in ACTIONS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	var config := ConfigFile.new()
	if config.load(CONFIG_PATH) == OK:
		for action in ACTIONS:
			if config.has_section_key("bindings", action):
				var records: Variant = config.get_value("bindings", action, [])
				var events: Array[InputEvent] = []
				for record in records:
					var event := _event_from_data(record)
					if event != null:
						events.append(event)
				if not events.is_empty():
					_set_action_events(action, events)
	for action in ACTIONS:
		if InputMap.action_get_events(action).is_empty():
			_set_action_events(action, _copy_events(_defaults[action]))


func all_actions() -> Array[String]:
	var result: Array[String] = []
	for action in ACTIONS:
		result.append(action)
	return result


func label_for(action: String) -> String:
	return str(ACTION_LABELS.get(action, action))


func binding_summary(action: String) -> String:
	var labels: Array[String] = []
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			labels.append(event.as_text().replace(" - Physical", "").replace(" (Physical)", ""))
		elif event is InputEventJoypadButton:
			labels.append("Pad %d" % event.button_index)
		elif event is InputEventJoypadMotion:
			labels.append("Axis %d %s" % [event.axis, "−" if event.axis_value < 0.0 else "+"])
	return " / ".join(labels) if not labels.is_empty() else "Unbound"


func remap_action(action: String, event: InputEvent) -> bool:
	if not ACTIONS.has(action) or not _is_supported_binding(event):
		return false
	var candidate := event.duplicate() as InputEvent
	candidate.device = -1
	if candidate is InputEventKey:
		candidate.pressed = false
		candidate.echo = false
	elif candidate is InputEventJoypadButton:
		candidate.pressed = false
	for other_action in ACTIONS:
		if other_action != action and InputMap.event_is_action(candidate, other_action):
			return false
	var preserve: Array[InputEvent] = []
	var candidate_is_gamepad := candidate is InputEventJoypadButton or candidate is InputEventJoypadMotion
	for existing in InputMap.action_get_events(action):
		var existing_is_gamepad := existing is InputEventJoypadButton or existing is InputEventJoypadMotion
		if existing_is_gamepad != candidate_is_gamepad:
			preserve.append(existing.duplicate() as InputEvent)
	preserve.append(candidate)
	_set_action_events(action, preserve)
	_save_bindings()
	return true


func reset_defaults() -> void:
	for action in ACTIONS:
		_set_action_events(action, _copy_events(_defaults[action]))
	_save_bindings()


func _set_action_events(action: String, events: Array[InputEvent]) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	InputMap.action_erase_events(action)
	for event in events:
		InputMap.action_add_event(action, event)


func _save_bindings() -> void:
	var config := ConfigFile.new()
	for action in ACTIONS:
		var records: Array[Dictionary] = []
		for event in InputMap.action_get_events(action):
			records.append(_event_to_data(event))
		config.set_value("bindings", action, records)
	config.save(CONFIG_PATH)


func _event_to_data(event: InputEvent) -> Dictionary:
	if event is InputEventKey:
		return {"type": "key", "keycode": event.keycode, "physical_keycode": event.physical_keycode, "unicode": event.unicode}
	if event is InputEventJoypadButton:
		return {"type": "button", "button_index": event.button_index}
	if event is InputEventJoypadMotion:
		return {"type": "axis", "axis": event.axis, "axis_value": event.axis_value}
	return {}


func _event_from_data(data: Variant) -> InputEvent:
	if not data is Dictionary:
		return null
	match str(data.get("type", "")):
		"key":
			var key := InputEventKey.new()
			key.keycode = int(data.get("keycode", 0))
			key.physical_keycode = int(data.get("physical_keycode", 0))
			key.unicode = int(data.get("unicode", 0))
			key.device = -1
			return key
		"button":
			var button := InputEventJoypadButton.new()
			button.button_index = int(data.get("button_index", -1)) as JoyButton
			button.device = -1
			return button if button.button_index >= 0 else null
		"axis":
			var motion := InputEventJoypadMotion.new()
			motion.axis = int(data.get("axis", -1)) as JoyAxis
			motion.axis_value = float(data.get("axis_value", 1.0))
			motion.device = -1
			return motion if motion.axis >= 0 else null
	return null


func _is_supported_binding(event: InputEvent) -> bool:
	if event is InputEventKey:
		return event.keycode != KEY_ESCAPE and event.keycode != KEY_NONE and event.keycode != KEY_ENTER and event.keycode != KEY_KP_ENTER
	return event is InputEventJoypadButton or event is InputEventJoypadMotion


func _copy_events(source: Array) -> Array[InputEvent]:
	var result: Array[InputEvent] = []
	for event in source:
		result.append(event.duplicate() as InputEvent)
	return result


func _key(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.device = -1
	return event


func _button(code: JoyButton) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = code
	event.device = -1
	return event


func _axis(code: JoyAxis, value: float) -> InputEventJoypadMotion:
	var event := InputEventJoypadMotion.new()
	event.axis = code
	event.axis_value = value
	event.device = -1
	return event


func _build_defaults() -> void:
	_defaults = {
		"move_left": [_key(KEY_A), _key(KEY_LEFT), _axis(JOY_AXIS_LEFT_X, -1.0), _button(JOY_BUTTON_DPAD_LEFT)],
		"move_right": [_key(KEY_D), _key(KEY_RIGHT), _axis(JOY_AXIS_LEFT_X, 1.0), _button(JOY_BUTTON_DPAD_RIGHT)],
		"move_up": [_key(KEY_W), _key(KEY_UP), _axis(JOY_AXIS_LEFT_Y, -1.0), _button(JOY_BUTTON_DPAD_UP)],
		"move_down": [_key(KEY_S), _key(KEY_DOWN), _axis(JOY_AXIS_LEFT_Y, 1.0), _button(JOY_BUTTON_DPAD_DOWN)],
		"run": [_key(KEY_Z), _axis(JOY_AXIS_TRIGGER_LEFT, 1.0)],
		"jump": [_key(KEY_C), _axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)],
		"light": [_key(KEY_SPACE), _button(JOY_BUTTON_A)],
		"heavy": [_key(KEY_ALT), _button(JOY_BUTTON_X)],
		"special": [_key(KEY_E), _button(JOY_BUTTON_Y)],
		"dash": [_key(KEY_SHIFT), _button(JOY_BUTTON_B)],
		"guard": [_key(KEY_CTRL), _button(JOY_BUTTON_RIGHT_SHOULDER)],
		"cycle_creature": [_key(KEY_Q), _button(JOY_BUTTON_LEFT_SHOULDER)],
		"toggle_class_fusion": [_key(KEY_F), _button(JOY_BUTTON_LEFT_STICK)],
		"toggle_element_fusion": [_key(KEY_G), _button(JOY_BUTTON_RIGHT_STICK)],
		"toggle_evolution": [_key(KEY_V), _button(JOY_BUTTON_BACK)],
		"exploration": [_key(KEY_T), _button(JOY_BUTTON_MISC1)],
		"rematch": [_key(KEY_ENTER), _button(JOY_BUTTON_START)]
	}
