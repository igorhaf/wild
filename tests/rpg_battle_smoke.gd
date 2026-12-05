extends SceneTree

const BattleScript := preload("res://scripts/rpg_battle.gd")
const TEAM := ["ember_fox", "moss_badger", "river_otter", "amber_beetle"]


func _initialize() -> void:
	var rules: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://content/rpg_rules.json"))
	assert(rules.team_sizes.size() == 4 and int(rules.priority_team_size) == 4, "RPG rules must expose 1v1 through priority 4v4")
	for i in range(4):
		assert(int(rules.team_sizes[i]) == i + 1, "RPG team sizes must be contiguous from 1 to 4")
	_test_guard_and_heal()
	for team_size in [1, 2, 3, 4]:
		var first := _play_match(team_size, 8421)
		var replay := _play_match(team_size, 8421)
		assert(first == replay, "same-seed RPG match must reproduce every state hash for %dv%d" % [team_size, team_size])
	print("rpg_battle_smoke: PASS (1v1–4v4, initiative, guard, healing, legal targets, elimination and deterministic replay)")
	quit(0)


func _test_guard_and_heal() -> void:
	var battle = BattleScript.new(77)
	battle.start_match(2, ["ember_fox", "river_otter"], ["moss_badger", "amber_beetle"])
	assert(battle.current_actor_id() == "blue:1", "faster river otter should lead initiative")
	assert(not battle.submit_action("blue:0", "strike", "red:0").ok, "out-of-turn actor must be rejected")
	assert(not battle.submit_action("blue:1", "strike", "blue:0").ok, "strike cannot target an ally")
	assert(battle.submit_action("blue:1", "guard").ok, "guard should resolve")
	assert(battle.submit_action("blue:0", "pass").ok, "next allied actor should be able to pass")
	assert(battle.current_actor_id() == "red:0", "speed order should continue across both teams")
	var before_hp := int(battle.combatants["blue:1"].hp)
	assert(battle.submit_action("red:0", "strike", "blue:1").ok, "enemy attack should resolve against guarded target")
	assert(int(battle.combatants["blue:1"].hp) == before_hp - 6, "guard should reduce a 14 damage strike by eight")
	while battle.current_actor_id() != "blue:1":
		var current := battle.current_actor_id()
		assert(not current.is_empty(), "battle should still be active before healing check")
		var opposing := "blue" if current.begins_with("red:") else "red"
		var target := _first_living(battle, opposing)
		assert(battle.submit_action(current, "strike", target).ok, "setup attacks must resolve")
	var hp_before_heal := int(battle.combatants["blue:1"].hp)
	assert(battle.submit_action("blue:1", "heal", "blue:1").ok, "living ally may heal itself")
	assert(int(battle.combatants["blue:1"].hp) == mini(100, hp_before_heal + 18), "heal must respect target max health")
	assert(int(battle.combatants["blue:1"].heal_charges) == 1, "healing must consume a limited charge")


func _play_match(team_size: int, seed: int) -> Array[String]:
	var battle = BattleScript.new(seed)
	var blue: Array[String] = []
	var red: Array[String] = []
	for i in range(team_size):
		blue.append(TEAM[i])
		red.append(TEAM[TEAM.size() - 1 - i])
	battle.start_match(team_size, blue, red)
	var hashes: Array[String] = []
	var action_limit := 1200
	while not battle.result.finished and action_limit > 0:
		action_limit -= 1
		var actor_id := battle.current_actor_id()
		assert(not actor_id.is_empty(), "active RPG match must always have a current actor")
		var side := "red" if actor_id.begins_with("blue:") else "blue"
		var target_id := _first_living(battle, side)
		var response: Dictionary = battle.submit_action(actor_id, "strike", target_id)
		assert(response.ok, "valid attack should resolve during match")
		hashes.append(str(response.state_hash))
	assert(action_limit > 0, "RPG match should terminate within action cap")
	assert(battle.result.winner in ["blue", "red", "draw"], "match should report a valid terminal result")
	return hashes


func _first_living(battle, side: String) -> String:
	for unit_id in battle.combatants:
		var unit: Dictionary = battle.combatants[unit_id]
		if str(unit.team_id) == side and int(unit.hp) > 0:
			return str(unit_id)
	return ""
