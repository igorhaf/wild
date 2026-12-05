extends RefCounted

const ROSTER_PATH := "res://content/arena_roster.json"
const FIGHTER_PROFILE_PATH := "res://content/rpg_fighter_profiles.json"
const RULES_PATH := "res://content/rpg_rules.json"
const SYNERGY_PATH := "res://content/rpg_synergies.json"
const ENVIRONMENT_PATH := "res://content/rpg_environments.json"
const MAX_TEAM_SIZE := 4

var rules: Dictionary = {}
var roster: Dictionary = {}
var fighter_profiles: Dictionary = {}
var fighter_profile_catalog_version := ""
var synergy_catalog: Dictionary = {}
var synergy_recipes: Array = []
var environment_catalog: Dictionary = {}
var environment_catalog_version := ""
var environment: Dictionary = {}
var seed_value: int
var benchmark_fast_mode := false
var round_number := 0
var initiative: Array[String] = []
var turn_index := 0
var combatants: Dictionary = {}
var history: Array[Dictionary] = []
var result: Dictionary = {"finished": false, "winner": "", "reason": ""}


func _init(seed: int = 1, fast_mode: bool = false) -> void:
	seed_value = seed
	benchmark_fast_mode = fast_mode
	var rules_file := FileAccess.open(RULES_PATH, FileAccess.READ)
	var roster_file := FileAccess.open(ROSTER_PATH, FileAccess.READ)
	var fighter_profiles_file := FileAccess.open(FIGHTER_PROFILE_PATH, FileAccess.READ)
	var synergy_file := FileAccess.open(SYNERGY_PATH, FileAccess.READ)
	var environment_file := FileAccess.open(ENVIRONMENT_PATH, FileAccess.READ)
	assert(rules_file != null and roster_file != null and fighter_profiles_file != null and synergy_file != null and environment_file != null, "RPG battle requires authored rule, roster, RPG fighter profile, synergy and environment catalogs")
	var parsed_rules: Variant = JSON.parse_string(rules_file.get_as_text())
	var parsed_roster: Variant = JSON.parse_string(roster_file.get_as_text())
	var parsed_fighter_profiles: Variant = JSON.parse_string(fighter_profiles_file.get_as_text())
	var parsed_synergies: Variant = JSON.parse_string(synergy_file.get_as_text())
	var parsed_environments: Variant = JSON.parse_string(environment_file.get_as_text())
	assert(parsed_rules is Dictionary and int(parsed_rules.get("schema_version", 0)) == 1, "RPG rules schema must be version 1")
	assert(parsed_roster is Dictionary and parsed_roster.get("fighters", []) is Array, "RPG roster catalog must be valid")
	assert(parsed_fighter_profiles is Dictionary and int(parsed_fighter_profiles.get("schema_version", 0)) == 1 and parsed_fighter_profiles.get("fighters", []) is Array, "RPG fighter profile catalog must be valid")
	assert(parsed_synergies is Dictionary and int(parsed_synergies.get("schema_version", 0)) == 1, "RPG synergy catalog schema must be version 1")
	assert(parsed_environments is Dictionary and int(parsed_environments.get("schema_version", 0)) == 1, "RPG environment catalog schema must be version 1")
	rules = parsed_rules
	fighter_profile_catalog_version = str(parsed_fighter_profiles.get("catalog_version", ""))
	assert(not fighter_profile_catalog_version.is_empty(), "RPG fighter profile catalog version is required")
	synergy_catalog = parsed_synergies
	synergy_recipes = parsed_synergies.get("recipes", [])
	environment_catalog_version = str(parsed_environments.get("catalog_version", ""))
	for field in parsed_environments.get("environments", []):
		environment_catalog[str(field.id)] = field
	for fighter in parsed_roster.fighters:
		roster[str(fighter.id)] = fighter
	for profile_value in parsed_fighter_profiles.fighters:
		assert(profile_value is Dictionary, "RPG fighter profile entries must be objects")
		var profile: Dictionary = profile_value
		var profile_id := str(profile.get("id", ""))
		assert(not profile_id.is_empty() and roster.has(profile_id) and not fighter_profiles.has(profile_id), "RPG fighter profiles must uniquely match roster species")
		assert(int(profile.get("attack", 0)) >= 1 and int(profile.get("attack", 0)) <= 100, "RPG fighter attack is outside authored bounds")
		assert(int(profile.get("max_hp", 0)) >= 1 and int(profile.get("max_hp", 0)) <= 1000, "RPG fighter HP is outside authored bounds")
		assert(is_finite(float(profile.get("speed", 0.0))) and float(profile.get("speed", 0.0)) > 0.0 and float(profile.get("speed", 0.0)) <= 1000.0, "RPG fighter speed is outside authored bounds")
		fighter_profiles[profile_id] = profile
	assert(fighter_profiles.size() == roster.size(), "RPG fighter profiles must cover the complete roster exactly")


