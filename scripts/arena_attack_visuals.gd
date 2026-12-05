extends Node
"""Presentation-only attack frame adapter; it never writes combat state."""

const EMBER_FOX_BITE_STRIP: Texture2D = preload("res://assets/art/animation_sources/ember-fox-bite-attack-strip-v1.png")
const SPECIES_ATTACK_STRIPS: Dictionary = {
	"ember_fox": EMBER_FOX_BITE_STRIP,
	"moss_badger": preload("res://assets/art/animation_sources/moss-badger-shoulder-ram-strip-v1.png"),
	"river_otter": preload("res://assets/art/animation_sources/river-otter-water-tail-sweep-strip-v1.png"),
	"amber_beetle": preload("res://assets/art/animation_sources/amber-beetle-horn-thrust-strip-v1.png"),
}
const SPECIES_SPECIAL_STRIPS: Dictionary = {
	"ember_fox": preload("res://assets/art/animation_sources/ember-fox-fireburst-special-strip-v1.png"),
	"moss_badger": preload("res://assets/art/animation_sources/moss-badger-rootwave-special-strip-v1.png"),
	"river_otter": preload("res://assets/art/animation_sources/river-otter-water-ring-special-strip-v1.png"),
	"amber_beetle": preload("res://assets/art/animation_sources/amber-beetle-amber-pulse-special-strip-v1.png"),
}
const SPECIES_HIT_STRIPS: Dictionary = {
	"ember_fox": preload("res://assets/art/animation_sources/ember-fox-hit-reaction-strip-v1.png"),
	"moss_badger": preload("res://assets/art/animation_sources/moss-badger-hit-reaction-strip-v1.png"),
	"river_otter": preload("res://assets/art/animation_sources/river-otter-hit-reaction-strip-v1.png"),
	"amber_beetle": preload("res://assets/art/animation_sources/amber-beetle-hit-reaction-strip-v1.png"),
}
const SPECIES_GUARD_POSES: Dictionary = {
	"ember_fox": {"lead":-2.5, "lift":1.0, "squash_x":1.035, "squash_y":0.94, "tilt":-0.045},
	"moss_badger": {"lead":-1.0, "lift":3.0, "squash_x":1.055, "squash_y":0.91, "tilt":-0.018},
	"river_otter": {"lead":-3.0, "lift":-1.0, "squash_x":0.97, "squash_y":1.035, "tilt":0.038},
	"amber_beetle": {"lead":0.0, "lift":2.0, "squash_x":1.025, "squash_y":0.945, "tilt":-0.012},
}
const SPECIES_DODGE_POSES: Dictionary = {
	"ember_fox": {"stretch_x":1.105, "stretch_y":0.91, "tilt":0.055},
	"moss_badger": {"stretch_x":1.035, "stretch_y":0.965, "tilt":0.018},
	"river_otter": {"stretch_x":1.085, "stretch_y":0.925, "tilt":0.075},
	"amber_beetle": {"stretch_x":1.055, "stretch_y":0.94, "tilt":0.012},
}
const SPECIES_HEAVY_ATTACK_POSES: Dictionary = {
	"ember_fox": {"anticipation_x":-5.0, "anticipation_y":4.0, "drive_x":12.0, "drive_y":-5.0, "recovery_x":4.0, "recovery_y":2.0, "scale_x":1.075, "scale_y":0.93, "tilt":0.085},
	"moss_badger": {"anticipation_x":-2.0, "anticipation_y":6.0, "drive_x":8.0, "drive_y":-2.0, "recovery_x":2.0, "recovery_y":3.0, "scale_x":1.095, "scale_y":0.9, "tilt":0.028},
	"river_otter": {"anticipation_x":-6.0, "anticipation_y":1.0, "drive_x":10.0, "drive_y":-7.0, "recovery_x":5.0, "recovery_y":0.0, "scale_x":1.045, "scale_y":0.96, "tilt":0.105},
	"amber_beetle": {"anticipation_x":-1.0, "anticipation_y":3.0, "drive_x":14.0, "drive_y":-1.0, "recovery_x":1.0, "recovery_y":1.0, "scale_x":1.11, "scale_y":0.92, "tilt":0.018},
}
const SPECIES_AIRBORNE_POSES: Dictionary = {
	"ember_fox": {"jump_x":1.035, "jump_y":0.965, "jump_tilt":-0.055, "fall_x":1.04, "fall_y":0.955, "fall_tilt":0.08, "land_x":1.055, "land_y":0.91},
	"moss_badger": {"jump_x":1.02, "jump_y":0.97, "jump_tilt":-0.025, "fall_x":1.025, "fall_y":0.96, "fall_tilt":0.035, "land_x":1.075, "land_y":0.88},
	"river_otter": {"jump_x":0.985, "jump_y":1.045, "jump_tilt":-0.075, "fall_x":1.075, "fall_y":0.925, "fall_tilt":0.11, "land_x":1.04, "land_y":0.94},
	"amber_beetle": {"jump_x":1.04, "jump_y":0.95, "jump_tilt":-0.012, "fall_x":1.015, "fall_y":0.975, "fall_tilt":0.018, "land_x":1.09, "land_y":0.9},
}

