class_name G08CultivationCombatAdapter
extends Node2D
## Host-neutral execution adapter for the existing W/R/F actions. The caller
## supplies Host unlocks/layer; PlayerEntity remains the mana/stamina owner.
## GAMEPLAY_ADAPTATION: contact-cone and body-clearance rules are local combat tuning.

const WIND_ART: StringName = &"wind_art"
const RO_YAN_STEP: StringName = &"ro_yan_step"
const FIREBALL: StringName = &"fireball"
const PRACTICE_STRIKE: StringName = &"practice_strike"
const COUNTER_STRIKE: StringName = &"counter_strike"
const PRACTICE_BREATH: StringName = &"practice_breath"
const COMBAT_ADAPTER_GROUP: StringName = &"g08_cultivation_combat_adapter"
const STEP_TRAIL_COLOR := Color(0.7, 0.94, 1.0, 0.82)
const COUNTER_TRAIL_COLOR := Color(1.0, 0.84, 0.34, 0.98)

signal technique_result(action: StringName, result: Dictionary)
signal step_resolved(request: Dictionary)
signal practice_hit_requested(request: Dictionary)
signal counter_window_opened(target: G08PracticeEnemy, duration_seconds: float)

@export var player: PlayerEntity
@export var tuning: G08CultivationTuning
@export var fireball_hit_box: G08CombatHitBox
@export var fireball_shape: CollisionShape2D
@export var practice_strike_hit_box: G08CombatHitBox
@export var practice_strike_shape: CollisionShape2D
@export var step_trail: Line2D

var cultivation_layer := 0
var unlocked_techniques: Array[StringName] = []
var wind_art := FRMWindArt.new()
var fireball_cooldown_remaining := 0.0
var practice_strike_cooldown_remaining := 0.0
var practice_breath_cooldown_remaining := 0.0
var counter_window_remaining := 0.0

var _configured := false
var _player_hurt_box: HurtBox
var _base_speed_multiplier := 1.0
var _dash_direction := Vector2.ZERO
var _dash_start_position := Vector2.ZERO
var _dash_distance_remaining := 0.0
var _dash_requested_distance := 0.0
var _previous_input_enabled := true
var _previous_hurt_box_monitoring := true
var _dash_player_hp := 0
var _dash_player_was_immortal := false
var _dash_counter_candidate: G08PracticeEnemy
var _dash_counter_sequence := 0
var _dash_counter_needs_new_attack := false
var _counter_target: G08PracticeEnemy
var _report_action: StringName = &""
var _step_trail_tween: Tween

func _ready() -> void:
	add_to_group(COMBAT_ADAPTER_GROUP)
	if fireball_shape != null:
		fireball_shape.set_deferred("disabled", true)
	if fireball_hit_box != null:
		fireball_hit_box.monitorable = false
	if practice_strike_shape != null:
		practice_strike_shape.set_deferred("disabled", true)
	if practice_strike_hit_box != null:
		practice_strike_hit_box.monitorable = false
	if step_trail != null:
		step_trail.clear_points()
		step_trail.visible = false
		step_trail.modulate = Color.WHITE
		step_trail.default_color = STEP_TRAIL_COLOR

func configure(
		player_entity: PlayerEntity,
		host_cultivation_layer: int,
		host_unlocked_techniques: Array[StringName]
	) -> Dictionary:
	if player_entity == null or not is_instance_valid(player_entity) \
		or player_entity.health_controller == null:
		return _result(false, "invalid_player")
	if not player_entity.is_inside_tree():
		return _result(false, "player_not_ready")
	if _configured:
		return _result(false, "already_configured")
	if tuning == null or not tuning.is_valid():
		return _result(false, "invalid_tuning")
	if host_cultivation_layer < 0:
		return _result(false, "invalid_cultivation_layer")
	var player_hurt_box := player_entity.get_node_or_null("HurtBox") as HurtBox
	if player_hurt_box == null:
		return _result(false, "missing_player_hurtbox")
	player = player_entity
	_player_hurt_box = player_hurt_box
	cultivation_layer = host_cultivation_layer
	unlocked_techniques.clear()
	for technique in host_unlocked_techniques:
		if technique in [WIND_ART, RO_YAN_STEP, FIREBALL] and not unlocked_techniques.has(technique):
			unlocked_techniques.append(technique)
	_base_speed_multiplier = player.speed_multiplier
	_configured = true
	return _result(true, "configured", {
		"cultivation_layer": cultivation_layer,
		"unlocked_techniques": unlocked_techniques.duplicate(),
	})

