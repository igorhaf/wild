extends Node2D

enum FighterAnim { IDLE, MOVE, ATTACK, DASH, HIT, KNOCKOUT, GUARD, CHANNELING, RUN, JUMP, FALL, LAND, COUNTER, KNOCKED_DOWN, RECOVER }

const AMBIENCE_AUDIO: AudioStreamWAV = preload("res://assets/audio/arena_ambience.wav")
const ARENA_MUSIC_AUDIO: AudioStreamWAV = preload("res://assets/audio/music_arena_verdant_ring.wav")
const IMPACT_AUDIO: AudioStreamWAV = preload("res://assets/audio/creature_impact.wav")
const ROOTBACK_WARNING_AUDIO: AudioStreamWAV = preload("res://assets/audio/rootback_warning.wav")
const ROOTBACK_IMPACT_AUDIO: AudioStreamWAV = preload("res://assets/audio/rootback_impact.wav")
const ProfileStoreScript = preload("res://scripts/profile_store.gd")
const TournamentBracketScript = preload("res://scripts/tournament_bracket.gd")
const CombatAgentScript = preload("res://scripts/combat_agent.gd")
const CompetitiveCapacityScript = preload("res://scripts/competitive_capacity.gd")
const EquipmentInventoryScript = preload("res://scripts/equipment_inventory.gd")

const ARENA_RECT := Rect2(46.0, 136.0, 548.0, 196.0)
const ENEMY_SPEED := 112.0
const RIVAL_REACH := 88.0
const AI_PROJECTILE_MIN_RANGE := 145.0
const HURTBOX_SIZE := Vector2(56.0, 82.0)
const COMBO_FOLLOWUP_REACH_BONUS := 20.0
const COMBAT_TICK_RATE := 60
const COMBAT_TICK_DELTA := 1.0 / float(COMBAT_TICK_RATE)

var player: Node2D
var rival: Node2D
var player_sprite: Sprite2D
var rival_sprite: Sprite2D
var _player_hp_storage := 100.0
var _rival_hp_storage := 100.0
var player_hp: float:
	get:
		return float(player_team[0].hp) if not player_team.is_empty() else _player_hp_storage
	set(value):
		_player_hp_storage = value
		if not player_team.is_empty():
			var primary: Dictionary = player_team[0]
			primary.hp = value
			player_team[0] = primary
var rival_hp: float:
	get:
		return float(rival_team[0].hp) if not rival_team.is_empty() else _rival_hp_storage
	set(value):
		_rival_hp_storage = value
		if not rival_team.is_empty():
			var primary: Dictionary = rival_team[0]
			primary.hp = value
			rival_team[0] = primary
var _player_energy_storage := 100.0
var _rival_energy_storage := 100.0
var player_energy: float:
	get:
		return float(player_team[0].energy) if not player_team.is_empty() else _player_energy_storage
	set(value):
		_player_energy_storage = value
		if not player_team.is_empty():
			var primary: Dictionary = player_team[0]
			primary.energy = value
			player_team[0] = primary
var rival_energy: float:
	get:
		return float(rival_team[0].energy) if not rival_team.is_empty() else _rival_energy_storage
	set(value):
		_rival_energy_storage = value
		if not rival_team.is_empty():
			var primary: Dictionary = rival_team[0]
			primary.energy = value
			rival_team[0] = primary
var _player_species_index_storage := 0
var player_species_index: int:
	get:
		return int(_primary_combatant_field(player_team, "fighter_index", _player_species_index_storage))
	set(value):
		_player_species_index_storage = value
		_set_primary_combatant_field(player_team, "fighter_index", value)
var profile_path := "user://anima_wilds_profile.json"
var equipment_inventory_path := "user://anima_wilds_inventory.json"
var profile_store
var equipment_inventory
var arena_roster: Array = []
var _base_arena_roster: Array = []
var player_team: Array[Dictionary] = []
var rival_team: Array[Dictionary] = []
var all_combatants: Array[Dictionary] = []
var arena_team_size := 2
var free_for_all_mode := false
var survival_mode := false
var survival_wave_index := 0
var survival_damage_multiplier := 1.0
var survival_wave_pending := false
var survival_minigame_mode := false
var survival_minigame_completed := false
var survival_wave_limit := 0
var survival_minigame_difficulty := 1
var boss_challenge_mode := false
var cooperative_boss_mode := false
var ai_only_mode := false
var local_duel_mode := false
var ai_only_rival_special_queued := false
var ai_blue_agent
var ai_red_agent
var ai_decision_trace_enabled := false
var ai_decision_trace: Array = []
var ai_special_phase_trace_enabled := false
var ai_special_phase_trace: Array[Dictionary] = []
var ai_only_blue_special_due_this_tick := false
var ai_only_red_special_due_this_tick := false
var ai_only_blue_special_elapsed_before_tick := 0.0
var ai_only_red_special_elapsed_before_tick := 0.0
var free_training_mode := false
var casual_arena_mode := false
var free_arena_mode := false
var active_arena_ruleset := "exhibition"
var arena_matchmaking_rules: Dictionary = {}
var progression_combat_growth: Dictionary = {}
var arena_ruleset_option: OptionButton
var free_arena_warning: ConfirmationDialog
var arena_mode_button_ref: Button
var local_duel_button_ref: Button
var tournament_active := false
var tournament_record: Dictionary = {}
var tournament_current_match_id := ""
var tournament_player_id := "human_player"
var tournament_record_path := ""
var tournament_seed := 0
var tournament_original_player_species_index := 0
var tournament_bracket
var competitive_trial_active := false
var competitive_trial_original_species_index := 0
var competitive_trial_original_team_size := 2
var competitive_trial_original_rival_index := 1
var competitive_trial_original_class_fused := false
var competitive_trial_original_element_fused := false
var competitive_trial_original_rival_class_fused := false
var competitive_trial_original_rival_element_fused := false
var competitive_trial_original_evolved := false
var competitive_trial_rules: Dictionary = {}
var competitive_loadout_source_rules: Dictionary = {}
var competitive_equipment_catalog: Dictionary = {}
var competitive_loadout_backdrop: ColorRect
var competitive_trial_button: Button
var competitive_loadout_popup: PopupPanel
var competitive_species_option: OptionButton
var competitive_class_option: OptionButton
var competitive_element_option: OptionButton
var competitive_class_fusion_option: OptionButton
var competitive_element_fusion_option: OptionButton
var competitive_equipment_option: OptionButton
var competitive_start_button: Button
var telemetry_path := "user://telemetry/arena-matches.jsonl"
var telemetry_enabled := true
var combat_benchmark_fast_mode := false
var match_telemetry: Dictionary = {}
var training_dummy_recovery_timer := 0.0
var training_damage_total := 0.0
var training_best_combo := 0
var boss_phase := 1
var boss_attack_cycle := 0
var boss_attack_cooldown := 1.0
var boss_telegraph_remaining := 0.0
var boss_telegraph_pattern := ""
var boss_vulnerable_timer := 0.0
var evolution_catalog: Dictionary = {}
var class_catalog: Dictionary = {}
var element_catalog: Dictionary = {}
var class_fusion_catalog: Dictionary = {}
var element_fusion_catalog: Dictionary = {}
var class_capacity_cache: Dictionary = {}
var combat_tuning: Dictionary = {}
var _class_fused_storage := false
var _element_fused_storage := false
var _rival_class_fused_storage := false
var _rival_element_fused_storage := false
var class_fused: bool:
	get:
		return bool(_primary_combatant_field(player_team, "class_fused", _class_fused_storage))
	set(value):
		_class_fused_storage = value
		_set_primary_combatant_field(player_team, "class_fused", value)
var element_fused: bool:
	get:
		return bool(_primary_combatant_field(player_team, "element_fused", _element_fused_storage))
	set(value):
		_element_fused_storage = value
		_set_primary_combatant_field(player_team, "element_fused", value)
var rival_class_fused: bool:
	get:
		return bool(_primary_combatant_field(rival_team, "class_fused", _rival_class_fused_storage))
	set(value):
		_rival_class_fused_storage = value
		_set_primary_combatant_field(rival_team, "class_fused", value)
var rival_element_fused: bool:
	get:
		return bool(_primary_combatant_field(rival_team, "element_fused", _rival_element_fused_storage))
	set(value):
		_rival_element_fused_storage = value
		_set_primary_combatant_field(rival_team, "element_fused", value)
var class_capacity_normalization_enabled := false
var unified_capacity_normalization_enabled := false
var _player_is_evolved_storage := false
var player_is_evolved: bool:
	get:
		return bool(_primary_combatant_field(player_team, "evolved", _player_is_evolved_storage))
	set(value):
		_player_is_evolved_storage = value
		_set_primary_combatant_field(player_team, "evolved", value)
var _player_facing_storage := 1.0
var _rival_facing_storage := -1.0
var player_facing: float:
	get:
		return float(_primary_combatant_field(player_team, "facing", _player_facing_storage))
	set(value):
		_player_facing_storage = value
		_set_primary_combatant_field(player_team, "facing", value)
var rival_facing: float:
	get:
		return float(_primary_combatant_field(rival_team, "facing", _rival_facing_storage))
	set(value):
		_rival_facing_storage = value
		_set_primary_combatant_field(rival_team, "facing", value)
		if is_instance_valid(rival_sprite):
			rival_sprite.flip_h = value < 0.0
var _rival_input_direction_storage := Vector2.ZERO
var rival_input_direction: Vector2:
	get:
		return _primary_combatant_field(rival_team, "input_direction", _rival_input_direction_storage)
	set(value):
		_rival_input_direction_storage = value
		_set_primary_combatant_field(rival_team, "input_direction", value)
var _rival_guarding_storage := false
var rival_guarding: bool:
	get:
		return bool(_primary_combatant_field(rival_team, "guarding", _rival_guarding_storage))
	set(value):
		_rival_guarding_storage = value
		_set_primary_combatant_field(rival_team, "guarding", value)
var _rival_dash_invulnerability_storage := 0.0
var rival_dash_invulnerability_timer: float:
	get:
		return float(_primary_combatant_field(rival_team, "dash_invulnerability", _rival_dash_invulnerability_storage))
	set(value):
		_rival_dash_invulnerability_storage = value
		_set_primary_combatant_field(rival_team, "dash_invulnerability", value)
var player_is_moving := false
var _player_has_engaged_storage := false
var player_has_engaged: bool:
	get:
		return bool(_primary_combatant_field(player_team, "engaged", _player_has_engaged_storage))
	set(value):
		_player_has_engaged_storage = value
		_set_primary_combatant_field(player_team, "engaged", value)
var player_input_direction := Vector2.ZERO
var player_run_requested := false
var _player_is_running_storage := false
var _player_air_height_storage := 0.0
var _player_jump_velocity_storage := 0.0
var _player_jump_gravity_storage := 920.0
var _player_landing_timer_storage := 0.0
var _counter_window_timer_storage := 0.0
var _counter_attack_flash_storage := 0.0
var player_is_running: bool:
	get:
		return bool(_primary_combatant_field(player_team, "is_running", _player_is_running_storage))
	set(value):
		_player_is_running_storage = value
		_set_primary_combatant_field(player_team, "is_running", value)
var player_air_height: float:
	get:
		return float(_primary_combatant_field(player_team, "air_height", _player_air_height_storage))
	set(value):
		_player_air_height_storage = value
		_set_primary_combatant_field(player_team, "air_height", value)
var player_jump_velocity: float:
	get:
		return float(_primary_combatant_field(player_team, "jump_velocity", _player_jump_velocity_storage))
	set(value):
		_player_jump_velocity_storage = value
		_set_primary_combatant_field(player_team, "jump_velocity", value)
var player_jump_gravity: float:
	get:
		return float(_primary_combatant_field(player_team, "jump_gravity", _player_jump_gravity_storage))
	set(value):
		_player_jump_gravity_storage = value
		_set_primary_combatant_field(player_team, "jump_gravity", value)
var player_landing_timer: float:
	get:
		return float(_primary_combatant_field(player_team, "landing_timer", _player_landing_timer_storage))
	set(value):
		_player_landing_timer_storage = value
		_set_primary_combatant_field(player_team, "landing_timer", value)
var counter_window_timer: float:
	get:
		return float(_primary_combatant_field(player_team, "counter_window", _counter_window_timer_storage))
	set(value):
		_counter_window_timer_storage = value
		_set_primary_combatant_field(player_team, "counter_window", value)
var counter_attack_flash: float:
	get:
		return float(_primary_combatant_field(player_team, "counter_flash", _counter_attack_flash_storage))
	set(value):
		_counter_attack_flash_storage = value
		_set_primary_combatant_field(player_team, "counter_flash", value)
var hitstop_ticks_remaining := 0
var _player_stagger_meter_storage := 0.0
var _rival_stagger_meter_storage := 0.0
var _player_knockdown_timer_storage := 0.0
var _rival_knockdown_timer_storage := 0.0
var _player_recovery_invulnerability_timer_storage := 0.0
var _rival_recovery_invulnerability_timer_storage := 0.0
var _player_hitstun_timer_storage := 0.0
var _rival_hitstun_timer_storage := 0.0
var _player_guarding_storage := false
var _player_status_timers_storage: Dictionary = {}
var _rival_status_timers_storage: Dictionary = {}
var player_stagger_meter: float:
	get:
		return float(_primary_combatant_field(player_team, "stagger_meter", _player_stagger_meter_storage))
	set(value):
		_player_stagger_meter_storage = value
		_set_primary_combatant_field(player_team, "stagger_meter", value)
var rival_stagger_meter: float:
	get:
		return float(_primary_combatant_field(rival_team, "stagger_meter", _rival_stagger_meter_storage))
	set(value):
		_rival_stagger_meter_storage = value
		_set_primary_combatant_field(rival_team, "stagger_meter", value)
var player_knockdown_timer: float:
	get:
		return float(_primary_combatant_field(player_team, "knockdown", _player_knockdown_timer_storage))
	set(value):
		_player_knockdown_timer_storage = value
		_set_primary_combatant_field(player_team, "knockdown", value)
var rival_knockdown_timer: float:
	get:
		return float(_primary_combatant_field(rival_team, "knockdown", _rival_knockdown_timer_storage))
	set(value):
		_rival_knockdown_timer_storage = value
		_set_primary_combatant_field(rival_team, "knockdown", value)
var player_recovery_invulnerability_timer: float:
	get:
		return float(_primary_combatant_field(player_team, "recovery_invulnerability", _player_recovery_invulnerability_timer_storage))
	set(value):
		_player_recovery_invulnerability_timer_storage = value
		_set_primary_combatant_field(player_team, "recovery_invulnerability", value)
var rival_recovery_invulnerability_timer: float:
	get:
		return float(_primary_combatant_field(rival_team, "recovery_invulnerability", _rival_recovery_invulnerability_timer_storage))
	set(value):
		_rival_recovery_invulnerability_timer_storage = value
		_set_primary_combatant_field(rival_team, "recovery_invulnerability", value)
var _guard_input_held_storage := false
var guard_input_held: bool:
	get:
		return bool(_primary_combatant_field(player_team, "guard_input_held", _guard_input_held_storage))
	set(value):
		_guard_input_held_storage = value
		_set_primary_combatant_field(player_team, "guard_input_held", value)
var simulation_tick := 0
var combat_commands: Array[Dictionary] = []
var rival_combat_commands: Array[Dictionary] = []
var command_log: Array[Dictionary] = []
var rival_status_timers: Dictionary:
	get:
		return _primary_combatant_field(rival_team, "status_timers", _rival_status_timers_storage)
	set(value):
		_rival_status_timers_storage = value
		_set_primary_combatant_field(rival_team, "status_timers", value)
var player_status_timers: Dictionary:
	get:
		return _primary_combatant_field(player_team, "status_timers", _player_status_timers_storage)
	set(value):
		_player_status_timers_storage = value
		_set_primary_combatant_field(player_team, "status_timers", value)
var _rival_burn_tick_storage := 0.0
var rival_burn_tick: float:
	get:
		return float(_primary_combatant_field(rival_team, "burn_tick", _rival_burn_tick_storage))
	set(value):
		_rival_burn_tick_storage = value
		_set_primary_combatant_field(rival_team, "burn_tick", value)
var _berserker_stacks_storage := 0
var _rival_berserker_stacks_storage := 0
var berserker_stacks: int:
	get:
		return int(_primary_combatant_field(player_team, "class_stacks", _berserker_stacks_storage))
	set(value):
		_berserker_stacks_storage = value
		_set_primary_combatant_field(player_team, "class_stacks", value)
var rival_berserker_stacks: int:
	get:
		return int(_primary_combatant_field(rival_team, "class_stacks", _rival_berserker_stacks_storage))
	set(value):
		_rival_berserker_stacks_storage = value
		_set_primary_combatant_field(rival_team, "class_stacks", value)
var ai_only_player_snapshot_position := Vector2.ZERO
var ai_only_rival_snapshot_position := Vector2.ZERO
var _player_attack_cd_storage := 0.0
var _rival_attack_cd_storage := 0.0
var player_attack_cd: float:
	get:
		return float(player_team[0].attack_cooldown) if not player_team.is_empty() else _player_attack_cd_storage
	set(value):
		_player_attack_cd_storage = value
		if not player_team.is_empty():
			var primary: Dictionary = player_team[0]
			primary.attack_cooldown = value
			player_team[0] = primary
var rival_attack_cd: float:
	get:
		return float(rival_team[0].attack_cooldown) if not rival_team.is_empty() else _rival_attack_cd_storage
	set(value):
		_rival_attack_cd_storage = value
		if not rival_team.is_empty():
			var primary: Dictionary = rival_team[0]
			primary.attack_cooldown = value
			rival_team[0] = primary
var _dash_cd_storage := 0.0
var _dash_invulnerability_timer_storage := 0.0
var _player_dash_animation_timer_storage := 0.0
var _player_dash_animation_elapsed_storage := 0.0
var _player_dash_direction_storage := Vector2.ZERO
var _player_dash_move_pending_storage := false
var _player_projectile_cd_storage := 0.0
var _rival_projectile_cd_storage := 0.0
var dash_cd: float:
	get:
		return float(_primary_combatant_field(player_team, "dash_cooldown", _dash_cd_storage))
	set(value):
		_dash_cd_storage = value
		_set_primary_combatant_field(player_team, "dash_cooldown", value)
var dash_invulnerability_timer: float:
	get:
		return float(_primary_combatant_field(player_team, "dash_invulnerability", _dash_invulnerability_timer_storage))
	set(value):
		_dash_invulnerability_timer_storage = value
		_set_primary_combatant_field(player_team, "dash_invulnerability", value)
var player_dash_animation_timer: float:
	get:
		return float(_primary_combatant_field(player_team, "dash_animation_remaining", _player_dash_animation_timer_storage))
	set(value):
		_player_dash_animation_timer_storage = value
		_set_primary_combatant_field(player_team, "dash_animation_remaining", value)
var player_dash_animation_elapsed: float:
	get:
		return float(_primary_combatant_field(player_team, "dash_elapsed", _player_dash_animation_elapsed_storage))
	set(value):
		_player_dash_animation_elapsed_storage = value
		_set_primary_combatant_field(player_team, "dash_elapsed", value)
var player_dash_direction: Vector2:
	get:
		var direction: Vector2 = _primary_combatant_field(player_team, "dash_direction", _player_dash_direction_storage)
		return direction
	set(value):
		_player_dash_direction_storage = value
		_set_primary_combatant_field(player_team, "dash_direction", value)
var player_dash_move_pending: bool:
	get:
		return bool(_primary_combatant_field(player_team, "dash_move_pending", _player_dash_move_pending_storage))
	set(value):
		_player_dash_move_pending_storage = value
		_set_primary_combatant_field(player_team, "dash_move_pending", value)
var _special_cd_storage := 0.0
var _rival_special_cd_storage := 0.0
var _player_special_elapsed_storage := 0.0
var _player_special_duration_storage := 0.0
var _player_special_windup_storage := 0.0
var _player_special_impact_storage := 0.0
var _player_special_pending_storage := false
var _rival_special_elapsed_storage := 0.0
var _rival_special_duration_storage := 0.0
var _rival_special_pending_storage := false
var _special_flash_storage := 0.0
var special_cd: float:
	get:
		return float(_primary_combatant_field(player_team, "special_cooldown", _special_cd_storage))
	set(value):
		_special_cd_storage = value
		_set_primary_combatant_field(player_team, "special_cooldown", value)
var player_projectile_cd: float:
	get:
		return float(_primary_combatant_field(player_team, "projectile_cooldown", _player_projectile_cd_storage))
	set(value):
		_player_projectile_cd_storage = value
		_set_primary_combatant_field(player_team, "projectile_cooldown", value)
var rival_projectile_cd: float:
	get:
		return float(_primary_combatant_field(rival_team, "projectile_cooldown", _rival_projectile_cd_storage))
	set(value):
		_rival_projectile_cd_storage = value
		_set_primary_combatant_field(rival_team, "projectile_cooldown", value)
var projectiles: Array[Dictionary] = []
var _player_attack_flash_storage := 0.0
var _rival_attack_flash_storage := 0.0
var player_attack_flash: float:
	get:
		return float(_primary_combatant_field(player_team, "attack_flash", _player_attack_flash_storage))
	set(value):
		_player_attack_flash_storage = value
		_set_primary_combatant_field(player_team, "attack_flash", value)
var rival_attack_flash: float:
	get:
		return float(_primary_combatant_field(rival_team, "attack_flash", _rival_attack_flash_storage))
	set(value):
		_rival_attack_flash_storage = value
		_set_primary_combatant_field(rival_team, "attack_flash", value)
var player_special_elapsed: float:
	get:
		return float(_primary_combatant_field(player_team, "special_elapsed", _player_special_elapsed_storage))
	set(value):
		_player_special_elapsed_storage = value
		_set_primary_combatant_field(player_team, "special_elapsed", value)
var player_special_duration: float:
	get:
		return float(_primary_combatant_field(player_team, "special_duration", _player_special_duration_storage))
	set(value):
		_player_special_duration_storage = value
		_set_primary_combatant_field(player_team, "special_duration", value)
var player_special_windup: float:
	get:
		return float(_primary_combatant_field(player_team, "special_startup", _player_special_windup_storage))
	set(value):
		_player_special_windup_storage = value
		_set_primary_combatant_field(player_team, "special_startup", value)
var player_special_impact: float:
	get:
		return float(_primary_combatant_field(player_team, "special_active", _player_special_impact_storage))
	set(value):
		_player_special_impact_storage = value
		_set_primary_combatant_field(player_team, "special_active", value)
var player_special_pending: bool:
	get:
		return bool(_primary_combatant_field(player_team, "special_pending", _player_special_pending_storage))
	set(value):
		_player_special_pending_storage = value
		_set_primary_combatant_field(player_team, "special_pending", value)
var rival_special_cd: float:
	get:
		return float(_primary_combatant_field(rival_team, "special_cooldown", _rival_special_cd_storage))
	set(value):
		_rival_special_cd_storage = value
		_set_primary_combatant_field(rival_team, "special_cooldown", value)
var rival_special_elapsed: float:
	get:
		return float(_primary_combatant_field(rival_team, "special_elapsed", _rival_special_elapsed_storage))
	set(value):
		_rival_special_elapsed_storage = value
		_set_primary_combatant_field(rival_team, "special_elapsed", value)
var rival_special_duration: float:
	get:
		return float(_primary_combatant_field(rival_team, "special_duration", _rival_special_duration_storage))
	set(value):
		_rival_special_duration_storage = value
		_set_primary_combatant_field(rival_team, "special_duration", value)
var rival_special_pending: bool:
	get:
		return bool(_primary_combatant_field(rival_team, "special_pending", _rival_special_pending_storage))
	set(value):
		_rival_special_pending_storage = value
		_set_primary_combatant_field(rival_team, "special_pending", value)
var player_hitstun_timer: float:
	get:
		return float(_primary_combatant_field(player_team, "hitstun", _player_hitstun_timer_storage))
	set(value):
		_player_hitstun_timer_storage = value
		_set_primary_combatant_field(player_team, "hitstun", value)
var rival_hitstun_timer: float:
	get:
		return float(_primary_combatant_field(rival_team, "hitstun", _rival_hitstun_timer_storage))
	set(value):
		_rival_hitstun_timer_storage = value
		_set_primary_combatant_field(rival_team, "hitstun", value)
var _player_burn_tick_storage := 0.0
var player_burn_tick: float:
	get:
		return float(_primary_combatant_field(player_team, "burn_tick", _player_burn_tick_storage))
	set(value):
		_player_burn_tick_storage = value
		_set_primary_combatant_field(player_team, "burn_tick", value)
var _player_attack_elapsed_storage := 0.0
var _rival_attack_elapsed_storage := 0.0
var _player_attack_duration_storage := 0.0
var _rival_attack_duration_storage := 0.0
var _player_attack_windup_storage := 0.0
var _player_attack_impact_storage := 0.0
var _player_attack_pending_storage := false
var _player_attack_resolved_storage := false
var _player_attack_connected_storage := false
var _player_attack_heavy_storage := false
var _player_attack_vertical_direction_storage := 0
var _player_attack_damage_scale_storage := 1.0
var _player_combo_step_storage := 0
var _rival_attack_pending_storage := false
var _rival_attack_resolved_storage := false
var _rival_attack_connected_storage := false
var _rival_attack_damage_scale_storage := 1.0
var _rival_combo_step_storage := 0
var player_attack_elapsed: float:
	get:
		return float(_primary_combatant_field(player_team, "attack_elapsed", _player_attack_elapsed_storage))
	set(value):
		_player_attack_elapsed_storage = value
		_set_primary_combatant_field(player_team, "attack_elapsed", value)
var player_attack_duration: float:
	get:
		return float(_primary_combatant_field(player_team, "attack_duration", _player_attack_duration_storage))
	set(value):
		_player_attack_duration_storage = value
		_set_primary_combatant_field(player_team, "attack_duration", value)
var player_attack_windup: float:
	get:
		return float(_primary_combatant_field(player_team, "attack_startup", _player_attack_windup_storage))
	set(value):
		_player_attack_windup_storage = value
		_set_primary_combatant_field(player_team, "attack_startup", value)
var player_attack_impact: float:
	get:
		return float(_primary_combatant_field(player_team, "attack_active", _player_attack_impact_storage))
	set(value):
		_player_attack_impact_storage = value
		_set_primary_combatant_field(player_team, "attack_active", value)
var player_attack_pending: bool:
	get:
		return bool(_primary_combatant_field(player_team, "attack_pending", _player_attack_pending_storage))
	set(value):
		_player_attack_pending_storage = value
		_set_primary_combatant_field(player_team, "attack_pending", value)
var player_attack_resolved: bool:
	get:
		return bool(_primary_combatant_field(player_team, "attack_resolved", _player_attack_resolved_storage))
	set(value):
		_player_attack_resolved_storage = value
		_set_primary_combatant_field(player_team, "attack_resolved", value)
var player_attack_connected: bool:
	get:
		return bool(_primary_combatant_field(player_team, "attack_connected", _player_attack_connected_storage))
	set(value):
		_player_attack_connected_storage = value
		_set_primary_combatant_field(player_team, "attack_connected", value)
var player_attack_heavy: bool:
	get:
		return bool(_primary_combatant_field(player_team, "attack_heavy", _player_attack_heavy_storage))
	set(value):
		_player_attack_heavy_storage = value
		_set_primary_combatant_field(player_team, "attack_heavy", value)
var player_attack_vertical_direction: int:
	get:
		return int(_primary_combatant_field(player_team, "attack_vertical_direction", _player_attack_vertical_direction_storage))
	set(value):
		_player_attack_vertical_direction_storage = value
		_set_primary_combatant_field(player_team, "attack_vertical_direction", value)
var player_attack_damage_scale: float:
	get:
		return float(_primary_combatant_field(player_team, "attack_damage_scale", _player_attack_damage_scale_storage))
	set(value):
		_player_attack_damage_scale_storage = value
		_set_primary_combatant_field(player_team, "attack_damage_scale", value)
var player_combo_step: int:
	get:
		return int(_primary_combatant_field(player_team, "attack_combo_step", _player_combo_step_storage))
	set(value):
		_player_combo_step_storage = value
		_set_primary_combatant_field(player_team, "attack_combo_step", value)
var player_guarding: bool:
	get:
		return bool(_primary_combatant_field(player_team, "guarding", _player_guarding_storage))
	set(value):
		_player_guarding_storage = value
		_set_primary_combatant_field(player_team, "guarding", value)
var rival_attack_elapsed: float:
	get:
		return float(_primary_combatant_field(rival_team, "attack_elapsed", _rival_attack_elapsed_storage))
	set(value):
		_rival_attack_elapsed_storage = value
		_set_primary_combatant_field(rival_team, "attack_elapsed", value)
var rival_attack_duration: float:
	get:
		return float(_primary_combatant_field(rival_team, "attack_duration", _rival_attack_duration_storage))
	set(value):
		_rival_attack_duration_storage = value
		_set_primary_combatant_field(rival_team, "attack_duration", value)
var rival_attack_pending: bool:
	get:
		return bool(_primary_combatant_field(rival_team, "attack_pending", _rival_attack_pending_storage))
	set(value):
		_rival_attack_pending_storage = value
		_set_primary_combatant_field(rival_team, "attack_pending", value)
var rival_attack_resolved: bool:
	get:
		return bool(_primary_combatant_field(rival_team, "attack_resolved", _rival_attack_resolved_storage))
	set(value):
		_rival_attack_resolved_storage = value
		_set_primary_combatant_field(rival_team, "attack_resolved", value)
var rival_attack_connected: bool:
	get:
		return bool(_primary_combatant_field(rival_team, "attack_connected", _rival_attack_connected_storage))
	set(value):
		_rival_attack_connected_storage = value
		_set_primary_combatant_field(rival_team, "attack_connected", value)
var rival_attack_damage_scale: float:
	get:
		return float(_primary_combatant_field(rival_team, "attack_damage_scale", _rival_attack_damage_scale_storage))
	set(value):
		_rival_attack_damage_scale_storage = value
		_set_primary_combatant_field(rival_team, "attack_damage_scale", value)
var rival_combo_step: int:
	get:
		return int(_primary_combatant_field(rival_team, "attack_combo_step", _rival_combo_step_storage))
	set(value):
		_rival_combo_step_storage = value
		_set_primary_combatant_field(rival_team, "attack_combo_step", value)
var _player_hit_flash_storage := 0.0
var _rival_hit_flash_storage := 0.0
var _player_hit_elapsed_storage := 0.0
var _rival_hit_elapsed_storage := 0.0
var _player_animation_state_storage: FighterAnim = FighterAnim.IDLE
var _rival_animation_state_storage: FighterAnim = FighterAnim.IDLE
var _player_animation_time_storage := 0.0
var _rival_animation_time_storage := 0.0
var player_hit_flash: float:
	get:
		return float(_primary_combatant_field(player_team, "hit_flash", _player_hit_flash_storage))
	set(value):
		_player_hit_flash_storage = value
		_set_primary_combatant_field(player_team, "hit_flash", value)
var rival_hit_flash: float:
	get:
		return float(_primary_combatant_field(rival_team, "hit_flash", _rival_hit_flash_storage))
	set(value):
		_rival_hit_flash_storage = value
		_set_primary_combatant_field(rival_team, "hit_flash", value)
var player_hit_elapsed: float:
	get:
		return float(_primary_combatant_field(player_team, "hit_elapsed", _player_hit_elapsed_storage))
	set(value):
		_player_hit_elapsed_storage = value
		_set_primary_combatant_field(player_team, "hit_elapsed", value)
var rival_hit_elapsed: float:
	get:
		return float(_primary_combatant_field(rival_team, "hit_elapsed", _rival_hit_elapsed_storage))
	set(value):
		_rival_hit_elapsed_storage = value
		_set_primary_combatant_field(rival_team, "hit_elapsed", value)
var player_animation_state: FighterAnim:
	get:
		return int(_primary_combatant_field(player_team, "animation_state", _player_animation_state_storage))
	set(value):
		_player_animation_state_storage = value
		_set_primary_combatant_field(player_team, "animation_state", value)
var rival_animation_state: FighterAnim:
	get:
		return int(_primary_combatant_field(rival_team, "animation_state", _rival_animation_state_storage))
	set(value):
		_rival_animation_state_storage = value
		_set_primary_combatant_field(rival_team, "animation_state", value)
var player_animation_time: float:
	get:
		return float(_primary_combatant_field(player_team, "animation_time", _player_animation_time_storage))
	set(value):
		_player_animation_time_storage = value
		_set_primary_combatant_field(player_team, "animation_time", value)
var rival_animation_time: float:
	get:
		return float(_primary_combatant_field(rival_team, "animation_time", _rival_animation_time_storage))
	set(value):
		_rival_animation_time_storage = value
		_set_primary_combatant_field(rival_team, "animation_time", value)
var special_flash: float:
	get:
		return float(_primary_combatant_field(player_team, "special_flash", _special_flash_storage))
	set(value):
		_special_flash_storage = value
		_set_primary_combatant_field(player_team, "special_flash", value)
var elapsed := 0.0
var ended := false
var particles: Array[Dictionary] = []
var ui: CanvasLayer
var controls_settings: Node
var controls_panel: PanelContainer
var controls_rows: VBoxContainer
var remap_action_pending := ""
var player_bar: ColorRect
var rival_bar: ColorRect
var player_team_label: Label
var rival_team_label: Label
var controls_hint_label: Label
var player_hp_label: Label
var player_title_label: Label
var rival_hp_label: Label
var message_label: Label
var boss_warning_label: Label
var tournament_status_label: Label
var tournament_button: Button
var cooldown_label: Label
var loadout_label: Label
var progress_label: Label
var combo_label: Label
var ambience_player: AudioStreamPlayer
var arena_music_player: AudioStreamPlayer
var impact_player: AudioStreamPlayer
var boss_audio_player: AudioStreamPlayer


func _ready() -> void:
	tournament_bracket = TournamentBracketScript.new()
	competitive_trial_rules = _read_content_json("res://content/competitive_trial_rules.json")
	arena_matchmaking_rules = _read_content_json("res://content/arena_matchmaking_rules.json")
	controls_settings = get_node("/root/ControlSettings")
	profile_store = ProfileStoreScript.new(profile_path)
	equipment_inventory = EquipmentInventoryScript.new(equipment_inventory_path)
	_load_combat_content()
	progression_combat_growth = _read_content_json("res://content/progression_rules.json").get("combat_growth_per_level", {})
	_create_fighters()
	_create_hud()
	_create_audio()
	_reset_match()
	var game_state := get_node_or_null("/root/GameState")
	if game_state != null:
		var pending_entry := str(game_state.pending_arena_entry_mode)
		game_state.pending_arena_entry_mode = ""
		if pending_entry == "competitive_trial":
			call_deferred("_on_competitive_trial_button_pressed")
		elif pending_entry == "combat_lab":
			call_deferred("_set_free_training_mode")
	if survival_minigame_mode:
		_set_survival_mode()
	queue_redraw()


func _exit_tree() -> void:
	if is_instance_valid(ambience_player):
		ambience_player.stop()
		ambience_player.stream = null
	if is_instance_valid(impact_player):
		impact_player.stop()
		impact_player.stream = null
	if is_instance_valid(boss_audio_player):
		boss_audio_player.stop()
		boss_audio_player.stream = null


func _load_combat_content() -> void:
	var roster_data := _read_content_json("res://content/arena_roster.json")
	var class_data := _read_content_json("res://content/classes.json")
	var element_data := _read_content_json("res://content/elements.json")
	var fusion_data := _read_content_json("res://content/fusions.generated.json")
	competitive_loadout_source_rules = _read_content_json("res://content/competitive_loadout_sources.json")
	combat_tuning = _read_content_json("res://content/combat_tuning.json")
	arena_roster = roster_data.get("fighters", [])
	evolution_catalog = _index_content(roster_data.get("evolutions", []))
	class_catalog = _index_content(class_data.get("classes", []))
	element_catalog = _index_content(element_data.get("elements", []))
	class_fusion_catalog = _index_content(fusion_data.get("class_fusions", []))
	element_fusion_catalog = _index_content(fusion_data.get("element_fusions", []))
	competitive_equipment_catalog = _index_content(competitive_loadout_source_rules.get("equipment", []))
	_base_arena_roster = arena_roster.duplicate(true)
	if class_capacity_normalization_enabled and not unified_capacity_normalization_enabled:
		for index in arena_roster.size():
			arena_roster[index] = _normalize_creature_profile(arena_roster[index])
	var game_state := get_node_or_null("/root/GameState")
	for index in arena_roster.size():
		if game_state != null and str(arena_roster[index].id) == game_state.selected_creature_id:
			player_species_index = index
			break
	if arena_roster.size() != 4 or class_catalog.size() != 12 or element_catalog.size() != 12:
		push_error("Invalid arena combat content: expected four fighters and twelve classes/elements.")


