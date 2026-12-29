class_name G08PracticeEncounter
extends Node2D
## Optional practice controller. It emits requests only; Host owns retry HP,
## progression, rewards, saves, and all Canon effects.

signal practice_started(encounter_id: StringName)
signal practice_retry_requested(request: Dictionary)
signal practice_retry_completed(retry_id: int)
signal practice_resolution_requested(request: Dictionary)
signal practice_ended(encounter_id: StringName, reason: StringName)

const PLAYER_DAMAGE_NUMBER_DURATION := 0.55
const PLAYER_DAMAGE_NUMBER_PREFIX := "G08IncomingDamage_"
const BEST_RECORD_SCHEMA_VERSION := 1
const BEST_RECORD_NODE_NAME := "G08OptionalPracticeEncounter"
const MAX_SAVED_BEST_CLEAR_SECONDS := 86400.0
const MAX_SAVED_BEST_CLEAR_DAMAGE := 1000000

@export var encounter_id: StringName = &"g08_optional_practice"
@export var player_spawn: Marker2D
@export var enemies: Array[G08PracticeEnemy] = []
@export var priority_target_id: StringName = &""
@export var priority_target_name := ""
@export var counter_goal_required := false
@export var target_order_required := true
@export var starter_accessibility_mode := false
@export var follow_up_pressure_after_priority_counter := false
@export var follow_up_target_id: StringName = &""
@export var follow_up_target_name := ""
@export var player_attack_range_hint := 50.0

const OBJECTIVE_HUD_LAYER := 19
const OBJECTIVE_PANEL_SIZE := Vector2(252.0, 144.0)
const SEQUENCED_OBJECTIVE_PANEL_SIZE := Vector2(216.0, 108.0)
const SEQUENCED_ACTIVE_OBJECTIVE_PANEL_SIZE := Vector2(192.0, 96.0)
const OBJECTIVE_PANEL_TOP := 118.0
const OBJECTIVE_PANEL_RIGHT_MARGIN := 8.0
const STARTER_OBJECTIVE_PANEL_SIZE := Vector2(168.0, 92.0)
const STARTER_OBJECTIVE_PANEL_POSITION := Vector2(8.0, 140.0)
const NAVIGATION_OVERLAY_GROUP := &"frm_navigation_overlay_obstacle"
const OBJECTIVE_REFRESH_SECONDS := 0.12
const STARTER_PLAYER_HURT_IMPULSE := -40.0
const STARTER_OPPONENT_HP := 8
const STARTER_OPPONENT_DAMAGE := 1
const STARTER_OPPONENT_ATTACK_COOLDOWN := 2.5
const STARTER_OPPONENT_WINDUP := 2.0
const STARTER_OPPONENT_RECOVERY := 2.0
const PLAYER_DANGER_HEALTH_RATIO := 0.25
const OBJECTIVE_BORDER_COLOR := Color("d6a54f")
const OBJECTIVE_DANGER_BORDER_COLOR := Color("e87866")

var player: PlayerEntity
var _combat_adapter: G08CultivationCombatAdapter
var active := false
var _resolution_sent := false
var _retry_sent := false
var _retry_pending := false
var _retry_serial := 0
var _pending_retry_id := 0
var _acknowledged_retry_id := 0
var _session_open := false
var _spawn_positions_captured := false
var _last_player_hp := 0
var _player_damage_number_serial := 0
var _priority_target_completed := false
var _priority_order_failed := false
var _counter_goal_met := false
var _counter_goal_failed := false
var _follow_up_target_completed := false
var _follow_up_counter_goal_met := false
var _follow_up_counter_goal_failed := false
var _follow_up_fireball_counter_goal_met := false
var _pending_down_target_id: StringName = &""
var _counter_feedback_text := ""
var _counter_feedback_time := 0.0
var _objective_panel: PanelContainer
var _objective_label: Label
var _objective_refresh_remaining := 0.0
var _debrief_suspended_for_dialogue := false
var _starter_hurt_impulse_state: StateImpulse
var _starter_hurt_impulse_force_before := 0.0
var _objective_is_danger := false
var _objective_panel_is_compact := false
var _objective_panel_in_status_slot := false
var _objective_status_slot_position := Vector2(8.0, 8.0)
var _round_elapsed_seconds := 0.0
var _round_damage_taken := 0
var _round_player_hits_landed := 0
var _best_clear_elapsed_seconds := -1.0
var _best_clear_damage_taken := 0
var _new_clear_record := false
var _round_clear_record_comparison_available := false
var _round_clear_record_delta_seconds := 0.0
var _round_clear_record_previous_damage_taken := 0
var _best_flawless_clear_elapsed_seconds := -1.0
var _round_flawless_clear := false
var _new_flawless_clear_record := false
var _best_clear_records: Dictionary = {}

func _ready() -> void:
	add_to_group(Const.GROUP.SAVE)
	if DataManager != null:
		var saved_data: Variant = DataManager.get_node_data(_best_record_data_path())
		if saved_data == null and _best_record_data_path() != String(get_path()):
			saved_data = DataManager.get_node_data(String(get_path()))
		receive_data(saved_data)
	_create_priority_objective_hud()

func get_data() -> Dictionary:
	var records := _best_clear_records.duplicate(true)
	var current_record: Dictionary = {}
	if _best_clear_elapsed_seconds >= 0.0:
		current_record["best_clear_elapsed_seconds"] = _best_clear_elapsed_seconds
		current_record["best_clear_damage_taken"] = _best_clear_damage_taken
	if _best_flawless_clear_elapsed_seconds >= 0.0:
		current_record["best_flawless_clear_elapsed_seconds"] = _best_flawless_clear_elapsed_seconds
	if not current_record.is_empty():
		records[_best_record_key()] = current_record
	return {"schema_version": BEST_RECORD_SCHEMA_VERSION, "records": records}

func receive_data(data: Variant) -> void:
	if not data is Dictionary or int(data.get("schema_version", -1)) != BEST_RECORD_SCHEMA_VERSION:
		return
	var incoming_records: Variant = data.get("records", {})
	if not incoming_records is Dictionary:
		return
	var restored_records: Dictionary = {}
	for raw_id in incoming_records:
		var record_id := String(raw_id)
		if record_id.is_empty() or record_id.length() > 64:
			continue
		var record := _validated_best_record(incoming_records[raw_id])
		if not record.is_empty():
			restored_records[record_id] = record
	_best_clear_records = restored_records
	_apply_best_record_for_current_encounter()

func _validated_best_record(raw_record: Variant) -> Dictionary:
	if not raw_record is Dictionary:
		return {}
	var record: Dictionary = {}
	var raw_elapsed: Variant = raw_record.get("best_clear_elapsed_seconds", null)
	var raw_damage: Variant = raw_record.get("best_clear_damage_taken", null)
	if typeof(raw_elapsed) in [TYPE_INT, TYPE_FLOAT] and typeof(raw_damage) == TYPE_INT:
		var elapsed := float(raw_elapsed)
		var damage := int(raw_damage)
		if is_finite(elapsed) and elapsed >= 0.0 and elapsed <= MAX_SAVED_BEST_CLEAR_SECONDS \
			and damage >= 0 and damage <= MAX_SAVED_BEST_CLEAR_DAMAGE:
			record["best_clear_elapsed_seconds"] = elapsed
			record["best_clear_damage_taken"] = damage
	var raw_flawless_elapsed: Variant = raw_record.get("best_flawless_clear_elapsed_seconds", null)
	if typeof(raw_flawless_elapsed) in [TYPE_INT, TYPE_FLOAT]:
		var flawless_elapsed := float(raw_flawless_elapsed)
		if is_finite(flawless_elapsed) and flawless_elapsed >= 0.0 \
			and flawless_elapsed <= MAX_SAVED_BEST_CLEAR_SECONDS:
			record["best_flawless_clear_elapsed_seconds"] = flawless_elapsed
	return record

func _apply_best_record_for_current_encounter() -> void:
	var record: Variant = _best_clear_records.get(_best_record_key(), {})
	if not record is Dictionary:
		return
	if record.has("best_clear_elapsed_seconds"):
		_best_clear_elapsed_seconds = float(record["best_clear_elapsed_seconds"])
		_best_clear_damage_taken = int(record["best_clear_damage_taken"])
	if record.has("best_flawless_clear_elapsed_seconds"):
		_best_flawless_clear_elapsed_seconds = float(record["best_flawless_clear_elapsed_seconds"])