func start_match(team_size: int, blue_ids: Array[String], red_ids: Array[String], environment_id: String = "") -> Dictionary:
	assert(team_size >= 1 and team_size <= MAX_TEAM_SIZE, "RPG team size must be between 1 and 4")
	assert(blue_ids.size() == team_size and red_ids.size() == team_size, "both RPG teams must match the selected size")
	var chosen_environment := environment_id if not environment_id.is_empty() else "mosslight_grove"
	assert(environment_catalog.has(chosen_environment), "unknown RPG environment: %s" % chosen_environment)
	environment = environment_catalog[chosen_environment]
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
			var fighter: Dictionary = fighter_profiles[species_id]
			var unit_id := "%s:%d" % [side, slot]
			combatants[unit_id] = {
				"unit_id": unit_id, "team_id": side, "slot": slot, "species_id": species_id,
				"class_id": str(roster[species_id].class_id), "element_id": str(roster[species_id].element_id),
				"speed": float(fighter.speed), "attack": int(fighter.attack),
				"max_hp": int(fighter.max_hp), "hp": int(fighter.max_hp),
				"formation_slot": slot, "guard": 0, "protected_by": "", "protect_target": "",
				"heal_charges": int(rules.actions.heal.charges_per_battle),
				"energy": int(rules.actions.synergy.energy), "synergy_charges": int(rules.actions.synergy.charges_per_creature),
				"statuses": []
			}
	_begin_round()
	if not current_actor_id().is_empty():
		_apply_environment_activation(current_actor_id())
	return get_state()


func current_actor_id() -> String:
	if result.finished or initiative.is_empty() or turn_index >= initiative.size():
		return ""
	return initiative[turn_index]


func legal_targets(actor_id: String, action_id: String, synergy_id: String = "") -> Array[String]:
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
			"synergy":
				var synergy := _find_available_synergy(actor_id, synergy_id)
				if not synergy.is_empty():
					var wants_enemy := str(synergy.target_side) == "enemy"
					if wants_enemy != same_team and (not wants_enemy or _can_target_enemy(actor, target)):
						targets.append(str(target_id))
	targets.sort()
	return targets


func submit_action(actor_id: String, action_id: String, target_id: String = "", synergy_id: String = "") -> Dictionary:
	if result.finished:
		return {"ok": false, "error": "battle_finished"}
	if actor_id != current_actor_id():
		return {"ok": false, "error": "not_current_actor"}
	var actor: Dictionary = combatants[actor_id]
	if int(actor.hp) <= 0:
		return {"ok": false, "error": "actor_knocked_out"}
	var validation_error := _validate_action(actor_id, actor, action_id, target_id, synergy_id)
	if not validation_error.is_empty():
		return {"ok": false, "error": validation_error}
	# A guard remains active until the protected unit is hit or its next activation.
	actor.guard = 0
	_clear_actor_protection(actor_id, actor)
	var event := {"round": round_number, "actor": actor_id, "action": action_id, "target": target_id, "requested_target": target_id, "amount": 0}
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
			var damage: int = maxi(1, int(actor.attack) - _status_damage_reduction(actor) + _environment_damage_modifier(actor) - int(target.guard))
			_consume_status_trigger(actor, "incoming_strike")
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
		"synergy":
			var synergy := _find_available_synergy(actor_id, synergy_id)
			actor.energy = int(actor.energy) - int(synergy.energy_cost)
			actor.synergy_charges = int(actor.synergy_charges) - 1
			var partner_id := str(synergy.partner_id)
			var partner: Dictionary = combatants[partner_id]
			partner.energy = int(partner.energy) - int(synergy.energy_cost)
			partner.synergy_charges = int(partner.synergy_charges) - 1
			combatants[partner_id] = partner
			var synergy_target: Dictionary = actor if target_id == actor_id else combatants[target_id]
			event.synergy_id = synergy_id
			event.partner_id = partner_id
			event.participants = [actor_id, partner_id]
			if str(synergy.kind) == "elemental":
				var actual_target_id := target_id
				var protector_id := str(synergy_target.protected_by)
				if not protector_id.is_empty() and _is_living_target(protector_id):
					actual_target_id = protector_id
					var ally: Dictionary = synergy_target
					ally.protected_by = ""
					combatants[target_id] = ally
					var protector: Dictionary = combatants[protector_id]
					protector.protect_target = ""
					combatants[protector_id] = protector
					synergy_target = protector
				var damage: int = maxi(1, int(actor.attack) + int(synergy.damage_bonus) - _status_damage_reduction(actor) + _environment_damage_modifier(actor) - int(synergy_target.guard))
				_consume_status_trigger(actor, "incoming_strike")
				synergy_target.guard = 0
				synergy_target.hp = maxi(0, int(synergy_target.hp) - damage)
				event.amount = damage
				event.target = actual_target_id
				event.protected_ally = actual_target_id != target_id
				event.knockout = int(synergy_target.hp) == 0
				var status_id := str(synergy.get("status_id", ""))
				if not status_id.is_empty():
					_apply_status(synergy_target, status_id)
					event.status_id = status_id
			else:
				var restored: int = mini(int(synergy.get("heal_amount", 0)), int(synergy_target.max_hp) - int(synergy_target.hp))
				synergy_target.hp = int(synergy_target.hp) + restored
				synergy_target.guard = int(synergy_target.guard) + int(synergy.get("guard_points", 0))
				event.amount = restored
				event.guard_granted = int(synergy.get("guard_points", 0))
			if target_id == actor_id:
				actor = synergy_target
			else:
				var resolved_target_id := str(event.target) if str(synergy.kind) == "elemental" else target_id
				combatants[resolved_target_id] = synergy_target
		"pass":
			pass
		_:
			return {"ok": false, "error": "unknown_action"}
	combatants[actor_id] = actor
	history.append(event)
	_check_victory()
	if not result.finished:
		_advance_turn()
	if benchmark_fast_mode:
		return {"ok": true, "event": event}
	return {"ok": true, "event": event, "state": get_state(), "state_hash": state_hash()}