func update_host_progression(host_cultivation_layer: int, host_unlocked_techniques: Array[StringName]) -> void:
	if not _configured or host_cultivation_layer < 0:
		return
	cultivation_layer = host_cultivation_layer
	unlocked_techniques.clear()
	for technique in host_unlocked_techniques:
		if technique in [WIND_ART, RO_YAN_STEP, FIREBALL] and not unlocked_techniques.has(technique):
			unlocked_techniques.append(technique)
	if wind_art.wind_art_active and not unlocked_techniques.has(WIND_ART):
		wind_art.stop_wind_art()
		_apply_wind_speed_multiplier(1.0)

func handle_technique_action(action: StringName, aim_direction := Vector2.ZERO) -> Dictionary:
	_report_action = action
	if not _configured:
		return _result(false, "not_configured")
	match action:
		WIND_ART:
			return _toggle_wind_art()
		RO_YAN_STEP:
			var direction := aim_direction
			if direction.length_squared() <= 0.000001:
				direction = player.velocity.normalized() if player.velocity.length_squared() > 0.000001 else player.facing
			return try_ro_yan_step(direction, tuning.step_distance)
		FIREBALL:
			return _cast_fireball()
		_:
			return _result(false, "unknown_technique")

## Close-range unarmed strike for the source-bounded optional practice encounter.
## It uses an ephemeral hitbox and never equips or saves a weapon.
func handle_practice_strike(aim_direction := Vector2.ZERO) -> Dictionary:
	_report_action = PRACTICE_STRIKE
	if not _configured:
		return _result(false, "not_configured")
	if player == null or not is_instance_valid(player):
		return _result(false, "invalid_player")
	if player.health_controller.hp <= 0:
		return _result(false, "player_down")
	var action_lock := _action_lock_code()
	if not action_lock.is_empty():
		return _result(false, action_lock)
	if player.is_attacking or player.is_jumping:
		return _result(false, "player_busy")
	if practice_strike_cooldown_remaining > 0.0:
		return _result(false, "cooldown", {"cooldown_remaining": practice_strike_cooldown_remaining})
	if practice_strike_hit_box == null or practice_strike_shape == null:
		return _result(false, "missing_strike_hitbox")
	if not practice_strike_shape.shape is CircleShape2D:
		return _result(false, "invalid_strike_hitbox_shape")
	var direction := aim_direction.normalized()
	if direction.length_squared() <= 0.000001:
		direction = player.facing.normalized()
	if direction.length_squared() <= 0.000001:
		return _result(false, "invalid_facing")
	var counter_target: G08PracticeEnemy
	if counter_window_remaining > 0.0 and _counter_target != null \
		and is_instance_valid(_counter_target) and not _counter_target.defeated \
		and _counter_target.health_controller != null and _counter_target.health_controller.hp > 0:
		counter_target = _counter_target
	var candidates := _find_practice_strike_targets(direction)
	if counter_target != null and not candidates.has(counter_target) \
		and _practice_counter_target_is_reachable(counter_target, direction):
		candidates.append(counter_target)
	if candidates.is_empty():
		return _result(false, "out_of_range")
	var is_counter := counter_target != null and candidates.has(counter_target)
	var strike_target := counter_target if is_counter else _nearest_practice_strike_target(candidates)
	if strike_target == null:
		return _result(false, "out_of_range")
	# Keep the target card's 0.55 facing cone truthful: once a target passes
	# that check, aim the short hitbox at it instead of letting a small angle
	# leave a visible but ineffective swing just outside the circle.
	direction = player.global_position.direction_to(strike_target.global_position)
	var strike_damage := tuning.practice_strike_damage
	if is_counter:
		strike_damage += counter_target.tuning.counter_bonus_damage
	practice_strike_cooldown_remaining = tuning.practice_strike_cooldown_seconds
	var strike_technique := COUNTER_STRIKE if is_counter else PRACTICE_STRIKE
	practice_strike_hit_box.configure(player, strike_damage, strike_technique, strike_target)
	# Candidate selection above already enforces the authored range and facing
	# cone. Center the ephemeral, target-filtered hit area on that candidate so
	# the accepted distance is not narrower than the HUD due to collider sizes.
	practice_strike_hit_box.global_position = strike_target.global_position
	var strike_circle := (practice_strike_shape.shape as CircleShape2D).duplicate() as CircleShape2D
	strike_circle.radius = tuning.practice_strike_hitbox_radius
	practice_strike_shape.shape = strike_circle
	practice_strike_shape.set_deferred("disabled", false)
	practice_strike_hit_box.set_deferred("monitorable", true)
	_disable_practice_strike_after_physics_frame()
	var target_ids: Array[String] = [strike_target.tuning.archetype_id]
	practice_hit_requested.emit({
		"action": PRACTICE_STRIKE,
		"target_ids": target_ids,
		"damage": strike_damage,
		"counter": is_counter,
		"canonical_effect": false,
		"progression_request": false,
		"reward_request": false,
	})
	if is_counter:
		_clear_counter_window()
	return _result(true, "counter_strike" if is_counter else "practice_strike", {
		"target_count": 1,
		"counter": is_counter,
		"damage": strike_damage,
		"resource_delta": {"mana": 0.0, "stamina": 0.0},
		"cooldown_remaining": practice_strike_cooldown_remaining,
	})

