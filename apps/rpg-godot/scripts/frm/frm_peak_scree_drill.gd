class_name FRMPeakScreeDrill
extends Node2D
## Optional, scene-local movement challenge on the Red Water Peak ridge.
## This gameplay adaptation never changes Canon, XP, inventory, or Save.
## Clean clears raise only this drill's session-local tier; misses keep the current tier.

## Keep the original 0..4 values stable for the mounted GAME-V status card.
enum DrillState { READY, WINDUP, INTERMISSION, ROUND_SUCCESS, ROUND_FAILURE, ROUND_BREAK }

const ROUND_NAMES := ["单点落石", "横坡滚石", "回弹双落点", "窄脊碎石扇"]
const ROUND_RULE_IDS := [&"single_ring", &"cross_sweep", &"echo_impact", &"paired_wings"]
const ROUND_STRIKE_COUNTS := [6, 8, 10, 12]
const ROUND_WARNING_SECONDS := [2.6, 2.3, 2.0, 1.7]
const TOTAL_STRIKES := 36
const MAX_MASTERY_TIER := 3
const MASTERY_WARNING_STEP_SECONDS := 0.2
const MIN_WARNING_SECONDS := 0.85
const SAFE_LANE_DIRECTIONS := [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]
const INTERMISSION_SECONDS := 0.7
const ROUND_BREAK_SECONDS := 2.0
const EVASION_DISTANCE := 68.0
const SAFE_LANE_PROGRESS := 49.0
const ECHO_IMPACT_OFFSET := 110.0
const ECHO_IMPACT_RADIUS := 42.0
const WING_IMPACT_OFFSET := 48.0
const WING_IMPACT_RADIUS := 30.0

var state := DrillState.READY
## Compatibility counters read by the current presentation integration.
var rounds_started := 0
var failed_rounds := 0
var attempts_started := 0
## 0 is the base course; successful clears advance this session-only challenge rank to 3.
var mastery_tier := 0
var completed_rounds := 0
var completed_stages := 0
var failed_attempts := 0
var successful_evasions := 0
var failed_evasions := 0
var current_round_evasions := 0
var current_attempt_evasions := 0
var current_course_evasions := 0
var current_stage_index := 0
var current_stage_total := ROUND_NAMES.size()
var current_stage_name := ""
var current_stage_rule_id: StringName = &""
var current_stage_strike_total := 0
var current_safe_direction := Vector2.RIGHT
var total_course_strikes := TOTAL_STRIKES
var best_clear_tenths := -1
var _best_clear_tenths_by_tier: Dictionary = {}
var _current_round_index := 0
var _strike_number := 0
var _attempt_safe_directions: Array[Vector2] = []
var _remaining_seconds := 0.0
var _attempt_elapsed_seconds := 0.0
var _start_position := Vector2.ZERO
var _safe_direction := Vector2.RIGHT
var _has_evaded_current_strike := false
var _safe_lane_clear := false
var _world: FRMWorldLevel
var _player: PlayerEntity
var _direction_seed_rng := RandomNumberGenerator.new()

func _ready() -> void:
	_world = get_parent() as FRMWorldLevel
	_direction_seed_rng.randomize()
	set_process(true)
	set_process_input(true)
	visible = false

func begin_attempt() -> bool:
	if _world == null or _world.map_id != "frm_map_red_water_peak":
		return false
	if state == DrillState.WINDUP or state == DrillState.INTERMISSION or state == DrillState.ROUND_BREAK:
		_world._show_message("这次课程还没结束；完成或失误后，可回到落石点按 E 重练。")
		return false
	_player = Globals.get_player(1) as PlayerEntity
	if _player == null or _player.health_controller == null or _player.health_controller.hp <= 0:
		return false
	if not _player.input_enabled:
		_world._show_message("先结束当前对话或动作，再开始落石练习。")
		return false
	attempts_started += 1
	rounds_started = attempts_started
	best_clear_tenths = int(_best_clear_tenths_by_tier.get(mastery_tier, -1))
	_current_round_index = 0
	_strike_number = 1
	_attempt_safe_directions = _build_safe_direction_deck(_direction_seed_rng.randi())
	current_round_evasions = 0
	current_attempt_evasions = 0
	current_course_evasions = 0
	_attempt_elapsed_seconds = 0.0
	_start_strike()
	return true