func state_hash() -> String:
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(JSON.stringify(get_state(), "", true).to_utf8_buffer())
	return context.finish().hex_encode()


func get_state() -> Dictionary:
	return {
		"rules_version": str(rules.get("rules_version", "")), "fighter_profile_catalog_version": fighter_profile_catalog_version, "seed": seed_value,
		"environment_id": str(environment.get("id", "")),
		"round": round_number, "initiative": initiative.duplicate(), "turn_index": turn_index,
		"current_actor": current_actor_id(), "combatants": combatants.duplicate(true),
		"result": result.duplicate(true), "history": history.duplicate(true),
		"synergy_catalog_version": str(synergy_catalog.get("catalog_version", "")),
		"environment_catalog_version": environment_catalog_version
	}


func _begin_round() -> void:
	round_number += 1
	initiative.clear()
	var preferred_side := "blue" if posmod(seed_value + round_number, 2) == 0 else "red"
	var living: Array[Dictionary] = []
	for unit_id in combatants:
		var unit: Dictionary = combatants[unit_id]
		if int(unit.hp) > 0:
			living.append(unit)
	living.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if not is_equal_approx(float(a.speed), float(b.speed)):
			return float(a.speed) > float(b.speed)
		if str(a.team_id) != str(b.team_id):
			return str(a.team_id) == preferred_side
		return int(a.slot) < int(b.slot)
	)
	for unit in living:
		initiative.append(str(unit.unit_id))
	turn_index = 0
	_check_victory()


func _advance_turn() -> void:
	turn_index += 1
	while not result.finished:
		if turn_index >= initiative.size():
			_begin_round()
			if result.finished:
				return
		var next_actor_id := initiative[turn_index]
		if int(combatants[next_actor_id].hp) <= 0:
			turn_index += 1
			continue
		_apply_environment_activation(next_actor_id)
		_tick_statuses(next_actor_id)
		_check_victory()
		if result.finished:
			return
		if int(combatants[next_actor_id].hp) <= 0:
			turn_index += 1
			continue
		return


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


func _validate_action(actor_id: String, actor: Dictionary, action_id: String, target_id: String, synergy_id: String) -> String:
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
		"synergy":
			var synergy := _find_available_synergy(actor_id, synergy_id)
			if synergy.is_empty():
				return "synergy_recipe_unavailable"
			if int(actor.energy) < int(synergy.energy_cost) or int(actor.synergy_charges) <= 0:
				return "synergy_cost_unavailable"
			var partner: Dictionary = combatants[str(synergy.partner_id)]
			if int(partner.energy) < int(synergy.energy_cost) or int(partner.synergy_charges) <= 0:
				return "synergy_partner_cost_unavailable"
			if not legal_targets(actor_id, action_id, synergy_id).has(target_id):
				return "synergy_target_invalid"
			return ""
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