func _best_record_key() -> String:
	var mode := "starter" if starter_accessibility_mode else "advanced"
	return "%s:%s" % [String(encounter_id), mode]

func _process(delta: float) -> void:
	_update_debrief_dialogue_visibility()
	if not active:
		return
	_round_elapsed_seconds += delta
	if _counter_feedback_time > 0.0:
		_counter_feedback_time = maxf(0.0, _counter_feedback_time - delta)
		if _counter_feedback_time <= 0.0:
			_counter_feedback_text = ""
	_objective_refresh_remaining -= delta
	if _objective_refresh_remaining <= 0.0:
		_objective_refresh_remaining = OBJECTIVE_REFRESH_SECONDS
		_refresh_priority_objective()

func begin(player_entity: PlayerEntity) -> Dictionary:
	if active or _session_open:
		return {"ok": false, "code": "already_active"}
	if player_entity == null or not is_instance_valid(player_entity) \
		or player_entity.health_controller == null or player_entity.health_controller.hp <= 0:
		return {"ok": false, "code": "invalid_player"}
	if enemies.is_empty():
		return {"ok": false, "code": "no_practice_opponents"}
	if not priority_target_id.is_empty() and not _has_priority_target():
		return {"ok": false, "code": "missing_priority_target"}
	if not follow_up_target_id.is_empty():
		if priority_target_id.is_empty() or follow_up_target_id == priority_target_id:
			return {"ok": false, "code": "invalid_follow_up_target"}
		if not _has_target(follow_up_target_id):
			return {"ok": false, "code": "missing_follow_up_target"}
	player = player_entity
	if not player.health_controller.hp_changed.is_connected(_on_player_hp_changed):
		player.health_controller.hp_changed.connect(_on_player_hp_changed)
	_last_player_hp = player.health_controller.hp
	_clear_player_damage_numbers()
	for enemy in enemies:
		if enemy == null or not is_instance_valid(enemy):
			return {"ok": false, "code": "invalid_practice_opponent"}
		enemy.encounter_id = encounter_id
		if not enemy.practice_opponent_down.is_connected(_on_opponent_down):
			enemy.practice_opponent_down.connect(_on_opponent_down)
		var hit_callback := _on_opponent_hit_received.bind(enemy)
		if not enemy.hit_received.is_connected(hit_callback):
			enemy.hit_received.connect(hit_callback)
		var hit_action_callback := _on_opponent_hit_action_received.bind(enemy)
		if not enemy.hit_action_received.is_connected(hit_action_callback):
			enemy.hit_action_received.connect(hit_action_callback)
	if starter_accessibility_mode:
		_apply_starter_accessibility(player)
	if not _spawn_positions_captured:
		for enemy in enemies:
			enemy.reset_spawn_position(enemy.global_position)
		_spawn_positions_captured = true
	_bind_combat_adapter()
	for enemy in enemies:
		enemy.set_practice_stage_locked(false)
		if enemy.defeated:
			enemy.reset_for_retry()
	if player_spawn != null:
		player.global_position = player_spawn.global_position
		player.velocity = Vector2.ZERO
	_face_player_toward_target()
	active = true
	_session_open = true
	_resolution_sent = false
	_debrief_suspended_for_dialogue = false
	_retry_sent = false
	_retry_pending = false
	_pending_retry_id = 0
	_acknowledged_retry_id = 0
	_priority_target_completed = false
	_priority_order_failed = false
	_counter_goal_met = false
	_counter_goal_failed = false
	_follow_up_target_completed = false
	_follow_up_counter_goal_met = false
	_follow_up_counter_goal_failed = false
	_follow_up_fireball_counter_goal_met = false
	_pending_down_target_id = &""
	_counter_feedback_text = ""
	_counter_feedback_time = 0.0
	_round_elapsed_seconds = 0.0
	_round_damage_taken = 0
	_round_player_hits_landed = 0
	_new_clear_record = false
	_round_clear_record_comparison_available = false
	_round_clear_record_delta_seconds = 0.0
	_round_clear_record_previous_damage_taken = 0
	_round_flawless_clear = false
	_new_flawless_clear_record = false
	_sync_sequential_target_pressure()
	_refresh_priority_objective()
	practice_started.emit(encounter_id)
	return {"ok": true, "code": "practice_started", "opponent_count": enemies.size()}

func is_host_recovery_pending() -> bool:
	return _session_open and _retry_pending

func abort_host_recovery(retry_id: int) -> Dictionary:
	if not is_host_recovery_pending():
		return {"ok": false, "code": "no_retry_pending"}
	if retry_id != _pending_retry_id:
		return {"ok": false, "code": "stale_retry_id"}
	active = false
	_retry_pending = false
	_retry_sent = false
	_pending_retry_id = 0
	_acknowledged_retry_id = 0
	_refresh_priority_objective()
	_end_session(&"recovery_failed")
	return {"ok": true, "code": "recovery_aborted", "retry_id": retry_id}

func acknowledge_host_recovery(retry_id: int) -> Dictionary:
	if not _retry_pending:
		return {"ok": false, "code": "no_retry_pending"}
	if retry_id != _pending_retry_id:
		return {"ok": false, "code": "stale_retry_id"}
	var readiness := _host_player_readiness()
	if not bool(readiness.get("ok", false)):
		return readiness
	_acknowledged_retry_id = retry_id
	return {"ok": true, "code": "host_recovery_acknowledged", "retry_id": retry_id}

func retry_after_host_respawn(retry_id: int, resume_round: bool = true) -> Dictionary:
	if not _retry_pending:
		return {"ok": false, "code": "no_retry_pending"}
	if retry_id != _pending_retry_id:
		return {"ok": false, "code": "stale_retry_id"}
	if _acknowledged_retry_id != retry_id:
		return {"ok": false, "code": "host_recovery_not_acknowledged"}
	var readiness := _host_player_readiness()
	if not bool(readiness.get("ok", false)):
		_acknowledged_retry_id = 0
		return readiness
	if player == null or not is_instance_valid(player) or player.health_controller == null:
		return {"ok": false, "code": "missing_player"}
	var completed_retry_id := _pending_retry_id
	_clear_player_damage_numbers()
	if player_spawn != null:
		player.global_position = player_spawn.global_position
	for enemy in enemies:
		if enemy != null and is_instance_valid(enemy):
			enemy.reset_for_retry()
	_face_player_toward_target()
	active = resume_round
	_resolution_sent = false
	_retry_sent = false
	_retry_pending = false
	_pending_retry_id = 0
	_acknowledged_retry_id = 0
	_last_player_hp = player.health_controller.hp
	_priority_target_completed = false
	_priority_order_failed = false
	_counter_goal_met = false
	_counter_goal_failed = false
	_follow_up_target_completed = false
	_follow_up_counter_goal_met = false
	_follow_up_counter_goal_failed = false
	_follow_up_fireball_counter_goal_met = false
	_pending_down_target_id = &""
	_counter_feedback_text = ""
	_counter_feedback_time = 0.0
	_round_elapsed_seconds = 0.0
	_round_damage_taken = 0
	_round_player_hits_landed = 0
	_new_clear_record = false
	_round_clear_record_comparison_available = false
	_round_clear_record_delta_seconds = 0.0
	_round_clear_record_previous_damage_taken = 0
	_round_flawless_clear = false
	_new_flawless_clear_record = false
	_sync_sequential_target_pressure()
	_refresh_priority_objective()
	if resume_round:
		practice_started.emit(encounter_id)
	else:
		# A normal-map defeat returns control to the player; do not start an
		# unattended damage/recovery loop. Reuse the existing READY entry.
		for enemy in enemies:
			if enemy != null and is_instance_valid(enemy):
				enemy.set_practice_stage_locked(true)
		_end_session(&"defeated")
	practice_retry_completed.emit(completed_retry_id)
	return {"ok": true, "code": "practice_retried", "retry_id": completed_retry_id}