func _start_strike() -> void:
	if _player == null or not is_instance_valid(_player):
		_cancel_attempt()
		return
	state = DrillState.WINDUP
	_remaining_seconds = _warning_seconds_for_round(_current_round_index)
	_start_position = _player.global_position
	_safe_direction = _safe_direction_for_current_strike()
	current_stage_index = _current_round_index + 1
	current_stage_name = str(ROUND_NAMES[_current_round_index])
	current_stage_rule_id = ROUND_RULE_IDS[_current_round_index]
	current_stage_strike_total = int(ROUND_STRIKE_COUNTS[_current_round_index])
	current_safe_direction = _safe_direction
	_has_evaded_current_strike = false
	_safe_lane_clear = false
	_player.velocity = Vector2.ZERO
	global_position = _start_position
	visible = true
	queue_redraw()
	var round_strike_count := int(ROUND_STRIKE_COUNTS[_current_round_index])
	_world._show_message("第 %d 阶课程 · 第 %d/4 段「%s」·第 %d/%d 次：%s，沿亮箭头%s并留在安全处直到落石（%.1f秒）。Esc退出。" % [
		mastery_tier + 1,
		_current_round_index + 1,
		ROUND_NAMES[_current_round_index],
		_strike_number,
		round_strike_count,
		_round_rule_copy(),
		_direction_label(_safe_direction),
		_remaining_seconds,
	])

func _warning_seconds_for_round(round_index: int) -> float:
	var base_seconds := float(ROUND_WARNING_SECONDS[round_index])
	var reduction := float(mastery_tier) * MASTERY_WARNING_STEP_SECONDS
	return maxf(MIN_WARNING_SECONDS, base_seconds - reduction)

func _input(event: InputEvent) -> void:
	if state != DrillState.WINDUP and state != DrillState.INTERMISSION and state != DrillState.ROUND_BREAK:
		return
	if not event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.echo):
		return
	get_viewport().set_input_as_handled()
	_cancel_attempt()
	_world._show_message("已退出本次课程，未受伤；回到落石点按 E 可随时重开。")

func _process(delta: float) -> void:
	if state != DrillState.WINDUP and state != DrillState.INTERMISSION and state != DrillState.ROUND_BREAK:
		return
	if not _can_continue_course():
		_cancel_attempt()
		_world._show_message("练习被当前动作打断，未造成伤害；可稍后从第一段重试。")
		return
	_attempt_elapsed_seconds += maxf(delta, 0.0)
	if state == DrillState.INTERMISSION or state == DrillState.ROUND_BREAK:
		var break_state := state
		_remaining_seconds = maxf(0.0, _remaining_seconds - delta)
		if _remaining_seconds == 0.0:
			if break_state == DrillState.INTERMISSION:
				_strike_number += 1
			else:
				_current_round_index += 1
				current_round_evasions = 0
				_strike_number = 1
			_start_strike()
		return
	var safe_lane_is_clear := _is_in_safe_lane()
	if safe_lane_is_clear and not _has_evaded_current_strike:
		_has_evaded_current_strike = true
		_world._show_message("躲开了！留在亮箭头安全侧，等这阵落石落下。")
	elif not safe_lane_is_clear and _safe_lane_clear:
		_world._show_message("你又回到红圈内；落石落下前再沿亮箭头出去。")
	_safe_lane_clear = safe_lane_is_clear
	_remaining_seconds = maxf(0.0, _remaining_seconds - delta)
	queue_redraw()
	if _remaining_seconds == 0.0:
		_resolve_strike(safe_lane_is_clear)

func _can_continue_course() -> bool:
	return (
		_player != null and is_instance_valid(_player)
		and _player.health_controller != null and _player.health_controller.hp > 0
		and _player.input_enabled
	)

func _is_in_safe_lane() -> bool:
	var displacement := _player.global_position - _start_position
	if displacement.length() < EVASION_DISTANCE or displacement.dot(_safe_direction) < _required_lane_progress():
		return false
	if _current_round_index == 2:
		var echo_center := _start_position + _safe_direction * ECHO_IMPACT_OFFSET
		return _player.global_position.distance_to(echo_center) >= ECHO_IMPACT_RADIUS
	if _current_round_index == 3:
		var wing_offset := _safe_direction.orthogonal() * WING_IMPACT_OFFSET
		return _player.global_position.distance_to(_start_position + wing_offset) >= WING_IMPACT_RADIUS \
			and _player.global_position.distance_to(_start_position - wing_offset) >= WING_IMPACT_RADIUS
	return true

func _required_lane_progress() -> float:
	return 78.0 if _current_round_index == 3 else SAFE_LANE_PROGRESS

func _round_rule_copy() -> String:
	match _current_round_index:
		0: return "离开红圈"
		1: return "跨过横向红线"
		2: return "越过前方第二落点红圈"
		_: return "避开两翼碎石"