func available_synergies(actor_id: String) -> Array[Dictionary]:
	var available: Array[Dictionary] = []
	if not combatants.has(actor_id) or int(combatants[actor_id].hp) <= 0:
		return available
	var actor: Dictionary = combatants[actor_id]
	if not _has_legal_synergy_position(actor):
		return available
	for recipe_value in synergy_recipes:
		var recipe: Dictionary = recipe_value
		if int(recipe.get("participant_count", 2)) != int(rules.actions.synergy.participants):
			continue
		if int(actor.energy) < int(recipe.get("energy_cost", 0)) or int(actor.synergy_charges) < int(recipe.get("charges_per_battle", 1)):
			continue
		var key := "element_id" if str(recipe.kind) == "elemental" else "class_id"
		var pair: Array = recipe.pair
		if not pair.has(str(actor[key])):
			continue
		for ally_id in combatants:
			var ally: Dictionary = combatants[ally_id]
			if str(ally.team_id) != str(actor.team_id) or str(ally_id) == actor_id or int(ally.hp) <= 0 or not _has_legal_synergy_position(ally):
				continue
			if int(ally.energy) < int(recipe.get("energy_cost", 0)) or int(ally.synergy_charges) < int(recipe.get("charges_per_battle", 1)):
				continue
			if pair.has(str(ally[key])) and str(ally[key]) != str(actor[key]):
				var result_value: Dictionary = recipe.duplicate(true)
				result_value.partner_id = str(ally_id)
				available.append(result_value)
				break
	return available


func _has_legal_synergy_position(unit: Dictionary) -> bool:
	var position_names: Array = rules.get("formation", {}).get("positions", [])
	var slot := int(unit.get("formation_slot", -1))
	return slot >= 0 and slot < position_names.size()


func _find_available_synergy(actor_id: String, synergy_id: String) -> Dictionary:
	for synergy in available_synergies(actor_id):
		if str(synergy.id) == synergy_id:
			return synergy
	return {}


func _apply_status(unit: Dictionary, status_id: String) -> void:
	var status_definitions: Dictionary = synergy_catalog.get("statuses", {})
	if not status_definitions.has(status_id):
		return
	var definition: Dictionary = status_definitions[status_id]
	var duration := int(definition.duration_activations)
	var statuses: Array = unit.statuses
	for index in range(statuses.size()):
		if str(statuses[index].id) == status_id:
			statuses[index].remaining = maxi(int(statuses[index].remaining), duration)
			unit.statuses = statuses
			return
	statuses.append({"id": status_id, "remaining": duration})
	unit.statuses = statuses


func _status_damage_reduction(unit: Dictionary) -> int:
	var reduction := 0
	for status in unit.get("statuses", []):
		var definition: Dictionary = synergy_catalog.get("statuses", {}).get(str(status.id), {})
		reduction += int(definition.get("damage_reduction", 0))
	return reduction


func _environment_damage_modifier(unit: Dictionary) -> int:
	var modifiers: Dictionary = environment.get("damage_modifier_by_element", {})
	return int(modifiers.get(str(unit.element_id), 0))


func _apply_environment_activation(unit_id: String) -> void:
	var unit: Dictionary = combatants[unit_id]
	var affinities: Array = environment.get("activation_heal_elements", [])
	if int(unit.hp) <= 0 or not affinities.has(str(unit.element_id)):
		return
	var recovered: int = mini(int(environment.get("activation_heal", 0)), int(unit.max_hp) - int(unit.hp))
	if recovered <= 0:
		return
	unit.hp = int(unit.hp) + recovered
	combatants[unit_id] = unit
	history.append({"round": round_number, "actor": unit_id, "action": "environment_heal", "environment_id": str(environment.id), "amount": recovered})


func _tick_statuses(unit_id: String) -> void:
	var unit: Dictionary = combatants[unit_id]
	var statuses: Array = unit.statuses
	var kept: Array = []
	for status in statuses:
		var status_id := str(status.id)
		var definition: Dictionary = synergy_catalog.get("statuses", {}).get(status_id, {})
		var remaining := int(status.remaining)
		var definition_trigger := str(definition.get("trigger", ""))
		if status_id == "burn" and definition_trigger == "start_of_unit_activation":
			var damage := int(definition.get("damage_per_activation", 0))
			unit.hp = maxi(0, int(unit.hp) - damage)
			history.append({"round": round_number, "actor": unit_id, "action": "status_tick", "status_id": status_id, "amount": damage})
		if definition_trigger == "start_of_unit_activation":
			remaining -= 1
		if remaining > 0 and int(unit.hp) > 0:
			status.remaining = remaining
			kept.append(status)
	unit.statuses = kept
	combatants[unit_id] = unit


func _consume_status_trigger(unit: Dictionary, trigger_id: String) -> void:
	var kept: Array = []
	for status in unit.get("statuses", []):
		var definition: Dictionary = synergy_catalog.get("statuses", {}).get(str(status.id), {})
		if str(definition.get("trigger", "")) == trigger_id:
			status.remaining = int(status.remaining) - 1
		if int(status.remaining) > 0:
			kept.append(status)
	unit.statuses = kept
