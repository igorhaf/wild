extends RefCounted

const ROSTER_PATH := "res://content/arena_roster.json"
const RULES_PATH := "res://content/rpg_rules.json"
const MAX_TEAM_SIZE := 4
const GUARD_POINTS := 8
const HEAL_AMOUNT := 18
const HEAL_CHARGES := 2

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
				"guard": 0, "heal_charges": HEAL_CHARGES
			}
	_begin_round()
	return get_state()


func current_actor_id() -> String:
	if result.finished or initiative.is_empty() or turn_index >= initiative.size():
		return ""
	return initiative[turn_index]


func submit_action(actor_id: String, action_id: String, target_id: String = "") -> Dictionary:
	if result.finished:
		return {"ok": false, "error": "battle_finished"}
	if actor_id != current_actor_id():
		return {"ok": false, "error": "not_current_actor"}
	var actor: Dictionary = combatants[actor_id]
	if int(actor.hp) <= 0:
		return {"ok": false, "error": "actor_knocked_out"}
	# A guard remains active until the protected unit is hit or its next activation.
	actor.guard = 0
	var event := {"round": round_number, "actor": actor_id, "action": action_id, "target": target_id, "amount": 0}
	match action_id:
		"strike":
			if not _is_living_target(target_id) or str(combatants[target_id].team_id) == str(actor.team_id):
				return {"ok": false, "error": "strike_requires_living_enemy"}
			var target: Dictionary = combatants[target_id]
			var damage: int = maxi(1, int(actor.attack) - int(target.guard))
			target.guard = 0
			target.hp = maxi(0, int(target.hp) - damage)
			combatants[target_id] = target
			event.amount = damage
			event.knockout = int(target.hp) == 0
		"guard":
			actor.guard = GUARD_POINTS
			combatants[actor_id] = actor
			event.amount = GUARD_POINTS
		"heal":
			if not _is_living_target(target_id) or str(combatants[target_id].team_id) != str(actor.team_id):
				return {"ok": false, "error": "heal_requires_living_ally"}
			if int(actor.heal_charges) <= 0:
				return {"ok": false, "error": "no_heal_charges"}
			var ally: Dictionary = combatants[target_id]
			var recovered: int = mini(HEAL_AMOUNT, int(ally.max_hp) - int(ally.hp))
			if recovered <= 0:
				return {"ok": false, "error": "target_at_full_health"}
			ally.hp = int(ally.hp) + recovered
			actor.heal_charges = int(actor.heal_charges) - 1
			combatants[target_id] = ally
			combatants[actor_id] = actor
			event.amount = recovered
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