func _read_content_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Could not open combat content: %s" % path)
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_error("Invalid JSON object in combat content: %s" % path)
		return {}
	return parsed


func _index_content(records: Array) -> Dictionary:
	var index: Dictionary = {}
	for record in records:
		index[str(record.get("id", ""))] = record
	return index


func _current_fighter() -> Dictionary:
	return arena_roster[player_species_index]


func _fusion_key(first_id: String, second_id: String) -> String:
	var ids := [first_id, second_id]
	ids.sort()
	return "%s__%s" % [ids[0], ids[1]]


func _current_class_fusion() -> Dictionary:
	var fighter := _current_fighter()
	return class_fusion_catalog[_fusion_key(fighter.class_id, fighter.class_partner_id)]


func _current_element_fusion() -> Dictionary:
	var fighter := _current_fighter()
	return element_fusion_catalog[_fusion_key(fighter.element_id, fighter.element_partner_id)]


func _current_class_stats() -> Dictionary:
	var fighter := _current_fighter()
	if unified_capacity_normalization_enabled and fighter.has("_competitive_class_stats"):
		return fighter._competitive_class_stats
	if class_fused:
		return _class_stats_with_pve_equipment(fighter, _class_stats_with_capacity(_current_class_fusion().stats))
	return _class_stats_with_pve_equipment(fighter, _class_stats_with_capacity(class_catalog[fighter.class_id].stats))


func _class_stats_with_pve_equipment(fighter: Dictionary, stats: Dictionary) -> Dictionary:
	if not (casual_arena_mode or free_arena_mode):
		return stats
	var modifiers: Dictionary = fighter.get("_pve_equipment_class_modifiers", {})
	if modifiers.is_empty():
		return stats
	var adjusted := stats.duplicate(true)
	for attribute in modifiers:
		adjusted[str(attribute)] = float(adjusted.get(str(attribute), 3.0)) + float(modifiers[attribute])
	return adjusted


func _class_stats_with_capacity(stats: Dictionary) -> Dictionary:
	if not class_capacity_normalization_enabled:
		return stats
	var capacity: Dictionary = combat_tuning.get("class_attribute_capacity", {})
	var attributes: Array = capacity.get("attributes", [])
	var target_total := float(capacity.get("total_points", 15.0))
	var minimum := float(capacity.get("minimum_rating", 1.0))
	var maximum := float(capacity.get("maximum_rating", 5.0))
	var cache_key := JSON.stringify(stats)
	if class_capacity_cache.has(cache_key):
		return class_capacity_cache[cache_key]
	var projection_rules: Dictionary = capacity.duplicate(true)
	projection_rules["dimensions"] = attributes
	var projection: Dictionary = CompetitiveCapacityScript.project(stats, projection_rules)
	var normalized := stats.duplicate(true)
	var projected_ratings: Dictionary = projection.ratings
	for attribute in attributes:
		var attribute_id := str(attribute)
		normalized[attribute_id] = float(projected_ratings[attribute_id])
	assert(is_equal_approx(float(projection.total), target_total), "class attribute budget must be exactly conserved")
	class_capacity_cache[cache_key] = normalized
	return normalized


func _class_stats_for_fighter(fighter: Dictionary) -> Dictionary:
	if unified_capacity_normalization_enabled and fighter.has("_competitive_class_stats"):
		return fighter._competitive_class_stats
	return _class_stats_with_pve_equipment(fighter, _class_stats_with_capacity(class_catalog[str(fighter.class_id)].stats))


func _capacity_output_value(dimension: String, rating: float, rules: Dictionary) -> float:
	var effect: Dictionary = rules.runtime_effects[dimension]
	var output_range: Dictionary = effect.get("output_range", rules.source_ranges[dimension])
	var fraction := (rating - float(rules.minimum_rating)) / (float(rules.maximum_rating) - float(rules.minimum_rating))
	if str(rules.directions.get(dimension, "higher_is_better")) == "lower_is_better":
		fraction = 1.0 - fraction
	return lerpf(float(output_range.minimum), float(output_range.maximum), fraction)


func _capacity_runtime_multiplier(dimension: String, rating: float, rules: Dictionary) -> float:
	var effect: Dictionary = rules.runtime_effects[dimension]
	var change_per_point := float(effect.get("change_per_point", effect.get("economy_change_per_point", 0.0)))
	var minimum_multiplier := float(effect.get("minimum_multiplier", effect.get("minimum_economy_multiplier", 1.0)))
	var maximum_multiplier := float(effect.get("maximum_multiplier", effect.get("maximum_economy_multiplier", 1.0)))
	var multiplier := 1.0 + (rating - float(rules.neutral_rating)) * change_per_point
	return clampf(multiplier, minimum_multiplier, maximum_multiplier)


func _normalize_creature_profile(profile: Dictionary) -> Dictionary:
	if not class_capacity_normalization_enabled:
		return profile
	var capacity: Dictionary = combat_tuning.get("creature_profile_capacity", {})
	var attributes: Array = capacity.get("attributes", [])
	var ranges: Dictionary = capacity.get("input_ranges", {})
	var target_total := float(capacity.get("total_points", 21.0))
	var minimum := float(capacity.get("minimum_rating", 1.0))
	var maximum := float(capacity.get("maximum_rating", 5.0))
	var ratings: Dictionary = {}
	for attribute in attributes:
		var attribute_id := str(attribute)
		var attribute_range: Dictionary = ranges.get(attribute_id, {})
		var input_min := float(attribute_range.get("minimum", 0.0))
		var input_max := float(attribute_range.get("maximum", 1.0))
		var source_value := _creature_capacity_source_value(profile, attribute_id)
		var normalized_input := clampf((source_value - input_min) / maxf(input_max - input_min, 0.000001), 0.0, 1.0)
		if str(capacity.get("directions", {}).get(attribute_id, "higher_is_better")) == "lower_is_better":
			normalized_input = 1.0 - normalized_input
		ratings[attribute_id] = lerpf(minimum, maximum, normalized_input)
	var projection_rules: Dictionary = capacity.duplicate(true)
	projection_rules["dimensions"] = attributes
	var projection: Dictionary = CompetitiveCapacityScript.project(ratings, projection_rules)
	var adjusted: Dictionary = profile.duplicate(true)
	var effective_ratings: Dictionary = {}
	for attribute in attributes:
		var attribute_id := str(attribute)
		var attribute_range: Dictionary = ranges[attribute_id]
		var rating: float = projection.ratings[attribute_id]
		effective_ratings[attribute_id] = rating
		var normalized_input := (rating - minimum) / (maximum - minimum)
		if str(capacity.get("directions", {}).get(attribute_id, "higher_is_better")) == "lower_is_better":
			normalized_input = 1.0 - normalized_input
		var target_value := lerpf(float(attribute_range.minimum), float(attribute_range.maximum), normalized_input)
		match attribute_id:
			"energy":
				adjusted.max_energy = target_value
				var effects: Dictionary = capacity.get("runtime_effects", {})
				var effect: Dictionary = effects.energy
				var multiplier := 1.0 + (rating - float(effect.neutral_rating)) * float(effect.change_per_point)
				adjusted.competitive_energy_multiplier = clampf(multiplier, float(effect.minimum_multiplier), float(effect.maximum_multiplier))
			"strength":
				adjusted.base_damage = target_value
			"recovery":
				var attack_profile: Dictionary = adjusted.attack_profile.duplicate(true)
				attack_profile.duration = float(attack_profile.windup) + float(attack_profile.impact) + target_value
				adjusted.attack_profile = attack_profile
			"combo_potential":
				var combo_profile: Dictionary = adjusted.combo_profile.duplicate(true)
				var damage_scaling: Array = combo_profile.damage_scaling.duplicate()
				var first_hit_damage := float(damage_scaling[0])
				var later_hit_damage := 0.0
				for hit_index in range(1, damage_scaling.size()):
					later_hit_damage += float(damage_scaling[hit_index])
				var target_damage_total := target_value / (1.0 + float(combo_profile.chain_window))
				var later_hit_multiplier := maxf(0.0, target_damage_total - first_hit_damage) / maxf(later_hit_damage, 0.000001)
				for hit_index in range(1, damage_scaling.size()):
					damage_scaling[hit_index] = float(damage_scaling[hit_index]) * later_hit_multiplier
				combo_profile.damage_scaling = damage_scaling
				adjusted.combo_profile = combo_profile
			"dps", "invulnerability":
				var effects: Dictionary = capacity.get("runtime_effects", {})
				var effect: Dictionary = effects[attribute_id]
				var multiplier := 1.0 + (rating - float(effect.neutral_rating)) * float(effect.change_per_point)
				adjusted["competitive_%s_multiplier" % attribute_id] = clampf(multiplier, float(effect.minimum_multiplier), float(effect.maximum_multiplier))
			_:
				adjusted[attribute_id] = target_value
	assert(is_equal_approx(float(projection.total), target_total), "creature profile attribute budget must be exactly conserved")
	adjusted["_competitive_capacity_ratings"] = effective_ratings
	return adjusted


func _creature_capacity_source_value(profile: Dictionary, attribute_id: String) -> float:
	if attribute_id == "strength":
		return float(profile.base_damage)
	if attribute_id == "energy":
		return float(profile.get("max_energy", _energy_rules().get("maximum_energy", 100.0)))
	if attribute_id == "recovery":
		var attack_profile: Dictionary = profile.attack_profile
		return maxf(0.0, float(attack_profile.duration) - float(attack_profile.windup) - float(attack_profile.impact))
	if attribute_id == "combo_potential":
		var combo_profile: Dictionary = profile.combo_profile
		var total_damage := 0.0
		for hit_damage in combo_profile.damage_scaling:
			total_damage += float(hit_damage)
		return total_damage * (1.0 + float(combo_profile.chain_window))
	if attribute_id == "dps":
		var attack_profile: Dictionary = profile.attack_profile
		var energy_rules := _energy_rules()
		var special_cycle := float(energy_rules.special_cost) / maxf(float(energy_rules.regeneration_per_second), 0.000001)
		return float(profile.base_damage) / maxf(float(attack_profile.duration), 0.000001) + float(profile.special_damage) / maxf(special_cycle, 0.000001)
	if attribute_id == "invulnerability":
		var knockdown_rules: Dictionary = combat_tuning.get("knockdown", {})
		return float(combat_tuning.get("dash_invulnerability_duration", 0.22)) + float(knockdown_rules.get("recovery_invulnerability", 0.24))
	return float(profile.get(attribute_id, 0.0))


func _creature_capacity_rating(profile: Dictionary, attribute_id: String) -> float:
	var ratings: Dictionary = profile.get("_competitive_capacity_ratings", {})
	return float(ratings.get(attribute_id, 0.0))


func _prepare_unified_capacity_roster(blue_index: int, red_index: int, blue_class_id: String, red_class_id: String, blue_element_id: String, red_element_id: String, blue_class_fusion: Dictionary = {}, red_class_fusion: Dictionary = {}, blue_element_fusion: Dictionary = {}, red_element_fusion: Dictionary = {}, equipment_id: String = "", blue_progression_level: int = 1, red_progression_level: int = 1) -> void:
	assert(unified_capacity_normalization_enabled, "unified loadout preparation requires the unified capacity mode")
	arena_roster = _base_arena_roster.duplicate(true)
	for index in arena_roster.size():
		var fighter: Dictionary = arena_roster[index]
		var class_fusion: Dictionary = {}
		var element_fusion: Dictionary = {}
		var equipment_for_fighter := ""
		var progression_level := 1
		if index == blue_index:
			fighter.class_id = blue_class_id
			fighter.element_id = blue_element_id
			class_fusion = blue_class_fusion
			element_fusion = blue_element_fusion
			equipment_for_fighter = equipment_id
			progression_level = blue_progression_level
		elif index == red_index:
			fighter.class_id = red_class_id
			fighter.element_id = red_element_id
			class_fusion = red_class_fusion
			element_fusion = red_element_fusion
			equipment_for_fighter = equipment_id
			progression_level = red_progression_level
		if not class_fusion.is_empty():
			fighter.class_partner_id = str(class_fusion.components[1])
		if not element_fusion.is_empty():
			fighter.element_partner_id = str(element_fusion.components[1])
		arena_roster[index] = _normalize_unified_loadout(fighter, class_fusion, element_fusion, equipment_for_fighter, progression_level)


func _progression_capacity_stratum(level: int) -> Dictionary:
	var bounded_level := clampi(level, 1, int(competitive_loadout_source_rules.get("maximum_progression_level", 100)))
	for stratum in competitive_loadout_source_rules.get("progression_strata", []):
		if bounded_level >= int(stratum.minimum_level) and bounded_level <= int(stratum.maximum_level):
			return stratum
	assert(false, "progression level must map to exactly one competitive capacity stratum")
	return {}


func _normalize_unified_loadout(profile: Dictionary, class_fusion: Dictionary = {}, element_fusion: Dictionary = {}, equipment_id: String = "", progression_level: int = 1) -> Dictionary:
	var class_data: Dictionary = class_fusion if not class_fusion.is_empty() else class_catalog[str(profile.class_id)]
	var element_data: Dictionary = element_fusion if not element_fusion.is_empty() else element_catalog[str(profile.element_id)]
	var class_stats: Dictionary = class_data.stats.duplicate(true)
	var mechanics: Array = class_fusion.special_mechanics if not class_fusion.is_empty() else [class_data.special_mechanic]
	var statuses: Array = element_fusion.status_effects if not element_fusion.is_empty() else [str(element_data.status)]
	var passive_ids: Array = combat_tuning.unified_competitive_capacity.get("passive_mechanic_ids", [])
	var passive_score := 0.0
	for mechanic in mechanics:
		if str(mechanic.id) in passive_ids:
			passive_score += 1.0
	var attack_profile: Dictionary = profile.attack_profile
	var combo_profile: Dictionary = profile.combo_profile
	var special_cycle := float(_energy_rules().special_cost) / maxf(float(_energy_rules().regeneration_per_second), 0.000001)
	var class_attack_source := float(class_stats.get("attack", 3.0))
	var strength_source := float(profile.base_damage) + (class_attack_source - 3.0) * 0.5
	var class_attack_multiplier := 1.0 + (class_attack_source - 3.0) * 0.035
	var dps_source := float(profile.base_damage) * class_attack_multiplier / maxf(float(attack_profile.duration), 0.000001) + float(profile.special_damage) * class_attack_multiplier / maxf(special_cycle, 0.000001)
	var synergy_score := float(maxi(1, mechanics.size()) * maxi(1, statuses.size()))
	var source_values := {
		"life":float(profile.max_hp),
		"energy":float(profile.get("max_energy", _energy_rules().maximum_energy)),
		"strength":strength_source,
		"speed":float(profile.speed),
		"mobility":float(class_stats.get("mobility", 3.0)),
		"defense":float(class_stats.get("defense", 3.0)),
		"reach":float(profile.reach),
		"control":float(class_stats.get("control", 3.0)),
		"recovery":_creature_capacity_source_value(profile, "recovery"),
		"dps":dps_source,
		"combo_potential":_creature_capacity_source_value(profile, "combo_potential"),
		"invulnerability":_creature_capacity_source_value(profile, "invulnerability"),
		"healing":float(class_stats.get("support", 3.0)),
		"synergies":synergy_score,
		"passives":passive_score
	}
	var rules: Dictionary = combat_tuning.unified_competitive_capacity
	var raw_ratings: Dictionary = CompetitiveCapacityScript.source_ratings(source_values, rules)
	var equipment: Dictionary = competitive_equipment_catalog.get(equipment_id, {}) if not equipment_id.is_empty() else {}
	assert(equipment_id.is_empty() or not equipment.is_empty(), "competitive equipment source must reference a validated item")
	var progression_stratum: Dictionary = _progression_capacity_stratum(progression_level)
	var equipment_modifiers: Dictionary = equipment.get("capacity_modifiers", {})
	var progression_modifiers: Dictionary = progression_stratum.get("capacity_modifiers", {})
	var effective_source_ratings := raw_ratings.duplicate(true)
	for dimension in rules.dimensions:
		var key := str(dimension)
		effective_source_ratings[key] = clampf(float(raw_ratings[key]) + float(equipment_modifiers.get(key, 0.0)) + float(progression_modifiers.get(key, 0.0)), float(rules.minimum_rating), float(rules.maximum_rating))
	var projection: Dictionary = CompetitiveCapacityScript.project(effective_source_ratings, rules)
	var ratings: Dictionary = projection.ratings
	var adjusted := profile.duplicate(true)
	var unified_class_stats := class_stats.duplicate(true)
	var effects: Dictionary = rules.runtime_effects
	for dimension in rules.dimensions:
		var key := str(dimension)
		var rating := float(ratings[key])
		var effect: Dictionary = effects[key]
		var output_value := _capacity_output_value(key, rating, rules)
		match key:
			"life":
				adjusted.max_hp = output_value
			"energy":
				adjusted.max_energy = output_value
				var multiplier := 1.0 + (rating - float(rules.neutral_rating)) * float(effect.economy_change_per_point)
				adjusted.competitive_unified_energy_multiplier = clampf(multiplier, float(effect.minimum_economy_multiplier), float(effect.maximum_economy_multiplier))
			"strength":
				adjusted.base_damage = output_value
				unified_class_stats.attack = 3.0
			"speed":
				adjusted.speed = output_value
			"mobility":
				unified_class_stats.mobility = rating
			"defense":
				unified_class_stats.defense = rating
			"reach":
				adjusted.reach = output_value
			"control":
				unified_class_stats.control = rating
			"recovery":
				var adjusted_attack: Dictionary = adjusted.attack_profile.duplicate(true)
				adjusted_attack.duration = float(adjusted_attack.windup) + float(adjusted_attack.impact) + output_value
				adjusted.attack_profile = adjusted_attack
			"dps", "invulnerability", "synergies", "passives":
				adjusted["competitive_unified_%s_multiplier" % key] = _capacity_runtime_multiplier(key, rating, rules)
			"combo_potential":
				var adjusted_combo: Dictionary = adjusted.combo_profile.duplicate(true)
				var damage_scaling: Array = adjusted_combo.damage_scaling.duplicate()
				var first_hit_damage := float(damage_scaling[0])
				var later_hit_damage := 0.0
				for hit_index in range(1, damage_scaling.size()):
					later_hit_damage += float(damage_scaling[hit_index])
				var target_total := output_value / (1.0 + float(adjusted_combo.chain_window))
				var later_multiplier := maxf(0.0, target_total - first_hit_damage) / maxf(later_hit_damage, 0.000001)
				for hit_index in range(1, damage_scaling.size()):
					damage_scaling[hit_index] = float(damage_scaling[hit_index]) * later_multiplier
				adjusted_combo.damage_scaling = damage_scaling
				adjusted.combo_profile = adjusted_combo
			"healing":
				unified_class_stats.support = rating
	adjusted["_competitive_capacity_ratings"] = ratings.duplicate(true)
	adjusted["_competitive_capacity_source_values"] = source_values
	adjusted["_competitive_loadout_sources"] = {
		"equipment_id":equipment_id,
		"equipment_modifiers":equipment_modifiers.duplicate(true),
		"progression_level":clampi(progression_level, 1, int(competitive_loadout_source_rules.get("maximum_progression_level", 100))),
		"progression_stratum":str(progression_stratum.get("id", "")),
		"progression_modifiers":progression_modifiers.duplicate(true),
		"base_source_ratings":raw_ratings,
		"effective_source_ratings":effective_source_ratings
	}
	unified_class_stats["_capacity_passive_multiplier"] = float(adjusted.get("competitive_unified_passives_multiplier", 1.0))
	adjusted["_competitive_class_stats"] = unified_class_stats
	assert(is_equal_approx(float(projection.total), float(rules.total_points)), "unified loadout capacity must conserve the 15-dimension budget")
	return adjusted


func _active_class_mechanics() -> Array:
	var component_ids: Array = []
	if class_fused:
		component_ids = _current_class_fusion().components
	else:
		component_ids = [_current_fighter().class_id]
	var mechanics: Array = []
	for component_id in component_ids:
		mechanics.append(class_catalog[str(component_id)].special_mechanic)
	return mechanics


func _has_class_mechanic(mechanic_id: String) -> bool:
	for mechanic in _active_class_mechanics():
		if str(mechanic.id) == mechanic_id:
			return true
	return false


func _class_attack_multiplier() -> float:
	var rating := float(_current_class_stats().attack)
	var multiplier := clampf(1.0 + (rating - 3.0) * 0.035, 0.9, 1.1)
	if player_status_timers.has("attuned"):
		for mechanic in _active_class_mechanics():
			if str(mechanic.id) == "attunement":
				multiplier *= float(mechanic.damage_multiplier)
	if _has_class_mechanic("momentum_rush"):
		for mechanic in _active_class_mechanics():
			if str(mechanic.id) == "momentum_rush":
				multiplier *= 1.0 + float(mechanic.stack_damage) * float(berserker_stacks)
	if rival_status_timers.has("reveal"):
		for mechanic in _active_class_mechanics():
			if str(mechanic.id) == "precision_mark":
				multiplier *= float(mechanic.damage_multiplier)
	var fighter := _current_fighter()
	return multiplier * float(fighter.get("competitive_dps_multiplier", 1.0)) * float(fighter.get("competitive_unified_dps_multiplier", 1.0)) * float(fighter.get("competitive_unified_synergies_multiplier", 1.0)) * float(fighter.get("competitive_unified_passives_multiplier", 1.0)) * float(fighter.get("pve_equipment_dps_multiplier", 1.0)) * float(fighter.get("pve_equipment_synergies_multiplier", 1.0)) * float(fighter.get("pve_equipment_passives_multiplier", 1.0))


func _class_movement_multiplier() -> float:
	var rating := float(_current_class_stats().mobility)
	var multiplier := clampf(1.0 + (rating - 3.0) * 0.018, 0.94, 1.06)
	if player_status_timers.has("adaptive"):
		for mechanic in _active_class_mechanics():
			if str(mechanic.id) == "adaptive_hide":
				multiplier *= float(mechanic.speed_multiplier)
	return multiplier


func _class_defense_multiplier(stats: Dictionary) -> float:
	var tuning: Dictionary = combat_tuning.get("class_attribute_effects", {})
	var neutral := float(tuning.get("neutral_rating", 3.0))
	var per_point := float(tuning.get("defense_damage_change_per_point", 0.04))
	return clampf(1.0 - (float(stats.get("defense", neutral)) - neutral) * per_point, float(tuning.get("minimum_effect_multiplier", 0.8)), float(tuning.get("maximum_effect_multiplier", 1.2)))


func _class_control_duration(duration: float, stats: Dictionary) -> float:
	var tuning: Dictionary = combat_tuning.get("class_attribute_effects", {})
	var neutral := float(tuning.get("neutral_rating", 3.0))
	var per_point := float(tuning.get("control_duration_change_per_point", 0.05))
	var multiplier := clampf(1.0 + (float(stats.get("control", neutral)) - neutral) * per_point, float(tuning.get("minimum_effect_multiplier", 0.8)), float(tuning.get("maximum_effect_multiplier", 1.2)))
	return duration * multiplier * float(stats.get("_capacity_passive_multiplier", 1.0))


func _class_healing_amount(amount: float, stats: Dictionary) -> float:
	var tuning: Dictionary = combat_tuning.get("class_attribute_effects", {})
	var neutral := float(tuning.get("neutral_rating", 3.0))
	var per_point := float(tuning.get("support_healing_change_per_point", 0.05))
	var multiplier := clampf(1.0 + (float(stats.get("support", neutral)) - neutral) * per_point, float(tuning.get("minimum_effect_multiplier", 0.8)), float(tuning.get("maximum_effect_multiplier", 1.2)))
	return amount * multiplier * float(stats.get("_capacity_passive_multiplier", 1.0)) * float(_current_fighter().get("pve_equipment_healing_multiplier", 1.0))


func _competitive_invulnerability_multiplier(fighter: Dictionary) -> float:
	return float(fighter.get("competitive_invulnerability_multiplier", fighter.get("competitive_unified_invulnerability_multiplier", 1.0))) * float(fighter.get("pve_equipment_invulnerability_multiplier", 1.0))


func _recovery_invulnerability_duration(fighter: Dictionary) -> float:
	return float(combat_tuning.knockdown.recovery_invulnerability) * _competitive_invulnerability_multiplier(fighter)


func _energy_rules() -> Dictionary:
	return combat_tuning.get("energy_system", {})


func _fighter_for_energy_team(team: String) -> Dictionary:
	if team == "blue":
		return _current_fighter()
	if _uses_rival_profile_stats() and not rival_team.is_empty():
		return arena_roster[int(rival_team[0].fighter_index)]
	return {}


func _uses_rival_profile_stats() -> bool:
	return ai_only_mode or competitive_trial_active or casual_arena_mode or free_arena_mode


func _maximum_energy_for_team(team: String) -> float:
	var fighter := _fighter_for_energy_team(team)
	return float(fighter.get("max_energy", _energy_rules().get("maximum_energy", 100.0)))


func _energy_economy_multiplier(team: String) -> float:
	var fighter := _fighter_for_energy_team(team)
	return float(fighter.get("competitive_energy_multiplier", fighter.get("competitive_unified_energy_multiplier", 1.0))) * float(fighter.get("pve_equipment_energy_multiplier", 1.0))


func _special_energy_cost(team: String) -> float:
	var cost := float(_energy_rules().get("special_cost", 30.0)) / maxf(_energy_economy_multiplier(team), 0.000001)
	if team == "red" and _uses_rival_profile_stats() and not rival_team.is_empty():
		var fighter: Dictionary = arena_roster[int(rival_team[0].fighter_index)]
		if rival_class_fused:
			cost *= float(_rival_class_fusion(fighter).get("resource_cost_multiplier", 1.0))
	elif team == "blue" and class_fused:
		cost *= float(_current_class_fusion().get("resource_cost_multiplier", 1.0))
	return cost


func _can_afford_special(team: String) -> bool:
	return (player_energy if team == "blue" else rival_energy) + 0.000001 >= _special_energy_cost(team)


func _spend_special_energy(team: String) -> bool:
	if not _can_afford_special(team):
		return false
	var cost := _special_energy_cost(team)
	if team == "blue":
		player_energy = maxf(0.0, player_energy - cost)
		_telemetry_add("blue_special_energy_spent", cost)
	else:
		rival_energy = maxf(0.0, rival_energy - cost)
		_telemetry_add("red_special_energy_spent", cost)
	return true


func _tick_energy_resources(delta: float) -> void:
	var rules := _energy_rules()
	if player_hp > 0.0:
		player_energy = minf(_maximum_energy_for_team("blue"), player_energy + float(rules.get("regeneration_per_second", 8.0)) * _energy_economy_multiplier("blue") * delta)
	if rival_hp > 0.0 and _uses_rival_profile_stats():
		rival_energy = minf(_maximum_energy_for_team("red"), rival_energy + float(rules.get("regeneration_per_second", 8.0)) * _energy_economy_multiplier("red") * delta)


func _rival_class_stats_for_active_fighter() -> Dictionary:
	var fighter: Dictionary = arena_roster[int(rival_team[0].fighter_index)]
	return _rival_class_stats(fighter)


func _active_element_data() -> Dictionary:
	var fighter := _current_fighter()
	if element_fused:
		return _current_element_fusion()
	return element_catalog[fighter.element_id]


func _active_element_power_multiplier() -> float:
	if element_fused:
		return float(_current_element_fusion().power_multiplier)
	return 0.96 + float(_active_element_data().power) * 0.01


func _active_class_name() -> String:
	return str(_current_class_fusion().name if class_fused else class_catalog[_current_fighter().class_id].name)


func _active_element_name() -> String:
	return str(_current_element_fusion().name if element_fused else _active_element_data().name)


func _active_element_color() -> Color:
	return Color(str(_active_element_data().color))


func _tick_statuses(delta: float) -> void:
	for status in rival_status_timers.keys():
		rival_status_timers[status] = maxf(0.0, float(rival_status_timers[status]) - delta)
		if rival_status_timers[status] <= 0.0:
			rival_status_timers.erase(status)
	if rival_status_timers.has("burn"):
		rival_burn_tick += delta
		if rival_burn_tick >= 1.0 and rival_hp > 0.0:
			rival_burn_tick -= 1.0
			var previous_rival_hp := rival_hp
			rival_hp = maxf(0.0, rival_hp - 2.0)
			_telemetry_add("blue_damage", previous_rival_hp - rival_hp)
			if rival_hp <= 0.0:
				_evaluate_match_end()
	else:
		rival_burn_tick = 0.0
	if player_status_timers.has("burn"):
		player_burn_tick += delta
		if player_burn_tick >= 1.0 and player_hp > 0.0:
			player_burn_tick -= 1.0
			var previous_hp := player_hp
			player_hp = maxf(0.0, player_hp - 2.0)
			_telemetry_add("red_damage", previous_hp - player_hp)
			if player_hp <= 0.0:
				_evaluate_match_end()
	else:
		player_burn_tick = 0.0
	for status in player_status_timers.keys():
		player_status_timers[status] = maxf(0.0, float(player_status_timers[status]) - delta)
		if player_status_timers[status] <= 0.0:
			player_status_timers.erase(status)


func _apply_element_status(target: String, status: String) -> void:
	var opposing := rival_status_timers if target == "rival" else player_status_timers
	var status_duration := _class_control_duration(3.0 if status == "burn" else 2.0, _current_class_stats())
	match status:
		"burn":
			opposing[status] = status_duration
			if target == "rival":
				rival_burn_tick = 0.0
			else:
				player_burn_tick = 0.0
		"slow", "stagger", "interrupt", "root", "blind", "reveal":
			opposing[status] = status_duration
		"push":
			if target == "rival":
				rival.position.x = clampf(rival.position.x + player_facing * 30.0, ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0)
		"pull":
			if target == "rival":
				rival.position = rival.position.move_toward(player.position, 34.0)
		"renew":
			var previous_player_hp := player_hp
			player_hp = minf(float(player_team[0].max_hp), player_hp + _class_healing_amount(8.0, _current_class_stats()))
			_telemetry_add("blue_healing", player_hp - previous_player_hp)
		"armor":
			player_status_timers[status] = 4.0


func _apply_element_status_to_combatant(combatant: Dictionary, status: String) -> void:
	if combatant.node == player:
		_apply_element_status("player", status)
		return
	if combatant.node == rival:
		_apply_element_status("rival", status)
		return
	var statuses: Dictionary = combatant.status_timers
	match status:
		"burn":
			statuses[status] = 3.0
			combatant.burn_tick = 0.0
		"slow", "stagger", "interrupt", "root", "blind", "reveal":
			statuses[status] = 2.0
		"push":
			var support: Node2D = combatant.node
			support.position.x = clampf(support.position.x + player_facing * 30.0, ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0)
		"pull":
			var pulled: Node2D = combatant.node
			pulled.position = pulled.position.move_toward(player.position, 34.0)
		"renew":
			player_hp = minf(float(player_team[0].max_hp), player_hp + _class_healing_amount(8.0, _current_class_stats()))
		"armor":
			player_status_timers[status] = 4.0


func _active_element_statuses() -> Array:
	if element_fused:
		return _current_element_fusion().status_effects
	return [_active_element_data().status]


func _special_range() -> float:
	var multiplier := 1.0
	if element_fused:
		multiplier *= float(_current_element_fusion().area_multiplier)
	for mechanic in _active_class_mechanics():
		if str(mechanic.id) == "elemental_wave":
			multiplier *= float(mechanic.area_multiplier)
		if str(mechanic.id) == "aiming_arc":
			multiplier *= float(mechanic.range_multiplier)
	return 160.0 * multiplier


func _apply_class_specials(target_hit: bool, target: Dictionary = {}) -> void:
	for mechanic in _active_class_mechanics():
		_apply_class_mechanic(mechanic, target_hit, target)


func _apply_class_mechanic(mechanic: Dictionary, target_hit: bool, target: Dictionary = {}) -> void:
	var target_actor := target if not target.is_empty() else _combatant_for_node(rival)
	var target_statuses := _status_timers_for_combatant(target_actor)
	match str(mechanic.id):
		"impact_surge":
			if target_hit:
				_damage_combatant(target_actor, float(mechanic.bonus_damage) * float(_current_fighter().get("competitive_unified_passives_multiplier", 1.0)), float(mechanic.knockback_bonus) / 18.0, 0.16, "heavy", player.position)
		"guard_pulse":
			player_status_timers["armor"] = float(mechanic.duration)
		"precision_mark":
			if target_hit:
				target_statuses["reveal"] = _class_control_duration(float(mechanic.reveal_duration), _current_class_stats())
		"attunement":
			player_status_timers["attuned"] = float(mechanic.duration)
			special_cd = maxf(0.0, special_cd - float(mechanic.cooldown_refund))
		"renewal_pulse":
			var previous_player_hp := player_hp
			player_hp = minf(float(player_team[0].max_hp), player_hp + _class_healing_amount(float(mechanic.heal), _current_class_stats()))
			_telemetry_add("blue_healing", player_hp - previous_player_hp)
			player_status_timers.erase("burn")
			player_status_timers.erase("slow")
		"companion_echo":
			if target_hit:
				_damage_combatant(target_actor, float(mechanic.echo_damage) * float(_current_fighter().get("competitive_unified_passives_multiplier", 1.0)), 0.5, 0.12, "light", player.position)
				_spawn_burst(_combatant_position(target_actor) + Vector2(0.0, -30.0), Color("#d6e49a"), 7)
		"momentum_rush":
			if target_hit:
				berserker_stacks = mini(int(mechanic.max_stacks), berserker_stacks + 1)
		"feint_step":
			if target_hit:
				player.position.x = clampf(_combatant_position(target_actor).x + player_facing * float(mechanic.reposition_distance), ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0)
				dash_invulnerability_timer = maxf(dash_invulnerability_timer, float(mechanic.invulnerability) * _competitive_invulnerability_multiplier(_current_fighter()))
		"zone_shift":
			if target_hit:
				target_statuses["root"] = _class_control_duration(float(mechanic.root_duration), _current_class_stats())
		"adaptive_hide":
			player_status_timers["adaptive"] = float(mechanic.duration)


func _status_timers_for_combatant(combatant: Dictionary) -> Dictionary:
	if combatant.is_empty():
		return {}
	if combatant.node == player:
		return player_status_timers
	if combatant.node == rival:
		return rival_status_timers
	return combatant.status_timers


func _physics_process(_delta: float) -> void:
	if controls_panel != null and controls_panel.visible or competitive_loadout_popup != null and competitive_loadout_popup.visible:
		return
	_simulate_tick(COMBAT_TICK_DELTA, _capture_input_snapshot())


func _process(delta: float) -> void:
	if hitstop_ticks_remaining <= 0:
		elapsed += delta
		_update_particles(delta)
		_update_fighter_animation(player, player_sprite, delta, 0.0)
		_update_fighter_animation(rival, rival_sprite, delta, 1.7)
	_update_hud()
	queue_redraw()


