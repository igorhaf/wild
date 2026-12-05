extends RefCounted

const SUPPORTED_STYLES := [
	"aggressive", "defensive", "opportunistic", "technical", "long_range", "melee",
	"support", "control", "combo_specialist", "beginner", "adaptive", "random_controlled"
]

var style_id := "aggressive"
var rng := RandomNumberGenerator.new()


func _init(requested_style: String = "aggressive", seed_value: int = 1) -> void:
	style_id = requested_style if requested_style in SUPPORTED_STYLES else "aggressive"
	rng.seed = maxi(1, seed_value)


func decide(observation: Dictionary) -> Dictionary:
	var direction: Vector2 = observation.get("direction", Vector2.ZERO)
	var distance := float(observation.get("distance", INF))
	var in_range := bool(observation.get("in_attack_range", false))
	var attack_ready := bool(observation.get("attack_ready", false))
	var special_ready := bool(observation.get("special_ready", false))
	var in_special_range := bool(observation.get("in_special_range", false))
	var opponent_attacking := bool(observation.get("opponent_attacking", false))
	var opponent_recovering := bool(observation.get("opponent_recovering", false))
	var retreat_blocked := bool(observation.get("retreat_blocked", false))
	var ally_needs_support := bool(observation.get("ally_needs_support", false))
	var combo_ready := bool(observation.get("combo_ready", false))
	var tick := int(observation.get("tick", 0))
	var move := Vector2.ZERO
	var run := false
	var attack := false
	var special := false
	var ranged := false
	var support := false
	match style_id:
		"aggressive":
			move = direction.normalized() if not in_range else Vector2.ZERO
			run = distance > 170.0 and not in_range
			attack = attack_ready and in_range
			special = special_ready and in_special_range
		"defensive":
			if not in_range:
				move = direction.normalized()
				run = distance > 250.0
			attack = attack_ready and in_range and (opponent_recovering or not opponent_attacking)
			special = special_ready and in_special_range and opponent_recovering
		"opportunistic":
			if not in_range:
				move = direction.normalized()
				run = distance > 210.0
			attack = attack_ready and in_range and (opponent_recovering or opponent_attacking or tick % 60 == 0)
			special = special_ready and in_special_range and opponent_recovering
		"technical":
			if not in_range:
				move = direction.normalized()
				run = distance > 250.0
			attack = attack_ready and in_range and (opponent_recovering or opponent_attacking or tick % 90 == 0)
			special = special_ready and in_special_range and (opponent_recovering or tick % 180 == 0)
		"long_range":
			if distance < 145.0:
				move = -direction.normalized()
				run = true
			elif distance > 350.0:
				move = direction.normalized()
				run = distance > 430.0
			ranged = bool(observation.get("projectile_ready", false)) and bool(observation.get("in_projectile_range", false))
			attack = attack_ready and in_range and opponent_recovering
			special = special_ready and in_special_range
		"melee":
			if not in_range:
				move = direction.normalized()
				run = distance > 90.0
			attack = attack_ready and in_range
			special = special_ready and in_special_range and tick % 240 == 0
		"support":
			if not in_range:
				move = direction.normalized()
				run = distance > 260.0
			support = ally_needs_support and bool(observation.get("support_ready", false))
			attack = attack_ready and in_range and (ally_needs_support or opponent_recovering or tick % 120 == 0)
			special = special_ready and in_special_range and ally_needs_support
		"control":
			if opponent_attacking and not opponent_recovering:
				move = -direction.normalized()
			else:
				move = direction.normalized() if not in_range else Vector2.ZERO
			attack = attack_ready and in_range and (opponent_recovering or tick % 80 == 0)
			special = special_ready and in_special_range and opponent_recovering
		"combo_specialist":
			if not in_range:
				move = direction.normalized()
				run = distance > 190.0
			attack = (combo_ready or attack_ready and in_range and tick % 15 == 0) and in_range
			special = special_ready and in_special_range and not combo_ready and tick % 90 == 0
		"beginner":
			if not in_range:
				move = Vector2(signf(direction.x), 0.0)
			attack = attack_ready and in_range and tick % 3 == 0
			special = special_ready and in_special_range and tick % 300 == 0
		"adaptive":
			if opponent_attacking and not opponent_recovering:
				move = Vector2.ZERO if retreat_blocked else -direction.normalized()
			else:
				move = direction.normalized() if not in_range else Vector2.ZERO
				run = distance > 220.0 and not opponent_attacking
			attack = attack_ready and in_range and (opponent_recovering or (not opponent_attacking and tick % 30 == 0) or (retreat_blocked and tick % 30 == 0))
			special = special_ready and in_special_range and opponent_recovering
		"random_controlled":
			var random_decision := rng.randf()
			if not in_range and random_decision > 0.12:
				move = direction.normalized()
				run = distance > 170.0 and rng.randf() > 0.5
			attack = attack_ready and in_range and random_decision > 0.35
			special = special_ready and in_special_range and random_decision > 0.72
	return {"move":move, "run":run, "attack":attack, "guard":false, "special":special, "ranged":ranged, "support":support}
