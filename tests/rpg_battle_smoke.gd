extends SceneTree

const BattleScript := preload("res://scripts/rpg_battle.gd")
const TEAM := ["ember_fox", "moss_badger", "river_otter", "amber_beetle"]


func _initialize() -> void:
	var rules: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://content/rpg_rules.json"))
	assert(rules.team_sizes.size() == 4 and int(rules.priority_team_size) == 4, "RPG rules must expose 1v1 through priority 4v4")
	var profile_catalog: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://content/rpg_fighter_profiles.json"))
	assert(profile_catalog.catalog_version == "0.1.0" and profile_catalog.fighters.size() == 4, "RPG stats should live in a separate versioned profile for each roster species")
	for i in range(4):
		assert(int(rules.team_sizes[i]) == i + 1, "RPG team sizes must be contiguous from 1 to 4")
	_test_guard_and_heal()
	_test_formation_protection_and_swap()
	_test_elemental_status_synergy()
	_test_class_support_synergy()
	_test_environment_and_joint_resources()
	for team_size in [1, 2, 3, 4]:
		var first := _play_match(team_size, 8421)
		var replay := _play_match(team_size, 8421)
		assert(first == replay, "same-seed RPG match must reproduce every state hash for %dv%d" % [team_size, team_size])
	_test_benchmark_fast_mode_hash_parity()
	print("rpg_battle_smoke: PASS (1v1–4v4, initiative, guard/heal, formation, protection, swaps, elemental burn and class synergy, elimination and replay hashes)")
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
	var first_actor_side := first_actor.split(":")[0]
	var swap_target := "%s:0" % first_actor_side if first_actor != "%s:0" % first_actor_side else "%s:1" % first_actor_side
	var before_slot := int(battle.combatants[first_actor].formation_slot)
	var target_slot := int(battle.combatants[swap_target].formation_slot)
	assert(battle.submit_action(first_actor, "swap", swap_target).ok, "living allies should exchange formation positions")
	assert(int(battle.combatants[first_actor].formation_slot) == target_slot and int(battle.combatants[swap_target].formation_slot) == before_slot, "swap should exchange both positions")


func _test_elemental_status_synergy() -> void:
	var first_hash := _run_cinder_synergy_scenario(103)
	var replay_hash := _run_cinder_synergy_scenario(103)
	assert(first_hash == replay_hash, "elemental synergy and status ticks should produce an identical replay hash")
	var battle = BattleScript.new(105)
	var blue_team: Array[String] = ["ember_fox", "moss_badger", "river_otter", "amber_beetle"]
	var red_team: Array[String] = ["amber_beetle", "river_otter", "moss_badger", "ember_fox"]
	battle.start_match(4, blue_team, red_team)
	var riptide_ready := false
	for recipe in battle.available_synergies("blue:2"):
		if str(recipe.id) == "riptide_mist" and str(recipe.partner_id) == "blue:3":
			riptide_ready = true
	assert(riptide_ready and battle.current_actor_id() == "blue:2", "water and wind companions should form a usable synergy on the river otter activation")
	assert(battle.submit_action("blue:2", "synergy", "red:0", "riptide_mist").ok, "water and wind synergy should resolve from its catalog recipe")
	assert(int(battle.combatants["red:0"].hp) == 86, "riptide mist should apply its declared bonus damage")
	assert(str(battle.combatants["red:0"].statuses[0].id) == "dampened", "riptide mist should apply its declared damage-reduction status")
	while battle.current_actor_id() != "red:0":
		var current := battle.current_actor_id()
		assert(not current.is_empty(), "dampened target should reach its next activation")
		assert(battle.submit_action(current, "pass").ok, "setup actors should pass to dampened target")
	assert(int(battle.combatants["red:0"].statuses[0].remaining) == 2, "incoming-strike status should not decay on activation")
	assert(battle.submit_action("red:0", "strike", "blue:0").ok, "dampened creature should still be able to act")
	assert(int(battle.combatants["blue:0"].hp) == 87, "dampened should reduce the creature's next strike by its declared amount")
	assert(int(battle.combatants["red:0"].statuses[0].remaining) == 1, "first incoming strike should consume one dampened charge")
	while battle.current_actor_id() != "red:0":
		var current := battle.current_actor_id()
		assert(not current.is_empty(), "dampened target should reach a second activation")
		assert(battle.submit_action(current, "pass").ok, "actors should pass to the second dampened strike")
	assert(battle.submit_action("red:0", "strike", "blue:0").ok, "dampened target should keep its next action")
	assert(int(battle.combatants["blue:0"].hp) == 74 and battle.combatants["red:0"].statuses.is_empty(), "second affected strike should consume dampened")
	while battle.current_actor_id() != "red:0":
		var current := battle.current_actor_id()
		assert(not current.is_empty(), "attacker should reach an activation after dampened expires")
		assert(battle.submit_action(current, "pass").ok, "actors should pass after dampened expires")
	assert(battle.submit_action("red:0", "strike", "blue:0").ok, "attacker should take its next action without dampened")
	assert(int(battle.combatants["blue:0"].hp) == 58, "expired dampened should no longer reduce attack damage")