func _simulate_tick(delta: float, input_snapshot: Dictionary) -> void:
	simulation_tick += 1
	_telemetry_add("ticks", 1)
	if ai_only_mode or competitive_trial_active:
		ai_only_player_snapshot_position = player.position
		ai_only_rival_snapshot_position = rival.position
	if ai_only_mode:
		input_snapshot = _capture_ai_only_input()
	if free_training_mode:
		_update_training_dummy(delta)
	if survival_wave_pending and not ended:
		_advance_survival_wave()
	player_input_direction = input_snapshot.get("move", Vector2.ZERO)
	if typeof(player_input_direction) != TYPE_VECTOR2:
		player_input_direction = Vector2.ZERO
	var guard_requested := bool(input_snapshot.get("guard", false))
	if guard_requested:
		_telemetry_add("blue_guard_ticks", 1)
	var guard_just_pressed := guard_requested and not guard_input_held
	guard_input_held = guard_requested
	player_run_requested = bool(input_snapshot.get("run", false))
	var rival_move: Vector2 = input_snapshot.get("rival_move", Vector2.ZERO) if local_duel_mode else Vector2.ZERO
	if typeof(rival_move) != TYPE_VECTOR2:
		rival_move = Vector2.ZERO
	rival_input_direction = rival_move
	rival_guarding = local_duel_mode and bool(input_snapshot.get("rival_guard", false)) and not ended and rival_hp > 0.0 and rival_hitstun_timer <= 0.0 and rival_attack_flash <= 0.0 and not rival_special_pending
	if hitstop_ticks_remaining > 0:
		hitstop_ticks_remaining -= 1
		_record_combat_tick(player_input_direction, player_run_requested, guard_requested, [], rival_input_direction, rival_guarding, rival_combat_commands)
		return
	if ai_only_mode or competitive_trial_active:
		if ai_only_mode:
			ai_only_rival_special_queued = false
			_queue_ai_only_command()
		_queue_ai_only_rival_command()
	_tick_impact_states(delta)
	player_attack_cd = maxf(0.0, player_attack_cd - delta)
	rival_attack_cd = maxf(0.0, rival_attack_cd - delta)
	player_projectile_cd = maxf(0.0, player_projectile_cd - delta)
	rival_projectile_cd = maxf(0.0, rival_projectile_cd - delta)
	dash_cd = maxf(0.0, dash_cd - delta)
	dash_invulnerability_timer = maxf(0.0, dash_invulnerability_timer - delta)
	rival_dash_invulnerability_timer = maxf(0.0, rival_dash_invulnerability_timer - delta)
	counter_window_timer = maxf(0.0, counter_window_timer - delta)
	counter_attack_flash = maxf(0.0, counter_attack_flash - delta)
	player_landing_timer = maxf(0.0, player_landing_timer - delta)
	_tick_energy_resources(delta)
	if guard_just_pressed and not ended and player_hp > 0.0 and player_hitstun_timer <= 0.0:
		counter_window_timer = 0.14
	_tick_player_jump(delta)
	_tick_player_dash_animation(delta)
	special_cd = maxf(0.0, special_cd - delta)
	rival_special_cd = maxf(0.0, rival_special_cd - delta)
	player_hitstun_timer = maxf(0.0, player_hitstun_timer - delta)
	rival_hitstun_timer = maxf(0.0, rival_hitstun_timer - delta)
	if player_attack_flash <= 0.0 and player_attack_cd <= 0.0:
		player_combo_step = 0
		player_attack_connected = false
	var was_player_guarding := player_guarding
	player_guarding = guard_requested and not ended and player_hp > 0.0 and player_hitstun_timer <= 0.0 and player_attack_flash <= 0.0 and player_dash_animation_timer <= 0.0 and special_flash <= 0.0
	if player_guarding and not was_player_guarding:
		_play_cue("guard_deflect.wav", -8.0)
	var consumed_commands := _consume_combat_commands()
	var consumed_rival_commands := _consume_rival_combat_commands()
	_resolve_ai_only_rival_special()
	player_hit_flash = maxf(0.0, player_hit_flash - delta)
	rival_hit_flash = maxf(0.0, rival_hit_flash - delta)
	player_hit_elapsed += delta if player_hit_flash > 0.0 else 0.0
	rival_hit_elapsed += delta if rival_hit_flash > 0.0 else 0.0
	if ai_only_mode:
		var blue_fighter_id := str(arena_roster[int(player_team[0].fighter_index)].id)
		var red_fighter_id := str(arena_roster[int(rival_team[0].fighter_index)].id)
		if blue_fighter_id.casecmp_to(red_fighter_id) <= 0:
			_tick_player_attack_animation(delta)
			_tick_rival_attack_animation(delta)
		else:
			_tick_rival_attack_animation(delta)
			_tick_player_attack_animation(delta)
	else:
		_tick_player_attack_animation(delta)
		_tick_rival_attack_animation(delta)
	if ai_only_mode:
		_tick_ai_only_specials(delta)
	else:
		_tick_player_special(delta)
		_tick_rival_special(delta)
	_tick_statuses(delta)
	if not ended:
		_update_player(delta)
		_update_rival(delta)
		_update_team_combatants(delta)
	_tick_projectiles(delta)
	if survival_wave_pending and not ended:
		_advance_survival_wave()
	_record_combat_tick(player_input_direction, player_run_requested, guard_requested, consumed_commands, rival_input_direction, rival_guarding, consumed_rival_commands)


func _record_combat_tick(move: Vector2, running: bool, guarding: bool, commands: Array, rival_move: Vector2 = Vector2.ZERO, rival_is_guarding: bool = false, rival_commands: Array = []) -> void:
	if combat_benchmark_fast_mode:
		return
	command_log.append({
		"tick": simulation_tick,
		"move": [move.x, move.y],
		"run": running,
		"guard": guarding,
		"commands": commands,
		"rival_move": [rival_move.x, rival_move.y] if local_duel_mode else [0.0, 0.0],
		"rival_guard": rival_is_guarding if local_duel_mode else false,
		"rival_commands": rival_commands if local_duel_mode else [],
		"state_hash": _simulation_state_hash()
	})


func _capture_input_snapshot() -> Dictionary:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var rival_direction := Vector2.ZERO
	if local_duel_mode:
		direction = Vector2(float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)), float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))).normalized()
		rival_direction = Vector2(float(Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_LEFT)), float(Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_UP))).normalized()
	return {"move": direction, "run": Input.is_key_pressed(KEY_Z) if local_duel_mode else Input.is_action_pressed("run"), "guard": Input.is_key_pressed(KEY_CTRL) if local_duel_mode else Input.is_action_pressed("guard"), "rival_move": rival_direction, "rival_guard": Input.is_key_pressed(KEY_I) if local_duel_mode else false}


func _queue_combat_command(command: Dictionary) -> void:
	combat_commands.append(command.duplicate(true))


func _queue_rival_combat_command(command: Dictionary) -> void:
	rival_combat_commands.append(command.duplicate(true))


func _read_local_rival_attack_vertical_direction() -> int:
	var up_pressed := Input.is_key_pressed(KEY_UP)
	var down_pressed := Input.is_key_pressed(KEY_DOWN)
	if up_pressed == down_pressed:
		return 0
	return -1 if up_pressed else 1


func _consume_combat_commands() -> Array[Dictionary]:
	var consumed: Array[Dictionary] = []
	while not combat_commands.is_empty():
		var command: Dictionary = combat_commands.pop_front()
		consumed.append(command.duplicate(true))
		match str(command.action):
			"light":
				if player_knockdown_timer > 0.0:
					_player_recovery_input()
				else:
					_player_attack(false, int(command.vertical))
			"heavy":
				_player_attack(true, int(command.vertical))
			"special":
				_player_special()
			"ranged":
				_player_ranged_attack()
			"dash":
				_player_dash()
			"cycle_creature":
				_cycle_player_creature()
			"toggle_class_fusion":
				if not tournament_active and not competitive_trial_active and not ended and player_attack_flash <= 0.0 and player_dash_animation_timer <= 0.0 and special_flash <= 0.0 and not player_guarding:
					class_fused = not class_fused
					_play_cue("fusion_class.wav", -9.0)
			"toggle_element_fusion":
				if not tournament_active and not competitive_trial_active and not ended and player_attack_flash <= 0.0 and player_dash_animation_timer <= 0.0 and special_flash <= 0.0 and not player_guarding:
					element_fused = not element_fused
					_play_cue("fusion_element.wav", -9.0)
			"toggle_evolution":
				_toggle_evolution_form()
			"jump":
				if player_knockdown_timer > 0.0:
					_player_recovery_input()
				else:
					_player_jump()
			"rematch":
				if ended and tournament_active:
					_advance_tournament()
				elif ended:
					_reset_match()
				elif free_training_mode:
					_reset_training_session()
	return consumed


func _consume_rival_combat_commands() -> Array[Dictionary]:
	var consumed: Array[Dictionary] = []
	while not rival_combat_commands.is_empty():
		var command: Dictionary = rival_combat_commands.pop_front()
		consumed.append(command.duplicate(true))
		match str(command.action):
			"ai_only_light":
				_start_ai_only_rival_attack(bool(command.get("combo_ready", false)))
			"ai_only_ranged":
				_rival_ranged_attack()
			"light":
				_start_local_rival_attack(false, int(command.get("vertical", 0)))
			"heavy":
				_start_local_rival_attack(true, int(command.get("vertical", 0)))
			"special":
				_start_local_rival_special()
			"dash":
				_local_rival_dash()
	return consumed


func _start_local_rival_attack(heavy: bool, vertical_direction: int) -> void:
	if not local_duel_mode or ended or rival_hp <= 0.0 or rival_attack_cd > 0.0 or rival_attack_flash > 0.0 or rival_special_pending or rival_guarding or rival_hitstun_timer > 0.0 or rival_knockdown_timer > 0.0:
		return
	var fighter: Dictionary = arena_roster[int(rival_team[0].fighter_index)]
	var profile: Dictionary = fighter.attack_profile
	var extra_commitment := 0.12 if heavy else 0.0
	rival_attack_elapsed = 0.0
	rival_attack_duration = float(profile.duration) + extra_commitment
	rival_attack_flash = rival_attack_duration
	rival_attack_cd = rival_attack_duration + 0.18
	rival_attack_pending = true
	rival_attack_resolved = false
	rival_attack_connected = false
	rival_attack_damage_scale = 1.0
	rival_team[0].attack_heavy = heavy
	rival_team[0].attack_vertical_direction = vertical_direction
	rival_facing = -1.0 if player.position.x < rival.position.x else 1.0
	rival_team[0].engaged = true
	_telemetry_add("red_attack_starts", 1)


func _start_local_rival_special() -> void:
	if not local_duel_mode or ended or rival_hp <= 0.0 or rival_special_cd > 0.0 or rival_attack_flash > 0.0 or rival_dash_invulnerability_timer > 0.0 or rival_guarding or rival_hitstun_timer > 0.0 or not _can_afford_special("red"):
		return
	if not _spend_special_energy("red"):
		return
	var fighter: Dictionary = arena_roster[int(rival_team[0].fighter_index)]
	var fusion: Dictionary = _rival_class_fusion(fighter) if rival_class_fused else {}
	rival_special_cd = 4.0 * (float(fusion.get("recovery_multiplier", 1.0)) if not fusion.is_empty() else 1.0)
	rival_special_elapsed = 0.0
	rival_special_duration = 0.76
	rival_special_pending = true
	_telemetry_add("red_special_starts", 1)


func _local_rival_dash() -> void:
	if not local_duel_mode or ended or rival_hp <= 0.0 or rival_dash_invulnerability_timer > 0.0 or rival_guarding or rival_hitstun_timer > 0.0 or rival_attack_flash > 0.0 or rival_special_pending:
		return
	var direction := rival_input_direction.normalized()
	if direction.is_zero_approx():
		direction = Vector2(rival_facing, 0.0)
	rival.position += direction * 68.0
	rival.position = Vector2(clampf(rival.position.x, ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0), clampf(rival.position.y, ARENA_RECT.position.y + 32.0, ARENA_RECT.end.y - 5.0))
	rival_dash_invulnerability_timer = float(combat_tuning.get("dash_invulnerability_duration", 0.22))
	_spawn_burst(rival.position + Vector2(0.0, -34.0), Color("#b6d1f0"), 7)


func _simulation_state_hash() -> String:
	var blue_fighter: Dictionary = _current_fighter()
	var red_fighter: Dictionary = arena_roster[int(rival_team[0].fighter_index)] if not rival_team.is_empty() else {}
	var class_capacity: Dictionary = combat_tuning.get("class_attribute_capacity", {})
	var creature_capacity: Dictionary = combat_tuning.get("creature_profile_capacity", {})
	var energy_rules: Dictionary = _energy_rules()
	var snapshot := {
		"tick": simulation_tick,
		"fighter": str(_current_fighter().id),
		"loadouts": {
			"blue": [str(blue_fighter.class_id), str(blue_fighter.class_partner_id), str(blue_fighter.element_id), str(blue_fighter.element_partner_id), class_fused, element_fused],
			"red": [str(red_fighter.get("class_id", "")), str(red_fighter.get("class_partner_id", "")), str(red_fighter.get("element_id", "")), str(red_fighter.get("element_partner_id", "")), rival_class_fused, rival_element_fused]
		},
		"capacity_rules": [class_capacity_normalization_enabled, unified_capacity_normalization_enabled, float(class_capacity.get("total_points", 15.0)), float(creature_capacity.get("total_points", 30.0)), float(combat_tuning.get("unified_competitive_capacity", {}).get("total_points", 45.0))],
		"unified_capacity_rules": combat_tuning.get("unified_competitive_capacity", {}) if unified_capacity_normalization_enabled else {},
		"loadout_source_rules": competitive_loadout_source_rules if unified_capacity_normalization_enabled else {},
		"competitive_trial": [competitive_trial_active, competitive_trial_rules],
		"arena_ruleset": [active_arena_ruleset, casual_arena_mode, free_arena_mode, arena_matchmaking_rules, progression_combat_growth, arena_roster.map(func(profile: Dictionary) -> Array: return [str(profile.get("id", "")), int(profile.get("_arena_progression_level", 1)), float(profile.get("max_hp", 0.0)), float(profile.get("base_damage", 0.0)), float(profile.get("special_damage", 0.0)), float(profile.get("speed", 0.0)), float(profile.get("reach", 0.0)), str(profile.get("_pve_equipment_id", "")), str(profile.get("_pve_equipment_instance_id", "")), int(profile.get("_pve_equipment_band", 0)), float(profile.get("_pve_equipment_power", 0.0)), profile.get("_pve_equipment_modifiers", {}), profile.get("_pve_equipment_class_modifiers", {})]) if casual_arena_mode or free_arena_mode else []],
		"capacity_profiles": arena_roster.map(func(profile: Dictionary) -> Array: return [str(profile.get("id", "")), str(profile.get("class_id", "")), str(profile.get("class_partner_id", "")), str(profile.get("element_id", "")), str(profile.get("element_partner_id", "")), profile.get("_competitive_capacity_ratings", {}), profile.get("_competitive_capacity_source_values", {}), profile.get("_competitive_loadout_sources", {}), profile.get("_competitive_class_stats", {}), float(profile.get("competitive_unified_energy_multiplier", 1.0)), float(profile.get("competitive_unified_dps_multiplier", 1.0)), float(profile.get("competitive_unified_invulnerability_multiplier", 1.0)), float(profile.get("competitive_unified_synergies_multiplier", 1.0)), float(profile.get("competitive_unified_passives_multiplier", 1.0))] if unified_capacity_normalization_enabled else []),
		"energy": [_quantize_sim_value(player_energy), _quantize_sim_value(rival_energy), _maximum_energy_for_team("blue"), _maximum_energy_for_team("red"), float(energy_rules.get("regeneration_per_second", 8.0)), float(energy_rules.get("special_cost", 30.0))],
		"dash_invulnerability_duration": float(combat_tuning.get("dash_invulnerability_duration", 0.22)),
		"combat_profiles": [
			[float(blue_fighter.get("max_hp", 0.0)), float(blue_fighter.get("max_energy", 0.0)), float(blue_fighter.get("competitive_energy_multiplier", 1.0)), float(blue_fighter.get("base_damage", 0.0)), float(blue_fighter.get("special_damage", 0.0)), float(blue_fighter.get("speed", 0.0)), float(blue_fighter.get("reach", 0.0)), float(blue_fighter.get("attack_profile", {}).get("duration", 0.0)), blue_fighter.get("combo_profile", {}).get("damage_scaling", []), float(blue_fighter.get("competitive_dps_multiplier", 1.0)), float(blue_fighter.get("competitive_invulnerability_multiplier", 1.0)), blue_fighter.get("_competitive_capacity_ratings", {}), blue_fighter.get("_competitive_class_stats", {}), blue_fighter.get("_pve_equipment_modifiers", {}), blue_fighter.get("_pve_equipment_class_modifiers", {}), float(blue_fighter.get("pve_equipment_dps_multiplier", 1.0)), float(blue_fighter.get("pve_equipment_energy_multiplier", 1.0))],
			[float(red_fighter.get("max_hp", 0.0)), float(red_fighter.get("max_energy", 0.0)), float(red_fighter.get("competitive_energy_multiplier", 1.0)), float(red_fighter.get("base_damage", 0.0)), float(red_fighter.get("special_damage", 0.0)), float(red_fighter.get("speed", 0.0)), float(red_fighter.get("reach", 0.0)), float(red_fighter.get("attack_profile", {}).get("duration", 0.0)), red_fighter.get("combo_profile", {}).get("damage_scaling", []), float(red_fighter.get("competitive_dps_multiplier", 1.0)), float(red_fighter.get("competitive_invulnerability_multiplier", 1.0)), red_fighter.get("_competitive_capacity_ratings", {}), red_fighter.get("_competitive_class_stats", {}), red_fighter.get("_pve_equipment_modifiers", {}), red_fighter.get("_pve_equipment_class_modifiers", {}), float(red_fighter.get("pve_equipment_dps_multiplier", 1.0)), float(red_fighter.get("pve_equipment_energy_multiplier", 1.0))]
		],
		"evolved": player_is_evolved,
		"class_fused": class_fused,
		"element_fused": element_fused,
		"player": [_quantize_sim_value(player.position.x), _quantize_sim_value(player.position.y), _quantize_sim_value(player_hp)],
		"rival": [_quantize_sim_value(rival.position.x), _quantize_sim_value(rival.position.y), _quantize_sim_value(rival_hp)],
		"team_combatants": [_team_state_signature(player_team), _team_state_signature(rival_team)],
		"projectiles": _projectile_state_signature(),
		"free_for_all": free_for_all_mode,
		"local_duel": local_duel_mode,
        "survival": [survival_mode, survival_wave_index, _quantize_sim_value(survival_damage_multiplier), survival_wave_pending],
		"boss": [boss_challenge_mode, boss_phase, boss_attack_cycle, _quantize_sim_value(boss_attack_cooldown), _quantize_sim_value(boss_telegraph_remaining), boss_telegraph_pattern, _quantize_sim_value(boss_vulnerable_timer)],
		"cooperative_boss": cooperative_boss_mode,
		"ai_only": [ai_only_mode, rival_class_fused, rival_element_fused, str(ai_blue_agent.style_id) if ai_blue_agent != null else "", str(ai_red_agent.style_id) if ai_red_agent != null else "", int(ai_blue_agent.rng.state) if ai_blue_agent != null else 0, int(ai_red_agent.rng.state) if ai_red_agent != null else 0, _quantize_sim_value(rival_special_cd), rival_special_pending, _quantize_sim_value(rival_special_elapsed), _quantize_sim_value(player_burn_tick)],
		"training": [free_training_mode, _quantize_sim_value(training_dummy_recovery_timer), _quantize_sim_value(training_damage_total), training_best_combo],
		"cooldowns": [_quantize_sim_value(player_attack_cd), _quantize_sim_value(rival_attack_cd), _quantize_sim_value(dash_cd), _quantize_sim_value(special_cd), _quantize_sim_value(player_projectile_cd), _quantize_sim_value(rival_projectile_cd)],
		"hitstun": [_quantize_sim_value(player_hitstun_timer), _quantize_sim_value(rival_hitstun_timer)],
		"combo": [player_combo_step, player_attack_connected, _quantize_sim_value(player_attack_damage_scale), rival_combo_step, rival_attack_connected, _quantize_sim_value(rival_attack_damage_scale)],
		"class_stacks": [berserker_stacks, rival_berserker_stacks],
		"statuses": [_status_signature(player_status_timers), _status_signature(rival_status_timers)],
		"movement": [_quantize_sim_value(player_air_height), _quantize_sim_value(player_jump_velocity), _quantize_sim_value(player_jump_gravity), player_is_running, _quantize_sim_value(player_landing_timer), _quantize_sim_value(counter_window_timer), _quantize_sim_value(counter_attack_flash)],
		"impact": [hitstop_ticks_remaining, _quantize_sim_value(player_stagger_meter), _quantize_sim_value(rival_stagger_meter), _quantize_sim_value(player_knockdown_timer), _quantize_sim_value(rival_knockdown_timer), _quantize_sim_value(player_recovery_invulnerability_timer), _quantize_sim_value(rival_recovery_invulnerability_timer)],
		"ended": ended,
		"pending_commands": [combat_commands, rival_combat_commands]
	}
	var hashing := HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	hashing.update(JSON.stringify(snapshot).to_utf8_buffer())
	return hashing.finish().hex_encode()


func _team_state_signature(team: Array[Dictionary]) -> Array:
	var signature: Array = []
	for combatant in team:
		var position := _combatant_position(combatant)
		var dash_direction: Vector2 = combatant.get("dash_direction", Vector2.ZERO)
		var input_direction: Vector2 = combatant.get("input_direction", Vector2.ZERO)
		signature.append([
			str(combatant.id), str(combatant.team), int(combatant.fighter_index), _quantize_sim_value(position.x), _quantize_sim_value(position.y),
			bool(combatant.get("engaged", false)),
			bool(combatant.get("guard_input_held", false)),
			_quantize_sim_value(input_direction.x),
			_quantize_sim_value(input_direction.y),
			_quantize_sim_value(float(combatant.get("facing", 1.0))),
			bool(combatant.get("evolved", false)),
			bool(combatant.get("class_fused", false)),
			bool(combatant.get("element_fused", false)),
			_quantize_sim_value(_combatant_hp(combatant)), _quantize_sim_value(float(combatant.max_hp)),
			_quantize_sim_value(float(combatant.get("energy", 0.0))),
			_quantize_sim_value(float(combatant.attack_cooldown)),
			_quantize_sim_value(float(combatant.attack_windup)),
			_quantize_sim_value(float(combatant.get("attack_elapsed", 0.0))),
			_quantize_sim_value(float(combatant.get("attack_duration", 0.0))),
			_quantize_sim_value(float(combatant.get("attack_startup", 0.0))),
			_quantize_sim_value(float(combatant.get("attack_active", 0.0))),
			bool(combatant.get("attack_pending", false)),
			bool(combatant.get("attack_resolved", false)),
			bool(combatant.get("attack_connected", false)),
			bool(combatant.get("attack_heavy", false)),
			int(combatant.get("attack_vertical_direction", 0)),
			_quantize_sim_value(float(combatant.get("attack_damage_scale", 1.0))),
			int(combatant.get("attack_combo_step", 0)),
			_quantize_sim_value(float(combatant.get("attack_flash", 0.0))),
			_quantize_sim_value(float(combatant.get("special_cooldown", 0.0))),
			_quantize_sim_value(float(combatant.get("special_elapsed", 0.0))),
			_quantize_sim_value(float(combatant.get("special_duration", 0.0))),
			_quantize_sim_value(float(combatant.get("special_startup", 0.0))),
			_quantize_sim_value(float(combatant.get("special_active", 0.0))),
			bool(combatant.get("special_pending", false)),
			_quantize_sim_value(float(combatant.get("special_flash", 0.0))),
			_quantize_sim_value(float(combatant.get("dash_cooldown", 0.0))),
			_quantize_sim_value(float(combatant.get("dash_invulnerability", 0.0))),
			_quantize_sim_value(float(combatant.get("dash_animation_remaining", 0.0))),
			_quantize_sim_value(float(combatant.get("dash_elapsed", 0.0))),
			_quantize_sim_value(dash_direction.x),
			_quantize_sim_value(dash_direction.y),
			bool(combatant.get("dash_move_pending", false)),
			_quantize_sim_value(float(combatant.get("projectile_cooldown", 0.0))),
			bool(combatant.get("is_running", false)),
			_quantize_sim_value(float(combatant.get("air_height", 0.0))),
			_quantize_sim_value(float(combatant.get("jump_velocity", 0.0))),
			_quantize_sim_value(float(combatant.get("jump_gravity", 920.0))),
			_quantize_sim_value(float(combatant.get("landing_timer", 0.0))),
			_quantize_sim_value(float(combatant.get("counter_window", 0.0))),
			_quantize_sim_value(float(combatant.get("counter_flash", 0.0))),
			int(combatant.get("class_stacks", 0)),
			_quantize_sim_value(float(combatant.get("stagger_meter", 0.0))),
			bool(combatant.get("guarding", false)),
			_quantize_sim_value(float(combatant.get("hit_flash", 0.0))),
			_quantize_sim_value(float(combatant.get("hit_elapsed", 0.0))),
			int(combatant.get("animation_state", FighterAnim.IDLE)),
			_quantize_sim_value(float(combatant.hitstun)),
			_quantize_sim_value(float(combatant.knockdown)),
			_quantize_sim_value(float(combatant.recovery_invulnerability)),
			_status_signature(_status_timers_for_combatant(combatant)),
			_quantize_sim_value(float(combatant.get("burn_tick", 0.0))),
			_quantize_sim_value(float(combatant.get("support_cooldown", 0.0))),
			int(combatant.support_agent.rng.state) if combatant.get("support_agent") != null else 0
		])
	return signature


func _projectile_state_signature() -> Array:
	var signature: Array = []
	for projectile in projectiles:
		var position: Vector2 = projectile.position
		var velocity: Vector2 = projectile.velocity
		signature.append([str(projectile.owner), _quantize_sim_value(position.x), _quantize_sim_value(position.y), _quantize_sim_value(velocity.x), _quantize_sim_value(velocity.y), _quantize_sim_value(float(projectile.life)), _quantize_sim_value(float(projectile.damage)), projectile.statuses])
	return signature


func _quantize_sim_value(value: float) -> float:
	return roundf(value * 1000000.0) / 1000000.0


func _status_signature(statuses: Dictionary) -> Array:
	var keys: Array = statuses.keys()
	keys.sort()
	var result: Array = []
	for key in keys:
		result.append([str(key), _quantize_sim_value(float(statuses[key]))])
	return result


func _tick_impact_states(delta: float) -> void:
	var knockdown_rules: Dictionary = combat_tuning.knockdown
	var decay := float(knockdown_rules.stagger_decay_per_second) * delta
	player_stagger_meter = maxf(0.0, player_stagger_meter - decay)
	rival_stagger_meter = maxf(0.0, rival_stagger_meter - decay)
	if player_knockdown_timer > 0.0:
		player_knockdown_timer = maxf(0.0, player_knockdown_timer - delta)
		if player_knockdown_timer == 0.0:
			player_recovery_invulnerability_timer = _recovery_invulnerability_duration(_current_fighter())
	elif player_recovery_invulnerability_timer > 0.0:
		player_recovery_invulnerability_timer = maxf(0.0, player_recovery_invulnerability_timer - delta)
	if rival_knockdown_timer > 0.0:
		rival_knockdown_timer = maxf(0.0, rival_knockdown_timer - delta)
		if rival_knockdown_timer == 0.0:
			var rival_fighter: Dictionary = arena_roster[int(rival_team[0].fighter_index)]
			rival_recovery_invulnerability_timer = _recovery_invulnerability_duration(rival_fighter)
	elif rival_recovery_invulnerability_timer > 0.0:
		rival_recovery_invulnerability_timer = maxf(0.0, rival_recovery_invulnerability_timer - delta)


func _apply_hitstop(kind: String) -> void:
	var hitstop_profile: Dictionary = combat_tuning.hitstop_ticks
	hitstop_ticks_remaining = maxi(hitstop_ticks_remaining, int(hitstop_profile.get(kind, hitstop_profile.light)))


func _add_stagger(target: String, amount: float) -> void:
	var knockdown_rules: Dictionary = combat_tuning.knockdown
	var threshold := float(knockdown_rules.stagger_threshold)
	if target == "rival":
		rival_stagger_meter += amount
		if rival_stagger_meter >= threshold:
			rival_stagger_meter = 0.0
			rival_knockdown_timer = float(knockdown_rules.duration)
			rival_hitstun_timer = 0.0
			rival_hit_flash = 0.0
			rival_attack_pending = false
			rival_attack_flash = 0.0
			_spawn_burst(rival.position + Vector2(0.0, -28.0), Color("#e5d1a8"), 14)
	else:
		player_stagger_meter += amount
		if player_stagger_meter >= threshold:
			player_stagger_meter = 0.0
			player_knockdown_timer = float(knockdown_rules.duration)
			player_air_height = 0.0
			player_jump_velocity = 0.0
			player_landing_timer = 0.0
			player_hitstun_timer = 0.0
			player_hit_flash = 0.0
			player_attack_pending = false
			player_attack_flash = 0.0
			player_special_pending = false
			special_flash = 0.0
			player_dash_move_pending = false
			player_dash_animation_timer = 0.0
			player_guarding = false
			player_combo_step = 0
			_spawn_burst(player.position + Vector2(0.0, -24.0), Color("#e5d1a8"), 14)


func _unhandled_input(event: InputEvent) -> void:
	if competitive_loadout_popup != null and competitive_loadout_popup.visible:
		if event.is_action_pressed("ui_cancel"):
			competitive_loadout_popup.hide()
			get_viewport().set_input_as_handled()
		return
	if controls_panel != null and controls_panel.visible:
		if event.is_action_pressed("ui_cancel"):
			_toggle_controls_panel()
			get_viewport().set_input_as_handled()
		return
	if tournament_active:
		if ended and event.is_action_pressed("rematch", false, false):
			_queue_combat_command({"action":"rematch"})
		get_viewport().set_input_as_handled()
		return
	if ai_only_mode:
		return
	if local_duel_mode and event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_J:
				_queue_rival_combat_command({"action":"light", "vertical":_read_local_rival_attack_vertical_direction()})
			KEY_K:
				_queue_rival_combat_command({"action":"heavy", "vertical":_read_local_rival_attack_vertical_direction()})
			KEY_L:
				_queue_rival_combat_command({"action":"special"})
			KEY_U:
				_queue_rival_combat_command({"action":"dash"})
			_:
				pass
		if event.keycode in [KEY_J, KEY_K, KEY_L, KEY_U]:
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("light", false, false):
		_queue_combat_command({"action": "light", "vertical": _read_attack_vertical_direction()})
	elif event.is_action_pressed("heavy", false, false):
		_queue_combat_command({"action": "heavy", "vertical": _read_attack_vertical_direction()})
	elif event.is_action_pressed("special", false, false):
		_queue_combat_command({"action": "special"})
	elif event.is_action_pressed("dash", false, false):
		_queue_combat_command({"action": "dash"})
	elif event.is_action_pressed("cycle_creature", false, false):
		_queue_combat_command({"action": "cycle_creature"})
	elif event.is_action_pressed("toggle_class_fusion", false, false):
		_queue_combat_command({"action": "toggle_class_fusion"})
	elif event.is_action_pressed("toggle_element_fusion", false, false):
		_queue_combat_command({"action": "toggle_element_fusion"})
	elif event.is_action_pressed("toggle_evolution", false, false):
		_queue_combat_command({"action": "toggle_evolution"})
	elif event.is_action_pressed("jump", false, false):
		_queue_combat_command({"action": "jump"})
	elif event.is_action_pressed("exploration", false, false) and not ended:
		get_tree().change_scene_to_file("res://scenes/exploration.tscn")
	elif event.is_action_pressed("rematch", false, false) and (ended or free_training_mode):
		_queue_combat_command({"action": "rematch"})


func _create_fighters() -> void:
	var fighter := _current_fighter()
	player = Node2D.new()
	player.name = str(fighter.id)
	player.position = Vector2(190.0, 270.0)
	add_child(player)
	player_sprite = Sprite2D.new()
	player_sprite.texture = load(str(fighter.get("idle_animation", fighter.texture)))
	player_sprite.hframes = 4 if fighter.has("idle_animation") else 1
	player_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var player_scale := float(fighter.get("idle_scale", 0.24)) if player_sprite.hframes == 4 else 0.24
	player_sprite.scale = Vector2(player_scale, player_scale)
	player_sprite.position = Vector2(0.0, -54.0)
	player.add_child(player_sprite)

	rival = Node2D.new()
	rival.name = "Brambleback"
	rival.position = Vector2(480.0, 305.0)
	add_child(rival)
	rival_sprite = Sprite2D.new()
	var rival_fighter: Dictionary = arena_roster[1]
	rival_sprite.texture = load(str(rival_fighter.get("idle_animation", rival_fighter.texture)))
	rival_sprite.hframes = 4 if rival_fighter.has("idle_animation") else 1
	rival_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var rival_scale := float(rival_fighter.get("idle_scale", 0.24)) if rival_sprite.hframes == 4 else 0.24
	rival_sprite.scale = Vector2(rival_scale, rival_scale)
	rival_facing = -1.0
	rival_sprite.position = Vector2(0.0, -52.0)
	rival.add_child(rival_sprite)
	arena_team_size = clampi(arena_team_size, 1, 4)
	player_team = [_make_primary_combatant(player, player_sprite, "blue", player_species_index)]
	rival_team = [_make_primary_combatant(rival, rival_sprite, "red", 1)]
	_populate_team_supports()
	_refresh_combatant_registry()


func _populate_team_supports() -> void:
	var blue_roster_order: Array[int] = [2, 3, 1, 0]
	var red_roster_order: Array[int] = [3, 2, 0, 1]
	blue_roster_order.erase(player_species_index)
	red_roster_order.erase(1)
	var blue_spawns: Array[Vector2] = [Vector2(105.0, 210.0), Vector2(105.0, 315.0), Vector2(270.0, 210.0)]
	var red_spawns: Array[Vector2] = [Vector2(535.0, 220.0), Vector2(535.0, 315.0), Vector2(370.0, 315.0)]
	for support_index in range(arena_team_size - 1):
		var blue_index := blue_roster_order[support_index]
		var red_index := red_roster_order[support_index]
		player_team.append(_create_support_combatant(blue_index, "blue", blue_spawns[support_index], false))
		rival_team.append(_create_support_combatant(red_index, "red", red_spawns[support_index], true))


func _set_arena_team_size(requested_size: int) -> void:
	var new_size := clampi(requested_size, 1, 4)
	if new_size == arena_team_size and not local_duel_mode and not free_for_all_mode and not survival_mode and not boss_challenge_mode and not ai_only_mode and not free_training_mode and not competitive_trial_active:
		return
	_reset_match()
	local_duel_mode = false
	for team in [player_team, rival_team]:
		for index in range(1, team.size()):
			var support: Dictionary = team[index]
			(support.node as Node2D).queue_free()
		team.resize(1)
	free_for_all_mode = false
	survival_mode = false
	boss_challenge_mode = false
	cooperative_boss_mode = false
	ai_only_mode = false
	free_training_mode = false
	rival_team[0].id = str(arena_roster[1].id)
	rival_team[0].fighter_index = 1
	rival_team[0].max_hp = float(arena_roster[int(rival_team[0].fighter_index)].max_hp)
	rival.name = "Brambleback"
	rival_sprite.texture = load(str(arena_roster[1].get("idle_animation", arena_roster[1].texture)))
	rival_sprite.hframes = 4 if arena_roster[1].has("idle_animation") else 1
	rival_sprite.scale = Vector2(0.24, 0.24)
	rival_sprite.position = Vector2(0.0, -52.0)
	rival_facing = -1.0
	arena_team_size = new_size
	player_team[0].team = "blue"
	rival_team[0].team = "red"
	_populate_team_supports()
	_refresh_combatant_registry()
	_reset_match()
	_update_hud()
	queue_redraw()
	var mode_button := ui.get_node_or_null("ArenaModeButton") as Button
	if mode_button != null:
		mode_button.text = _arena_mode_label()
	if is_instance_valid(controls_hint_label):
		controls_hint_label.visible = arena_team_size <= 2 and not free_for_all_mode


func _set_free_for_all() -> void:
	_reset_match()
	for team in [player_team, rival_team]:
		for index in range(1, team.size()):
			var support: Dictionary = team[index]
			(support.node as Node2D).queue_free()
		team.resize(1)
	free_for_all_mode = true
	survival_mode = false
	boss_challenge_mode = false
	cooperative_boss_mode = false
	ai_only_mode = false
	free_training_mode = false
	arena_team_size = 1
	player_team[0].team = "ffa_0"
	rival_team[0].team = "ffa_1"
	var spawn_points: Array[Vector2] = [Vector2(90.0, 245.0), Vector2(100.0, 315.0), Vector2(250.0, 245.0), Vector2(390.0, 315.0), Vector2(540.0, 245.0), Vector2(530.0, 315.0)]
	for participant_index in range(6):
		var fighter_index := participant_index % arena_roster.size()
		var spawn := spawn_points[participant_index]
		rival_team.append(_create_support_combatant(fighter_index, "ffa_%d" % (participant_index + 2), spawn, spawn.x > 320.0))
	_refresh_combatant_registry()
	_reset_match()
	_update_hud()
	queue_redraw()
	var mode_button := ui.get_node_or_null("ArenaModeButton") as Button
	if mode_button != null:
		mode_button.text = _arena_mode_label()
	if is_instance_valid(controls_hint_label):
		controls_hint_label.visible = false


func _set_survival_mode() -> void:
	_reset_match()
	survival_minigame_completed = false
	for team in [player_team, rival_team]:
		for index in range(1, team.size()):
			var teammate: Dictionary = team[index]
			(teammate.node as Node2D).queue_free()
		team.resize(1)
	free_for_all_mode = false
	survival_mode = true
	boss_challenge_mode = false
	cooperative_boss_mode = false
	ai_only_mode = false
	free_training_mode = false
	arena_team_size = 1
	player_team[0].team = "blue"
	rival_team[0].team = "red"
	_spawn_survival_wave(1)
	_update_hud()
	queue_redraw()
	var mode_button := ui.get_node_or_null("ArenaModeButton") as Button
	if mode_button != null:
		mode_button.text = _arena_mode_label()
		mode_button.disabled = survival_minigame_mode
	if survival_minigame_mode:
		for node_name in ["TournamentButton", "CompetitiveTrialButton", "ArenaRulesetOption"]:
			var option := ui.get_node_or_null(node_name)
			if option != null:
				option.visible = false
	if is_instance_valid(controls_hint_label):
		controls_hint_label.visible = false