func _host_player_readiness() -> Dictionary:
	if player == null or not is_instance_valid(player) or player.health_controller == null:
		return {"ok": false, "code": "missing_player"}
	if player.health_controller.hp <= 0:
		return {"ok": false, "code": "player_not_restored"}
	var player_state_machine := player.get_node_or_null("StateMachine") as StateMachine
	if player_state_machine == null or not player_state_machine.initialized \
		or player_state_machine.current_state_name != &"move":
		return {"ok": false, "code": "player_state_not_restored"}
	if not player.input_enabled or player.is_hurting:
		return {"ok": false, "code": "player_control_not_restored"}
	return {"ok": true, "code": "player_ready_for_retry"}

func _on_player_hp_changed(value: int) -> void:
	var previous_hp := _last_player_hp
	_last_player_hp = value
	if active and value < previous_hp:
		var damage_taken := previous_hp - value
		_round_damage_taken += damage_taken
		_spawn_player_damage_number(damage_taken)
	if _session_open:
		_refresh_priority_objective()
	if not active or value > 0 or _retry_sent:
		return
	active = false
	_retry_sent = true
	_retry_pending = true
	_retry_serial += 1
	_pending_retry_id = _retry_serial
	_acknowledged_retry_id = 0
	_refresh_priority_objective()
	practice_retry_requested.emit({
		"encounter_id": encounter_id,
		"retry_id": _pending_retry_id,
		"player_respawn_requested": true,
		"respawn_position": player_spawn.global_position if player_spawn else Vector2.ZERO,
		"host_must_restore_player": true,
		"canonical_effect": false,
	})

func _on_opponent_down(request: Dictionary) -> void:
	if not active or _resolution_sent:
		return
	_pending_down_target_id = StringName(request.get("enemy_id", &""))
	if not _pending_down_target_id.is_empty():
		call_deferred("_clear_pending_down_target", _pending_down_target_id)
	_record_priority_target_down(_pending_down_target_id)
	_sync_sequential_target_pressure()
	_refresh_priority_objective()
	for enemy in enemies:
		if enemy == null or not is_instance_valid(enemy) or not enemy.defeated:
			return
	call_deferred("_resolve_round_if_all_opponents_defeated")

func _on_combat_step_resolved(request: Dictionary) -> void:
	if not active or request.get("stage") != &"resolved":
		return
	if bool(request.get("counter_opened", false)):
		_counter_feedback_text = ""
		_counter_feedback_time = 0.0
	else:
		_counter_feedback_text = _counter_dodge_feedback_copy(
			StringName(request.get("counter_feedback", &"")))
		_counter_feedback_time = 1.6 if not _counter_feedback_text.is_empty() else 0.0
	_refresh_priority_objective()

func _on_opponent_hit_received(
		source: Node2D,
		amount: int,
		technique_id: StringName,
		enemy: G08PracticeEnemy
	) -> void:
	if enemy == null or not is_instance_valid(enemy) or enemy.tuning == null:
		return
	var target_id := enemy.tuning.archetype_id
	var same_hit_defeated_target := _pending_down_target_id == target_id and enemy.defeated
	if not active or _resolution_sent or priority_target_id.is_empty() \
		or source != player or amount <= 0:
		return
	_round_player_hits_landed += 1
	var is_counter := technique_id == G08CultivationCombatAdapter.COUNTER_STRIKE
	if technique_id == &"weapon":
		var adapter := _combat_adapter_for_player()
		is_counter = adapter != null and adapter.consume_counter_window_for(enemy)
	if not is_counter:
		return
	if target_id == priority_target_id and not _priority_order_failed \
		and (not _priority_target_completed or same_hit_defeated_target):
		_counter_goal_met = true
		_counter_goal_failed = false
		_sync_sequential_target_pressure()
	elif not follow_up_target_id.is_empty() and _priority_target_completed \
		and not _priority_order_failed and target_id == follow_up_target_id \
		and (not _follow_up_target_completed or same_hit_defeated_target):
		_follow_up_counter_goal_met = true
		_follow_up_counter_goal_failed = false
	else:
		return
	_refresh_priority_objective()

func _on_opponent_hit_action_received(
		source: Node2D,
		amount: int,
		technique_id: StringName,
		action_id: StringName,
		enemy: G08PracticeEnemy
	) -> void:
	if enemy == null or not is_instance_valid(enemy) or enemy.tuning == null:
		return
	var target_id := enemy.tuning.archetype_id
	var same_hit_defeated_target := _pending_down_target_id == target_id and enemy.defeated
	if _pending_down_target_id == target_id:
		_pending_down_target_id = &""
	if not active or _resolution_sent or source != player or amount <= 0 \
		or action_id != G08CultivationCombatAdapter.FIREBALL \
		or technique_id != G08CultivationCombatAdapter.COUNTER_STRIKE:
		return
	if follow_up_target_id.is_empty() or not _priority_target_completed \
		or _priority_order_failed or enemy.tuning.archetype_id != follow_up_target_id \
		or (_follow_up_target_completed and not same_hit_defeated_target):
		return
	_follow_up_fireball_counter_goal_met = true
	_refresh_priority_objective()

func _clear_pending_down_target(target_id: StringName) -> void:
	if _pending_down_target_id == target_id:
		_pending_down_target_id = &""

func _resolve_round_if_all_opponents_defeated() -> void:
	if not active or _resolution_sent:
		return
	for enemy in enemies:
		if enemy == null or not is_instance_valid(enemy) or not enemy.defeated:
			return
	var first_goal_met := _priority_target_completed and not _priority_order_failed \
		and (not counter_goal_required or _counter_goal_met) and not _counter_goal_failed
	var follow_up_goal_met := follow_up_target_id.is_empty() or (
		_follow_up_target_completed and (not counter_goal_required \
		or (_follow_up_counter_goal_met and not _follow_up_counter_goal_failed)))
	var challenge_goal_met := first_goal_met and follow_up_goal_met
	_round_clear_record_comparison_available = challenge_goal_met and _best_clear_elapsed_seconds >= 0.0
	_round_clear_record_previous_damage_taken = _best_clear_damage_taken
	_round_clear_record_delta_seconds = 0.0
	if _round_clear_record_comparison_available:
		_round_clear_record_delta_seconds = _best_clear_elapsed_seconds - _round_elapsed_seconds
	_new_clear_record = false
	_round_flawless_clear = _round_damage_taken == 0
	_new_flawless_clear_record = false
	if _round_flawless_clear and (_best_flawless_clear_elapsed_seconds < 0.0 \
		or _round_elapsed_seconds < _best_flawless_clear_elapsed_seconds):
		_best_flawless_clear_elapsed_seconds = _round_elapsed_seconds
		_new_flawless_clear_record = true
	if challenge_goal_met:
		var faster_clear := _best_clear_elapsed_seconds < 0.0 \
			or _round_elapsed_seconds < _best_clear_elapsed_seconds
		var tied_faster_damage := is_equal_approx(_round_elapsed_seconds, _best_clear_elapsed_seconds) \
			and _round_damage_taken < _best_clear_damage_taken
		if faster_clear or tied_faster_damage:
			_best_clear_elapsed_seconds = _round_elapsed_seconds
			_best_clear_damage_taken = _round_damage_taken
			_new_clear_record = true
	_cache_best_records_for_revisit()
	_resolution_sent = true
	active = false
	_refresh_priority_objective()
	practice_resolution_requested.emit({
		"encounter_id": encounter_id,
		"outcome": &"practice_round_complete",
		"priority_target_id": priority_target_id,
		"priority_goal_met": first_goal_met,
		"priority_goal_failed": _priority_order_failed or _counter_goal_failed,
		"challenge_goal_met": challenge_goal_met,
		"challenge_goal_failed": not challenge_goal_met,
		"counter_goal_met": _counter_goal_met and not _counter_goal_failed,
		"counter_goal_failed": _counter_goal_failed,
		"follow_up_target_id": follow_up_target_id,
		"follow_up_target_completed": _follow_up_target_completed,
		"follow_up_counter_goal_met": _follow_up_counter_goal_met and not _follow_up_counter_goal_failed,
		"follow_up_counter_goal_failed": _follow_up_counter_goal_failed,
		"follow_up_goal_met": follow_up_goal_met,
		"follow_up_goal_failed": not follow_up_target_id.is_empty() and not follow_up_goal_met,
		"canonical_effect": false,
		"progression_request": false,
		"reward_request": false,
	})
	_end_session(&"resolved")

