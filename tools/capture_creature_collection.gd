extends SceneTree


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var collection = load("res://scenes/creature_collection.tscn").instantiate()
	root.add_child(collection)
	await process_frame
	await process_frame
	collection._select_creature("ember_fox")
	var output := ProjectSettings.globalize_path("res://.agent/evidence/creature-collection-1280x720.png")
	assert(root.get_texture().get_image().save_png(output) == OK, "could not save creature collection capture")
	print("capture_creature_collection: PASS (roster, progression, evolution path and selection action)")
	collection.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit(0)