func _set_boss_challenge_mode(cooperative: bool = false) -> void:
	if cooperative:
		_set_arena_team_size(2)
	else:
		_reset_match()
	if not cooperative:
		for index in range(1, player_team.size()):
			var ally: Dictionary = player_team[index]
			(ally.node as Node2D).queue_free()
		player_team.resize(1)
	for index in range(1, rival_team.size()):
		var support: Dictionary = rival_team[index]
		(support.node as Node2D).queue_free()
	rival_team.resize(1)
	free_for_all_mode = false
	survival_mode = false
	boss_challenge_mode = true
	cooperative_boss_mode = cooperative
	arena_music_player = get_node("/root/AudioSettings").play_music_track("res://assets/audio/music_rootback_ancient_guardian.wav", -10.0)
	ai_only_mode = false
	free_training_mode = false
	arena_team_size = 2 if cooperative else 1
	player_team[0].team = "blue"
	rival_team[0].team = "red"
	rival_team[0].id = "crowned_rootback"
	rival_team[0].max_hp = 700.0 if cooperative else 520.0
	rival.name = "CrownedRootback"
	rival.position = Vector2(475.0, 294.0)
	rival_sprite.texture = load("res://assets/bosses/crowned-rootback.png")
	rival_sprite.hframes = 1
	rival_sprite.scale = Vector2(0.16, 0.16)
	rival_sprite.position = Vector2(0.0, -82.0)
	rival_facing = 1.0
	rival_hp = float(rival_team[0].max_hp)
	boss_phase = 1
	boss_attack_cycle = 0
	boss_attack_cooldown = 0.8
	boss_telegraph_remaining = 0.0
	boss_telegraph_pattern = ""
	boss_vulnerable_timer = 0.0
	_refresh_combatant_registry()
	_update_hud()
	queue_redraw()
	var mode_button := ui.get_node_or_null("ArenaModeButton") as Button
	if mode_button != null:
		mode_button.text = _arena_mode_label()
	if is_instance_valid(controls_hint_label):
		controls_hint_label.visible = false


func _set_free_training_mode() -> void:
	_set_arena_team_size(1)
	free_training_mode = true
	training_dummy_recovery_timer = 0.0
	training_damage_total = 0.0
	training_best_combo = 0
	rival.position = Vector2(470.0, 270.0)
	rival_hp = float(rival_team[0].max_hp)
	_update_hud()
	queue_redraw()
	var mode_button := ui.get_node_or_null("ArenaModeButton") as Button
	if mode_button != null:
		mode_button.text = _arena_mode_label()
	if is_instance_valid(controls_hint_label):
		controls_hint_label.visible = false


func _set_ai_only_mode(blue_fighter_index: int = -1, red_fighter_index: int = -1, blue_style: String = "aggressive", red_style: String = "aggressive", agent_seed: int = 1, requested_team_size: int = 1) -> void:
	_set_arena_team_size(requested_team_size)
	free_for_all_mode = false
	survival_mode = false
	boss_challenge_mode = false
	cooperative_boss_mode = false
	ai_only_mode = true
	free_training_mode = false
	if blue_fighter_index >= 0:
		player_species_index = posmod(blue_fighter_index, arena_roster.size())
		player_team[0].fighter_index = player_species_index
		player_team[0].id = str(arena_roster[player_species_index].id)
		player_team[0].max_hp = float(arena_roster[player_species_index].max_hp)
		_update_player_appearance()
	var rival_fighter_index := posmod(red_fighter_index, arena_roster.size()) if red_fighter_index >= 0 else (player_species_index + 1) % arena_roster.size()
	rival_team[0].fighter_index = rival_fighter_index
	rival_team[0].id = str(arena_roster[rival_fighter_index].id)
	for team in [player_team, rival_team]:
		for support_index in range(1, team.size()):
			(team[support_index].node as Node2D).queue_free()
		team.resize(1)
	_populate_team_supports()
	_refresh_combatant_registry()
	ai_blue_agent = CombatAgentScript.new(blue_style, _combat_agent_seed(str(arena_roster[player_species_index].id), blue_style, agent_seed))
	ai_red_agent = CombatAgentScript.new(red_style, _combat_agent_seed(str(arena_roster[rival_fighter_index].id), red_style, agent_seed))
	rival_team[0].max_hp = float(arena_roster[rival_fighter_index].max_hp)
	rival.name = str(arena_roster[rival_fighter_index].id)
	rival_sprite.texture = load(str(arena_roster[rival_fighter_index].get("idle_animation", arena_roster[rival_fighter_index].texture)))
	rival_sprite.hframes = 4 if arena_roster[rival_fighter_index].has("idle_animation") else 1
	rival_sprite.scale = Vector2(float(arena_roster[rival_fighter_index].get("idle_scale", 0.24)), float(arena_roster[rival_fighter_index].get("idle_scale", 0.24)))
	rival_sprite.position = Vector2(0.0, -52.0)
	rival_facing = -1.0
	_refresh_combatant_registry()
	_reset_match()
	# Mirror the 1v1 spawn positions around the arena center for side-balance runs.
	player.position = Vector2(190.0, 270.0)
	rival.position = Vector2(450.0, 270.0)
	_update_hud()
	queue_redraw()
	var mode_button := ui.get_node_or_null("ArenaModeButton") as Button
	if mode_button != null:
		mode_button.text = _arena_mode_label()
	if is_instance_valid(controls_hint_label):
		controls_hint_label.visible = false


func _combat_agent_seed(creature_id: String, style_id: String, match_seed: int) -> int:
	var hashing := HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	var identity := "%s|%s|%d" % [creature_id, style_id, match_seed]
	hashing.update(identity.to_utf8_buffer())
	var digest: PackedByteArray = hashing.finish()
	var seed_value := 0
	for byte_index in range(4):
		seed_value = (seed_value << 8) | int(digest[byte_index])
	return maxi(1, seed_value)


func _record_ai_decision(side: String, phase: String, actor: Dictionary, target: Dictionary, distance: float, agent, decision: Dictionary) -> void:
	if not ai_decision_trace_enabled:
		return
	var move: Vector2 = decision.get("move", Vector2.ZERO)
	var toward_target := (_combatant_position(target) - _combatant_position(actor)).normalized() if not target.is_empty() else Vector2.ZERO
	ai_decision_trace.append([
		simulation_tick, side, phase, str(actor.get("id", "")), str(actor.get("team", side)),
		str(target.get("id", "")), str(target.get("team", "")), snappedf(distance, 0.001),
		int(agent.rng.state) if agent != null else 0,
		[snappedf(move.x, 0.0001), snappedf(move.y, 0.0001)],
		bool(decision.get("run", false)), bool(decision.get("attack", false)),
		bool(decision.get("special", false)), bool(decision.get("ranged", false)),
		bool(decision.get("guard", false)), bool(decision.get("support", false)),
		[snappedf(toward_target.x, 0.0001), snappedf(toward_target.y, 0.0001)]
	])


func _record_ai_special_phase(side: String, phase: String, pending_before: bool, elapsed_before: float) -> void:
	if not ai_only_mode or not ai_special_phase_trace_enabled:
		return
	var blue := side == "blue"
	var fighter_id := str(arena_roster[player_species_index].id) if blue else str(rival_team[0].id)
	var pending_after := player_special_pending if blue else rival_special_pending
	var elapsed_after := player_special_elapsed if blue else rival_special_elapsed
	ai_special_phase_trace.append({
		"tick":simulation_tick,
		"creature":fighter_id,
		"side":side,
		"phase":phase,
		"pending_before":pending_before,
		"elapsed_before":snappedf(elapsed_before,0.001),
		"pending_after":pending_after,
		"elapsed_after":snappedf(elapsed_after,0.001)
	})


func _capture_ai_only_input() -> Dictionary:
	if player_knockdown_timer > 0.0:
		return {"move":Vector2.ZERO, "run":false, "guard":false}
	var target := _nearest_enemy_combatant(_combatant_for_node(player), player.position)
	if target.is_empty():
		return {"move":Vector2.ZERO, "run":false, "guard":false}
	var target_position := ai_only_rival_snapshot_position if target.node == rival else _combatant_position(target)
	var offset := target_position - player.position
	var distance := offset.length()
	if absf(offset.x) > 1.0:
		player_facing = signf(offset.x)
	var attack_box := _make_melee_hitbox(player.position, player_facing, float(_current_fighter().reach), 56.0)
	var in_attack_range := attack_box.intersects(_make_hurtbox(target_position))
	var retreat_blocked := _ai_retreat_step_blocked(player.position, offset, float(_current_fighter().speed) * _class_movement_multiplier())
	var observation := {"direction":offset, "distance":distance, "in_attack_range":in_attack_range, "attack_ready":player_attack_cd <= 0.0 and player_attack_flash <= 0.0, "opponent_attacking":rival_attack_flash > 0.0, "opponent_recovering":rival_hitstun_timer > 0.0 or rival_knockdown_timer > 0.0, "retreat_blocked":retreat_blocked, "tick":simulation_tick}
	var decision: Dictionary = ai_blue_agent.decide(observation)
	_record_ai_decision("blue", "movement_input", _combatant_for_node(player), target, distance, ai_blue_agent, decision)
	return {"move":decision.move, "run":decision.run, "guard":decision.guard}


func _queue_ai_only_command() -> void:
	if ended or player_hp <= 0.0:
		return
	if player_knockdown_timer > 0.0:
		_queue_combat_command({"action":"jump"})
		return
	var combo_ready := _ai_player_combo_ready()
	if (player_attack_flash > 0.0 and not combo_ready) or player_dash_animation_timer > 0.0 or special_flash > 0.0 or player_guarding or player_hitstun_timer > 0.0:
		return
	var target := _nearest_enemy_combatant(_combatant_for_node(player), player.position)
	if target.is_empty():
		return
	var target_position := ai_only_rival_snapshot_position if target.node == rival else _combatant_position(target)
	var attack_reach := float(_current_fighter().reach) + (COMBO_FOLLOWUP_REACH_BONUS if combo_ready else 0.0)
	var attack_box := _make_melee_hitbox(player.position, player_facing, attack_reach, 56.0)
	var distance := player.position.distance_to(target_position)
	var player_fighter: Dictionary = _current_fighter()
	var retreat_blocked := _ai_retreat_step_blocked(player.position, target_position - player.position, float(player_fighter.speed) * _class_movement_multiplier())
	var observation := {"direction":target_position - player.position, "distance":distance, "in_attack_range":attack_box.intersects(_make_hurtbox(target_position)), "attack_ready":(player_attack_cd <= 0.0 and player_attack_flash <= 0.0) or combo_ready, "combo_ready":combo_ready, "special_ready":special_cd <= 0.0 and special_flash <= 0.0 and _can_afford_special("blue"), "in_special_range":distance <= _special_range(), "projectile_ready":player_projectile_cd <= 0.0, "in_projectile_range":distance >= AI_PROJECTILE_MIN_RANGE and distance <= 370.0, "opponent_attacking":rival_attack_flash > 0.0, "opponent_recovering":rival_hitstun_timer > 0.0 or rival_knockdown_timer > 0.0, "retreat_blocked":retreat_blocked, "tick":simulation_tick}
	var decision: Dictionary = ai_blue_agent.decide(observation)
	_record_ai_decision("blue", "combat_action", _combatant_for_node(player), target, distance, ai_blue_agent, decision)
	if bool(decision.ranged):
		_queue_combat_command({"action":"ranged"})
	elif bool(decision.special):
		_queue_combat_command({"action":"special"})
	elif bool(decision.attack):
		_queue_combat_command({"action":"light", "vertical":0})


func _ai_player_combo_ready() -> bool:
	if not ai_only_mode or player_attack_flash <= 0.0 or not player_attack_resolved or not player_attack_connected or player_attack_heavy:
		return false
	var combo_profile: Dictionary = _current_fighter().combo_profile
	var chain_start := player_attack_windup + player_attack_impact
	var chain_end := chain_start + float(combo_profile.chain_window)
	return player_attack_elapsed >= chain_start and player_attack_elapsed <= chain_end and player_combo_step < int(combo_profile.max_hits) - 1


func _ai_retreat_step_blocked(actor_position: Vector2, direction_to_target: Vector2, movement_speed: float) -> bool:
	if direction_to_target.is_zero_approx():
		return true
	var retreat_direction := -direction_to_target.normalized()
	var candidate := actor_position + retreat_direction * maxf(movement_speed, 0.0) * COMBAT_TICK_DELTA
	var clamped_candidate := Vector2(
		clampf(candidate.x, ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0),
		clampf(candidate.y, ARENA_RECT.position.y + 32.0, ARENA_RECT.end.y - 5.0)
	)
	return clamped_candidate.distance_squared_to(actor_position) <= 0.000001


func _queue_ai_only_rival_command() -> void:
	if ended or rival_hp <= 0.0 or rival_hitstun_timer > 0.0 or rival_knockdown_timer > 0.0:
		return
	if rival_special_pending:
		return
	var combo_ready := _ai_rival_combo_ready()
	var attack_available := (rival_attack_cd <= 0.0 and rival_attack_flash <= 0.0) or combo_ready
	var special_available := rival_special_cd <= 0.0 and rival_attack_flash <= 0.0 and _can_afford_special("red")
	var projectile_available := rival_projectile_cd <= 0.0
	if not attack_available and not special_available and not projectile_available:
		return
	var fighter: Dictionary = arena_roster[int(rival_team[0].fighter_index)]
	var target := _nearest_enemy_combatant(_combatant_for_node(rival), rival.position)
	if target.is_empty():
		return
	var target_position := ai_only_player_snapshot_position if target.node == player else _combatant_position(target)
	var offset := target_position - rival.position
	var facing := signf(offset.x) if not is_zero_approx(offset.x) else rival_facing
	var attack_reach := float(fighter.reach) + (COMBO_FOLLOWUP_REACH_BONUS if combo_ready else 0.0)
	var attack_box := _make_melee_hitbox(ai_only_rival_snapshot_position, facing, attack_reach, 56.0)
	var in_attack_range := attack_box.intersects(_make_hurtbox(target_position))
	var distance := offset.length()
	var target_attacking := player_attack_flash > 0.0 if bool(target.primary) else float(target.get("attack_windup", 0.0)) > 0.0
	var target_recovering := player_hitstun_timer > 0.0 or player_knockdown_timer > 0.0 if bool(target.primary) else float(target.get("hitstun", 0.0)) > 0.0 or float(target.get("knockdown", 0.0)) > 0.0
	var class_stats: Dictionary = _rival_class_stats(fighter) if _uses_rival_profile_stats() else {"mobility":3.0}
	var mobility_multiplier := clampf(1.0 + (float(class_stats.mobility) - 3.0) * 0.018, 0.94, 1.06)
	var retreat_blocked := _ai_retreat_step_blocked(rival.position, offset, float(fighter.speed) * mobility_multiplier)
	var observation := {"direction":offset, "distance":distance, "in_attack_range":in_attack_range, "attack_ready":attack_available, "combo_ready":combo_ready, "special_ready":special_available, "in_special_range":distance <= _rival_special_range(fighter), "projectile_ready":projectile_available, "in_projectile_range":distance >= AI_PROJECTILE_MIN_RANGE and distance <= 370.0, "opponent_attacking":target_attacking, "opponent_recovering":target_recovering, "retreat_blocked":retreat_blocked, "tick":simulation_tick}
	var decision: Dictionary = ai_red_agent.decide(observation)
	_record_ai_decision("red", "combat_action", _combatant_for_node(rival), target, distance, ai_red_agent, decision)
	if bool(decision.ranged) and projectile_available:
		_queue_rival_combat_command({"action":"ai_only_ranged"})
		return
	if bool(decision.special) and special_available:
		if ai_only_mode:
			ai_only_rival_special_queued = true
			return
		if not _spend_special_energy("red"):
			return
		var recovery_multiplier := float(_rival_class_fusion(fighter).recovery_multiplier) if rival_class_fused else 1.0
		rival_special_cd = 4.0 * recovery_multiplier
		rival_special_elapsed = 0.0
		rival_special_duration = 0.76
		rival_special_pending = true
		_telemetry_add("red_special_starts", 1)
		return
	if not bool(decision.attack):
		return
	_queue_rival_combat_command({"action":"ai_only_light", "combo_ready":combo_ready})


func _start_ai_only_rival_attack(combo_ready: bool) -> void:
	if ended or rival_hp <= 0.0 or rival_hitstun_timer > 0.0 or rival_knockdown_timer > 0.0 or rival_special_pending:
		return
	if rival_attack_flash > 0.0 and not combo_ready or rival_attack_cd > 0.0 and not combo_ready:
		return
	var fighter: Dictionary = arena_roster[int(rival_team[0].fighter_index)]
	var combo_profile: Dictionary = fighter.combo_profile
	if combo_ready:
		rival_combo_step += 1
	else:
		rival_combo_step = 0
	var damage_scaling: Array = combo_profile.damage_scaling
	rival_attack_damage_scale = float(damage_scaling[mini(rival_combo_step, damage_scaling.size() - 1)])
	_telemetry_add("red_attack_starts", 1)
	rival_attack_cd = float(fighter.attack_profile.duration)
	rival_attack_elapsed = 0.0
	rival_attack_duration = float(fighter.attack_profile.duration)
	rival_attack_flash = rival_attack_duration
	rival_attack_pending = true
	rival_attack_resolved = false
	rival_attack_connected = false


func _resolve_ai_only_rival_special() -> void:
	if not ai_only_rival_special_queued or not ai_only_mode:
		return
	ai_only_rival_special_queued = false
	if rival_special_cd > 0.0 or rival_attack_flash > 0.0 or rival_hp <= 0.0 or not _spend_special_energy("red"):
		return
	var fighter: Dictionary = arena_roster[int(rival_team[0].fighter_index)]
	var recovery_multiplier := float(_rival_class_fusion(fighter).recovery_multiplier) if rival_class_fused else 1.0
	rival_special_cd = 4.0 * recovery_multiplier
	rival_special_elapsed = 0.0
	rival_special_duration = 0.76
	rival_special_pending = true
	_record_ai_special_phase("red", "started", false, 0.0)
	_telemetry_add("red_special_starts", 1)


func _ai_rival_combo_ready() -> bool:
	if not _uses_rival_profile_stats() or rival_attack_flash <= 0.0 or not rival_attack_resolved or not rival_attack_connected:
		return false
	var fighter: Dictionary = arena_roster[int(rival_team[0].fighter_index)]
	var combo_profile: Dictionary = fighter.combo_profile
	var attack_profile: Dictionary = fighter.attack_profile
	var chain_start := float(attack_profile.windup) + float(attack_profile.impact)
	var chain_end := chain_start + float(combo_profile.chain_window)
	return rival_attack_elapsed >= chain_start and rival_attack_elapsed <= chain_end and rival_combo_step < int(combo_profile.max_hits) - 1


func _update_training_dummy(delta: float) -> void:
	if training_dummy_recovery_timer <= 0.0:
		return
	training_dummy_recovery_timer = maxf(0.0, training_dummy_recovery_timer - delta)
	if training_dummy_recovery_timer <= 0.001:
		training_dummy_recovery_timer = 0.0
		rival_hp = float(rival_team[0].max_hp)
		rival_sprite.modulate = Color.WHITE
		rival_knockdown_timer = 0.0
		rival_recovery_invulnerability_timer = 0.0
		_update_hud()


func _reset_training_session() -> void:
	player_hp = float(player_team[0].max_hp)
	rival_hp = float(rival_team[0].max_hp)
	player_has_engaged = false
	hitstop_ticks_remaining = 0
	player_attack_cd = 0.0
	player_attack_flash = 0.0
	player_attack_pending = false
	player_special_pending = false
	special_flash = 0.0
	special_cd = 0.0
	dash_cd = 0.0
	training_dummy_recovery_timer = 0.0
	training_damage_total = 0.0
	training_best_combo = 0
	player_status_timers.clear()
	rival_status_timers.clear()
	player_combo_step = 0
	player_attack_connected = false
	rival_knockdown_timer = 0.0
	rival_recovery_invulnerability_timer = 0.0
	player.position = Vector2(190.0, 270.0)
	rival.position = Vector2(470.0, 270.0)
	rival_sprite.modulate = Color.WHITE
	_update_hud()


func _spawn_survival_wave(wave_number: int) -> void:
	survival_wave_pending = false
	for index in range(1, rival_team.size()):
		var previous_enemy: Dictionary = rival_team[index]
		(previous_enemy.node as Node2D).queue_free()
	rival_team.resize(1)
	survival_wave_index = maxi(1, wave_number)
	rival_team[0].team = "red"
	var enemy_scale := 1.0
	if survival_minigame_mode:
		enemy_scale = 0.84 + 0.16 * float(clampi(survival_minigame_difficulty, 0, 2))
	survival_damage_multiplier = (1.0 + float(survival_wave_index - 1) * 0.08) * enemy_scale
	rival_hp = (100.0 + minf(120.0, float(survival_wave_index - 1) * 10.0)) * enemy_scale
	rival_team[0].max_hp = rival_hp
	rival.position = Vector2(470.0, 270.0)
	rival_status_timers.clear()
	rival_burn_tick = 0.0
	player_burn_tick = 0.0
	rival_hitstun_timer = 0.0
	rival_knockdown_timer = 0.0
	rival_recovery_invulnerability_timer = 0.0
	rival_attack_cd = 0.0
	rival_attack_flash = 0.0
	rival_attack_pending = false
	var spawn_points: Array[Vector2] = [Vector2(550.0, 205.0), Vector2(560.0, 345.0), Vector2(395.0, 215.0)]
	var support_count := mini(3, survival_wave_index)
	for support_index in support_count:
		var fighter_index := (survival_wave_index + support_index) % arena_roster.size()
		var enemy := _create_support_combatant(fighter_index, "red", spawn_points[support_index], true)
		var max_hp := (100.0 + minf(120.0, float(survival_wave_index - 1) * 10.0)) * enemy_scale
		enemy.max_hp = max_hp
		enemy.hp = max_hp
		enemy.attack_damage = minf(20.0, 7.0 + float(survival_wave_index - 1) * 0.75) * enemy_scale
		rival_team.append(enemy)
	_refresh_combatant_registry()
	rival_animation_state = FighterAnim.IDLE
	message_label.visible = false
	_update_hud()
	queue_redraw()


func _advance_survival_wave() -> void:
	if survival_minigame_mode and survival_wave_index >= survival_wave_limit:
		survival_wave_pending = false
		survival_minigame_completed = true
		_finish_match(true)
	else:
		_spawn_survival_wave(survival_wave_index + 1)


func _cycle_arena_team_size(button: Button) -> void:
	if local_duel_mode:
		_toggle_local_duel_mode()
		button.text = _arena_mode_label()
		return
	if tournament_active or casual_arena_mode or free_arena_mode:
		return
	if free_training_mode:
		_set_boss_challenge_mode(true)
	elif cooperative_boss_mode:
		_set_ai_only_mode()
	elif ai_only_mode:
		_set_arena_team_size(1)
	elif boss_challenge_mode:
		_set_free_training_mode()
	elif survival_mode:
		_set_boss_challenge_mode()
	elif free_for_all_mode:
		_set_survival_mode()
	elif arena_team_size >= 4:
		_set_free_for_all()
	else:
		_set_arena_team_size(arena_team_size + 1)
	button.text = _arena_mode_label()


func _arena_mode_label() -> String:
	if local_duel_mode:
		return "LOCAL 1v1 · 2P" if arena_team_size == 1 else "LOCAL %dv%d" % [arena_team_size, arena_team_size]
	if casual_arena_mode:
		return "ARENA CASUAL"
	if free_arena_mode:
		return "ARENA FREE · UNNORMALIZED"
	if free_training_mode:
		return "TRAINING"
	if cooperative_boss_mode:
		return "CO-OP BOSS"
	if ai_only_mode:
		return "AI ONLY"
	if boss_challenge_mode:
		return "BOSS · P%d" % boss_phase
	if survival_mode:
		return "SURVIVAL %02d" % survival_wave_index
	if free_for_all_mode:
		return "MODE FFA"
	return "MODE %dv%d" % [arena_team_size, arena_team_size]


func _toggle_local_duel_mode() -> void:
	if tournament_active or competitive_trial_active or casual_arena_mode or free_arena_mode or survival_minigame_mode:
		return
	if not local_duel_mode:
		_set_arena_team_size(1)
		local_duel_mode = true
	elif arena_team_size < 4:
		_set_arena_team_size(arena_team_size + 1)
		local_duel_mode = true
	else:
		local_duel_mode = false
		_set_arena_team_size(1)
	if local_duel_mode:
		ai_red_agent = null
		ai_blue_agent = null
		_reset_match()
		player.position = Vector2(205.0, 270.0)
		rival.position = Vector2(435.0, 270.0)
		rival_facing = -1.0
	if is_instance_valid(local_duel_button_ref):
		local_duel_button_ref.text = ("LOCAL %dv%d" % [arena_team_size + 1, arena_team_size + 1]) if local_duel_mode and arena_team_size < 4 else "EXIT LOCAL" if local_duel_mode else "LOCAL 2P"
	if is_instance_valid(arena_mode_button_ref):
		arena_mode_button_ref.text = _arena_mode_label()
	if is_instance_valid(arena_ruleset_option):
		arena_ruleset_option.disabled = local_duel_mode
	if is_instance_valid(tournament_button):
		tournament_button.disabled = local_duel_mode
	if is_instance_valid(competitive_trial_button):
		competitive_trial_button.disabled = local_duel_mode
	if is_instance_valid(controls_hint_label):
		controls_hint_label.text = "P1 WASD move · SPACE light · ALT heavy · E special · SHIFT dash · C jump · CTRL guard\nP2 ARROWS move · J light · K heavy · L special · I guard · U dash" if local_duel_mode else "WASD / ARROWS OR GAMEPAD   ·   OPEN CONTROLS TO REMAP KEYBOARD / GAMEPAD"
		controls_hint_label.visible = local_duel_mode or arena_team_size <= 2 and not free_for_all_mode
		controls_hint_label.add_theme_font_size_override("font_size", 8 if local_duel_mode else 9)
	if local_duel_mode:
		message_label.visible = false
	_update_hud()


func _on_arena_ruleset_selected(option_index: int) -> void:
	if tournament_active or competitive_trial_active or ai_only_mode or boss_challenge_mode or survival_mode or free_for_all_mode or free_training_mode:
		_restore_arena_ruleset_selection()
		return
	var selected_ruleset := str(arena_ruleset_option.get_item_metadata(option_index))
	match selected_ruleset:
		"exhibition":
			_restore_exhibition_arena()
		"casual":
			if not _start_arena_ruleset("casual"):
				_restore_arena_ruleset_selection()
		"free":
			free_arena_warning.popup_centered()
		_:
			_restore_arena_ruleset_selection()


func _restore_arena_ruleset_selection() -> void:
	if not is_instance_valid(arena_ruleset_option):
		return
	for index in arena_ruleset_option.item_count:
		if str(arena_ruleset_option.get_item_metadata(index)) == active_arena_ruleset:
			arena_ruleset_option.select(index)
			return


func _confirm_free_arena() -> void:
	if not _start_arena_ruleset("free"):
		_restore_arena_ruleset_selection()


func _cancel_free_arena_warning() -> void:
	_restore_arena_ruleset_selection()


func _restore_exhibition_arena() -> void:
	if active_arena_ruleset == "exhibition" and not casual_arena_mode and not free_arena_mode:
		return
	arena_roster = _base_arena_roster.duplicate(true)
	casual_arena_mode = false
	free_arena_mode = false
	active_arena_ruleset = "exhibition"
	unified_capacity_normalization_enabled = false
	if is_instance_valid(arena_mode_button_ref):
		arena_mode_button_ref.disabled = false
	if is_instance_valid(competitive_trial_button):
		competitive_trial_button.disabled = false
	if is_instance_valid(tournament_button):
		tournament_button.disabled = false
	if is_instance_valid(tournament_status_label):
		tournament_status_label.text = ""
	if arena_team_size != 1 or free_for_all_mode or survival_mode or boss_challenge_mode or ai_only_mode or free_training_mode:
		_set_arena_team_size(1)
	player_team[0].fighter_index = player_species_index
	player_team[0].id = str(arena_roster[player_species_index].id)
	player_team[0].max_hp = float(arena_roster[player_species_index].max_hp)
	_configure_rival_roster_fighter(1 if player_species_index != 1 else 0)
	_reset_match()
	_update_player_appearance()
	_update_hud()
	_restore_arena_ruleset_selection()
	queue_redraw()


func _growth_adjusted_fighter(profile: Dictionary, level: int, include_equipment: bool = true) -> Dictionary:
	var adjusted := profile.duplicate(true)
	var levels := float(clampi(level, 1, ProfileStoreScript.MAX_LEVEL) - 1)
	adjusted.max_hp = float(profile.max_hp) + float(progression_combat_growth.get("maximum_hp", 0.0)) * levels
	adjusted.base_damage = float(profile.base_damage) + float(progression_combat_growth.get("base_damage", 0.0)) * levels
	adjusted.special_damage = float(profile.special_damage) + float(progression_combat_growth.get("special_damage", 0.0)) * levels
	adjusted.speed = float(profile.speed) + float(progression_combat_growth.get("speed", 0.0)) * levels
	adjusted.reach = float(profile.reach) + float(progression_combat_growth.get("reach", 0.0)) * levels
	adjusted["_arena_progression_level"] = int(level)
	adjusted["_arena_growth_applied"] = levels > 0.0
	return _apply_pve_equipment(adjusted, _equipped_item_for_creature(str(profile.get("id", "")))) if include_equipment else adjusted


func _equipped_item_for_creature(creature_id: String) -> Dictionary:
	if equipment_inventory == null:
		return {}
	var owned_item: Dictionary = equipment_inventory.equipment_for(creature_id)
	if owned_item.is_empty():
		return {}
	for catalog_item in competitive_loadout_source_rules.get("equipment", []):
		if str(catalog_item.get("id", "")) != str(owned_item.get("equipment_id", "")):
			continue
		var equipped: Dictionary = catalog_item.duplicate(true)
		equipped["instance_id"] = str(owned_item.get("instance_id", ""))
		return equipped
	return {}


func _equipment_band(rarity: String) -> int:
	var bands: Dictionary = arena_matchmaking_rules.get("casual", {}).get("equipment_rarity_bands", {})
	return int(bands.get(rarity, bands.get("none", 0)))


func _apply_pve_equipment(profile: Dictionary, item: Dictionary) -> Dictionary:
	var adjusted := profile.duplicate(true)
	var equipment_id := str(item.get("id", ""))
	var rarity := str(item.get("rarity", "none")) if not item.is_empty() else "none"
	var modifiers: Dictionary = item.get("capacity_modifiers", {}).duplicate(true) if not item.is_empty() else {}
	var power_weight := float(arena_matchmaking_rules.get("casual", {}).get("equipment_power_weight", 20.0))
	var equipment_power := 0.0
	for value in modifiers.values():
		equipment_power += absf(float(value)) * power_weight
	adjusted["_pve_equipment_id"] = equipment_id
	adjusted["_pve_equipment_instance_id"] = str(item.get("instance_id", ""))
	adjusted["_pve_equipment_rarity"] = rarity
	adjusted["_pve_equipment_band"] = _equipment_band(rarity)
	adjusted["_pve_equipment_power"] = equipment_power
	adjusted["_pve_equipment_modifiers"] = modifiers.duplicate(true)
	if modifiers.is_empty():
		return adjusted

	var class_data: Dictionary = class_catalog.get(str(profile.get("class_id", "")), {"stats":{"attack":3.0,"defense":3.0,"mobility":3.0,"control":3.0,"support":3.0}})
	var class_stats: Dictionary = class_data.get("stats", {})
	var attack_profile: Dictionary = profile.get("attack_profile", {})
	var combo_profile: Dictionary = profile.get("combo_profile", {})
	var energy_rules := _energy_rules()
	var special_cycle := float(energy_rules.get("special_cost", 30.0)) / maxf(float(energy_rules.get("regeneration_per_second", 8.0)), 0.000001)
	var class_attack := float(class_stats.get("attack", 3.0))
	var class_attack_multiplier := 1.0 + (class_attack - 3.0) * 0.035
	var source_values := {
		"life":float(profile.get("max_hp", 0.0)),
		"energy":float(profile.get("max_energy", energy_rules.get("maximum_energy", 100.0))),
		"strength":float(profile.get("base_damage", 0.0)) + (class_attack - 3.0) * 0.5,
		"speed":float(profile.get("speed", 0.0)),
		"mobility":float(class_stats.get("mobility", 3.0)),
		"defense":float(class_stats.get("defense", 3.0)),
		"reach":float(profile.get("reach", 0.0)),
		"control":float(class_stats.get("control", 3.0)),
		"recovery":_creature_capacity_source_value(profile, "recovery"),
		"dps":float(profile.get("base_damage", 0.0)) * class_attack_multiplier / maxf(float(attack_profile.get("duration", 0.5)), 0.000001) + float(profile.get("special_damage", 0.0)) * class_attack_multiplier / maxf(special_cycle, 0.000001),
		"combo_potential":_creature_capacity_source_value(profile, "combo_potential"),
		"invulnerability":_creature_capacity_source_value(profile, "invulnerability"),
		"healing":float(class_stats.get("support", 3.0)),
		"synergies":1.0,
		"passives":0.0
	}
	var capacity_rules: Dictionary = combat_tuning.get("unified_competitive_capacity", {})
	var base_ratings: Dictionary = CompetitiveCapacityScript.source_ratings(source_values, capacity_rules)
	var class_modifiers: Dictionary = {}
	for dimension in modifiers:
		var key := str(dimension)
		if not base_ratings.has(key):
			continue
		var base_rating := float(base_ratings[key])
		var adjusted_rating := base_rating + float(modifiers[key])
		var base_output := _capacity_output_value(key, base_rating, capacity_rules)
		var adjusted_output := _capacity_output_value(key, adjusted_rating, capacity_rules)
		var output_delta := adjusted_output - base_output
		match key:
			"life":
				adjusted.max_hp = maxf(1.0, float(adjusted.max_hp) + output_delta)
			"energy":
				adjusted.max_energy = maxf(1.0, float(adjusted.get("max_energy", energy_rules.get("maximum_energy", 100.0))) + output_delta)
				var base_multiplier := _capacity_runtime_multiplier(key, base_rating, capacity_rules)
				var adjusted_multiplier := _capacity_runtime_multiplier(key, adjusted_rating, capacity_rules)
				adjusted.pve_equipment_energy_multiplier = adjusted_multiplier / maxf(base_multiplier, 0.000001)
			"strength":
				adjusted.base_damage = maxf(0.1, float(adjusted.base_damage) + output_delta)
				adjusted.special_damage = maxf(0.1, float(adjusted.special_damage) + output_delta)
			"speed":
				adjusted.speed = maxf(1.0, float(adjusted.speed) + output_delta)
			"mobility", "defense", "control", "healing":
				var class_attribute := "support" if key == "healing" else key
				class_modifiers[class_attribute] = float(modifiers[key])
			"reach":
				adjusted.reach = maxf(1.0, float(adjusted.reach) + output_delta)
			"recovery":
				var adjusted_attack := attack_profile.duplicate(true)
				adjusted_attack.duration = maxf(float(adjusted_attack.get("windup", 0.0)) + float(adjusted_attack.get("impact", 0.0)) + 0.04, float(adjusted_attack.get("duration", 0.5)) + output_delta)
				adjusted.attack_profile = adjusted_attack
			"dps", "invulnerability", "synergies", "passives":
				var base_multiplier := _capacity_runtime_multiplier(key, base_rating, capacity_rules)
				var adjusted_multiplier := _capacity_runtime_multiplier(key, adjusted_rating, capacity_rules)
				adjusted["pve_equipment_%s_multiplier" % key] = adjusted_multiplier / maxf(base_multiplier, 0.000001)
			"combo_potential":
				var adjusted_combo := combo_profile.duplicate(true)
				var damage_scaling: Array = adjusted_combo.get("damage_scaling", []).duplicate()
				if damage_scaling.size() > 1:
					var chain_window := float(adjusted_combo.get("chain_window", 0.0))
					var later_total := 0.0
					for hit_index in range(1, damage_scaling.size()):
						later_total += float(damage_scaling[hit_index])
					var target_total := maxf(0.0, float(damage_scaling[0]) + later_total + output_delta / (1.0 + chain_window))
					var later_multiplier := maxf(0.0, target_total - float(damage_scaling[0])) / maxf(later_total, 0.000001)
					for hit_index in range(1, damage_scaling.size()):
						damage_scaling[hit_index] = float(damage_scaling[hit_index]) * later_multiplier
					adjusted_combo.damage_scaling = damage_scaling
					adjusted.combo_profile = adjusted_combo
	adjusted["_pve_equipment_class_modifiers"] = class_modifiers
	return adjusted


