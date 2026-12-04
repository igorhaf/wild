extends SceneTree

const CapacityScript = preload("res://scripts/competitive_capacity.gd")
const EXPECTED_DIMENSIONS := ["life", "energy", "strength", "speed", "mobility", "defense", "reach", "control", "recovery", "dps", "combo_potential", "invulnerability", "healing", "synergies", "passives"]


func _initialize() -> void:
	var tuning: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/combat_tuning.json"))
	var rules: Dictionary = tuning.unified_competitive_capacity
	assert(rules.dimensions == EXPECTED_DIMENSIONS, "unified budget must name the fifteen required capacity dimensions in spec order")
	var neutral_inputs: Dictionary = {}
	for dimension in rules.dimensions:
		neutral_inputs[str(dimension)] = float(rules.neutral_rating)
	var neutral_projection: Dictionary = CapacityScript.project(neutral_inputs, rules)
	assert(is_equal_approx(float(neutral_projection.total), 45.0), "neutral unified loadout must conserve its 45-point budget")
	for dimension in rules.dimensions:
		assert(is_equal_approx(float(neutral_projection.ratings[str(dimension)]), 3.0), "neutral three-point ratings must remain neutral")
	var skewed_inputs: Dictionary = {}
	for index in rules.dimensions.size():
		skewed_inputs[str(rules.dimensions[index])] = 5.0 if index < 7 else 1.0
	var projected: Dictionary = CapacityScript.project(skewed_inputs, rules)
	var replayed: Dictionary = CapacityScript.project(skewed_inputs, rules)
	assert(is_equal_approx(float(projected.total), 45.0), "skewed unified loadout must conserve the same budget")
	assert(projected.ratings == replayed.ratings, "unified projection must be deterministic")
	for dimension in rules.dimensions:
		var rating := float(projected.ratings[str(dimension)])
		assert(rating >= 1.0 and rating <= 5.0, "projected unified ratings must respect [1,5]")
	assert(float(projected.ratings.life) > float(projected.ratings.passives), "budget projection must retain meaningful loadout tradeoffs")
	print("competitive_capacity_smoke: PASS (15 dimensions, neutral preservation, 45-point conservation, bounds and determinism)")
	quit(0)
