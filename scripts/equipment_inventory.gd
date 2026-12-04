extends RefCounted

const RULES_PATH := "res://content/equipment_economy_rules.json"
const LOADOUT_PATH := "res://content/competitive_loadout_sources.json"
const SCHEMA_VERSION := 1
const MAX_CURRENCY := 999999999

var save_path := "user://anima_wilds_inventory.json"
var rules: Dictionary = {}
var equipment_catalog: Dictionary = {}
var state: Dictionary = {}


func _init(path: String = "user://anima_wilds_inventory.json") -> void:
	save_path = path
	_load_catalog()
	_load()


func balance() -> int:
	return int(state.get("currency", 0))


func owned_equipment() -> Array:
	return state.get("items", []).duplicate(true)


func has_equipment(equipment_id: String) -> bool:
	return not _find_item(equipment_id).is_empty()


func equipment_for(creature_id: String) -> Dictionary:
	var instance_id := str(state.get("equipped_by_creature", {}).get(creature_id, ""))
	for item in state.get("items", []):
		if str(item.get("instance_id", "")) == instance_id:
			return item.duplicate(true)
	return {}


func grant_currency(amount: int, source_key: String) -> Dictionary:
	if amount <= 0 or source_key.strip_edges().is_empty():
		return {"ok": false, "reason": "invalid_reward"}
	if _claim_exists(source_key):
		return {"ok": false, "reason": "source_already_claimed", "balance": balance()}
	state["currency"] = mini(MAX_CURRENCY, balance() + amount)
	_claim(source_key, "currency")
	_save()
	return {"ok": true, "balance": balance()}


func grant_equipment(equipment_id: String, source_key: String) -> Dictionary:
	if not equipment_catalog.has(equipment_id) or source_key.strip_edges().is_empty():
		return {"ok": false, "reason": "invalid_reward"}
	if _claim_exists(source_key):
		return {"ok": false, "reason": "source_already_claimed", "balance": balance()}
	_claim(source_key, "equipment")
	var existing := _find_item(equipment_id)
	if not existing.is_empty():
		var duplicate_value := int(equipment_catalog[equipment_id].duplicate_reward)
		state["currency"] = mini(MAX_CURRENCY, balance() + duplicate_value)
		_save()
		return {"ok": true, "duplicate": true, "currency_awarded": duplicate_value, "balance": balance()}
	var item := _new_item(equipment_id, source_key, "reward")
	state["items"].append(item)
	_save()
	return {"ok": true, "duplicate": false, "item": item.duplicate(true), "balance": balance()}


func purchase_equipment(equipment_id: String) -> Dictionary:
	if not equipment_catalog.has(equipment_id):
		return {"ok": false, "reason": "unknown_equipment"}
	if not bool(equipment_catalog[equipment_id].animal_compatible):
		return {"ok": false, "reason": "incompatible_equipment"}
	if not _find_item(equipment_id).is_empty():
		return {"ok": false, "reason": "already_owned"}
	var price := int(equipment_catalog[equipment_id].purchase_price)
	if balance() < price:
		return {"ok": false, "reason": "insufficient_currency", "balance": balance(), "price": price}
	state["currency"] = balance() - price
	var item := _new_item(equipment_id, "purchase:%s:%d" % [equipment_id, int(state.get("next_instance", 1))], "purchase")
	state["items"].append(item)
	_save()
	return {"ok": true, "item": item.duplicate(true), "balance": balance()}


func sell_equipment(instance_id: String) -> Dictionary:
	var items: Array = state.get("items", [])
	for index in items.size():
		var item: Dictionary = items[index]
		if str(item.get("instance_id", "")) != instance_id:
			continue
		var equipment_id := str(item.get("equipment_id", ""))
		var sell_price := int(equipment_catalog.get(equipment_id, {}).get("sell_price", 0))
		items.remove_at(index)
		for creature_id in state["equipped_by_creature"].keys():
			if str(state["equipped_by_creature"][creature_id]) == instance_id:
				state["equipped_by_creature"].erase(creature_id)
		state["currency"] = mini(MAX_CURRENCY, balance() + sell_price)
		_save()
		return {"ok": true, "currency_awarded": sell_price, "balance": balance()}
	return {"ok": false, "reason": "not_owned"}


func equip_for_creature(instance_id: String, creature_id: String) -> Dictionary:
	if creature_id.strip_edges().is_empty():
		return {"ok": false, "reason": "invalid_creature"}
	for item in state.get("items", []):
		if str(item.get("instance_id", "")) == instance_id and bool(equipment_catalog.get(str(item.get("equipment_id", "")), {}).get("animal_compatible", false)):
			state["equipped_by_creature"][creature_id] = instance_id
			_save()
			return {"ok": true, "creature_id": creature_id, "equipment_id": item.equipment_id}
	return {"ok": false, "reason": "not_owned_or_incompatible"}