func _arena_power_index(profile: Dictionary) -> float:
	var fighter_class: Dictionary = class_catalog.get(str(profile.class_id), {"stats":{"attack":3.0,"defense":3.0,"mobility":3.0,"control":3.0,"support":3.0}})
	var stats: Dictionary = fighter_class.get("stats", {})
	return float(profile.max_hp) * 0.35 + float(profile.base_damage) * 2.5 + float(profile.special_damage) * 1.1 + float(profile.speed) * 0.15 + float(profile.reach) * 0.12 + float(stats.get("attack", 3.0)) * 4.0 + float(stats.get("defense", 3.0)) * 3.0 + float(profile.get("_pve_equipment_power", 0.0))


func _casual_rival_for(player_index: int) -> int:
	var casual_rules: Dictionary = arena_matchmaking_rules.get("casual", {})
	var band_size := maxi(1, int(casual_rules.get("experience_band_size", 10)))
	var maximum_power_delta := float(casual_rules.get("maximum_power_difference_fraction", 0.25))
	var player_level: int = profile_store.level_for(str(arena_roster[player_index].id))
	var player_band := floori(float(player_level - 1) / float(band_size))
	var player_power := _arena_power_index(arena_roster[player_index])
	var player_equipment_band := int(arena_roster[player_index].get("_pve_equipment_band", 0))
	var best_index := -1
	var best_band_delta := 2147483647
	var best_equipment_band_delta := 2147483647
	var best_power_outside_band := true
	var best_power_delta := INF
	for candidate_index in arena_roster.size():
		if candidate_index == player_index:
			continue
		var candidate: Dictionary = arena_roster[candidate_index]
		var candidate_level: int = profile_store.level_for(str(candidate.id))
		var candidate_band := floori(float(candidate_level - 1) / float(band_size))
		var band_delta := absi(candidate_band - player_band)
		var equipment_band_delta := absi(int(candidate.get("_pve_equipment_band", 0)) - player_equipment_band)
		var power_delta := absf(_arena_power_index(candidate) - player_power) / maxf(player_power, 0.001)
		var power_outside_band := power_delta > maximum_power_delta
		var is_better := band_delta < best_band_delta or (band_delta == best_band_delta and equipment_band_delta < best_equipment_band_delta) or (band_delta == best_band_delta and equipment_band_delta == best_equipment_band_delta and int(power_outside_band) < int(best_power_outside_band)) or (band_delta == best_band_delta and equipment_band_delta == best_equipment_band_delta and power_outside_band == best_power_outside_band and power_delta < best_power_delta) or (band_delta == best_band_delta and equipment_band_delta == best_equipment_band_delta and power_outside_band == best_power_outside_band and is_equal_approx(power_delta, best_power_delta) and str(candidate.id) < str(arena_roster[best_index].id))
		if is_better:
			best_index = candidate_index
			best_band_delta = band_delta
			best_equipment_band_delta = equipment_band_delta
			best_power_outside_band = power_outside_band
			best_power_delta = power_delta
	assert(best_index >= 0, "casual local matchmaking needs another roster creature")
	return best_index


func _start_arena_ruleset(ruleset_id: String) -> bool:
	if ruleset_id not in ["casual", "free"] or tournament_active or competitive_trial_active or ai_only_mode or boss_challenge_mode or survival_mode or free_for_all_mode or free_training_mode:
		return false
	if _base_arena_roster.size() < 2:
		return false
	arena_roster = _base_arena_roster.duplicate(true)
	casual_arena_mode = false
	free_arena_mode = false
	if arena_team_size != 1:
		_set_arena_team_size(1)
	else:
		_reset_match()
	for fighter_index in arena_roster.size():
		var fighter: Dictionary = arena_roster[fighter_index]
		arena_roster[fighter_index] = _growth_adjusted_fighter(fighter, profile_store.level_for(str(fighter.id)))
	casual_arena_mode = ruleset_id == "casual"
	free_arena_mode = ruleset_id == "free"
	active_arena_ruleset = ruleset_id
	var rival_index := _casual_rival_for(player_species_index) if casual_arena_mode else (1 if player_species_index != 1 else 0)
	player_team[0].fighter_index = player_species_index
	player_team[0].id = str(arena_roster[player_species_index].id)
	player_team[0].max_hp = float(arena_roster[player_species_index].max_hp)
	_configure_rival_roster_fighter(rival_index)
	ai_red_agent = null
	ai_blue_agent = null
	_reset_match()
	player.position = Vector2(190.0, 270.0)
	rival.position = Vector2(450.0, 270.0)
	var player_level := int(arena_roster[player_species_index]._arena_progression_level)
	var rival_level := int(arena_roster[rival_index]._arena_progression_level)
	var band_size := maxi(1, int(arena_matchmaking_rules.get("casual", {}).get("experience_band_size", 10)))
	var player_band := floori(float(player_level - 1) / float(band_size))
	var player_equipment_band := int(arena_roster[player_species_index].get("_pve_equipment_band", 0))
	var player_equipment_label := str(arena_roster[player_species_index].get("_pve_equipment_id", "NO CHARM")).replace("_", " ").to_upper()
	var rival_equipment_label := str(arena_roster[rival_index].get("_pve_equipment_id", "NO CHARM")).replace("_", " ").to_upper()
	tournament_status_label.text = "CASUAL LOCAL AI · LEVEL BAND %02d · GEAR BAND %d · %s LEVEL %d" % [player_band + 1, player_equipment_band, str(arena_roster[rival_index].id).replace("_", " ").to_upper(), rival_level] if casual_arena_mode else "FREE ARENA · UNNORMALIZED LEVEL %d VS %d · GEAR %s VS %s" % [player_level, rival_level, player_equipment_label, rival_equipment_label]
	tournament_status_label.visible = true
	if is_instance_valid(arena_ruleset_option):
		arena_ruleset_option.disabled = true
	if is_instance_valid(arena_mode_button_ref):
		arena_mode_button_ref.disabled = true
	if is_instance_valid(competitive_trial_button):
		competitive_trial_button.disabled = true
	if is_instance_valid(tournament_button):
		tournament_button.disabled = true
	if is_instance_valid(free_arena_warning):
		free_arena_warning.hide()
	_update_player_appearance()
	_update_hud()
	queue_redraw()
	return true


func _on_tournament_button_pressed() -> void:
	if active_arena_ruleset != "exhibition" or casual_arena_mode or free_arena_mode:
		return
	if tournament_active:
		if ended:
			_advance_tournament()
		return
	_start_local_tournament()


func _create_competitive_loadout_popup() -> void:
	competitive_loadout_backdrop = ColorRect.new()
	competitive_loadout_backdrop.name = "CompetitiveLoadoutBackdrop"
	competitive_loadout_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	competitive_loadout_backdrop.color = Color(0.015, 0.025, 0.045, 0.68)
	competitive_loadout_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	competitive_loadout_backdrop.visible = false
	ui.add_child(competitive_loadout_backdrop)
	competitive_loadout_popup = PopupPanel.new()
	competitive_loadout_popup.name = "CompetitiveLoadoutPopup"
	competitive_loadout_popup.size = Vector2i(400, 348)
	var popup_style := StyleBoxFlat.new()
	popup_style.bg_color = Color("101b2b")
	popup_style.border_color = Color("8091a7")
	popup_style.set_border_width_all(2)
	popup_style.set_corner_radius_all(10)
	popup_style.content_margin_left = 14.0
	popup_style.content_margin_right = 14.0
	popup_style.content_margin_top = 12.0
	popup_style.content_margin_bottom = 12.0
	competitive_loadout_popup.add_theme_stylebox_override("panel", popup_style)
	competitive_loadout_popup.popup_hide.connect(_on_competitive_loadout_popup_hide)
	ui.add_child(competitive_loadout_popup)
	var layout := VBoxContainer.new()
	layout.custom_minimum_size = Vector2(370.0, 318.0)
	layout.add_theme_constant_override("separation", 8)
	competitive_loadout_popup.add_child(layout)
	var title := Label.new()
	title.text = "LOCAL COMPETITIVE TRIAL"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 14)
	layout.add_child(title)
	var note := Label.new()
	note.text = "Choose powers and a charm. Level band is mirrored; no XP is awarded."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 9)
	layout.add_child(note)
	competitive_species_option = _make_competitive_option("CREATURE")
	for fighter in arena_roster:
		competitive_species_option.add_item(str(fighter.get("title", fighter.id)))
		competitive_species_option.set_item_metadata(competitive_species_option.item_count - 1, str(fighter.id))
		if str(fighter.id) == str(_current_fighter().id):
			competitive_species_option.select(competitive_species_option.item_count - 1)
	layout.add_child(competitive_species_option)
	competitive_class_option = _make_competitive_option("BORROWED CLASS")
	var class_ids: Array = class_catalog.keys()
	class_ids.sort()
	for class_id in class_ids:
		var class_data: Dictionary = class_catalog[str(class_id)]
		competitive_class_option.add_item(str(class_data.get("name", class_id)))
		competitive_class_option.set_item_metadata(competitive_class_option.item_count - 1, str(class_id))
		if str(class_id) == "warrior":
			competitive_class_option.select(competitive_class_option.item_count - 1)
	layout.add_child(competitive_class_option)
	competitive_element_option = _make_competitive_option("BORROWED ELEMENT")
	var element_ids: Array = element_catalog.keys()
	element_ids.sort()
	for element_id in element_ids:
		var element_data: Dictionary = element_catalog[str(element_id)]
		competitive_element_option.add_item(str(element_data.get("name", element_id)))
		competitive_element_option.set_item_metadata(competitive_element_option.item_count - 1, str(element_id))
		if str(element_id) == "fire":
			competitive_element_option.select(competitive_element_option.item_count - 1)
	layout.add_child(competitive_element_option)
	competitive_class_fusion_option = _make_competitive_option("CLASS FUSION")
	competitive_class_fusion_option.add_item("Base class only")
	competitive_class_fusion_option.set_item_metadata(0, "")
	var class_fusion_ids: Array = class_fusion_catalog.keys()
	class_fusion_ids.sort()
	for fusion_id in class_fusion_ids:
		var fusion: Dictionary = class_fusion_catalog[str(fusion_id)]
		competitive_class_fusion_option.add_item(str(fusion.get("name", fusion_id)))
		competitive_class_fusion_option.set_item_metadata(competitive_class_fusion_option.item_count - 1, str(fusion_id))
	layout.add_child(competitive_class_fusion_option)
	competitive_element_fusion_option = _make_competitive_option("ELEMENT FUSION")
	competitive_element_fusion_option.add_item("Base element only")
	competitive_element_fusion_option.set_item_metadata(0, "")
	var element_fusion_ids: Array = element_fusion_catalog.keys()
	element_fusion_ids.sort()
	for fusion_id in element_fusion_ids:
		var fusion: Dictionary = element_fusion_catalog[str(fusion_id)]
		competitive_element_fusion_option.add_item(str(fusion.get("name", fusion_id)))
		competitive_element_fusion_option.set_item_metadata(competitive_element_fusion_option.item_count - 1, str(fusion_id))
	layout.add_child(competitive_element_fusion_option)
	competitive_equipment_option = _make_competitive_option("BORROWED EQUIPMENT")
	competitive_equipment_option.add_item("No equipment")
	competitive_equipment_option.set_item_metadata(0, "")
	var equipment_ids: Array = competitive_equipment_catalog.keys()
	equipment_ids.sort()
	for equipment_id in equipment_ids:
		var equipment: Dictionary = competitive_equipment_catalog[str(equipment_id)]
		competitive_equipment_option.add_item(str(equipment.get("name", equipment_id)))
		competitive_equipment_option.set_item_metadata(competitive_equipment_option.item_count - 1, str(equipment_id))
	layout.add_child(competitive_equipment_option)
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 12)
	competitive_start_button = Button.new()
	competitive_start_button.name = "StartCompetitiveTrial"
	competitive_start_button.text = "START NORMALIZED MATCH"
	competitive_start_button.add_theme_font_size_override("font_size", 12)
	competitive_start_button.pressed.connect(_start_competitive_trial)
	actions.add_child(competitive_start_button)
	var cancel_button := Button.new()
	cancel_button.text = "CANCEL"
	cancel_button.add_theme_font_size_override("font_size", 12)
	cancel_button.pressed.connect(_close_competitive_loadout_popup)
	actions.add_child(cancel_button)
	layout.add_child(actions)


func _make_competitive_option(label_text: String) -> OptionButton:
	var option := OptionButton.new()
	option.custom_minimum_size = Vector2(340.0, 24.0)
	option.add_theme_font_size_override("font_size", 12)
	option.tooltip_text = label_text
	return option


func _on_competitive_trial_button_pressed() -> void:
	if competitive_trial_active:
		_end_competitive_trial()
		return
	if tournament_active or ai_only_mode or boss_challenge_mode or survival_mode or free_for_all_mode or casual_arena_mode or free_arena_mode:
		return
	competitive_loadout_backdrop.visible = true
	competitive_loadout_popup.popup_centered(Vector2i(400, 348))


func _close_competitive_loadout_popup() -> void:
	if competitive_loadout_popup != null:
		competitive_loadout_popup.hide()
	if competitive_loadout_backdrop != null:
		competitive_loadout_backdrop.visible = false


func _on_competitive_loadout_popup_hide() -> void:
	if competitive_loadout_backdrop != null:
		competitive_loadout_backdrop.visible = false


func _start_competitive_trial() -> void:
	if tournament_active or competitive_trial_active or competitive_species_option.item_count == 0 or competitive_class_option.item_count == 0 or competitive_element_option.item_count == 0:
		return
	var selected_species_id := str(competitive_species_option.get_item_metadata(competitive_species_option.selected))
	var class_id := str(competitive_class_option.get_item_metadata(competitive_class_option.selected))
	var element_id := str(competitive_element_option.get_item_metadata(competitive_element_option.selected))
	var class_fusion_id := str(competitive_class_fusion_option.get_item_metadata(competitive_class_fusion_option.selected))
	var element_fusion_id := str(competitive_element_fusion_option.get_item_metadata(competitive_element_fusion_option.selected))
	var equipment_id := str(competitive_equipment_option.get_item_metadata(competitive_equipment_option.selected))
	var borrowed_loadout: Dictionary = competitive_trial_rules.get("borrowed_loadout", {})
	if selected_species_id not in borrowed_loadout.get("creature_ids", []) or class_id not in borrowed_loadout.get("class_ids", []) or element_id not in borrowed_loadout.get("element_ids", []):
		return
	var class_fusion: Dictionary = class_fusion_catalog.get(class_fusion_id, {}) if not class_fusion_id.is_empty() else {}
	var element_fusion: Dictionary = element_fusion_catalog.get(element_fusion_id, {}) if not element_fusion_id.is_empty() else {}
	if not class_fusion_id.is_empty() and (not borrowed_loadout.get("class_fusions_allowed", false) or class_fusion.is_empty()):
		return
	if not element_fusion_id.is_empty() and (not borrowed_loadout.get("element_fusions_allowed", false) or element_fusion.is_empty()):
		return
	if not equipment_id.is_empty() and (equipment_id not in borrowed_loadout.get("equipment_ids", []) or not competitive_equipment_catalog.has(equipment_id)):
		return
	if not class_fusion.is_empty():
		class_id = str(class_fusion.components[0])
	if not element_fusion.is_empty():
		element_id = str(element_fusion.components[0])
	competitive_trial_original_species_index = player_species_index
	competitive_trial_original_team_size = arena_team_size
	competitive_trial_original_rival_index = int(rival_team[0].fighter_index)
	competitive_trial_original_class_fused = class_fused
	competitive_trial_original_element_fused = element_fused
	competitive_trial_original_rival_class_fused = rival_class_fused
	competitive_trial_original_rival_element_fused = rival_element_fused
	competitive_trial_original_evolved = player_is_evolved
	competitive_trial_active = true
	_set_arena_team_size(1)
	var player_index := _fighter_index_for_id(selected_species_id)
	var opponent_index := (player_index + 1) % arena_roster.size()
	var progression_level: int = profile_store.level_for(selected_species_id)
	unified_capacity_normalization_enabled = true
	_prepare_unified_capacity_roster(player_index, opponent_index, class_id, class_id, element_id, element_id, class_fusion, class_fusion, element_fusion, element_fusion, equipment_id, progression_level, progression_level)
	player_species_index = player_index
	player_team[0].fighter_index = player_index
	player_team[0].id = str(arena_roster[player_index].id)
	player_team[0].max_hp = float(arena_roster[player_index].max_hp)
	_configure_rival_roster_fighter(opponent_index)
	player_is_evolved = false
	ai_only_mode = false
	ai_blue_agent = null
	ai_red_agent = CombatAgentScript.new("aggressive", _combat_agent_seed(str(arena_roster[opponent_index].id), "competitive_trial", 20261204))
	_update_player_appearance()
	_refresh_combatant_registry()
	_reset_match()
	class_fused = not class_fusion.is_empty()
	element_fused = not element_fusion.is_empty()
	rival_class_fused = class_fused
	rival_element_fused = element_fused
	_update_player_appearance()
	player.position = Vector2(190.0, 270.0)
	rival.position = Vector2(450.0, 270.0)
	_close_competitive_loadout_popup()
	competitive_trial_button.text = "EXIT TRIAL"
	competitive_trial_button.disabled = false
	tournament_button.disabled = true
	if is_instance_valid(arena_ruleset_option):
		arena_ruleset_option.disabled = true
	var mode_button := ui.get_node_or_null("ArenaModeButton") as Button
	if mode_button != null:
		mode_button.disabled = true
	competitive_trial_button.text = "EXIT TRIAL"
	var selected_equipment_name := "NO EQUIPMENT" if equipment_id.is_empty() else str(competitive_equipment_catalog[equipment_id].name).to_upper()
	var progression_stratum := str(_progression_capacity_stratum(progression_level).id).to_upper()
	tournament_status_label.text = "NORMALIZED · %s / %s · %s · %s · NO XP" % [_active_class_name().to_upper(), _active_element_name().to_upper(), selected_equipment_name, progression_stratum]
	tournament_status_label.visible = true
	_update_hud()
	queue_redraw()


func _end_competitive_trial() -> void:
	competitive_trial_active = false
	unified_capacity_normalization_enabled = false
	arena_roster = _base_arena_roster.duplicate(true)
	player_species_index = competitive_trial_original_species_index
	_set_arena_team_size(competitive_trial_original_team_size)
	player_team[0].fighter_index = player_species_index
	player_team[0].id = str(arena_roster[player_species_index].id)
	player_team[0].max_hp = float(arena_roster[player_species_index].max_hp)
	_configure_rival_roster_fighter(competitive_trial_original_rival_index)
	ai_red_agent = null
	competitive_trial_button.text = "COMPETE"
	competitive_trial_button.disabled = false
	tournament_button.disabled = false
	if is_instance_valid(arena_ruleset_option):
		arena_ruleset_option.disabled = false
	var mode_button := ui.get_node_or_null("ArenaModeButton") as Button
	if mode_button != null:
		mode_button.disabled = false
	tournament_status_label.text = ""
	tournament_status_label.visible = false
	_refresh_combatant_registry()
	_reset_match()
	# _reset_match clears transient combat modifiers, so restore the prior
	# roster selections only after the normal arena state has been rebuilt.
	class_fused = competitive_trial_original_class_fused
	element_fused = competitive_trial_original_element_fused
	rival_class_fused = competitive_trial_original_rival_class_fused
	rival_element_fused = competitive_trial_original_rival_element_fused
	player_is_evolved = competitive_trial_original_evolved
	_update_player_appearance()
	_update_hud()
	queue_redraw()


func _start_local_tournament() -> void:
	if active_arena_ruleset != "exhibition" or casual_arena_mode or free_arena_mode:
		return
	var human_creature_id := str(_current_fighter().id)
	var entrants: Array[Dictionary] = [{"participant_id":tournament_player_id, "creature_id":human_creature_id, "kind":"human"}]
	for fighter_index in arena_roster.size():
		if fighter_index == player_species_index:
			continue
		entrants.append({"participant_id":"cpu_%s" % str(arena_roster[fighter_index].id), "creature_id":str(arena_roster[fighter_index].id), "kind":"ai"})
	if entrants.size() != 4:
		return
	tournament_original_player_species_index = player_species_index
	var seed_base := int(Time.get_unix_time_from_system()) * 1000
	var created: Dictionary = {}
	var selected_record_path := ""
	for seed_offset in range(4096):
		tournament_seed = seed_base + seed_offset
		created = tournament_bracket.create_tournament(entrants, tournament_seed)
		if not bool(created.get("ok", false)):
			break
		var first_semifinal: Dictionary = created.record.matches[0]
		var candidate_path := "user://tournaments/local-exhibition-%d.json" % tournament_seed
		if tournament_player_id in [str(first_semifinal.participant_a), str(first_semifinal.participant_b)] and not FileAccess.file_exists(candidate_path):
			selected_record_path = candidate_path
			break
	if not bool(created.get("ok", false)) or selected_record_path.is_empty():
		return
	tournament_record = created.record
	tournament_current_match_id = ""
	var tournament_dir := ProjectSettings.globalize_path("user://tournaments")
	DirAccess.make_dir_recursive_absolute(tournament_dir)
	tournament_record_path = selected_record_path
	if not tournament_bracket.save_record(tournament_record, tournament_record_path):
		tournament_status_label.text = "TOURNAMENT COULD NOT CREATE A VERIFIABLE LOCAL RECORD"
		tournament_status_label.visible = true
		return
	tournament_active = true
	_launch_tournament_match("R1-M1")


func _advance_tournament() -> void:
	if not tournament_active or not ended:
		return
	if str(tournament_record.get("status", "")) == "complete":
		var champion_id := str(tournament_record.champion_id)
		var champion: Dictionary = _tournament_participant(champion_id)
		tournament_active = false
		arena_music_player = get_node("/root/AudioSettings").play_music_track(ARENA_MUSIC_AUDIO.resource_path, -12.0)
		_set_arena_team_size(1)
		player_species_index = tournament_original_player_species_index
		player_team[0].fighter_index = player_species_index
		player_team[0].id = str(arena_roster[player_species_index].id)
		player_team[0].max_hp = float(arena_roster[player_species_index].max_hp)
		_update_player_appearance()
		_update_hud()
		message_label.text = "TOURNAMENT CHAMPION · %s" % str(champion.get("creature_id", champion_id)).replace("_", " ").to_upper()
		message_label.visible = true
		tournament_status_label.text = "LOCAL EXHIBITION · COMPLETE · RULES %s" % str(tournament_record.rules_version)
		tournament_status_label.visible = true
		tournament_button.text = "NEW CUP"
		tournament_button.disabled = false
		var mode_button := ui.get_node_or_null("ArenaModeButton") as Button
		if mode_button != null:
			mode_button.disabled = false
		return
	for tournament_match in tournament_record.matches:
		if str(tournament_match.status) == "pending":
			_launch_tournament_match(str(tournament_match.match_id))
			return


func _launch_tournament_match(match_id: String) -> void:
	var tournament_match: Dictionary = _tournament_match(match_id)
	if tournament_match.is_empty():
		return
	arena_music_player = get_node("/root/AudioSettings").play_music_track("res://assets/audio/music_tournament_clash.wav", -10.0)
	var participant_a := str(tournament_match.participant_a)
	var participant_b := str(tournament_match.participant_b)
	var human_in_match := participant_a == tournament_player_id or participant_b == tournament_player_id
	var blue_id := tournament_player_id if human_in_match else participant_a
	var red_id := participant_b if human_in_match and participant_a == tournament_player_id else (participant_a if human_in_match else participant_b)
	if human_in_match:
		_set_arena_team_size(1)
		player_species_index = _fighter_index_for_id(str(_tournament_participant(blue_id).creature_id))
		player_team[0].fighter_index = player_species_index
		player_team[0].id = str(arena_roster[player_species_index].id)
		player_team[0].max_hp = float(arena_roster[player_species_index].max_hp)
		_update_player_appearance()
		_configure_rival_roster_fighter(_fighter_index_for_id(str(_tournament_participant(red_id).creature_id)))
		_reset_match()
		_update_hud()
	else:
		_set_ai_only_mode(
			_fighter_index_for_id(str(_tournament_participant(blue_id).creature_id)),
			_fighter_index_for_id(str(_tournament_participant(red_id).creature_id))
		)
	tournament_current_match_id = match_id
	tournament_active = true
	var round_title := "SEMIFINAL" if match_id.begins_with("R1") else "FINAL"
	tournament_status_label.text = "LOCAL EXHIBITION v%s · %s · %s VS %s" % [str(tournament_record.rules_version), round_title, str(_tournament_participant(blue_id).creature_id).replace("_", " ").to_upper(), str(_tournament_participant(red_id).creature_id).replace("_", " ").to_upper()]
	tournament_status_label.visible = true
	tournament_button.text = "TOURNAMENT LIVE"
	tournament_button.disabled = true
	var mode_button := ui.get_node_or_null("ArenaModeButton") as Button
	if mode_button != null:
		mode_button.disabled = true
	var controls_button := ui.get_node_or_null("ControlsButton") as Button
	if controls_button != null:
		controls_button.disabled = tournament_active


func _record_tournament_result(blue_won: bool) -> void:
	var tournament_match: Dictionary = _tournament_match(tournament_current_match_id)
	if tournament_match.is_empty():
		return
	var blue_id := str(tournament_match.participant_a) if ai_only_mode else tournament_player_id
	var red_id := str(tournament_match.participant_b) if ai_only_mode else (str(tournament_match.participant_b) if str(tournament_match.participant_a) == tournament_player_id else str(tournament_match.participant_a))
	var winner_id := blue_id if blue_won else red_id
	var score_a := 1 if winner_id == str(tournament_match.participant_a) else 0
	var score_b := 1 if winner_id == str(tournament_match.participant_b) else 0
	var resolution: Dictionary = tournament_bracket.record_match(tournament_record, tournament_current_match_id, winner_id, score_a, score_b)
	if not bool(resolution.get("ok", false)):
		push_error("Tournament result rejected: %s" % str(resolution.get("error", "unknown error")))
		return
	tournament_record = resolution.record
	if not tournament_bracket.save_record(tournament_record, tournament_record_path):
		push_error("Could not persist the verified local tournament result")
	var match_title := "SEMIFINAL" if tournament_current_match_id.begins_with("R1") else "FINAL"
	var outcome := "WIN" if blue_won else "LOSS"
	tournament_status_label.text = "LOCAL EXHIBITION · %s RECORDED · %s · PRESS ENTER OR NEXT MATCH" % [match_title, outcome]
	tournament_status_label.visible = true
	tournament_button.text = "FINISH CUP" if str(tournament_record.status) == "complete" else "NEXT MATCH"
	tournament_button.disabled = false
	var mode_button := ui.get_node_or_null("ArenaModeButton") as Button
	if mode_button != null:
		mode_button.disabled = false
	var controls_button := ui.get_node_or_null("ControlsButton") as Button
	if controls_button != null:
		controls_button.disabled = false


func _tournament_match(match_id: String) -> Dictionary:
	for tournament_match in tournament_record.get("matches", []):
		if str(tournament_match.get("match_id", "")) == match_id:
			return tournament_match
	return {}


func _tournament_participant(participant_id: String) -> Dictionary:
	for participant in tournament_record.get("participants", []):
		if str(participant.get("participant_id", "")) == participant_id:
			return participant
	return {}


func _fighter_index_for_id(creature_id: String) -> int:
	for fighter_index in arena_roster.size():
		if str(arena_roster[fighter_index].id) == creature_id:
			return fighter_index
	return 0


func _configure_rival_roster_fighter(fighter_index: int) -> void:
	var safe_index := clampi(fighter_index, 0, arena_roster.size() - 1)
	var fighter: Dictionary = arena_roster[safe_index]
	rival_team[0].fighter_index = safe_index
	rival_team[0].id = str(fighter.id)
	rival_team[0].max_hp = float(fighter.max_hp)
	rival.name = str(fighter.id)
	rival_sprite.texture = load(str(fighter.get("idle_animation", fighter.texture)))
	rival_sprite.hframes = 4 if fighter.has("idle_animation") else 1
	var sprite_scale := float(fighter.get("idle_scale", 0.24)) if rival_sprite.hframes == 4 else 0.24
	rival_sprite.scale = Vector2(sprite_scale, sprite_scale)
	rival_sprite.position = Vector2(0.0, -52.0)
	rival_facing = -1.0


func _refresh_combatant_registry() -> void:
	all_combatants.clear()
	all_combatants.append_array(player_team)
	all_combatants.append_array(rival_team)


func _make_primary_combatant(node: Node2D, sprite: Sprite2D, team_id: String, fighter_index: int) -> Dictionary:
	var facing := 1.0 if team_id == "blue" else -1.0
	var fighter: Dictionary = arena_roster[fighter_index]
	var maximum_hp := float(fighter.get("max_hp", 100.0))
	var maximum_energy := float(fighter.get("max_energy", _energy_rules().get("maximum_energy", 100.0)))
	return {"id":str(fighter.id), "team":team_id, "fighter_index":fighter_index, "engaged":false, "guard_input_held":false, "input_direction":Vector2.ZERO, "node":node, "sprite":sprite, "primary":true, "hp":maximum_hp, "max_hp":maximum_hp, "energy":maximum_energy, "spawn_position":node.position, "initial_facing":facing, "attack_cooldown":0.0, "attack_windup":0.0, "attack_elapsed":0.0, "attack_duration":0.0, "attack_startup":0.0, "attack_active":0.0, "attack_pending":false, "attack_resolved":false, "attack_connected":false, "attack_heavy":false, "attack_vertical_direction":0, "attack_damage_scale":1.0, "attack_combo_step":0, "attack_flash":0.0, "special_cooldown":0.0, "special_elapsed":0.0, "special_duration":0.0, "special_startup":0.0, "special_active":0.0, "special_pending":false, "special_flash":0.0, "dash_cooldown":0.0, "dash_invulnerability":0.0, "dash_animation_remaining":0.0, "dash_elapsed":0.0, "dash_direction":Vector2.ZERO, "dash_move_pending":false, "projectile_cooldown":0.0, "is_running":false, "air_height":0.0, "jump_velocity":0.0, "jump_gravity":920.0, "landing_timer":0.0, "counter_window":0.0, "counter_flash":0.0, "hit_flash":0.0, "hit_elapsed":0.0, "animation_state":FighterAnim.IDLE, "animation_time":0.0, "burn_tick":0.0, "class_stacks":0, "evolved":false, "class_fused":false, "element_fused":false, "hitstun":0.0, "knockdown":0.0, "recovery_invulnerability":0.0, "stagger_meter":0.0, "guarding":false, "status_timers":{}, "facing":facing}


func _create_support_combatant(fighter_index: int, team_id: String, spawn: Vector2, faces_left: bool) -> Dictionary:
	var fighter: Dictionary = arena_roster[fighter_index]
	var node := Node2D.new()
	node.name = "Fighter_%s_%02d" % [str(fighter.id), get_child_count()]
	node.position = spawn
	add_child(node)
	var sprite := Sprite2D.new()
	sprite.texture = load(str(fighter.get("idle_animation", fighter.texture)))
	sprite.hframes = 4 if fighter.has("idle_animation") else 1
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var sprite_scale := float(fighter.get("idle_scale", 0.24)) if sprite.hframes == 4 else 0.24
	sprite.scale = Vector2(sprite_scale, sprite_scale)
	sprite.position = Vector2(0.0, -52.0)
	sprite.flip_h = faces_left
	node.add_child(sprite)
	var initial_facing := -1.0 if faces_left else 1.0
	var support_agent = CombatAgentScript.new("support", _combat_agent_seed(str(fighter.id), "support_%s" % team_id, fighter_index + 1))
	var maximum_hp := float(fighter.get("max_hp", 100.0))
	return {"id":str(fighter.id), "team":team_id, "fighter_index":fighter_index, "node":node, "sprite":sprite, "primary":false, "hp":maximum_hp, "max_hp":maximum_hp, "spawn_position":spawn, "initial_facing":initial_facing, "attack_cooldown":0.6, "attack_windup":0.0, "attack_damage":7.0, "hitstun":0.0, "facing":initial_facing, "animation_time":0.0, "knockdown":0.0, "recovery_invulnerability":0.0, "status_timers":{}, "burn_tick":0.0, "support_agent":support_agent, "support_cooldown":0.0}


func _combatant_hp(combatant: Dictionary) -> float:
	return float(combatant.hp)


func _primary_combatant_field(team: Array[Dictionary], field: String, fallback: Variant) -> Variant:
	if team.is_empty():
		return fallback
	return team[0].get(field, fallback)


func _set_primary_combatant_field(team: Array[Dictionary], field: String, value: Variant) -> void:
	if team.is_empty():
		return
	var primary: Dictionary = team[0]
	primary[field] = value
	team[0] = primary


func _combatant_position(combatant: Dictionary) -> Vector2:
	return (combatant.node as Node2D).position


func _active_combatants(team: Array[Dictionary]) -> Array[Dictionary]:
	var active: Array[Dictionary] = []
	for combatant in team:
		if _combatant_hp(combatant) > 0.0:
			active.append(combatant)
	return active


func _nearest_combatant(team: Array[Dictionary], origin: Vector2) -> Dictionary:
	var nearest: Dictionary = {}
	var best_distance := INF
	for combatant in team:
		if _combatant_hp(combatant) <= 0.0:
			continue
		var distance := origin.distance_squared_to(_combatant_position(combatant))
		if distance < best_distance:
			best_distance = distance
			nearest = combatant
	return nearest


func _combatant_for_node(actor: Node2D) -> Dictionary:
	for combatant in all_combatants:
		if combatant.node == actor:
			return combatant
	return {}


func _active_enemy_combatants(attacker: Dictionary) -> Array[Dictionary]:
	var enemies: Array[Dictionary] = []
	for combatant in all_combatants:
		if _combatant_hp(combatant) <= 0.0 or str(combatant.team) == str(attacker.team):
			continue
		enemies.append(combatant)
	return enemies


func _nearest_enemy_combatant(attacker: Dictionary, origin: Vector2) -> Dictionary:
	var nearest: Dictionary = {}
	var best_distance := INF
	for combatant in _active_enemy_combatants(attacker):
		var distance := origin.distance_squared_to(_combatant_position(combatant))
		if distance < best_distance:
			best_distance = distance
			nearest = combatant
	return nearest


func _team_total_health(team: Array[Dictionary]) -> float:
	var total := 0.0
	for combatant in team:
		total += _combatant_hp(combatant)
	return total


func _team_max_health(team: Array[Dictionary]) -> float:
	var total := 0.0
	for combatant in team:
		total += float(combatant.max_hp)
	return total


func _evaluate_match_end() -> void:
	if ended:
		return
	if free_training_mode:
		return
	if survival_mode:
		if player_hp <= 0.0:
			_finish_match(false)
		elif _active_combatants(rival_team).is_empty():
			survival_wave_pending = true
		return
	if free_for_all_mode:
		var survivors := _active_combatants(all_combatants)
		if survivors.size() <= 1:
			_finish_match(survivors.size() == 1 and survivors[0].node == player)
		return
	if _team_total_health(player_team) <= 0.0:
		_finish_match(false)
	elif _team_total_health(rival_team) <= 0.0:
		_finish_match(true)


func _team_title(team: Array[Dictionary]) -> String:
	var names: Array[String] = []
	for combatant in team:
		var hp := _combatant_hp(combatant)
		var fighter: Dictionary = arena_roster[int(combatant.fighter_index)]
		names.append(str(fighter.title).split(" · ")[0] + (" ×" if hp <= 0.0 else ""))
	return " + ".join(names)


