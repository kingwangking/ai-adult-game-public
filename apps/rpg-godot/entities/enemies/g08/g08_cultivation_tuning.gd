class_name G08CultivationTuning
extends Resource
## GAMEPLAY_ADAPTATION: local balance values for the optional CH0099-bounded
## practice loop. Story unlocks and PlayerEntity resource values remain Host-owned.

@export_range(0.1, 20.0, 0.1) var wind_mana_per_second := 2.0
@export_range(1.01, 2.5, 0.01) var wind_speed_multiplier := 1.38
@export_range(0.0, 5.0, 0.05) var wind_cooldown_seconds := 0.6
@export_range(8.0, 100.0, 1.0) var step_distance := 48.0
@export_range(8.0, 120.0, 1.0) var step_max_distance := 58.0
@export_range(0.1, 40.0, 0.1) var step_stamina_cost := 10.0
@export_range(0.0, 5.0, 0.05) var step_cooldown_seconds := 0.8
@export_range(60.0, 900.0, 10.0) var step_speed := 440.0
@export_range(0.1, 40.0, 0.1) var fireball_mana_cost := 8.0
@export_range(1, 40, 1) var fireball_damage := 8
@export_range(18.0, 72.0, 1.0) var fireball_range := 46.0
@export_range(16.0, 52.0, 1.0) var fireball_offset := 31.0
@export_range(4.0, 20.0, 1.0) var fireball_hitbox_radius := 10.0
@export_range(0.0, 24.0, 1.0) var fireball_target_padding := 13.0
@export_range(0.0, 5.0, 0.05) var fireball_cooldown_seconds := 0.9
@export_range(1, 16, 1) var practice_strike_damage := 4
@export_range(18.0, 64.0, 1.0) var practice_strike_range := 36.0
@export_range(8.0, 32.0, 1.0) var practice_strike_offset := 21.0
@export_range(4.0, 18.0, 1.0) var practice_strike_hitbox_radius := 9.0
@export_range(0.0, 20.0, 1.0) var practice_strike_target_padding := 11.0
@export_range(0.1, 2.0, 0.05) var practice_strike_cooldown_seconds := 0.52
@export_range(1, 20, 1) var practice_breath_hp := 4
@export_range(0.1, 40.0, 0.1) var practice_breath_mana_cost := 12.0
@export_range(0.1, 40.0, 0.1) var practice_breath_stamina_cost := 18.0
@export_range(0.1, 10.0, 0.1) var practice_breath_cooldown_seconds := 2.5

func is_valid() -> bool:
	return wind_mana_per_second > 0.0 and wind_speed_multiplier > 1.0 \
		and step_distance > 0.0 and step_max_distance >= step_distance \
		and step_stamina_cost > 0.0 and step_speed > 0.0 \
		and fireball_mana_cost > 0.0 and fireball_damage > 0 \
		and fireball_range >= fireball_offset and fireball_offset > fireball_hitbox_radius + 15.0 \
		and fireball_hitbox_radius > 0.0 and fireball_target_padding >= 0.0 \
		and practice_strike_damage > 0 and practice_strike_range >= practice_strike_offset \
		and practice_strike_offset > practice_strike_hitbox_radius \
		and practice_strike_hitbox_radius > 0.0 and practice_strike_target_padding >= 0.0 \
		and practice_strike_cooldown_seconds > 0.0 \
		and practice_breath_hp > 0 and practice_breath_mana_cost > 0.0 \
		and practice_breath_stamina_cost > 0.0 and practice_breath_cooldown_seconds > 0.0
