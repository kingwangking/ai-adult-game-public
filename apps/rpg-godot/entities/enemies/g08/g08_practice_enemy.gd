class_name G08PracticeEnemy
extends CharacterEntity
## GAMEPLAY_ADAPTATION: a non-canonical training opponent. It requests practice
## outcomes; it never writes campaign flags, rewards, saves, or story events.

signal phase_changed(previous: StringName, current: StringName)
signal attack_telegraphed(target: PlayerEntity, style: StringName)
signal attack_pattern_telegraphed(target: PlayerEntity, pattern_id: StringName, details: Dictionary)
signal practice_projectile_launched(projectile: G08PracticeProjectile)
signal practice_opponent_down(request: Dictionary)
signal practice_respawned(enemy_id: StringName)
signal hit_received(source: Node2D, amount: int, technique_id: StringName)
signal hit_action_received(source: Node2D, amount: int, technique_id: StringName, action_id: StringName)

const SINGLE_BOLT_PATTERN: StringName = &"single_bolt"
const SINGLE_BOLT_SPREAD_DEGREES := 6.0
const LEADING_BOLT_PATTERN: StringName = &"leading_bolt"
const LEADING_BOLT_SPREAD_DEGREES := 4.0
const LEADING_BOLT_MAX_LEAD_SECONDS := 0.42
const LEADING_BOLT_MAX_TARGET_SPEED := 120.0
const WEB02_ART_TRIAL_FLAG := "FRM_WEB02_PRACTICE_ENEMY_ART_TRIAL"
const WEB02_ART_SIZE := Vector2i(600, 200)
const WEB02_CELL_SIZE := Vector2i(40, 50)
const WEB02_ART_ACTIONS := ["attack", "hurt", "idle", "run", "walk"]
const WEB02_ART_DIRECTIONS := ["down", "left", "right", "up"]
const WEB02_ART_BY_SCENE := {
	"res://entities/enemies/g08/g08_practice_rusher.tscn": {
		"path": "internal_art/web02/g08_gpweb02_rusher_600x200.png",
		"sha256": "ac587727d37a6156b9c90a20cd48f90e5b23889fdcc4b0ef9a28383a76441659",
	},
	"res://entities/enemies/g08/g08_practice_skirmisher.tscn": {
		"path": "internal_art/web02/g08_gpweb02_skirmisher_600x200.png",
		"sha256": "b30cea31aab02a473e2375e2f796fdebee81d47166f1e5766d26d51e3df57c2f",
	},
}
const PRIVATE_ART_TRIAL_LOADER := preload("res://scripts/frm/reuse/frm_private_art_trial_loader.gd")

@export var tuning: G08EnemyTuning
@export var combat_brain: StateMachine
@export var combat_hurt_box: G08CombatHurtBox
@export var attack_collision_shape: CollisionShape2D
@export var attack_indicator: Line2D
@export var health_meter: G08EnemyHealthMeter
@export var projectile_scene: PackedScene
@export var encounter_id: StringName = &"g08_optional_practice"
@export var hit_flash_seconds := 0.12
@export var varied_ranged_patterns := false

const TELEGRAPH_PULSE_HZ := 2.5
const STRIKE_FLASH_SECONDS := 0.12
const ATTACK_CUE_FONT_SIZE := 9
const DAMAGE_NUMBER_DURATION := 0.72
const BLOCKED_ATTACK_FEEDBACK_SECONDS := 0.9
const HOME_ARRIVAL_RADIUS := 6.0

var target: PlayerEntity
var defeated := false
var practice_stage_locked := false
var attack_sequence := 0
var current_combo_chain_id := 0
var current_attack_combo_beat := 0
var current_attack_pattern: StringName = &""
var attack_cue_label: Label
var counter_cue_label: Label
var attack_danger_fill: Polygon2D

var _spawn_position := Vector2.ZERO
var _phase_elapsed := 0.0
var _last_hp := 0
var _committed_attack_direction := Vector2.RIGHT
var _combo_followup_pending := false
var _combo_step := 1
var _combo_chain_serial := 0
var _base_indicator_color := Color(1.0, 0.3, 0.12, 0.9)
var _base_indicator_width := 4.0
var _strike_flash_remaining := 0.0
var _blocked_attack_feedback_remaining := 0.0
var _damage_number_serial := 0

func _ready() -> void:
	super._ready()
	_apply_web02_practice_enemy_art_trial()
	# The inherited enemy scene routes HP zero to queue_free. Practice enemies
	# instead hide, signal, and wait for the explicit practice retry.
	if health_controller != null:
		health_controller.on_hp_0 = null
	_spawn_position = global_position
	if tuning != null and tuning.is_valid():
		max_speed = tuning.movement_speed
	if combat_brain != null:
		combat_brain.state_changed.connect(_on_state_changed)
	if health_controller != null:
		_last_hp = health_controller.hp
		health_controller.hp_changed.connect(_on_hp_changed)
	if combat_hurt_box != null:
		combat_hurt_box.damage_received.connect(_on_damage_received)
	if hit_box is G08CombatHitBox:
		(hit_box as G08CombatHitBox).configure(self, weapon.power if weapon else 1, &"weapon")
	if tuning == null or not tuning.is_valid():
		set_physics_process(false)
		push_error("G08PracticeEnemy requires a valid GAMEPLAY_ADAPTATION tuning resource.")
	if attack_collision_shape != null:
		attack_collision_shape.set_deferred("disabled", true)
	if attack_indicator != null:
		_base_indicator_color = attack_indicator.default_color
		_base_indicator_width = maxf(attack_indicator.width, 4.0)
		attack_indicator.width = _base_indicator_width
		attack_indicator.visible = false
	_create_attack_feedback()
	_create_counter_feedback()
	add_to_group("g08_practice_enemy")