func _arrow_length() -> float:
	if _current_round_index == 2:
		return ECHO_IMPACT_OFFSET + ECHO_IMPACT_RADIUS + 22.0
	return EVASION_DISTANCE + 22.0

func _resolve_strike(evaded: bool) -> void:
	visible = false
	if evaded:
		successful_evasions += 1
		current_round_evasions += 1
		current_attempt_evasions += 1
		current_course_evasions += 1
		if current_round_evasions >= int(ROUND_STRIKE_COUNTS[_current_round_index]):
			completed_stages += 1
			if _current_round_index == ROUND_STRIKE_COUNTS.size() - 1:
				_finish_attempt()
			else:
				state = DrillState.ROUND_BREAK
				_remaining_seconds = ROUND_BREAK_SECONDS
				var next_round := _current_round_index + 1
				_world._show_message("第 %d/4 段完成：%d/%d 次避让。喘口气，下一段「%s」马上开始。" % [
					_current_round_index + 1,
					current_round_evasions,
					int(ROUND_STRIKE_COUNTS[_current_round_index]),
					ROUND_NAMES[next_round],
				])
			return
		state = DrillState.INTERMISSION
		_remaining_seconds = INTERMISSION_SECONDS
		_world._show_message("避开了！本段 %d/%d；下一处落石马上出现。" % [
			current_round_evasions,
			int(ROUND_STRIKE_COUNTS[_current_round_index]),
		])
		return

	failed_evasions += 1
	failed_attempts += 1
	failed_rounds = failed_attempts
	var host_result := _world.resolve_peak_scree_drill_miss()
	state = DrillState.ROUND_FAILURE
	var progress := "%d/%d" % [current_round_evasions, int(ROUND_STRIKE_COUNTS[_current_round_index])]
	var feedback := "第 %d/4 段「%s」未通过：本段完成 %s 次，%s方向是安全路。" % [
		_current_round_index + 1,
		ROUND_NAMES[_current_round_index],
		progress,
		_direction_label(_safe_direction),
	]
	if host_result == &"damaged":
		_world._show_message("%s碎石擦伤 1 点生命；回到落石点按 E 从第一段重试。" % feedback)
	elif host_result == &"hp_floor":
		_world._show_message("%s碎石未能让生命降到 1 以下；按 E 从第一段重试。" % feedback)
	elif host_result == &"protected":
		_world._show_message("%s护体恢复挡下了碎石；按 E 从第一段重试。" % feedback)
	else:
		_world._show_message("%s世界校验未通过，生命与进度未改变；按 E 从第一段重试。" % feedback)

func _finish_attempt() -> void:
	state = DrillState.ROUND_SUCCESS
	completed_rounds += 1
	var elapsed_tenths := int(roundf(_attempt_elapsed_seconds * 10.0))
	var cleared_tier := mastery_tier
	var tier_record := int(_best_clear_tenths_by_tier.get(cleared_tier, -1))
	var best_copy: String
	if tier_record < 0 or elapsed_tenths < tier_record:
		_best_clear_tenths_by_tier[cleared_tier] = elapsed_tenths
		best_clear_tenths = elapsed_tenths
		best_copy = "刷新本场景会话最佳（第 %d 阶）" % [cleared_tier + 1]
	elif elapsed_tenths == tier_record:
		best_copy = "追平本场景会话最佳（第 %d 阶）" % [cleared_tier + 1]
	else:
		best_copy = "第 %d 阶最佳 %s" % [cleared_tier + 1, _format_elapsed(float(tier_record) / 10.0)]
	var next_tier_copy := ""
	if cleared_tier < MAX_MASTERY_TIER:
		mastery_tier = cleared_tier + 1
		next_tier_copy = "本次全过，下一次升至第 %d 阶，每处预警缩短 %.1f 秒。" % [
			mastery_tier + 1,
			MASTERY_WARNING_STEP_SECONDS,
		]
	else:
		next_tier_copy = "已达最高阶；可继续重练并刷新本阶最佳。"
	_world._show_message("四段全过，%d 次避让完成！用时 %s，%s；%s回到落石点按 E 可再挑战。" % [
		TOTAL_STRIKES,
		_format_elapsed(_attempt_elapsed_seconds),
		best_copy,
		next_tier_copy,
	])

func _safe_direction_for_current_strike() -> Vector2:
	var sequence_index := maxi(0, _strike_number - 1)
	for stage_index in range(_current_round_index):
		sequence_index += int(ROUND_STRIKE_COUNTS[stage_index])
	if _attempt_safe_directions.is_empty():
		return Vector2.RIGHT
	return _attempt_safe_directions[mini(sequence_index, _attempt_safe_directions.size() - 1)]