func _exit_tree() -> void:
	_cache_best_records_for_revisit()
	if _combat_adapter != null and is_instance_valid(_combat_adapter) \
		and _combat_adapter.step_resolved.is_connected(_on_combat_step_resolved):
		_combat_adapter.step_resolved.disconnect(_on_combat_step_resolved)
	_end_session(&"scene_exit")

func _cache_best_records_for_revisit() -> void:
	if DataManager == null:
		return
	var save_file := DataManager.get_file_data() as SaveFileManager
	if save_file == null:
		return
	# The encounter is dynamic and may be freed before the next Save traversal.
	# Keep its summary in the Host's in-memory save resource for a later revisit.
	var data := get_data()
	var records: Variant = data.get("records", {})
	if records is Dictionary and not records.is_empty():
		save_file.nodes_data[_best_record_data_path()] = data

func _best_record_data_path() -> String:
	var parent := get_parent()
	if parent == null:
		return String(get_path())
	return String(parent.get_path()) + "/" + BEST_RECORD_NODE_NAME

func _end_session(reason: StringName) -> void:
	if not _session_open:
		return
	_session_open = false
	_restore_starter_hurt_impulse()
	_clear_player_damage_numbers()
	if reason == &"scene_exit":
		_best_clear_elapsed_seconds = -1.0
		_best_clear_damage_taken = 0
		_new_clear_record = false
		_round_clear_record_comparison_available = false
		_round_clear_record_delta_seconds = 0.0
		_round_clear_record_previous_damage_taken = 0
		_best_flawless_clear_elapsed_seconds = -1.0
		_round_flawless_clear = false
		_new_flawless_clear_record = false
	if reason in [&"scene_exit", &"defeated"]:
		if is_instance_valid(_objective_label):
			_objective_label.hide()
		if is_instance_valid(_objective_panel):
			_objective_panel.hide()
	practice_ended.emit(encounter_id, reason)

func _apply_starter_accessibility(player_entity: PlayerEntity) -> void:
	var hurt_state := player_entity.get_node_or_null("StateMachine/hurt") as StateImpulse
	if hurt_state != null:
		if _starter_hurt_impulse_state == null or not is_instance_valid(_starter_hurt_impulse_state):
			_starter_hurt_impulse_state = hurt_state
			_starter_hurt_impulse_force_before = hurt_state.impulse_force
		hurt_state.impulse_force = STARTER_PLAYER_HURT_IMPULSE
	for enemy in enemies:
		if enemy == null or not is_instance_valid(enemy):
			continue
		if enemy.health_controller != null:
			var starter_max_hp := mini(enemy.health_controller.max_hp, STARTER_OPPONENT_HP)
			var starter_current_hp := mini(enemy.health_controller.hp, starter_max_hp)
			enemy.health_controller.max_hp = starter_max_hp
			# Avoid treating the initial cap as a damage event or hit reaction.
			enemy._last_hp = starter_current_hp
			enemy.health_controller.hp = starter_current_hp
			if enemy.health_meter != null and is_instance_valid(enemy.health_meter):
				enemy.health_meter.refresh_from_controller()
		if enemy.tuning != null:
			enemy.tuning = enemy.tuning.duplicate(true) as G08EnemyTuning
			enemy.tuning.combo_followup_enabled = false
			enemy.tuning.windup_seconds = maxf(enemy.tuning.windup_seconds, STARTER_OPPONENT_WINDUP)
			enemy.tuning.recovery_seconds = maxf(enemy.tuning.recovery_seconds, STARTER_OPPONENT_RECOVERY)
			enemy.max_speed = enemy.tuning.movement_speed
		if enemy.weapon != null:
			enemy.weapon = enemy.weapon.duplicate(true) as DataWeapon
			enemy.weapon.power = STARTER_OPPONENT_DAMAGE
			enemy.weapon.speed = maxf(enemy.weapon.speed, STARTER_OPPONENT_ATTACK_COOLDOWN)
			enemy.attack_cooldown_timer.stop()
			if enemy.hit_box is G08CombatHitBox:
				(enemy.hit_box as G08CombatHitBox).configure(enemy, enemy.weapon.power, &"practice_sweep")

func _restore_starter_hurt_impulse() -> void:
	if _starter_hurt_impulse_state != null and is_instance_valid(_starter_hurt_impulse_state):
		_starter_hurt_impulse_state.impulse_force = _starter_hurt_impulse_force_before
	_starter_hurt_impulse_state = null
	_starter_hurt_impulse_force_before = 0.0

func _has_priority_target() -> bool:
	return _has_target(priority_target_id)

func _has_target(target_id: StringName) -> bool:
	for enemy in enemies:
		if enemy != null and is_instance_valid(enemy) and enemy.tuning != null \
			and enemy.tuning.archetype_id == target_id:
			return true
	return false