func _update_team_combatants(delta: float) -> void:
	for combatant in all_combatants:
		if bool(combatant.primary):
			continue
		var sprite: Sprite2D = combatant.sprite
		var node: Node2D = combatant.node
		if _combatant_hp(combatant) <= 0.0:
			sprite.modulate = Color("#76787c")
			continue
		combatant.attack_cooldown = maxf(0.0, float(combatant.attack_cooldown) - delta)
		combatant.hitstun = maxf(0.0, float(combatant.hitstun) - delta)
		combatant.knockdown = maxf(0.0, float(combatant.knockdown) - delta)
		combatant.recovery_invulnerability = maxf(0.0, float(combatant.recovery_invulnerability) - delta)
		combatant.support_cooldown = maxf(0.0, float(combatant.get("support_cooldown", 0.0)) - delta)
		var status_timers: Dictionary = combatant.status_timers
		for status in status_timers.keys():
			status_timers[status] = maxf(0.0, float(status_timers[status]) - delta)
			if status_timers[status] <= 0.0:
				status_timers.erase(status)
		if status_timers.has("burn"):
			combatant.burn_tick = float(combatant.burn_tick) + delta
			if float(combatant.burn_tick) >= 1.0:
				combatant.burn_tick = 0.0
				combatant.hp = maxf(0.0, float(combatant.hp) - 2.0)
				if float(combatant.hp) <= 0.0:
					sprite.modulate = Color("#76787c")
					_evaluate_match_end()
					continue
		else:
			combatant.burn_tick = 0.0
		if float(combatant.knockdown) > 0.0 or float(combatant.hitstun) > 0.0 or status_timers.has("root") or status_timers.has("stagger") or status_timers.has("interrupt"):
			continue
		var ally := _team_support_target(combatant)
		if not ally.is_empty():
			var ally_position := _combatant_position(ally)
			var ally_offset := ally_position - node.position
			var ally_distance := ally_offset.length()
			var ally_statuses := _status_timers_for_combatant(ally)
			var support_agent = combatant.get("support_agent")
			var support_ready := float(combatant.support_cooldown) <= 0.0
			var support_decision: Dictionary = support_agent.decide({
				"distance": ally_distance,
				"direction": ally_offset,
				"in_range": ally_distance <= 135.0,
				"in_special_range": ally_distance <= 135.0,
				"attack_ready": float(combatant.attack_cooldown) <= 0.0,
				"special_ready": false,
				"ally_needs_support": true,
				"support_ready": support_ready,
				"tick": simulation_tick
			})
			_record_ai_decision(str(combatant.team), "ally_support", combatant, ally, ally_distance, support_agent, support_decision)
			if ally_distance > 135.0:
				var support_speed := float(fighter_speed_for_combatant(combatant)) * 0.62
				node.position += ally_offset.normalized() * support_speed * delta
				combatant.facing = signf(ally_offset.x) if absf(ally_offset.x) > 1.0 else float(combatant.facing)
				sprite.flip_h = float(combatant.facing) < 0.0
				sprite.modulate = Color.WHITE
				var support_clamped := Vector2(clampf(node.position.x, ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0), clampf(node.position.y, ARENA_RECT.position.y + 32.0, ARENA_RECT.end.y - 5.0))
				node.position = support_clamped
				continue
			if bool(support_decision.get("support", false)):
				_apply_team_support(combatant, ally)
				continue
		var target := _nearest_enemy_combatant(combatant, node.position)
		if target.is_empty():
			continue
		var target_position := _combatant_position(target)
		var offset := target_position - node.position
		var fighter: Dictionary = arena_roster[int(combatant.fighter_index)]
		var attack_profile: Dictionary = fighter.attack_profile
		if float(combatant.attack_windup) > 0.0:
			combatant.attack_windup = maxf(0.0, float(combatant.attack_windup) - delta)
			if float(combatant.attack_windup) == 0.0:
				var strike_box := _make_melee_hitbox(node.position, float(combatant.facing), float(fighter.reach), 54.0)
				if _combatant_hp(target) > 0.0 and strike_box.intersects(_make_hurtbox(target_position)):
					_damage_combatant(target, float(combatant.get("attack_damage", 7.0)), 0.75, 0.18, "light", node.position)
			combatant.animation_time = float(combatant.animation_time) + delta * 1.6
			sprite.position = Vector2(6.0 * float(combatant.facing), -52.0)
			sprite.rotation = 0.06 * float(combatant.facing)
		elif offset.length() > float(fighter.reach) * 0.58:
			var direction := offset.normalized()
			var speed := float(fighter.speed) * 0.62 * (0.55 if status_timers.has("slow") else 1.0)
			node.position += direction * speed * delta
			combatant.facing = signf(offset.x) if absf(offset.x) > 1.0 else float(combatant.facing)
			sprite.flip_h = float(combatant.facing) < 0.0
			combatant.animation_time = float(combatant.animation_time) + delta * 1.7
			var bob := sin(float(combatant.animation_time) * float(fighter.movement_profile.step_rate))
			sprite.position = Vector2(0.0, -52.0 + bob * float(fighter.movement_profile.body_bob))
			sprite.rotation = bob * float(fighter.movement_profile.lean)
		else:
			combatant.facing = signf(offset.x) if absf(offset.x) > 1.0 else float(combatant.facing)
			sprite.flip_h = float(combatant.facing) < 0.0
			if float(combatant.attack_cooldown) <= 0.0:
				combatant.attack_windup = float(attack_profile.windup)
				combatant.attack_cooldown = 1.35
				sprite.modulate = Color("#fff0d0")
			else:
				sprite.modulate = Color.WHITE
		var clamped := Vector2(
			clampf(node.position.x, ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0),
			clampf(node.position.y, ARENA_RECT.position.y + 32.0, ARENA_RECT.end.y - 5.0)
		)
		node.position = clamped


func fighter_speed_for_combatant(combatant: Dictionary) -> float:
	return float(arena_roster[int(combatant.fighter_index)].speed)


func _team_support_target(combatant: Dictionary) -> Dictionary:
	var team: Array[Dictionary] = player_team if str(combatant.team) == "blue" else rival_team
	var best: Dictionary = {}
	var best_ratio := 1.0
	for ally in team:
		if ally == combatant or str(ally.team) != str(combatant.team) or _combatant_hp(ally) <= 0.0:
			continue
		var ratio := _combatant_hp(ally) / maxf(1.0, float(ally.max_hp))
		var statuses := _status_timers_for_combatant(ally)
		var needs_support := ratio <= 0.78 or statuses.has("burn") or statuses.has("slow") or statuses.has("root") or statuses.has("stagger") or statuses.has("interrupt")
		if needs_support and (best.is_empty() or ratio < best_ratio):
			best = ally
			best_ratio = ratio
	return best


func _apply_team_support(provider: Dictionary, ally: Dictionary) -> void:
	var previous_hp := _combatant_hp(ally)
	var provider_fighter: Dictionary = arena_roster[int(provider.fighter_index)]
	var provider_stats: Dictionary = _class_stats_for_fighter(provider_fighter)
	var healed_hp := minf(float(ally.max_hp) - previous_hp, _class_healing_amount(10.0, provider_stats))
	if bool(ally.primary):
		if ally.node == player:
			player_hp = minf(float(ally.max_hp), player_hp + maxf(0.0, healed_hp))
		else:
			rival_hp = minf(float(ally.max_hp), rival_hp + maxf(0.0, healed_hp))
	else:
		ally.hp = minf(float(ally.max_hp), float(ally.hp) + maxf(0.0, healed_hp))
	var statuses := _status_timers_for_combatant(ally)
	statuses.erase("burn")
	statuses.erase("slow")
	statuses["armor"] = 3.0
	provider.support_cooldown = 5.0
	var is_blue := str(provider.team) == "blue"
	_telemetry_add("blue_support_actions" if is_blue else "red_support_actions", 1.0)
	_telemetry_add("blue_healing" if is_blue else "red_healing", _combatant_hp(ally) - previous_hp)
	_spawn_burst(_combatant_position(ally) + Vector2(0.0, -34.0), Color("#9ce8c8") if is_blue else Color("#f0b7e3"), 9)


func _damage_combatant(combatant: Dictionary, amount: float, knockback: float, hitstun: float, impact_kind: String, source_position: Vector2 = Vector2.INF) -> void:
	if _combatant_hp(combatant) <= 0.0:
		return
	if bool(combatant.primary):
		if combatant.node == player:
			_damage_player(amount, source_position, knockback, hitstun)
		else:
			_damage_rival(amount, knockback, hitstun, impact_kind)
		return
	if float(combatant.knockdown) > 0.0 or float(combatant.recovery_invulnerability) > 0.0:
		return
	var defender: Dictionary = arena_roster[int(combatant.fighter_index)]
	amount *= _class_defense_multiplier(_class_stats_for_fighter(defender))
	combatant.hp = maxf(0.0, float(combatant.hp) - amount)
	combatant.hitstun = hitstun
	_apply_hitstop(impact_kind)
	var node: Node2D = combatant.node
	var sprite: Sprite2D = combatant.sprite
	sprite.modulate = Color("#f2a5a0")
	var push_direction := signf(node.position.x - source_position.x) if source_position != Vector2.INF else -float(combatant.facing)
	node.position.x = clampf(node.position.x + push_direction * knockback * 12.0, ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0)
	if float(combatant.hp) <= 0.0:
		sprite.modulate = Color("#76787c")
		_evaluate_match_end()


func _create_audio() -> void:
	get_node("/root/AudioSettings").stop_ambience_track()
	arena_music_player = get_node("/root/AudioSettings").play_music_track(ARENA_MUSIC_AUDIO.resource_path, -12.0)
	ambience_player = AudioStreamPlayer.new()
	ambience_player.bus = "Ambience"
	ambience_player.name = "ArenaAmbience"
	var looping_ambience: AudioStreamWAV = AMBIENCE_AUDIO.duplicate()
	looping_ambience.loop_mode = AudioStreamWAV.LOOP_FORWARD
	looping_ambience.loop_begin = 0
	looping_ambience.loop_end = int(looping_ambience.get_length() * looping_ambience.mix_rate)
	ambience_player.stream = looping_ambience
	ambience_player.volume_db = -16.0
	add_child(ambience_player)
	ambience_player.play()
	impact_player = AudioStreamPlayer.new()
	impact_player.bus = "SFX"
	impact_player.name = "CombatImpact"
	impact_player.stream = IMPACT_AUDIO
	impact_player.volume_db = -7.0
	add_child(impact_player)
	boss_audio_player = AudioStreamPlayer.new()
	boss_audio_player.bus = "SFX"
	boss_audio_player.name = "RootbackAudio"
	boss_audio_player.volume_db = -5.0
	add_child(boss_audio_player)