## Applies only the exact Web02 practice-role sheets behind the explicit private
## trial flag. The original scene-local enemy SpriteFrames remain the fallback.
## root_override is used only by the focused runner's corrupt-byte case.
func _apply_web02_practice_enemy_art_trial(root_override: String = "") -> bool:
	var art_spec: Dictionary = WEB02_ART_BY_SCENE.get(scene_file_path, {})
	if art_spec.is_empty():
		if OS.get_environment(WEB02_ART_TRIAL_FLAG) == "1":
			print("FRM_WEB02_PRACTICE_ENEMY_ART_TRIAL_DISABLED reason=unapproved_role scene=%s fallback=enemy_scene_frames" % scene_file_path)
		return false
	var trial_texture := PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
		WEB02_ART_TRIAL_FLAG,
		str(art_spec["path"]),
		str(art_spec["sha256"]),
		WEB02_ART_SIZE,
		root_override
	)
	if trial_texture == null:
		if OS.get_environment(WEB02_ART_TRIAL_FLAG) == "1":
			print("FRM_WEB02_PRACTICE_ENEMY_ART_TRIAL_REJECTED scene=%s reason=missing_hash_or_decode_mismatch fallback=enemy_scene_frames" % scene_file_path)
		return false
	var sprite := get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite == null or sprite.sprite_frames == null:
		print("FRM_WEB02_PRACTICE_ENEMY_ART_TRIAL_REJECTED scene=%s reason=sprite_frames_missing fallback=enemy_scene_frames" % scene_file_path)
		return false
	var trial_frames := sprite.sprite_frames.duplicate(true) as SpriteFrames
	if trial_frames == null:
		return false
	for direction_index in range(WEB02_ART_DIRECTIONS.size()):
		var direction: String = WEB02_ART_DIRECTIONS[direction_index]
		for action_index in range(WEB02_ART_ACTIONS.size()):
			var action: String = WEB02_ART_ACTIONS[action_index]
			var animation_name := StringName("%s-%s" % [action, direction])
			if not trial_frames.has_animation(animation_name):
				print("FRM_WEB02_PRACTICE_ENEMY_ART_TRIAL_REJECTED scene=%s reason=animation_missing animation=%s fallback=enemy_scene_frames" % [scene_file_path, animation_name])
				return false
			var frame_count := trial_frames.get_frame_count(animation_name)
			if frame_count < 1 or frame_count > 3:
				print("FRM_WEB02_PRACTICE_ENEMY_ART_TRIAL_REJECTED scene=%s reason=unsupported_frame_count animation=%s count=%d fallback=enemy_scene_frames" % [scene_file_path, animation_name, frame_count])
				return false
			for frame_index in range(frame_count):
				var atlas_frame := AtlasTexture.new()
				atlas_frame.atlas = trial_texture
				atlas_frame.filter_clip = true
				atlas_frame.region = Rect2(
					float((action_index * 3 + frame_index) * WEB02_CELL_SIZE.x),
					float(direction_index * WEB02_CELL_SIZE.y),
					float(WEB02_CELL_SIZE.x),
					float(WEB02_CELL_SIZE.y)
				)
				trial_frames.set_frame(
					animation_name,
					frame_index,
					atlas_frame,
					trial_frames.get_frame_duration(animation_name, frame_index)
				)
	sprite.sprite_frames = trial_frames
	print("FRM_WEB02_PRACTICE_ENEMY_ART_TRIAL_ACTIVE scene=%s animations=%d size=%s sha256=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % [
		scene_file_path,
		WEB02_ART_ACTIONS.size() * WEB02_ART_DIRECTIONS.size(),
		str(WEB02_ART_SIZE),
		str(art_spec["sha256"]),
	])
	return true

func _physics_process(delta: float) -> void:
	if practice_stage_locked:
		stop()
		super._physics_process(delta)
		return
	super._physics_process(delta)
	if tuning == null:
		return
	var offset := global_position - _spawn_position
	if offset.length_squared() <= tuning.sensing_range * tuning.sensing_range:
		return
	var outward := offset.normalized()
	global_position = _spawn_position + outward * tuning.sensing_range
	var outward_speed := velocity.dot(outward)
	if outward_speed > 0.0:
		velocity -= outward * outward_speed

func on_phase_enter(phase_id: StringName) -> void:
	_phase_elapsed = 0.0
	if phase_id in [&"telegraph", &"stagger", &"down"]:
		_blocked_attack_feedback_remaining = 0.0
	if phase_id not in [&"telegraph", &"strike"]:
		_hide_attack_indicator()
	if phase_id != &"strike":
		_set_melee_hit_active(false)
	if phase_id in [&"idle", &"chase", &"telegraph", &"recovery", &"stagger", &"return_to_spawn", &"down"]:
		stop()
	if phase_id == &"telegraph":
		current_attack_pattern = _next_attack_pattern_id()
		if not _combo_followup_pending:
			_combo_step = 1
		if _target_is_valid(target):
			face_towards(_telegraph_aim_position())
		_committed_attack_direction = facing.normalized()
		if _committed_attack_direction.length_squared() <= 0.000001:
			_committed_attack_direction = Vector2.RIGHT
		if _target_is_valid(target):
			_update_telegraph()
			if attack_indicator != null:
				attack_indicator.visible = true
			attack_telegraphed.emit(target, StringName(tuning.attack_style))
			attack_pattern_telegraphed.emit(target, current_attack_pattern, {
				"windup_seconds": _telegraph_windup_seconds(),
				"attack_range": tuning.attack_range,
				"projectile_count": _projectile_count_for_pattern(current_attack_pattern),
				"projectile_spread_degrees": _projectile_spread_for_pattern(current_attack_pattern),
				"direction": _committed_attack_direction,
				"combo_beat": _combo_step if tuning.combo_followup_enabled else 1,
				"combo_beats": 2 if tuning.combo_followup_enabled else 1,
				"canonical_effect": false,
			})
	elif phase_id == &"strike":
		_begin_strike()
	elif phase_id == &"down":
		_enter_down_state()

