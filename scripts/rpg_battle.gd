extends RefCounted

const ROSTER_PATH := "res://content/arena_roster.json"
const RULES_PATH := "res://content/rpg_rules.json"
const MAX_TEAM_SIZE := 4

var rules: Dictionary = {}
var roster: Dictionary = {}
var seed_value: int
var round_number := 0
var initiative: Array[String] = []
var turn_index := 0
var combatants: Dictionary = {}
var history: Array[Dictionary] = []
var result: Dictionary = {"finished": false, "winner": "", "reason": ""}


func _init(seed: int = 1) -> void:
	seed_value = seed
	var rules_file := FileAccess.open(RULES_PATH, FileAccess.READ)
	var roster_file := FileAccess.open(ROSTER_PATH, FileAccess.READ)
	assert(rules_file != null and roster_file != null, "RPG battle requires authored rule and roster catalogs")
	var parsed_rules: Variant = JSON.parse_string(rules_file.get_as_text())
	var parsed_roster: Variant = JSON.parse_string(roster_file.get_as_text())
	assert(parsed_rules is Dictionary and int(parsed_rules.get("schema_version", 0)) == 1, "RPG rules schema must be version 1")
	assert(parsed_roster is Dictionary and parsed_roster.get("fighters", []) is Array, "RPG roster catalog must be valid")
	rules = parsed_rules
	for fighter in parsed_roster.fighters:
		roster[str(fighter.id)] = fighter


func start_match(team_size: int, blue_ids: Array[String], red_ids: Array[String]) -> Dictionary:
	assert(team_size >= 1 and team_size <= MAX_TEAM_SIZE, "RPG team size must be between 1 and 4")
	assert(blue_ids.size() == team_size and red_ids.size() == team_size, "both RPG teams must match the selected size")
	combatants.clear()
	history.clear()
	result = {"finished": false, "winner": "", "reason": ""}
	round_number = 0
	initiative.clear()
	turn_index = 0
	for side in ["blue", "red"]:
		var ids: Array[String] = blue_ids if side == "blue" else red_ids
		for slot in range(team_size):
			var species_id := ids[slot]
			assert(roster.has(species_id), "unknown RPG roster species: %s" % species_id)
			var fighter: Dictionary = roster[species_id]
			var unit_id := "%s:%d" % [side, slot]
			combatants[unit_id] = {
				"unit_id": unit_id, "team_id": side, "slot": slot, "species_id": species_id,
				"class_id": str(fighter.class_id), "element_id": str(fighter.element_id),
				"speed": float(fighter.speed), "attack": int(fighter.base_damage),
				"max_hp": int(fighter.max_hp), "hp": int(fighter.max_hp),
				"formation_slot": slot, "guard": 0, "protected_by": "", "protect_target": "",
				"heal_charges": int(rules.actions.heal.charges_per_battle)
			}
	_begin_round()
	return get_state()


func current_actor_id() -> String:
	if result.finished or initiative.is_empty() or turn_index >= initiative.size():
		return ""
	return initiative[turn_index]


func legal_targets(actor_id: String, action_id: String) -> Array[String]:
	var targets: Array[String] = []
	if not combatants.has(actor_id) or int(combatants[actor_id].hp) <= 0:
		return targets
	var actor: Dictionary = combatants[actor_id]
	for target_id in combatants:
		var target: Dictionary = combatants[target_id]
		if int(target.hp) <= 0:
			continue
		var same_team := str(target.team_id) == str(actor.team_id)
		match action_id:
			"strike":
				if not same_team and _can_target_enemy(actor, target):
					targets.append(str(target_id))
			"heal":
				if same_team:
					targets.append(str(target_id))
			"protect", "swap":
				if same_team and str(target_id) != actor_id:
					targets.append(str(target_id))
	targets.sort()
	return targets


func submit_action(actor_id: String, action_id: String, target_id: String = "") -> Dictionary:
	if result.finished:
		return {"ok": false, "error": "battle_finished"}
	if actor_id != current_actor_id():
		return {"ok": false, "error": "not_current_actor"}
	var actor: Dictionary = combatants[actor_id]
	if int(actor.hp) <= 0:
		return {"ok": false, "error": "actor_knocked_out"}
	var validation_error := _validate_action(actor_id, actor, action_id, target_id)
	if not validation_error.is_empty():
		return {"ok": false, "error": validation_error}
	# A guard remains active until the protected unit is hit or its next activation.
	actor.guard = 0
	_clear_actor_protection(actor_id, actor)
	var event := {"round": round_number, "actor": actor_id, "action": action_id, "target": target_id, "amount": 0}
	match action_id:
		"strike":
			var target_id_after_protection := target_id
			var target: Dictionary = combatants[target_id]
			var protector_id := str(target.protected_by)
			if not protector_id.is_empty() and _is_living_target(protector_id):
				target_id_after_protection = protector_id
				var protector: Dictionary = combatants[protector_id]
				protector.protect_target = ""
				combatants[protector_id] = protector
				target.protected_by = ""
				combatants[target_id] = target
				target = combatants[target_id_after_protection]
			var damage: int = maxi(1, int(actor.attack) - int(target.guard))
			target.guard = 0
			target.hp = maxi(0, int(target.hp) - damage)
			combatants[target_id_after_protection] = target
			event.amount = damage
			event.target = target_id_after_protection
			event.protected_ally = target_id_after_protection != target_id
			event.knockout = int(target.hp) == 0
		"guard":
			actor.guard = int(rules.actions.guard.guard_points)
			combatants[actor_id] = actor
			event.amount = int(actor.guard)
		"heal":
			var ally: Dictionary = combatants[target_id]
			var recovered: int = mini(int(rules.actions.heal.amount), int(ally.max_hp) - int(ally.hp))
			ally.hp = int(ally.hp) + recovered
			actor.heal_charges = int(actor.heal_charges) - 1
			combatants[target_id] = ally
			combatants[actor_id] = actor
			event.amount = recovered
		"protect":
			var ally: Dictionary = combatants[target_id]
			var old_protector := str(ally.protected_by)
			if not old_protector.is_empty() and combatants.has(old_protector):
				var previous: Dictionary = combatants[old_protector]
				previous.protect_target = ""
				combatants[old_protector] = previous
			ally.protected_by = actor_id
			actor.protect_target = target_id
			combatants[target_id] = ally
			event.protected_ally = target_id
		"swap":
			var ally: Dictionary = combatants[target_id]
			var actor_slot := int(actor.formation_slot)
			actor.formation_slot = int(ally.formation_slot)
			ally.formation_slot = actor_slot
			combatants[actor_id] = actor
			combatants[target_id] = ally
		"pass":
			pass
		_:
			return {"ok": false, "error": "unknown_action"}
	combatants[actor_id] = actor
	history.append(event)
	_check_victory()
	if not result.finished:
		_advance_turn()
	return {"ok": true, "event": event, "state": get_state(), "state_hash": state_hash()}