func _create_hud() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	var top := PanelContainer.new()
	top.position = Vector2(17.0, 13.0)
	top.size = Vector2(606.0, 65.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("101b2be8")
	style.border_color = Color("64768e")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	top.add_theme_stylebox_override("panel", style)
	ui.add_child(top)
	var controls_button := Button.new()
	controls_button.name = "ControlsButton"
	controls_button.text = "CONTROLS"
	controls_button.position = Vector2(536.0, 82.0)
	controls_button.size = Vector2(88.0, 22.0)
	controls_button.add_theme_font_size_override("font_size", 9)
	controls_button.pressed.connect(_toggle_controls_panel)
	ui.add_child(controls_button)
	var audio_button := Button.new()
	audio_button.name = "AudioSettingsButton"
	audio_button.text = "SOUND F2"
	audio_button.position = Vector2(536.0, 108.0)
	audio_button.size = Vector2(86.0, 22.0)
	audio_button.add_theme_font_size_override("font_size", 9)
	audio_button.pressed.connect(func(): get_node("/root/AudioSettings").toggle_panel())
	ui.add_child(audio_button)
	arena_ruleset_option = OptionButton.new()
	arena_ruleset_option.name = "ArenaRulesetOption"
	arena_ruleset_option.position = Vector2(17.0, 82.0)
	arena_ruleset_option.size = Vector2(184.0, 22.0)
	arena_ruleset_option.add_theme_font_size_override("font_size", 9)
	for entry in [{"id":"exhibition","label":"ARENA: EXHIBITION"},{"id":"casual","label":"ARENA: CASUAL"},{"id":"free","label":"ARENA: FREE"}]:
		arena_ruleset_option.add_item(str(entry.label))
		arena_ruleset_option.set_item_metadata(arena_ruleset_option.item_count - 1, str(entry.id))
	arena_ruleset_option.select(0)
	arena_ruleset_option.item_selected.connect(_on_arena_ruleset_selected)
	ui.add_child(arena_ruleset_option)
	free_arena_warning = ConfirmationDialog.new()
	free_arena_warning.name = "FreeArenaUnnormalizedWarning"
	free_arena_warning.title = "UNNORMALIZED FREE ARENA"
	free_arena_warning.dialog_text = "Creature levels and your equipped charm change combat stats without normalization in this mode. A much higher-level or better-equipped opponent can be difficult. The match records normal progression. Continue?"
	free_arena_warning.get_ok_button().text = "CONTINUE FREE ARENA"
	free_arena_warning.get_cancel_button().text = "STAY IN EXHIBITION"
	free_arena_warning.confirmed.connect(_confirm_free_arena)
	free_arena_warning.canceled.connect(_cancel_free_arena_warning)
	ui.add_child(free_arena_warning)
	var mode_button := Button.new()
	mode_button.name = "ArenaModeButton"
	mode_button.text = "MODE %dv%d" % [arena_team_size, arena_team_size]
	mode_button.position = Vector2(430.0, 82.0)
	mode_button.size = Vector2(96.0, 22.0)
	mode_button.add_theme_font_size_override("font_size", 9)
	mode_button.pressed.connect(_cycle_arena_team_size.bind(mode_button))
	arena_mode_button_ref = mode_button
	ui.add_child(mode_button)
	local_duel_button_ref = Button.new()
	local_duel_button_ref.name = "LocalDuelButton"
	local_duel_button_ref.text = "LOCAL 2P"
	local_duel_button_ref.position = Vector2(530.0, 82.0)
	local_duel_button_ref.size = Vector2(88.0, 22.0)
	local_duel_button_ref.add_theme_font_size_override("font_size", 9)
	local_duel_button_ref.pressed.connect(_toggle_local_duel_mode)
	ui.add_child(local_duel_button_ref)
	tournament_button = Button.new()
	tournament_button.name = "TournamentButton"
	tournament_button.text = "TOURNAMENT"
	tournament_button.position = Vector2(322.0, 82.0)
	tournament_button.size = Vector2(100.0, 22.0)
	tournament_button.add_theme_font_size_override("font_size", 9)
	tournament_button.pressed.connect(_on_tournament_button_pressed)
	ui.add_child(tournament_button)
	competitive_trial_button = Button.new()
	competitive_trial_button.name = "CompetitiveTrialButton"
	competitive_trial_button.text = "COMPETE"
	competitive_trial_button.position = Vector2(212.0, 82.0)
	competitive_trial_button.size = Vector2(100.0, 22.0)
	competitive_trial_button.add_theme_font_size_override("font_size", 9)
	competitive_trial_button.pressed.connect(_on_competitive_trial_button_pressed)
	ui.add_child(competitive_trial_button)
	_create_competitive_loadout_popup()
	boss_warning_label = Label.new()
	boss_warning_label.name = "BossWarning"
	boss_warning_label.position = Vector2(190.0, 128.0)
	boss_warning_label.size = Vector2(320.0, 24.0)
	boss_warning_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_warning_label.add_theme_color_override("font_color", Color("#fff0c2"))
	boss_warning_label.add_theme_color_override("font_shadow_color", Color("#152337"))
	boss_warning_label.add_theme_constant_override("shadow_offset_x", 1)
	boss_warning_label.add_theme_constant_override("shadow_offset_y", 1)
	boss_warning_label.add_theme_font_size_override("font_size", 12)
	boss_warning_label.visible = false
	ui.add_child(boss_warning_label)
	tournament_status_label = Label.new()
	tournament_status_label.name = "TournamentStatus"
	tournament_status_label.position = Vector2(20.0, 128.0)
	tournament_status_label.size = Vector2(600.0, 24.0)
	tournament_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tournament_status_label.add_theme_color_override("font_color", Color("#fff0c2"))
	tournament_status_label.add_theme_color_override("font_shadow_color", Color("#152337"))
	tournament_status_label.add_theme_constant_override("shadow_offset_x", 1)
	tournament_status_label.add_theme_constant_override("shadow_offset_y", 1)
	tournament_status_label.add_theme_font_size_override("font_size", 11)
	tournament_status_label.visible = false
	ui.add_child(tournament_status_label)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	top.add_child(row)
	var player_stack := _make_health_stack(_team_title(player_team), _active_element_color(), true)
	row.add_child(player_stack)
	var center := Label.new()
	center.text = "VS"
	center.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	center.add_theme_color_override("font_color", Color("dce4ed"))
	center.add_theme_font_size_override("font_size", 17)
	row.add_child(center)
	var rival_stack := _make_health_stack(_team_title(rival_team), Color("a8c879"), false)
	row.add_child(rival_stack)

	controls_hint_label = Label.new()
	var controls := controls_hint_label
	controls.text = "WASD / ARROWS OR GAMEPAD   ·   OPEN CONTROLS TO REMAP KEYBOARD / GAMEPAD"
	controls.position = Vector2(25.0, 325.0)
	controls.size = Vector2(590.0, 30.0)
	controls.visible = arena_team_size <= 2
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls.add_theme_color_override("font_color", Color("d5dce2"))
	controls.add_theme_font_size_override("font_size", 9)
	ui.add_child(controls)

	combo_label = Label.new()
	combo_label.size = Vector2(150.0, 22.0)
	combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	combo_label.add_theme_color_override("font_color", Color("#fff0be"))
	combo_label.add_theme_font_size_override("font_size", 11)
	combo_label.visible = false
	ui.add_child(combo_label)

	message_label = Label.new()
	message_label.position = Vector2(0.0, 100.0)
	message_label.size = Vector2(640.0, 28.0)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.add_theme_color_override("font_color", Color("#ffe4b3"))
	message_label.add_theme_font_size_override("font_size", 18)
	message_label.visible = false
	ui.add_child(message_label)

	cooldown_label = Label.new()
	cooldown_label.position = Vector2(20.0, 300.0)
	cooldown_label.size = Vector2(600.0, 17.0)
	cooldown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cooldown_label.add_theme_color_override("font_color", Color("#c4d8e6"))
	cooldown_label.add_theme_font_size_override("font_size", 10)
	ui.add_child(cooldown_label)

	loadout_label = Label.new()
	loadout_label.position = Vector2(20.0, 279.0)
	loadout_label.size = Vector2(600.0, 18.0)
	loadout_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	loadout_label.add_theme_font_size_override("font_size", 11)
	ui.add_child(loadout_label)

	progress_label = Label.new()
	progress_label.position = Vector2(20.0, 104.0)
	progress_label.size = Vector2(600.0, 18.0)
	progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	progress_label.add_theme_color_override("font_color", Color("#e5d6a3"))
	progress_label.add_theme_font_size_override("font_size", 10)
	ui.add_child(progress_label)
	_create_controls_panel()


func _create_controls_panel() -> void:
	controls_panel = PanelContainer.new()
	controls_panel.position = Vector2(105.0, 31.0)
	controls_panel.size = Vector2(430.0, 300.0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.055, 0.085, 0.135, 0.98)
	panel_style.border_color = Color("8ca6b8")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(8)
	controls_panel.add_theme_stylebox_override("panel", panel_style)
	controls_panel.visible = false
	ui.add_child(controls_panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 4)
	controls_panel.add_child(layout)
	var heading := Label.new()
	heading.text = "CONTROLS  ·  KEYBOARD + GAMEPAD"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", Color("#e6d9ab"))
	layout.add_child(heading)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(400.0, 224.0)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(scroll)
	controls_rows = VBoxContainer.new()
	controls_rows.custom_minimum_size = Vector2(388.0, 0.0)
	controls_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(controls_rows)
	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_child(footer)
	var reset_button := Button.new()
	reset_button.text = "RESET DEFAULTS"
	reset_button.pressed.connect(_reset_controls)
	footer.add_child(reset_button)
	var close_button := Button.new()
	close_button.text = "CLOSE"
	close_button.pressed.connect(_toggle_controls_panel)
	footer.add_child(close_button)
	_refresh_controls_panel()


func _refresh_controls_panel() -> void:
	if controls_rows == null:
		return
	for child in controls_rows.get_children():
		child.queue_free()
	for action in controls_settings.all_actions():
		var row := HBoxContainer.new()
		var title := Label.new()
		title.text = controls_settings.label_for(action)
		title.custom_minimum_size = Vector2(112.0, 0.0)
		title.add_theme_font_size_override("font_size", 9)
		row.add_child(title)
		var binding := Button.new()
		binding.text = "PRESS INPUT" if remap_action_pending == action else controls_settings.binding_summary(action)
		binding.custom_minimum_size = Vector2(252.0, 21.0)
		binding.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		binding.add_theme_font_size_override("font_size", 8)
		binding.pressed.connect(_begin_remap.bind(action))
		row.add_child(binding)
		controls_rows.add_child(row)


func _toggle_controls_panel() -> void:
	controls_panel.visible = not controls_panel.visible
	remap_action_pending = ""
	_refresh_controls_panel()


func _begin_remap(action: String) -> void:
	remap_action_pending = action
	_refresh_controls_panel()


func _reset_controls() -> void:
	controls_settings.reset_defaults()
	remap_action_pending = ""
	_refresh_controls_panel()


func _input(event: InputEvent) -> void:
	if remap_action_pending.is_empty():
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		remap_action_pending = ""
		_refresh_controls_panel()
		get_viewport().set_input_as_handled()
		return
	var axis_input := event is InputEventJoypadMotion and absf(event.axis_value) >= 0.65
	if not ((event is InputEventKey and event.pressed and not event.echo) or (event is InputEventJoypadButton and event.pressed) or axis_input):
		return
	if controls_settings.remap_action(remap_action_pending, event):
		remap_action_pending = ""
		_refresh_controls_panel()
		get_viewport().set_input_as_handled()


func _make_health_stack(title: String, accent: Color, is_player: bool) -> VBoxContainer:
	var stack := VBoxContainer.new()
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation", 2)
	var title_label := Label.new()
	title_label.text = title
	title_label.add_theme_color_override("font_color", accent)
	title_label.add_theme_font_size_override("font_size", 10)
	stack.add_child(title_label)
	var bar_back := ColorRect.new()
	bar_back.custom_minimum_size = Vector2(0.0, 12.0)
	bar_back.color = Color("#303c4d")
	stack.add_child(bar_back)
	var bar := ColorRect.new()
	bar.color = accent
	bar.size = Vector2(260.0, 12.0)
	bar_back.add_child(bar)
	var hp_label := Label.new()
	hp_label.add_theme_color_override("font_color", Color("#eef2f6"))
	hp_label.add_theme_font_size_override("font_size", 9)
	stack.add_child(hp_label)
	if is_player:
		player_bar = bar
		player_hp_label = hp_label
		player_title_label = title_label
	else:
		rival_bar = bar
		rival_hp_label = hp_label
		rival_team_label = title_label
	return stack


func _update_player(delta: float) -> void:
	if player_hp <= 0.0:
		player_is_moving = false
		player_is_running = false
		return
	var direction := player_input_direction
	if player_attack_flash > 0.0 or player_dash_animation_timer > 0.0 or special_flash > 0.0 or player_guarding or player_hitstun_timer > 0.0 or counter_attack_flash > 0.0 or player_knockdown_timer > 0.0 or player_status_timers.has("stagger") or player_status_timers.has("interrupt") or player_status_timers.has("root") or player_status_timers.has("blind"):
		direction = Vector2.ZERO
	if direction.length_squared() > 0.0:
		player_has_engaged = true
		direction = direction.normalized()
		if absf(direction.x) > 0.05:
			player_facing = signf(direction.x)
	player_is_moving = not direction.is_zero_approx()
	player_is_running = player_is_moving and player_run_requested and player_air_height <= 0.0
	var run_multiplier := float(_current_fighter().get("run_multiplier", 1.6)) if player_is_running else 1.0
	var status_mobility_multiplier := 0.55 if player_status_timers.has("slow") else 1.0
	player.position += direction * float(_current_fighter().speed) * _class_movement_multiplier() * run_multiplier * status_mobility_multiplier * delta
	player.position = Vector2(
		clampf(player.position.x, ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0),
		clampf(player.position.y, ARENA_RECT.position.y + 32.0, ARENA_RECT.end.y - 5.0)
	)
	player_sprite.flip_h = player_facing < 0.0


func _player_jump() -> void:
	if ended or player_hp <= 0.0 or player_air_height > 0.0 or player_landing_timer > 0.0 or player_hitstun_timer > 0.0 or player_attack_flash > 0.0 or player_dash_animation_timer > 0.0 or special_flash > 0.0 or player_guarding or counter_attack_flash > 0.0 or player_knockdown_timer > 0.0:
		return
	var jump_profile: Dictionary = _current_fighter().jump_profile
	player_jump_velocity = float(jump_profile.velocity)
	player_jump_gravity = float(jump_profile.gravity)
	player_landing_timer = 0.0
	player_has_engaged = true


func _player_recovery_input() -> void:
	if player_knockdown_timer <= 0.0:
		return
	player_knockdown_timer = maxf(0.0, player_knockdown_timer - 0.08)
	if player_knockdown_timer == 0.0:
		player_recovery_invulnerability_timer = _recovery_invulnerability_duration(_current_fighter())
	_spawn_burst(player.position + Vector2(0.0, -24.0), Color("#bde9ff"), 3)


func _tick_player_jump(delta: float) -> void:
	if player_air_height <= 0.0 and player_jump_velocity <= 0.0:
		player_air_height = 0.0
		player_jump_velocity = 0.0
		return
	player_air_height = maxf(0.0, player_air_height + player_jump_velocity * delta)
	player_jump_velocity -= player_jump_gravity * delta
	if player_air_height <= 0.0:
		player_jump_velocity = 0.0
		player_landing_timer = 0.12


func _update_rival(delta: float) -> void:
	if local_duel_mode:
		_update_local_rival(delta)
		return
	if free_training_mode:
		return
	if boss_challenge_mode:
		_update_boss_rival(delta)
		return
	if rival_hp <= 0.0:
		return
	var rival_fighter: Dictionary = arena_roster[int(rival_team[0].fighter_index)]
	var target := _nearest_enemy_combatant(_combatant_for_node(rival), rival.position)
	if target.is_empty():
		return
	var target_position := ai_only_player_snapshot_position if (ai_only_mode or competitive_trial_active) and bool(target.primary) else _combatant_position(target)
	var offset: Vector2 = target_position - rival.position
	var distance := offset.length()
	var rival_facing := signf(offset.x) if not is_zero_approx(offset.x) else self.rival_facing
	var rival_reach := float(rival_fighter.reach) if _uses_rival_profile_stats() else RIVAL_REACH
	var attack_box := _make_melee_hitbox(rival.position, rival_facing, rival_reach, 58.0)
	var target_box := _make_hurtbox(target_position)
	var can_strike := attack_box.intersects(target_box)
	if rival_knockdown_timer > 0.0 or rival_hitstun_timer > 0.0 or rival_special_pending or (rival_attack_flash > 0.0 and (ai_only_mode or competitive_trial_active)):
		pass
	elif (rival_status_timers.has("stagger") or rival_status_timers.has("interrupt") or rival_status_timers.has("root") or rival_status_timers.has("blind")):
		pass
	elif distance > 42.0 and (not can_strike or _uses_rival_profile_stats() and ai_red_agent != null and str(ai_red_agent.style_id) == "long_range" and distance < AI_PROJECTILE_MIN_RANGE):
		var enemy_speed := ENEMY_SPEED
		var movement: Vector2 = offset.normalized()
		if _uses_rival_profile_stats():
			var class_stats: Dictionary = _rival_class_stats(rival_fighter)
			var mobility_multiplier := clampf(1.0 + (float(class_stats.mobility) - 3.0) * 0.018, 0.94, 1.06)
			if rival_status_timers.has("adaptive") and str(class_catalog[str(rival_fighter.class_id)].special_mechanic.id) == "adaptive_hide":
				mobility_multiplier *= float(class_catalog[str(rival_fighter.class_id)].special_mechanic.speed_multiplier)
			var run_multiplier := 1.0
			if ai_red_agent != null:
				var retreat_blocked := _ai_retreat_step_blocked(rival.position, offset, float(rival_fighter.speed) * mobility_multiplier)
				var movement_observation := {"direction":offset, "distance":distance, "in_attack_range":can_strike, "attack_ready":rival_attack_cd <= 0.0, "opponent_attacking":player_attack_flash > 0.0, "opponent_recovering":player_hitstun_timer > 0.0 or player_knockdown_timer > 0.0, "retreat_blocked":retreat_blocked, "tick":simulation_tick}
				var movement_decision: Dictionary = ai_red_agent.decide(movement_observation)
				_record_ai_decision("red", "movement", _combatant_for_node(rival), target, distance, ai_red_agent, movement_decision)
				run_multiplier = float(rival_fighter.get("run_multiplier", 1.6)) if bool(movement_decision.run) else 1.0
				movement = movement_decision.get("move", offset.normalized())
			enemy_speed = float(rival_fighter.speed) * mobility_multiplier * run_multiplier
			enemy_speed *= 0.55 if rival_status_timers.has("slow") else 1.0
		rival.position += movement * enemy_speed * delta
	elif can_strike and rival_attack_cd <= 0.0 and (not _uses_rival_profile_stats() or ai_red_agent == null):
		rival_attack_cd = 1.25
		_telemetry_add("red_attack_starts", 1)
		rival_attack_elapsed = 0.0
		rival_attack_duration = float(rival_fighter.attack_profile.duration)
		rival_attack_flash = rival_attack_duration
		rival_attack_pending = true
		rival_attack_resolved = false
	if absf(offset.x) > 2.0:
		rival_facing = -1.0 if offset.x < 0.0 else 1.0
	rival.position = Vector2(
		clampf(rival.position.x, ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0),
		clampf(rival.position.y, ARENA_RECT.position.y + 32.0, ARENA_RECT.end.y - 5.0)
	)


func _update_local_rival(delta: float) -> void:
	if rival_hp <= 0.0:
		return
	if absf(player.position.x - rival.position.x) > 2.0:
		rival_facing = -1.0 if player.position.x < rival.position.x else 1.0
	var fighter: Dictionary = arena_roster[int(rival_team[0].fighter_index)]
	var direction := rival_input_direction
	if rival_attack_flash > 0.0 or rival_special_pending or rival_guarding or rival_hitstun_timer > 0.0 or rival_knockdown_timer > 0.0 or rival_status_timers.has("stagger") or rival_status_timers.has("interrupt") or rival_status_timers.has("root") or rival_status_timers.has("blind"):
		direction = Vector2.ZERO
	if not direction.is_zero_approx():
		direction = direction.normalized()
		rival_team[0].engaged = true
		rival.position += direction * float(fighter.speed) * delta
	rival.position = Vector2(clampf(rival.position.x, ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0), clampf(rival.position.y, ARENA_RECT.position.y + 32.0, ARENA_RECT.end.y - 5.0))
	rival_sprite.flip_h = rival_facing < 0.0


func _update_boss_rival(delta: float) -> void:
	if rival_hp <= 0.0:
		return
	var boss_actor := _combatant_for_node(rival)
	var target := _nearest_enemy_combatant(boss_actor, rival.position)
	if target.is_empty():
		return
	var target_position := _combatant_position(target)
	boss_attack_cooldown = maxf(0.0, boss_attack_cooldown - delta)
	boss_vulnerable_timer = maxf(0.0, boss_vulnerable_timer - delta)
	if boss_telegraph_remaining > 0.0:
		boss_telegraph_remaining = maxf(0.0, boss_telegraph_remaining - delta)
		if boss_telegraph_remaining == 0.0:
			var distance_to_target := rival.position.distance_to(target_position)
			var hits_target := false
			if boss_telegraph_pattern == "ROOT SWEEP":
				hits_target = absf(rival.position.x - target_position.x) <= 184.0 and absf(rival.position.y - target_position.y) <= 54.0
			else:
				hits_target = distance_to_target <= 116.0 and (not bool(target.primary) or player_air_height < 38.0)
			if hits_target:
				var boss_damage := 17.0 + float(boss_phase - 1) * 4.0
				if bool(target.primary):
					_damage_player(boss_damage, rival.position, 1.3, 0.38)
				else:
					_damage_combatant(target, boss_damage, 1.3, 0.38, "heavy", rival.position)
			boss_audio_player.stream = ROOTBACK_IMPACT_AUDIO
			boss_audio_player.play()
			boss_vulnerable_timer = 1.15
			boss_attack_cooldown = 1.45 if boss_phase == 1 else (1.2 if boss_phase == 2 else 0.95)
			boss_attack_cycle += 1
			boss_telegraph_pattern = ""
		return
	if boss_attack_cooldown <= 0.0 and rival.position.distance_to(target_position) <= 218.0:
		boss_telegraph_pattern = "ROOT SWEEP" if boss_attack_cycle % 2 == 0 else "MOSS QUAKE"
		boss_telegraph_remaining = 0.92 if boss_phase < 3 else 0.7
		boss_audio_player.stream = ROOTBACK_WARNING_AUDIO
		boss_audio_player.play()
		return
	if boss_vulnerable_timer <= 0.0:
		var offset := target_position - rival.position
		if offset.length() > 142.0:
			rival.position += offset.normalized() * (56.0 + float(boss_phase - 1) * 9.0) * delta
		if absf(offset.x) > 2.0:
			rival_facing = 1.0 if offset.x > 0.0 else -1.0
	rival.position = Vector2(
		clampf(rival.position.x, ARENA_RECT.position.x + 72.0, ARENA_RECT.end.x - 72.0),
		clampf(rival.position.y, ARENA_RECT.position.y + 48.0, ARENA_RECT.end.y - 12.0)
	)


func _read_attack_vertical_direction() -> int:
	var up_pressed := Input.is_action_pressed("move_up")
	var down_pressed := Input.is_action_pressed("move_down")
	if up_pressed == down_pressed:
		return 0
	return -1 if up_pressed else 1


func _update_fighter_animation(fighter: Node2D, sprite: Sprite2D, delta: float, phase: float) -> void:
	var is_player := fighter == player
	var moving := false
	if is_player:
		moving = player_is_moving
	elif local_duel_mode:
		moving = not rival_input_direction.is_zero_approx()
	else:
		moving = player.position.distance_to(fighter.position) > RIVAL_REACH * 1.5
	var hp := player_hp if is_player else rival_hp
	var hit_time := player_hit_flash if is_player else rival_hit_flash
	var attack_time := player_attack_flash if is_player else rival_attack_flash
	var dash_time := player_dash_animation_timer if is_player else 0.0
	var next_state: FighterAnim = FighterAnim.IDLE
	if hp <= 0.0:
		next_state = FighterAnim.KNOCKOUT
	elif hit_time > 0.0:
		next_state = FighterAnim.HIT
	elif dash_time > 0.0:
		next_state = FighterAnim.DASH
	elif attack_time > 0.0:
		next_state = FighterAnim.ATTACK
	elif is_player and counter_attack_flash > 0.0:
		next_state = FighterAnim.COUNTER
	elif (is_player and player_guarding) or (not is_player and rival_guarding):
		next_state = FighterAnim.GUARD
	elif (is_player and special_flash > 0.0) or (not is_player and rival_special_pending):
		next_state = FighterAnim.CHANNELING
	elif not is_player and local_duel_mode and rival_dash_invulnerability_timer > 0.0:
		next_state = FighterAnim.DASH
	elif is_player and player_air_height > 0.0:
		next_state = FighterAnim.JUMP if player_jump_velocity > 0.0 else FighterAnim.FALL
	elif (is_player and player_knockdown_timer > 0.0) or (not is_player and rival_knockdown_timer > 0.0):
		next_state = FighterAnim.KNOCKED_DOWN
	elif (is_player and player_recovery_invulnerability_timer > 0.0) or (not is_player and rival_recovery_invulnerability_timer > 0.0):
		next_state = FighterAnim.RECOVER
	elif is_player and player_landing_timer > 0.0:
		next_state = FighterAnim.LAND
	elif moving:
		next_state = FighterAnim.RUN if is_player and player_is_running else FighterAnim.MOVE
	var state: FighterAnim = player_animation_state if is_player else rival_animation_state
	var state_time := player_animation_time if is_player else rival_animation_time
	if state != next_state:
		state = next_state
		state_time = 0.0
	else:
		state_time += delta
	if is_player:
		player_animation_state = state
		player_animation_time = state_time
	else:
		rival_animation_state = state
		rival_animation_time = state_time
	var base_y := (-63.0 - player_air_height) if is_player else -52.0
	var facing := player_facing if is_player else rival_facing
	sprite.position = Vector2.ZERO
	sprite.rotation = 0.0
	var fighter_content: Dictionary = _current_fighter() if is_player else arena_roster[1]
	var movement_profile: Dictionary = fighter_content.movement_profile
	var attack_profile: Dictionary = fighter_content.attack_profile
	var base_scale := float(fighter_content.get("idle_scale", 0.24)) if sprite.hframes == 4 else 0.24
	sprite.scale = Vector2(base_scale, base_scale)
	sprite.modulate = Color.WHITE
	if sprite.hframes == 4:
		sprite.frame = int(fposmod(state_time, 0.64) / 0.16) if state == FighterAnim.IDLE else 0
	match state:
		FighterAnim.IDLE:
			sprite.position.y = base_y + sin(state_time * 3.6 + phase) * 1.5
			sprite.scale.y += sin(state_time * 3.6 + phase) * 0.003
		FighterAnim.MOVE, FighterAnim.RUN:
			var run_rate := 1.38 if state == FighterAnim.RUN else 1.0
			var stride := sin(state_time * float(movement_profile.step_rate) * run_rate + phase)
			sprite.position = Vector2(facing * float(movement_profile.lean) * 6.0 * stride, base_y + stride * float(movement_profile.body_bob))
			sprite.scale += Vector2(float(movement_profile.squash_x), float(movement_profile.squash_y)) * stride
			sprite.rotation = facing * float(movement_profile.lean) * stride * (1.35 if state == FighterAnim.RUN else 1.0)
		FighterAnim.ATTACK:
			var attack_elapsed := player_attack_elapsed if is_player else rival_attack_elapsed
			var attack_duration := player_attack_duration if is_player else rival_attack_duration
			var windup := player_attack_windup if is_player else float(attack_profile.windup)
			var impact_duration := player_attack_impact if is_player else float(attack_profile.impact)
			var impact_end := windup + impact_duration
			if attack_elapsed < windup:
				var anticipation := smoothstep(0.0, windup, attack_elapsed)
				var attack_y := float(player_attack_vertical_direction) * 12.0 if is_player else 0.0
				sprite.position = Vector2(-facing * float(attack_profile.anticipation) * 1.35 * anticipation, base_y + 3.5 * anticipation + attack_y * anticipation)
				sprite.scale += Vector2(0.02, -0.03) * anticipation
				sprite.rotation = -facing * float(attack_profile.impact_tilt) * 0.9 * anticipation
			elif attack_elapsed < impact_end:
				var impact_progress := clampf((attack_elapsed - windup) / maxf(impact_duration, 0.001), 0.0, 1.0)
				var strike := 1.0 - impact_progress * 0.35
				var lunge := float(attack_profile.lunge) * (1.4 if is_player and player_attack_heavy else 1.0)
				var directional_reach := float(player_attack_vertical_direction) * 30.0 if is_player else 0.0
				sprite.position = Vector2(facing * lunge * strike, base_y - float(attack_profile.recovery_bounce) * impact_progress + directional_reach * strike)
				sprite.scale += Vector2(0.035, -0.03) * strike * (1.2 if is_player and player_attack_heavy else 1.0)
				sprite.rotation = facing * float(attack_profile.impact_tilt) * strike
			else:
				var recovery_duration := maxf(attack_duration - impact_end, 0.001)
				var recovery := clampf((attack_elapsed - impact_end) / recovery_duration, 0.0, 1.0)
				var settle := 1.0 - smoothstep(0.0, 1.0, recovery)
				var recovery_lunge := float(attack_profile.lunge) * (1.4 if is_player and player_attack_heavy else 1.0)
				sprite.position = Vector2(facing * recovery_lunge * 0.65 * settle, base_y - sin(recovery * PI) * float(attack_profile.recovery_bounce))
				sprite.scale += Vector2(0.012, -0.012) * settle
				sprite.rotation = facing * float(attack_profile.impact_tilt) * 0.45 * settle
		FighterAnim.DASH:
			var dash_progress := clampf(player_dash_animation_elapsed / 0.18, 0.0, 1.0)
			if dash_progress < 0.22:
				var load_pose := smoothstep(0.0, 0.22, dash_progress)
				sprite.position = Vector2(-facing * 11.0 * load_pose, base_y + 3.0 * load_pose)
				sprite.scale += Vector2(0.02, -0.035) * load_pose
				sprite.rotation = -facing * 0.09 * load_pose
			elif dash_progress < 0.68:
				var burst := 1.0 - (dash_progress - 0.22) / 0.46
				sprite.position = Vector2(facing * 12.0 * burst, base_y - 1.5 * burst)
				sprite.scale += Vector2(0.06, -0.05) * burst
				sprite.rotation = facing * 0.14 * burst
			else:
				var settle := 1.0 - smoothstep(0.68, 1.0, dash_progress)
				sprite.position = Vector2(facing * 3.0 * settle, base_y)
				sprite.scale += Vector2(0.012, -0.012) * settle
		FighterAnim.HIT:
			var elapsed_hit := player_hit_elapsed if is_player else rival_hit_elapsed
			var strength := 1.0 - clampf(elapsed_hit / 0.18, 0.0, 1.0)
			sprite.position = Vector2(-facing * 6.0 * strength, base_y + 1.0)
			sprite.scale += Vector2(-0.025, 0.015) * strength
			sprite.rotation = -facing * 0.08 * strength
			sprite.modulate = Color(1.0, 1.0 - 0.48 * strength, 1.0 - 0.54 * strength, 1.0)
		FighterAnim.GUARD:
			sprite.position = Vector2(-facing * 2.0, base_y + 4.0)
			sprite.scale += Vector2(-0.012, 0.018)
			sprite.modulate = Color("#d3f0d1")
		FighterAnim.JUMP:
			sprite.position = Vector2(-facing * 2.0, base_y - 2.0)
			sprite.scale += Vector2(-0.012, 0.02)
			sprite.rotation = -facing * 0.035
		FighterAnim.FALL:
			sprite.position = Vector2(facing * 3.0, base_y + 2.0)
			sprite.scale += Vector2(0.025, -0.025)
			sprite.rotation = facing * 0.065
		FighterAnim.LAND:
			var land_strength := clampf(player_landing_timer / 0.12, 0.0, 1.0)
			sprite.position = Vector2(0.0, base_y + 5.0 * land_strength)
			sprite.scale += Vector2(0.035, -0.045) * land_strength
		FighterAnim.COUNTER:
			var counter_progress := 1.0 - clampf(counter_attack_flash / 0.24, 0.0, 1.0)
			sprite.position = Vector2(facing * 15.0 * (1.0 - counter_progress), base_y - 3.0)
			sprite.scale += Vector2(0.045, -0.025)
			sprite.modulate = Color("#d5f2ff")
		FighterAnim.KNOCKED_DOWN:
			sprite.position = Vector2(-facing * 8.0, base_y + 28.0)
			sprite.scale = Vector2(base_scale * 1.12, base_scale * 0.58)
			sprite.rotation = facing * 0.16
			sprite.modulate = Color("#c4c6c8")
		FighterAnim.RECOVER:
			var recovery_timer := player_recovery_invulnerability_timer if is_player else rival_recovery_invulnerability_timer
			var recovery_strength := clampf(recovery_timer / float(combat_tuning.knockdown.recovery_invulnerability), 0.0, 1.0)
			sprite.position = Vector2(-facing * 4.0 * recovery_strength, base_y + 5.0 * recovery_strength)
			sprite.scale += Vector2(-0.01, 0.02) * recovery_strength
			var recovery_glint := 0.5 + 0.5 * sin(state_time * 28.0)
			sprite.modulate = Color.WHITE.lerp(Color("#9eeaff"), recovery_glint * recovery_strength)
		FighterAnim.CHANNELING:
			var channel_windup_progress := clampf(player_special_elapsed / maxf(player_special_windup, 0.001), 0.0, 1.0)
			var channel_recovery_progress := clampf((player_special_elapsed - player_special_windup - player_special_impact) / maxf(player_special_duration - player_special_windup - player_special_impact, 0.001), 0.0, 1.0)
			if player_special_elapsed < player_special_windup:
				var channel_charge := smoothstep(0.0, 1.0, channel_windup_progress)
				sprite.position = Vector2(-facing * 5.0 * channel_charge, base_y - 8.0 * channel_charge)
				sprite.scale += Vector2(0.025, 0.025) * channel_charge
				sprite.rotation = -facing * 0.045 * channel_charge
				sprite.modulate = Color.WHITE.lerp(_active_element_color().lightened(0.35), channel_charge * 0.35)
			elif player_special_elapsed < player_special_windup + player_special_impact:
				sprite.position = Vector2(facing * 13.0, base_y - 4.0)
				sprite.scale += Vector2(0.04, 0.04)
			else:
				var settle := 1.0 - smoothstep(0.0, 1.0, channel_recovery_progress)
				sprite.position = Vector2(facing * 8.0 * settle, base_y - 5.0 * settle)
				sprite.scale += Vector2(0.02, 0.02) * settle
		FighterAnim.KNOCKOUT:
			sprite.position = Vector2(0.0, base_y + 30.0)
			sprite.scale.y = 0.19
			sprite.rotation = -facing * 1.1


func _player_attack(heavy: bool = false, vertical_direction: int = 0) -> void:
	if ended or player_hp <= 0.0 or player_hitstun_timer > 0.0 or player_dash_animation_timer > 0.0 or special_flash > 0.0 or player_guarding or counter_attack_flash > 0.0 or player_knockdown_timer > 0.0 or player_status_timers.has("stagger") or player_status_timers.has("interrupt") or player_status_timers.has("root") or player_status_timers.has("blind"):
		return
	var combo_profile: Dictionary = _current_fighter().combo_profile
	if player_attack_flash > 0.0:
		var chain_start := player_attack_windup + player_attack_impact
		var chain_end := chain_start + float(combo_profile.chain_window)
		if heavy or player_attack_heavy or not player_attack_resolved or not player_attack_connected or player_attack_elapsed < chain_start or player_attack_elapsed > chain_end or player_combo_step >= int(combo_profile.max_hits) - 1:
			return
		player_combo_step += 1
	elif player_attack_cd > 0.0:
		return
	else:
		player_combo_step = 0
	player_has_engaged = true
	_telemetry_add("blue_attack_starts", 1)
	_play_cue("attack_swipe.wav", -10.0)
	var recovery_multiplier := float(_current_class_fusion().recovery_multiplier) if class_fused else 1.0
	var attack_profile: Dictionary = _current_fighter().attack_profile
	var damage_scaling: Array = combo_profile.damage_scaling
	player_attack_damage_scale = float(damage_scaling[mini(player_combo_step, damage_scaling.size() - 1)])
	player_attack_heavy = heavy
	player_attack_vertical_direction = clampi(vertical_direction, -1, 1)
	player_attack_windup = float(attack_profile.windup) + (0.12 if heavy else 0.0)
	player_attack_impact = float(attack_profile.impact) + (0.03 if heavy else 0.0)
	player_attack_duration = maxf(float(attack_profile.duration) * (1.4 if heavy else 1.0), player_attack_windup + player_attack_impact + 0.08) * recovery_multiplier
	player_attack_elapsed = 0.0
	player_attack_cd = player_attack_duration
	player_attack_flash = player_attack_duration
	player_attack_pending = true
	player_attack_resolved = false
	player_attack_connected = false


func _tick_player_attack_animation(delta: float) -> void:
	if player_attack_flash <= 0.0:
		return
	if player_attack_pending and (player_status_timers.has("stagger") or player_status_timers.has("interrupt") or player_status_timers.has("root") or player_status_timers.has("blind")):
		player_attack_pending = false
		player_attack_flash = 0.0
		player_attack_connected = false
		return
	var previous_elapsed := player_attack_elapsed
	player_attack_elapsed = minf(player_attack_duration, player_attack_elapsed + delta)
	if player_attack_pending and not player_attack_resolved and previous_elapsed < player_attack_windup and player_attack_elapsed >= player_attack_windup:
		player_attack_resolved = true
		player_attack_pending = false
		_resolve_player_melee_impact()
	if player_attack_elapsed >= player_attack_duration:
		player_attack_flash = 0.0
		player_attack_pending = false
	else:
		player_attack_flash = player_attack_duration - player_attack_elapsed


func _resolve_player_melee_impact() -> void:
	var is_aerial := player_air_height > 0.0
	var combo_reach_bonus := COMBO_FOLLOWUP_REACH_BONUS if player_combo_step > 0 else 0.0
	var attack_box := _make_melee_hitbox(player.position, player_facing, float(_current_fighter().reach) + combo_reach_bonus + (18.0 if player_attack_heavy else 0.0), 56.0, player_attack_vertical_direction, player_air_height, is_aerial)
	var target: Dictionary = {}
	var best_distance := INF
	for combatant in _active_enemy_combatants(_combatant_for_node(player)):
		var target_position := _combatant_position(combatant)
		if not attack_box.intersects(_make_hurtbox(target_position)):
			continue
		var distance := player.position.distance_squared_to(target_position)
		if distance < best_distance:
			best_distance = distance
			target = combatant
	if not target.is_empty():
		_telemetry_add("blue_hits", 1)
		player_attack_connected = true
		if free_training_mode:
			training_best_combo = maxi(training_best_combo, player_combo_step + 1)
		var combo_profile: Dictionary = _current_fighter().combo_profile
		var hitstun := float(combo_profile.hitstun) * player_attack_damage_scale * (1.2 if player_attack_heavy else 1.0)
		var aerial_multiplier := 1.15 if is_aerial else 1.0
		var impact_kind := "aerial" if is_aerial else ("heavy" if player_attack_heavy else "light")
		var amount := float(_current_fighter().base_damage) * _class_attack_multiplier() * player_attack_damage_scale * (1.7 if player_attack_heavy else 1.0) * aerial_multiplier
		var knockback := 1.35 if player_attack_heavy else (1.12 if is_aerial else 1.0)
		_damage_combatant(target, amount, knockback, hitstun, impact_kind, player.position)
		if _has_class_mechanic("momentum_rush"):
			for mechanic in _active_class_mechanics():
				if str(mechanic.id) == "momentum_rush":
					berserker_stacks = mini(int(mechanic.max_stacks), berserker_stacks + 1)
		_spawn_burst(_combatant_position(target) + Vector2(-player_facing * 20.0, -56.0), _active_element_color(), 9)


func _tick_rival_attack_animation(delta: float) -> void:
	if rival_attack_flash <= 0.0:
		return
	if rival_attack_pending and (rival_status_timers.has("stagger") or rival_status_timers.has("interrupt") or rival_status_timers.has("root") or rival_status_timers.has("blind")):
		rival_attack_pending = false
		rival_attack_flash = 0.0
		return
	var profile: Dictionary = arena_roster[int(rival_team[0].fighter_index)].attack_profile
	var previous_elapsed := rival_attack_elapsed
	rival_attack_elapsed = minf(rival_attack_duration, rival_attack_elapsed + delta)
	var startup := float(profile.windup) + (0.1 if local_duel_mode and bool(rival_team[0].get("attack_heavy", false)) else 0.0)
	if rival_attack_pending and not rival_attack_resolved and previous_elapsed < startup and rival_attack_elapsed >= startup:
		rival_attack_resolved = true
		rival_attack_pending = false
		_resolve_rival_melee_impact()
	if rival_attack_elapsed >= rival_attack_duration:
		rival_attack_flash = 0.0
		rival_attack_pending = false
	else:
		rival_attack_flash = rival_attack_duration - rival_attack_elapsed


func _resolve_rival_melee_impact() -> void:
	var facing := rival_facing
	var rival_fighter: Dictionary = arena_roster[int(rival_team[0].fighter_index)]
	var local_heavy := local_duel_mode and bool(rival_team[0].get("attack_heavy", false))
	var combo_reach_bonus := COMBO_FOLLOWUP_REACH_BONUS if rival_combo_step > 0 else 0.0
	var rival_reach := (float(rival_fighter.reach) if local_duel_mode or _uses_rival_profile_stats() else RIVAL_REACH) + combo_reach_bonus + (18.0 if local_heavy else 0.0)
	var vertical_direction := int(rival_team[0].get("attack_vertical_direction", 0)) if local_duel_mode else 0
	var attack_box := _make_melee_hitbox(rival.position, facing, rival_reach, 58.0, vertical_direction)
	var target := _nearest_enemy_combatant(_combatant_for_node(rival), rival.position)
	if target.is_empty():
		return
	var target_position := _combatant_position(target)
	if not attack_box.intersects(_make_hurtbox(target_position)):
		return
	_telemetry_add("red_hits", 1)
	if bool(target.primary) and player_air_height >= 36.0:
		return
	if bool(target.primary) and player_guarding and counter_window_timer > 0.0 and _is_rival_on_guarded_side():
		_perform_counterattack(_make_primary_combatant(rival, rival_sprite, "red", 1))
		return
	var damage := float(rival_fighter.base_damage) * _class_attack_multiplier_for_fighter(rival_fighter) if local_duel_mode or _uses_rival_profile_stats() else 8.0
	var hitstun := (float(rival_fighter.combo_profile.hitstun) * rival_attack_damage_scale) if local_duel_mode or _uses_rival_profile_stats() else 0.18
	var kind := "heavy" if local_heavy else "light"
	var heavy_multiplier := 1.7 if local_heavy else 1.0
	_damage_combatant(target, damage * heavy_multiplier * rival_attack_damage_scale * survival_damage_multiplier, 1.35 if local_heavy else 1.0, hitstun * (1.2 if local_heavy else 1.0), kind, rival.position)
	rival_attack_connected = true
	if _uses_rival_profile_stats():
		for mechanic in _rival_class_mechanics(rival_fighter):
			if str(mechanic.id) == "momentum_rush":
				rival_berserker_stacks = mini(int(mechanic.max_stacks), rival_berserker_stacks + 1)


func _rival_special_range(fighter: Dictionary) -> float:
	var multiplier := 1.0
	if rival_element_fused:
		multiplier *= float(_rival_element_data(fighter).area_multiplier)
	for mechanic in _rival_class_mechanics(fighter):
		if str(mechanic.id) == "elemental_wave":
			multiplier *= float(mechanic.area_multiplier)
		elif str(mechanic.id) == "aiming_arc":
			multiplier *= float(mechanic.range_multiplier)
	return 160.0 * multiplier


func _tick_rival_special(delta: float) -> bool:
	if not rival_special_pending:
		return false
	var previous_elapsed := rival_special_elapsed
	rival_special_elapsed = minf(rival_special_duration, rival_special_elapsed + delta)
	var impact_due := previous_elapsed < 0.24 and rival_special_elapsed >= 0.24
	if impact_due:
		_record_ai_special_phase("red", "before_impact", true, previous_elapsed)
		if not ai_only_mode:
			_resolve_rival_special_impact()
			_record_ai_special_phase("red", "after_impact", true, previous_elapsed)
	if rival_special_elapsed >= rival_special_duration:
		rival_special_pending = false
	return impact_due


func _tick_ai_only_specials(delta: float) -> void:
	ai_only_blue_special_elapsed_before_tick = player_special_elapsed
	ai_only_red_special_elapsed_before_tick = rival_special_elapsed
	ai_only_blue_special_due_this_tick = _tick_player_special(delta, true)
	ai_only_red_special_due_this_tick = _tick_rival_special(delta)
	var blue_id := str(arena_roster[int(player_team[0].fighter_index)].id)
	var red_id := str(arena_roster[int(rival_team[0].fighter_index)].id)
	var resolve_blue_first := blue_id.casecmp_to(red_id) <= 0
	if resolve_blue_first:
		_resolve_ai_only_special_impact("blue")
		_resolve_ai_only_special_impact("red")
	else:
		_resolve_ai_only_special_impact("red")
		_resolve_ai_only_special_impact("blue")
	ai_only_blue_special_due_this_tick = false
	ai_only_red_special_due_this_tick = false


func _resolve_ai_only_special_impact(side: String) -> void:
	if side == "blue" and ai_only_blue_special_due_this_tick:
		_resolve_player_special_impact()
		_record_ai_special_phase("blue", "after_impact", true, ai_only_blue_special_elapsed_before_tick)
	elif side == "red" and ai_only_red_special_due_this_tick:
		_resolve_rival_special_impact()
		_record_ai_special_phase("red", "after_impact", true, ai_only_red_special_elapsed_before_tick)


func _resolve_rival_special_impact() -> void:
	if not rival_special_pending:
		return
	var fighter: Dictionary = arena_roster[int(rival_team[0].fighter_index)]
	var class_fusion: Dictionary = _rival_class_fusion(fighter) if rival_class_fused else {}
	var class_mechanics := _rival_class_mechanics(fighter)
	var element_data := _rival_element_data(fighter)
	var distance := rival.position.distance_to(player.position)
	var target_hit := player_hp > 0.0 and distance <= _rival_special_range(fighter)
	if target_hit:
		_telemetry_add("red_special_hits", 1)
		var class_multiplier := _class_attack_multiplier_for_fighter(fighter)
		var element_multiplier := float(element_data.power_multiplier) if rival_element_fused else 0.96 + float(element_data.power) * 0.01
		var special_multiplier := 1.0
		for mechanic in class_mechanics:
			if str(mechanic.id) == "aiming_arc":
				special_multiplier *= float(mechanic.damage_multiplier)
		var cost_multiplier := float(class_fusion.resource_cost_multiplier) if rival_class_fused else 1.0
		var special_damage := float(fighter.special_damage) * class_multiplier * element_multiplier * special_multiplier / cost_multiplier
		_damage_player(special_damage, rival.position, 1.0, 0.16)
		var target_blocked := local_duel_mode and player_guarding and _is_rival_on_guarded_side()
		if not target_blocked:
			var statuses: Array = element_data.status_effects if rival_element_fused else [str(element_data.status)]
			for status in statuses:
				_apply_rival_element_status(str(status))
			for mechanic in class_mechanics:
				_apply_rival_class_special(mechanic)


func _apply_rival_element_status(status: String) -> void:
	var status_duration := _class_control_duration(3.0 if status == "burn" else 2.0, _rival_class_stats_for_active_fighter())
	match status:
		"burn", "slow", "stagger", "interrupt", "root", "blind", "reveal":
			player_status_timers[status] = status_duration
			if status == "burn":
				player_burn_tick = 0.0
		"push":
			player.position.x = clampf(player.position.x + signf(player.position.x - rival.position.x) * 30.0, ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0)
		"pull":
			player.position = player.position.move_toward(rival.position, 34.0)
		"renew":
			var previous_rival_hp := rival_hp
			rival_hp = minf(float(rival_team[0].max_hp), rival_hp + _class_healing_amount(8.0, _rival_class_stats_for_active_fighter()))
			_telemetry_add("red_healing", rival_hp - previous_rival_hp)
		"armor":
			rival_status_timers[status] = 4.0


func _apply_rival_class_special(mechanic: Dictionary) -> void:
	match str(mechanic.id):
		"impact_surge":
			_damage_player(float(mechanic.bonus_damage) * float(arena_roster[int(rival_team[0].fighter_index)].get("competitive_unified_passives_multiplier", 1.0)), rival.position, float(mechanic.knockback_bonus) / 18.0)
		"guard_pulse":
			rival_status_timers["armor"] = float(mechanic.duration)
		"precision_mark":
			player_status_timers["reveal"] = _class_control_duration(float(mechanic.reveal_duration), _rival_class_stats_for_active_fighter())
		"attunement":
			rival_status_timers["attuned"] = float(mechanic.duration)
			rival_special_cd = maxf(0.0, rival_special_cd - float(mechanic.cooldown_refund))
		"renewal_pulse":
			var previous_rival_hp := rival_hp
			rival_hp = minf(float(rival_team[0].max_hp), rival_hp + _class_healing_amount(float(mechanic.heal), _rival_class_stats_for_active_fighter()))
			_telemetry_add("red_healing", rival_hp - previous_rival_hp)
			rival_status_timers.erase("burn")
			rival_status_timers.erase("slow")
		"companion_echo":
			_damage_player(float(mechanic.echo_damage) * float(arena_roster[int(rival_team[0].fighter_index)].get("competitive_unified_passives_multiplier", 1.0)), rival.position, 0.5, 0.12)
		"momentum_rush":
			rival_berserker_stacks = mini(int(mechanic.max_stacks), rival_berserker_stacks + 1)
		"feint_step":
			rival.position.x = clampf(rival.position.x - signf(player.position.x - rival.position.x) * float(mechanic.reposition_distance), ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0)
			rival_recovery_invulnerability_timer = float(mechanic.invulnerability) * _competitive_invulnerability_multiplier(arena_roster[int(rival_team[0].fighter_index)])
		"zone_shift":
			player_status_timers["root"] = _class_control_duration(float(mechanic.root_duration), _rival_class_stats_for_active_fighter())
		"adaptive_hide":
			rival_status_timers["adaptive"] = float(mechanic.duration)


func _class_attack_multiplier_for_fighter(fighter: Dictionary) -> float:
	var stats := _rival_class_stats(fighter)
	var multiplier := clampf(1.0 + (float(stats.attack) - 3.0) * 0.035, 0.9, 1.1)
	for mechanic in _rival_class_mechanics(fighter):
		if str(mechanic.id) == "momentum_rush":
			multiplier *= 1.0 + float(mechanic.stack_damage) * float(rival_berserker_stacks)
		if str(mechanic.id) == "attunement" and rival_status_timers.has("attuned"):
			multiplier *= float(mechanic.damage_multiplier)
		if str(mechanic.id) == "precision_mark" and player_status_timers.has("reveal"):
			multiplier *= float(mechanic.damage_multiplier)
	return multiplier * float(fighter.get("competitive_dps_multiplier", 1.0)) * float(fighter.get("competitive_unified_dps_multiplier", 1.0)) * float(fighter.get("competitive_unified_synergies_multiplier", 1.0)) * float(fighter.get("competitive_unified_passives_multiplier", 1.0)) * float(fighter.get("pve_equipment_dps_multiplier", 1.0)) * float(fighter.get("pve_equipment_synergies_multiplier", 1.0)) * float(fighter.get("pve_equipment_passives_multiplier", 1.0))


func _rival_class_fusion(fighter: Dictionary) -> Dictionary:
	return class_fusion_catalog[_fusion_key(str(fighter.class_id), str(fighter.class_partner_id))]


func _rival_class_stats(fighter: Dictionary) -> Dictionary:
	if unified_capacity_normalization_enabled and fighter.has("_competitive_class_stats"):
		return fighter._competitive_class_stats
	if rival_class_fused:
		return _class_stats_with_pve_equipment(fighter, _class_stats_with_capacity(_rival_class_fusion(fighter).stats))
	return _class_stats_with_pve_equipment(fighter, _class_stats_with_capacity(class_catalog[str(fighter.class_id)].stats))


func _rival_class_mechanics(fighter: Dictionary) -> Array:
	if rival_class_fused:
		return _rival_class_fusion(fighter).special_mechanics
	return [class_catalog[str(fighter.class_id)].special_mechanic]


func _rival_element_data(fighter: Dictionary) -> Dictionary:
	if rival_element_fused:
		return element_fusion_catalog[_fusion_key(str(fighter.element_id), str(fighter.element_partner_id))]
	return element_catalog[str(fighter.element_id)]


func _is_rival_on_guarded_side() -> bool:
	var rival_reach := float(arena_roster[int(rival_team[0].fighter_index)].reach) if _uses_rival_profile_stats() else RIVAL_REACH
	return signf(rival.position.x - player.position.x) == player_facing and absf(rival.position.x - player.position.x) <= rival_reach * 1.5


func _perform_counterattack(target: Dictionary = {}) -> void:
	counter_window_timer = 0.0
	counter_attack_flash = 0.24
	_play_cue("counter_bloom.wav", -9.0)
	player_guarding = false
	if rival_special_pending:
		_telemetry_add("red_special_interruptions", 1)
		rival_special_pending = false
	rival_attack_pending = false
	rival_attack_flash = 0.0
	if target.is_empty():
		target = _nearest_enemy_combatant(_combatant_for_node(player), player.position)
	if not target.is_empty():
		_damage_combatant(target, 13.0, 1.15, 0.32, "counter", player.position)
		_spawn_burst(_combatant_position(target) + Vector2(-player_facing * 24.0, -57.0), Color("#a9e8ff"), 12)


func _make_melee_hitbox(position: Vector2, facing: float, reach: float, height: float, vertical_direction: int = 0, source_air_height: float = 0.0, aerial_attack: bool = false) -> Rect2:
	var direction := -1.0 if facing < 0.0 else 1.0
	var left := position.x + 8.0 if direction > 0.0 else position.x - reach - 8.0
	var top_offset := -82.0
	if vertical_direction < 0:
		top_offset = -126.0
	elif vertical_direction > 0:
		top_offset = -28.0
	if aerial_attack:
		top_offset += 44.0 - source_air_height
	return Rect2(left, position.y + top_offset, reach, height)


func _make_hurtbox(position: Vector2) -> Rect2:
	return Rect2(position + Vector2(-HURTBOX_SIZE.x * 0.5, -88.0), HURTBOX_SIZE)


func _player_special() -> void:
	if ended or player_hp <= 0.0 or not _can_afford_special("blue") or player_hitstun_timer > 0.0 or special_cd > 0.0 or player_attack_flash > 0.0 or player_dash_animation_timer > 0.0 or special_flash > 0.0 or player_guarding or counter_attack_flash > 0.0 or player_knockdown_timer > 0.0 or player_status_timers.has("stagger") or player_status_timers.has("interrupt") or player_status_timers.has("root") or player_status_timers.has("blind"):
		return
	if not _spend_special_energy("blue"):
		return
	player_has_engaged = true
	_telemetry_add("blue_special_starts", 1)
	special_cd = 4.0 * (float(_current_class_fusion().recovery_multiplier) if class_fused else 1.0)
	player_special_windup = 0.24
	player_special_impact = 0.09
	player_special_duration = 0.76
	player_special_elapsed = 0.0
	player_special_pending = true
	special_flash = player_special_duration
	_record_ai_special_phase("blue", "started", false, 0.0)
	_play_cue("power_charge.wav", -11.0)


func _tick_player_special(delta: float, defer_impact: bool = false) -> bool:
	if not player_special_pending:
		return false
	if player_status_timers.has("stagger") or player_status_timers.has("interrupt") or player_status_timers.has("root") or player_status_timers.has("blind"):
		player_special_pending = false
		special_flash = 0.0
		return false
	var previous_elapsed := player_special_elapsed
	player_special_elapsed = minf(player_special_duration, player_special_elapsed + delta)
	var impact_due := previous_elapsed < player_special_windup and player_special_elapsed >= player_special_windup
	if impact_due:
		_record_ai_special_phase("blue", "before_impact", true, previous_elapsed)
		if not defer_impact:
			_resolve_player_special_impact()
			_record_ai_special_phase("blue", "after_impact", true, previous_elapsed)
	if player_special_elapsed >= player_special_duration:
		player_special_pending = false
		special_flash = 0.0
	else:
		special_flash = player_special_duration - player_special_elapsed
	return impact_due


func _resolve_player_special_impact() -> void:
	if not player_special_pending:
		return
	_play_cue(_element_cast_cue_file(), -9.0)
	var special_color := _active_element_color()
	_spawn_burst(player.position + Vector2(player_facing * 55.0, -58.0), special_color, 22)
	var target := _nearest_enemy_combatant(_combatant_for_node(player), player.position)
	var target_hit := not target.is_empty() and player.position.distance_to(_combatant_position(target)) <= _special_range()
	var target_blocked := false
	if target_hit:
		_telemetry_add("blue_special_hits", 1)
		var class_data: Dictionary = _current_class_fusion() if class_fused else class_catalog[_current_fighter().class_id]
		var cost_multiplier := float(class_data.resource_cost_multiplier) if class_fused else 1.0
		var special_damage := float(_current_fighter().special_damage) * _class_attack_multiplier() * _active_element_power_multiplier() * _special_damage_multiplier() / cost_multiplier
		_damage_combatant(target, special_damage, 1.0, 0.16, "special", player.position)
		target_blocked = local_duel_mode and target.node == rival and rival_guarding and signf(player.position.x - rival.position.x) == rival_facing
		if not target_blocked:
			for status in _active_element_statuses():
				_apply_element_status_to_combatant(target, str(status))
		_spawn_burst(_combatant_position(target) + Vector2(0.0, -60.0), special_color.lightened(0.16), 17)
	_apply_class_specials(target_hit and not target_blocked, target)


func _element_cast_cue_file(element_id: String = "") -> String:
	if element_id.is_empty():
		element_id = str(_active_element_data().get("id", ""))
	var cue_file := "element_%s_cast.wav" % element_id
	return cue_file if ResourceLoader.exists("res://assets/audio/%s" % cue_file) else "element_cast.wav"


func _special_damage_multiplier() -> float:
	var multiplier := 1.0
	for mechanic in _active_class_mechanics():
		if str(mechanic.id) == "aiming_arc":
			multiplier *= float(mechanic.damage_multiplier)
	return multiplier


func _player_dash() -> void:
	if ended or player_hp <= 0.0 or player_hitstun_timer > 0.0 or dash_cd > 0.0 or player_attack_flash > 0.0 or special_flash > 0.0 or player_guarding or player_knockdown_timer > 0.0:
		return
	player_has_engaged = true
	dash_cd = 1.0
	dash_invulnerability_timer = 0.0
	player_dash_animation_timer = 0.18
	player_dash_animation_elapsed = 0.0
	var direction := Vector2(player_facing, 0.0)
	if player_input_direction.y < -0.1:
		direction.y -= 0.45
	if player_input_direction.y > 0.1:
		direction.y += 0.45
	player_dash_direction = direction.normalized()
	player_dash_move_pending = true
	var dodge_cue := "dodge_up.wav" if player_input_direction.y < -0.1 else "dodge_down.wav" if player_input_direction.y > 0.1 else "dodge_whoosh.wav"
	_play_cue(dodge_cue, -10.0)


func _tick_player_dash_animation(delta: float) -> void:
	if player_dash_animation_timer <= 0.0:
		return
	var previous_elapsed := player_dash_animation_elapsed
	player_dash_animation_elapsed = minf(0.18, player_dash_animation_elapsed + delta)
	if player_dash_move_pending and previous_elapsed < 0.04 and player_dash_animation_elapsed >= 0.04:
		player.position += player_dash_direction * 72.0
		player.position = Vector2(clampf(player.position.x, ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0), clampf(player.position.y, ARENA_RECT.position.y + 32.0, ARENA_RECT.end.y - 5.0))
		player_dash_move_pending = false
		dash_invulnerability_timer = float(combat_tuning.get("dash_invulnerability_duration", 0.22)) * _competitive_invulnerability_multiplier(_current_fighter())
		_spawn_burst(player.position + Vector2(0.0, -34.0), Color("#f4b080"), 7)
	if player_dash_animation_elapsed >= 0.18:
		player_dash_animation_timer = 0.0
		player_dash_move_pending = false
	else:
		player_dash_animation_timer = 0.18 - player_dash_animation_elapsed


func _cycle_player_creature() -> void:
	if tournament_active or competitive_trial_active or ended or player_attack_flash > 0.0 or player_dash_animation_timer > 0.0 or special_flash > 0.0 or player_guarding:
		return
	var health_ratio := player_hp / maxf(1.0, float(player_team[0].max_hp))
	player_species_index = (player_species_index + 1) % arena_roster.size()
	player_team[0].fighter_index = player_species_index
	player_team[0].id = str(arena_roster[player_species_index].id)
	player_team[0].max_hp = float(arena_roster[player_species_index].max_hp)
	player_hp = clampf(health_ratio * float(player_team[0].max_hp), 0.0, float(player_team[0].max_hp))
	get_node("/root/GameState").selected_creature_id = str(_current_fighter().id)
	class_fused = false
	element_fused = false
	player_is_evolved = false
	var fighter := _current_fighter()
	player.name = str(fighter.id)
	_update_player_appearance()


func _toggle_evolution_form() -> void:
	if tournament_active or competitive_trial_active or ended or player_attack_flash > 0.0 or player_dash_animation_timer > 0.0 or special_flash > 0.0 or player_guarding:
		return
	var fighter := _current_fighter()
	var evolution: Dictionary = evolution_catalog.get(str(fighter.evolution_id), {})
	if evolution.is_empty() or not ResourceLoader.exists(str(evolution.get("texture", ""))):
		return
	if profile_store.level_for(str(fighter.id)) < int(evolution.get("level", 100)):
		return
	player_is_evolved = not player_is_evolved
	_update_player_appearance()
	_play_cue("evolution_call.wav", -9.0)


func _update_player_appearance() -> void:
	var fighter := _current_fighter()
	if player_is_evolved:
		var evolution: Dictionary = evolution_catalog[str(fighter.evolution_id)]
		player_sprite.texture = load(str(evolution.texture))
		player_sprite.hframes = 1
		player_sprite.scale = Vector2.ONE * 0.24 * float(evolution.get("sprite_scale", 1.0))
		player_title_label.text = "%s  ·  EVOLVED" % str(evolution.name).to_upper()
	elif fighter.has("idle_animation"):
		player_sprite.texture = load(str(fighter.idle_animation))
		player_sprite.hframes = 4
		player_sprite.frame = 0
		var idle_scale := float(fighter.get("idle_scale", 0.24))
		player_sprite.scale = Vector2(idle_scale, idle_scale)
		player_title_label.text = str(fighter.title)
	else:
		player_sprite.texture = load(str(fighter.texture))
		player_sprite.hframes = 1
		player_sprite.scale = Vector2(0.24, 0.24)
		player_title_label.text = str(fighter.title)
	player_title_label.add_theme_color_override("font_color", _active_element_color())


func _damage_rival(amount: float, knockback: float, hitstun: float = 0.16, impact_kind: String = "light") -> void:
	if rival_hp <= 0.0:
		return
	if rival_dash_invulnerability_timer > 0.0:
		return
	if rival_special_pending and not ai_only_red_special_due_this_tick:
		_telemetry_add("red_special_interruptions", 1)
		rival_special_pending = false
		_record_ai_special_phase("red", "interrupted_by_blue_hit", true, rival_special_elapsed)
	if free_training_mode and training_dummy_recovery_timer > 0.0:
		return
	if rival_knockdown_timer > 0.0 or rival_recovery_invulnerability_timer > 0.0:
		return
	if not boss_challenge_mode and not free_training_mode:
		amount *= _class_defense_multiplier(_rival_class_stats_for_active_fighter())
	if boss_challenge_mode:
		amount *= 1.8 if boss_vulnerable_timer > 0.0 else 0.55
		if boss_telegraph_remaining > 0.0:
			boss_telegraph_remaining = 0.0
			boss_telegraph_pattern = ""
			boss_vulnerable_timer = 1.15
	if rival_status_timers.has("reveal"):
		amount *= 1.25
	if rival_status_timers.has("armor") or rival_status_timers.has("adaptive"):
		var defense_mechanic: Dictionary = class_catalog[str(arena_roster[int(rival_team[0].fighter_index)].class_id)].special_mechanic
		var reduction := float(defense_mechanic.get("damage_reduction", 0.25))
		if rival_status_timers.has("armor"):
			amount *= 1.0 - clampf(reduction, 0.0, 0.8)
		elif str(defense_mechanic.id) == "adaptive_hide":
			amount *= 1.0 - clampf(reduction, 0.0, 0.8)
	var player_is_guarded_side := signf(player.position.x - rival.position.x) == rival_facing
	var blocked := local_duel_mode and rival_guarding and player_is_guarded_side
	if blocked:
		amount *= 0.25
		hitstun = 0.04
		impact_kind = "blocked"
	var previous_hp := rival_hp
	rival_hp = maxf(0.0, rival_hp - amount)
	_telemetry_add("blue_damage", previous_hp - rival_hp)
	if boss_challenge_mode:
		var previous_boss_phase := boss_phase
		var boss_hp_ratio := rival_hp / maxf(1.0, float(rival_team[0].max_hp))
		boss_phase = 3 if boss_hp_ratio <= 0.35 else (2 if boss_hp_ratio <= 0.68 else 1)
		if boss_phase > previous_boss_phase:
			arena_music_player = get_node("/root/AudioSettings").play_music_track("res://assets/audio/music_rootback_awakening.wav", -9.0)
	if free_training_mode:
		training_damage_total += amount
	rival_hit_flash = 0.0 if blocked else 0.18
	rival_hit_elapsed = 0.0
	rival_hitstun_timer = maxf(rival_hitstun_timer, hitstun)
	_apply_hitstop(impact_kind)
	if boss_challenge_mode or free_training_mode:
		rival_stagger_meter = 0.0
	else:
		_add_stagger("rival", amount)
	if rival_attack_pending:
		rival_attack_pending = false
		rival_attack_flash = 0.0
		rival_attack_connected = false
	rival_combo_step = 0
	if blocked:
		rival_animation_state = FighterAnim.GUARD
		_spawn_burst(rival.position + Vector2(-rival_facing * 25.0, -55.0), Color("#bde9a5"), 4)
	_play_impact()
	if not blocked:
		rival.position.x = clampf(rival.position.x + player_facing * 18.0 * knockback, ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0)
	if free_training_mode and rival_hp <= 0.0:
		training_dummy_recovery_timer = 1.0
		rival_sprite.modulate = Color("#76787c")
	_evaluate_match_end()


func _player_ranged_attack() -> void:
	if not ai_only_mode or ended or player_hp <= 0.0 or player_projectile_cd > 0.0 or player_hitstun_timer > 0.0 or player_guarding:
		return
	var target := _nearest_enemy_combatant(_combatant_for_node(player), player.position)
	if target.is_empty():
		return
	player_projectile_cd = 2.1
	var element_data := _active_element_data()
	var damage := float(_current_fighter().base_damage) * 0.78 * _class_attack_multiplier() * _active_element_power_multiplier()
	_spawn_combat_projectile("blue", player.position, _combatant_position(target), damage, _active_element_statuses(), Color(str(element_data.color)))
	_telemetry_add("blue_projectile_starts", 1)


func _rival_ranged_attack() -> void:
	if not _uses_rival_profile_stats() or ended or rival_hp <= 0.0 or rival_projectile_cd > 0.0 or rival_hitstun_timer > 0.0:
		return
	var fighter: Dictionary = arena_roster[int(rival_team[0].fighter_index)]
	var target := _nearest_enemy_combatant(_combatant_for_node(rival), rival.position)
	if target.is_empty():
		return
	rival_projectile_cd = 2.1
	var element_data := _rival_element_data(fighter)
	var statuses: Array = element_data.status_effects if rival_element_fused else [str(element_data.status)]
	var element_power := float(element_data.power_multiplier) if rival_element_fused else 0.96 + float(element_data.power) * 0.01
	var damage := float(fighter.base_damage) * 0.78 * _class_attack_multiplier_for_fighter(fighter) * element_power
	_spawn_combat_projectile("red", rival.position, _combatant_position(target), damage, statuses, Color(str(element_data.color)))
	_telemetry_add("red_projectile_starts", 1)


func _spawn_combat_projectile(owner: String, origin: Vector2, target: Vector2, damage: float, statuses: Array, color: Color) -> void:
	var direction := (target - origin).normalized()
	if direction.is_zero_approx():
		direction = Vector2.RIGHT if owner == "blue" else Vector2.LEFT
	projectiles.append({"owner":owner, "position":origin + direction * 36.0, "velocity":direction * 470.0, "damage":damage, "life":1.0, "radius":15.0, "statuses":statuses.duplicate(), "color":color})


func _tick_projectiles(delta: float) -> void:
	for projectile_index in range(projectiles.size() - 1, -1, -1):
		var projectile: Dictionary = projectiles[projectile_index]
		var position: Vector2 = projectile.position + projectile.velocity * delta
		projectile.position = position
		projectile.life = float(projectile.life) - delta
		var owner_node: Node2D = player if str(projectile.owner) == "blue" else rival
		var target := _nearest_enemy_combatant(_combatant_for_node(owner_node), position)
		var hit := not target.is_empty() and absf(position.y - _combatant_position(target).y) <= 46.0 and position.distance_to(_combatant_position(target)) <= float(projectile.radius) + 26.0
		if hit:
			var is_blue := str(projectile.owner) == "blue"
			_telemetry_add("blue_projectile_hits" if is_blue else "red_projectile_hits", 1)
			_damage_combatant(target, float(projectile.damage), 0.45, 0.16, "special", owner_node.position)
			for status in projectile.statuses:
				if is_blue:
					_apply_element_status_to_combatant(target, str(status))
				elif target.node == player:
					_apply_rival_element_status(str(status))
			projectiles.remove_at(projectile_index)
		elif float(projectile.life) <= 0.0 or position.x < ARENA_RECT.position.x or position.x > ARENA_RECT.end.x:
			projectiles.remove_at(projectile_index)
		else:
			projectiles[projectile_index] = projectile


func _damage_player(amount: float, source_position: Vector2 = Vector2.INF, knockback: float = 0.0, source_hitstun: float = -1.0) -> void:
	if free_training_mode:
		return
	if player_hp <= 0.0:
		return
	if dash_invulnerability_timer > 0.0 or player_knockdown_timer > 0.0 or player_recovery_invulnerability_timer > 0.0:
		return
	amount *= _class_defense_multiplier(_current_class_stats())
	if player_special_pending and not ai_only_blue_special_due_this_tick:
		_telemetry_add("blue_special_interruptions", 1)
		player_special_pending = false
		special_flash = 0.0
		_record_ai_special_phase("blue", "interrupted_by_red_hit", true, player_special_elapsed)
	var source_is_rival := source_position == Vector2.INF or source_position == rival.position
	var rival_on_guarded_side := _is_rival_on_guarded_side() if source_is_rival else signf(source_position.x - player.position.x) == player_facing and absf(source_position.x - player.position.x) <= RIVAL_REACH * 1.5
	if player_guarding and rival_on_guarded_side:
		amount *= 0.25
	var impact_kind := "blocked" if player_guarding and rival_on_guarded_side else "light"
	if player_status_timers.has("armor"):
		amount *= 0.55
	if player_status_timers.has("adaptive"):
		for mechanic in _active_class_mechanics():
			if str(mechanic.id) == "adaptive_hide":
				amount *= 1.0 - float(mechanic.damage_reduction)
	if _has_class_mechanic("momentum_rush"):
		berserker_stacks = 0
	var previous_hp := player_hp
	player_hp = maxf(0.0, player_hp - amount)
	_telemetry_add("red_damage", previous_hp - player_hp)
	player_combo_step = 0
	player_attack_connected = false
	player_hit_flash = 0.18
	player_hit_elapsed = 0.0
	player_hitstun_timer = maxf(player_hitstun_timer, 0.04 if player_guarding and rival_on_guarded_side else (source_hitstun if source_hitstun >= 0.0 else 0.18))
	_apply_hitstop(impact_kind)
	_add_stagger("player", amount)
	if player_guarding and rival_on_guarded_side:
		player_hit_flash = 0.0
		player_animation_state = FighterAnim.GUARD
		_spawn_burst(player.position + Vector2(player_facing * 25.0, -55.0), Color("#bde9a5"), 4)
	if player_attack_pending:
		player_attack_pending = false
		player_attack_flash = 0.0
	if player_dash_move_pending:
		player_dash_move_pending = false
		player_dash_animation_timer = 0.0
		dash_invulnerability_timer = 0.0
	_play_impact()
	if source_position != Vector2.INF and knockback > 0.0:
		player.position.x = clampf(player.position.x + signf(player.position.x - source_position.x) * knockback * 18.0, ARENA_RECT.position.x + 25.0, ARENA_RECT.end.x - 25.0)
	_spawn_burst(player.position + Vector2(0.0, -50.0), Color("#f18b83"), 5)
	_evaluate_match_end()


func _play_impact() -> void:
	if combat_benchmark_fast_mode:
		return
	impact_player.play()


func _play_cue(file_name: String, volume_db: float = -8.0) -> void:
	if combat_benchmark_fast_mode:
		return
	get_node("/root/AudioSettings").play_cue("res://assets/audio/%s" % file_name, "SFX", volume_db)


func _finish_match(won: bool) -> void:
	ended = true
	_play_cue("victory_chime.wav" if won else "defeat_chime.wav", -8.0)
	var vocal_file := "vocal_%s.wav" % str(_current_fighter().id)
	_play_cue(vocal_file, -15.0)
	var result: Dictionary = {"earned":0}
	if not ai_only_mode and not local_duel_mode and not tournament_active and not competitive_trial_active:
		result = profile_store.record_match(str(_current_fighter().id), won, player_has_engaged)
	if boss_challenge_mode and won and not tournament_active:
		var boss_reward_amount := 350 if cooperative_boss_mode else 250
		var boss_reward: Dictionary = profile_store.grant_xp(str(_current_fighter().id), boss_reward_amount)
		result.earned = int(result.earned) + int(boss_reward.earned)
	if tournament_active:
		_record_tournament_result(won)
	_persist_match_telemetry(won)
	var result_title := ""
	if local_duel_mode:
		result_title = "PLAYER 1 WINS" if won else "PLAYER 2 WINS"
	elif ai_only_mode:
		result_title = "BLUE AI WINS" if won else "RED AI WINS"
	elif competitive_trial_active:
		result_title = "COMPETITIVE TRIAL WON" if won else "COMPETITIVE TRIAL LOST"
	elif boss_challenge_mode:
		result_title = "CROWNED ROOTBACK DEFEATED" if won else "ROOTBACK WINS"
	elif survival_mode:
		result_title = "SURVIVED %d WAVES" % (survival_wave_index if survival_minigame_completed else maxi(0, survival_wave_index - 1))
	elif free_for_all_mode:
		result_title = "YOU WIN" if won else "ELIMINATED"
	elif casual_arena_mode:
		result_title = "CASUAL MATCH WON" if won else "CASUAL MATCH LOST"
	elif free_arena_mode:
		result_title = "FREE ARENA WON" if won else "FREE ARENA LOST"
	else:
		result_title = "EMBER WINS THE BOUT" if won else "BRAMBLEBACK TAKES THE ROUND"
	if tournament_active:
		message_label.text = result_title + "\nTOURNAMENT RESULT SAVED · PRESS ENTER FOR NEXT MATCH"
	elif competitive_trial_active:
		message_label.text = result_title + "\nBorrowed normalized loadout · no XP or profile rewards"
		competitive_trial_button.text = "EXIT TRIAL"
		competitive_trial_button.disabled = false
	elif local_duel_mode:
		message_label.text = result_title + "\nLocal two-player exhibition · no profile XP · press ENTER to rematch"
	elif ai_only_mode:
		message_label.text = result_title + "\nAI exhibition · no profile rewards"
	else:
		message_label.text = result_title + "  ·  +%d XP\nPress ENTER to rematch" % int(result.earned)
	message_label.visible = true
	if is_instance_valid(arena_ruleset_option):
		arena_ruleset_option.disabled = tournament_active or competitive_trial_active or local_duel_mode


func _reset_match() -> void:
	match_telemetry = {
		"ticks": 0,
		"blue_attack_starts": 0,
		"blue_hits": 0,
		"blue_guard_ticks": 0,
		"blue_special_starts": 0,
		"blue_special_hits": 0,
		"blue_special_interruptions": 0,
		"blue_special_energy_spent": 0.0,
		"blue_projectile_starts": 0,
		"blue_projectile_hits": 0,
		"blue_damage": 0.0,
		"blue_healing": 0.0,
		"blue_support_actions": 0,
		"red_attack_starts": 0,
		"red_hits": 0,
		"red_special_starts": 0,
		"red_special_hits": 0,
		"red_special_interruptions": 0,
		"red_special_energy_spent": 0.0,
		"red_projectile_starts": 0,
		"red_projectile_hits": 0,
		"red_damage": 0.0,
		"red_healing": 0.0,
		"red_support_actions": 0
	}
	player_hp = float(player_team[0].max_hp)
	player_energy = _maximum_energy_for_team("blue")
	rival_hp = float(rival_team[0].max_hp) if not rival_team.is_empty() else 100.0
	rival_energy = _maximum_energy_for_team("red")
	player_has_engaged = false
	if not rival_team.is_empty():
		rival_team[0].engaged = false
	berserker_stacks = 0
	rival_berserker_stacks = 0
	rival_status_timers.clear()
	player_status_timers.clear()
	rival_burn_tick = 0.0
	player_burn_tick = 0.0
	player.position = Vector2(190.0, 270.0)
	rival.position = Vector2(475.0, 294.0) if boss_challenge_mode else Vector2(470.0, 270.0)
	for combatant in player_team + rival_team:
		var node: Node2D = combatant.node
		node.position = combatant.spawn_position
		if bool(combatant.primary):
			continue
		combatant.hp = float(combatant.max_hp)
		combatant.attack_cooldown = 0.6
		combatant.attack_windup = 0.0
		combatant.hitstun = 0.0
		combatant.knockdown = 0.0
		combatant.recovery_invulnerability = 0.0
		combatant.animation_time = 0.0
		combatant.status_timers.clear()
		combatant.burn_tick = 0.0
		var sprite: Sprite2D = combatant.sprite
		sprite.position = Vector2(0.0, -52.0)
		sprite.rotation = 0.0
		combatant.facing = float(combatant.initial_facing)
		sprite.flip_h = float(combatant.facing) < 0.0
		sprite.modulate = Color.WHITE
	player_attack_cd = 0.0
	rival_attack_cd = 0.0
	player_projectile_cd = 0.0
	rival_projectile_cd = 0.0
	projectiles.clear()
	player_attack_flash = 0.0
	rival_attack_flash = 0.0
	player_attack_elapsed = 0.0
	rival_attack_elapsed = 0.0
	player_attack_duration = 0.0
	rival_attack_duration = 0.0
	player_attack_pending = false
	rival_attack_pending = false
	player_attack_resolved = false
	player_attack_connected = false
	player_attack_heavy = false
	player_attack_windup = 0.0
	player_attack_impact = 0.0
	player_attack_vertical_direction = 0
	player_attack_damage_scale = 1.0
	player_combo_step = 0
	rival_attack_connected = false
	rival_attack_damage_scale = 1.0
	rival_combo_step = 0
	if not rival_team.is_empty():
		rival_team[0].attack_heavy = false
		rival_team[0].attack_vertical_direction = 0
	player_guarding = false
	rival_guarding = false
	rival_input_direction = Vector2.ZERO
	rival_dash_invulnerability_timer = 0.0
	rival_combat_commands.clear()
	hitstop_ticks_remaining = 0
	player_stagger_meter = 0.0
	rival_stagger_meter = 0.0
	player_knockdown_timer = 0.0
	rival_knockdown_timer = 0.0
	player_recovery_invulnerability_timer = 0.0
	rival_recovery_invulnerability_timer = 0.0
	player_hitstun_timer = 0.0
	rival_hitstun_timer = 0.0
	player_special_elapsed = 0.0
	player_special_duration = 0.0
	player_special_windup = 0.0
	player_special_impact = 0.0
	player_special_pending = false
	special_flash = 0.0
	rival_special_cd = 0.0
	rival_special_elapsed = 0.0
	rival_special_duration = 0.0
	rival_special_pending = false
	rival_attack_resolved = false
	player_hit_flash = 0.0
	rival_hit_flash = 0.0
	player_hit_elapsed = 0.0
	rival_hit_elapsed = 0.0
	player_animation_state = FighterAnim.IDLE
	rival_animation_state = FighterAnim.IDLE
	player_animation_time = 0.0
	rival_animation_time = 0.0
	player_facing = 1.0
	rival_facing = -1.0
	dash_cd = 0.0
	dash_invulnerability_timer = 0.0
	player_dash_animation_timer = 0.0
	player_dash_animation_elapsed = 0.0
	player_dash_direction = Vector2.ZERO
	player_dash_move_pending = false
	player_input_direction = Vector2.ZERO
	player_run_requested = false
	player_is_moving = false
	player_is_running = false
	player_air_height = 0.0
	player_jump_velocity = 0.0
	player_jump_gravity = 920.0
	player_landing_timer = 0.0
	counter_window_timer = 0.0
	counter_attack_flash = 0.0
	guard_input_held = false
	combat_commands.clear()
	special_cd = 0.0
	class_fused = false
	element_fused = false
	rival_class_fused = false
	rival_element_fused = false
	player_is_evolved = false
	_update_player_appearance()
	ended = false
	message_label.visible = false
	if survival_mode:
		_spawn_survival_wave(1)
	if boss_challenge_mode:
		boss_phase = 1
		boss_attack_cycle = 0
		boss_attack_cooldown = 0.8
		boss_telegraph_remaining = 0.0
		boss_telegraph_pattern = ""
		boss_vulnerable_timer = 0.0


func _telemetry_add(metric: String, amount: float) -> void:
	if match_telemetry.is_empty():
		return
	match_telemetry[metric] = float(match_telemetry.get(metric, 0.0)) + amount
	if amount == int(amount):
		match_telemetry[metric] = int(match_telemetry[metric])


func _persist_match_telemetry(blue_won: bool) -> void:
	if not telemetry_enabled:
		return
	var blue_fighter: Dictionary = _current_fighter()
	var red_fighter: Dictionary = arena_roster[int(rival_team[0].fighter_index)] if not rival_team.is_empty() else {}
	var record := {
		"schema_version": 1,
		"simulation": "fixed_60_hz",
		"mode": _arena_mode_label(),
		"blue_creature": str(player_team[0].id),
		"red_creature": str(rival_team[0].id),
		"blue_ai_style": str(ai_blue_agent.style_id) if ai_only_mode and ai_blue_agent != null else "",
		"red_ai_style": str(ai_red_agent.style_id) if ai_only_mode and ai_red_agent != null else "",
		"blue_class_id": str(blue_fighter.class_id),
		"red_class_id": str(red_fighter.get("class_id", "")),
		"blue_element_id": str(blue_fighter.element_id),
		"red_element_id": str(red_fighter.get("element_id", "")),
		"blue_class_fusion_id": str(_current_class_fusion().id) if class_fused else "",
		"red_class_fusion_id": str(_rival_class_fusion(red_fighter).id) if rival_class_fused else "",
		"blue_element_fusion_id": str(_current_element_fusion().id) if element_fused else "",
		"red_element_fusion_id": str(_rival_element_data(red_fighter).id) if rival_element_fused else "",
		"winner": "blue" if blue_won else "red",
		"duration_seconds": _quantize_sim_value(float(match_telemetry.get("ticks", 0)) * COMBAT_TICK_DELTA),
		"metrics": match_telemetry.duplicate(true)
	}
	var absolute_path := ProjectSettings.globalize_path(telemetry_path)
	var telemetry_dir := absolute_path.get_base_dir()
	if not DirAccess.dir_exists_absolute(telemetry_dir):
		DirAccess.make_dir_recursive_absolute(telemetry_dir)
	var file := FileAccess.open(telemetry_path, FileAccess.READ_WRITE)
	if file == null:
		file = FileAccess.open(telemetry_path, FileAccess.WRITE)
	if file == null:
		push_warning("Match telemetry could not be written: %s" % telemetry_path)
		return
	file.seek_end()
	file.store_line(JSON.stringify(record))
	file.close()


func _spawn_burst(origin: Vector2, color: Color, count: int) -> void:
	if combat_benchmark_fast_mode:
		return
	for i in count:
		var angle := TAU * float(i) / float(count) + randf_range(-0.2, 0.2)
		var speed := randf_range(26.0, 95.0)
		particles.append({"p": origin, "v": Vector2.RIGHT.rotated(angle) * speed, "life": randf_range(0.18, 0.42), "max": 0.42, "c": color, "s": randf_range(1.5, 3.8)})


func _update_particles(delta: float) -> void:
	for i in range(particles.size() - 1, -1, -1):
		var particle: Dictionary = particles[i]
		particle.p += particle.v * delta
		particle.v *= 0.91
		particle.life -= delta
		if particle.life <= 0.0:
			particles.remove_at(i)
		else:
			particles[i] = particle


func _special_hud_status() -> String:
	if not _can_afford_special("blue"):
		return "NEED ENERGY"
	return "READY" if special_cd <= 0.0 else "%.1fs" % special_cd


func _update_hud() -> void:
	if combat_benchmark_fast_mode:
		return
	if not is_instance_valid(player_bar):
		return
	var player_team_hp := _team_total_health(player_team)
	var rival_team_hp := _team_total_health(rival_team)
	player_bar.size.x = 260.0 * player_team_hp / maxf(1.0, _team_max_health(player_team))
	rival_bar.size.x = 260.0 * rival_team_hp / maxf(1.0, _team_max_health(rival_team))
	player_hp_label.text = "%03d / %03d" % [int(player_team_hp), int(_team_max_health(player_team))]
	rival_hp_label.text = "%03d / %03d" % [int(rival_team_hp), int(_team_max_health(rival_team))]
	player_title_label.text = "BLUE AI" if ai_only_mode else ("SURVIVOR" if survival_mode else ("YOU + AI" if cooperative_boss_mode else ("YOU" if free_for_all_mode or boss_challenge_mode or free_training_mode else _team_title(player_team))))
	rival_team_label.text = "TRAINING DUMMY" if free_training_mode else ("CROWNED ROOTBACK · PHASE %d" % boss_phase if boss_challenge_mode else ("WAVE %02d · %d ENEMIES" % [survival_wave_index, _active_combatants(rival_team).size()] if survival_mode else ("RIVALS · %d / 7" % maxi(0, _active_combatants(all_combatants).size() - 1) if free_for_all_mode else _team_title(rival_team))))
	var dense_team_layout := arena_team_size > 2 or free_for_all_mode or survival_mode or boss_challenge_mode or free_training_mode or ai_only_mode
	loadout_label.position.y = 90.0 if dense_team_layout else 279.0
	loadout_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if dense_team_layout else HORIZONTAL_ALIGNMENT_CENTER
	cooldown_label.position.y = 300.0
	cooldown_label.visible = not dense_team_layout
	if progress_label != null:
		var progress: Dictionary = profile_store.get_progress(str(_current_fighter().id))
		var level := int(progress.level)
		var evolution: Dictionary = evolution_catalog.get(str(_current_fighter().evolution_id), {})
		var required_level := int(evolution.get("level", 10))
		var xp_text := "MAX LEVEL" if level >= ProfileStoreScript.MAX_LEVEL else "XP %d / %d" % [int(progress.xp_current), profile_store.xp_to_next(level)]
		progress_label.text = "LEVEL %02d  ·  %s  ·  EVOLUTION AT LEVEL %02d" % [level, xp_text, required_level]
	var fusion_text := "%s%s  ·  %s%s" % ["[F] " if class_fused else "", _active_class_name(), "[G] " if element_fused else "", _active_element_name()]
	if loadout_label != null:
		loadout_label.text = fusion_text
		loadout_label.add_theme_color_override("font_color", _active_element_color())
		cooldown_label.text = "ENERGY %03d / %03d      DASH %s      ELEMENT BURST %s" % [int(player_energy), int(_maximum_energy_for_team("blue")), "READY" if dash_cd <= 0.0 else "%.1fs" % dash_cd, _special_hud_status()]
	if dense_team_layout:
		loadout_label.text = "%s  ·  ENERGY %d/%d  ·  DASH %s  ·  BURST %s" % [fusion_text, int(player_energy), int(_maximum_energy_for_team("blue")), "READY" if dash_cd <= 0.0 else "%.1fs" % dash_cd, _special_hud_status()]
	var mode_button := ui.get_node_or_null("ArenaModeButton") as Button
	if mode_button != null:
		mode_button.text = _arena_mode_label()
	if is_instance_valid(boss_warning_label):
		boss_warning_label.visible = not tournament_active and ((boss_challenge_mode and boss_telegraph_remaining > 0.0) or free_training_mode)
		if free_training_mode:
			var dummy_state := "RESET %.1fs" % training_dummy_recovery_timer if training_dummy_recovery_timer > 0.0 else "ENTER RESET"
			boss_warning_label.text = "DAMAGE %04d  ·  BEST COMBO %02d  ·  %s" % [int(training_damage_total), training_best_combo, dummy_state]
		elif boss_warning_label.visible:
			boss_warning_label.text = "%s  ·  DODGE OR INTERRUPT" % boss_telegraph_pattern
	if is_instance_valid(tournament_status_label):
		tournament_status_label.visible = not tournament_status_label.text.is_empty()
	if combo_label != null:
		combo_label.visible = player_combo_step > 0 and player_attack_flash > 0.0
		combo_label.text = "%d HIT COMBO  ·  %d%%" % [player_combo_step + 1, int(player_attack_damage_scale * 100.0)]
		combo_label.position = player.position + Vector2(-75.0, -120.0)


func _draw() -> void:
	_draw_arena()
	for projectile in projectiles:
		var projectile_position: Vector2 = projectile.position
		var projectile_color: Color = projectile.color
		draw_circle(projectile_position, float(projectile.radius) + 3.0, Color(projectile_color, 0.3))
		draw_circle(projectile_position, float(projectile.radius), projectile_color.lightened(0.12))
		draw_arc(projectile_position, float(projectile.radius) + 5.0, 0.0, TAU, 24, projectile_color.lightened(0.4), 2.0, true)
	if player != null and rival != null:
		var shadow_scale := clampf(1.0 - player_air_height / 190.0, 0.42, 1.0)
		draw_set_transform(player.position + Vector2(0.0, -1.0), 0.0, Vector2(1.45 * shadow_scale, 0.34 * shadow_scale))
		draw_circle(Vector2.ZERO, 26.0, Color(0.0, 0.02, 0.04, 0.33 * shadow_scale))
		draw_set_transform(rival.position + Vector2(0.0, -1.0), 0.0, Vector2(1.5, 0.33))
		draw_circle(Vector2.ZERO, 27.0, Color(0.0, 0.02, 0.04, 0.35))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if boss_challenge_mode and boss_telegraph_remaining > 0.0:
			var telegraph_progress := 1.0 - boss_telegraph_remaining / (0.7 if boss_phase >= 3 else 0.92)
			var warning_color := Color("#f4c76e", 0.2 + 0.32 * telegraph_progress)
			if boss_telegraph_pattern == "MOSS QUAKE":
				draw_circle(rival.position, 116.0, warning_color)
				draw_arc(rival.position, 116.0 * (0.65 + 0.35 * telegraph_progress), 0.0, TAU, 48, Color("#ffe09b"), 3.0, true)
			else:
				var sweep_left := rival.position.x if rival_facing < 0.0 else rival.position.x - 184.0
				draw_rect(Rect2(sweep_left, rival.position.y - 50.0, 184.0, 100.0), warning_color)
				draw_rect(Rect2(sweep_left, rival.position.y - 50.0, 184.0, 100.0), Color("#ffe09b"), false, 3.0)
		if boss_challenge_mode and boss_vulnerable_timer > 0.0:
			draw_arc(rival.position + Vector2(0.0, -78.0), 58.0, 0.0, TAU, 32, Color("#b8f0ba", 0.9), 3.0, true)
		if free_for_all_mode:
			draw_set_transform(player.position + Vector2(0.0, -2.0), 0.0, Vector2(1.45, 0.42))
			draw_arc(Vector2.ZERO, 30.0, 0.0, TAU, 32, Color("#8deaff", 0.9), 2.5, true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var player_attack_profile: Dictionary = _current_fighter().attack_profile
		if player_attack_flash > 0.0 and player_attack_elapsed >= (player_attack_windup if player_attack_heavy else float(player_attack_profile.windup)) and player_attack_elapsed <= ((player_attack_windup + player_attack_impact) if player_attack_heavy else float(player_attack_profile.windup + player_attack_profile.impact)):
			var direction := player_facing
			var arc_start := -1.05
			var arc_end := 1.05
			if player_attack_vertical_direction < 0:
				arc_start = -1.9
				arc_end = -0.2
			elif player_attack_vertical_direction > 0:
				arc_start = 0.2
				arc_end = 1.9
			draw_arc(player.position + Vector2(direction * 39.0, -60.0 - player_air_height + player_attack_vertical_direction * 24.0), 42.0 if not player_attack_heavy else 50.0, arc_start, arc_end, 16, Color("#ffe0a6") if not player_attack_heavy else Color("#fff0be"), 4.0 if not player_attack_heavy else 6.0, true)
		if counter_attack_flash > 0.0:
			draw_arc(player.position + Vector2(player_facing * 25.0, -57.0), 48.0, -1.0 if player_facing > 0.0 else 2.15, 1.0 if player_facing > 0.0 else 4.15, 20, Color("#a9e8ff"), 5.0, true)
		if player_recovery_invulnerability_timer > 0.0:
			var recover_progress := 1.0 - player_recovery_invulnerability_timer / float(combat_tuning.knockdown.recovery_invulnerability)
			draw_arc(player.position + Vector2(0.0, -58.0), 38.0 + 5.0 * recover_progress, 0.0, TAU, 32, Color("#9eeaff", 0.78), 3.0, true)
		if rival_recovery_invulnerability_timer > 0.0:
			var recover_progress := 1.0 - rival_recovery_invulnerability_timer / float(combat_tuning.knockdown.recovery_invulnerability)
			draw_arc(rival.position + Vector2(0.0, -52.0), 38.0 + 5.0 * recover_progress, 0.0, TAU, 32, Color("#9eeaff", 0.78), 3.0, true)
		if player_guarding:
			draw_arc(player.position + Vector2(player_facing * 22.0, -58.0), 46.0, -0.95 if player_facing > 0.0 else 2.2, 0.95 if player_facing > 0.0 else 4.1, 16, Color("#bde9a5"), 4.0, true)
		var rival_attack_profile: Dictionary = arena_roster[1].attack_profile
		if rival_attack_flash > 0.0 and rival_attack_elapsed >= float(rival_attack_profile.windup) and rival_attack_elapsed <= float(rival_attack_profile.windup + rival_attack_profile.impact):
			draw_arc(rival.position + Vector2(-15.0, -60.0), 35.0, 1.5, 4.6, 14, Color("#a4d78c"), 3.0, true)
		if special_flash > 0.0:
			var special_origin := player.position + Vector2(player_facing * 47.0, -58.0)
			if player_special_elapsed < player_special_windup:
				var charge := player_special_elapsed / maxf(player_special_windup, 0.001)
				var charge_color := _active_element_color()
				charge_color.a = 0.45 + charge * 0.5
				draw_arc(special_origin, 14.0 + charge * 10.0, 0.0, TAU * charge, 24, charge_color, 3.0, true)
				draw_arc(special_origin, 22.0 + charge * 5.0, PI, PI + TAU * charge, 24, charge_color.lightened(0.2), 2.0, true)
			elif player_special_elapsed < player_special_windup + player_special_impact:
				draw_arc(special_origin, 44.0, 0.0, TAU, 32, Color(_active_element_color(), 0.9), 4.0, true)
				draw_arc(special_origin, 66.0, 0.0, TAU, 32, Color(_active_element_color(), 0.95), 6.0, true)
			else:
				var settle := (player_special_elapsed - player_special_windup - player_special_impact) / maxf(player_special_duration - player_special_windup - player_special_impact, 0.001)
				var afterglow := Color(_active_element_color(), 0.6 * (1.0 - settle))
				draw_arc(special_origin, 66.0 + settle * 26.0, -1.15, 1.15, 24, afterglow, 4.0, true)
	for particle in particles:
		var color: Color = particle.c
		color.a = clampf(particle.life / particle.max, 0.0, 1.0)
		draw_rect(Rect2(particle.p, Vector2.ONE * particle.s), color)


func _draw_arena() -> void:
	draw_rect(Rect2(0.0, 0.0, 640.0, 360.0), Color("#152337"))
	draw_rect(Rect2(0.0, 0.0, 640.0, 131.0), Color("#202a46"))
	draw_circle(Vector2(516.0, 86.0), 53.0, Color("#d98d70"))
	draw_circle(Vector2(516.0, 86.0), 43.0, Color("#f1bd83"))
	# Layered, original ridge silhouettes establish scale without obscuring fighters.
	draw_colored_polygon(PackedVector2Array([Vector2(0, 165), Vector2(55, 96), Vector2(103, 141), Vector2(165, 75), Vector2(226, 146), Vector2(296, 101), Vector2(369, 160), Vector2(443, 88), Vector2(520, 147), Vector2(585, 101), Vector2(640, 149), Vector2(640, 218), Vector2(0, 218)]), Color("#344159"))
	draw_colored_polygon(PackedVector2Array([Vector2(0, 187), Vector2(76, 135), Vector2(137, 174), Vector2(214, 125), Vector2(297, 184), Vector2(389, 132), Vector2(470, 182), Vector2(555, 129), Vector2(640, 176), Vector2(640, 225), Vector2(0, 225)]), Color("#455368"))
	# A weathered rootstone colonnade frames the bout.
	for x in [31.0, 82.0, 558.0, 609.0]:
		draw_rect(Rect2(x, 102.0, 14.0, 96.0), Color("#766d72"))
		draw_rect(Rect2(x - 5.0, 99.0, 24.0, 7.0), Color("#a48a7c"))
		draw_rect(Rect2(x - 3.0, 191.0, 20.0, 6.0), Color("#574f60"))
	# Arena floor: layered stone, seams and moss accents.
	draw_rect(Rect2(0.0, 198.0, 640.0, 162.0), Color("#35404d"))
	draw_rect(Rect2(0.0, 211.0, 640.0, 149.0), Color("#4a5056"))
	draw_rect(Rect2(0.0, 215.0, 640.0, 4.0), Color("#82917d"))
	for i in range(9):
		var x := float(i * 83 - 16)
		draw_line(Vector2(x, 222.0), Vector2(x + 18.0, 360.0), Color("#3d454e"), 2.0)
	for y in [258.0, 303.0, 345.0]:
		draw_line(Vector2(0.0, y), Vector2(640.0, y + 1.0), Color("#3e454c"), 2.0)
	# Small bioluminescent growths keep the scene alive while preserving contrast.
	for i in range(13):
		var x := float((i * 71 + 29) % 640)
		var y := float(226 + (i * 37) % 120)
		draw_rect(Rect2(x, y, 3.0, 2.0), Color("#93b38a" if i % 2 == 0 else "#8ea9c0"))
	for i in range(9):
		var x := float((i * 79 + 17) % 640)
		var y := float((i * 43 + 18) % 122)
		draw_circle(Vector2(x, y), 1.4, Color(0.81, 0.86, 1.0, 0.35 + 0.2 * sin(elapsed * 2.0 + i)))
