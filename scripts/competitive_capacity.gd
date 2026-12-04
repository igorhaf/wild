extends RefCounted
class_name CompetitiveCapacity


static func project(source_ratings: Dictionary, rules: Dictionary) -> Dictionary:
	var dimensions: Array = rules.get("dimensions", [])
	var minimum := float(rules.get("minimum_rating", 1.0))
	var maximum := float(rules.get("maximum_rating", 5.0))
	var target_total := float(rules.get("total_points", dimensions.size() * 3.0))
	assert(not dimensions.is_empty(), "capacity projection requires at least one dimension")
	assert(minimum < maximum, "capacity rating bounds must have positive width")
	assert(float(dimensions.size()) * minimum <= target_total and target_total <= float(dimensions.size()) * maximum, "capacity total must fit the rating bounds")
	var bounded_sources: Dictionary = {}
	for dimension in dimensions:
		var key := str(dimension)
		assert(source_ratings.has(key), "capacity source is missing dimension %s" % key)
		bounded_sources[key] = clampf(float(source_ratings[key]), minimum, maximum)
	var lower_shift := -10.0
	var upper_shift := 10.0
	for _iteration in 64:
		var shift := (lower_shift + upper_shift) * 0.5
		var total := 0.0
		for dimension in dimensions:
			total += clampf(float(bounded_sources[str(dimension)]) + shift, minimum, maximum)
		if total > target_total:
			upper_shift = shift
		else:
			lower_shift = shift
	var effective_shift := (lower_shift + upper_shift) * 0.5
	var projected: Dictionary = {}
	var final_total := 0.0
	for dimension in dimensions:
		var key := str(dimension)
		var rating := clampf(float(bounded_sources[key]) + effective_shift, minimum, maximum)
		projected[key] = rating
		final_total += rating
	assert(is_equal_approx(final_total, target_total), "capacity projection must exactly conserve its configured total")
	return {"ratings":projected, "total":final_total, "shift":effective_shift}