func _nearest_practice_strike_target(candidates: Array[G08PracticeEnemy]) -> G08PracticeEnemy:
	var nearest: G08PracticeEnemy
	var nearest_distance := INF
	for candidate in candidates:
		if candidate == null or not is_instance_valid(candidate):
			continue
		var distance := player.global_position.distance_squared_to(candidate.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = candidate
	return nearest

## Deliberate recovery for the Host-confirmed CH0074 practice ring only.
## It trades both live cultivation resources for a small amount of HP and never
## creates a Host story, progression, inventory, reward, or save receipt.
func recover_in_practice() -> Dictionary:
	_report_action = PRACTICE_BREATH
	if not _configured or player == null or not is_instance_valid(player):
		return _result(false, "not_configured")
	if not tuning.is_valid():
		return _result(false, "invalid_tuning")
	if cultivation_layer < 8:
		return _result(false, "layer_locked", {"required_layer": 8})
	if unlocked_techniques.is_empty():
		return _result(false, "technique_locked")
	if player.health_controller == null or player.health_controller.hp <= 0:
		return _result(false, "player_down")
	var action_lock := _action_lock_code()
	if not action_lock.is_empty():
		return _result(false, action_lock)
	if player.is_attacking or player.is_jumping or player.is_hurting:
		return _result(false, "player_busy")
	if player.health_controller.hp >= player.health_controller.max_hp:
		return _result(false, "health_full")
	if practice_breath_cooldown_remaining > 0.0:
		return _result(false, "cooldown", {"cooldown_remaining": practice_breath_cooldown_remaining})
	if player.mana + 0.000001 < tuning.practice_breath_mana_cost:
		return _result(false, "insufficient_mana", {"mana_required": tuning.practice_breath_mana_cost})
	if player.stamina + 0.000001 < tuning.practice_breath_stamina_cost:
		return _result(false, "insufficient_stamina", {"stamina_required": tuning.practice_breath_stamina_cost})
	var hp_before := player.health_controller.hp
	var mana_cost := tuning.practice_breath_mana_cost
	var stamina_cost := tuning.practice_breath_stamina_cost
	player.mana = clampf(player.mana - mana_cost, 0.0, player.max_mana)
	player.stamina = clampf(player.stamina - stamina_cost, 0.0, player.max_stamina)
	player.health_controller.change_hp(tuning.practice_breath_hp, "练习调息 · GAMEPLAY_ADAPTATION")
	practice_breath_cooldown_remaining = tuning.practice_breath_cooldown_seconds
	return _result(true, "recovered", {
		"hp_delta": player.health_controller.hp - hp_before,
		"resource_delta": {"mana": -mana_cost, "stamina": -stamina_cost},
		"cooldown_remaining": practice_breath_cooldown_remaining,
		"canonical_effect": false,
		"progression_request": false,
		"reward_request": false,
	})

func _find_practice_strike_targets(direction: Vector2) -> Array[G08PracticeEnemy]:
	var result: Array[G08PracticeEnemy] = []
	for candidate in get_tree().get_nodes_in_group("g08_practice_enemy"):
		if not candidate is G08PracticeEnemy:
			continue
		var enemy := candidate as G08PracticeEnemy
		if enemy.defeated or enemy.health_controller == null or enemy.health_controller.hp <= 0:
			continue
		var relative := enemy.global_position - player.global_position
		var distance := relative.length()
		if distance > tuning.practice_strike_range or distance <= 0.001:
			continue
		if direction.dot(relative.normalized()) < 0.55:
			continue
		result.append(enemy)
	return result

func _practice_counter_target_is_reachable(enemy: G08PracticeEnemy, direction: Vector2) -> bool:
	if enemy == null or not is_instance_valid(enemy) or enemy.health_controller == null \
		or enemy.health_controller.hp <= 0:
		return false
	var relative := enemy.global_position - player.global_position
	var distance := relative.length()
	if distance <= 0.001 or distance > tuning.practice_strike_range + tuning.practice_strike_target_padding:
		return false
	return direction.dot(relative.normalized()) >= 0.55

func _disable_practice_strike_after_physics_frame() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	if practice_strike_hit_box != null and is_instance_valid(practice_strike_hit_box):
		practice_strike_hit_box.set_deferred("monitorable", false)
	if practice_strike_shape != null and is_instance_valid(practice_strike_shape):
		practice_strike_shape.set_deferred("disabled", true)

func try_ro_yan_step(direction: Vector2, requested_distance: float) -> Dictionary:
	_report_action = RO_YAN_STEP
	var denied := _validate_technique(RO_YAN_STEP)
	if not denied.is_empty():
		return denied
	if player.is_attacking or player.is_jumping:
		return _result(false, "player_busy")
	if _dash_distance_remaining > 0.0:
		return _result(false, "step_in_progress")
	if direction.length_squared() <= 0.000001 or not is_finite(direction.x) or not is_finite(direction.y):
		return _result(false, "invalid_step")
	var proposal := wind_art.try_ro_yan_step(
		cultivation_layer,
		player.global_position,
		direction,
		requested_distance,
		tuning.step_max_distance,
		player.stamina,
		tuning.step_stamina_cost,
		tuning.step_cooldown_seconds
	)
	if not proposal.ok:
		return proposal
	player.stamina = clampf(player.stamina + float(proposal.resource_delta.stamina), 0.0, player.max_stamina)
	_begin_collision_checked_step(direction.normalized(), requested_distance)
	var response := proposal.duplicate(true)
	response["resource_delta"] = {"mana": 0.0, "stamina": -tuning.step_stamina_cost}
	response["movement_mode"] = "CharacterBody2D.move_and_collide"
	response["requested_distance"] = requested_distance
	step_resolved.emit({"stage": &"requested", "proposal": response.duplicate(true)})
	return _result(true, "step_started", response)

func _toggle_wind_art() -> Dictionary:
	_report_action = WIND_ART
	var denied := _validate_technique(WIND_ART)
	if not denied.is_empty():
		return denied
	if wind_art.wind_art_active:
		var stopped := wind_art.stop_wind_art()
		_apply_wind_speed_multiplier(1.0)
		return _result(stopped.ok, String(stopped.code), stopped)
	var started := wind_art.start_wind_art(
		cultivation_layer,
		player.mana,
		tuning.wind_mana_per_second,
		tuning.wind_speed_multiplier,
		tuning.wind_cooldown_seconds
	)
	if started.ok:
		_apply_wind_speed_multiplier(started.speed_multiplier)
	return _result(started.ok, String(started.code), started)

func _cast_fireball() -> Dictionary:
	_report_action = FIREBALL
	var denied := _validate_technique(FIREBALL)
	if not denied.is_empty():
		return denied
	if fireball_cooldown_remaining > 0.0:
		return _result(false, "cooldown", {"cooldown_remaining": fireball_cooldown_remaining})
	if player.mana + 0.000001 < tuning.fireball_mana_cost:
		return _result(false, "insufficient_mana", {"mana_required": tuning.fireball_mana_cost})
	if fireball_hit_box == null or fireball_shape == null:
		return _result(false, "missing_hitbox")
	if not fireball_shape.shape is CircleShape2D:
		return _result(false, "invalid_hitbox_shape")
	var direction := player.facing.normalized()
	if direction.length_squared() <= 0.000001:
		return _result(false, "invalid_facing")
	var candidates := _find_fireball_targets(direction)
	if candidates.is_empty():
		return _result(false, "out_of_range")
	var counter_target: G08PracticeEnemy
	if counter_window_remaining > 0.0 and _counter_target != null \
		and is_instance_valid(_counter_target) and not _counter_target.defeated \
		and _counter_target.tuning != null \
		and candidates.has(_counter_target):
		counter_target = _counter_target
	var is_counter := counter_target != null
	if is_counter:
		candidates = [counter_target]
	var damage := tuning.fireball_damage
	var hit_technique := FIREBALL
	if is_counter:
		damage += counter_target.tuning.counter_bonus_damage
		hit_technique = COUNTER_STRIKE
	player.mana = clampf(player.mana - tuning.fireball_mana_cost, 0.0, player.max_mana)
	fireball_cooldown_remaining = tuning.fireball_cooldown_seconds
	fireball_hit_box.configure(player, damage, hit_technique, counter_target if is_counter else null, FIREBALL)
	fireball_hit_box.global_position = player.global_position + direction * tuning.fireball_offset
	if fireball_shape.shape is CircleShape2D:
		var fireball_circle := (fireball_shape.shape as CircleShape2D).duplicate() as CircleShape2D
		fireball_circle.radius = tuning.fireball_hitbox_radius
		fireball_shape.shape = fireball_circle
	fireball_shape.set_deferred("disabled", false)
	fireball_hit_box.set_deferred("monitorable", true)
	_disable_fireball_after_physics_frame()
	var target_ids: Array[String] = []
	for enemy in candidates:
		target_ids.append(enemy.tuning.archetype_id)
	var request := {
		"action": FIREBALL,
		"target_ids": target_ids,
		"damage": damage,
		"counter": is_counter,
		"canonical_effect": false,
		"progression_request": false,
		"reward_request": false,
	}
	practice_hit_requested.emit(request.duplicate(true))
	if is_counter:
		_clear_counter_window()
	return _result(true, "counter_fireball_cast" if is_counter else "fireball_cast", {
		"target_count": candidates.size(),
		"counter": is_counter,
		"damage": damage,
		"resource_delta": {"mana": -tuning.fireball_mana_cost, "stamina": 0.0},
		"cooldown_remaining": fireball_cooldown_remaining,
	})

func _find_fireball_targets(direction: Vector2) -> Array[G08PracticeEnemy]:
	var result: Array[G08PracticeEnemy] = []
	for candidate in get_tree().get_nodes_in_group("g08_practice_enemy"):
		if not candidate is G08PracticeEnemy:
			continue
		var enemy := candidate as G08PracticeEnemy
		if enemy.defeated or enemy.health_controller == null or enemy.health_controller.hp <= 0:
			continue
		var relative := enemy.global_position - player.global_position
		var distance := relative.length()
		if distance > tuning.fireball_range or distance <= 0.001:
			continue
		if direction.dot(relative.normalized()) < 0.55:
			continue
		var hit_center := player.global_position + direction * tuning.fireball_offset
		var hit_radius := tuning.fireball_hitbox_radius + tuning.fireball_target_padding
		if hit_center.distance_to(enemy.global_position) <= hit_radius:
			result.append(enemy)
	return result

func _disable_fireball_after_physics_frame() -> void:
	await get_tree().physics_frame
	# SceneTree.physics_frame is emitted before physics callbacks; leave the
	# one-shot contact enabled through one complete overlap pass.
	await get_tree().physics_frame
	if fireball_hit_box != null and is_instance_valid(fireball_hit_box):
		fireball_hit_box.set_deferred("monitorable", false)
	if fireball_shape != null and is_instance_valid(fireball_shape):
		fireball_shape.set_deferred("disabled", true)

func _begin_collision_checked_step(direction: Vector2, distance: float) -> void:
	if _dash_distance_remaining > 0.0:
		return
	_dash_direction = direction
	_dash_start_position = player.global_position
	_dash_distance_remaining = distance
	_dash_requested_distance = distance
	_dash_player_hp = player.health_controller.hp
	_dash_player_was_immortal = player.health_controller.immortal
	_dash_counter_candidate = null
	_dash_counter_needs_new_attack = false
	_previous_hurt_box_monitoring = _player_hurt_box.monitoring
	if not _dash_player_was_immortal and _previous_hurt_box_monitoring:
		_dash_counter_candidate = _find_counter_dodge_candidate(distance / tuning.step_speed)
		if _dash_counter_candidate != null:
			_dash_counter_sequence = _dash_counter_candidate.attack_sequence
			_dash_counter_needs_new_attack = StringName(\
				_dash_counter_candidate.combat_brain.current_state.name) == &"telegraph"
	_previous_input_enabled = player.input_enabled
	if _previous_hurt_box_monitoring:
		_player_hurt_box.set_deferred("monitoring", false)
	player.input_enabled = false
	player.velocity = Vector2.ZERO
	_begin_step_trail()

func _physics_process(delta: float) -> void:
	if not _configured or player == null or not is_instance_valid(player):
		return
	if wind_art.wind_art_active:
		var drain := wind_art.advance(delta, player.mana)
		player.mana = clampf(player.mana + float(drain.resource_delta.mana), 0.0, player.max_mana)
		_apply_wind_speed_multiplier(drain.speed_multiplier)
		if drain.effect_ended:
			var result := drain.duplicate(true)
			result["action"] = WIND_ART
			technique_result.emit(WIND_ART, result)
	else:
		wind_art.advance(delta, player.mana)
	fireball_cooldown_remaining = maxf(0.0, fireball_cooldown_remaining - delta)
	practice_strike_cooldown_remaining = maxf(0.0, practice_strike_cooldown_remaining - delta)
	practice_breath_cooldown_remaining = maxf(0.0, practice_breath_cooldown_remaining - delta)
	if counter_window_remaining > 0.0:
		counter_window_remaining = maxf(0.0, counter_window_remaining - delta)
		if _counter_target != null and is_instance_valid(_counter_target):
			if _counter_target.defeated:
				_clear_counter_window()
			else:
				_counter_target.set_counter_window_feedback(
					counter_window_remaining, _fireball_counter_hint())
		if counter_window_remaining <= 0.0:
			_clear_counter_window()
	if _dash_distance_remaining > 0.0:
		_tick_collision_checked_step(delta)

func _tick_collision_checked_step(delta: float) -> void:
	var distance := minf(tuning.step_speed * delta, _dash_distance_remaining)
	var before := player.global_position
	var collision := player.move_and_collide(_dash_direction * distance)
	var actual_distance := before.distance_to(player.global_position)
	_update_step_trail()
	_dash_distance_remaining = maxf(0.0, _dash_distance_remaining - actual_distance)
	player.velocity = Vector2.ZERO
	if collision != null or actual_distance + 0.001 < distance or _dash_distance_remaining <= 0.001:
		var actual_total_distance := _dash_start_position.distance_to(player.global_position)
		var counter_opened := _resolve_counter_dodge(actual_total_distance)
		var counter_feedback := _counter_dodge_feedback(actual_total_distance, counter_opened)
		if counter_opened and step_trail != null:
			step_trail.default_color = COUNTER_TRAIL_COLOR
		var result := {
			"stage": &"resolved",
			"requested_distance": _dash_requested_distance,
			"actual_distance": actual_total_distance,
			"collision_limited": collision != null,
			"counter_opened": counter_opened,
			"counter_feedback": counter_feedback,
			"destination": player.global_position,
		}
		_dash_distance_remaining = 0.0
		_dash_requested_distance = 0.0
		_dash_start_position = player.global_position
		player.input_enabled = _previous_input_enabled
		_restore_player_hurt_box()
		_clear_pending_counter_dodge()
		_fade_step_trail()
		step_resolved.emit(result)

func _begin_step_trail() -> void:
	if step_trail == null:
		return
	if _step_trail_tween != null and _step_trail_tween.is_running():
		_step_trail_tween.kill()
	step_trail.clear_points()
	step_trail.modulate = Color.WHITE
	step_trail.default_color = STEP_TRAIL_COLOR
	step_trail.visible = true
	var origin := step_trail.to_local(_dash_start_position)
	step_trail.add_point(origin)
	step_trail.add_point(origin)

func _update_step_trail() -> void:
	if step_trail == null or not step_trail.visible or step_trail.get_point_count() < 2:
		return
	step_trail.set_point_position(1, step_trail.to_local(player.global_position))

func _fade_step_trail() -> void:
	if step_trail == null or not step_trail.visible:
		return
	if _step_trail_tween != null and _step_trail_tween.is_running():
		_step_trail_tween.kill()
	_step_trail_tween = create_tween()
	_step_trail_tween.tween_property(step_trail, "modulate:a", 0.0, 0.16)
	_step_trail_tween.tween_callback(func():
		if step_trail != null and is_instance_valid(step_trail) and _dash_distance_remaining <= 0.0:
			step_trail.clear_points()
			step_trail.visible = false
			step_trail.modulate = Color.WHITE)

func _clear_step_trail() -> void:
	if _step_trail_tween != null and _step_trail_tween.is_running():
		_step_trail_tween.kill()
	if step_trail != null and is_instance_valid(step_trail):
		step_trail.clear_points()
		step_trail.visible = false
		step_trail.modulate = Color.WHITE
		step_trail.default_color = STEP_TRAIL_COLOR

func _find_counter_dodge_candidate(dodge_duration: float) -> G08PracticeEnemy:
	var nearest: G08PracticeEnemy
	var nearest_distance := INF
	for candidate in get_tree().get_nodes_in_group("g08_practice_enemy"):
		if not candidate is G08PracticeEnemy:
			continue
		var enemy := candidate as G08PracticeEnemy
		if not enemy.can_be_counter_dodged_by(player, dodge_duration):
			continue
		var distance := global_position.distance_to(enemy.global_position)
		if distance < nearest_distance:
			nearest = enemy
			nearest_distance = distance
	return nearest

func _resolve_counter_dodge(actual_distance: float) -> bool:
	var enemy := _dash_counter_candidate
	if enemy == null or not is_instance_valid(enemy) or enemy.defeated:
		return false
	if _dash_player_was_immortal or player.health_controller.hp != _dash_player_hp:
		return false
	if actual_distance < enemy.tuning.minimum_counter_dodge_distance:
		return false
	if _dash_counter_needs_new_attack:
		if enemy.attack_sequence <= _dash_counter_sequence:
			return false
	elif enemy.attack_sequence != _dash_counter_sequence:
		return false
	if enemy.is_inside_committed_attack_area(player.global_position):
		return false
	_clear_counter_window()
	_counter_target = enemy
	counter_window_remaining = enemy.tuning.counter_window_seconds
	enemy.set_counter_window_feedback(counter_window_remaining, _fireball_counter_hint())
	counter_window_opened.emit(enemy, counter_window_remaining)
	return true

func _counter_dodge_feedback(actual_distance: float, counter_opened: bool) -> StringName:
	if counter_opened:
		return &""
	if player.health_controller.hp != _dash_player_hp:
		return &"took_damage"
	if _dash_player_was_immortal:
		return &"unavailable"
	var enemy := _dash_counter_candidate
	if enemy == null or not is_instance_valid(enemy) or enemy.defeated or enemy.tuning == null:
		return &"no_telegraph"
	if actual_distance < enemy.tuning.minimum_counter_dodge_distance:
		return &"distance"
	if _dash_counter_needs_new_attack and enemy.attack_sequence <= _dash_counter_sequence:
		return &"wait_for_attack"
	if not _dash_counter_needs_new_attack and enemy.attack_sequence != _dash_counter_sequence:
		return &"attack_ended"
	if enemy.is_inside_committed_attack_area(player.global_position):
		return &"inside_attack_area"
	return &"no_counter"

func consume_counter_window_for(enemy: G08PracticeEnemy) -> bool:
	if not _configured or enemy == null or not is_instance_valid(enemy) \
		or counter_window_remaining <= 0.0 or _counter_target != enemy:
		return false
	_clear_counter_window()
	return true

func _fireball_counter_hint() -> String:
	if not unlocked_techniques.has(FIREBALL) or player == null or tuning == null:
		return ""
	if fireball_cooldown_remaining > 0.000001:
		return "F 冷却 %.1fs" % fireball_cooldown_remaining
	var mana_cost := tuning.fireball_mana_cost
	if player.mana + 0.000001 < mana_cost:
		return "F 灵力不足 %d/%d" % [floori(player.mana + 0.000001), ceili(mana_cost)]
	if _counter_target != null and is_instance_valid(_counter_target) \
		and not _counter_target.defeated:
		var direction := player.facing.normalized()
		if direction.length_squared() <= 0.000001:
			return "F 需转向目标"
		if not _find_fireball_targets(direction).has(_counter_target):
			var relative := _counter_target.global_position - player.global_position
			if relative.length() > tuning.fireball_range:
				return "F 需靠近"
			if direction.dot(relative.normalized()) < 0.55:
				return "F 需转向目标"
			return "F 需对准目标"
	return "F 火弹（耗灵 %d）" % ceili(mana_cost)

func _clear_counter_window() -> void:
	if _counter_target != null and is_instance_valid(_counter_target):
		_counter_target.set_counter_window_feedback(0.0)
	_counter_target = null
	counter_window_remaining = 0.0

func _clear_pending_counter_dodge() -> void:
	_dash_counter_candidate = null
	_dash_counter_sequence = 0
	_dash_counter_needs_new_attack = false

func _restore_player_hurt_box() -> void:
	if _player_hurt_box != null and is_instance_valid(_player_hurt_box):
		_player_hurt_box.set_deferred("monitoring", _previous_hurt_box_monitoring)

func _apply_wind_speed_multiplier(technique_multiplier: float) -> void:
	if player != null and is_instance_valid(player):
		player.speed_multiplier = _base_speed_multiplier * technique_multiplier

func _validate_technique(technique: StringName) -> Dictionary:
	if not _configured or player == null or not is_instance_valid(player):
		return _result(false, "not_configured")
	var action_lock := _action_lock_code()
	if not action_lock.is_empty():
		return _result(false, action_lock)
	if not tuning.is_valid():
		return _result(false, "invalid_tuning")
	if not unlocked_techniques.has(technique):
		return _result(false, "technique_locked")
	if cultivation_layer < 8:
		return _result(false, "layer_locked", {"required_layer": 8})
	if player.health_controller.hp <= 0:
		return _result(false, "player_down")
	return {}

func _action_lock_code() -> String:
	if get_tree().paused:
		return "paused"
	if _dash_distance_remaining > 0.0:
		return "step_in_progress"
	if player == null or not is_instance_valid(player):
		return "invalid_player"
	if not player.input_enabled:
		return "input_unavailable"
	return ""

func _result(ok: bool, code: String, details: Dictionary = {}) -> Dictionary:
	var response := {"ok": ok, "code": code}
	response.merge(details, true)
	response["action"] = _report_action
	technique_result.emit(_report_action, response.duplicate(true))
	return response

func _exit_tree() -> void:
	_clear_counter_window()
	_clear_step_trail()
	if wind_art.wind_art_active:
		wind_art.stop_wind_art()
	_apply_wind_speed_multiplier(1.0)
	if player != null and is_instance_valid(player) and _dash_distance_remaining > 0.0:
		player.input_enabled = _previous_input_enabled
		player.velocity = Vector2.ZERO
		_restore_player_hurt_box()