func _build_safe_direction_deck(seed_value: int) -> Array[Vector2]:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var directions: Array[Vector2] = []
	var groups := int(ceil(float(TOTAL_STRIKES) / float(SAFE_LANE_DIRECTIONS.size())))
	var previous_direction := Vector2.ZERO
	for _group_index in range(groups):
		var group: Array[Vector2] = []
		for direction in SAFE_LANE_DIRECTIONS:
			group.append(direction)
		for index in range(group.size() - 1, 0, -1):
			var swap_index := rng.randi_range(0, index)
			var direction := group[index]
			group[index] = group[swap_index]
			group[swap_index] = direction
		if not directions.is_empty() and group[0] == previous_direction:
			var first_direction := group[0]
			group[0] = group[1]
			group[1] = first_direction
		for direction in group:
			if directions.size() >= TOTAL_STRIKES:
				break
			directions.append(direction)
		if not directions.is_empty():
			previous_direction = directions.back()
	return directions

func _direction_label(direction: Vector2) -> String:
	if direction.is_equal_approx(Vector2.RIGHT):
		return "向右"
	if direction.is_equal_approx(Vector2.LEFT):
		return "向左"
	if direction.is_equal_approx(Vector2.UP):
		return "向上"
	return "向下"

func _format_elapsed(seconds: float) -> String:
	var total_tenths := maxi(0, int(roundf(seconds * 10.0)))
	var minutes := int(floorf(float(total_tenths) / 600.0))
	var whole_seconds := int(floorf(float(total_tenths) / 10.0)) % 60
	var tenths := total_tenths % 10
	return "%d:%02d.%d" % [minutes, whole_seconds, tenths]

func impact_request_is_open() -> bool:
	return state == DrillState.WINDUP and _remaining_seconds == 0.0

func _cancel_attempt() -> void:
	visible = false
	state = DrillState.READY
	_remaining_seconds = 0.0
	_current_round_index = 0
	_strike_number = 0
	current_round_evasions = 0
	current_attempt_evasions = 0
	current_course_evasions = 0
	current_stage_index = 0
	current_stage_name = ""
	current_stage_rule_id = &""
	current_stage_strike_total = 0
	_attempt_elapsed_seconds = 0.0
	queue_redraw()

func _draw() -> void:
	if state != DrillState.WINDUP:
		return
	draw_circle(Vector2.ZERO, EVASION_DISTANCE, Color(0.68, 0.17, 0.12, 0.24))
	draw_arc(Vector2.ZERO, EVASION_DISTANCE, 0.0, TAU, 48, Color("ffbb84"), 3.0, true)
	draw_circle(Vector2.ZERO, 5.0, Color("fff0c8"))
	var arrow_tip := _safe_direction * _arrow_length()
	var arrow_side := _safe_direction.orthogonal() * 8.0
	var lane_color := Color("a0f4be") if _has_evaded_current_strike else Color("c8f3a1")
	if _current_round_index == 1:
		var sweep_direction := _safe_direction.orthogonal() * EVASION_DISTANCE
		draw_line(-sweep_direction, sweep_direction, Color(0.88, 0.25, 0.16, 0.82), 12.0, true)
	elif _current_round_index == 2:
		var echo_center := _safe_direction * ECHO_IMPACT_OFFSET
		draw_circle(echo_center, ECHO_IMPACT_RADIUS, Color(0.74, 0.18, 0.13, 0.2))
		draw_arc(echo_center, ECHO_IMPACT_RADIUS, 0.0, TAU, 48, Color("ff8f72"), 3.0, true)
	elif _current_round_index == 3:
		var wing_offset := _safe_direction.orthogonal() * WING_IMPACT_OFFSET
		for wing_center in [-wing_offset, wing_offset]:
			draw_circle(wing_center, WING_IMPACT_RADIUS, Color(0.74, 0.18, 0.13, 0.3))
			draw_arc(wing_center, WING_IMPACT_RADIUS, 0.0, TAU, 32, Color("ff8f72"), 3.0, true)
	draw_line(Vector2.ZERO, arrow_tip, lane_color, 5.0, true)
	draw_line(arrow_tip, arrow_tip - _safe_direction * 16.0 + arrow_side, lane_color, 5.0, true)
	draw_line(arrow_tip, arrow_tip - _safe_direction * 16.0 - arrow_side, lane_color, 5.0, true)
	draw_circle(_safe_direction * (EVASION_DISTANCE + 15.0), 6.0, lane_color)