var _overridden_sprite_ids: Dictionary = {}


func _process(_delta: float) -> void:
	var arena := get_parent()
	if arena == null or arena.arena_roster.is_empty():
		return
	var player_fighter: Dictionary = arena._current_fighter()
	var rival_fighter: Dictionary = arena.arena_roster[int(arena.rival_team[0].get("fighter_index", 1))]
	_apply_combat_strip(
		arena.player_sprite,
		player_fighter,
		float(arena.player_attack_flash) > 0.0,
		float(arena.player_attack_elapsed),
		float(arena.player_attack_windup),
		float(arena.player_attack_impact),
		bool(arena.player_special_pending),
		float(arena.player_special_elapsed),
		float(arena.player_special_windup),
		float(arena.player_special_impact),
		float(arena.player_hit_flash) > 0.0,
		float(arena.player_hit_elapsed),
		0.18
	)
	_apply_guard_dodge_pose(
		arena.player_sprite,
		player_fighter,
		bool(arena.player_guarding),
		float(arena.player_dash_animation_timer),
		float(arena.player_dash_animation_elapsed),
		float(arena.player_facing),
		float(arena.player_attack_flash) > 0.0 or bool(arena.player_special_pending) or float(arena.player_hit_flash) > 0.0
	)
	_apply_heavy_attack_pose(
		arena.player_sprite,
		player_fighter,
		bool(arena.player_attack_heavy),
		float(arena.player_attack_flash),
		float(arena.player_attack_elapsed),
		float(arena.player_attack_duration),
		float(arena.player_attack_windup),
		float(arena.player_attack_impact),
		float(arena.player_facing),
		float(arena.player_hit_flash) > 0.0 or bool(arena.player_special_pending)
	)
	_apply_airborne_pose(
		arena.player_sprite,
		player_fighter,
		float(arena.player_air_height),
		float(arena.player_jump_velocity),
		float(arena.player_landing_timer),
		float(arena.player_facing),
		float(arena.player_hit_flash) > 0.0 or float(arena.player_attack_flash) > 0.0 or bool(arena.player_special_pending)
	)
	_apply_combat_strip(
		arena.rival_sprite,
		rival_fighter,
		float(arena.rival_attack_flash) > 0.0,
		float(arena.rival_attack_elapsed),
		float(rival_fighter.get("attack_profile", {}).get("windup", 0.12)),
		float(rival_fighter.get("attack_profile", {}).get("impact", 0.08)),
		bool(arena.rival_special_pending),
		float(arena.rival_special_elapsed),
		0.24,
		0.09,
		float(arena.rival_hit_flash) > 0.0,
		float(arena.rival_hit_elapsed),
		0.18
	)
	var rival_dash_remaining := float(arena.rival_team[0].get("dash_animation_remaining", 0.0)) if not arena.rival_team.is_empty() else 0.0
	var rival_dash_elapsed := float(arena.rival_team[0].get("dash_elapsed", 0.0)) if not arena.rival_team.is_empty() else 0.0
	_apply_guard_dodge_pose(
		arena.rival_sprite,
		rival_fighter,
		bool(arena.rival_guarding),
		rival_dash_remaining,
		rival_dash_elapsed,
		float(arena.rival_facing),
		float(arena.rival_attack_flash) > 0.0 or bool(arena.rival_special_pending) or float(arena.rival_hit_flash) > 0.0
	)
	var rival_heavy := bool(arena.rival_team[0].get("attack_heavy", false)) if not arena.rival_team.is_empty() else false
	var rival_attack_duration := float(arena.rival_team[0].get("attack_duration", 0.0)) if not arena.rival_team.is_empty() else 0.0
	var rival_profile: Dictionary = rival_fighter.get("attack_profile", {})
	var rival_attack_windup := float(rival_profile.get("windup", 0.12)) + (0.12 if rival_heavy else 0.0)
	var rival_attack_impact := float(rival_profile.get("impact", 0.08))
	_apply_heavy_attack_pose(
		arena.rival_sprite,
		rival_fighter,
		rival_heavy,
		float(arena.rival_attack_flash),
		float(arena.rival_attack_elapsed),
		rival_attack_duration,
		rival_attack_windup,
		rival_attack_impact,
		float(arena.rival_facing),
		float(arena.rival_hit_flash) > 0.0 or bool(arena.rival_special_pending)
	)