func _face_player_toward_target() -> void:
	if player == null or not is_instance_valid(player):
		return
	var target_enemy: G08PracticeEnemy
	var nearest_distance := INF
	for enemy in enemies:
		if enemy == null or not is_instance_valid(enemy) or enemy.defeated:
			continue
		if not priority_target_id.is_empty() and enemy.tuning != null \
			and enemy.tuning.archetype_id == priority_target_id:
			target_enemy = enemy
			break
		var distance := player.global_position.distance_squared_to(enemy.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			target_enemy = enemy
	if target_enemy != null:
		player.face_towards(target_enemy.global_position)

func _is_priority_target_defeated() -> bool:
	for enemy in enemies:
		if enemy != null and is_instance_valid(enemy) and enemy.tuning != null \
			and enemy.tuning.archetype_id == priority_target_id:
			return enemy.defeated
	return false

func _record_priority_target_down(enemy_id: StringName) -> void:
	if priority_target_id.is_empty():
		return
	if enemy_id == priority_target_id \
		or (follow_up_target_id.is_empty() and _is_priority_target_defeated()):
		_priority_target_completed = true
		if counter_goal_required and not _counter_goal_met:
			_counter_goal_failed = true
	elif enemy_id == follow_up_target_id and not follow_up_target_id.is_empty():
		_follow_up_target_completed = true
		if target_order_required and not _priority_target_completed:
			_priority_order_failed = true
		elif counter_goal_required and not _follow_up_counter_goal_met:
			_follow_up_counter_goal_failed = true
	elif not _priority_order_failed:
		_priority_order_failed = true

func _sync_sequential_target_pressure() -> void:
	if not target_order_required or priority_target_id.is_empty() or follow_up_target_id.is_empty():
		return
	var follow_up_released := _follow_up_pressure_is_released()
	for enemy in enemies:
		if enemy == null or not is_instance_valid(enemy) or enemy.tuning == null:
			continue
		if enemy.tuning.archetype_id == follow_up_target_id:
			enemy.set_practice_stage_locked(not follow_up_released)

func _create_priority_objective_hud() -> void:
	if priority_target_id.is_empty():
		return
	var panel_size := OBJECTIVE_PANEL_SIZE
	if starter_accessibility_mode:
		panel_size = STARTER_OBJECTIVE_PANEL_SIZE
	elif not follow_up_target_id.is_empty():
		panel_size = SEQUENCED_OBJECTIVE_PANEL_SIZE
	var canvas_layer := CanvasLayer.new()
	canvas_layer.name = "PracticeObjectiveLayer"
	canvas_layer.layer = OBJECTIVE_HUD_LAYER
	add_child(canvas_layer)
	var screen := Control.new()
	screen.name = "PracticeObjectiveScreen"
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas_layer.add_child(screen)
	_objective_panel = PanelContainer.new()
	_objective_panel.name = "PracticeObjectivePanel"
	_objective_panel.custom_minimum_size = panel_size
	if starter_accessibility_mode:
		_objective_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_objective_panel.offset_left = STARTER_OBJECTIVE_PANEL_POSITION.x
		_objective_panel.offset_top = STARTER_OBJECTIVE_PANEL_POSITION.y
		_objective_panel.offset_right = STARTER_OBJECTIVE_PANEL_POSITION.x + panel_size.x
		_objective_panel.offset_bottom = STARTER_OBJECTIVE_PANEL_POSITION.y + panel_size.y
	else:
		_objective_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		_objective_panel.offset_left = -panel_size.x - OBJECTIVE_PANEL_RIGHT_MARGIN
		_objective_panel.offset_top = OBJECTIVE_PANEL_TOP
		_objective_panel.offset_right = -OBJECTIVE_PANEL_RIGHT_MARGIN
		_objective_panel.offset_bottom = OBJECTIVE_PANEL_TOP + panel_size.y
	_objective_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_objective_panel.add_to_group(NAVIGATION_OVERLAY_GROUP)
	_objective_panel.add_theme_stylebox_override("panel", _priority_objective_style(false))
	screen.add_child(_objective_panel)
	_objective_label = Label.new()
	_objective_label.name = "PracticeObjectiveLabel"
	_objective_label.custom_minimum_size = panel_size - Vector2(20.0, 12.0)
	_objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_objective_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_objective_label.add_theme_font_size_override(
		"font_size", 9 if not follow_up_target_id.is_empty() else 10)
	_objective_label.add_theme_color_override("font_color", Color("f4edda"))
	_objective_label.add_theme_color_override("font_outline_color", Color(0.05, 0.045, 0.035, 0.95))
	_objective_label.add_theme_constant_override("outline_size", 3)
	_objective_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_objective_panel.add_child(_objective_label)
	_objective_label.hide()
	_objective_panel.hide()

func set_advanced_objective_hud_status_slot(use_status_slot: bool, slot_position: Vector2 = Vector2(8.0, 8.0)) -> void:
	if starter_accessibility_mode or follow_up_target_id.is_empty() or not is_instance_valid(_objective_panel):
		return
	if use_status_slot and not active:
		return
	_objective_panel_in_status_slot = use_status_slot
	_objective_status_slot_position = slot_position
	_apply_objective_panel_position()

func _apply_objective_panel_position() -> void:
	if not is_instance_valid(_objective_panel):
		return
	var panel_size := _objective_panel.custom_minimum_size
	if _objective_panel_in_status_slot:
		_objective_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_objective_panel.offset_left = _objective_status_slot_position.x
		_objective_panel.offset_top = _objective_status_slot_position.y
		_objective_panel.offset_right = _objective_status_slot_position.x + panel_size.x
		_objective_panel.offset_bottom = _objective_status_slot_position.y + panel_size.y
	else:
		_objective_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		_objective_panel.offset_left = -panel_size.x - OBJECTIVE_PANEL_RIGHT_MARGIN
		_objective_panel.offset_top = OBJECTIVE_PANEL_TOP
		_objective_panel.offset_right = -OBJECTIVE_PANEL_RIGHT_MARGIN
		_objective_panel.offset_bottom = OBJECTIVE_PANEL_TOP + panel_size.y

func _set_starter_objective_panel_expanded(expanded: bool) -> void:
	if not starter_accessibility_mode or not is_instance_valid(_objective_panel):
		return
	var panel_size := OBJECTIVE_PANEL_SIZE if expanded else STARTER_OBJECTIVE_PANEL_SIZE
	if _objective_panel.custom_minimum_size == panel_size:
		return
	_objective_panel.custom_minimum_size = panel_size
	_objective_panel.offset_right = STARTER_OBJECTIVE_PANEL_POSITION.x + panel_size.x
	_objective_panel.offset_bottom = STARTER_OBJECTIVE_PANEL_POSITION.y + panel_size.y
	_objective_label.custom_minimum_size = panel_size - Vector2(20.0, 12.0)

func _priority_objective_style(danger: bool, compact: bool = false) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.08, 0.07, 0.84 if compact else 0.94)
	style.border_color = OBJECTIVE_DANGER_BORDER_COLOR if danger else OBJECTIVE_BORDER_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(5)
	style.content_margin_left = 10.0
	style.content_margin_top = 6.0
	style.content_margin_right = 10.0
	style.content_margin_bottom = 6.0
	return style

func _set_sequenced_objective_compact(compact: bool) -> void:
	if not is_instance_valid(_objective_panel) or not is_instance_valid(_objective_label):
		return
	var panel_size := SEQUENCED_ACTIVE_OBJECTIVE_PANEL_SIZE if compact else SEQUENCED_OBJECTIVE_PANEL_SIZE
	if _objective_panel.custom_minimum_size == panel_size and _objective_panel_is_compact == compact:
		return
	_objective_panel_is_compact = compact
	_objective_panel.custom_minimum_size = panel_size
	_apply_objective_panel_position()
	_objective_label.custom_minimum_size = panel_size - Vector2(20.0, 12.0)
	_objective_label.add_theme_font_size_override("font_size", 9)
	_objective_panel.add_theme_stylebox_override(
		"panel", _priority_objective_style(_objective_is_danger, compact))

func _refresh_priority_objective() -> void:
	if not is_instance_valid(_objective_label):
		return
	if _resolution_sent and _field_dialogue_is_open():
		_debrief_suspended_for_dialogue = true
		_objective_label.hide()
		_objective_panel.hide()
		return
	if priority_target_id.is_empty():
		_objective_label.hide()
		_objective_panel.hide()
		return
	var defeated_count := 0
	for enemy in enemies:
		if enemy != null and is_instance_valid(enemy) and enemy.defeated:
			defeated_count += 1
	var target_name := priority_target_name if not priority_target_name.is_empty() else String(priority_target_id)
	var health_copy := "生命状态未知"
	var health_is_danger := false
	if player != null and is_instance_valid(player) and player.health_controller != null:
		var maximum_hp := maxi(player.health_controller.max_hp, 1)
		var current_hp := clampi(player.health_controller.hp, 0, maximum_hp)
		health_is_danger = float(current_hp) / float(maximum_hp) <= PLAYER_DANGER_HEALTH_RATIO
		if current_hp <= 0:
			health_copy = "倒地 · 生命 %d/%d" % [current_hp, maximum_hp]
		elif health_is_danger:
			health_copy = "危险 · 生命 %d/%d" % [current_hp, maximum_hp]
		else:
			health_copy = "生命 %d/%d" % [current_hp, maximum_hp]
	if health_is_danger != _objective_is_danger:
		_objective_is_danger = health_is_danger
		_objective_panel.add_theme_stylebox_override(
			"panel", _priority_objective_style(health_is_danger, _objective_panel_is_compact))
	if not follow_up_target_id.is_empty() and not counter_goal_required \
		and not target_order_required:
		_set_starter_objective_panel_expanded(_resolution_sent)
		_refresh_optional_dual_target_objective(defeated_count, health_copy)
		return
	if starter_accessibility_mode:
		if _retry_pending:
			_objective_label.text = "本次倒地 · 对练 %d/%d\nHost 恢复后可重试\n%s" % [
				defeated_count, enemies.size(), health_copy]
		elif _resolution_sent:
			_objective_label.text = "对练完成 · %s\n再次互动可重开\n%s" % [target_name, health_copy]
		elif active:
			_objective_label.text = "%s · %d/%d\n%s\n%s" % [
				target_name, defeated_count, enemies.size(), _starter_attack_guidance(), health_copy]
		else:
			_objective_label.text = "目标 · %s\n靠近并面向后按 A\n%s" % [target_name, health_copy]
		_objective_label.show()
		_objective_panel.show()
		return
	if not counter_goal_required:
		if _retry_pending:
			_objective_label.text = "本次倒地 · 对练进度 %d/%d\n恢复后可重试\n%s" % [defeated_count, enemies.size(), health_copy]
		elif _resolution_sent:
			var debrief_copy := _round_debrief_copy()
			_objective_label.text = "对练完成：已击败%s\n%s\n再次互动可重开" % [target_name, debrief_copy]
		elif active:
			_objective_label.text = "目标：%s · 对练 %d/%d\n靠近、面向后按 A 攻击 · 无伤可选\n%s\n%s" % [
				target_name, defeated_count, enemies.size(), _player_attack_hint(), health_copy]
		else:
			_objective_label.text = "练习：靠近并面向%s，再按 A 攻击\n再次互动开练 · 无伤可选\n%s" % [target_name, health_copy]
		_objective_label.show()
		_objective_panel.show()
		return
	var counter_status := "%s · %s" % ["反击已完成" if _counter_goal_met else "反击未完成", health_copy]
	if not follow_up_target_id.is_empty():
		_refresh_sequenced_priority_objective(defeated_count, health_copy)
		return
	if _retry_pending:
		_objective_label.text = "本次倒地 · 对练进度 %d/%d\n恢复后可重试\n%s" % [defeated_count, enemies.size(), counter_status]
	elif _resolution_sent:
		var debrief_copy := _round_debrief_copy()
		var best_copy := _best_clear_debrief_copy()
		if _priority_target_completed and not _priority_order_failed \
			and _counter_goal_met and not _counter_goal_failed:
			_objective_label.text = "挑战完成：反击并先击败%s\n%s\n%s\n本轮结束 · 再次互动可重开" % [
				target_name, debrief_copy, best_copy]
		else:
			var failure_copy := "挑战未达成：本轮条件未全部完成"
			if _priority_order_failed:
				failure_copy = "挑战未达成：先击败了另一名对手"
			elif _counter_goal_failed:
				failure_copy = "挑战未达成：击败%s前未命中反击" % target_name
			var record_copy := "\n%s" % best_copy if not best_copy.is_empty() else ""
			_objective_label.text = "%s\n%s%s\n本轮结束 · 再次互动可重试" % [
				failure_copy, debrief_copy, record_copy]
	elif _priority_order_failed:
		_objective_label.text = "目标顺序未达成：先击败%s\n%s · 仍可完成本轮" % [target_name, counter_status]
	elif _priority_target_completed:
		_objective_label.text = "已先击败%s\n%s · 对练进度 %d/%d" % [target_name, counter_status, defeated_count, enemies.size()]
	elif active:
		_objective_label.text = "目标：%s · 对练 %d/%d\n红色横扫：移出标记区 · 无伤可选\n%s\n%s" % [
			target_name, defeated_count, enemies.size(), _counter_action_hint(), counter_status]
	else:
		_objective_label.text = "挑战：闪避后按 A 反击%s，再先击败它\n再次互动开练 · 无伤可选\n%s" % [target_name, counter_status]
	_objective_label.show()
	_objective_panel.show()

