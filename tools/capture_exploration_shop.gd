extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var scene = load("res://scenes/exploration.tscn").instantiate()
	var inventory_path := "user://exploration_shop_capture_inventory.json"
	var profile_path := "user://exploration_shop_capture_profile.json"
	_remove_file(inventory_path)
	_remove_file(profile_path)
	scene.inventory_path = inventory_path
	scene.profile_path = profile_path
	root.add_child(scene)
	await process_frame
	scene.player.position = scene.npc.position + Vector2(-54.0, 0.0)
	scene._claim_merchant_greeting()
	scene._toggle_shop()
	scene._purchase_shop_item(2)
	scene._equip_selected_shop_item()
	await process_frame
	await create_timer(0.2).timeout
	var output_path := ProjectSettings.globalize_path("res://.agent/evidence/exploration-shop-1280x720.png")
	assert(root.get_texture().get_image().save_png(output_path) == OK, "could not save animal shop capture")
	scene.queue_free()
	await process_frame
	await create_timer(0.1).timeout
	_remove_file(inventory_path)
	_remove_file(profile_path)
	scene = null
	quit(0)


func _remove_file(path: String) -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path + ".tmp"))
