extends Node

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

func _ready() -> void:
	await _run()
	print("G08_COMBAT_CULTIVATION_RESULT passed=%d failed=%d" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)

func _run() -> void:
	_test_camera = Camera2D.new()
	_test_camera.position = Vector2.ZERO
	add_child(_test_camera)
	_test_camera.make_current()
	_player = PLAYER_SCENE.instantiate() as PlayerEntity
	add_child(_player)
	await get_tree().process_frame
	await get_tree().physics_frame
	_player.global_position = Vector2.ZERO
	_player.health_controller.max_hp = 100
	_player.health_controller.hp = 100
	_player.mana = 100.0
	_player.max_mana = 100.0
	_player.stamina = 100.0
	_player.max_stamina = 100.0
	_player.facing = Vector2.RIGHT

	_adapter = ADAPTER_SCENE.instantiate() as G08CultivationCombatAdapter
	add_child(_adapter)
	var all_techniques: Array[StringName] = [
		G08CultivationCombatAdapter.WIND_ART,
		G08CultivationCombatAdapter.RO_YAN_STEP,
		G08CultivationCombatAdapter.FIREBALL,
	]
	var resolved_steps: Array[Dictionary] = []
	_adapter.step_resolved.connect(func(result: Dictionary):
		if result.get("stage") == &"resolved":
			resolved_steps.append(result))
	_check("adapter accepts the live player and Host snapshot", _adapter.configure(_player, 7, all_techniques).ok)
	var practice_hit_requests: Array[Dictionary] = []
	_adapter.practice_hit_requested.connect(func(request: Dictionary): practice_hit_requests.append(request))
	var early_wind := _adapter.handle_technique_action(G08CultivationCombatAdapter.WIND_ART)
	_check("all techniques remain gated below cultivation layer eight",
		not early_wind.ok and early_wind.code == "layer_locked" and _player.mana == 100.0)
	var early_breath := _adapter.recover_in_practice()
	_check("practice recovery remains gated below the Host-confirmed eighth layer",
		not early_breath.ok and early_breath.code == "layer_locked"
		and _player.health_controller.hp == _player.health_controller.max_hp
		and _player.mana == 100.0 and _player.stamina == 100.0)
	var unknown_technique := _adapter.handle_technique_action(&"unmapped_technique")
	_check("adapter rejects unregistered action IDs", not unknown_technique.ok and unknown_technique.code == "unknown_technique")
	_adapter.update_host_progression(8, all_techniques)

	var full_health_mana := _player.mana
	var full_health_stamina := _player.stamina
	var full_health_breath := _adapter.recover_in_practice()
	_check("recovery at full health does not consume either resource",
		not full_health_breath.ok and full_health_breath.code == "health_full"
		and _player.mana == full_health_mana and _player.stamina == full_health_stamina)
	_player.health_controller.hp = _player.health_controller.max_hp - 5
	_player.health_controller.clear_recovery_invulnerability()
	_player.mana = _adapter.tuning.practice_breath_mana_cost - 1.0
	var stamina_before_mana_reject := _player.stamina
	var low_mana_breath := _adapter.recover_in_practice()
	_check("insufficient mana rejects recovery atomically without spending stamina",
		not low_mana_breath.ok and low_mana_breath.code == "insufficient_mana"
		and _player.mana == _adapter.tuning.practice_breath_mana_cost - 1.0
		and _player.stamina == stamina_before_mana_reject
		and _player.health_controller.hp == _player.health_controller.max_hp - 5)
	_player.mana = 100.0
	_player.stamina = _adapter.tuning.practice_breath_stamina_cost - 1.0
	var mana_before_stamina_reject := _player.mana
	var low_stamina_breath := _adapter.recover_in_practice()
	_check("insufficient stamina rejects recovery atomically without spending mana",
		not low_stamina_breath.ok and low_stamina_breath.code == "insufficient_stamina"
		and _player.mana == mana_before_stamina_reject
		and _player.stamina == _adapter.tuning.practice_breath_stamina_cost - 1.0
		and _player.health_controller.hp == _player.health_controller.max_hp - 5)
	_player.mana = 100.0
	_player.stamina = 100.0
	var breath_mana_before := _player.mana
	var breath_stamina_before := _player.stamina
	var breath := _adapter.recover_in_practice()
	_check("practice recovery trades both resources for bounded real HP without granting damage invulnerability",
		breath.ok and breath.code == "recovered" and breath.hp_delta == 4
		and _player.health_controller.hp == _player.health_controller.max_hp - 1
		and is_equal_approx(_player.mana, breath_mana_before - _adapter.tuning.practice_breath_mana_cost)
		and is_equal_approx(_player.stamina, breath_stamina_before - _adapter.tuning.practice_breath_stamina_cost)
		and not _player.health_controller.immortal
		and not breath.canonical_effect and not breath.progression_request and not breath.reward_request)
	var breath_mana_after := _player.mana
	var breath_stamina_after := _player.stamina
	_player.health_controller.hp = _player.health_controller.max_hp - 2
	var breath_cooldown := _adapter.recover_in_practice()
	_check("practice recovery cooldown blocks repeated use without another payment",
		not breath_cooldown.ok and breath_cooldown.code == "cooldown"
		and _player.mana == breath_mana_after and _player.stamina == breath_stamina_after
		and _player.health_controller.hp == _player.health_controller.max_hp - 2)
	_player.health_controller.hp = _player.health_controller.max_hp
	_player.mana = 100.0
	_player.stamina = 100.0

	var wind_start := _adapter.handle_technique_action(G08CultivationCombatAdapter.WIND_ART)
	_check("W action starts 御风诀 and reports its action ID",
		wind_start.ok and wind_start.action == G08CultivationCombatAdapter.WIND_ART
		and _player.speed_multiplier > 1.0)
	var mana_before_wind := _player.mana
	await get_tree().create_timer(0.18).timeout
	_check("御风诀 drains mana over elapsed time", _player.mana < mana_before_wind)
	var wind_stop := _adapter.handle_technique_action(G08CultivationCombatAdapter.WIND_ART)
	_check("second W action stops 御风诀 and restores normal speed",
		wind_stop.ok and wind_stop.code == "stopped" and is_equal_approx(_player.speed_multiplier, 1.0))
	var wind_recast := _adapter.handle_technique_action(G08CultivationCombatAdapter.WIND_ART)
	_check("manual stop cooldown prevents immediate recast", not wind_recast.ok and wind_recast.code == "cooldown")
	await get_tree().create_timer(0.7).timeout

	_player.stamina = 0.0
	var no_stamina := _adapter.handle_technique_action(G08CultivationCombatAdapter.RO_YAN_STEP, Vector2.RIGHT)
	_check("R action with insufficient stamina has no resource spend",
		not no_stamina.ok and no_stamina.code == "insufficient_stamina" and _player.stamina == 0.0)
	_player.stamina = 100.0
	var invalid_step := _adapter.try_ro_yan_step(Vector2.ZERO, 48.0)
	_check("zero-vector step is rejected without spending stamina",
		not invalid_step.ok and invalid_step.code == "invalid_step" and _player.stamina == 100.0)
	var too_far_step := _adapter.try_ro_yan_step(Vector2.RIGHT, _adapter.tuning.step_max_distance + 1.0)
	_check("R range rejects an overlong request without spending stamina",
		not too_far_step.ok and too_far_step.code == "out_of_range" and _player.stamina == 100.0)
	var step_start_position := _player.global_position
	var step := _adapter.handle_technique_action(G08CultivationCombatAdapter.RO_YAN_STEP, Vector2.RIGHT)
	_check("valid R action starts collision-checked 罗烟步 and charges once",
		step.ok and step.code == "step_started" and _player.stamina == 90.0 and not _player.input_enabled)
	_check("active 罗烟步 draws a short in-world travel trace",
		_adapter.step_trail.visible and _adapter.step_trail.get_point_count() == 2)
	var overlapping_step := _adapter.handle_technique_action(G08CultivationCombatAdapter.RO_YAN_STEP, Vector2.RIGHT)
	_check("step-in-progress rejects another charge", not overlapping_step.ok
		and overlapping_step.code in ["step_in_progress", "cooldown"] and _player.stamina == 90.0)
	var dash_mana_before_actions := _player.mana
	var dash_stamina_before_actions := _player.stamina
	var locked_actions: Array[Dictionary] = [
		_adapter.handle_technique_action(G08CultivationCombatAdapter.WIND_ART),
		_adapter.handle_technique_action(G08CultivationCombatAdapter.FIREBALL),
		_adapter.handle_practice_strike(Vector2.RIGHT),
	]
	_check("A/W/F inputs during 罗烟步 are rejected without resource spend",
		locked_actions.all(func(result: Dictionary): return not result.ok and result.code == "step_in_progress")
		and is_equal_approx(_player.mana, dash_mana_before_actions)
		and is_equal_approx(_player.stamina, dash_stamina_before_actions))
	await get_tree().create_timer(0.3).timeout
	_check("collision-checked step resolves its movement and restores input",
		is_equal_approx(_player.global_position.distance_to(step_start_position), 48.0)
		and _player.input_enabled and not resolved_steps.is_empty()
		and is_equal_approx(resolved_steps.back().actual_distance, 48.0)
		and resolved_steps.back().get("counter_feedback") == &"no_telegraph")
	var step_cooldown := _adapter.handle_technique_action(G08CultivationCombatAdapter.RO_YAN_STEP, Vector2.RIGHT)
	_check("R cooldown blocks another step", not step_cooldown.ok and step_cooldown.code == "cooldown"
		and _player.stamina == 90.0)
	await get_tree().create_timer(0.7).timeout
	var wall := StaticBody2D.new()
	wall.collision_layer = 1
	wall.collision_mask = 0
	var wall_shape := CollisionShape2D.new()
	var wall_rectangle := RectangleShape2D.new()
	wall_rectangle.size = Vector2(4.0, 80.0)
	wall_shape.shape = wall_rectangle
	wall.add_child(wall_shape)
	add_child(wall)
	wall.global_position = _player.global_position + Vector2(26.0, 0.0)
	await get_tree().physics_frame
	var blocked_step := _adapter.handle_technique_action(G08CultivationCombatAdapter.RO_YAN_STEP, Vector2.RIGHT)
	await get_tree().create_timer(0.18).timeout
	_check("罗烟步 resolves against collision instead of tunneling through a wall",
		blocked_step.ok and not resolved_steps.is_empty()
		and resolved_steps.back().collision_limited
		and resolved_steps.back().actual_distance < blocked_step.requested_distance
		and _player.input_enabled)
	wall.queue_free()
	await get_tree().physics_frame
	await get_tree().create_timer(0.7).timeout

	var enemy := RUSHER_SCENE.instantiate() as G08PracticeEnemy
	add_child(enemy)
	await _wait_frames(3)
	enemy.combat_brain.disabled = true
	enemy.global_position = Vector2(300.0, 0.0)
	_player.global_position = Vector2.ZERO
	_check("enemy ignores a player outside sensing range", enemy._find_target_in_range() == null)
	enemy.global_position = Vector2(130.0, 0.0)
	_check("enemy acquires a player within sensing range", enemy._find_target_in_range() == _player)
	enemy.global_position = Vector2(45.0, 0.0)
	enemy.combat_brain.disabled = true
	_player.facing = Vector2.RIGHT
	var strike_hp_before := enemy.health_controller.hp
	var mana_before_strike := _player.mana
	var practice_strike := _adapter.handle_practice_strike(Vector2.RIGHT)
	await get_tree().create_timer(0.08).timeout
	_check("A practice strike lands through the ephemeral hitbox without equipping a weapon",
		practice_strike.ok and practice_strike.code == "practice_strike"
		and enemy.health_controller.hp == strike_hp_before - _adapter.tuning.practice_strike_damage
		and _player.weapon != null and _player.mana == mana_before_strike)
	var strike_hp_after := enemy.health_controller.hp
	var strike_cooldown := _adapter.handle_practice_strike(Vector2.RIGHT)
	_check("practice strike cooldown rejects a duplicate without extra damage",
		not strike_cooldown.ok and strike_cooldown.code == "cooldown"
		and enemy.health_controller.hp == strike_hp_after)
	enemy.target = _player
	enemy.combat_brain.disabled = false
	var telegraph_count := [0]
	enemy.attack_telegraphed.connect(func(_target: PlayerEntity, _style: StringName): telegraph_count[0] += 1)
	if enemy.combat_brain.initialized:
		enemy.combat_brain.enable_state_by_name("idle")
	await _wait_frames(3)
	_check("StateMachine routes idle sensing into chase", enemy.combat_brain.current_state.name in ["chase", "telegraph"])
	await get_tree().create_timer(0.12).timeout
	_check("melee opponent telegraphs before attacking", telegraph_count[0] > 0 and enemy.attack_indicator.visible)
	await get_tree().create_timer(enemy.tuning.windup_seconds + enemy.tuning.melee_active_seconds + 0.12).timeout
	_check("enemy reaches an attack/recovery phase and uses weapon cooldown",
		enemy.combat_brain.current_state.name in ["strike", "recovery"]
		and enemy.attack_cooldown_timer.time_left > 0.0)
	_check("melee strike delivers damage to player HP", _player.health_controller.hp < 100)
	await get_tree().create_timer(enemy.tuning.melee_active_seconds + enemy.tuning.recovery_seconds + 0.1).timeout
	_check("enemy completes recovery before returning to chase or idle",
		enemy.combat_brain.current_state.name in ["chase", "telegraph", "recovery"])
	_player.global_position = Vector2(600.0, 0.0)
	var disengage_wait := maxf(enemy.tuning.recovery_seconds, enemy.attack_cooldown_timer.time_left) + 0.1
	await get_tree().create_timer(disengage_wait).timeout
	_check("melee opponent abandons a target outside sensing range", enemy.combat_brain.current_state.name == "idle")

	# Dodge at the end of a real melee telegraph. The attack becomes active while
	# the player HurtBox is suppressed, then the next close strike is target-locked
	# and stronger for this short counter window.
	# The preceding case intentionally inflicted damage. A valid counter requires
	# an ordinary vulnerable player, not the previous case's recovery immunity.
	# Freeze the opponent and observe natural recovery; do not reset gameplay flags.
	enemy.combat_brain.disabled = true
	var recovery_frames := 0
	while (not _player.input_enabled or _player.is_hurting or _player.health_controller.immortal) and recovery_frames < 120:
		await _wait_frames(1)
		recovery_frames += 1
	_check("counter fixture starts after the preceding hit fully releases recovery and input",
		_player.input_enabled and not _player.is_hurting and not _player.health_controller.immortal)
	enemy.combat_brain.disabled = false
	enemy.reset_for_retry()
	enemy.global_position = Vector2(26.0, 0.0)
	# Approach diagonally without overlapping body capsules, then step away.
	# The separate wall case already checks a collision-limited step.
	_player.global_position = Vector2(-8.0, 24.0)
	_player.facing = Vector2.RIGHT
	enemy.target = _player
	enemy.attack_cooldown_timer.stop()
	enemy.combat_brain.enable_state_by_name("telegraph")
	enemy.combat_brain.disabled = true
	var dodge_resolution_count := resolved_steps.size()
	var dodge_travel_seconds := _adapter.tuning.step_distance / _adapter.tuning.step_speed
	var telegraph_remaining := maxf(0.01, dodge_travel_seconds - 0.02)
	enemy._phase_elapsed = enemy.tuning.windup_seconds - telegraph_remaining
	var counter_windows: Array[G08PracticeEnemy] = []
	_adapter.counter_window_opened.connect(func(target: G08PracticeEnemy, _duration: float): counter_windows.append(target))
	var dodging_hurtbox := _player.get_node("HurtBox") as HurtBox
	var player_hp_before_dodge := _player.health_controller.hp
	var attack_sequence_before_dodge := enemy.attack_sequence
	var timed_dodge := _adapter.handle_technique_action(G08CultivationCombatAdapter.RO_YAN_STEP, Vector2.LEFT)
	# Commit the strike in the same frame as the dodge request. Waiting a frame
	# first can let the short dash finish before the test creates the incoming hit.
	enemy._begin_strike()
	await _wait_frames(1)
	if not timed_dodge.ok or dodging_hurtbox.monitoring or enemy.attack_sequence != attack_sequence_before_dodge + 1:
		print("DODGE_FIXTURE_FAILURE ", {
			"action": timed_dodge, "input_enabled": _player.input_enabled,
			"hurt": _player.is_hurting, "immortal": _player.health_controller.immortal,
			"hurtbox_monitoring": dodging_hurtbox.monitoring,
			"dash_remaining": _adapter._dash_distance_remaining,
			"player_position": _player.global_position, "enemy_position": enemy.global_position,
			"enemy_state": enemy.combat_brain.current_state.name,
			"attack_sequence_before": attack_sequence_before_dodge, "attack_sequence_after": enemy.attack_sequence,
			"counter_remaining": _adapter.counter_window_remaining,
		})
	_check("R starts during a closing melee telegraph and disables incoming HurtBox checks",
		timed_dodge.ok and not dodging_hurtbox.monitoring and enemy.attack_sequence == attack_sequence_before_dodge + 1)
	var dodge_wait_frames := 0
	while resolved_steps.size() <= dodge_resolution_count and dodge_wait_frames < 120:
		await _wait_frames(1)
		dodge_wait_frames += 1
	var dodge_resolved := resolved_steps.size() > dodge_resolution_count
	_check("a committed melee hit misses during the collision-checked dodge and HurtBox monitoring returns",
		dodge_resolved and _player.health_controller.hp == player_hp_before_dodge
		and dodging_hurtbox.monitoring and _player.input_enabled)
	_check("dodging the committed telegraph opens one brief counter window", counter_windows.size() == 1
		and counter_windows[0] == enemy and _adapter.counter_window_remaining > 0.0)
	var counter_bystander := SKIRMISHER_SCENE.instantiate() as G08PracticeEnemy
	counter_bystander.combat_brain.disabled = true
	counter_bystander.global_position = Vector2(34.0, 0.0)
	add_child(counter_bystander)
	await _wait_frames(3)
	_check("a live dodge counter is shown only over its committed opponent",
		enemy.counter_cue_label.visible and enemy.counter_cue_label.text.contains("A 反击")
		and enemy.counter_cue_label.text.contains("F 需靠近")
		and not counter_bystander.counter_cue_label.visible)
	var bystander_hp_before_counter := counter_bystander.health_controller.hp
	enemy._transition(&"recovery")
	enemy.combat_brain.disabled = true
	enemy._set_melee_hit_active(false)
	enemy.is_attacking = false
	_player.global_position = Vector2.ZERO
	_player.facing = Vector2.RIGHT
	var hp_before_counter := enemy.health_controller.hp
	var received_techniques: Array[StringName] = []
	enemy.hit_received.connect(func(source: Node2D, amount: int, technique_id: StringName):
		if source == _player and amount > 0:
			received_techniques.append(technique_id)
	)
	var counter := _adapter.handle_practice_strike(Vector2.RIGHT)
	var counter_damage := int(counter.get("damage", -1))
	var counter_request: Dictionary = practice_hit_requests.back() if not practice_hit_requests.is_empty() else {}
	_check("A consumes the window as a target-locked counter strike with bonus damage",
		bool(counter.get("ok", false)) and String(counter.get("code", "")) == "counter_strike"
		and bool(counter.get("counter", false))
		and counter_damage == _adapter.tuning.practice_strike_damage + enemy.tuning.counter_bonus_damage
		and bool(counter_request.get("counter", false))
		and counter_request.get("target_ids", []) == ["practice_rusher"]
		and int(counter_request.get("damage", -1)) == counter_damage)
	await get_tree().create_timer(0.08).timeout
	var counter_damage_number := _latest_damage_number(enemy)
	_check("counter hit lands only on its marked opponent", counter_damage > 0 and enemy.health_controller.hp == hp_before_counter - counter_damage
		and _adapter.practice_strike_hit_box.only_target == enemy
		and counter_bystander.health_controller.hp == bystander_hp_before_counter
		and counter_damage_number != null and counter_damage_number.text.contains("−%d" % counter_damage)
		and received_techniques == [G08CultivationCombatAdapter.COUNTER_STRIKE]
		and _damage_number_labels(counter_bystander).is_empty())
	_check("counter window is consumed after one counter", is_zero_approx(_adapter.counter_window_remaining))
	_check("using A clears the visible counter prompt immediately",
		not enemy.counter_cue_label.visible)
	await get_tree().create_timer(_adapter.tuning.practice_strike_cooldown_seconds + 0.05).timeout
	var hp_before_regular_strike := enemy.health_controller.hp
	var regular_strike := _adapter.handle_practice_strike(Vector2.RIGHT)
	var regular_strike_damage := int(regular_strike.get("damage", -1))
	var regular_strike_request: Dictionary = practice_hit_requests.back() if not practice_hit_requests.is_empty() else {}
	_check("a later ordinary A strike has base damage and does not reuse the counter",
		bool(regular_strike.get("ok", false)) and String(regular_strike.get("code", "")) == "practice_strike"
		and not bool(regular_strike.get("counter", false))
		and regular_strike_damage == _adapter.tuning.practice_strike_damage
		and not bool(regular_strike_request.get("counter", false))
		and int(regular_strike_request.get("damage", -1)) == regular_strike_damage)
	await get_tree().create_timer(0.08).timeout
	var regular_damage_number := _latest_damage_number(enemy)
	_check("ordinary strike still uses the shared HurtBox damage path", regular_strike_damage > 0
		and enemy.health_controller.hp == hp_before_regular_strike - regular_strike_damage
		and regular_damage_number != null and regular_damage_number.text.contains("−%d" % regular_strike_damage)
		and received_techniques.size() == 2
		and received_techniques[1] == G08CultivationCombatAdapter.PRACTICE_STRIKE)
	await get_tree().create_timer(1.05).timeout
	_check("floating damage numbers clear after their brief timeout", _damage_number_labels(enemy).is_empty())
	var ordinary_dodge := _adapter.handle_technique_action(G08CultivationCombatAdapter.RO_YAN_STEP, Vector2.UP)
	await get_tree().create_timer(0.15).timeout
	_check("a normal dodge outside a committed telegraph cannot grant a counter", ordinary_dodge.ok
		and counter_windows.size() == 1 and is_zero_approx(_adapter.counter_window_remaining)
		and dodging_hurtbox.monitoring)
	_adapter._counter_target = counter_bystander
	_adapter.counter_window_remaining = 0.01
	counter_bystander.set_counter_window_feedback(0.01)
	await _wait_frames(2)
	_check("an expired counter window clears its target prompt",
		is_zero_approx(_adapter.counter_window_remaining)
		and not counter_bystander.counter_cue_label.visible)
	var teardown_adapter := ADAPTER_SCENE.instantiate() as G08CultivationCombatAdapter
	add_child(teardown_adapter)
	teardown_adapter._counter_target = counter_bystander
	teardown_adapter.counter_window_remaining = 0.5
	counter_bystander.set_counter_window_feedback(0.5)
	teardown_adapter.queue_free()
	await _wait_frames(2)
	_check("combat adapter teardown clears its target prompt",
		not counter_bystander.counter_cue_label.visible)
	enemy.reset_for_retry()
	enemy.combat_brain.disabled = true
	_player.global_position = Vector2.ZERO
	_player.facing = Vector2.RIGHT
	enemy.global_position = Vector2(34.0, 0.0)
	counter_bystander.global_position = Vector2(48.0, 0.0)
	await _wait_frames(2)
	_adapter._counter_target = enemy
	_adapter.counter_window_remaining = 0.6
	enemy.set_counter_window_feedback(0.6, "F 火弹（耗灵 8）")
	var counter_fireball_hp_before := enemy.health_controller.hp
	var locked_counter_mana_before := _player.mana
	var only_dodge_techniques: Array[StringName] = [
		G08CultivationCombatAdapter.WIND_ART,
		G08CultivationCombatAdapter.RO_YAN_STEP,
	]
	_adapter.update_host_progression(8, only_dodge_techniques)
	_adapter._physics_process(0.0)
	var locked_counter_fireball := _adapter.handle_technique_action(G08CultivationCombatAdapter.FIREBALL)
	_check("counter prompt and F input respect the Host-confirmed Fireball unlock",
		not locked_counter_fireball.ok and locked_counter_fireball.code == "technique_locked"
		and enemy.counter_cue_label.text.contains("A 反击")
		and not enemy.counter_cue_label.text.contains("F")
		and is_equal_approx(_player.mana, locked_counter_mana_before)
		and enemy.health_controller.hp == counter_fireball_hp_before
		and _adapter.counter_window_remaining > 0.0)
	_adapter.update_host_progression(8, all_techniques)
	_adapter._physics_process(0.0)
	_check("ready Fireball counter is advertised with its mana cost",
		enemy.counter_cue_label.text.contains("F 火弹")
		and enemy.counter_cue_label.text.contains("耗灵 8"))
	_player.facing = Vector2.LEFT
	_adapter._physics_process(0.0)
	_check("counter cue requires facing the committed target before F can count",
		enemy.counter_cue_label.text.contains("F 需转向目标"))
	_player.facing = Vector2.RIGHT
	enemy.global_position = Vector2(60.0, 0.0)
	_adapter._physics_process(0.0)
	_check("counter cue requires closing to Fireball contact range before F can count",
		enemy.counter_cue_label.text.contains("F 需靠近"))
	enemy.global_position = Vector2(34.0, 0.0)
	_adapter._physics_process(0.0)
	var low_counter_mana := _adapter.tuning.fireball_mana_cost - 1.0
	_player.mana = low_counter_mana
	_adapter._physics_process(0.0)
	_check("low mana keeps the free A counter and explains why F is unavailable",
		enemy.counter_cue_label.text.contains("A 反击")
		and enemy.counter_cue_label.text.contains("F 灵力不足")
		and enemy.counter_cue_label.text.contains("7/8"))
	_adapter.fireball_cooldown_remaining = 0.4
	_adapter._physics_process(0.0)
	_check("a learned fireball counter reports its remaining cooldown",
		enemy.counter_cue_label.text.contains("F 冷却 0.4s"))
	_adapter.fireball_cooldown_remaining = 0.0
	_adapter._physics_process(0.0)
	var low_mana_counter_fireball := _adapter.handle_technique_action(G08CultivationCombatAdapter.FIREBALL)
	_check("insufficient mana preserves the fireball counter window for the free A option",
		not low_mana_counter_fireball.ok and low_mana_counter_fireball.code == "insufficient_mana"
		and is_equal_approx(_player.mana, low_counter_mana)
		and enemy.health_controller.hp == counter_fireball_hp_before
		and _adapter.counter_window_remaining > 0.0 and enemy.counter_cue_label.visible)
	_player.mana = _player.max_mana
	_adapter._physics_process(0.0)
	_check("restored mana updates the live counter prompt with the fireball cost",
		enemy.counter_cue_label.text.contains("F 火弹")
		and enemy.counter_cue_label.text.contains("耗灵 8"))
	var counter_fireball_mana_before := _player.mana
	var counter_fireball_bystander_hp := counter_bystander.health_controller.hp
	var counter_fireball_techniques: Array[StringName] = []
	enemy.hit_received.connect(func(source: Node2D, amount: int, technique_id: StringName):
		if source == _player and amount > 0:
			counter_fireball_techniques.append(technique_id)
	)
	var counter_fireball := _adapter.handle_technique_action(G08CultivationCombatAdapter.FIREBALL)
	var counter_fireball_damage := _adapter.tuning.fireball_damage + enemy.tuning.counter_bonus_damage
	var counter_fireball_request: Dictionary = practice_hit_requests.back() if not practice_hit_requests.is_empty() else {}
	_check("F spends mana to trade the counter window for a stronger locked fireball counter",
		counter_fireball.ok and counter_fireball.code == "counter_fireball_cast"
		and bool(counter_fireball.get("counter", false))
		and int(counter_fireball.get("damage", -1)) == counter_fireball_damage
		and is_equal_approx(_player.mana, counter_fireball_mana_before - _adapter.tuning.fireball_mana_cost)
		and counter_fireball_request.get("action") == G08CultivationCombatAdapter.FIREBALL
		and bool(counter_fireball_request.get("counter", false))
		and counter_fireball_request.get("target_ids", []) == ["practice_rusher"]
		and int(counter_fireball_request.get("damage", -1)) == counter_fireball_damage)
	await get_tree().create_timer(0.08).timeout
	_check("counter fireball hits only its committed target, registers as a challenge counter, and consumes the window",
		enemy.health_controller.hp == counter_fireball_hp_before - counter_fireball_damage
		and counter_bystander.health_controller.hp == counter_fireball_bystander_hp
		and _adapter.fireball_hit_box.only_target == enemy
		and _adapter.fireball_hit_box.technique_id == G08CultivationCombatAdapter.COUNTER_STRIKE
		and counter_fireball_techniques == [G08CultivationCombatAdapter.COUNTER_STRIKE]
		and is_zero_approx(_adapter.counter_window_remaining)
		and not enemy.counter_cue_label.visible)
	counter_bystander.queue_free()
	await _wait_frames(2)
	await get_tree().create_timer(_adapter.tuning.fireball_cooldown_seconds + 0.05).timeout
	enemy.reset_for_retry()
	enemy.health_controller.immortal = false
	enemy.health_controller.hp = enemy.health_controller.max_hp - _adapter.tuning.practice_strike_damage
	enemy.global_position = Vector2(26.0, 0.0)
	enemy.combat_brain.disabled = true
	await get_tree().physics_frame

	enemy.combat_brain.disabled = true
	_player.global_position = Vector2.ZERO
	_player.facing = Vector2.RIGHT
	enemy.global_position = Vector2(80.0, 0.0)
	var mana_before_miss := _player.mana
	var fireball_miss := _adapter.handle_technique_action(G08CultivationCombatAdapter.FIREBALL)
	_check("F action outside close-contact range is rejected without mana spend",
		not fireball_miss.ok and fireball_miss.code == "out_of_range" and _player.mana == mana_before_miss)
	enemy.global_position = Vector2(34.0, 0.0)
	var locked_mana_before_input_loss := _player.mana
	var locked_hp_before_input_loss := enemy.health_controller.hp
	var practice_requests_before_input_loss := practice_hit_requests.size()
	_player.input_enabled = false
	var delayed_fireball := _adapter.handle_technique_action(G08CultivationCombatAdapter.FIREBALL)
	var delayed_strike := _adapter.handle_practice_strike(Vector2.RIGHT)
	await get_tree().create_timer(0.05).timeout
	_player.input_enabled = true
	await get_tree().create_timer(0.05).timeout
	_check("delayed F/A input received while controls are unavailable is dropped",
		not delayed_fireball.ok and delayed_fireball.code == "input_unavailable"
		and not delayed_strike.ok and delayed_strike.code == "input_unavailable"
		and is_equal_approx(_player.mana, locked_mana_before_input_loss)
		and enemy.health_controller.hp == locked_hp_before_input_loss
		and practice_hit_requests.size() == practice_requests_before_input_loss)
	var hp_before_fireball := enemy.health_controller.hp
	var player_hp_before_fireball := _player.health_controller.hp
	var fireball_damage_events: Array[int] = []
	enemy.hit_received.connect(func(_source: Node2D, _amount: int, technique_id: StringName):
		if technique_id == G08CultivationCombatAdapter.FIREBALL:
			fireball_damage_events.append(1))
	var fireball := _adapter.handle_technique_action(G08CultivationCombatAdapter.FIREBALL)
	_check("F action spends mana and reports the optional practice target",
		fireball.ok and fireball.code == "fireball_cast" and _player.mana < mana_before_miss)
	await get_tree().create_timer(0.08).timeout
	var fireball_applied_damage := hp_before_fireball - enemy.health_controller.hp
	var fireball_damage_number := _latest_damage_number(enemy)
	_check("close-contact 火弹术 damages through the enemy HurtBox",
		enemy.health_controller.hp < hp_before_fireball and enemy.health_meter.current_hp == enemy.health_controller.hp
		and _player.health_controller.hp == player_hp_before_fireball
		and fireball_damage_events.size() == 1
		and enemy.get_node_or_null("G08HitSpark") != null
		and fireball_damage_number != null and fireball_damage_number.text.contains("−%d" % fireball_applied_damage))
	var hp_after_fireball := enemy.health_controller.hp
	var number_count_before_duplicate := _damage_number_labels(enemy).size()
	enemy.health_controller.immortal = false
	enemy.combat_hurt_box._on_hitbox_entered(_adapter.fireball_hit_box)
	_check("one fireball hitbox cannot damage the same target twice after recovery expires",
		enemy.health_controller.hp == hp_after_fireball and fireball_damage_events.size() == 1
		and _damage_number_labels(enemy).size() == number_count_before_duplicate)
	var hp_before_blocked_feedback := enemy.health_controller.hp
	var number_count_before_blocked_hit := _damage_number_labels(enemy).size()
	enemy.health_controller.immortal = true
	var blocked_hit_feedback: Array[int] = []
	enemy.hit_received.connect(func(_source: Node2D, _amount: int, _technique_id: StringName):
		blocked_hit_feedback.append(1))
	_player.hit_box.hp_change = -1
	enemy.combat_hurt_box._on_hitbox_entered(_player.hit_box)
	_check("blocked HP change emits no phantom hit feedback",
		enemy.health_controller.hp == hp_before_blocked_feedback and blocked_hit_feedback.is_empty()
		and _damage_number_labels(enemy).size() == number_count_before_blocked_hit)
	enemy.health_controller.immortal = false
	var mana_after_fireball := _player.mana
	var fireball_cooldown := _adapter.handle_technique_action(G08CultivationCombatAdapter.FIREBALL)
	_check("F cooldown blocks repeated casts without an extra resource charge",
		not fireball_cooldown.ok and fireball_cooldown.code == "cooldown" and _player.mana == mana_after_fireball)
	await get_tree().create_timer(0.18).timeout
	var hit_feedback_count := [0]
	enemy.hit_received.connect(func(source: Node2D, amount: int, technique_id: StringName):
		if source == _player and amount == 4 and technique_id == &"weapon":
			hit_feedback_count[0] += 1)
	_player.hit_box.hp_change = -4
	enemy.combat_hurt_box._on_hitbox_entered(_player.hit_box)
	_check("existing Player HitBox routes damage and hit feedback to practice enemy",
		enemy.health_controller.hp == hp_before_fireball - 12 and enemy.health_meter.current_hp == enemy.health_controller.hp
		and hit_feedback_count[0] == 1)
	_check("incoming hit interrupts the enemy into stagger", enemy.combat_brain.current_state.name == "stagger")
	var hp_before_invalid_hits := enemy.health_controller.hp
	_player.hit_box.hp_change = 4
	enemy.combat_hurt_box._on_hitbox_entered(_player.hit_box)
	(enemy.hit_box as G08CombatHitBox).configure(enemy, 3, &"self_hit")
	enemy.combat_hurt_box._on_hitbox_entered(enemy.hit_box)
	_check("practice HurtBox rejects positive healing hits and enemy self-hits",
		enemy.health_controller.hp == hp_before_invalid_hits)
	_player.hit_box.hp_change = -4
	enemy.global_position = Vector2(600.0, 0.0)
	_player.global_position = Vector2.ZERO
	await _wait_frames(2)

	var skirmisher := SKIRMISHER_SCENE.instantiate() as G08PracticeEnemy
	add_child(skirmisher)
	await _wait_frames(3)
	skirmisher.combat_brain.disabled = true
	skirmisher.global_position = Vector2(20.0, 0.0)
	skirmisher._tick_chase()
	_check("ranged archetype opens space when a player presses inside its keep-distance band",
		skirmisher.target == _player and skirmisher.velocity.x > 0.0)
	skirmisher.velocity = Vector2.ZERO
	skirmisher.global_position = Vector2(100.0, 0.0)
	var ranged_style: Array[StringName] = []
	var ranged_projectiles := [0]
	var player_hurtbox := _player.get_node("HurtBox") as HurtBox
	var player_projectile_area_hits := [0]
	player_hurtbox.area_entered.connect(func(area: Area2D):
		if area is G08CombatHitBox and (area as G08CombatHitBox).technique_id == &"practice_projectile":
			player_projectile_area_hits[0] += 1)
	skirmisher.attack_telegraphed.connect(func(_target: PlayerEntity, style: StringName): ranged_style.append(style))
	skirmisher.practice_projectile_launched.connect(func(projectile: G08PracticeProjectile):
		ranged_projectiles[0] += 1)
	skirmisher.combat_brain.disabled = false
	skirmisher.combat_brain.enable_state_by_name("idle")
	await get_tree().create_timer(skirmisher.tuning.windup_seconds + 0.08).timeout
	_check("skirmisher signals a readable ranged telegraph and launches its projectile",
		ranged_style.has(&"ranged") and ranged_projectiles[0] > 0)
	await get_tree().create_timer(0.45).timeout
	_check("practice projectile damages through player HurtBox without self-hitting",
		_player.health_controller.hp < player_hp_before_fireball and player_projectile_area_hits[0] > 0
		and player_hurtbox.monitoring)
	skirmisher.combat_brain.disabled = true
	skirmisher.health_controller.immortal = false
	skirmisher.health_controller.change_hp(-100, "runner")
	await get_tree().process_frame
	var stale_skirmisher_projectile := false
	for projectile_node in get_tree().get_nodes_in_group("g08_practice_projectile"):
		if (projectile_node as G08PracticeProjectile).attacker == skirmisher:
			stale_skirmisher_projectile = true
	_check("ranged opponent defeat clears its in-flight practice projectiles", not stale_skirmisher_projectile)

	var down_requests: Array[Dictionary] = []
	enemy.practice_opponent_down.connect(func(request: Dictionary): down_requests.append(request))
	enemy.health_controller.immortal = false
	enemy._on_damage_received(_player, 3, &"defeat_cleanup_probe", &"defeat_cleanup_probe")
	var damage_number_active_before_defeat := not _damage_number_labels(enemy).is_empty()
	enemy.health_controller.change_hp(-100, "runner")
	enemy._begin_down()
	await get_tree().process_frame
	_check("enemy defeat hides opponent and emits exactly one non-progression request",
		enemy.defeated and not enemy.visible and down_requests.size() == 1
		and not down_requests[0].canonical_effect and not down_requests[0].progression_request
		and not down_requests[0].reward_request and is_instance_valid(enemy))
	_check("enemy defeat clears any active floating damage number",
		damage_number_active_before_defeat and _damage_number_labels(enemy).is_empty())
	enemy.reset_for_retry()
	enemy._on_damage_received(_player, 2, &"retry_cleanup_probe", &"retry_cleanup_probe")
	var damage_number_active_before_retry := not _damage_number_labels(enemy).is_empty()
	enemy.reset_for_retry()
	await get_tree().process_frame
	_check("practice enemy is alive and visible after explicit retry",
		not enemy.defeated and enemy.visible and enemy.health_controller.hp == enemy.health_controller.max_hp)
	_check("explicit retry clears any active floating damage number",
		damage_number_active_before_retry and _damage_number_labels(enemy).is_empty())
	await get_tree().physics_frame
	_check("respawn rearms the practice HurtBox",
		enemy.combat_hurt_box.monitoring and enemy.combat_hurt_box.monitorable)
	var retry_hp := enemy.health_controller.hp
	_player.hit_box.hp_change = -1
	enemy.combat_hurt_box._on_hitbox_entered(_player.hit_box)
	_check("respawned opponent can take damage again", enemy.health_controller.hp == retry_hp - 1)
	enemy.health_controller.hp = enemy.health_controller.max_hp
	_player.hit_box.hp_change = -4

	var encounter := ENCOUNTER_SCENE.instantiate() as G08PracticeEncounter
	encounter.position = Vector2(1200.0, 1200.0)
	add_child(encounter)
	await _wait_frames(3)
	var resolution_requests: Array[Dictionary] = []
	var retry_requests: Array[Dictionary] = []
	encounter.practice_resolution_requested.connect(func(request: Dictionary): resolution_requests.append(request))
	encounter.practice_retry_requested.connect(func(request: Dictionary): retry_requests.append(request))
	_player.facing = Vector2.LEFT
	var begin := encounter.begin(_player)
	_check("optional two-archetype practice encounter begins without world progression", begin.ok
		and begin.opponent_count == 2)
	var opening_priority_opponent := encounter.enemies[0]
	var opening_follow_up_opponent := encounter.enemies[1]
	var opening_direction := _player.global_position.direction_to(opening_priority_opponent.global_position)
	_check("advanced sparring faces the designated first target and shows a wider HP meter",
		_player.facing.dot(opening_direction) > 0.99
		and opening_priority_opponent.health_meter != null and opening_priority_opponent.health_meter.width >= 52.0
		and encounter.enemies[1].weapon != null and encounter.enemies[1].weapon.power == 1)
	_player.health_controller.clear_recovery_invulnerability()
	var incoming_damage_enemy := encounter.enemies[0]
	var incoming_hp_before := _player.health_controller.hp
	var incoming_hurtbox := _player.get_node("HurtBox") as HurtBox
	incoming_hurtbox._on_hitbox_entered(incoming_damage_enemy.hit_box)
	var incoming_damage := incoming_hp_before - _player.health_controller.hp
	var incoming_damage_numbers := _incoming_damage_number_labels(_player)
	_check("a real practice hit applies the reduced cudgel damage and shows the loss over the player",
		incoming_damage == incoming_damage_enemy.weapon.power and incoming_damage_numbers.size() == 1
		and incoming_damage_numbers[0].text == "−%d" % incoming_damage
		and incoming_damage_numbers[0].get_parent() == _player)
	await get_tree().create_timer(0.7).timeout
	_check("incoming damage number fades while the encounter remains active",
		encounter.active and _incoming_damage_number_labels(_player).is_empty())
	_check("optional advanced sparring shows its target, attack range, facing cue, and counter status",
		encounter._objective_label != null and encounter._objective_label.visible
		and encounter._objective_label.text.contains("近战冲阵者")
		and encounter._objective_label.text.contains("/50px")
		and encounter._objective_label.text.contains("横扫红框后R闪开窗")
		and (encounter._objective_label.text.contains("靠近面向")
			or encounter._objective_label.text.contains("转向后A")
			or encounter._objective_label.text.contains("面向按A"))
		and encounter._objective_label.text.contains("阶段1 · 先击")
		and not encounter._counter_goal_met and not encounter._counter_goal_failed)
	_check("the ranged follow-up stays in reserve until the player lands the first counter",
		opening_follow_up_opponent.practice_stage_locked
		and opening_follow_up_opponent._find_target_in_range() == null
		and encounter._objective_label.text.contains("阶段1 · 先击近战冲阵者")
		and not encounter._objective_label.text.contains("阶段2"))
	var priority_opponent := encounter.enemies[0]
	var other_opponent := encounter.enemies[1]
	priority_opponent._on_damage_received(_player, 1, G08CultivationCombatAdapter.PRACTICE_STRIKE, &"practice_strike")
	_check("ordinary practice strikes do not satisfy the counter challenge",
		not encounter._counter_goal_met and not encounter._counter_goal_failed)
	priority_opponent._on_damage_received(_player, 1, G08CultivationCombatAdapter.COUNTER_STRIKE, &"counter_strike")
	await get_tree().physics_frame
	await get_tree().physics_frame
	_check("a landed melee counter releases real ranged pressure while preserving the rusher-first order",
		encounter._counter_goal_met and not encounter._counter_goal_failed
		and not encounter._priority_target_completed and not encounter._priority_order_failed
		and not opening_follow_up_opponent.practice_stage_locked
		and opening_follow_up_opponent._find_target_in_range() == _player
		and encounter._objective_label.text.contains("阶段1 · 先击近战冲阵者")
		and encounter._objective_label.text.contains("近战反击已完成"))
	priority_opponent.health_controller.immortal = false
	priority_opponent.health_controller.change_hp(-100, "runner_priority_target")
	_check("defeating the countered melee rusher opens the ranged follow-up objective",
		encounter._priority_target_completed and not encounter._priority_order_failed
		and encounter._counter_goal_met and not encounter._counter_goal_failed
		and not opening_follow_up_opponent.practice_stage_locked
		and encounter._objective_label.text.contains("阶段2 · 目标远程牵制者"))
	other_opponent._on_damage_received(_player, 1, G08CultivationCombatAdapter.COUNTER_STRIKE, &"counter_strike")
	_check("a landed counter on the opened ranged target completes the second counter objective",
		encounter._follow_up_counter_goal_met and not encounter._follow_up_counter_goal_failed
		and encounter._objective_label.text.contains("阶段2 · 目标远程牵制者")
		and encounter._objective_label.text.contains("远程牵制者"))
	other_opponent.health_controller.immortal = false
	other_opponent.health_controller.change_hp(-100, "runner")
	await get_tree().process_frame
	_check("only a practice request reports round completion", resolution_requests.size() == 1
		and bool(resolution_requests[0].get("priority_goal_met", false))
		and bool(resolution_requests[0].get("challenge_goal_met", false))
		and bool(resolution_requests[0].get("counter_goal_met", false))
		and not resolution_requests[0].progression_request and not resolution_requests[0].reward_request)
	_player.health_controller.immortal = false
	_player.health_controller.hp = _player.health_controller.max_hp
	var repeat_begin := encounter.begin(_player)
	_check("resolved sparring can restart with fresh objective progress",
		repeat_begin.ok and not encounter._priority_target_completed and not encounter._priority_order_failed
		and not encounter._counter_goal_met and not encounter._counter_goal_failed
		and not encounter._follow_up_target_completed and not encounter._follow_up_counter_goal_met
		and not encounter._follow_up_counter_goal_failed
		and encounter._objective_label.visible
		and encounter._objective_label.text.contains("阶段1 · 先击近战冲阵者"))
	priority_opponent._on_damage_received(_player, 1, G08CultivationCombatAdapter.COUNTER_STRIKE, &"counter_strike")
	other_opponent.health_controller.immortal = false
	other_opponent.health_controller.change_hp(-100, "runner_wrong_order")
	_check("defeating the other opponent first marks the optional target order missed",
		encounter._priority_order_failed and encounter._counter_goal_met
		and encounter._objective_label.text.contains("顺序失误"))
	priority_opponent.health_controller.immortal = false
	priority_opponent.health_controller.change_hp(-100, "runner")
	await get_tree().process_frame
	_check("a missed target-order objective does not block the non-canonical round",
		resolution_requests.size() == 2 and not bool(resolution_requests[1].get("priority_goal_met", true))
		and bool(resolution_requests[1].get("priority_goal_failed", false))
		and bool(resolution_requests[1].get("counter_goal_met", false))
		and not resolution_requests[1].progression_request and not resolution_requests[1].reward_request)
	_player.health_controller.immortal = false
	_player.health_controller.hp = _player.health_controller.max_hp
	var no_counter_begin := encounter.begin(_player)
	_check("a new sparring round clears the previous attempt result",
		no_counter_begin.ok and not encounter._priority_order_failed
		and not encounter._counter_goal_met and not encounter._counter_goal_failed)
	_check("a restarted two-stage round returns the ranged opponent to reserve",
		opening_follow_up_opponent.practice_stage_locked
		and opening_follow_up_opponent._find_target_in_range() == null)
	priority_opponent.health_controller.immortal = false
	priority_opponent.health_controller.change_hp(-100, "runner_no_counter")
	other_opponent.health_controller.immortal = false
	other_opponent.health_controller.change_hp(-100, "runner_after_priority")
	await get_tree().process_frame
	_check("defeating the priority target first without a landed counter fails the challenge",
		resolution_requests.size() == 3 and bool(resolution_requests[2].get("priority_goal_failed", false))
		and bool(resolution_requests[2].get("counter_goal_failed", false))
		and not bool(resolution_requests[2].get("counter_goal_met", true))
		and not resolution_requests[2].progression_request and not resolution_requests[2].reward_request)
	_player.health_controller.immortal = false
	_player.health_controller.hp = _player.health_controller.max_hp
	encounter.begin(_player)
	_player.health_controller.immortal = false
	_player.health_controller.hp = 0
	_check("player defeat requests Host-owned restoration", retry_requests.size() == 1
		and retry_requests[0].host_must_restore_player and not retry_requests[0].canonical_effect)
	var retry_id := int(retry_requests[0].get("retry_id", 0)) if not retry_requests.is_empty() else 0
	_check("encounter refuses to retry before explicit Host recovery acknowledgement",
		retry_id > 0
		and encounter.retry_after_host_respawn(retry_id).code == "host_recovery_not_acknowledged"
		and encounter.acknowledge_host_recovery(retry_id).code == "player_not_restored")
	_player.health_controller.hp = _player.health_controller.max_hp
	var retry_state_machine := _player.get_node_or_null("StateMachine") as StateMachine
	if retry_state_machine != null and retry_state_machine.initialized:
		retry_state_machine.enable_state_by_name("move")
	await _player.disable_entity(false)
	_player.is_hurting = false
	_check("Host recovery acknowledgement requires restored player controls",
		encounter.acknowledge_host_recovery(retry_id).ok)
	_check("Host-restored player can retry the practice encounter",
		encounter.retry_after_host_respawn(retry_id).ok and encounter.active)
	_check("Host-approved retry resets the optional target-order objective",
		not encounter._priority_target_completed and not encounter._priority_order_failed
		and not encounter._counter_goal_met and not encounter._counter_goal_failed
		and not encounter._follow_up_target_completed and not encounter._follow_up_counter_goal_met
		and not encounter._follow_up_counter_goal_failed
		and opening_follow_up_opponent.practice_stage_locked
		and encounter._objective_label.text.contains("阶段1 · 先击近战冲阵者"))
	await get_tree().process_frame
	_check("Host retry clears stale incoming damage numbers",
		_incoming_damage_number_labels(_player).is_empty())

	var player_hurt_box := _player.get_node("HurtBox") as HurtBox
	var exit_start_position := _player.global_position
	var exit_adapter := ADAPTER_SCENE.instantiate() as G08CultivationCombatAdapter
	add_child(exit_adapter)
	var exit_adapter_config := exit_adapter.configure(_player, 8, all_techniques)
	var exit_step := exit_adapter.handle_technique_action(G08CultivationCombatAdapter.RO_YAN_STEP, Vector2.RIGHT)
	exit_adapter.queue_free()
	await get_tree().process_frame
	await get_tree().physics_frame
	_check("scene exit during 罗烟步 restores player controls and incoming-hit checks",
		exit_adapter_config.ok and exit_step.ok
		and _player.input_enabled and player_hurt_box.monitoring
		and _player.global_position == exit_start_position)

	# Exercise the ordinary player HealthController → hurt/death StateMachine path
	# in isolation so the combat fixtures above are not left with lethal HP.
	_player.health_controller.immortal = true
	var lifecycle_player := PLAYER_SCENE.instantiate() as PlayerEntity
	add_child(lifecycle_player)
	lifecycle_player.global_position = Vector2(-10000.0, -10000.0)
	await _wait_frames(2)
	lifecycle_player.health_controller.max_hp = 10
	lifecycle_player.health_controller.hp = 10
	lifecycle_player.facing = Vector2.RIGHT
	var lifecycle_hurtbox := lifecycle_player.get_node("HurtBox") as HurtBox
	lifecycle_hurtbox._on_hitbox_entered(_player.hit_box)
	await _wait_frames(2)
	var lifecycle_state_machine := lifecycle_player.get_node("StateMachine") as StateMachine
	_check("a normal hit reduces HP, enters hurt, and knocks the player opposite the facing direction",
		lifecycle_player.health_controller.hp == 6
		and lifecycle_state_machine.current_state.name == "hurt"
		and lifecycle_player.is_hurting and lifecycle_player.velocity.x < 0.0
		and lifecycle_player.health_controller.immortal)
	lifecycle_player.health_controller.immortal = true
	lifecycle_player.health_controller.immortal = false
	_check("ending an attack-state immunity window does not cancel hurt recovery invulnerability",
		lifecycle_player.health_controller.immortal)
	lifecycle_hurtbox._on_hitbox_entered(_player.hit_box)
	_check("recovery invulnerability rejects a duplicate hit without changing HP",
		lifecycle_player.health_controller.hp == 6)
	await get_tree().create_timer(lifecycle_player.health_controller.recovery_time + 0.05).timeout
	_check("recovery invulnerability expires and the hurt state returns to movement",
		not lifecycle_player.health_controller.immortal
		and lifecycle_state_machine.current_state.name == "move"
		and not lifecycle_player.is_hurting)
	lifecycle_player.health_controller.hp = 1
	lifecycle_hurtbox._on_hitbox_entered(_player.hit_box)
	await _wait_frames(2)
	_check("lethal damage resolves directly to death and disables player input",
		lifecycle_player.health_controller.hp == 0
		and lifecycle_state_machine.current_state.name == "death"
		and lifecycle_player.is_hurting and not lifecycle_player.input_enabled)
	await get_tree().create_timer(lifecycle_player.health_controller.recovery_time + 0.1).timeout
	_check("lethal damage remains in death beyond the normal hurt recovery window",
		lifecycle_player.health_controller.hp == 0
		and lifecycle_state_machine.current_state.name == "death"
		and lifecycle_player.is_hurting and not lifecycle_player.input_enabled)
	lifecycle_player.queue_free()
	await _verify_practice_best_record_persistence(encounter)

