extends CanvasLayer
class_name G08FormulaPracticeTrial
## Local, replayable rhythm exercise for one unnamed-formula practice session.
## This component owns only transient input and presentation. The FRM Host remains
## authoritative: callers increment formula_sessions only after session_completed.
## GAME-I hookup: mount the scene under the Valley UI; connect session_completed once;
## from _practice_formula(), validate the Host instruction gate and call begin(campaign.formula_sessions).
## In the completion callback, revalidate the unchanged index, call add_formula_session()
## exactly once, then pass its accepted result/count to resolve_host_result().

signal session_completed(session_index: int, rhythm_id: StringName, timing_offsets_seconds: PackedFloat32Array)
signal session_failed(session_index: int, rhythm_id: StringName, reason: StringName)
signal session_cancelled(session_index: int)
signal session_closed()

enum Phase { CLOSED, CHOOSING, RHYTHM, FAILED, WAITING_FOR_HOST, RECORDED }

const MAX_SESSIONS := 4
const TOTAL_BEATS := [3, 4, 5, 6]
const STEADY_TARGET_SECONDS := 0.72
const ALTERNATING_TARGETS := [0.48, 0.82]
const STEADY_TOLERANCE_SECONDS := 0.23
const ALTERNATING_TOLERANCE_SECONDS := 0.17
const PRECISION_TOLERANCE_SECONDS := 0.06
const EARLY_LANE_COLOR := Color("#e3a35f")
const NEEDLE_IDLE_COLOR := Color("#8ca1a4")
const NEEDLE_READY_COLOR := Color("#8be0ba")
const NEEDLE_HIT_COLOR := Color("#9de6ba")
const NEEDLE_MISS_COLOR := Color("#e88a75")
const NEEDLE_PRECISION_COLOR := Color("#f1dda8")

@onready var _overlay: Control = $Overlay
@onready var _session_label: Label = $Overlay/Card/Content/SessionLabel
@onready var _status_label: Label = $Overlay/Card/Content/StatusLabel
@onready var _choice_row: HBoxContainer = $Overlay/Card/Content/ChoiceRow
@onready var _steady_button: Button = $Overlay/Card/Content/ChoiceRow/SteadyButton
@onready var _alternating_button: Button = $Overlay/Card/Content/ChoiceRow/AlternatingButton
@onready var _retry_button: Button = $Overlay/Card/Content/RetryButton
@onready var _rhythm_view: VBoxContainer = $Overlay/Card/Content/RhythmView
@onready var _beat_label: Label = $Overlay/Card/Content/RhythmView/BeatLabel
@onready var _beat_indicators: HBoxContainer = $Overlay/Card/Content/RhythmView/BeatIndicators
@onready var _timing_lane: Control = $Overlay/Card/Content/RhythmView/TimingLane
@onready var _target_marker: ColorRect = $Overlay/Card/Content/RhythmView/TimingLane/TargetMarker
@onready var _needle: ColorRect = $Overlay/Card/Content/RhythmView/TimingLane/Needle
@onready var _recorded_button: Button = $Overlay/Card/Content/Footer/RecordedButton
@onready var _cancel_button: Button = $Overlay/Card/Content/Footer/CancelButton

var phase: Phase = Phase.CLOSED
var session_index := -1
var selected_rhythm: StringName = &""
var attempt_number := 0
var beat_index := 0
var current_target_seconds := 0.0
var _current_host_count := 0
var _beat_elapsed := 0.0
var _timing_offsets_seconds := PackedFloat32Array()
var _indicators: Array[Label] = []
var _beat_precision: Array[bool] = []
var _precision_beat_count := 0
var _last_attempt_precision_count := 0

func _ready() -> void:
	_overlay.hide()
	_steady_button.pressed.connect(func() -> void: _begin_attempt(&"steady"))
	_alternating_button.pressed.connect(func() -> void: _begin_attempt(&"alternating"))
	_retry_button.pressed.connect(_retry_same_rhythm)
	_cancel_button.pressed.connect(_cancel_session)
	_recorded_button.pressed.connect(_close_recorded_session)
	for child in _beat_indicators.get_children():
		if child is Label:
			_indicators.append(child as Label)
	_update_view()

