extends Node
## Physics-backed regressions for optional GAMEPLAY_ADAPTATION enemy patterns.

const PLAYER_SCENE := preload("res://entities/player/player.tscn")
const RUSHER_SCENE := preload("res://entities/enemies/g08/g08_practice_rusher.tscn")
const SKIRMISHER_SCENE := preload("res://entities/enemies/g08/g08_practice_skirmisher.tscn")
const ENCOUNTER_SCENE := preload("res://entities/enemies/g08/g08_optional_practice_encounter.tscn")
const STARTER_ENCOUNTER_SCENE := preload("res://entities/enemies/g08/g08_starter_practice_encounter.tscn")
const ADAPTER_SCENE := preload("res://entities/enemies/g08/g08_cultivation_combat_adapter.tscn")

var _passed := 0
var _failed := 0
var _player: PlayerEntity
var _adapter: G08CultivationCombatAdapter
var _test_camera: Camera2D


class DialogueStateProbe extends Node:
	var dialogue_open := false

	func is_dialogue_open() -> bool:
		return dialogue_open

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _run()
	print("G08_COMBAT_PATTERNS_RESULT passed=%d failed=%d" % [_passed, _failed])
	get_tree().paused = false
	get_tree().quit(0 if _failed == 0 else 1)

func _run() -> void:
	_test_camera = Camera2D.new()
	_test_camera.position = Vector2.ZERO
	add_child(_test_camera)
	_test_camera.make_current()
	_player = PLAYER_SCENE.instantiate() as PlayerEntity
	add_child(_player)
	await _wait_frames(3)
	_player.global_position = Vector2.ZERO
	_player.facing = Vector2.RIGHT
	_player.health_controller.max_hp = 100
	_player.health_controller.hp = 100
	_player.health_controller.immortal = false
	_player.mana = 100.0
	_player.max_mana = 100.0
	_player.stamina = 100.0
	_player.max_stamina = 100.0

	_adapter = ADAPTER_SCENE.instantiate() as G08CultivationCombatAdapter
	add_child(_adapter)
	var techniques: Array[StringName] = [
		G08CultivationCombatAdapter.WIND_ART,
		G08CultivationCombatAdapter.RO_YAN_STEP,
		G08CultivationCombatAdapter.FIREBALL,
	]
	_check("adapter uses the existing Host-supplied cultivation boundary",
		_adapter.configure(_player, 8, techniques).ok)
	_verify_record_debrief_precision()
	_verify_round_training_feedback()

	await _verify_hit_feedback()
	await _verify_spawn_leash()
	await _verify_sweep_and_pause()
	await _verify_melee_combo_rhythm()
	await _verify_ranged_los_volley_and_counter()
	await _verify_sequenced_counter_objective()
	await _verify_starter_practice_feedback()
	await _verify_defeat_retry_and_no_rewards()
	await _verify_home_leash_and_return()

func _verify_record_debrief_precision() -> void:
	var encounter := G08PracticeEncounter.new()
	encounter._best_clear_elapsed_seconds = 18.0
	encounter._best_clear_damage_taken = 1
	encounter._new_clear_record = true
	encounter._round_clear_record_comparison_available = true
	encounter._round_clear_record_previous_damage_taken = 2
	encounter._round_damage_taken = 1
	var tied_damage_improvement := encounter._best_clear_debrief_copy()
	_check("a tied-time lower-damage record explains the improvement instead of claiming a tie",
		tied_damage_improvement.contains("本场新纪录")
		and tied_damage_improvement.contains("显示用时同档 · 少受伤 1")
		and not tied_damage_improvement.contains("追平纪录"))
	encounter._round_clear_record_previous_damage_taken = 1
	encounter._round_damage_taken = 1
	encounter._round_clear_record_delta_seconds = 0.04
	var sub_tenth_faster := encounter._best_clear_debrief_copy()
	_check("a sub-tenth faster clear does not display a misleading 0.0-second delta",
		sub_tenth_faster.contains("快不足 0.1秒")
		and not sub_tenth_faster.contains("快 0.0秒"))
	encounter._round_clear_record_delta_seconds = -0.04
	encounter._new_clear_record = false
	encounter._round_clear_record_previous_damage_taken = 1
	encounter._round_damage_taken = 1
	var sub_tenth_slower := encounter._best_clear_debrief_copy()
	_check("a sub-tenth slower clear does not display a misleading 0.0-second delta",
		sub_tenth_slower.contains("慢不足 0.1秒")
		and not sub_tenth_slower.contains("慢 0.0秒"))
	encounter.free()

func _verify_round_training_feedback() -> void:
	var encounter := G08PracticeEncounter.new()
	add_child(encounter)
	encounter.player = _player
	encounter.priority_target_id = &"rusher"
	encounter.priority_target_name = "近战冲阵者"
	encounter.follow_up_target_id = &"skirmisher"
	encounter.follow_up_target_name = "远程牵制者"
	encounter._priority_order_failed = true
	_check("a missed target order points to the two opponents and their required sequence",
		encounter._round_training_feedback_copy().contains("先处理近战冲阵者，再转向远程牵制者"))
	encounter._priority_order_failed = false
	encounter._counter_goal_failed = true
	_check("a missed opening counter recommends the exact dodge-then-counter action",
		encounter._round_training_feedback_copy().contains("等近战冲阵者起手标记，再按 R 闪出攻击范围并按 A 反击"))
	encounter._counter_goal_failed = false
	encounter._follow_up_counter_goal_failed = true
	_check("a missed follow-up counter recommends evading its fan attack before countering",
		encounter._round_training_feedback_copy().contains("观察远程牵制者扇形起手，侧移避开后按 A 反击"))
	encounter._follow_up_counter_goal_failed = false
	encounter._round_damage_taken = 2
	_check("a damaged clear recommends reading attack marks and leaving their range",
		encounter._round_training_feedback_copy().contains("留意攻击标记，侧移离开范围"))
	encounter._round_damage_taken = 0
	encounter.counter_goal_required = true
	_check("a no-damage failed challenge does not receive a misleading speed recommendation",
		encounter._round_training_feedback_copy().contains("按阶段提示完成反击目标")
		and not encounter._round_training_feedback_copy().contains("无伤完成"))
	encounter.counter_goal_required = false
	_check("a qualified player can see the optional Fireball counter drill in the next-round advice",
		encounter._round_training_feedback_copy().contains("可选进阶")
		and encounter._round_training_feedback_copy().contains("F 练习火弹反击"))
	encounter._follow_up_fireball_counter_goal_met = true
	_check("the completed optional drill changes the debrief back to a speed challenge",
		encounter._round_training_feedback_copy().contains("无伤完成：下轮可挑战更快"))
	encounter.queue_free()

