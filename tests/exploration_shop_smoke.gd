extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var scene = load("res://scenes/exploration.tscn").instantiate()
	var inventory_path := "user://exploration_shop_smoke_inventory.json"
	var profile_path := "user://exploration_shop_smoke_profile.json"
	_remove_file(inventory_path)
	_remove_file(profile_path)
	scene.inventory_path = inventory_path
	scene.profile_path = profile_path
	root.add_child(scene)
	await process_frame
	assert(not scene.shop_open and not scene.shop_panel.visible, "animal shop should start closed")
	scene._toggle_shop()
	scene._claim_merchant_greeting()
	assert(not scene.shop_open and scene.equipment_inventory.balance() == 0, "shop and friendship gift should require proximity")
	assert(scene.hint_label.text.contains("Move closer"), "rejected interaction should explain the range requirement")
	scene.player.position = scene.npc.position
	assert(scene._near_merchant(), "player should be able to approach the animal trader")
	scene._claim_merchant_greeting()
	assert(scene.equipment_inventory.balance() == 100, "first greeting should fund a starter charm")
	assert(scene.hint_label.text.contains("100 Grove Tokens"), "friendship reward should be visible in the HUD")
	scene._claim_merchant_greeting()
	assert(scene.equipment_inventory.balance() == 100, "friendship reward should be one-time")
	scene._toggle_shop()
	assert(scene.shop_open and scene.shop_panel.visible, "nearby animal trader should open the shop")
	assert(scene.camera.global_position.is_zero_approx(), "shop view should keep the authored grove portal and path in frame")
	scene._purchase_shop_item(2)
	assert(scene.equipment_inventory.has_equipment("gale_thread"), "shop should sell a charm affordable from the greeting gift")
	assert(scene.equipment_inventory.balance() == 0, "shop purchase should debit persistent tokens")
	scene._cycle_creature_selection()
	assert(str(scene.roster[scene.player_index].id) == "moss_badger", "creature selection should remain available in the shop")
	scene._equip_selected_shop_item()
	assert(scene.equipment_inventory.equipment_for("moss_badger").equipment_id == "gale_thread", "owned charm should equip the selected creature")
	assert(scene.shop_label.text.contains("Equipped: gale_thread"), "shop should display the selected creature's equipment")
	scene._cycle_creature_selection()
	assert(scene.equipment_inventory.equipment_for("ember_fox").is_empty(), "equipping one creature should not equip the rest of the roster")
	scene._toggle_shop()
	assert(not scene.shop_open and not scene.shop_panel.visible, "B action should close the shop")
	assert(scene.camera.global_position.is_equal_approx(scene.player.global_position), "closing shop should restore camera follow")
	print("exploration_shop_smoke: PASS (animal merchant, one-time friendship reward, purchase, per-creature equipment UI)")
	scene.queue_free()
	await process_frame
	_remove_file(inventory_path)
	_remove_file(profile_path)
	scene = null
	quit(0)


func _remove_file(path: String) -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path + ".tmp"))