func _run_cinder_synergy_scenario(seed: int) -> String:
	var battle = BattleScript.new(seed)
	var blue_team: Array[String] = ["ember_fox", "moss_badger", "river_otter", "amber_beetle"]
	var red_team: Array[String] = ["amber_beetle", "river_otter", "moss_badger", "ember_fox"]
	battle.start_match(4, blue_team, red_team)
	var recipes: Array[Dictionary] = battle.available_synergies("blue:0")
	var cinder_ready := false
	for recipe in recipes:
		if str(recipe.id) == "cinder_squall" and str(recipe.partner_id) == "blue:3":
			cinder_ready = true
	assert(cinder_ready, "fire and wind allies should expose their catalogued elemental synergy")
	assert(battle.legal_targets("blue:0", "synergy", "cinder_squall").has("red:0"), "elemental synergy should expose legal frontline enemy targets")
	while battle.current_actor_id() != "blue:0":
		var current := battle.current_actor_id()
		assert(not current.is_empty(), "battle should reach the Ember Fox activation")
		assert(battle.submit_action(current, "pass").ok, "setup actors should pass")
	var hp_before := int(battle.combatants["red:0"].hp)
	assert(battle.submit_action("blue:0", "synergy", "red:0", "cinder_squall").ok, "catalogued elemental synergy should resolve")
	assert(int(battle.combatants["red:0"].hp) == hp_before - 18, "elemental synergy should apply base attack plus catalogued bonus")
	assert(int(battle.combatants["blue:0"].energy) == 75 and int(battle.combatants["blue:0"].synergy_charges) == 0, "synergy should spend its declared energy and charge")
	assert(int(battle.combatants["blue:3"].energy) == 75 and int(battle.combatants["blue:3"].synergy_charges) == 0, "partner should contribute and pay the same declared cost")
	assert(battle.combatants["red:0"].statuses.size() == 1 and str(battle.combatants["red:0"].statuses[0].id) == "burn", "elemental synergy should apply its declared status")
	while battle.current_actor_id() != "red:0":
		var current := battle.current_actor_id()
		assert(not current.is_empty(), "burning target should retain an activation")
		assert(battle.submit_action(current, "pass").ok, "remaining actors should pass to the burning unit")
	assert(int(battle.combatants["red:0"].hp) == hp_before - 22, "burn should tick at the start of the target activation")
	assert(int(battle.combatants["red:0"].statuses[0].remaining) == 1, "burn should retain one declared activation")
	assert(battle.submit_action("red:0", "pass").ok, "burning target should take its turn")
	while battle.current_actor_id() != "red:0":
		var current := battle.current_actor_id()
		assert(not current.is_empty(), "burning target should survive until its second tick")
		assert(battle.submit_action(current, "pass").ok, "remaining actors should pass to the second burn tick")
	assert(int(battle.combatants["red:0"].hp) == hp_before - 26 and battle.combatants["red:0"].statuses.is_empty(), "burn should expire after its second deterministic activation tick")
	return battle.state_hash()