func _verify_spawn_leash() -> void:
	var enemy := SKIRMISHER_SCENE.instantiate() as G08PracticeEnemy
	enemy.process_mode = Node.PROCESS_MODE_PAUSABLE
	enemy.global_position = Vector2(100.0, 0.0)
	enemy.combat_brain.disabled = true
	add_child(enemy)
	await _wait_frames(3)
	var spawn := enemy._spawn_position
	var radius := enemy.tuning.sensing_range

	# The boundary itself remains inclusive, while a player just beyond it is
	# ignored even when still within the enemy-centered sensing distance.
	enemy.global_position = spawn + Vector2(50.0, 0.0)
	_player.global_position = spawn + Vector2(radius, 0.0)
	_check("practice opponent can sense a player exactly at its spawn radius",
		enemy._find_target_in_range() == _player)
	_player.global_position = spawn + Vector2(radius + 1.0, 0.0)
	_check("practice opponent ignores players outside its spawn radius",
		enemy.global_position.distance_to(_player.global_position) < radius
		and enemy._find_target_in_range() == null)

	# Apply an outward impulse at the edge and confirm the physical actor stays
	# inside its authored practice area instead of drifting into the route.
	_player.global_position = spawn
	enemy.global_position = spawn + Vector2(radius - 1.0, 0.0)
	enemy.velocity = Vector2(120.0, 0.0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_check("practice opponent movement is clamped to its spawn radius",
		enemy.global_position.distance_to(spawn) <= radius + 0.01
		and enemy.velocity.dot(Vector2.RIGHT) <= 0.01)

	# Leave the area after a ranged tell starts. No counter window or projectile
	# may be opened against a target the optional encounter can no longer sense.
	enemy.global_position = spawn + Vector2(100.0, 0.0)
	enemy.velocity = Vector2.ZERO
	_player.global_position = spawn + Vector2(130.0, 0.0)
	enemy.target = _player
	enemy.attack_cooldown_timer.stop()
	enemy.combat_brain.disabled = false
	enemy.combat_brain.enable_state_by_name("telegraph")
	await get_tree().physics_frame
	var projectiles: Array[G08PracticeProjectile] = []
	enemy.practice_projectile_launched.connect(func(projectile: G08PracticeProjectile): projectiles.append(projectile))
	var hp_before_exit := _player.health_controller.hp
	_player.global_position = spawn + Vector2(radius + 1.0, 0.0)
	_check("escaped target cannot open a ranged counter window",
		not enemy.can_be_counter_dodged_by(_player, enemy.tuning.counter_window_seconds))
	enemy._tick_telegraph()
	enemy._begin_strike()
	_check("leaving the practice radius cancels the telegraph without a hit or projectile",
		StringName(enemy.combat_brain.current_state.name) in [&"idle", &"return_to_spawn"]
		and enemy.target == null
		and not enemy.attack_indicator.visible
		and enemy.attack_collision_shape.disabled
		and projectiles.is_empty()
		and _player.health_controller.hp == hp_before_exit)
	enemy.queue_free()
	_player.global_position = Vector2.ZERO
	await get_tree().physics_frame

func _verify_sweep_and_pause() -> void:
	var enemy := RUSHER_SCENE.instantiate() as G08PracticeEnemy
	enemy.process_mode = Node.PROCESS_MODE_PAUSABLE
	enemy.global_position = Vector2(26.0, 0.0)
	var pattern_tells: Array[Dictionary] = []
	enemy.attack_pattern_telegraphed.connect(func(target: PlayerEntity, pattern_id: StringName, details: Dictionary):
		pattern_tells.append({"target": target, "pattern": pattern_id, "details": details.duplicate(true)}))
	add_child(enemy)
	await _wait_frames(3)
	_check("rusher declares the distinct GAMEPLAY_ADAPTATION sweep pattern",
		enemy.tuning.is_valid()
		and StringName(enemy.tuning.attack_pattern) == G08EnemyTuning.PATTERN_SWEEP
		and enemy.tuning.requires_line_of_sight
		and enemy.attack_collision_shape.shape is RectangleShape2D)
	await get_tree().create_timer(0.1).timeout
	_check("sweep telegraph exposes a locked footprint before impact",
		not pattern_tells.is_empty()
		and pattern_tells.back().pattern == G08EnemyTuning.PATTERN_SWEEP
		and pattern_tells.back().target == _player
		and enemy.attack_indicator.visible
		and enemy.attack_indicator.points.size() == 5
		and not bool(pattern_tells.back().details.get("canonical_effect", true)))
	_check("sweep warning names the pattern, counts down, and fills its marked danger area",
		enemy.attack_cue_label != null and enemy.attack_cue_label.visible
		and enemy.attack_cue_label.text.contains("近战冲阵者")
		and enemy.attack_cue_label.text.contains("横扫")
		and enemy.attack_cue_label.text.contains("R 闪出红区")
		and enemy.attack_cue_label.text.contains("秒后")
		and enemy.attack_danger_fill != null and enemy.attack_danger_fill.visible
		and enemy.attack_danger_fill.polygon.size() == enemy.attack_indicator.points.size() - 1)
	var sweep_shape := enemy.attack_collision_shape.shape as RectangleShape2D
	var sweep_center := enemy._committed_attack_direction * enemy.tuning.hitbox_offset
	var sweep_side := enemy._committed_attack_direction.orthogonal()
	var expected_sweep_corner := sweep_center \
		- enemy._committed_attack_direction * sweep_shape.size.x * 0.5 \
		- sweep_side * sweep_shape.size.y * 0.5
	_check("filled sweep footprint matches the collision-backed hitbox size",
		enemy.attack_indicator.points[0].is_equal_approx(expected_sweep_corner)
		and enemy.attack_danger_fill.polygon[0].is_equal_approx(expected_sweep_corner))
	var cue_text_before_countdown := enemy.attack_cue_label.text
	var pulse_alpha_before := enemy.attack_indicator.default_color.a
	var pulse_width_before := enemy.attack_indicator.width
	await get_tree().create_timer(0.20).timeout
	_check("committed danger footprint pulses through the windup",
		enemy.attack_indicator.visible
		and absf(enemy.attack_indicator.default_color.a - pulse_alpha_before) > 0.02
		and absf(enemy.attack_indicator.width - pulse_width_before) > 0.08)
	_check("readable attack cue countdown advances with the windup",
		enemy.attack_cue_label.visible and enemy.attack_cue_label.text != cue_text_before_countdown)
	var cover := StaticBody2D.new()
	cover.collision_layer = 1
	cover.collision_mask = 0
	var cover_shape := CollisionShape2D.new()
	var cover_rectangle := RectangleShape2D.new()
	cover_rectangle.size = Vector2(8.0, 80.0)
	cover_shape.shape = cover_rectangle
	cover.add_child(cover_shape)
	add_child(cover)
	cover.global_position = Vector2(13.0, 0.0)
	await get_tree().physics_frame
	var hp_before_occluded_tell := _player.health_controller.hp
	enemy._phase_elapsed = enemy.tuning.windup_seconds - 0.01
	enemy._tick_telegraph()
	_check("new terrain cover cancels a committed melee tell before collision can strike",
		enemy.combat_brain.current_state.name == "chase"
		and enemy.attack_collision_shape.disabled and not enemy.is_attacking
		and _player.health_controller.hp == hp_before_occluded_tell
		and enemy.attack_cue_label.visible and enemy.attack_cue_label.text.contains("地形挡住攻势"))
	cover.queue_free()
	await get_tree().physics_frame
	var hp_before_sweep := _player.health_controller.hp
	await get_tree().create_timer(enemy.tuning.windup_seconds + enemy.tuning.melee_active_seconds + 0.12).timeout
	_check("sweep damages the real Player HurtBox through enabled collision geometry",
		_player.health_controller.hp < hp_before_sweep
		and enemy.health_controller.hp == enemy.health_meter.current_hp)

	# Pause while a fresh tell is active. The always-running test node can observe
	# the frozen, pausable combat actor without keeping its descendants active.
	_player.health_controller.hp = _player.health_controller.max_hp
	_player.health_controller.immortal = false
	_player.health_controller.clear_recovery_invulnerability()
	enemy.reset_for_retry()
	enemy.attack_cooldown_timer.stop()
	enemy.combat_brain.enable_state_by_name("telegraph")
	var phase_before_pause := enemy._phase_elapsed
	var hp_before_pause := _player.health_controller.hp
	var mana_before_pause := _player.mana
	var stamina_before_pause := _player.stamina
	var position_before_pause := _player.global_position
	get_tree().paused = true
	var paused_actions: Array[Dictionary] = [
		_adapter.handle_technique_action(G08CultivationCombatAdapter.WIND_ART),
		_adapter.handle_technique_action(G08CultivationCombatAdapter.RO_YAN_STEP, Vector2.RIGHT),
		_adapter.handle_technique_action(G08CultivationCombatAdapter.FIREBALL),
		_adapter.handle_practice_strike(Vector2.RIGHT),
	]
	await get_tree().create_timer(0.18, true).timeout
	_check("pause freezes the telegraph phase and prevents a queued sweep hit",
		StringName(enemy.combat_brain.current_state.name) == &"telegraph"
		and is_equal_approx(enemy._phase_elapsed, phase_before_pause)
		and _player.health_controller.hp == hp_before_pause)
	_check("pause rejects W/R/F/A without charging resources or scheduling an action",
		paused_actions.all(func(result: Dictionary): return not result.ok and result.code == "paused")
		and is_equal_approx(_player.mana, mana_before_pause)
		and is_equal_approx(_player.stamina, stamina_before_pause)
		and _player.global_position == position_before_pause)
	get_tree().paused = false
	await get_tree().create_timer(0.05).timeout
	_check("unpausing does not replay a rejected combat input",
		_player.global_position == position_before_pause
		and is_equal_approx(_player.mana, mana_before_pause)
		and is_equal_approx(_player.stamina, stamina_before_pause)
		and _player.input_enabled)
	enemy.combat_brain.disabled = true

	# A properly timed vertical step clears the committed horizontal sweep while
	# staying close enough to counter the attacker. Freeze the surrounding world
	# after the live-AI hit above so its body cannot move into the controlled step.
	_adapter.tuning.step_distance = 30.0
	enemy.combat_brain.disabled = true
	enemy.set_physics_process(false)
	enemy.is_attacking = true
	enemy.reset_for_retry()
	_check("practice retry clears a stale attack animation flag before the next tell",
		not enemy.is_attacking and not enemy.attack_indicator.visible)
	enemy.global_position = Vector2(17.0, 0.0)
	enemy.velocity = Vector2.ZERO
	enemy.attack_cooldown_timer.stop()
	enemy.target = _player
	enemy.combat_brain.disabled = false
	enemy.combat_brain.enable_state_by_name("telegraph")
	enemy.combat_brain.disabled = true
	enemy._phase_elapsed = enemy.tuning.windup_seconds - 0.04
	var sweep_forward := enemy._committed_attack_direction.normalized()
	var marked_sweep_center := enemy.global_position + sweep_forward * enemy.tuning.hitbox_offset
	var marked_sweep_side := sweep_forward.orthogonal()
	_check("counter safety follows the real sweep footprint and its clearance margin",
		enemy.is_inside_committed_attack_area(marked_sweep_center)
		and not enemy.is_inside_committed_attack_area(
			marked_sweep_center + marked_sweep_side * (enemy.attack_collision_shape.shape.size.y * 0.5 + 28.0)))
	_player.global_position = Vector2.ZERO
	_player.velocity = Vector2.ZERO
	_player.input_enabled = true
	var opened_counters: Array[G08PracticeEnemy] = []
	_adapter.counter_window_opened.connect(func(target: G08PracticeEnemy, _duration: float): opened_counters.append(target))
	var hp_before_dodge := _player.health_controller.hp
	var dodge := _adapter.handle_technique_action(
		G08CultivationCombatAdapter.RO_YAN_STEP,
		Vector2.UP
	)
	await get_tree().physics_frame
	enemy._begin_strike()
	_check("strike release briefly flashes the committed footprint",
		enemy.attack_indicator.visible
		and enemy.attack_indicator.default_color.g > 0.9
		and enemy.attack_indicator.default_color.b > 0.7)
	await get_tree().create_timer(0.22).timeout
	_check("R physically evades the committed sweep and opens its brief counter window",
		dodge.ok and not opened_counters.is_empty() and opened_counters.back() == enemy
		and _player.health_controller.hp == hp_before_dodge
		and _player.get_node("HurtBox").monitoring
		and _adapter.step_trail.default_color.g < 0.9)
	_player.facing = _player.global_position.direction_to(enemy.global_position)
	var counter_hp := enemy.health_controller.hp
	var counter := _adapter.handle_practice_strike(_player.facing)
	await get_tree().create_timer(0.08).timeout
	_check("A consumes the sweep counter once and deals collision-backed bonus damage",
		counter.ok and counter.code == "counter_strike" and counter.counter
		and enemy.health_controller.hp < counter_hp)
	var enemy_animation := enemy.animation_tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
	_check("a successful A strike shows the enemy's existing hurt animation during stagger",
		enemy.is_hurting and enemy_animation != null
		and enemy_animation.get_current_node() == &"hurt")
	_adapter.tuning.step_distance = 48.0
	enemy.queue_free()
	await get_tree().physics_frame

func _verify_melee_combo_rhythm() -> void:
	_player.global_position = Vector2.ZERO
	_player.velocity = Vector2.ZERO
	_player.health_controller.hp = _player.health_controller.max_hp
	_player.health_controller.immortal = false
	_player.health_controller.clear_recovery_invulnerability()
	var enemy := RUSHER_SCENE.instantiate() as G08PracticeEnemy
	enemy.global_position = Vector2(26.0, 0.0)
	var tells: Array[Dictionary] = []
	enemy.attack_pattern_telegraphed.connect(func(target: PlayerEntity, pattern_id: StringName, details: Dictionary):
		tells.append({"target": target, "pattern": pattern_id, "details": details.duplicate(true),
			"cue": enemy.attack_cue_label.text if enemy.attack_cue_label != null else "",
			"distance": enemy.global_position.distance_to(target.global_position)}))
	add_child(enemy)
	await _wait_frames(3)
	var player_hurt_box := _player.get_node("HurtBox") as Area2D
	var sweep_hit_box := enemy.get_node("HitBox") as Area2D
	var sweep_entry_sequences: Array[int] = []
	var second_beat_entry: Dictionary = {}
	var capture_sweep_entry := func(area: Area2D):
		if is_instance_valid(sweep_hit_box) and area == sweep_hit_box:
			var sequence := enemy.attack_sequence
			sweep_entry_sequences.append(sequence)
			if sequence == 2:
				second_beat_entry["sequence"] = sequence
				second_beat_entry["shape_disabled"] = enemy.attack_collision_shape.disabled
				second_beat_entry["cooldown"] = enemy.attack_cooldown_timer.time_left
	player_hurt_box.area_entered.connect(capture_sweep_entry)
	var hp_before_first_beat := _player.health_controller.hp
	await get_tree().create_timer(enemy.tuning.windup_seconds + enemy.tuning.melee_active_seconds + 0.12).timeout
	_check("rusher starts its authored two-beat sweep from the normal encounter AI",
		enemy.tuning.is_valid() and enemy.tuning.combo_followup_enabled
		and enemy.attack_sequence == 1 and not tells.is_empty()
		and tells[0].details.combo_beat == 1
		and is_equal_approx(float(tells[0].details.windup_seconds), enemy.tuning.windup_seconds))
	_check("first combo beat uses the real sweep hitbox against the player HurtBox",
		_player.health_controller.hp < hp_before_first_beat)
	var saw_disabled_between_beats := false
	for _frame in 120:
		_player.global_position = enemy.global_position + enemy.facing.normalized() * 20.0
		_player.velocity = Vector2.ZERO
		if enemy.attack_sequence == 1 and enemy.attack_collision_shape.disabled:
			saw_disabled_between_beats = true
		if tells.size() >= 2:
			break
		await get_tree().physics_frame
	_check("follow-up telegraph clearly identifies a faster second beat",
		tells.size() >= 2 and tells[1].target == _player
		and tells[1].pattern == G08EnemyTuning.PATTERN_SWEEP
		and tells[1].details.combo_beat == 2
		and float(tells[1].details.windup_seconds) < float(tells[0].details.windup_seconds)
		and float(tells[1].distance) <= enemy.tuning.attack_range + 4.0
		and String(tells[1].cue).contains("2/2"))
	var hp_before_second_beat := _player.health_controller.hp
	var second_beat_hp_values: Array[int] = []
	var capture_second_beat_hp := func(value: int) -> void:
		if enemy.attack_sequence == 2:
			second_beat_hp_values.append(value)
	_player.health_controller.hp_changed.connect(capture_second_beat_hp)
	# Hold the target at the authored strike distance so this check measures the
	# second hitbox activation, not knockback drift into the AI's range+4 commit
	# tolerance. Wait for the real HurtBox re-entry instead of assuming a fixed
	# number of physics frames is enough for Area2D overlap refresh.
	var second_beat_collision_observed := false
	for _frame in 120:
		_player.global_position = enemy.global_position + enemy.facing.normalized() * 20.0
		_player.velocity = Vector2.ZERO
		if enemy.attack_sequence == 1 and enemy.attack_collision_shape.disabled:
			saw_disabled_between_beats = true
		if not second_beat_entry.is_empty():
			second_beat_collision_observed = true
			break
		await get_tree().physics_frame
	if _player.health_controller.hp_changed.is_connected(capture_second_beat_hp):
		_player.health_controller.hp_changed.disconnect(capture_second_beat_hp)
	_check("second beat disables between hits and re-enters the real HurtBox",
		second_beat_collision_observed
		and second_beat_entry.get("sequence", 0) == 2
		and saw_disabled_between_beats
		and sweep_entry_sequences.count(1) == 1
		and sweep_entry_sequences.count(2) == 1
		and not bool(second_beat_entry.get("shape_disabled", true))
		and float(second_beat_entry.get("cooldown", 0.0)) > enemy.tuning.melee_active_seconds
		and not second_beat_hp_values.is_empty()
		and second_beat_hp_values[0] < hp_before_second_beat)
	player_hurt_box.area_entered.disconnect(capture_sweep_entry)
	_verify_combo_recovery_is_scoped(enemy, player_hurt_box)
	enemy.queue_free()
	await get_tree().physics_frame
	_player.health_controller.hp = _player.health_controller.max_hp

func _verify_combo_recovery_is_scoped(enemy: G08PracticeEnemy, player_hurt_box: HurtBox) -> void:
	_player.health_controller.hp = _player.health_controller.max_hp
	_player.health_controller.immortal = false
	_player.health_controller.clear_recovery_invulnerability()
	enemy.current_combo_chain_id = 9001
	enemy.current_attack_combo_beat = 1
	var sweep_hit_box := enemy.get_node("HitBox") as G08CombatHitBox
	sweep_hit_box.configure(enemy, 3, &"practice_sweep")
	var hp_before_first := _player.health_controller.hp
	player_hurt_box._on_hitbox_entered(sweep_hit_box)
	_check("first practice combo hit starts the normal recovery iframe",
		_player.health_controller.hp == hp_before_first - 3 and _player.health_controller.immortal)
	var unrelated_source := Node2D.new()
	unrelated_source.name = "UnrelatedDamageSource"
	add_child(unrelated_source)
	var unrelated_hit_box := HitBox.new()
	unrelated_hit_box.hp_change = -2
	unrelated_source.add_child(unrelated_hit_box)
	var hp_before_unrelated := _player.health_controller.hp
	player_hurt_box._on_hitbox_entered(unrelated_hit_box)
	_check("unrelated damage cannot clear recovery immunity or use the combo allowance",
		_player.health_controller.hp == hp_before_unrelated and _player.health_controller.immortal)
	enemy.current_attack_combo_beat = 2
	sweep_hit_box.configure(enemy, 3, &"practice_sweep")
	var hp_before_second := _player.health_controller.hp
	player_hurt_box._on_hitbox_entered(sweep_hit_box)
	_check("same-chain second beat cannot reuse allowance after unrelated damage",
		_player.health_controller.hp == hp_before_second and _player.health_controller.immortal)
	unrelated_source.queue_free()
	_player.health_controller.immortal = false
	_player.health_controller.clear_recovery_invulnerability()

func _verify_ranged_los_volley_and_counter() -> void:
	var enemy := SKIRMISHER_SCENE.instantiate() as G08PracticeEnemy
	enemy.process_mode = Node.PROCESS_MODE_PAUSABLE
	enemy.global_position = Vector2(100.0, 0.0)
	enemy.combat_brain.disabled = true
	add_child(enemy)
	await _wait_frames(3)
	_check("skirmisher declares a ranged fan-volley pattern distinct from the sweep",
		enemy.tuning.is_valid()
		and StringName(enemy.tuning.attack_pattern) == G08EnemyTuning.PATTERN_FAN_VOLLEY
		and enemy.tuning.volley_projectile_count == 3
		and enemy.tuning.requires_line_of_sight)
	_check("ranged target acquisition enforces its authored attack range",
		enemy._find_target_in_range() == _player)
	var viewport_size := get_viewport().get_visible_rect().size
	enemy.global_position = Vector2(0.0, -viewport_size.y * 0.5 + 42.0)
	enemy.target = _player
	enemy.combat_brain.disabled = false
	enemy.combat_brain.enable_state_by_name("chase")
	_test_camera.enabled = false
	await get_tree().physics_frame
	_check("camera-less viewport still blocks a fully off-screen enemy tell",
		get_viewport().get_camera_2d() == null
		and enemy.combat_brain.current_state.name == "chase"
		and not enemy.attack_cue_label.visible)
	_test_camera.enabled = true
	_test_camera.make_current()
	_check("ranged enemy inside range waits instead of attacking with an off-screen warning",
		enemy.combat_brain.current_state.name == "chase"
		and not enemy.attack_cue_label.visible
		and enemy.global_position.distance_to(_player.global_position) <= enemy.tuning.attack_range)
	var near_top_y := -viewport_size.y * 0.5 + 101.0
	enemy.global_position = Vector2(100.0, near_top_y)
	_player.global_position = Vector2(0.0, near_top_y)
	_check("ranged warning is held when its follow-up counter prompt would clip above the viewport",
		not enemy._attack_cue_is_on_screen())
	enemy.global_position.y += 3.0
	_check("ranged and counter prompts pass the viewport check once both fit",
		enemy._attack_cue_is_on_screen())
	enemy.global_position.y = near_top_y
	enemy.combat_brain.enable_state_by_name("chase")
	await get_tree().physics_frame
	_check("ranged opponent does not begin a top-edge attack with a clipped counter prompt",
		enemy.combat_brain.current_state.name == "chase"
		and not enemy.attack_cue_label.visible)
	enemy.combat_brain.disabled = true
	_player.global_position = Vector2.ZERO
	enemy.global_position = Vector2(300.0, 0.0)
	_check("ranged opponent cannot acquire a player outside sensing range",
		enemy._find_target_in_range() == null)
	enemy.global_position = Vector2(100.0, 0.0)
	enemy.target = _player

	var wall := StaticBody2D.new()
	wall.collision_layer = 1
	wall.collision_mask = 0
	var wall_shape := CollisionShape2D.new()
	var wall_rectangle := RectangleShape2D.new()
	wall_rectangle.size = Vector2(8.0, 80.0)
	wall_shape.shape = wall_rectangle
	wall.add_child(wall_shape)
	add_child(wall)
	wall.global_position = Vector2(50.0, 0.0)
	await get_tree().physics_frame
	_check("ranged line query rejects acquisition through a world-block collider",
		enemy._find_target_in_range() == null)
	var blocked_projectiles: Array[G08PracticeProjectile] = []
	enemy.practice_projectile_launched.connect(func(projectile: G08PracticeProjectile): blocked_projectiles.append(projectile))
	enemy.target = _player
	enemy.combat_brain.disabled = false
	enemy.combat_brain.enable_state_by_name("telegraph")
	_check("fan warning names the pattern and marks the full projectile travel reach",
		enemy.attack_cue_label.visible and enemy.attack_cue_label.text.contains("远程牵制者")
		and enemy.attack_cue_label.text.contains("扇形飞弹")
		and enemy.attack_cue_label.text.contains("R 侧移避弹")
		and enemy.attack_danger_fill.visible
		and is_equal_approx(enemy.attack_indicator.points[2].length(), enemy.tuning.projectile_max_distance))
	_check("ranged warning sits in the lower lane, centered over its attacker",
		enemy.attack_cue_label.position.y > -100.0
		and is_equal_approx(enemy.attack_cue_label.position.x + enemy.attack_cue_label.size.x * 0.5, 0.0))
	enemy._tick_telegraph()
	_check("ranged telegraph gives immediate feedback when terrain blocks the volley",
		enemy.combat_brain.current_state.name == "chase"
		and enemy.attack_cue_label.visible and enemy.attack_cue_label.text.contains("地形挡住攻势"))
	var blocked_feedback_remaining := enemy._blocked_attack_feedback_remaining
	enemy._hide_attack_indicator()
	_check("blocked-attack feedback survives chase-phase indicator cleanup",
		enemy.attack_cue_label.visible and enemy.attack_cue_label.text.contains("地形挡住攻势")
		and is_equal_approx(enemy._blocked_attack_feedback_remaining, blocked_feedback_remaining))
	enemy.tick_phase(&"chase", blocked_feedback_remaining - 0.05)
	_check("blocked-attack feedback stays visible until its timer expires",
		enemy.attack_cue_label.visible and enemy._blocked_attack_feedback_remaining > 0.0)
	enemy.tick_phase(&"chase", 0.06)
	_check("blocked-attack feedback hides when its timer expires",
		not enemy.attack_cue_label.visible and is_zero_approx(enemy._blocked_attack_feedback_remaining))
	var hp_before_blocked_telegraph := _player.health_controller.hp
	await get_tree().create_timer(enemy.tuning.windup_seconds + 0.2).timeout
	_check("world-blocked telegraph cancels without launching or damaging",
		blocked_projectiles.is_empty() and _player.health_controller.hp == hp_before_blocked_telegraph
		and not enemy.attack_cue_label.visible)
	wall.queue_free()
	await get_tree().physics_frame
	await get_tree().create_timer(0.2).timeout
	enemy.combat_brain.disabled = true
	enemy.set_physics_process(false)
	enemy.reset_for_retry()

	# Start a live, locked volley at close range; dodge diagonally behind the
	# committed aim line while remaining within the adapter's contact counter.
	_player.global_position = Vector2.ZERO
	_player.velocity = Vector2.ZERO
	_player.input_enabled = true
	_player.health_controller.hp = _player.health_controller.max_hp
	_player.health_controller.immortal = false
	_player.health_controller.clear_recovery_invulnerability()
	_adapter.tuning.step_distance = 48.0
	enemy.global_position = Vector2(45.0, 0.0)
	enemy.velocity = Vector2.ZERO
	enemy.attack_cooldown_timer.stop()
	enemy.target = _player
	enemy.combat_brain.disabled = true
	var ranged_tells: Array[Dictionary] = []
	var launched: Array[G08PracticeProjectile] = []
	enemy.attack_pattern_telegraphed.connect(func(target: PlayerEntity, pattern_id: StringName, details: Dictionary):
		ranged_tells.append({"target": target, "pattern": pattern_id, "details": details.duplicate(true)}))
	enemy.practice_projectile_launched.connect(func(projectile: G08PracticeProjectile): launched.append(projectile))
	enemy.combat_brain.disabled = false
	enemy.combat_brain.enable_state_by_name("telegraph")
	enemy.combat_brain.disabled = true
	enemy._phase_elapsed = enemy.tuning.windup_seconds - 0.04
	var opened_counters: Array[G08PracticeEnemy] = []
	_adapter.counter_window_opened.connect(func(target: G08PracticeEnemy, _duration: float): opened_counters.append(target))
	var hp_before_dodge := _player.health_controller.hp
	var dodge := _adapter.handle_technique_action(
		G08CultivationCombatAdapter.RO_YAN_STEP,
		Vector2(0.8, -0.6)
	)
	await get_tree().physics_frame
	enemy._begin_strike()
	await get_tree().create_timer(0.18).timeout
	_check("fan-volley telegraph is distinct, locked, and emits three physical shots",
		not ranged_tells.is_empty()
		and ranged_tells.back().pattern == G08EnemyTuning.PATTERN_FAN_VOLLEY
		and enemy.attack_cue_label.text.contains("远程牵制者")
		and enemy.attack_cue_label.text.contains("扇形飞弹！")
		and enemy.attack_indicator.points.size() == 5
		and launched.size() == enemy.tuning.volley_projectile_count
		and launched.all(func(projectile: G08PracticeProjectile): return is_instance_valid(projectile)))
	_check("R evades the committed fan and the projectile pattern grants a counter window",
		dodge.ok and opened_counters.has(enemy)
		and _player.health_controller.hp == hp_before_dodge
		and _player.get_node("HurtBox").monitoring)
	_player.facing = _player.global_position.direction_to(enemy.global_position)
	var counter := _adapter.handle_practice_strike(_player.facing)
	var hp_before_ranged_counter := enemy.health_controller.hp
	await get_tree().create_timer(0.08).timeout
	_check("ranged counter is target-locked and physically damages only the attacker",
		counter.ok and counter.code == "counter_strike" and counter.counter
		and enemy.health_controller.hp < hp_before_ranged_counter)
	await get_tree().create_timer(0.4).timeout
	_check("evaded fan projectiles do not damage the player after the committed aim passes",
		_player.health_controller.hp == hp_before_dodge)

	# A straight-line dash along the fan stays in the marked volley lane. It moves
	# far enough to satisfy the old distance check, but must not earn a counter.
	await get_tree().create_timer(_adapter.tuning.step_cooldown_seconds).timeout
	_adapter._clear_counter_window()
	enemy.combat_brain.disabled = true
	enemy.reset_for_retry()
	_player.global_position = Vector2.ZERO
	_player.velocity = Vector2.ZERO
	_player.input_enabled = true
	_player.health_controller.hp = _player.health_controller.max_hp
	_player.health_controller.immortal = false
	_player.health_controller.clear_recovery_invulnerability()
	enemy.global_position = Vector2(45.0, 0.0)
	enemy.target = _player
	enemy.facing = Vector2.LEFT
	enemy.combat_brain.enable_state_by_name("telegraph")
	enemy.combat_brain.disabled = true
	enemy._phase_elapsed = enemy.tuning.windup_seconds - 0.04
	var unsafe_step_direction := enemy._committed_attack_direction.normalized()
	enemy.global_position = _player.global_position - unsafe_step_direction * 45.0
	var unsafe_dodge_results: Array[Dictionary] = []
	_adapter.step_resolved.connect(func(result: Dictionary):
		if result.get("stage") == &"resolved":
			unsafe_dodge_results.append(result.duplicate(true)))
	var open_count_before_unsafe_step := opened_counters.size()
	var player_hp_before_unsafe_step := _player.health_controller.hp
	var unsafe_dodge := _adapter.handle_technique_action(
		G08CultivationCombatAdapter.RO_YAN_STEP, unsafe_step_direction)
	await get_tree().physics_frame
	enemy._begin_strike()
	await get_tree().create_timer(0.18).timeout
	_check("R along the marked fan lane moves but cannot open its counter window",
		unsafe_dodge.ok and unsafe_dodge_results.size() == 1
		and not unsafe_dodge_results[0].counter_opened
		and unsafe_dodge_results[0].counter_feedback == &"inside_attack_area"
		and enemy.is_inside_committed_attack_area(_player.global_position)
		and opened_counters.size() == open_count_before_unsafe_step)
	await get_tree().create_timer(0.32).timeout
	_check("staying in the volley lane exposes the player to its actual projectiles",
		_player.health_controller.hp < player_hp_before_unsafe_step)

	# Reposition for a live center projectile and prove damage comes from its
	# child Area2D/HurtBox overlap, not a direct test callback.
	enemy.reset_for_retry()
	enemy.global_position = Vector2(100.0, 0.0)
	enemy.attack_cooldown_timer.stop()
	_player.global_position = Vector2.ZERO
	_player.velocity = Vector2.ZERO
	_player.health_controller.hp = _player.health_controller.max_hp
	_player.health_controller.immortal = false
	_player.health_controller.clear_recovery_invulnerability()
	enemy.combat_brain.disabled = false
	enemy.combat_brain.enable_state_by_name("recovery")
	enemy.combat_brain.enable_state_by_name("idle")
	var hp_before_volley := _player.health_controller.hp
	await get_tree().create_timer(enemy.tuning.windup_seconds + 0.65).timeout
	_check("center projectile overlaps the Player HurtBox and changes real HP",
		launched.size() >= enemy.tuning.volley_projectile_count * 2
		and _player.health_controller.hp < hp_before_volley)

	var sequence_before_dead_attack := enemy.attack_sequence
	var launches_before_dead_attack := launched.size()
	enemy.health_controller.immortal = false
	enemy.health_controller.hp = 0
	enemy._begin_strike()
	await get_tree().process_frame
	_check("defeated ranged opponent cannot commit a stale attack or emit another volley",
		enemy.defeated and enemy.attack_sequence == sequence_before_dead_attack
		and launched.size() == launches_before_dead_attack)
	enemy.combat_brain.disabled = true

func _verify_sequenced_counter_objective() -> void:
	var encounter := ENCOUNTER_SCENE.instantiate() as G08PracticeEncounter
	encounter.global_position = Vector2(1200.0, 1200.0)
	add_child(encounter)
	await _wait_frames(3)
	var objective_panel := encounter.get_node("PracticeObjectiveLayer/PracticeObjectiveScreen/PracticeObjectivePanel") as PanelContainer
	encounter.practice_ended.connect(func(ended_id: StringName, _reason: StringName) -> void:
		if ended_id == encounter.encounter_id:
			encounter.set_advanced_objective_hud_status_slot(false)
	)
	var rusher := encounter.enemies[0]
	var skirmisher := encounter.enemies[1]
	rusher.combat_brain.disabled = true
	skirmisher.combat_brain.disabled = true
	_player.health_controller.hp = _player.health_controller.max_hp
	_player.health_controller.clear_recovery_invulnerability()
	var resolutions: Array[Dictionary] = []
	encounter.practice_resolution_requested.connect(func(request: Dictionary): resolutions.append(request.duplicate(true)))
	_check("advanced sparring begins with a second counter objective visible",
		encounter.begin(_player).ok
		and encounter._objective_label.text.contains("阶段1")
		and encounter._objective_label.text.contains(encounter.priority_target_name)
		and encounter._objective_label.text.contains("生命")
		and encounter._objective_label.text.contains("横扫红框")
		and encounter._objective_label.text.contains("距"))
	await get_tree().process_frame
	var compact_style := encounter._objective_panel.get_theme_stylebox("panel") as StyleBoxFlat
	_check("active sequenced objective uses four readable lines at default text size",
		encounter._objective_panel.custom_minimum_size == Vector2(192.0, 96.0)
		and encounter._objective_label.text.count("\n") == 3
		and encounter._objective_label.get_line_count() <= 4
		and encounter._objective_label.get_visible_line_count() == encounter._objective_label.get_line_count()
		and compact_style != null and compact_style.bg_color.a <= 0.85)
	var objective_base_font := encounter._objective_label.get_theme_font_size("font_size")
	encounter._objective_label.add_theme_font_size_override(
		"font_size", roundi(float(objective_base_font) * 1.4))
	await get_tree().process_frame
	_check("active sequenced objective stays within four visible lines at 140 percent text",
		encounter._objective_label.get_line_count() <= 4
		and encounter._objective_label.get_visible_line_count() == encounter._objective_label.get_line_count())
	_check("optional no-damage, Fireball drill and fastest record stay off the active card",
		not encounter._objective_label.text.contains("无伤")
		and not encounter._objective_label.text.contains("F火弹术")
		and not encounter._objective_label.text.contains("最快"))
	encounter._objective_label.add_theme_font_size_override("font_size", objective_base_font)
	await get_tree().process_frame
	encounter.set_advanced_objective_hud_status_slot(true, Vector2(8.0, 8.0))
	await get_tree().process_frame
	var status_slot_rect := objective_panel.get_global_rect()
	_check("advanced objective can occupy the upper-left status-card slot while active",
		status_slot_rect.position.is_equal_approx(Vector2(8.0, 8.0))
		and objective_panel.anchor_left == 0.0 and objective_panel.anchor_right == 0.0)
	encounter._set_sequenced_objective_compact(false)
	await get_tree().process_frame
	_check("expanded retry/debrief sizing stays in the selected status slot",
		objective_panel.custom_minimum_size == Vector2(216.0, 108.0)
		and objective_panel.get_global_rect().position.is_equal_approx(Vector2(8.0, 8.0)))
	encounter._refresh_priority_objective()
	_adapter.step_resolved.emit({
		"stage": &"resolved", "counter_opened": false, "counter_feedback": &"inside_attack_area"
	})
	_check("the sparring objective explains that R must leave the marked attack area",
		encounter._objective_label.text.contains("按R闪出预警区"))
	encounter._counter_feedback_text = ""
	encounter._counter_feedback_time = 0.0
	encounter._refresh_priority_objective()
	_adapter.step_resolved.emit({
		"stage": &"resolved", "counter_opened": false, "counter_feedback": &"no_telegraph"
	})
	_check("a failed R step tells the player to wait for the opponent's attack mark",
		encounter._objective_label.text.contains("等标记出招再按R"))
	_adapter.unlocked_techniques.erase(G08CultivationCombatAdapter.FIREBALL)
	encounter._refresh_priority_objective()
	_check("without the Host-confirmed Fireball unlock, the active card keeps concise A counter guidance",
		encounter._objective_label.text.contains("阶段1")
		and not encounter._objective_label.text.contains("F火弹术")
		and not encounter._objective_label.text.contains("无伤"))
	_adapter.unlocked_techniques.append(G08CultivationCombatAdapter.FIREBALL)
	encounter._refresh_priority_objective()
	_check("the Host-confirmed Fireball unlock stays out of the active objective copy",
		encounter._objective_label.text.contains("阶段1")
		and not encounter._objective_label.text.contains("F火弹术"))
	_adapter._clear_counter_window()
	encounter._on_opponent_hit_received(_player, 5, &"weapon", rusher)
	_check("an ordinary weapon hit does not satisfy the first counter objective",
		not encounter._counter_goal_met)
	_adapter._counter_target = skirmisher
	_adapter.counter_window_remaining = 0.6
	encounter._on_opponent_hit_received(_player, 5, &"weapon", rusher)
	_check("a weapon hit on another opponent cannot consume the committed counter window",
		not encounter._counter_goal_met and is_equal_approx(_adapter.counter_window_remaining, 0.6))
	_adapter._counter_target = rusher
	encounter._on_opponent_hit_received(_player, 5, &"weapon", rusher)
	_check("a native weapon hit on the committed target consumes the window and counts as the first counter",
		encounter._counter_goal_met and is_zero_approx(_adapter.counter_window_remaining))
	rusher.health_controller.immortal = false
	rusher.health_controller.change_hp(-rusher.health_controller.hp, "sequence_runner")
	await _wait_frames(2)
	_check("landing the first counter and defeating its target opens the ranged follow-up stage",
		encounter._priority_target_completed and encounter._counter_goal_met
		and encounter._objective_label.text.contains("阶段2")
		and encounter._objective_label.text.contains("远程牵制者")
		and encounter._objective_label.text.contains("开窗"))
	var follow_base_font := encounter._objective_label.get_theme_font_size("font_size")
	encounter._objective_label.add_theme_font_size_override(
		"font_size", roundi(float(follow_base_font) * 1.4))
	await get_tree().process_frame
	_check("ranged follow-up objective stays within four visible lines at 140 percent text",
		encounter._objective_label.text.count("\n") == 3
		and encounter._objective_label.get_line_count() <= 4
		and encounter._objective_label.get_visible_line_count() == encounter._objective_label.get_line_count())
	encounter._objective_label.add_theme_font_size_override("font_size", follow_base_font)
	_player.global_position = skirmisher.global_position + Vector2(-36.0, 0.0)
	_player.facing = Vector2.RIGHT
	_adapter.fireball_cooldown_remaining = 0.0
	_adapter._counter_target = skirmisher
	_adapter.counter_window_remaining = 0.6
	var follow_up_hp_before_fireball := skirmisher.health_controller.hp
	var fireball_counter_result := _adapter.handle_technique_action(G08CultivationCombatAdapter.FIREBALL)
	await _wait_frames(2)
	_check("the optional Fireball drill counts only its real target-locked counter hit",
		fireball_counter_result.ok and fireball_counter_result.counter
		and skirmisher.health_controller.hp < follow_up_hp_before_fireball
		and encounter._follow_up_fireball_counter_goal_met
		and not encounter._objective_label.text.contains("F反击已练"))
	skirmisher.health_controller.immortal = false
	skirmisher.health_controller.clear_recovery_invulnerability()
	skirmisher.health_controller.change_hp(-skirmisher.health_controller.hp, "sequence_runner")
	await _wait_frames(2)
	_check("countering and defeating the follow-up target completes both objectives without rewards",
		resolutions.size() == 1 and resolutions[0].priority_goal_met
		and resolutions[0].challenge_goal_met
		and resolutions[0].follow_up_goal_met and resolutions[0].follow_up_counter_goal_met
		and not resolutions[0].progression_request and not resolutions[0].reward_request
		and encounter._round_flawless_clear
		and encounter._best_flawless_clear_elapsed_seconds >= 0.0
		and encounter._objective_label.text.contains("两段挑战完成")
		and encounter._objective_label.text.contains("本场新纪录")
		and encounter._objective_label.text.contains("无伤新纪录")
		and encounter._objective_label.text.contains("F反击完成")
		and objective_panel.anchor_left == 1.0 and objective_panel.anchor_right == 1.0
		and is_equal_approx(objective_panel.offset_top, 118.0)
		and is_equal_approx(objective_panel.offset_right, -8.0))
	var previous_clear_record := encounter._best_clear_elapsed_seconds
	var rematch_result := encounter.begin(_player)
	_check("a resolved two-stage sparring challenge can be replayed in the same loaded session",
		rematch_result.ok and is_equal_approx(encounter._best_clear_elapsed_seconds, previous_clear_record))
	if rematch_result.ok:
		for enemy in encounter.enemies:
			enemy.combat_brain.disabled = true
		encounter._on_opponent_hit_received(_player, 5,
			G08CultivationCombatAdapter.COUNTER_STRIKE, rusher)
		rusher.health_controller.immortal = false
		rusher.health_controller.clear_recovery_invulnerability()
		rusher.health_controller.change_hp(-rusher.health_controller.hp, "sequence_runner")
		await _wait_frames(2)
		encounter._on_opponent_hit_received(_player, 5,
			G08CultivationCombatAdapter.COUNTER_STRIKE, skirmisher)
		skirmisher.health_controller.immortal = false
		skirmisher.health_controller.clear_recovery_invulnerability()
		skirmisher.health_controller.change_hp(-skirmisher.health_controller.hp, "sequence_runner")
		encounter._round_elapsed_seconds = previous_clear_record + 5.0
		await _wait_frames(2)
		_check("successful rematch debrief says how far it was from the session best",
			resolutions.size() == 2 and encounter._round_clear_record_comparison_available
			and encounter._round_clear_record_delta_seconds < -4.5
			and is_equal_approx(encounter._best_clear_elapsed_seconds, previous_clear_record)
			and encounter._objective_label.text.contains("最快纪录")
			and encounter._objective_label.text.contains("较纪录慢"))
	encounter.queue_free()
	await _wait_frames(2)

	var missed_follow_up := ENCOUNTER_SCENE.instantiate() as G08PracticeEncounter
	missed_follow_up.global_position = Vector2(1200.0, 1200.0)
	add_child(missed_follow_up)
	await _wait_frames(3)
	var missed_rusher := missed_follow_up.enemies[0]
	var missed_skirmisher := missed_follow_up.enemies[1]
	missed_rusher.combat_brain.disabled = true
	missed_skirmisher.combat_brain.disabled = true
	_player.health_controller.hp = _player.health_controller.max_hp
	_player.health_controller.clear_recovery_invulnerability()
	var missed_resolutions: Array[Dictionary] = []
	missed_follow_up.practice_resolution_requested.connect(func(request: Dictionary): missed_resolutions.append(request.duplicate(true)))
	_check("follow-up counter test starts", missed_follow_up.begin(_player).ok)
	missed_follow_up._on_opponent_hit_received(_player, 5,
		G08CultivationCombatAdapter.COUNTER_STRIKE, missed_rusher)
	missed_rusher.health_controller.immortal = false
	missed_rusher.health_controller.change_hp(-missed_rusher.health_controller.hp, "sequence_runner")
	await _wait_frames(2)
	missed_skirmisher.health_controller.immortal = false
	missed_skirmisher.health_controller.change_hp(-missed_skirmisher.health_controller.hp, "sequence_runner")
	await _wait_frames(2)
	_check("defeating the follow-up target without its counter fails only the second stage",
		missed_resolutions.size() == 1 and missed_resolutions[0].priority_goal_met
		and not missed_resolutions[0].challenge_goal_met
		and missed_resolutions[0].counter_goal_met
		and missed_resolutions[0].follow_up_counter_goal_failed
		and missed_follow_up._round_flawless_clear
		and missed_follow_up._objective_label.text.contains("第二段未达成")
		and missed_follow_up._objective_label.text.contains("训练重点：观察远程牵制者的远程预警区域，按提示闪避后按 A 反击")
		and missed_follow_up._objective_label.text.contains("无伤新纪录"))
	missed_follow_up.queue_free()
	await _wait_frames(2)

	var lethal_priority := await _new_counter_regression_encounter()
	var lethal_rusher := lethal_priority.enemies[0]
	lethal_rusher.health_controller.immortal = false
	lethal_rusher.health_controller.clear_recovery_invulnerability()
	lethal_rusher.health_controller.hp = 1
	_adapter._counter_target = lethal_rusher
	_adapter.counter_window_remaining = 0.6
	_apply_lethal_player_weapon_hit(lethal_rusher)
	_check("a lethal weapon counter still completes the priority objective after synchronous defeat",
		lethal_rusher.defeated and lethal_priority._priority_target_completed
		and lethal_priority._counter_goal_met and not lethal_priority._counter_goal_failed
		and is_zero_approx(_adapter.counter_window_remaining))
	lethal_priority.queue_free()
	await _wait_frames(2)

	var lethal_without_window := await _new_counter_regression_encounter()
	var uncountered_rusher := lethal_without_window.enemies[0]
	uncountered_rusher.health_controller.immortal = false
	uncountered_rusher.health_controller.clear_recovery_invulnerability()
	uncountered_rusher.health_controller.hp = 1
	_apply_lethal_player_weapon_hit(uncountered_rusher)
	_check("a lethal weapon hit outside a counter window still fails the priority counter objective",
		uncountered_rusher.defeated and lethal_without_window._priority_target_completed
		and not lethal_without_window._counter_goal_met and lethal_without_window._counter_goal_failed
		and lethal_without_window._objective_label.text.contains("阶段2")
		and lethal_without_window._objective_label.text.contains("首段反击未达"))
	lethal_without_window.queue_free()
	await _wait_frames(2)

	var lethal_follow_up := await _new_counter_regression_encounter()
	var follow_rusher := lethal_follow_up.enemies[0]
	var follow_skirmisher := lethal_follow_up.enemies[1]
	lethal_follow_up._on_opponent_hit_received(_player, 5,
		G08CultivationCombatAdapter.COUNTER_STRIKE, follow_rusher)
	follow_rusher.health_controller.immortal = false
	follow_rusher.health_controller.change_hp(-follow_rusher.health_controller.hp, "sequence_runner")
	await _wait_frames(2)
	follow_skirmisher.health_controller.immortal = false
	follow_skirmisher.health_controller.clear_recovery_invulnerability()
	follow_skirmisher.health_controller.hp = 1
	_adapter._counter_target = follow_skirmisher
	_adapter.counter_window_remaining = 0.6
	_apply_lethal_player_weapon_hit(follow_skirmisher)
	_check("a lethal weapon counter still completes the follow-up objective after synchronous defeat",
		follow_skirmisher.defeated and lethal_follow_up._follow_up_target_completed
		and lethal_follow_up._follow_up_counter_goal_met
		and not lethal_follow_up._follow_up_counter_goal_failed)
	lethal_follow_up.queue_free()
	await _wait_frames(2)

	var lethal_fireball_follow_up := await _new_counter_regression_encounter()
	var fireball_rusher := lethal_fireball_follow_up.enemies[0]
	var fireball_skirmisher := lethal_fireball_follow_up.enemies[1]
	var lethal_fireball_resolutions: Array[Dictionary] = []
	lethal_fireball_follow_up.practice_resolution_requested.connect(
		func(request: Dictionary): lethal_fireball_resolutions.append(request.duplicate(true)))
	lethal_fireball_follow_up._on_opponent_hit_received(_player, 5,
		G08CultivationCombatAdapter.COUNTER_STRIKE, fireball_rusher)
	fireball_rusher.health_controller.immortal = false
	fireball_rusher.health_controller.clear_recovery_invulnerability()
	fireball_rusher.health_controller.change_hp(-fireball_rusher.health_controller.hp, "sequence_runner")
	await _wait_frames(2)
	fireball_skirmisher.health_controller.immortal = false
	fireball_skirmisher.health_controller.hp = 1
	fireball_skirmisher.health_controller.clear_recovery_invulnerability()
	_player.global_position = fireball_skirmisher.global_position - Vector2(36.0, 0.0)
	_player.facing = Vector2.RIGHT
	_player.mana = _player.max_mana
	_adapter.fireball_cooldown_remaining = 0.0
	_adapter._counter_target = fireball_skirmisher
	_adapter.counter_window_remaining = 0.6
	var lethal_fireball_result := _adapter.handle_technique_action(G08CultivationCombatAdapter.FIREBALL)
	await _wait_frames(2)
	_check("a lethal Fireball counter after synchronous defeat completes the optional drill",
		lethal_fireball_result.ok and lethal_fireball_result.counter
		and fireball_skirmisher.defeated
		and lethal_fireball_follow_up._follow_up_target_completed
		and lethal_fireball_follow_up._follow_up_counter_goal_met
		and lethal_fireball_follow_up._follow_up_fireball_counter_goal_met
		and lethal_fireball_resolutions.size() == 1
		and lethal_fireball_resolutions[0].challenge_goal_met
		and not lethal_fireball_resolutions[0].reward_request
		and lethal_fireball_follow_up._objective_label.text.contains("F反击完成"))
	lethal_fireball_follow_up.queue_free()
	_adapter._clear_counter_window()
	await _wait_frames(2)

	var lethal_wrong_target := await _new_counter_regression_encounter()
	var wrong_target_rusher := lethal_wrong_target.enemies[0]
	var wrong_target_skirmisher := lethal_wrong_target.enemies[1]
	lethal_wrong_target._on_opponent_hit_received(_player, 5,
		G08CultivationCombatAdapter.COUNTER_STRIKE, wrong_target_rusher)
	wrong_target_rusher.health_controller.immortal = false
	wrong_target_rusher.health_controller.change_hp(-wrong_target_rusher.health_controller.hp, "sequence_runner")
	await _wait_frames(2)
	wrong_target_skirmisher.health_controller.immortal = false
	wrong_target_skirmisher.health_controller.clear_recovery_invulnerability()
	wrong_target_skirmisher.health_controller.hp = 1
	_adapter._counter_target = wrong_target_rusher
	_adapter.counter_window_remaining = 0.6
	_apply_lethal_player_weapon_hit(wrong_target_skirmisher)
	_check("a lethal weapon hit on another target cannot satisfy the follow-up counter objective",
		wrong_target_skirmisher.defeated and lethal_wrong_target._follow_up_target_completed
		and not lethal_wrong_target._follow_up_counter_goal_met
		and lethal_wrong_target._follow_up_counter_goal_failed
		and is_equal_approx(_adapter.counter_window_remaining, 0.6))
	lethal_wrong_target.queue_free()
	_adapter._clear_counter_window()
	await _wait_frames(2)

	var missing_target := ENCOUNTER_SCENE.instantiate() as G08PracticeEncounter
	missing_target.global_position = Vector2(1200.0, 1200.0)
	missing_target.follow_up_target_id = &"not_an_encounter_opponent"
	add_child(missing_target)
	await _wait_frames(2)
	_check("a configured but absent follow-up target blocks the challenge instead of hiding a broken objective",
		missing_target.begin(_player).code == "missing_follow_up_target")
	missing_target.queue_free()
	await _wait_frames(2)

func _new_counter_regression_encounter() -> G08PracticeEncounter:
	_adapter._clear_counter_window()
	var encounter := ENCOUNTER_SCENE.instantiate() as G08PracticeEncounter
	encounter.global_position = Vector2(1200.0, 1200.0)
	add_child(encounter)
	await _wait_frames(3)
	for enemy in encounter.enemies:
		enemy.combat_brain.disabled = true
	_player.health_controller.hp = _player.health_controller.max_hp
	_player.health_controller.clear_recovery_invulnerability()
	_check("lethal counter regression encounter begins", encounter.begin(_player).ok)
	return encounter

func _apply_lethal_player_weapon_hit(enemy: G08PracticeEnemy) -> void:
	var hit_box := G08CombatHitBox.new()
	hit_box.name = "LethalWeaponRegressionHitBox"
	_player.add_child(hit_box)
	hit_box.configure(_player, 100, &"weapon")
	enemy.combat_hurt_box._on_hitbox_entered(hit_box)
	hit_box.queue_free()

func _verify_starter_practice_feedback() -> void:
	var encounter := STARTER_ENCOUNTER_SCENE.instantiate() as G08PracticeEncounter
	for enemy in encounter.enemies:
		enemy.combat_brain.disabled = true
	add_child(encounter)
	await _wait_frames(3)
	_player.health_controller.hp = _player.health_controller.max_hp
	var resolutions: Array[Dictionary] = []
	encounter.practice_resolution_requested.connect(func(request: Dictionary): resolutions.append(request.duplicate(true)))
	var started := encounter.begin(_player)
	var starter_panel := encounter.get_node("PracticeObjectiveLayer/PracticeObjectiveScreen/PracticeObjectivePanel") as PanelContainer
	var starter_panel_position := starter_panel.get_global_rect().position
	encounter.set_advanced_objective_hud_status_slot(true, Vector2(8.0, 8.0))
	_check("starter practice retains its original objective-card placement",
		starter_panel.get_global_rect().position.is_equal_approx(starter_panel_position)
		and starter_panel_position.y > 8.0)
	var melee: G08PracticeEnemy = encounter.enemies[0]
	var ranged: G08PracticeEnemy = encounter.enemies[1]
	_check("the early sparring encounter presents a choice between live melee and ranged patterns",
		started.ok and encounter.enemies.size() == 2
		and encounter.starter_accessibility_mode and not encounter.counter_goal_required
		and not encounter.target_order_required and melee.visible and ranged.visible
		and StringName(melee.tuning.attack_pattern) == G08EnemyTuning.PATTERN_SWEEP
		and StringName(ranged.tuning.attack_pattern) == G08EnemyTuning.PATTERN_FAN_VOLLEY
		and encounter._objective_label.text.contains("先后任选")
		and encounter._objective_label.text.contains("横扫待打")
		and encounter._objective_label.text.contains("扇形待打")
		and not encounter._objective_label.text.contains("F 火弹术")
		and not encounter._objective_label.text.contains("按 R"))
	if started.ok:
		ranged.health_controller.immortal = false
		for hit_index in range(2):
			ranged.health_controller.clear_recovery_invulnerability()
			encounter._on_opponent_hit_received(_player, 4, &"weapon", ranged)
			ranged.health_controller.change_hp(-4, "starter_feedback_runner")
			if hit_index == 0:
				await _wait_frames(2)
		await _wait_frames(2)
		_check("the player can choose the ranged fan opponent first without failing an order rule",
			encounter._follow_up_target_completed and not encounter._priority_target_completed
			and not encounter._priority_order_failed
			and encounter._objective_label.text.contains("横扫待打")
			and encounter._objective_label.text.contains("扇形已败"))
		_player.health_controller.hp -= 2
		melee.health_controller.immortal = false
		for hit_index in range(2):
			melee.health_controller.clear_recovery_invulnerability()
			encounter._on_opponent_hit_received(_player, 4, &"weapon", melee)
			if hit_index == 1:
				encounter._round_elapsed_seconds = 18.0
			melee.health_controller.change_hp(-4, "starter_feedback_runner")
			if hit_index == 0:
				await _wait_frames(2)
		await _wait_frames(2)
		_check("a two-target sparring clear reports hits, damage, and next-round feedback without reward requests",
			encounter._resolution_sent and resolutions.size() == 1
			and not resolutions[0].canonical_effect
			and not resolutions[0].progression_request
			and not resolutions[0].reward_request
			and encounter._objective_label.text.contains("用时 18.0秒")
			and encounter._objective_label.text.contains("有效命中 4次")
			and encounter._objective_label.text.contains("受伤 2")
			and encounter._objective_label.text.contains("双人对练完成：先后顺序由你选择")
			and encounter._objective_label.text.contains("训练重点：留意攻击标记，侧移离开范围"))
	encounter.queue_free()
	await _wait_frames(2)

func _verify_defeat_retry_and_no_rewards() -> void:
	var encounter := ENCOUNTER_SCENE.instantiate() as G08PracticeEncounter
	encounter.global_position = Vector2(1200.0, 1200.0)
	add_child(encounter)
	await _wait_frames(3)
	var resolutions: Array[Dictionary] = []
	var retries: Array[Dictionary] = []
	var ended: Array[Dictionary] = []
	var retries_completed: Array[int] = [0]
	encounter.practice_resolution_requested.connect(func(request: Dictionary): resolutions.append(request.duplicate(true)))
	encounter.practice_retry_requested.connect(func(request: Dictionary): retries.append(request.duplicate(true)))
	encounter.practice_retry_completed.connect(func(retry_id: int): retries_completed[0] = retry_id)
	encounter.practice_ended.connect(func(ended_id: StringName, reason: StringName):
		ended.append({"id": ended_id, "reason": reason}))
	_player.health_controller.immortal = false
	_player.health_controller.hp = _player.health_controller.max_hp
	_check("encounter begins from the Host-owned positive-HP player state", encounter.begin(_player).ok)
	var objective_panel := encounter.get_node("PracticeObjectiveLayer/PracticeObjectiveScreen/PracticeObjectivePanel") as PanelContainer
	var objective_label := objective_panel.get_node("PracticeObjectiveLabel") as Label
	var safe_style := objective_panel.get_theme_stylebox("panel") as StyleBoxFlat
	_check("optional sparring card shows the current read-only player HP",
		objective_label.text.contains("生命 %d/%d" % [_player.health_controller.hp, _player.health_controller.max_hp])
		and safe_style.border_color == Color("d6a54f"))
	_player.health_controller.hp = 25
	var danger_style := objective_panel.get_theme_stylebox("panel") as StyleBoxFlat
	_check("low HP is called out with a danger label and red challenge border",
		objective_label.text.contains("危险 · 生命 25/100")
		and danger_style.border_color == Color("e87866"))
	_player.health_controller.hp = _player.health_controller.max_hp
	var recovered_style := objective_panel.get_theme_stylebox("panel") as StyleBoxFlat
	_check("health restoration clears the danger cue without a round restart",
		objective_label.text.contains("生命 100/100") and not objective_label.text.contains("危险")
		and recovered_style.border_color == Color("d6a54f"))
	var damage_before_debrief_probe := encounter._round_damage_taken
	encounter._process(2.5)
	_player.health_controller.hp -= 17
	_check("practice round tracks elapsed time and health loss while ignoring restoration",
		encounter._round_elapsed_seconds >= 2.5
		and encounter._round_damage_taken == damage_before_debrief_probe + 17)
	_player.health_controller.hp = _player.health_controller.max_hp
	_check("active practice round rejects duplicate begin calls",
		encounter.begin(_player).code == "already_active")
	for enemy in encounter.enemies:
		enemy.combat_brain.disabled = true
		enemy.health_controller.immortal = false
		enemy.health_controller.change_hp(-100, "pattern_runner")
	# Opponent-down resolves after the frame; assert only after its deferred
	# Host request and session-end signals have had a chance to run.
	await _wait_frames(1)
	_check("practice defeat resolves once with no Canon, progression, or reward request",
		resolutions.size() == 1
		and resolutions[0].outcome == &"practice_round_complete"
		and not resolutions[0].canonical_effect
		and not resolutions[0].progression_request
		and not resolutions[0].reward_request)
	_check("resolved encounter emits one session-end event after its request",
		ended.size() == 1 and ended[0].id == encounter.encounter_id
		and ended[0].reason == &"resolved")
	_check("completed round card shows its session-only duration and damage debrief",
		objective_label.text.contains("用时")
		and objective_label.text.contains("受伤 %d" % encounter._round_damage_taken)
		and objective_label.text.contains("无伤未达成")
		and objective_panel.custom_minimum_size == Vector2(216.0, 108.0)
		and (objective_panel.get_theme_stylebox("panel") as StyleBoxFlat).bg_color.a >= 0.93)
	var dialogue_probe := DialogueStateProbe.new()
	dialogue_probe.add_to_group("level")
	add_child(dialogue_probe)
	dialogue_probe.dialogue_open = true
	encounter._process(0.0)
	_check("completed sparring debrief yields while field dialogue is active",
		not objective_panel.visible and encounter._debrief_suspended_for_dialogue)
	dialogue_probe.dialogue_open = false
	encounter._process(0.0)
	_check("completed sparring debrief returns after field dialogue closes",
		objective_panel.visible and objective_label.text.contains("用时"))
	dialogue_probe.queue_free()
	encounter._on_opponent_down({})
	_check("duplicate down callback cannot create another completion or reward",
		resolutions.size() == 1 and ended.size() == 1
		and not resolutions[0].get("reward_request", true))

	_player.health_controller.immortal = false
	_player.health_controller.hp = _player.health_controller.max_hp
	_player.health_controller.clear_recovery_invulnerability()
	_check("a later explicit practice round resets debrief stats", encounter.begin(_player).ok
		and encounter._round_elapsed_seconds == 0.0 and encounter._round_damage_taken == 0)
	_player.health_controller.change_hp(-_player.health_controller.hp, "pattern_runner")
	await _wait_frames(2)
	_check("player defeat requests one Host-owned retry without Canon effects",
		retries.size() == 1 and retries[0].host_must_restore_player
		and not retries[0].canonical_effect)
	_check("retry card explains recovery in player-facing language",
		objective_label.text.contains("恢复后可重试")
		and not objective_label.text.contains("Host"))
	_check("player defeat keeps the loadout session open and blocks a duplicate begin",
		ended.size() == 1 and encounter.begin(_player).code == "already_active")
	var retry_id := int(retries[0].get("retry_id", 0)) if not retries.is_empty() else 0
	_check("retry is rejected until the Host explicitly acknowledges recovery",
		retry_id > 0
		and encounter.retry_after_host_respawn(retry_id).code == "host_recovery_not_acknowledged"
		and encounter.acknowledge_host_recovery(retry_id).code == "player_not_restored")
	_player.health_controller.hp = _player.health_controller.max_hp
	var retry_state_machine := _player.get_node_or_null("StateMachine") as StateMachine
	if retry_state_machine != null and retry_state_machine.initialized:
		var premature_ack := encounter.acknowledge_host_recovery(retry_id)
		_check("Host cannot acknowledge retry until the player state and controls are restored",
			not premature_ack.ok)
	if retry_state_machine != null and retry_state_machine.initialized:
		retry_state_machine.enable_state_by_name("move")
	await _player.disable_entity(false)
	_player.is_hurting = false
	_check("Host acknowledges only a living player in the move state with controls restored",
		encounter.acknowledge_host_recovery(retry_id).ok)
	_check("Host restoration authorizes exactly one encounter retry",
		encounter.retry_after_host_respawn(retry_id).ok
		and retries_completed[0] == retry_id
		and encounter.retry_after_host_respawn(retry_id).code == "no_retry_pending")
	_check("Host-approved retry resets session-only debrief stats",
		encounter._round_elapsed_seconds == 0.0 and encounter._round_damage_taken == 0)
	_check("retry keeps the same practice session open until resolve or scene exit",
		ended.size() == 1)
	_player.disable_entity(true, 0.05)
	await _player.disable_entity(false)
	await get_tree().create_timer(0.08).timeout
	_check("a late death-disable callback cannot override the latest Host enable request",
		_player.input_enabled)
	var ended_encounter_id := encounter.encounter_id
	encounter.queue_free()
	await get_tree().process_frame
	_check("scene exit emits one session-end event for an unresolved retry",
		ended.size() == 2 and ended[1].id == ended_encounter_id
		and ended[1].reason == &"scene_exit")
	var aborted_encounter := ENCOUNTER_SCENE.instantiate() as G08PracticeEncounter
	add_child(aborted_encounter)
	await _wait_frames(2)
	var aborted_end_reasons: Array[StringName] = []
	aborted_encounter.practice_ended.connect(func(_id: StringName, reason: StringName):
		aborted_end_reasons.append(reason))
	_player.health_controller.hp = _player.health_controller.max_hp
	_player.health_controller.clear_recovery_invulnerability()
	var abort_started := aborted_encounter.begin(_player)
	_player.health_controller.change_hp(-_player.health_controller.hp, "recovery_abort_runner")
	await _wait_frames(2)
	var abort_retry_id := int(aborted_encounter._pending_retry_id)
	_check("recovery remains an open local session while the Host is restoring the player",
		abort_started.ok and aborted_encounter.is_host_recovery_pending()
		and not aborted_encounter.active and aborted_end_reasons.is_empty())
	_check("a stale recovery failure cannot close the newer retry request",
		aborted_encounter.abort_host_recovery(abort_retry_id + 1).code == "stale_retry_id"
		and aborted_encounter.is_host_recovery_pending())
	var aborted_recovery := aborted_encounter.abort_host_recovery(abort_retry_id)
	_check("failed Host recovery closes exactly the pending local session",
		aborted_recovery.ok and not aborted_encounter.is_host_recovery_pending()
		and not aborted_encounter.active and aborted_end_reasons == [&"recovery_failed"])
	_player.health_controller.hp = _player.health_controller.max_hp
	var abort_state_machine := _player.get_node_or_null("StateMachine") as StateMachine
	if abort_state_machine != null and abort_state_machine.initialized:
		abort_state_machine.enable_state_by_name("move")
	await _player.disable_entity(false)
	_player.is_hurting = false
	_check("a closed recovery session can be explicitly started again",
		aborted_encounter.begin(_player).ok and aborted_encounter.active)
	aborted_encounter.queue_free()
	await get_tree().process_frame
	_check("aborted encounter cleanup emits no duplicate end event",
		aborted_end_reasons == [&"recovery_failed", &"scene_exit"])

func _verify_home_leash_and_return() -> void:
	var encounter := ENCOUNTER_SCENE.instantiate() as G08PracticeEncounter
	encounter.global_position = Vector2(1200.0, 1200.0)
	add_child(encounter)
	await _wait_frames(3)
	var rusher := encounter.enemies[0]
	var skirmisher := encounter.enemies[1]
	rusher.combat_brain.disabled = false
	rusher.combat_brain.set_physics_process(false)
	skirmisher.combat_brain.disabled = false
	skirmisher.combat_brain.set_physics_process(false)
	var expected_rusher_home := rusher.global_position
	var expected_skirmisher_home := skirmisher.global_position
	var encounter_started := encounter.begin(_player)
	_check("encounter captures both home anchors after its world placement",
		encounter_started.ok
		and rusher._spawn_position.is_equal_approx(expected_rusher_home)
		and skirmisher._spawn_position.is_equal_approx(expected_skirmisher_home))
	_check("melee and ranged profiles keep separate, valid chase tethers",
		rusher.tuning.home_leash_range > rusher.tuning.sensing_range
		and skirmisher.tuning.home_leash_range > skirmisher.tuning.sensing_range
		and skirmisher.tuning.home_leash_range > rusher.tuning.home_leash_range)
	var rusher_home := rusher._spawn_position
	rusher.global_position = rusher_home + Vector2(rusher.tuning.home_leash_range + 16.0, 0.0)
	_player.global_position = rusher_home + Vector2(rusher.tuning.home_leash_range - 24.0, 0.0)
	_player.health_controller.hp = _player.health_controller.max_hp
	_player.health_controller.immortal = false
	_player.health_controller.clear_recovery_invulnerability()
	await get_tree().physics_frame
	_check("overextended rusher cannot reacquire a nearby player beyond its home leash",
		rusher._is_outside_home_leash() and rusher._find_target_in_range() == null)
	rusher.target = _player
	rusher._tick_chase()
	_check("leash break clears target and enters return-to-spawn without attacking",
		rusher.combat_brain.current_state.name == "return_to_spawn"
		and rusher.target == null and not rusher.is_attacking
		and rusher.attack_collision_shape.disabled)
	rusher.global_position = rusher_home + Vector2(40.0, 0.0)
	rusher._tick_return_to_spawn()
	_check("return phase moves the pursuer toward its captured home point", rusher.velocity.x < 0.0)
	rusher.global_position = rusher_home + Vector2(5.0, 0.0)
	rusher._tick_return_to_spawn()
	_check("return phase settles into idle at home",
		rusher.combat_brain.current_state.name == "idle"
		and rusher.global_position.distance_to(rusher_home) <= 6.0
		and rusher.velocity == Vector2.ZERO)
	encounter.queue_free()
	await get_tree().physics_frame

func _verify_hit_feedback() -> void:
	var cases: Array[Dictionary] = [
		{"scene": RUSHER_SCENE, "role": "近战冲阵者"},
		{"scene": SKIRMISHER_SCENE, "role": "远程牵制者"},
	]
	for test_case in cases:
		var enemy := (test_case.scene as PackedScene).instantiate() as G08PracticeEnemy
		add_child(enemy)
		await _wait_frames(2)
		enemy.combat_hurt_box.damage_received.emit(_player, 3, &"weapon", &"test_hit")
		var hit_label := enemy.get_node_or_null("G08DamageNumber_0") as Label
		_check("damage feedback identifies the %s that was hit" % test_case.role,
			hit_label != null and hit_label.text.contains("命中")
			and hit_label.text.contains(test_case.role)
			and hit_label.text.contains("−3"))
		enemy.queue_free()
		await get_tree().process_frame

func _wait_frames(count: int) -> void:
	for _index in count:
		await get_tree().physics_frame
		await get_tree().process_frame

func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("PASS: " + label)
	else:
		_failed += 1
		push_error("FAIL: " + label)