## Start one practice only after the caller has checked the Host's instruction
## flag. session_index is the Host's current formula_sessions value (0 through 3).
func begin(session_index_from_host: int) -> bool:
	if phase != Phase.CLOSED or session_index_from_host < 0 or session_index_from_host >= MAX_SESSIONS:
		return false
	session_index = session_index_from_host
	_current_host_count = session_index_from_host
	selected_rhythm = &""
	attempt_number = 0
	beat_index = 0
	_timing_offsets_seconds.clear()
	_beat_precision.clear()
	_precision_beat_count = 0
	_last_attempt_precision_count = 0
	phase = Phase.CHOOSING
	_overlay.show()
	_update_view()
	_steady_button.grab_focus()
	return true

func is_active() -> bool:
	return phase != Phase.CLOSED

func get_required_beats() -> int:
	if session_index < 0 or session_index >= TOTAL_BEATS.size():
		return 0
	return int(TOTAL_BEATS[session_index])

## The Host calls this after handling session_completed. The component never
## increments, saves, rewards, or infers formula progress itself.
func resolve_host_result(completed_session_index: int, accepted: bool, authoritative_session_count: int) -> bool:
	if phase != Phase.WAITING_FOR_HOST or completed_session_index != session_index:
		return false
	_current_host_count = clampi(authoritative_session_count, 0, MAX_SESSIONS)
	if accepted and _current_host_count == session_index + 1:
		phase = Phase.RECORDED
		_update_view()
		_recorded_button.grab_focus()
		return true
	phase = Phase.FAILED
	_update_view(_attempt_precision_copy("课堂未记录；进度仍为 %d/4，可重试或换节奏。" % _current_host_count))
	_retry_button.grab_focus()
	return false

func _input(event: InputEvent) -> void:
	if phase == Phase.CLOSED:
		return
	if event is InputEventJoypadButton:
		var button := event as InputEventJoypadButton
		if button.button_index in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN]:
			return
		if button.pressed:
			if button.button_index == JOY_BUTTON_B and phase in [Phase.CHOOSING, Phase.RHYTHM, Phase.FAILED]:
				_cancel_session()
			elif button.button_index == JOY_BUTTON_A:
				match phase:
					Phase.CHOOSING:
						_begin_attempt(&"alternating" if _alternating_button.has_focus() else &"steady")
					Phase.RHYTHM:
						_register_tap()
					Phase.FAILED:
						if _alternating_button.has_focus():
							_begin_attempt(&"alternating")
						elif _steady_button.has_focus():
							_begin_attempt(&"steady")
						else:
							_retry_same_rhythm()
					Phase.RECORDED:
						_close_recorded_session()
		get_viewport().set_input_as_handled()
		return
	if not event is InputEventKey:
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		get_viewport().set_input_as_handled()
		return
	match phase:
		Phase.CHOOSING:
			if key.physical_keycode == KEY_1:
				_begin_attempt(&"steady")
			elif key.physical_keycode == KEY_2:
				_begin_attempt(&"alternating")
			elif key.physical_keycode == KEY_ESCAPE:
				_cancel_session()
			else:
				pass
		Phase.RHYTHM:
			if key.physical_keycode == KEY_SPACE:
				_register_tap()
			elif key.physical_keycode == KEY_ESCAPE:
				_cancel_session()
			else:
				pass
		Phase.FAILED:
			if key.physical_keycode == KEY_R:
				_retry_same_rhythm()
			elif key.physical_keycode == KEY_1:
				_begin_attempt(&"steady")
			elif key.physical_keycode == KEY_2:
				_begin_attempt(&"alternating")
			elif key.physical_keycode == KEY_ESCAPE:
				_cancel_session()
			else:
				pass
		Phase.RECORDED:
			if key.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				_close_recorded_session()
			else:
				pass
		Phase.WAITING_FOR_HOST:
			pass
	get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if phase != Phase.RHYTHM:
		return
	_beat_elapsed += delta
	if _beat_elapsed > current_target_seconds + _late_tolerance():
		_fail(&"late")
		return
	_update_timing_lane()