func _test_class_support_synergy() -> void:
	var battle = BattleScript.new(105)
	var blue_team: Array[String] = ["moss_badger", "river_otter"]
	var red_team: Array[String] = ["ember_fox", "river_otter"]
	battle.start_match(2, blue_team, red_team)
	var recipes: Array[Dictionary] = battle.available_synergies("blue:0")
	var bulwark_ready := false
	for recipe in recipes:
		if str(recipe.id) == "roottide_bulwark" and str(recipe.partner_id) == "blue:1":
			bulwark_ready = true
	assert(bulwark_ready, "guardian and mystic allies should expose their class synergy")
	assert(battle.current_actor_id() == "blue:1", "seed parity should give the Blue river otter first equal-speed priority")
	assert(battle.submit_action("blue:1", "pass").ok, "mystic should pass so the guardian can act after its ally is attacked")
	assert(battle.current_actor_id() == "red:1", "equal-speed river otters should swap priority by seed")
	assert(battle.submit_action("red:1", "strike", "blue:0").ok, "enemy should create a real missing-health state")
	assert(battle.submit_action("red:0", "pass").ok, "faster enemy should pass before the guardian's support action")
	assert(battle.current_actor_id() == "blue:0", "guardian should act after the incoming strike")
	var damaged_hp := int(battle.combatants["blue:0"].hp)
	assert(battle.submit_action("blue:0", "synergy", "blue:0", "roottide_bulwark").ok, "class synergy should heal and reinforce an allied target")
	assert(int(battle.combatants["blue:0"].hp) == mini(100, damaged_hp + 12), "class synergy should heal by its declared amount")
	assert(int(battle.combatants["blue:0"].guard) == 6, "class synergy should grant its declared guard")
	assert(int(battle.combatants["blue:1"].energy) == 70 and int(battle.combatants["blue:1"].synergy_charges) == 0, "class-synergy partner should also pay and consume its charge")


func _test_environment_and_joint_resources() -> void:
	assert(_run_environment_joint_action(110) == _run_environment_joint_action(110), "field-modified joint actions should reproduce the same state hash")
	var battle = BattleScript.new(106)
	var blue_team: Array[String] = ["ember_fox", "moss_badger", "river_otter", "amber_beetle"]
	var red_team: Array[String] = ["amber_beetle", "river_otter", "moss_badger", "ember_fox"]
	battle.start_match(4, blue_team, red_team, "ember_cairn")
	assert(str(battle.get_state().environment_id) == "ember_cairn", "field identity should be part of the deterministic match state")
	while battle.current_actor_id() != "blue:0":
		var current := battle.current_actor_id()
		assert(not current.is_empty(), "field battle should reach the fire creature activation")
		assert(battle.submit_action(current, "pass").ok, "field setup actors should pass")
	battle.combatants["red:0"].protected_by = "red:1"
	battle.combatants["red:1"].protect_target = "red:0"
	battle.combatants["red:1"].guard = 4
	var target_hp := int(battle.combatants["red:0"].hp)
	assert(battle.submit_action("blue:0", "synergy", "red:0", "cinder_squall").ok, "joint elemental action should resolve in an elemental field")
	assert(int(battle.combatants["red:0"].hp) == target_hp and int(battle.combatants["red:1"].hp) == 83, "ember cairn damage should be redirected through protection and reduced by the protector's guard")
	assert(bool(battle.history.back().protected_ally) and str(battle.history.back().target) == "red:1" and int(battle.history.back().amount) == 17, "joint event should record protection, actual target and field/guard-adjusted damage")
	assert(int(battle.combatants["red:1"].guard) == 0 and str(battle.combatants["red:1"].statuses[0].id) == "burn", "joint hit should consume guard and apply its catalogued status to the intercepted target")
	assert(battle.history.back().participants == ["blue:0", "blue:3"], "joint action history should list both contributors")
	assert(int(battle.combatants["blue:0"].energy) == 75 and int(battle.combatants["blue:3"].energy) == 75, "both contributors should pay the declared joint-action cost")
	while battle.current_actor_id() != "red:1":
		var current := battle.current_actor_id()
		assert(not current.is_empty(), "field status test should reach the intercepted target activation")
		assert(battle.submit_action(current, "pass").ok, "remaining field actors should pass to the burning target")
	assert(int(battle.combatants["red:1"].hp) == 79 and int(battle.combatants["red:1"].statuses[0].remaining) == 1, "burn should tick deterministically after the environment/guard/protection resolution")

	battle = BattleScript.new(108)
	var elemental_blue: Array[String] = ["ember_fox", "moss_badger"]
	var elemental_red: Array[String] = ["river_otter", "amber_beetle"]
	battle.start_match(2, elemental_blue, elemental_red, "ember_cairn")
	assert(battle.submit_action("red:0", "strike", "blue:0").ok, "water attacker should resolve in Ember Cairn")
	assert(int(battle.combatants["blue:0"].hp) == 91, "Ember Cairn should apply its declared water damage penalty")
	assert(battle.submit_action("blue:0", "strike", "red:0").ok, "fire attacker should resolve in Ember Cairn")
	assert(int(battle.combatants["red:0"].hp) == 84, "fire field modifier should also affect ordinary strikes")

	battle = BattleScript.new(109)
	var flood_blue: Array[String] = ["river_otter", "ember_fox"]
	var flood_red: Array[String] = ["ember_fox", "amber_beetle"]
	battle.start_match(2, flood_blue, flood_red, "floodplain")
	assert(battle.submit_action("blue:0", "strike", "red:0").ok, "water attacker should resolve in the Floodplain")
	assert(int(battle.combatants["red:0"].hp) == 86, "Floodplain should apply its declared water damage bonus")
	assert(battle.submit_action("blue:1", "pass").ok, "remaining faster allied actor should pass before the enemy")
	assert(battle.submit_action("red:0", "strike", "blue:0").ok, "fire attacker should resolve in the Floodplain")
	assert(int(battle.combatants["blue:0"].hp) == 89, "Floodplain should apply its declared fire damage penalty")
	assert(battle.submit_action("red:1", "pass").ok, "last actor should close the first Floodplain round")
	assert(battle.current_actor_id() == "blue:0" and int(battle.combatants["blue:0"].hp) == 90, "Floodplain should restore one health to water creatures before their next action")

	battle = BattleScript.new(111)
	var finish_blue: Array[String] = ["ember_fox", "amber_beetle"]
	var finish_red: Array[String] = ["moss_badger", "amber_beetle"]
	battle.start_match(2, finish_blue, finish_red, "ember_cairn")
	battle.combatants["red:0"].hp = 15
	battle.combatants["red:1"].hp = 0
	assert(battle.submit_action("blue:0", "synergy", "red:0", "cinder_squall").ok, "joint synergy should resolve when it is a terminal action")
	assert(battle.result.finished and battle.result.winner == "blue" and battle.current_actor_id().is_empty(), "terminal synergy should end the battle before advancing initiative")

	battle = BattleScript.new(107)
	var small_blue: Array[String] = ["ember_fox", "moss_badger"]
	var small_red: Array[String] = ["river_otter", "amber_beetle"]
	battle.start_match(2, small_blue, small_red, "mosslight_grove")
	assert(battle.current_actor_id() == "red:0", "river otter should act first in the grove test")
	assert(battle.submit_action("red:0", "strike", "blue:1").ok, "water creature should damage its mosslight opponent")
	assert(int(battle.combatants["blue:1"].hp) == 89, "initial river strike should create a missing-health target")
	assert(battle.submit_action("blue:0", "pass").ok, "ember fox should pass before mosslight activation")
	assert(battle.current_actor_id() == "blue:1", "wounded water creature should now activate")
	assert(int(battle.combatants["blue:1"].hp) == 91, "mosslight should restore its declared two health before action")
	assert(str(battle.history.back().action) == "environment_heal" and int(battle.history.back().amount) == 2, "environment healing should be explicit in battle history")