func tick_phase(phase_id: StringName, delta: float) -> void:
	if defeated or tuning == null:
		return
	if _blocked_attack_feedback_remaining > 0.0:
		_blocked_attack_feedback_remaining = maxf(0.0, _blocked_attack_feedback_remaining - delta)
		if _blocked_attack_feedback_remaining <= 0.0 and phase_id not in [&"telegraph", &"strike"] \
			and attack_cue_label != null:
			attack_cue_label.visible = false
	_phase_elapsed += delta
	match phase_id:
		&"idle":
			stop()
			if _is_outside_home_leash():
				_transition(&"return_to_spawn")
				return
			target = _find_target_in_range()
			if target != null:
				_transition(&"chase")
		&"chase":
			_tick_chase()
		&"telegraph":
			_tick_telegraph()
		&"strike":
			if _strike_flash_remaining > 0.0:
				_strike_flash_remaining = maxf(0.0, _strike_flash_remaining - delta)
				if _strike_flash_remaining <= 0.0:
					_hide_attack_indicator()
			if _phase_elapsed >= tuning.melee_active_seconds:
				_set_melee_hit_active(false)
				is_attacking = false
				if not _combo_followup_pending:
					_combo_step = 1
				_transition(&"recovery")
		&"recovery":
			if not _is_outside_home_leash() and _combo_followup_pending \
				and _combo_followup_target_ready() \
				and _phase_elapsed >= tuning.combo_followup_gap_seconds \
				and global_position.distance_to(target.global_position) > tuning.attack_range + 4.0:
				face_towards(target.global_position)
				move_towards(target.global_position)
				return
			stop()
			if _is_outside_home_leash():
				_cancel_combo()
				_transition(&"return_to_spawn")
			elif _combo_followup_pending:
				if not _combo_followup_target_ready():
					_cancel_combo()
				elif _phase_elapsed >= tuning.combo_followup_gap_seconds:
					if global_position.distance_to(target.global_position) > tuning.attack_range + 4.0:
						return
					elif _attack_cue_is_on_screen():
						stop()
						_combo_step = 2
						_transition(&"telegraph")
					else:
						_cancel_combo()
						_transition(&"chase")
			elif _phase_elapsed >= maxf(tuning.recovery_seconds, attack_cooldown_timer.time_left):
				if _find_target_in_range() != null:
					_transition(&"chase")
				else:
					_return_or_idle()
		&"stagger":
			stop()
			if _phase_elapsed >= tuning.stagger_seconds:
				is_hurting = false
				_transition(&"recovery")
		&"return_to_spawn":
			_tick_return_to_spawn()
		&"down":
			stop()

func _tick_chase() -> void:
	if _is_outside_home_leash():
		target = null
		_transition(&"return_to_spawn")
		return
	target = _find_target_in_range()
	if target == null:
		stop()
		_return_or_idle()
		return
	var distance := global_position.distance_to(target.global_position)
	face_towards(target.global_position)
	if StringName(tuning.attack_style) == G08EnemyTuning.STYLE_MELEE:
		if distance <= tuning.attack_range:
			stop()
			if not _attack_cue_is_on_screen():
				return
			if attack_cooldown_timer.time_left <= 0.0:
				_transition(&"telegraph")
			else:
				_transition(&"recovery")
			return
	else:
		if distance < tuning.keep_distance:
			invert_moving_direction = true
			move_towards(target.global_position)
			invert_moving_direction = false
			return
		if distance <= tuning.attack_range:
			stop()
			if not _attack_cue_is_on_screen():
				return
			if attack_cooldown_timer.time_left <= 0.0:
				_transition(&"telegraph")
			else:
				_transition(&"recovery")
			return
	move_towards(target.global_position)

func _tick_telegraph() -> void:
	if not _target_is_valid(target):
		_cancel_combo()
		_return_or_idle()
		return
	if _is_outside_home_leash():
		_cancel_combo()
		target = null
		_transition(&"return_to_spawn")
		return
	if not _attack_cue_is_on_screen():
		_cancel_combo()
		_transition(&"chase")
		return
	if not _is_within_spawn_radius(target):
		_return_or_idle()
		return
	# The tell commits to a direction. A player can evade the warned footprint
	# instead of being tracked until the last physics frame.
	_update_telegraph()
	var distance := global_position.distance_to(target.global_position)
	if distance > tuning.attack_range + 4.0:
		_cancel_combo()
		_transition(&"chase")
		return
	if not _has_line_of_sight(target):
		_cancel_combo()
		_transition(&"chase")
		_show_blocked_attack_feedback()
		return
	if _phase_elapsed >= _telegraph_windup_seconds():
		_transition(&"strike")

