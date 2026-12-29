class_name G08EnemyTuning
extends Resource
## GAMEPLAY_ADAPTATION: all distances and timings are local combat balance values.

const STYLE_MELEE: StringName = &"melee"
const STYLE_RANGED: StringName = &"ranged"
const PATTERN_SWEEP: StringName = &"sweep"
const PATTERN_FAN_VOLLEY: StringName = &"fan_volley"

@export var archetype_id: StringName = &"practice_rusher"
@export_enum("melee", "ranged") var attack_style: String = "melee"
@export_enum("sweep", "fan_volley") var attack_pattern: String = "sweep"
@export var requires_line_of_sight := false
@export_range(32.0, 320.0, 1.0) var sensing_range := 176.0
@export_range(64.0, 512.0, 1.0) var home_leash_range := 260.0
@export_range(18.0, 220.0, 1.0) var attack_range := 34.0
@export_range(0.0, 200.0, 1.0) var keep_distance := 0.0
@export_range(16.0, 240.0, 1.0) var movement_speed := 86.0
@export_range(0.05, 2.0, 0.01) var windup_seconds := 0.48
@export var combo_followup_enabled := false
@export_range(0.08, 0.8, 0.01) var combo_followup_gap_seconds := 0.24
@export_range(0.08, 1.0, 0.01) var combo_followup_windup_seconds := 0.24
@export_range(0.04, 0.5, 0.01) var melee_active_seconds := 0.14
@export_range(0.05, 1.5, 0.01) var recovery_seconds := 0.46
@export_range(0.05, 0.8, 0.01) var stagger_seconds := 0.16
@export_range(8.0, 36.0, 1.0) var hitbox_offset := 17.0
@export_range(32.0, 320.0, 1.0) var projectile_max_distance := 188.0
@export_range(32.0, 320.0, 1.0) var projectile_speed := 184.0
@export_range(1, 5, 1) var volley_projectile_count := 3
@export_range(0.0, 60.0, 1.0) var volley_spread_degrees := 26.0
@export_range(0.1, 1.5, 0.05) var counter_window_seconds := 0.72
@export_range(1, 20, 1) var counter_bonus_damage := 4
@export_range(8.0, 48.0, 1.0) var minimum_counter_dodge_distance := 18.0

func is_valid() -> bool:
	if attack_style not in [STYLE_MELEE, STYLE_RANGED]:
		return false
	if attack_style == STYLE_MELEE and StringName(attack_pattern) != PATTERN_SWEEP:
		return false
	if attack_style == STYLE_RANGED and StringName(attack_pattern) != PATTERN_FAN_VOLLEY:
		return false
	if sensing_range <= 0.0 or home_leash_range < sensing_range \
		or attack_range <= 0.0 or movement_speed <= 0.0:
		return false
	if attack_style == STYLE_RANGED and (projectile_max_distance <= 0.0 or projectile_speed <= 0.0 \
		or volley_projectile_count < 1 or volley_spread_degrees < 0.0):
		return false
	if combo_followup_enabled and (attack_style != STYLE_MELEE \
		or StringName(attack_pattern) != PATTERN_SWEEP \
		or combo_followup_gap_seconds <= 0.0 \
		or combo_followup_windup_seconds <= 0.0 \
		or combo_followup_windup_seconds >= windup_seconds):
		return false
	return counter_window_seconds > 0.0 and counter_bonus_damage > 0 \
		and minimum_counter_dodge_distance > 0.0