func _run_environment_joint_action(seed: int) -> String:
	var battle = BattleScript.new(seed)
	var blue_team: Array[String] = ["ember_fox", "moss_badger", "river_otter", "amber_beetle"]
	var red_team: Array[String] = ["amber_beetle", "river_otter", "moss_badger", "ember_fox"]
	battle.start_match(4, blue_team, red_team, "ember_cairn")
	while battle.current_actor_id() != "blue:0":
		var current := battle.current_actor_id()
		assert(not current.is_empty(), "environment replay should reach its joint-action actor")
		assert(battle.submit_action(current, "pass").ok, "environment replay setup actions should resolve")
	assert(battle.submit_action("blue:0", "synergy", "red:0", "cinder_squall").ok, "environment replay joint action should resolve")
	return battle.state_hash()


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


func _test_benchmark_fast_mode_hash_parity() -> void:
	var full_hashes := _play_match(2, 9137)
	var fast_battle = BattleScript.new(9137, true)
	var blue: Array[String] = [TEAM[0], TEAM[1]]
	var red: Array[String] = [TEAM[3], TEAM[2]]
	fast_battle.start_match(2, blue, red)
	while not fast_battle.result.finished:
		var actor_id := str(fast_battle.current_actor_id())
		var opposing_side := "red" if actor_id.begins_with("blue:") else "blue"
		var response: Dictionary = fast_battle.submit_action(actor_id, "strike", _first_living(fast_battle, opposing_side))
		assert(bool(response.get("ok", false)) and not response.has("state_hash"), "fast benchmark mode should resolve actions without per-action snapshots")
	assert(not full_hashes.is_empty() and full_hashes.back() == fast_battle.state_hash(), "fast benchmark mode must preserve the exact final gameplay state")


func _first_living(battle, side: String) -> String:
	for unit_id in battle.combatants:
		var unit: Dictionary = battle.combatants[unit_id]
		if str(unit.team_id) == side and int(unit.hp) > 0:
			return str(unit_id)
	return ""
