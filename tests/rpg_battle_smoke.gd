extends SceneTree

const BattleScript := preload("res://scripts/rpg_battle.gd")
const TEAM := ["ember_fox", "moss_badger", "river_otter", "amber_beetle"]


func _initialize() -> void:
	var rules: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://content/rpg_rules.json"))
	assert(rules.team_sizes.size() == 4 and int(rules.priority_team_size) == 4, "RPG rules must expose 1v1 through priority 4v4")
	for i in range(4):
		assert(int(rules.team_sizes[i]) == i + 1, "RPG team sizes must be contiguous from 1 to 4")
	_test_guard_and_heal()
	_test_formation_protection_and_swap()
	for team_size in [1, 2, 3, 4]:
		var first := _play_match(team_size, 8421)
		var replay := _play_match(team_size, 8421)
		assert(first == replay, "same-seed RPG match must reproduce every state hash for %dv%d" % [team_size, team_size])
	print("rpg_battle_smoke: PASS (1v1–4v4, initiative, guard/heal, formation, ally protection, swaps, legal targets, elimination and replay hashes)")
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


func _test_formation_protection_and_swap() -> void:
	var battle = BattleScript.new(91)
	battle.start_match(2, ["ember_fox", "river_otter"], ["moss_badger", "amber_beetle"])
	assert(battle.legal_targets("blue:1", "protect").has("blue:0"), "protector should be able to select a living ally")
	assert(battle.submit_action("blue:1", "protect", "blue:0").ok, "ally protection should resolve")
	assert(str(battle.combatants["blue:0"].protected_by) == "blue:1", "protection should be visible in battle state")
	assert(not battle.submit_action("blue:1", "strike", "blue:0").ok, "invalid action should be rejected before mutating protection")
	assert(str(battle.combatants["blue:0"].protected_by) == "blue:1" and battle.current_actor_id() == "blue:0", "rejected action should preserve protection and turn order")
	assert(battle.submit_action("blue:0", "pass").ok, "front ally should retain its turn")
	assert(battle.submit_action("red:0", "strike", "blue:0").ok, "enemy strike should resolve against protected ally")
	assert(int(battle.combatants["blue:0"].hp) == 100, "protection should redirect the next strike")
	assert(int(battle.combatants["blue:1"].hp) == 86, "protector should receive the redirected strike")
	assert(str(battle.history.back().target) == "blue:1" and bool(battle.history.back().protected_ally), "history should record the redirected target")
	assert(battle.submit_action("red:1", "pass").ok, "last actor in round should be able to pass")
	assert(battle.current_actor_id() == "blue:1", "next round should return to the fastest living creature")
	assert(battle.submit_action("blue:1", "pass").ok, "protector may take its next activation")
	assert(str(battle.combatants["blue:0"].protected_by).is_empty(), "protection should expire when its source acts again")

	battle = BattleScript.new(92)
	var blue_team: Array[String] = ["ember_fox", "moss_badger", "river_otter", "amber_beetle"]
	var red_team: Array[String] = ["amber_beetle", "river_otter", "moss_badger", "ember_fox"]
	battle.start_match(4, blue_team, red_team)
	assert(int(battle.combatants["blue:0"].formation_slot) == 0 and int(battle.combatants["blue:3"].formation_slot) == 3, "four creatures should fill two front and two rear formation positions")
	assert(not battle.legal_targets("blue:2", "strike").has("red:2"), "melee creature should not bypass a living enemy frontline")
	assert(battle.legal_targets("blue:3", "strike").has("red:2"), "elementalist should be able to target the enemy backline")
	var first_actor := battle.current_actor_id()
	var swap_target := "blue:0" if first_actor != "blue:0" else "blue:1"
	var before_slot := int(battle.combatants[first_actor].formation_slot)
	var target_slot := int(battle.combatants[swap_target].formation_slot)
	assert(battle.submit_action(first_actor, "swap", swap_target).ok, "living allies should exchange formation positions")
	assert(int(battle.combatants[first_actor].formation_slot) == target_slot and int(battle.combatants[swap_target].formation_slot) == before_slot, "swap should exchange both positions")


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