func _apply_guard_dodge_pose(sprite: Sprite2D, fighter: Dictionary, guarding: bool, dash_remaining: float, dash_elapsed: float, facing: float, higher_priority_action: bool) -> void:
	if sprite == null or higher_priority_action:
		return
	var species_id := str(fighter.get("id", ""))
	if guarding:
		var guard_pose: Dictionary = SPECIES_GUARD_POSES.get(species_id, {})
		if guard_pose.is_empty():
			return
		sprite.position += Vector2(facing * float(guard_pose.lead), float(guard_pose.lift))
		sprite.scale *= Vector2(float(guard_pose.squash_x), float(guard_pose.squash_y))
		sprite.rotation += facing * float(guard_pose.tilt)
		return
	if dash_remaining <= 0.0:
		return
	var dash_pose: Dictionary = SPECIES_DODGE_POSES.get(species_id, {})
	if dash_pose.is_empty():
		return
	var progress := clampf(dash_elapsed / 0.18, 0.0, 1.0)
	var burst := sin(progress * PI)
	sprite.scale *= Vector2(lerpf(1.0, float(dash_pose.stretch_x), burst), lerpf(1.0, float(dash_pose.stretch_y), burst))
	sprite.rotation += facing * float(dash_pose.tilt) * burst


func _apply_heavy_attack_pose(sprite: Sprite2D, fighter: Dictionary, heavy: bool, attack_remaining: float, elapsed: float, duration: float, windup: float, impact: float, facing: float, higher_priority_action: bool) -> void:
	if sprite == null or not heavy or attack_remaining <= 0.0 or higher_priority_action:
		return
	var profile: Dictionary = SPECIES_HEAVY_ATTACK_POSES.get(str(fighter.get("id", "")), {})
	if profile.is_empty():
		return
	var impact_end := windup + impact
	if elapsed < windup:
		var load := smoothstep(0.0, maxf(windup, 0.001), elapsed)
		sprite.position += Vector2(-facing * float(profile.anticipation_x) * load, float(profile.anticipation_y) * load)
		sprite.scale *= Vector2(lerpf(1.0, float(profile.scale_x), load * 0.45), lerpf(1.0, float(profile.scale_y), load * 0.45))
		sprite.rotation -= facing * float(profile.tilt) * load * 0.35
	elif elapsed < impact_end:
		var drive := 1.0 - clampf((elapsed - windup) / maxf(impact, 0.001), 0.0, 1.0) * 0.28
		sprite.position += Vector2(facing * float(profile.drive_x) * drive, float(profile.drive_y) * drive)
		sprite.scale *= Vector2(float(profile.scale_x), float(profile.scale_y))
		sprite.rotation += facing * float(profile.tilt)
	else:
		var recovery_duration := maxf(duration - impact_end, 0.001)
		var settle := 1.0 - smoothstep(0.0, 1.0, clampf((elapsed - impact_end) / recovery_duration, 0.0, 1.0))
		sprite.position += Vector2(facing * float(profile.recovery_x) * settle, float(profile.recovery_y) * settle)
		sprite.scale *= Vector2(lerpf(1.0, float(profile.scale_x), settle * 0.35), lerpf(1.0, float(profile.scale_y), settle * 0.35))
		sprite.rotation += facing * float(profile.tilt) * 0.35 * settle