func state_hash() -> String:
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(JSON.stringify(get_state(), "", true).to_utf8_buffer())
	return context.finish().hex_encode()


func get_state() -> Dictionary:
	return {
		"rules_version": str(rules.get("rules_version", "")), "seed": seed_value,
		"round": round_number, "initiative": initiative.duplicate(), "turn_index": turn_index,
		"current_actor": current_actor_id(), "combatants": combatants.duplicate(true),
		"result": result.duplicate(true), "history": history.duplicate(true)
	}


func _begin_round() -> void:
	round_number += 1
	initiative.clear()
	var living: Array[Dictionary] = []
	for unit_id in combatants:
		var unit: Dictionary = combatants[unit_id]
		if int(unit.hp) > 0:
			living.append(unit)
	living.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if not is_equal_approx(float(a.speed), float(b.speed)):
			return float(a.speed) > float(b.speed)
		if str(a.team_id) != str(b.team_id):
			return str(a.team_id) < str(b.team_id)
		return int(a.slot) < int(b.slot)
	)
	for unit in living:
		initiative.append(str(unit.unit_id))
	turn_index = 0
	_check_victory()


func _advance_turn() -> void:
	turn_index += 1
	while turn_index < initiative.size() and int(combatants[initiative[turn_index]].hp) <= 0:
		turn_index += 1
	if turn_index >= initiative.size():
		_begin_round()


func _check_victory() -> void:
	var blue_alive := false
	var red_alive := false
	for unit_id in combatants:
		var unit: Dictionary = combatants[unit_id]
		if int(unit.hp) > 0:
			if str(unit.team_id) == "blue":
				blue_alive = true
			else:
				red_alive = true
	if not blue_alive or not red_alive:
		result = {"finished": true, "winner": "draw" if blue_alive == red_alive else ("blue" if blue_alive else "red"), "reason": "team_elimination"}


func _is_living_target(unit_id: String) -> bool:
	return combatants.has(unit_id) and int(combatants[unit_id].hp) > 0


func _validate_action(actor_id: String, actor: Dictionary, action_id: String, target_id: String) -> String:
	match action_id:
		"strike":
			return "strike_requires_living_enemy" if not legal_targets(actor_id, action_id).has(target_id) else ""
		"guard", "pass":
			return ""
		"heal":
			if not legal_targets(actor_id, action_id).has(target_id):
				return "heal_requires_living_ally"
			if int(actor.heal_charges) <= 0:
				return "no_heal_charges"
			if int(combatants[target_id].hp) >= int(combatants[target_id].max_hp):
				return "target_at_full_health"
			return ""
		"protect":
			return "protect_requires_living_ally" if not legal_targets(actor_id, action_id).has(target_id) else ""
		"swap":
			return "swap_requires_living_ally" if not legal_targets(actor_id, action_id).has(target_id) else ""
		_:
			return "unknown_action"


func _can_target_enemy(actor: Dictionary, target: Dictionary) -> bool:
	if int(target.formation_slot) < 2:
		return true
	var ranged_classes: Array = rules.get("formation", {}).get("ranged_classes", [])
	if ranged_classes.has(str(actor.class_id)):
		return true
	for unit_id in combatants:
		var unit: Dictionary = combatants[unit_id]
		if str(unit.team_id) == str(target.team_id) and int(unit.hp) > 0 and int(unit.formation_slot) < 2:
			return false
	return true


func _clear_actor_protection(actor_id: String, actor: Dictionary) -> void:
	var protected_id := str(actor.protect_target)
	if protected_id.is_empty() or not combatants.has(protected_id):
		actor.protect_target = ""
		return
	var target: Dictionary = combatants[protected_id]
	if str(target.protected_by) == actor_id:
		target.protected_by = ""
		combatants[protected_id] = target
	actor.protect_target = ""