func _begin_attempt(rhythm_id: StringName) -> void:
	if phase not in [Phase.CHOOSING, Phase.FAILED] or rhythm_id not in [&"steady", &"alternating"]:
		return
	selected_rhythm = rhythm_id
	attempt_number += 1
	beat_index = 0
	_beat_elapsed = 0.0
	_timing_offsets_seconds = PackedFloat32Array()
	_beat_precision.clear()
	_precision_beat_count = 0
	_last_attempt_precision_count = 0
	current_target_seconds = _target_for_beat(selected_rhythm, beat_index)
	phase = Phase.RHYTHM
	_steady_button.release_focus()
	_alternating_button.release_focus()
	_update_view()
	_update_timing_lane()

func _retry_same_rhythm() -> void:
	if phase == Phase.FAILED and selected_rhythm in [&"steady", &"alternating"]:
		_begin_attempt(selected_rhythm)

func _register_tap() -> void:
	var offset := _beat_elapsed - current_target_seconds
	if _beat_elapsed < current_target_seconds - _early_tolerance():
		_fail(&"early")
		return
	if offset > _late_tolerance():
		_fail(&"late")
		return
	_timing_offsets_seconds.append(offset)
	var is_precision_beat := absf(offset) <= PRECISION_TOLERANCE_SECONDS
	_beat_precision.append(is_precision_beat)
	if is_precision_beat:
		_precision_beat_count += 1
	beat_index += 1
	if beat_index >= get_required_beats():
		_last_attempt_precision_count = _precision_beat_count
		phase = Phase.WAITING_FOR_HOST
		_needle.color = NEEDLE_HIT_COLOR
		_update_view(_attempt_precision_copy("节奏完成，等待课堂确认；Host 确认后才会增加练习进度。"))
		session_completed.emit(session_index, selected_rhythm, _timing_offsets_seconds.duplicate())
		return
	_beat_elapsed = 0.0
	_update_view()
	_update_timing_lane()

func _fail(reason: StringName) -> void:
	if phase != Phase.RHYTHM:
		return
	_last_attempt_precision_count = _precision_beat_count
	phase = Phase.FAILED
	_needle.color = NEEDLE_MISS_COLOR
	var explanation := "提前了" if reason == &"early" else "慢了一拍"
	_update_view(_attempt_precision_copy("节奏没对上（%s），本次不计进度。R 重试，1/2 换节奏，Esc 返回。" % explanation))
	session_failed.emit(session_index, selected_rhythm, reason)
	_retry_button.grab_focus()

func _cancel_session() -> void:
	if phase in [Phase.CLOSED, Phase.WAITING_FOR_HOST, Phase.RECORDED]:
		return
	var cancelled_index := session_index
	phase = Phase.CLOSED
	_overlay.hide()
	_cancel_button.release_focus()
	session_cancelled.emit(cancelled_index)

func _close_recorded_session() -> void:
	if phase != Phase.RECORDED:
		return
	phase = Phase.CLOSED
	_overlay.hide()
	_recorded_button.release_focus()
	session_closed.emit()

func _target_for_beat(rhythm_id: StringName, current_beat: int) -> float:
	if rhythm_id == &"alternating":
		return float(ALTERNATING_TARGETS[current_beat % ALTERNATING_TARGETS.size()])
	return STEADY_TARGET_SECONDS

func _early_tolerance() -> float:
	return ALTERNATING_TOLERANCE_SECONDS if selected_rhythm == &"alternating" else STEADY_TOLERANCE_SECONDS