func _apply_airborne_pose(sprite: Sprite2D, fighter: Dictionary, air_height: float, jump_velocity: float, landing_timer: float, facing: float, higher_priority_action: bool) -> void:
	if sprite == null or higher_priority_action:
		return
	var profile: Dictionary = SPECIES_AIRBORNE_POSES.get(str(fighter.get("id", "")), {})
	if profile.is_empty():
		return
	if landing_timer > 0.0:
		var landing := clampf(landing_timer / 0.12, 0.0, 1.0)
		sprite.scale *= Vector2(lerpf(1.0, float(profile.land_x), landing), lerpf(1.0, float(profile.land_y), landing))
		sprite.position.y += 2.5 * landing
		return
	if air_height <= 0.0:
		return
	var jump_profile: Dictionary = fighter.get("jump_profile", {})
	var gravity := maxf(float(jump_profile.get("gravity", 920.0)), 0.001)
	var jump_peak := maxf(float(jump_profile.get("velocity", 348.0)) ** 2 / (2.0 * gravity), 1.0)
	var lift := clampf(air_height / jump_peak, 0.0, 1.0)
	if jump_velocity > 0.0:
		sprite.scale *= Vector2(lerpf(1.0, float(profile.jump_x), lift), lerpf(1.0, float(profile.jump_y), lift))
		sprite.rotation += facing * float(profile.jump_tilt) * lift
	else:
		var fall := clampf(1.0 - air_height / jump_peak, 0.0, 1.0)
		sprite.scale *= Vector2(lerpf(1.0, float(profile.fall_x), fall), lerpf(1.0, float(profile.fall_y), fall))
		sprite.rotation += facing * float(profile.fall_tilt) * fall


func _apply_combat_strip(
	sprite: Sprite2D,
	fighter: Dictionary,
	attack_active: bool,
	attack_elapsed: float,
	attack_windup: float,
	attack_impact: float,
	special_active: bool,
	special_elapsed: float,
	special_windup: float,
	special_impact: float,
	hit_active: bool,
	hit_elapsed: float,
	hit_duration: float
) -> void:
	if sprite == null:
		return
	var sprite_id := sprite.get_instance_id()
	var species_id := str(fighter.get("id", ""))
	var hit_strip: Texture2D = SPECIES_HIT_STRIPS.get(species_id)
	var special_strip: Texture2D = SPECIES_SPECIAL_STRIPS.get(species_id)
	var attack_strip: Texture2D = SPECIES_ATTACK_STRIPS.get(species_id)
	var selected_strip: Texture2D
	var selected_frame := 0
	if hit_active and hit_strip != null:
		selected_strip = hit_strip
		selected_frame = _reaction_frame(hit_elapsed, hit_duration)
	elif special_active and special_strip != null:
		selected_strip = special_strip
		selected_frame = _attack_frame(special_elapsed, special_windup, special_impact)
	elif attack_active and attack_strip != null:
		selected_strip = attack_strip
		selected_frame = _attack_frame(attack_elapsed, attack_windup, attack_impact)
	if selected_strip == null:
		if _overridden_sprite_ids.has(sprite_id):
			sprite.texture = load(str(fighter.get("idle_animation", fighter.get("texture", ""))))
			sprite.hframes = 4 if fighter.has("idle_animation") else 1
			sprite.frame = 0
			_overridden_sprite_ids.erase(sprite_id)
		return
	sprite.texture = selected_strip
	sprite.hframes = 4
	sprite.vframes = 1
	sprite.frame = selected_frame
	_overridden_sprite_ids[sprite_id] = true


func _attack_frame(elapsed: float, windup: float, impact: float) -> int:
	if elapsed < windup * 0.72:
		return 0
	if elapsed < windup + impact * 0.35:
		return 1
	if elapsed < windup + impact:
		return 2
	return 3


func _reaction_frame(elapsed: float, duration: float) -> int:
	return mini(3, maxi(0, int(floor(elapsed / maxf(duration, 0.001) * 4.0))))
