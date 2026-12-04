extends SceneTree

const ProfileStoreScript = preload("res://scripts/profile_store.gd")

var profile_path := "user://arena_ruleset_smoke_profile.json"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for path in [profile_path, profile_path + ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var arena = load("res://scenes/arena.tscn").instantiate()
	arena.profile_path = profile_path
	arena.telemetry_path = "user://arena_ruleset_smoke_telemetry.jsonl"
	root.add_child(arena)
	await process_frame
	for entry in [["ember_fox", 8], ["moss_badger", 10], ["river_otter", 31], ["amber_beetle", 61]]:
		while arena.profile_store.level_for(entry[0]) < int(entry[1]):
			var level: int = arena.profile_store.level_for(entry[0])
			arena.profile_store.grant_xp(entry[0], arena.profile_store.xp_to_next(level))
	arena.player_species_index = 0
	arena._update_player_appearance()
	var exhibition_hash: String = arena._simulation_state_hash()
	arena.arena_ruleset_option.select(1)
	arena._on_arena_ruleset_selected(1)
	assert(arena.casual_arena_mode and not arena.free_arena_mode, "Casual selection must enter its distinct local ruleset")
	assert(arena.active_arena_ruleset == "casual" and not arena.unified_capacity_normalization_enabled, "Casual must use real growth without competitive normalization")
	assert(int(arena.rival_team[0].fighter_index) == 1, "Casual should select the closest experience stratum, then power match")
	assert(int(arena.arena_roster[0]._arena_progression_level) == 8 and float(arena.arena_roster[0].max_hp) > float(arena._base_arena_roster[0].max_hp), "Casual combat stats must apply the persisted creature level")
	var casual_hash: String = arena._simulation_state_hash()
	assert(casual_hash != exhibition_hash, "Casual state hash must identify its mode and level-adjusted roster")
	assert(arena.profile_store.level_for("ember_fox") == 8, "entering Casual must not change persisted progression")

	arena.arena_ruleset_option.select(2)
	arena._on_arena_ruleset_selected(2)
	assert(arena.free_arena_warning.visible, "Free selection must require a visible confirmation warning")
	assert("UNNORMALIZED" in arena.free_arena_warning.title and "levels change combat stats" in arena.free_arena_warning.dialog_text, "Free warning must explain unnormalized level advantage")
	arena.free_arena_warning.canceled.emit()
	assert(arena.active_arena_ruleset == "casual" and arena.arena_ruleset_option.selected == 1, "canceling Free must restore the current mode selection")
	arena.arena_ruleset_option.select(2)
	arena._on_arena_ruleset_selected(2)
	arena.free_arena_warning.confirmed.emit()
	assert(arena.free_arena_mode and not arena.casual_arena_mode and arena.active_arena_ruleset == "free", "confirmation must enter Free mode")
	assert(not arena.unified_capacity_normalization_enabled, "Free must not apply competitive normalization")
	assert(int(arena.arena_roster[0]._arena_progression_level) == 8 and float(arena.arena_roster[0].max_hp) > float(arena._base_arena_roster[0].max_hp), "Free must use persisted level growth")
	var free_hash: String = arena._simulation_state_hash()
	assert(free_hash != casual_hash and free_hash != exhibition_hash, "Free must have its own deterministic state hash")
	assert(arena.profile_store.level_for("ember_fox") == 8, "entering Free must not alter the stored level")
	var matches_before := int(arena.profile_store.get_progress("ember_fox").matches)
	var xp_before := int(arena.profile_store.get_progress("ember_fox").xp_total)
	arena.player_has_engaged = true
	arena._finish_match(true)
	assert(int(arena.profile_store.get_progress("ember_fox").matches) == matches_before + 1, "Free match result must persist normal match history")
	assert(int(arena.profile_store.get_progress("ember_fox").xp_total) == xp_before + 125, "Free match result must persist normal earned XP")
	assert(int(arena.profile_store.level_for("ember_fox")) == 8, "match reward must not rewrite the pre-match progression level")
	arena.arena_ruleset_option.disabled = false
	arena.arena_ruleset_option.select(0)
	arena._on_arena_ruleset_selected(0)
	assert(arena.active_arena_ruleset == "exhibition" and not arena.casual_arena_mode and not arena.free_arena_mode, "Exhibition must be a legal exit from both modes")
	assert(not arena.unified_capacity_normalization_enabled and is_equal_approx(float(arena.arena_roster[0].max_hp), float(arena._base_arena_roster[0].max_hp)), "Exhibition exit must restore the canonical unscaled roster")
	assert(arena.profile_store.level_for("ember_fox") == 8, "mode exit must preserve persisted progression")
	var persisted := ProfileStoreScript.new(profile_path)
	assert(persisted.level_for("ember_fox") == 8 and int(persisted.get_progress("ember_fox").matches) == matches_before + 1, "mode transitions and match reward policy must survive profile reload")
	var rules_hash := _sha256("res://content/arena_matchmaking_rules.json")
	var evidence := {"schema_version": 1, "status": "implementation_verified_local_smoke", "scope": "local AI prototype; no network matchmaking", "rules_sha256": rules_hash, "profile_levels": {"ember_fox": 8, "moss_badger": 10, "river_otter": 31, "amber_beetle": 61}, "casual_rival": str(arena.arena_roster[1].id), "hashes_distinct": {"exhibition_casual": exhibition_hash != casual_hash, "casual_free": casual_hash != free_hash}, "warning_visible_and_cancelable": true, "free_progression_persisted": true, "normalization_enabled": false, "equipment_matching": "inventory and shop persist per-creature charms; Casual/Free matcher and PvE combat do not yet consume equipment"}
	var evidence_file := FileAccess.open("res://.agent/evidence/arena-rulesets-local-v1.json", FileAccess.WRITE)
	assert(evidence_file != null, "could not write ruleset smoke evidence")
	evidence_file.store_string(JSON.stringify(evidence, "\t") + "\n")
	evidence_file.close()
	var report_file := FileAccess.open("res://.agent/evidence/arena-rulesets-local-v1.md", FileAccess.WRITE)
	assert(report_file != null, "could not write ruleset smoke report")
	report_file.store_string("""# Local arena rulesets smoke v1

- Status: local implementation smoke passed; this is not a product gate.
- Casual uses persisted level growth and deterministically selects the nearest experience band, followed by power difference and creature ID.
- Free displays a cancelable unnormalized progression warning, uses the same persisted growth, and records ordinary local XP and match history.
- Exhibition restores the canonical roster; mode transitions leave stored levels intact. Mode hashes differ.
- Competitive normalization remains separately controlled by the COMPETE flow.
- Limitation: persistent equipment and a local shop now exist, but Casual/Free matchmaking does not yet use equipment strata, charms do not affect PvE combat, and online matchmaking is not provided by this local AI prototype.
- Rules hash: `%s`.
- Machine evidence: `arena-rulesets-local-v1.json`.
""" % rules_hash)
	report_file.close()
	arena.ambience_player.stop()
	arena.impact_player.stop()
	arena.boss_audio_player.stop()
	arena.free()
	await create_timer(0.25).timeout
	for path in [profile_path, profile_path + ".tmp", "user://arena_ruleset_smoke_telemetry.jsonl"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("arena_ruleset_smoke: PASS exhibition=%s casual=%s free=%s" % [exhibition_hash, casual_hash, free_hash])
	quit(0)


func _sha256(path: String) -> String:
	var absolute_path := ProjectSettings.globalize_path(path)
	assert(FileAccess.file_exists(path), "could not read ruleset source for evidence hash")
	return FileAccess.get_sha256(absolute_path)