func _begin_strike() -> void:
	if defeated or health_controller == null or health_controller.hp <= 0:
		return
	if not _target_is_valid(target):
		_cancel_combo()
		_return_or_idle()
		return
	if not _is_within_spawn_radius(target):
		_cancel_combo()
		_return_or_idle()
		return
	if _is_outside_home_leash():
		_cancel_combo()
		target = null
		_transition(&"return_to_spawn")
		return
	if not _attack_cue_is_on_screen() \
		or global_position.distance_to(target.global_position) > tuning.attack_range + 4.0 \
		or not _has_line_of_sight(target):
		_cancel_combo()
		_transition(&"recovery")
		return
	var is_combo_followup := _combo_followup_pending and _combo_step == 2
	if weapon == null or is_attacking or (attack_cooldown_timer.time_left > 0.0 and not is_combo_followup):
		_cancel_combo()
		_transition(&"recovery")
		return
	if is_combo_followup:
		# The authored weapon cooldown applies after the two-beat sequence. The
		# second beat is an explicit exception, not a general cooldown reset.
		attack_cooldown_timer.stop()
	var cooldown_before := attack_cooldown_timer.time_left
	attack()
	if attack_cooldown_timer.time_left <= cooldown_before:
		_cancel_combo()
		_transition(&"recovery")
		return
	if tuning.combo_followup_enabled:
		if is_combo_followup:
			current_attack_combo_beat = 2
		else:
			_combo_chain_serial += 1
			current_combo_chain_id = _combo_chain_serial
			current_attack_combo_beat = 1
	else:
		current_combo_chain_id = 0
		current_attack_combo_beat = 0
	attack_sequence += 1
	if tuning.combo_followup_enabled:
		if is_combo_followup:
			_combo_followup_pending = false
		else:
			_combo_followup_pending = true
			_combo_step = 1
	_start_strike_flash()
	var pattern_id := _current_attack_pattern_id()
	if pattern_id == G08EnemyTuning.PATTERN_SWEEP:
		is_attacking = true
		_set_melee_hit_active(true)
		if hit_box is G08CombatHitBox:
			(hit_box as G08CombatHitBox).configure(self, weapon.power, &"practice_sweep")
	else:
		_launch_practice_volley()

func can_be_counter_dodged_by(player_entity: PlayerEntity, dodge_duration: float) -> bool:
	if defeated or player_entity == null or target != player_entity or tuning == null \
		or _is_outside_home_leash() or not _is_within_spawn_radius(player_entity):
		return false
	if health_controller == null or health_controller.hp <= 0:
		return false
	if global_position.distance_to(player_entity.global_position) > tuning.attack_range + 4.0:
		return false
	if combat_brain == null or not combat_brain.initialized or combat_brain.current_state == null:
		return false
	var phase := StringName(combat_brain.current_state.name)
	if phase == &"strike":
		return (is_attacking or attack_sequence > 0) and _phase_elapsed <= tuning.melee_active_seconds
	if phase == &"telegraph":
		return _phase_elapsed + dodge_duration >= _telegraph_windup_seconds() \
			and _has_line_of_sight(player_entity)
	return false

# Margin covers the widest Player HurtBox plus the practice projectile radius.
func is_inside_committed_attack_area(world_position: Vector2, margin := 16.0) -> bool:
	if tuning == null or margin < 0.0 or _committed_attack_direction.length_squared() <= 0.000001:
		return false
	var forward := _committed_attack_direction.normalized()
	var side := forward.orthogonal()
	var pattern_id := _current_attack_pattern_id()
	if pattern_id == G08EnemyTuning.PATTERN_SWEEP:
		var half_length := 12.0
		var half_width := 12.0
		if attack_collision_shape != null and attack_collision_shape.shape is RectangleShape2D:
			var rectangle := attack_collision_shape.shape as RectangleShape2D
			half_length = rectangle.size.x * 0.5
			half_width = rectangle.size.y * 0.5
		elif attack_collision_shape != null and attack_collision_shape.shape is CircleShape2D:
			var circle := attack_collision_shape.shape as CircleShape2D
			half_length = circle.radius
			half_width = circle.radius
		var local_position := world_position - (global_position + forward * tuning.hitbox_offset)
		return absf(local_position.dot(forward)) <= half_length + margin \
			and absf(local_position.dot(side)) <= half_width + margin
	if pattern_id in [G08EnemyTuning.PATTERN_FAN_VOLLEY, SINGLE_BOLT_PATTERN, LEADING_BOLT_PATTERN]:
		var relative_position := world_position - global_position
		var forward_distance := relative_position.dot(forward)
		if forward_distance < -margin or forward_distance > tuning.projectile_max_distance + margin:
			return false
		var half_spread := deg_to_rad(_projectile_spread_for_pattern(pattern_id) * 0.5)
		var half_width := tan(half_spread) * maxf(forward_distance, 0.0) + margin
		return absf(relative_position.dot(side)) <= half_width
	return false

func _launch_practice_volley() -> void:
	if projectile_scene == null or target == null:
		return
	var projectile_parent := get_parent()
	if projectile_parent == null:
		return
	var pattern_id := _current_attack_pattern_id()
	var count := _projectile_count_for_pattern(pattern_id)
	var spread_radians := deg_to_rad(_projectile_spread_for_pattern(pattern_id))
	for index in count:
		var fraction := 0.0 if count == 1 else float(index) / float(count - 1)
		var angle := lerpf(-spread_radians * 0.5, spread_radians * 0.5, fraction)
		var direction := _committed_attack_direction.rotated(angle).normalized()
		var projectile := projectile_scene.instantiate() as G08PracticeProjectile
		if projectile == null:
			push_warning("G08 ranged practice enemy has no compatible projectile scene.")
			return
		projectile_parent.add_child(projectile)
		projectile.global_position = global_position + direction * tuning.hitbox_offset
		if not projectile.configure(self, direction, weapon.power, tuning.projectile_speed, tuning.projectile_max_distance):
			projectile.queue_free()
			continue
		practice_projectile_launched.emit(projectile)

func _set_melee_hit_active(active: bool) -> void:
	if attack_collision_shape != null:
		if active:
			# HitBox is already one of CharacterEntity.sync_rotation's nodes. Its
			# local +X axis is the committed facing direction; rotating this offset
			# again would turn the sweep behind the enemy when facing left/up.
			attack_collision_shape.position = Vector2(tuning.hitbox_offset, 0.0)
			attack_collision_shape.rotation = 0.0
		attack_collision_shape.set_deferred("disabled", not active)
	if hit_box != null:
		hit_box.set_deferred("monitorable", active)
		hit_box.monitoring = false

