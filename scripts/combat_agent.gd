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
	var opponent_attacking := bool(observation.get("opponent_attacking", false))
	var opponent_recovering := bool(observation.get("opponent_recovering", false))
	var ally_needs_support := bool(observation.get("ally_needs_support", false))
	var combo_ready := bool(observation.get("combo_ready", false))
	var tick := int(observation.get("tick", 0))
	var move := Vector2.ZERO
	var run := false
	var attack := false
	match style_id:
		"aggressive":
			move = direction.normalized() if not in_range else Vector2.ZERO
			run = distance > 170.0 and not in_range
			attack = attack_ready and in_range
		"defensive":
			if not in_range:
				move = direction.normalized()
				run = distance > 250.0
			attack = attack_ready and in_range and (opponent_recovering or not opponent_attacking)
		"opportunistic":
			if not in_range:
				move = direction.normalized()
				run = distance > 210.0
			attack = attack_ready and in_range and (opponent_recovering or opponent_attacking or tick % 60 == 0)
		"technical":
			if not in_range:
				move = direction.normalized()
				run = distance > 250.0
			attack = attack_ready and in_range and (opponent_recovering or opponent_attacking or tick % 90 == 0)
		"long_range":
			if not in_range:
				move = direction.normalized()
				run = distance > 300.0
			attack = attack_ready and in_range and (opponent_recovering or tick % 72 == 0)
		"melee":
			if not in_range:
				move = direction.normalized()
				run = distance > 90.0
			attack = attack_ready and in_range
		"support":
			if not in_range:
				move = direction.normalized()
				run = distance > 260.0
			attack = attack_ready and in_range and (ally_needs_support or opponent_recovering or tick % 120 == 0)
		"control":
			if opponent_attacking and not opponent_recovering:
				move = -direction.normalized()
			else:
				move = direction.normalized() if not in_range else Vector2.ZERO
			attack = attack_ready and in_range and (opponent_recovering or tick % 80 == 0)
		"combo_specialist":
			if not in_range:
				move = direction.normalized()
				run = distance > 190.0
			attack = (combo_ready or attack_ready and in_range and tick % 15 == 0) and in_range
		"beginner":
			if not in_range:
				move = Vector2(signf(direction.x), 0.0)
			attack = attack_ready and in_range and tick % 3 == 0
		"adaptive":
			if opponent_attacking and not opponent_recovering:
				move = -direction.normalized()
			else:
				move = direction.normalized() if not in_range else Vector2.ZERO
				run = distance > 220.0 and not opponent_attacking
			attack = attack_ready and in_range and (opponent_recovering or (not opponent_attacking and tick % 30 == 0))
		"random_controlled":
			var random_decision := rng.randf()
			if not in_range and random_decision > 0.12:
				move = direction.normalized()
				run = distance > 170.0 and rng.randf() > 0.5
			attack = attack_ready and in_range and random_decision > 0.35
	return {"move":move, "run":run, "attack":attack, "guard":false, "special":false}