func _late_tolerance() -> float:
	return ALTERNATING_TOLERANCE_SECONDS if selected_rhythm == &"alternating" else STEADY_TOLERANCE_SECONDS

func _attempt_precision_copy(message: String) -> String:
	return "%s\n稳拍 %d/%d（±%.2f 秒内）" % [
		message, _last_attempt_precision_count, get_required_beats(), PRECISION_TOLERANCE_SECONDS]

func _update_timing_lane() -> void:
	if phase != Phase.RHYTHM:
		return
	current_target_seconds = _target_for_beat(selected_rhythm, beat_index)
	if _timing_lane.size.x <= 0.0:
		return
	var max_time := current_target_seconds + _late_tolerance()
	var target_x := _timing_lane.size.x * current_target_seconds / max_time
	_target_marker.position = Vector2(target_x - _target_marker.size.x * 0.5, 2.0)
	var needle_x := _timing_lane.size.x * clampf(_beat_elapsed / max_time, 0.0, 1.0)
	_needle.position = Vector2(needle_x - _needle.size.x * 0.5, 0.0)
	_needle.color = NEEDLE_READY_COLOR if _beat_elapsed >= current_target_seconds - _early_tolerance() else NEEDLE_IDLE_COLOR

func _update_view(status_override := "") -> void:
	if phase == Phase.CLOSED:
		return
	var required := get_required_beats()
	_session_label.text = "无名口诀 · 练习 %d/4 · 本次 %d 拍" % [session_index + 1, required]
	_choice_row.visible = phase in [Phase.CHOOSING, Phase.FAILED]
	_retry_button.visible = phase == Phase.FAILED
	_rhythm_view.visible = phase == Phase.RHYTHM
	_recorded_button.visible = phase == Phase.RECORDED
	_cancel_button.visible = phase in [Phase.CHOOSING, Phase.RHYTHM, Phase.FAILED]
	_steady_button.disabled = phase == Phase.WAITING_FOR_HOST or phase == Phase.RECORDED
	_alternating_button.disabled = _steady_button.disabled
	if phase == Phase.CHOOSING:
		_status_label.text = "匀息容错 ±0.23 秒；缓急交替更快、容错 ±0.17 秒。\n金色稳拍 ±0.06 秒是可选挑战，不影响进度。按 1/2 选择。"
	elif phase == Phase.RHYTHM:
		var rhythm_copy := "匀息" if selected_rhythm == &"steady" else "缓急"
		_status_label.text = "%s · 第 %d/%d 拍：看橙色刻度，游标接近时按 Space。" % [rhythm_copy, beat_index + 1, required]
		_beat_label.text = "游标沿灰线前进；对准橙色刻度时按 Space。"
	elif phase == Phase.FAILED:
		_status_label.text = status_override if not status_override.is_empty() else "节奏未合；本次不计进度。可重试或换一种节奏。"
	elif phase == Phase.WAITING_FOR_HOST:
		_status_label.text = status_override if not status_override.is_empty() else _attempt_precision_copy("等待课堂确认；Host 确认后才会增加练习进度。")
	elif phase == Phase.RECORDED:
		_status_label.text = status_override if not status_override.is_empty() else _attempt_precision_copy(
			"课堂已记录练习进度 %d/4。按 Enter 返回。" % _current_host_count)
	for index in range(_indicators.size()):
		var active := index < required
		_indicators[index].visible = active
		_indicators[index].text = "●" if index < beat_index else "○"
		var color := Color("#9caeb3")
		if index < beat_index:
			color = NEEDLE_PRECISION_COLOR if _beat_precision[index] else Color("#8be0ba")
		if index == beat_index and phase == Phase.RHYTHM:
			color = EARLY_LANE_COLOR
		_indicators[index].add_theme_color_override("font_color", color)
	if phase != Phase.RHYTHM:
		_needle.color = NEEDLE_HIT_COLOR if phase in [Phase.WAITING_FOR_HOST, Phase.RECORDED] else NEEDLE_IDLE_COLOR