func unequip_creature(creature_id: String) -> bool:
	if not state["equipped_by_creature"].has(creature_id):
		return false
	state["equipped_by_creature"].erase(creature_id)
	_save()
	return true


func _load_catalog() -> void:
	var rules_file := FileAccess.open(RULES_PATH, FileAccess.READ)
	var loadout_file := FileAccess.open(LOADOUT_PATH, FileAccess.READ)
	if rules_file == null or loadout_file == null:
		push_error("Equipment economy catalogs are unavailable.")
		return
	rules = JSON.parse_string(rules_file.get_as_text())
	var loadout: Dictionary = JSON.parse_string(loadout_file.get_as_text())
	var capacity_catalog: Dictionary = {}
	for equipment in loadout.get("equipment", []):
		capacity_catalog[str(equipment.get("id", ""))] = equipment
	for economy_item in rules.get("equipment", []):
		var equipment_id := str(economy_item.get("id", ""))
		if capacity_catalog.has(equipment_id):
			var combined: Dictionary = economy_item.duplicate(true)
			combined["capacity_modifiers"] = capacity_catalog[equipment_id].get("capacity_modifiers", {}).duplicate(true)
			equipment_catalog[equipment_id] = combined


func _new_item(equipment_id: String, source_key: String, origin: String) -> Dictionary:
	var sequence := int(state.get("next_instance", 1))
	state["next_instance"] = sequence + 1
	var instance_id := "eq_%s" % source_key.sha256_text().substr(0, 20)
	return {"instance_id": instance_id, "equipment_id": equipment_id, "origin": origin, "sequence": sequence}


func _find_item(equipment_id: String) -> Dictionary:
	for item in state.get("items", []):
		if str(item.get("equipment_id", "")) == equipment_id:
			return item
	return {}


func _claim_exists(source_key: String) -> bool:
	return state.get("claims", {}).has(source_key)


func _claim(source_key: String, kind: String) -> void:
	state["claims"][source_key] = kind


func _empty_state() -> Dictionary:
	return {"schema_version": SCHEMA_VERSION, "currency": int(rules.get("starting_balance", 0)), "items": [], "equipped_by_creature": {}, "claims": {}, "next_instance": 1}


func _load() -> void:
	state = _empty_state()
	if not FileAccess.file_exists(save_path):
		return
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		push_warning("Could not read local equipment inventory.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary or int(parsed.get("schema_version", 0)) != SCHEMA_VERSION:
		push_warning("Local equipment inventory has an unsupported schema; starting a clean inventory.")
		return
	state["currency"] = clampi(int(parsed.get("currency", 0)), 0, MAX_CURRENCY)
	state["next_instance"] = maxi(1, int(parsed.get("next_instance", 1)))
	state["claims"] = parsed.get("claims", {}) if parsed.get("claims", {}) is Dictionary else {}
	var owned_ids: Dictionary = {}
	for raw_item in parsed.get("items", []):
		if not raw_item is Dictionary:
			continue
		var equipment_id := str(raw_item.get("equipment_id", ""))
		if not equipment_catalog.has(equipment_id) or owned_ids.has(equipment_id):
			continue
		var item := {"instance_id": str(raw_item.get("instance_id", "")), "equipment_id": equipment_id, "origin": str(raw_item.get("origin", "legacy")), "sequence": maxi(1, int(raw_item.get("sequence", 1)))}
		if item.instance_id.is_empty() or _instance_id_exists(state["items"], item.instance_id):
			continue
		state["items"].append(item)
		owned_ids[equipment_id] = true
	var instance_ids: Dictionary = {}
	for item in state["items"]:
		instance_ids[item.instance_id] = true
	var equipped: Variant = parsed.get("equipped_by_creature", {})
	if equipped is Dictionary:
		for creature_id in equipped:
			var instance_id := str(equipped[creature_id])
			if instance_ids.has(instance_id):
				state["equipped_by_creature"][str(creature_id)] = instance_id


func _instance_id_exists(items: Array, instance_id: String) -> bool:
	for item in items:
		if str(item.get("instance_id", "")) == instance_id:
			return true
	return false


func _save() -> void:
	var temp_path := save_path + ".tmp"
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		push_warning("Could not write local equipment inventory.")
		return
	file.store_string(JSON.stringify(state, "\t") + "\n")
	file.flush()
	file.close()
	var error := DirAccess.rename_absolute(ProjectSettings.globalize_path(temp_path), ProjectSettings.globalize_path(save_path))
	if error != OK:
		if FileAccess.file_exists(save_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
		error = DirAccess.rename_absolute(ProjectSettings.globalize_path(temp_path), ProjectSettings.globalize_path(save_path))
	if error != OK:
		push_warning("Could not replace local equipment inventory.")