func _update_debrief_dialogue_visibility() -> void:
	if not _resolution_sent or not is_instance_valid(_objective_panel):
		return
	if _field_dialogue_is_open():
		_debrief_suspended_for_dialogue = true
		_objective_label.hide()
		_objective_panel.hide()
	elif _debrief_suspended_for_dialogue:
		_debrief_suspended_for_dialogue = false
		_refresh_priority_objective()

func _field_dialogue_is_open() -> bool:
	for level: Node in get_tree().get_nodes_in_group("level"):
		if level.has_method("is_dialogue_open") and bool(level.call("is_dialogue_open")):
			return true
	return false


func _starter_attack_guidance() -> String:
	var distance_copy := "距目标 --/%d px" % roundi(player_attack_range_hint)
	var facing_copy := "面向目标"
	var target_enemy := _practice_hint_target()
	if target_enemy != null and player != null and is_instance_valid(player):
		var to_target := player.global_position.direction_to(target_enemy.global_position)
		var distance := roundi(player.global_position.distance_to(target_enemy.global_position))
		distance_copy = "距目标 %d/%d px" % [distance, roundi(player_attack_range_hint)]
		if distance > player_attack_range_hint:
			facing_copy = "靠近并面向"
		elif player.facing.normalized().dot(to_target) < 0.55:
			facing_copy = "转向目标"
		else:
			facing_copy = "方向合适"
	return "%s\n%s · 按 A" % [distance_copy, facing_copy]

func _counter_dodge_feedback_copy(feedback: StringName) -> String:
	match feedback:
		&"no_telegraph":
			return "反击未开启：等目标标记出招后再按 R 闪避"
		&"took_damage":
			return "反击未开启：闪避时仍受到了攻击"
		&"unavailable":
			return "反击未开启：当前状态无法触发反击"
		&"distance":
			return "反击未开启：再拉开一点距离"
		&"wait_for_attack":
			return "反击未开启：等目标开始下一次攻击再闪避"
		&"attack_ended":
			return "反击未开启：攻击已结束，等下一次标记"
		&"inside_attack_area":
			return "反击未开启：按 R 闪出攻击预警区域"
		&"no_counter":
			return "反击未开启：用 R 闪开目标攻击"
	return ""

func _counter_action_hint() -> String:
	return _counter_feedback_text if _counter_feedback_time > 0.0 else _player_attack_hint()

func _sequenced_counter_action_hint() -> String:
	if _counter_feedback_time > 0.0:
		match _counter_feedback_text:
			"反击未开启：等目标标记出招后再按 R 闪避":
				return "等标记出招再按R"
			"反击未开启：闪避时仍受到了攻击":
				return "闪避受击·反击未开"
			"反击未开启：当前状态无法触发反击":
				return "状态不可闪避"
			"反击未开启：再拉开一点距离":
				return "再拉开后闪避"
			"反击未开启：等目标开始下一次攻击再闪避":
				return "等下次攻击标记"
			"反击未开启：攻击已结束，等下一次标记":
				return "攻击结束·等下次标记"
			"反击未开启：按 R 闪出攻击预警区域":
				return "按R闪出预警区"
			"反击未开启：用 R 闪开目标攻击":
				return "用R闪开目标攻击"
		return _counter_feedback_text
	var target_enemy := _practice_hint_target()
	if target_enemy == null or player == null or not is_instance_valid(player):
		return "面向目标后按A"
	var distance := roundi(player.global_position.distance_to(target_enemy.global_position))
	var range_limit := roundi(player_attack_range_hint)
	var distance_copy := "距%d/%dpx" % [distance, range_limit]
	if distance > player_attack_range_hint:
		return "%s·靠近面向" % distance_copy
	var to_target := player.global_position.direction_to(target_enemy.global_position)
	if player.facing.normalized().dot(to_target) < 0.55:
		return "%s·转向后A" % distance_copy
	return "%s·面向按A" % distance_copy

func _sequenced_ranged_pressure_hint() -> String:
	for enemy in enemies:
		if enemy == null or not is_instance_valid(enemy) or enemy.defeated or enemy.tuning == null \
			or StringName(enemy.tuning.attack_style) != G08EnemyTuning.STYLE_RANGED:
			continue
		if enemy.attack_indicator != null and enemy.attack_indicator.visible:
			match enemy.current_attack_pattern:
				G08PracticeEnemy.SINGLE_BOLT_PATTERN:
					return "狭线预警 R横闪开窗"
				G08PracticeEnemy.LEADING_BOLT_PATTERN:
					return "预判线 R变向开窗"
				G08EnemyTuning.PATTERN_FAN_VOLLEY:
					return "扇面预警 R侧闪开窗"
			return "远程预警 R闪开窗"
		return "远程预警后R闪开窗"
	return "远程预警 R闪开窗"

