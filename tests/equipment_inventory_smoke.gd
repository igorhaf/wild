extends SceneTree

const InventoryScript = preload("res://scripts/equipment_inventory.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var path := "user://equipment_inventory_smoke_profile.json"
	_remove_profile(path)
	var inventory = InventoryScript.new(path)
	assert(inventory.balance() == 0 and inventory.owned_equipment().is_empty(), "new inventory should start empty")
	assert(inventory.grant_currency(500, "story:grove:chapter1").ok, "currency reward should be accepted")
	assert(inventory.balance() == 500, "currency reward should update balance")
	assert(inventory.grant_currency(500, "story:grove:chapter1").reason == "source_already_claimed", "reward keys should prevent repeat claims")
	var purchased: Dictionary = inventory.purchase_equipment("quartz_heart")
	assert(purchased.ok and inventory.balance() == 400, "purchase should charge its price")
	assert(inventory.purchase_equipment("quartz_heart").reason == "already_owned", "unique charms should prevent duplicate purchases")
	var instance_id := str(purchased.item.instance_id)
	assert(instance_id == "eq_%s" % "purchase:quartz_heart:1".sha256_text().substr(0, 20), "item instance identity should be reproducible from its acquisition key")
	assert(inventory.equip_for_creature(instance_id, "ember_fox").ok, "owned animal-compatible equipment should equip")
	assert(inventory.equipment_for("ember_fox").equipment_id == "quartz_heart", "equipped charm should be queryable for its creature")
	var reloaded = InventoryScript.new(path)
	assert(reloaded.balance() == 400 and reloaded.equipment_for("ember_fox").instance_id == instance_id, "inventory and creature equipment should persist after reload")
	var duplicate: Dictionary = reloaded.grant_equipment("quartz_heart", "boss:rootback:first_clear")
	assert(duplicate.ok and duplicate.duplicate and duplicate.currency_awarded == 20, "duplicate reward should convert to its configured currency value")
	assert(reloaded.owned_equipment().size() == 1 and reloaded.balance() == 420, "duplicate reward should not add a second copy")
	assert(reloaded.grant_equipment("quartz_heart", "boss:rootback:first_clear").reason == "source_already_claimed", "equipment reward source should be idempotent")
	var sale: Dictionary = reloaded.sell_equipment(instance_id)
	assert(sale.ok and sale.currency_awarded == 50 and reloaded.balance() == 470, "selling should return the configured value")
	assert(reloaded.equipment_for("ember_fox").is_empty(), "selling an equipped item should clear the equipment slot")
	assert(not reloaded.sell_equipment(instance_id).ok, "a sold instance should not sell twice")
	assert(reloaded.purchase_equipment("unknown_charm").reason == "unknown_equipment", "unknown items should be rejected")
	assert(reloaded.purchase_equipment("deepwater_pearl").ok and reloaded.balance() == 320, "a second catalog item should use its own price")
	print("equipment_inventory_smoke: PASS (persistent ownership, claims, purchase, duplicate conversion, creature equipment and sale)")
	reloaded = null
	inventory = null
	_remove_profile(path)
	quit(0)


func _remove_profile(path: String) -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path + ".tmp"))