func _find_target_in_range() -> PlayerEntity:
	if practice_stage_locked or _is_outside_home_leash():
		return null
	var nearest: PlayerEntity
	var nearest_distance := tuning.sensing_range + 0.001
	for candidate in get_tree().get_nodes_in_group("player"):
		if not candidate is PlayerEntity:
			continue
		var player := candidate as PlayerEntity
		if not _target_is_valid(player) or not _is_within_spawn_radius(player) \
			or not _has_line_of_sight(player):
			continue
		var distance := global_position.distance_to(player.global_position)
		if distance <= tuning.sensing_range and distance < nearest_distance:
			nearest = player
			nearest_distance = distance
	return nearest

func _is_within_spawn_radius(candidate: PlayerEntity) -> bool:
	return candidate != null and is_instance_valid(candidate) and tuning != null \
		and candidate.global_position.distance_squared_to(_spawn_position) \
			<= tuning.sensing_range * tuning.sensing_range

func _is_outside_home_leash() -> bool:
	return tuning != null and global_position.distance_to(_spawn_position) > tuning.home_leash_range

func _return_or_idle() -> void:
	_cancel_combo()
	target = null
	if global_position.distance_to(_spawn_position) > HOME_ARRIVAL_RADIUS:
		_transition(&"return_to_spawn")
	else:
		_transition(&"idle")

func _tick_return_to_spawn() -> void:
	if global_position.distance_to(_spawn_position) <= HOME_ARRIVAL_RADIUS:
		stop()
		target = null
		_transition(&"idle")
		return
	move_towards(_spawn_position)

func _target_is_valid(candidate: PlayerEntity) -> bool:
	return candidate != null and is_instance_valid(candidate) and candidate.is_inside_tree() \
		and candidate.is_in_group("player") and candidate.health_controller != null \
		and candidate.health_controller.hp > 0

func _update_telegraph() -> void:
	if target == null or tuning == null:
		return
	_update_attack_cue()
	if attack_indicator == null:
		return
	var forward := _committed_attack_direction.normalized()
	var side := forward.orthogonal()
	var warning_color := Color(1.0, 0.25, 0.12, 1.0)
	var pattern_id := _current_attack_pattern_id()
	if pattern_id == G08EnemyTuning.PATTERN_SWEEP:
		var half_length := 12.0
		var half_width := 12.0
		if attack_collision_shape != null and attack_collision_shape.shape is RectangleShape2D:
			var rectangle_shape := attack_collision_shape.shape as RectangleShape2D
			half_length = rectangle_shape.size.x * 0.5
			half_width = rectangle_shape.size.y * 0.5
		elif attack_collision_shape != null and attack_collision_shape.shape is CircleShape2D:
			var circle_shape := attack_collision_shape.shape as CircleShape2D
			half_length = circle_shape.radius
			half_width = circle_shape.radius
		var center := forward * tuning.hitbox_offset
		attack_indicator.points = PackedVector2Array([
			center - forward * half_length - side * half_width,
			center + forward * half_length - side * half_width,
			center + forward * half_length + side * half_width,
			center - forward * half_length + side * half_width,
			center - forward * half_length - side * half_width,
		])
	else:
		var half_spread := deg_to_rad(_projectile_spread_for_pattern(pattern_id) * 0.5)
		# Projectiles can travel farther than the distance at which the enemy
		# starts its attack. Warn through their real maximum reach, not just the
		# acquisition range, so the drawn fan matches the live hazard.
		var projectile_reach := maxf(tuning.attack_range, tuning.projectile_max_distance)
		var left := forward.rotated(-half_spread) * projectile_reach
		var right := forward.rotated(half_spread) * projectile_reach
		if pattern_id == SINGLE_BOLT_PATTERN:
			warning_color = Color("77e5f3")
		elif pattern_id == LEADING_BOLT_PATTERN:
			warning_color = Color("b5a0ff")
		else:
			warning_color = Color(1.0, 0.78, 0.18, 1.0)
		attack_indicator.points = PackedVector2Array([
			Vector2.ZERO,
			left,
			forward * projectile_reach,
			right,
			Vector2.ZERO,
		])
	var pulse := 0.5 + 0.5 * sin(_phase_elapsed * TAU * TELEGRAPH_PULSE_HZ)
	warning_color.a = lerpf(0.58, 0.98, pulse)
	attack_indicator.default_color = warning_color
	attack_indicator.width = _base_indicator_width + lerpf(0.15, 1.1, pulse)
	if attack_danger_fill != null:
		attack_danger_fill.polygon = _closed_outline_to_polygon(attack_indicator.points)
		var fill_color := warning_color
		fill_color.a = lerpf(0.12, 0.28, pulse)
		attack_danger_fill.color = fill_color
		attack_danger_fill.visible = attack_danger_fill.polygon.size() >= 3

func _start_strike_flash() -> void:
	_strike_flash_remaining = STRIKE_FLASH_SECONDS
	if attack_indicator != null:
		attack_indicator.visible = true
		attack_indicator.default_color = Color(1.0, 0.96, 0.76, 0.98)
		attack_indicator.width = _base_indicator_width + 1.6
	if attack_danger_fill != null and attack_danger_fill.polygon.size() >= 3:
		attack_danger_fill.visible = true
		attack_danger_fill.color = Color(1.0, 0.9, 0.54, 0.34)
	if attack_cue_label != null:
		attack_cue_label.text = "%s · %s！" % [_role_display_name(), _attack_pattern_name()]
		attack_cue_label.visible = true

func _hide_attack_indicator() -> void:
	_strike_flash_remaining = 0.0
	if attack_indicator != null:
		attack_indicator.visible = false
		attack_indicator.default_color = _base_indicator_color
		attack_indicator.width = _base_indicator_width
	if attack_danger_fill != null:
		attack_danger_fill.visible = false
	if attack_cue_label != null and _blocked_attack_feedback_remaining <= 0.0:
		attack_cue_label.visible = false