func _refresh_sequenced_priority_objective(
		defeated_count: int,
		health_copy: String
	) -> void:
	var compact_active := active and not _retry_pending and not _resolution_sent and not _priority_order_failed
	_set_sequenced_objective_compact(compact_active)
	var first_name := priority_target_name if not priority_target_name.is_empty() else String(priority_target_id)
	var follow_name := follow_up_target_name if not follow_up_target_name.is_empty() else String(follow_up_target_id)
	var first_counter := "近战反击已完成" if _counter_goal_met and not _counter_goal_failed else "近战反击未完成"
	var follow_counter := "远程反击待开启"
	if _priority_target_completed:
		follow_counter = "远程反击已完成" if _follow_up_counter_goal_met and not _follow_up_counter_goal_failed else "远程反击未完成"
	elif _follow_up_pressure_is_released():
		follow_counter = "远程支援已加入"
	var stage_status := "%s · %s · %s" % [first_counter, follow_counter, health_copy]
	if _retry_pending:
		_objective_label.text = "本次倒地 · 对练进度 %d/%d\n恢复后可重试\n%s" % [
			defeated_count, enemies.size(), stage_status]
	elif _resolution_sent:
		var fireball_copy := ""
		if _fireball_counter_goal_available():
			fireball_copy = "F反击完成" if _follow_up_fireball_counter_goal_met else "F未练"
		var debrief_copy := _round_debrief_copy(fireball_copy)
		var best_copy := _best_clear_debrief_copy()
		if _challenge_goals_met():
			_objective_label.text = "两段挑战完成：先反击并击败%s，再反击并击败%s\n%s\n%s\n本轮结束 · 再次互动可重开" % [
				first_name, follow_name, debrief_copy, best_copy]
		else:
			var failure_copy := "挑战未达成：本轮条件未全部完成"
			if _priority_order_failed:
				failure_copy = "挑战未达成：先击败了后续目标%s" % follow_name
			elif _counter_goal_failed:
				failure_copy = "第一段未达成：击败%s前未命中反击" % first_name
			elif _follow_up_counter_goal_failed:
				failure_copy = "第二段未达成：击败%s前未命中反击" % follow_name
			var record_copy := "\n%s" % best_copy if not best_copy.is_empty() else ""
			_objective_label.text = "%s\n%s%s\n本轮结束 · 再次互动可重试" % [
				failure_copy, debrief_copy, record_copy]
	elif _priority_order_failed:
		_objective_label.text = "顺序失误：先击败了后续目标%s\n%s\n%s" % [
			follow_name, stage_status, _counter_action_hint()]
	elif _priority_target_completed:
		var follow_up_header := "阶段 2/2：躲远程攻击抓反击 · 无伤可选"
		if _fireball_counter_goal_available():
			follow_up_header = "阶段 2/2 · 无伤/F反击可选"
			if _follow_up_fireball_counter_goal_met:
				follow_up_header = "阶段 2/2 · F反击已练"
		if active:
			var stage_header := "阶段2 · 目标%s" % follow_name
			if _counter_goal_failed:
				stage_header = "阶段2 · 首段反击未达"
			_objective_label.text = "%s\n%s\n%s\n%s" % [
				stage_header, health_copy, _sequenced_ranged_pressure_hint(),
				_sequenced_counter_action_hint()]
		else:
			_objective_label.text = "%s\n反击（%s）并击败%s\n%s\n%s" % [
				follow_up_header, _counter_action_copy(), follow_name, stage_status, _counter_action_hint()]
	elif active:
		var first_counter_cue := "横扫红框后R闪开窗"
		if _counter_goal_met and not _counter_goal_failed:
			first_counter_cue = "近战反击已完成"
		_objective_label.text = "阶段1 · 先击%s\n%s\n%s\n%s" % [
			first_name, health_copy, first_counter_cue, _sequenced_counter_action_hint()]
	else:
		var optional_goal_copy := "无伤可选"
		if _fireball_counter_goal_available():
			optional_goal_copy = "无伤/F反击可选"
		_objective_label.text = "先反击并击败%s，再躲远程攻击反击%s\n反击方式：%s\n按顺序击败 · %s\n再次互动开练 · %s" % [
			first_name, follow_name, _counter_action_copy(), optional_goal_copy, health_copy]
	_objective_label.show()
	_objective_panel.show()

func _refresh_optional_dual_target_objective(defeated_count: int, health_copy: String) -> void:
	if starter_accessibility_mode and not _resolution_sent:
		var melee_state := "已败" if _priority_target_completed else "待打"
		var ranged_state := "已败" if _follow_up_target_completed else "待打"
		if _retry_pending:
			_objective_label.text = "倒地 · 双人 %d/2\n恢复后可重试\n%s" % [defeated_count, health_copy]
		elif active:
			var saved_best := " · 最快 %.1f秒" % _best_clear_elapsed_seconds \
				if _best_clear_elapsed_seconds >= 0.0 else ""
			_objective_label.text = "双人 %d/2 · 先后任选%s\n横扫%s · 扇形%s\n%s" % [
				defeated_count, saved_best, melee_state, ranged_state, _starter_attack_guidance()]
		else:
			_objective_label.text = "双人练习 · 先后任选\n横扫/扇形：侧移躲避\n靠近面向后按 A"
		_objective_label.show()
		_objective_panel.show()
		return
	var melee_name := priority_target_name if not priority_target_name.is_empty() else String(priority_target_id)
	var ranged_name := follow_up_target_name if not follow_up_target_name.is_empty() else String(follow_up_target_id)
	var melee_status := "已击败" if _priority_target_completed else "待击败"
	var ranged_status := "已击败" if _follow_up_target_completed else "待击败"
	var pattern_hint := ""
	if not _priority_target_completed:
		pattern_hint = "近战红色横扫：移出红框"
	if not _follow_up_target_completed:
		if not pattern_hint.is_empty():
			pattern_hint += " · "
		pattern_hint += "远程%s" % _ranged_attack_guidance()
	if _retry_pending:
		_objective_label.text = "本次倒地 · 双人对练进度 %d/2\n恢复后可重试\n%s" % [
			defeated_count, health_copy]
	elif _resolution_sent:
		var debrief_copy := _round_debrief_copy()
		var best_copy := _best_clear_debrief_copy()
		if _challenge_goals_met():
			_objective_label.text = "双人对练完成：先后顺序由你选择\n%s\n%s\n本轮结束 · 再次互动可重开" % [
				debrief_copy, best_copy]
		else:
			_objective_label.text = "本轮结束：两名对手均已倒下\n%s\n再次互动可重开" % debrief_copy
	elif active:
		_objective_label.text = "双人对练 · 先后任选\n%s：%s · %s：%s\n%s\n靠近目标（≤%.0f px）并面向后按 A · %d/2\n%s" % [
			melee_name, melee_status, ranged_name, ranged_status,
			pattern_hint, player_attack_range_hint, defeated_count, health_copy]
	else:
		_objective_label.text = "双人对练 · 先后任选\n近战红色横扫移出红框；远程%s\n靠近目标（≤%.0f px）并面向后按 A\n再次互动开练 · %s" % [
			_ranged_attack_guidance(), player_attack_range_hint, health_copy]
	_objective_label.show()
	_objective_panel.show()

func _flawless_debrief_copy() -> String:
	if _round_flawless_clear:
		if _new_flawless_clear_record:
			return " · 无伤新纪录"
		return " · 无伤完成 · 最快 %.1f秒" % _best_flawless_clear_elapsed_seconds
	var copy := " · 无伤未达成"
	if _best_flawless_clear_elapsed_seconds >= 0.0:
		copy += " · 最快 %.1f秒" % _best_flawless_clear_elapsed_seconds
	return copy

func _round_debrief_copy(extra_copy := "") -> String:
	var copy := "用时 %.1f秒 · 有效命中 %d次 · 受伤 %d" % [
		_round_elapsed_seconds, _round_player_hits_landed, _round_damage_taken]
	copy += _flawless_debrief_copy()
	if not extra_copy.is_empty():
		copy += " · " + extra_copy
	copy += "\n" + _round_training_feedback_copy()
	return copy

func _round_training_feedback_copy() -> String:
	var first_name := priority_target_name if not priority_target_name.is_empty() else String(priority_target_id)
	var follow_name := follow_up_target_name if not follow_up_target_name.is_empty() else String(follow_up_target_id)
	if _priority_order_failed:
		return "训练重点：先处理%s，再转向%s；按目标顺序完成两段挑战" % [first_name, follow_name]
	if _counter_goal_failed:
		return "训练重点：等%s起手标记，再按 R 闪出攻击范围并按 A 反击" % first_name
	if _follow_up_counter_goal_failed:
		if _has_varied_ranged_enemy():
			return "训练重点：观察%s的远程预警区域，按提示闪避后按 A 反击" % follow_name
		return "训练重点：观察%s扇形起手，侧移避开后按 A 反击" % follow_name
	if _round_damage_taken > 0:
		return "训练重点：留意攻击标记，侧移离开范围；躲过后再反击"
	if counter_goal_required and not _challenge_goals_met():
		return "训练重点：按阶段提示完成反击目标，再击败对手"
	if _fireball_counter_goal_available() and not _follow_up_fireball_counter_goal_met:
		return "可选进阶：下一轮可用 F 练习火弹反击"
	return "无伤完成：下轮可挑战更快"