func _verify_practice_best_record_persistence(encounter: G08PracticeEncounter) -> void:
	const TEST_SAVE_PATH := "user://g08-practice-best-record-cultivation-runner.tres"
	_remove_test_save(TEST_SAVE_PATH)
	SaveFileManager.test_save_file_path = TEST_SAVE_PATH
	encounter._best_clear_elapsed_seconds = 42.5
	encounter._best_clear_damage_taken = 2
	encounter._best_flawless_clear_elapsed_seconds = 38.25
	encounter._cache_best_records_for_revisit()
	var encounter_path := String(encounter.get_path())
	var save_result := DataManager.save_game()
	var persisted := SaveFileManager.load_save_file() as SaveFileManager
	var saved_node_data: Variant = persisted.nodes_data.get(encounter_path, {}) if persisted != null else {}
	var saved_records: Variant = saved_node_data.get("records", {}) if saved_node_data is Dictionary else {}
	var saved_record: Variant = saved_records.get(encounter._best_record_key(), {}) if saved_records is Dictionary else {}
	_check("normal Save serializes only the practice best-clear summary",
		save_result == OK and saved_node_data is Dictionary
		and int(saved_node_data.get("schema_version", -1)) == 1
		and saved_record is Dictionary
		and is_equal_approx(float(saved_record.get("best_clear_elapsed_seconds", -1.0)), 42.5)
		and int(saved_record.get("best_clear_damage_taken", -1)) == 2
		and is_equal_approx(float(saved_record.get("best_flawless_clear_elapsed_seconds", -1.0)), 38.25))

	encounter.queue_free()
	await get_tree().process_frame
	DataManager.load_file_data()
	var continued_encounter := ENCOUNTER_SCENE.instantiate() as G08PracticeEncounter
	continued_encounter.name = "G08OptionalPracticeEncounter"
	add_child(continued_encounter)
	await get_tree().process_frame
	_check("Continue restores the best clear and flawless practice records",
		is_equal_approx(continued_encounter._best_clear_elapsed_seconds, 42.5)
		and continued_encounter._best_clear_damage_taken == 2
		and is_equal_approx(continued_encounter._best_flawless_clear_elapsed_seconds, 38.25))
	var replay_begin := continued_encounter.begin(_player)
	continued_encounter._round_elapsed_seconds = 35.0
	continued_encounter._round_damage_taken = 1
	continued_encounter._priority_target_completed = true
	continued_encounter._counter_goal_met = true
	continued_encounter._follow_up_target_completed = true
	continued_encounter._follow_up_counter_goal_met = true
	for opponent in continued_encounter.enemies:
		opponent.defeated = true
	continued_encounter._resolve_round_if_all_opponents_defeated()
	_check("the next completed spar visibly compares its result against the continued record",
		replay_begin.ok and continued_encounter._round_clear_record_comparison_available
		and continued_encounter._objective_label.text.contains("35.0秒")
		and continued_encounter._objective_label.text.contains("较旧纪录快 7.5秒"))

	continued_encounter.queue_free()
	var revisited_encounter := ENCOUNTER_SCENE.instantiate() as G08PracticeEncounter
	revisited_encounter.name = "G08OptionalPracticeEncounter"
	add_child(revisited_encounter)
	await get_tree().process_frame
	_check("leaving and immediately revisiting preserves a newly set practice record",
		is_equal_approx(revisited_encounter._best_clear_elapsed_seconds, 35.0)
		and revisited_encounter._best_clear_damage_taken == 1
		and is_equal_approx(revisited_encounter._best_flawless_clear_elapsed_seconds, 38.25))
	var reentry_begin: Dictionary = revisited_encounter.begin(_player)
	_check("the next round opens its compact stage card and retains the saved best time",
		reentry_begin.get("ok", false) and revisited_encounter.active
		and revisited_encounter._objective_label.visible
		and revisited_encounter._objective_label.text.contains("阶段1 · 先击近战冲阵者")
		and is_equal_approx(revisited_encounter._best_clear_elapsed_seconds, 35.0))

	revisited_encounter.queue_free()
	var starter_encounter := STARTER_ENCOUNTER_SCENE.instantiate() as G08PracticeEncounter
	starter_encounter.name = "G08OptionalPracticeEncounter"
	add_child(starter_encounter)
	await get_tree().process_frame
	_check("starter and advanced sparring do not share best-clear records",
		starter_encounter.starter_accessibility_mode
		and starter_encounter._best_clear_elapsed_seconds < 0.0
		and starter_encounter._best_clear_records.has("g08_optional_practice:advanced"))
	starter_encounter._best_clear_elapsed_seconds = 50.0
	starter_encounter._best_clear_damage_taken = 0
	starter_encounter._cache_best_records_for_revisit()
	var variant_data: Variant = DataManager.get_node_data(starter_encounter._best_record_data_path())
	var variant_records: Variant = variant_data.get("records", {}) if variant_data is Dictionary else {}
	var advanced_record: Variant = variant_records.get("g08_optional_practice:advanced", {}) if variant_records is Dictionary else {}
	var starter_record: Variant = variant_records.get("g08_optional_practice:starter", {}) if variant_records is Dictionary else {}
	_check("saving a starter result preserves the separate advanced comparison",
		advanced_record is Dictionary
		and is_equal_approx(float(advanced_record.get("best_clear_elapsed_seconds", -1.0)), 35.0)
		and starter_record is Dictionary
		and is_equal_approx(float(starter_record.get("best_clear_elapsed_seconds", -1.0)), 50.0))
	var starter_begin: Dictionary = starter_encounter.begin(_player)
	_check("starter sparring shows its own saved best without losing attack guidance",
		starter_begin.get("ok", false) and starter_encounter._objective_label.visible
		and starter_encounter._objective_label.text.contains("最快 50.0秒")
		and starter_encounter._objective_label.text.contains("横扫")
		and starter_encounter._objective_label.text.contains("扇形"))
	starter_encounter.queue_free()
	await get_tree().process_frame
	DataManager.reset_file_data()
	SaveFileManager.test_save_file_path = ""
	_remove_test_save(TEST_SAVE_PATH)

func _remove_test_save(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _damage_number_labels(enemy_node: G08PracticeEnemy) -> Array[Label]:
	var result: Array[Label] = []
	for child in enemy_node.get_children():
		if child is Label and child.name.begins_with("G08DamageNumber_"):
			result.append(child as Label)
	return result

func _incoming_damage_number_labels(player_node: PlayerEntity) -> Array[Label]:
	var result: Array[Label] = []
	for child in player_node.get_children():
		if child is Label and child.name.begins_with("G08IncomingDamage_"):
			result.append(child)
	return result

func _latest_damage_number(enemy_node: G08PracticeEnemy) -> Label:
	var labels := _damage_number_labels(enemy_node)
	return labels.back() if not labels.is_empty() else null

func _wait_frames(count: int) -> void:
	for _i in range(count):
		await get_tree().physics_frame
		await get_tree().process_frame

func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("PASS: " + label)
	else:
		_failed += 1
		push_error("FAIL: " + label)