func _show_blocked_attack_feedback() -> void:
	if attack_cue_label == null:
		return
	_blocked_attack_feedback_remaining = BLOCKED_ATTACK_FEEDBACK_SECONDS
	attack_cue_label.text = "%s · 地形挡住攻势" % _role_display_name()
	attack_cue_label.visible = true

func set_counter_window_feedback(time_left: float, fireball_hint: String = "") -> void:
	if counter_cue_label == null:
		return
	if defeated or time_left <= 0.0:
		counter_cue_label.visible = false
		return
	var display_seconds := roundf(time_left * 10.0) / 10.0
	var counter_actions := "A 反击"
	if not fireball_hint.is_empty():
		counter_actions += " / " + fireball_hint
	var cue_text := "%s · %.1fs" % [counter_actions, display_seconds]
	if counter_cue_label.text != cue_text:
		counter_cue_label.text = cue_text
	counter_cue_label.visible = true

func _create_attack_feedback() -> void:
	if attack_indicator != null:
		attack_danger_fill = Polygon2D.new()
		attack_danger_fill.name = "AttackDangerFill"
		attack_danger_fill.z_index = -1
		attack_danger_fill.color = Color(1.0, 0.25, 0.12, 0.12)
		attack_danger_fill.visible = false
		attack_indicator.add_child(attack_danger_fill)
	attack_cue_label = Label.new()
	attack_cue_label.name = "AttackCue"
	attack_cue_label.position = _attack_cue_position()
	attack_cue_label.size = Vector2(148.0, 36.0)
	attack_cue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	attack_cue_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	attack_cue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	attack_cue_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	attack_cue_label.focus_mode = Control.FOCUS_NONE
	attack_cue_label.z_index = 8
	attack_cue_label.visible = false
	attack_cue_label.add_theme_font_size_override("font_size", ATTACK_CUE_FONT_SIZE)
	attack_cue_label.add_theme_color_override("font_color", _role_feedback_color())
	attack_cue_label.add_theme_color_override("font_outline_color", Color(0.08, 0.035, 0.025, 1.0))
	attack_cue_label.add_theme_constant_override("outline_size", 4)
	add_child(attack_cue_label)

func _create_counter_feedback() -> void:
	counter_cue_label = Label.new()
	counter_cue_label.name = "CounterCue"
	counter_cue_label.position = Vector2(-118.0, -100.0)
	counter_cue_label.size = Vector2(236.0, 24.0)
	counter_cue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	counter_cue_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	counter_cue_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	counter_cue_label.focus_mode = Control.FOCUS_NONE
	counter_cue_label.z_index = 9
	counter_cue_label.visible = false
	counter_cue_label.add_theme_font_size_override("font_size", ATTACK_CUE_FONT_SIZE)
	counter_cue_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.34, 1.0))
	counter_cue_label.add_theme_color_override("font_outline_color", Color(0.08, 0.035, 0.025, 1.0))
	counter_cue_label.add_theme_constant_override("outline_size", 4)
	add_child(counter_cue_label)

func _update_attack_cue() -> void:
	if attack_cue_label == null or tuning == null:
		return
	var remaining := maxf(0.0, _telegraph_windup_seconds() - _phase_elapsed)
	var evade_text := "R 闪出红区"
	var pattern_id := _current_attack_pattern_id()
	if pattern_id == G08EnemyTuning.PATTERN_FAN_VOLLEY:
		evade_text = "R 侧移避弹"
	elif pattern_id == SINGLE_BOLT_PATTERN:
		evade_text = "R 横向闪开点射"
	elif pattern_id == LEADING_BOLT_PATTERN:
		evade_text = "R 及时变向躲预判弹"
	attack_cue_label.text = "%s · %s\n%.1f秒后 · %s" % [
		_role_display_name(), _attack_pattern_name(), remaining, evade_text]
	attack_cue_label.visible = true

func _attack_cue_position() -> Vector2:
	if tuning != null:
		match tuning.archetype_id:
			&"practice_rusher":
				return Vector2(-138.0, -86.0)
			&"practice_skirmisher":
				return Vector2(-74.0, -88.0)
	return Vector2(-74.0, -90.0)

func _role_display_name() -> String:
	if tuning == null:
		return "练习对手"
	match tuning.archetype_id:
		&"practice_rusher":
			return "近战冲阵者"
		&"practice_skirmisher":
			return "远程牵制者"
	return "练习对手"

func _role_feedback_color() -> Color:
	if tuning == null:
		return Color(1.0, 0.96, 0.88, 1.0)
	match tuning.archetype_id:
		&"practice_rusher":
			return Color("ffc07e")
		&"practice_skirmisher":
			return Color("8ceaff")
	return Color(1.0, 0.96, 0.88, 1.0)

func _attack_pattern_name() -> String:
	if tuning == null:
		return "攻击"
	var pattern_id := _current_attack_pattern_id()
	if pattern_id == G08EnemyTuning.PATTERN_SWEEP:
		if tuning.combo_followup_enabled:
			return "连环横扫 · %d/2" % _combo_step
		return "横扫"
	if pattern_id == G08EnemyTuning.PATTERN_FAN_VOLLEY:
		return "扇形飞弹"
	if pattern_id == SINGLE_BOLT_PATTERN:
		return "狭线点射"
	if pattern_id == LEADING_BOLT_PATTERN:
		return "预判点射"
	return "攻击"

func _next_attack_pattern_id() -> StringName:
	if tuning == null:
		return &""
	var configured_pattern := StringName(tuning.attack_pattern)
	if not varied_ranged_patterns or StringName(tuning.attack_style) != G08EnemyTuning.STYLE_RANGED \
		or configured_pattern != G08EnemyTuning.PATTERN_FAN_VOLLEY:
		return configured_pattern
	match attack_sequence % 3:
		0:
			return G08EnemyTuning.PATTERN_FAN_VOLLEY
		1:
			return SINGLE_BOLT_PATTERN
		_:
			return LEADING_BOLT_PATTERN