func _ranged_attack_guidance() -> String:
	for enemy in enemies:
		if enemy == null or not is_instance_valid(enemy) or enemy.tuning == null \
			or StringName(enemy.tuning.attack_style) != G08EnemyTuning.STYLE_RANGED:
			continue
		if enemy.attack_indicator != null and enemy.attack_indicator.visible:
			match enemy.current_attack_pattern:
				G08PracticeEnemy.SINGLE_BOLT_PATTERN:
					return "狭线点射：横向移出预警线"
				G08PracticeEnemy.LEADING_BOLT_PATTERN:
					return "预判点射：看预警线后变向"
				G08EnemyTuning.PATTERN_FAN_VOLLEY:
					return "扇形飞弹：侧移离开扇面"
			if enemy.varied_ranged_patterns:
				return "变招：看预警区域闪避"
			return "扇形：方向键侧移"
		if enemy.varied_ranged_patterns:
			return "扇面/狭线/预判交替：看预警区域"
	return "扇形：方向键侧移"

func _has_varied_ranged_enemy() -> bool:
	for enemy in enemies:
		if enemy != null and is_instance_valid(enemy) and enemy.varied_ranged_patterns:
			return true
	return false

func _best_clear_debrief_copy() -> String:
	if _best_clear_elapsed_seconds < 0.0:
		return ""
	var record_label := "本场新纪录" if _new_clear_record else "最快纪录"
	var copy := "%s %.1f秒 · 受伤 %d" % [
		record_label, _best_clear_elapsed_seconds, _best_clear_damage_taken]
	if not _round_clear_record_comparison_available:
		return copy
	var displayed_delta_tenths := roundi(_round_clear_record_delta_seconds * 10.0)
	if displayed_delta_tenths > 0:
		return copy + " · 较旧纪录快 %.1f秒" % (float(displayed_delta_tenths) / 10.0)
	if displayed_delta_tenths < 0:
		return copy + " · 较纪录慢 %.1f秒" % (absf(float(displayed_delta_tenths)) / 10.0)
	var damage_delta := _round_clear_record_previous_damage_taken - _round_damage_taken
	if damage_delta > 0:
		return copy + " · 显示用时同档 · 少受伤 %d" % damage_delta
	if damage_delta < 0:
		return copy + " · 显示用时同档 · 多受伤 %d" % absi(damage_delta)
	if is_zero_approx(_round_clear_record_delta_seconds):
		return copy + " · 追平纪录"
	if _round_clear_record_delta_seconds > 0.0:
		return copy + " · 显示用时同档 · 快不足 0.1秒"
	return copy + " · 显示用时同档 · 慢不足 0.1秒"

func _counter_action_copy() -> String:
	var attack_copy := "A 武器攻击" if player != null and is_instance_valid(player) \
		and player.weapon != null else "A 徒手"
	var adapter := _host_fireball_adapter()
	if adapter == null:
		return attack_copy
	return "%s / F 火弹术（耗灵 %d）" % [attack_copy, ceili(adapter.tuning.fireball_mana_cost)]

func _combat_adapter_for_player() -> G08CultivationCombatAdapter:
	if player == null or not is_instance_valid(player) or not is_inside_tree():
		return null
	for node in get_tree().get_nodes_in_group(G08CultivationCombatAdapter.COMBAT_ADAPTER_GROUP):
		var adapter := node as G08CultivationCombatAdapter
		if adapter != null and adapter.player == player:
			return adapter
	return null

func _bind_combat_adapter() -> void:
	var next_adapter := _combat_adapter_for_player()
	if _combat_adapter != next_adapter:
		if _combat_adapter != null and is_instance_valid(_combat_adapter) \
			and _combat_adapter.step_resolved.is_connected(_on_combat_step_resolved):
			_combat_adapter.step_resolved.disconnect(_on_combat_step_resolved)
		_combat_adapter = next_adapter
	if _combat_adapter != null \
		and not _combat_adapter.step_resolved.is_connected(_on_combat_step_resolved):
		_combat_adapter.step_resolved.connect(_on_combat_step_resolved)

func _host_fireball_adapter() -> G08CultivationCombatAdapter:
	var adapter := _combat_adapter_for_player()
	if adapter != null and adapter.tuning != null \
		and adapter.unlocked_techniques.has(G08CultivationCombatAdapter.FIREBALL):
		return adapter
	return null

func _fireball_counter_goal_available() -> bool:
	return not follow_up_target_id.is_empty() and _host_fireball_adapter() != null

func _follow_up_pressure_is_released() -> bool:
	return _priority_target_completed or (
		follow_up_pressure_after_priority_counter and _counter_goal_met and not _counter_goal_failed)

func _challenge_goals_met() -> bool:
	var first_goal_met := _priority_target_completed and not _priority_order_failed \
		and _counter_goal_met and not _counter_goal_failed
	if follow_up_target_id.is_empty():
		return _priority_target_completed and not _priority_order_failed \
			and (not counter_goal_required or (_counter_goal_met and not _counter_goal_failed))
	if not counter_goal_required and not target_order_required:
		return _priority_target_completed and _follow_up_target_completed \
			and not _priority_order_failed
	return first_goal_met and _follow_up_target_completed \
		and _follow_up_counter_goal_met and not _follow_up_counter_goal_failed

func _player_attack_hint() -> String:
	var target_enemy := _practice_hint_target()
	if target_enemy == null or player == null or not is_instance_valid(player):
		return "面向目标后按 A 徒手攻击"
	var to_target := player.global_position.direction_to(target_enemy.global_position)
	var distance := roundi(player.global_position.distance_to(target_enemy.global_position))
	var range_copy := "A 有效距离 ≤%d px" % roundi(player_attack_range_hint)
	if distance > player_attack_range_hint:
		return "距目标 %d px · 靠近并面向它（%s）" % [distance, range_copy]
	if player.facing.normalized().dot(to_target) < 0.55:
		return "距目标 %d px · 转向它后按 A（%s）" % [distance, range_copy]
	return "距目标 %d px · 方向合适，可按 A（%s）" % [distance, range_copy]

func _practice_hint_target() -> G08PracticeEnemy:
	var nearest: G08PracticeEnemy
	var nearest_distance := INF
	for enemy in enemies:
		if enemy == null or not is_instance_valid(enemy) or enemy.defeated:
			continue
		if not priority_target_id.is_empty() and enemy.tuning != null \
			and enemy.tuning.archetype_id == priority_target_id:
			return enemy
		if player == null or not is_instance_valid(player):
			continue
		var distance := player.global_position.distance_squared_to(enemy.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = enemy
	return nearest

func _spawn_player_damage_number(amount: int) -> void:
	if amount <= 0 or player == null or not is_instance_valid(player) or not player.is_inside_tree():
		return
	var number := Label.new()
	number.name = "%s%d" % [PLAYER_DAMAGE_NUMBER_PREFIX, _player_damage_number_serial]
	_player_damage_number_serial += 1
	number.text = "−%d" % amount
	var lane := _player_damage_number_serial % 3
	var row := int(_player_damage_number_serial / 3) % 2
	number.position = Vector2(-36.0 + float(lane - 1) * 18.0, -58.0 - float(row) * 14.0)
	number.size = Vector2(72.0, 28.0)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	number.focus_mode = Control.FOCUS_NONE
	number.z_index = 10
	number.add_theme_font_size_override("font_size", 18)
	number.add_theme_color_override("font_color", Color("ffb8a6"))
	number.add_theme_color_override("font_outline_color", Color(0.08, 0.035, 0.025, 1.0))
	number.add_theme_constant_override("outline_size", 4)
	player.add_child(number)
	var tween := number.create_tween()
	tween.set_parallel(true)
	tween.tween_property(number, "position:y", number.position.y - 24.0, PLAYER_DAMAGE_NUMBER_DURATION).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(number, "modulate:a", 0.0, PLAYER_DAMAGE_NUMBER_DURATION).set_delay(0.12)
	tween.chain().tween_callback(number.queue_free)

func _clear_player_damage_numbers() -> void:
	if player == null or not is_instance_valid(player):
		return
	for child in player.get_children():
		if child is Label and child.name.begins_with(PLAYER_DAMAGE_NUMBER_PREFIX):
			child.queue_free()