func _telegraph_aim_position() -> Vector2:
	if not _target_is_valid(target) or current_attack_pattern != LEADING_BOLT_PATTERN:
		return target.global_position if _target_is_valid(target) else global_position + facing
	var lead_velocity := target.velocity.limit_length(LEADING_BOLT_MAX_TARGET_SPEED)
	var safe_lead_distance := maxf(0.0, global_position.distance_to(target.global_position) - 12.0)
	var lead_offset := (lead_velocity * LEADING_BOLT_MAX_LEAD_SECONDS).limit_length(safe_lead_distance)
	return target.global_position + lead_offset

func _current_attack_pattern_id() -> StringName:
	if current_attack_pattern != &"":
		return current_attack_pattern
	return StringName(tuning.attack_pattern) if tuning != null else &""

func _projectile_count_for_pattern(pattern_id: StringName) -> int:
	if pattern_id == SINGLE_BOLT_PATTERN or pattern_id == LEADING_BOLT_PATTERN:
		return 1
	return maxi(1, tuning.volley_projectile_count) if tuning != null else 0

func _projectile_spread_for_pattern(pattern_id: StringName) -> float:
	if pattern_id == SINGLE_BOLT_PATTERN:
		return SINGLE_BOLT_SPREAD_DEGREES
	if pattern_id == LEADING_BOLT_PATTERN:
		return LEADING_BOLT_SPREAD_DEGREES
	return tuning.volley_spread_degrees if tuning != null else 0.0

func _telegraph_windup_seconds() -> float:
	if tuning != null and tuning.combo_followup_enabled \
		and _combo_followup_pending and _combo_step == 2:
		return tuning.combo_followup_windup_seconds
	return tuning.windup_seconds if tuning != null else 0.0

func _combo_followup_target_ready() -> bool:
	return tuning != null and _target_is_valid(target) \
		and global_position.distance_to(target.global_position) <= tuning.sensing_range \
		and _has_line_of_sight(target)

func _cancel_combo() -> void:
	_combo_followup_pending = false
	_combo_step = 1

func _closed_outline_to_polygon(points: PackedVector2Array) -> PackedVector2Array:
	var polygon := points.duplicate()
	if polygon.size() > 1 and polygon[0].is_equal_approx(polygon[polygon.size() - 1]):
		polygon.remove_at(polygon.size() - 1)
	return polygon

func _has_line_of_sight(candidate: PlayerEntity) -> bool:
	if candidate == null or not is_instance_valid(candidate) or not tuning.requires_line_of_sight:
		return true
	var query := PhysicsRayQueryParameters2D.create(global_position, candidate.global_position, 1)
	var result := get_world_2d().direct_space_state.intersect_ray(query)
	return result.is_empty()

func _attack_cue_is_on_screen() -> bool:
	var viewport := get_viewport()
	if viewport == null:
		return true
	# The viewport canvas transform remains meaningful without an active camera
	# (identity in camera-less scenes), so the same bounds check still applies.
	var viewport_rect := viewport.get_visible_rect().grow(-2.0)
	return _feedback_label_fits_viewport(attack_cue_label, viewport, viewport_rect) \
		and _feedback_label_fits_viewport(counter_cue_label, viewport, viewport_rect)

func _feedback_label_fits_viewport(label: Control, viewport: Viewport, viewport_rect: Rect2) -> bool:
	if label == null:
		return true
	var label_to_viewport := viewport.get_canvas_transform() * label.get_global_transform()
	var local_rect := Rect2(Vector2.ZERO, label.size)
	var corners := [
		local_rect.position,
		Vector2(local_rect.end.x, local_rect.position.y),
		local_rect.end,
		Vector2(local_rect.position.x, local_rect.end.y),
	]
	var bounds := Rect2(label_to_viewport * corners[0], Vector2.ZERO)
	for index in range(1, corners.size()):
		bounds = bounds.expand(label_to_viewport * corners[index])
	return viewport_rect.encloses(bounds)

func _transition(next_phase: StringName) -> void:
	if combat_brain == null or not combat_brain.initialized or defeated:
		return
	combat_brain.enable_state_by_name(String(next_phase))

func _on_state_changed(old_state: State, new_state: State) -> void:
	phase_changed.emit(old_state.name if old_state else &"", new_state.name if new_state else &"")

func _on_hp_changed(value: int) -> void:
	var previous := _last_hp
	_last_hp = value
	if value <= 0:
		_cancel_combo()
		_begin_down()
	elif value < previous:
		_cancel_combo()
		flash(0.9, hit_flash_seconds, Color(1.0, 0.18, 0.12, 1.0))
		if combat_brain != null and combat_brain.initialized and not defeated:
			_play_hurt_animation()
			_transition(&"stagger")

func _play_hurt_animation() -> void:
	if animation_tree == null:
		return
	var playback := animation_tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
	if playback == null:
		return
	is_hurting = true
	playback.start("hurt")

func _on_damage_received(
		source: Node2D,
		amount: int,
		technique_id: StringName,
		action_id: StringName
	) -> void:
	if amount > 0 and not defeated:
		_spawn_hit_spark(source)
		_spawn_damage_number(amount)
	hit_received.emit(source, amount, technique_id)
	hit_action_received.emit(source, amount, technique_id, action_id)

func _spawn_damage_number(amount: int) -> void:
	if amount <= 0 or defeated:
		return
	var number := Label.new()
	number.name = "G08DamageNumber_%d" % _damage_number_serial
	_damage_number_serial += 1
	number.text = "命中 · %s −%d" % [_role_display_name(), amount]
	var lane := _damage_number_serial % 3
	var row := int(_damage_number_serial / 3) % 2
	number.position = Vector2(-84.0 + float(lane - 1) * 18.0, -56.0 - float(row) * 16.0)
	number.size = Vector2(168.0, 24.0)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	number.focus_mode = Control.FOCUS_NONE
	number.z_index = 10
	number.add_theme_font_size_override("font_size", 11)
	number.add_theme_color_override("font_color", _role_feedback_color())
	number.add_theme_color_override("font_outline_color", Color(0.08, 0.035, 0.025, 1.0))
	number.add_theme_constant_override("outline_size", 4)
	add_child(number)
	var tween := number.create_tween()
	tween.set_parallel(true)
	tween.tween_property(number, "position:y", number.position.y - 30.0, DAMAGE_NUMBER_DURATION).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(number, "modulate:a", 0.0, DAMAGE_NUMBER_DURATION).set_delay(0.24)
	tween.chain().tween_callback(number.queue_free)

func _spawn_hit_spark(source: Node2D) -> void:
	var spark := Node2D.new()
	spark.name = "G08HitSpark"
	if source != null and is_instance_valid(source):
		var offset := to_local(source.global_position)
		if offset.length() > 12.0:
			offset = offset.normalized() * 10.0
		spark.position = offset
	spark.z_index = 6
	add_child(spark)
	var ring := Line2D.new()
	ring.width = 1.5
	ring.default_color = Color(1.0, 0.91, 0.62, 0.95)
	var ring_points := PackedVector2Array()
	for index in 8:
		ring_points.append(Vector2.RIGHT.rotated(TAU * float(index) / 8.0) * 5.0)
	ring.points = ring_points
	ring.closed = true
	spark.add_child(ring)
	var directions: Array[Vector2] = [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]
	for direction in directions:
		var spoke := Line2D.new()
		spoke.width = 2.0
		spoke.default_color = Color(1.0, 0.78, 0.28, 0.98)
		spoke.points = PackedVector2Array([direction * 7.0, direction * 12.0])
		spark.add_child(spoke)
	var tween := spark.create_tween()
	tween.set_parallel(true)
	tween.tween_property(spark, "scale", Vector2(1.45, 1.45), 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(spark, "modulate:a", 0.0, 0.14)
	tween.chain().tween_callback(spark.queue_free)

func _clear_hit_sparks() -> void:
	for child in get_children():
		if child is Node2D and child.name == "G08HitSpark":
			child.queue_free()

func _clear_damage_numbers() -> void:
	for child in get_children():
		if child is Label and child.name.begins_with("G08DamageNumber_"):
			child.queue_free()

func _begin_down() -> void:
	if defeated:
		return
	defeated = true
	set_counter_window_feedback(0.0)
	_cancel_combo()
	is_hurting = false
	stop()
	is_attacking = false
	attack_cooldown_timer.stop()
	_clear_practice_projectiles()
	_clear_hit_sparks()
	_clear_damage_numbers()
	_set_melee_hit_active(false)
	if combat_hurt_box != null:
		combat_hurt_box.set_deferred("monitoring", false)
		combat_hurt_box.set_deferred("monitorable", false)
	_hide_attack_indicator()
	visible = false
	if combat_brain != null and combat_brain.initialized:
		combat_brain.enable_state_by_name("down")
	else:
		visible = false
	practice_opponent_down.emit({
		"enemy_id": tuning.archetype_id if tuning else &"unknown_practice_enemy",
		"encounter_id": encounter_id,
		"outcome": &"practice_opponent_down",
		"canonical_effect": false,
		"progression_request": false,
		"reward_request": false,
	})

func _enter_down_state() -> void:
	stop()
	is_attacking = false
	visible = false

func reset_for_retry() -> void:
	if health_controller == null:
		return
	practice_stage_locked = false
	_clear_practice_projectiles()
	_clear_hit_sparks()
	_clear_damage_numbers()
	_hide_attack_indicator()
	_cancel_combo()
	current_combo_chain_id = 0
	current_attack_combo_beat = 0
	defeated = false
	set_counter_window_feedback(0.0)
	is_attacking = false
	is_hurting = false
	visible = true
	global_position = _spawn_position
	velocity = Vector2.ZERO
	target = null
	_committed_attack_direction = Vector2.RIGHT
	_last_hp = health_controller.max_hp
	health_controller.immortal = false
	health_controller.clear_recovery_invulnerability()
	health_controller.hp = health_controller.max_hp
	if combat_hurt_box != null:
		combat_hurt_box.set_deferred("monitoring", true)
		combat_hurt_box.set_deferred("monitorable", true)
	if combat_brain != null and combat_brain.initialized:
		combat_brain.enable_state_by_name("idle")
	practice_respawned.emit(tuning.archetype_id if tuning else &"unknown_practice_enemy")

## Holds a later target out of combat until its ordered practice stage begins.
## The target remains hittable so attacking it early still fails the challenge.
func set_practice_stage_locked(locked: bool) -> void:
	if defeated or practice_stage_locked == locked:
		return
	practice_stage_locked = locked
	target = null
	_cancel_combo()
	_set_melee_hit_active(false)
	_clear_practice_projectiles()
	_hide_attack_indicator()
	is_attacking = false
	attack_cooldown_timer.stop()
	stop()
	_transition(&"idle")

func reset_spawn_position(position: Vector2) -> void:
	_spawn_position = position
	global_position = position

func is_in_attack_range(candidate: PlayerEntity) -> bool:
	return tuning != null and _target_is_valid(candidate) \
		and global_position.distance_to(candidate.global_position) <= tuning.attack_range

func _clear_practice_projectiles() -> void:
	for candidate in get_tree().get_nodes_in_group("g08_practice_projectile"):
		if candidate is G08PracticeProjectile and (candidate as G08PracticeProjectile).attacker == self:
			candidate.queue_free()
