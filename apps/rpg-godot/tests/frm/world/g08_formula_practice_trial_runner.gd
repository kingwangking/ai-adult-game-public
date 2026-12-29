extends Node

const TRIAL_SCENE := preload("res://scenes/g08/g08_formula_practice_trial.tscn")

var passed := 0
var failed: Array[String] = []
var completed_attempts: Array[Dictionary] = []
var failed_attempts: Array[StringName] = []
var cancelled_sessions: Array[int] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func _run() -> void:
	var trial := TRIAL_SCENE.instantiate() as G08FormulaPracticeTrial
	add_child(trial)
	await get_tree().process_frame
	trial.session_completed.connect(func(index: int, rhythm: StringName, offsets: PackedFloat32Array) -> void:
		completed_attempts.append({"index": index, "rhythm": rhythm, "offsets": offsets.duplicate()}))
	trial.session_failed.connect(func(_index: int, _rhythm: StringName, reason: StringName) -> void:
		failed_attempts.append(reason))
	trial.session_cancelled.connect(func(index: int) -> void: cancelled_sessions.append(index))

	check("trial opens for the Host's first outstanding session", trial.begin(0)
		and trial.phase == G08FormulaPracticeTrial.Phase.CHOOSING
		and (trial.get_node("Overlay") as Control).visible)
	var status_label := trial.get_node("Overlay/Card/Content/StatusLabel") as Label
	check("rhythm choice explains timing risk and the optional precision target",
		status_label.text.contains("±0.23 秒") and status_label.text.contains("±0.17 秒")
		and status_label.text.contains("±0.06 秒") and status_label.text.contains("不影响进度"))
	check("duplicate interaction cannot start a second active trial", not trial.begin(0))
	trial._input(_key(KEY_1))
	check("player can choose the forgiving even rhythm with key 1", trial.phase == G08FormulaPracticeTrial.Phase.RHYTHM
		and trial.selected_rhythm == &"steady" and trial.get_required_beats() == 3)
	trial._process(0.03)
	trial._input(_key(KEY_SPACE))
	check("an early pulse gives clear failure without emitting session completion", trial.phase == G08FormulaPracticeTrial.Phase.FAILED
		and failed_attempts == [&"early"] and completed_attempts.is_empty())
	trial._input(_key(KEY_2))
	check("a failed attempt can switch to the alternating rhythm", trial.phase == G08FormulaPracticeTrial.Phase.RHYTHM
		and trial.selected_rhythm == &"alternating" and trial.attempt_number == 2)
	_complete_beats(trial)
	check("three correctly timed pulses emit one successful practice attempt", trial.phase == G08FormulaPracticeTrial.Phase.WAITING_FOR_HOST
		and completed_attempts.size() == 1 and completed_attempts[0].get("index") == 0
		and completed_attempts[0].get("rhythm") == &"alternating"
		and (completed_attempts[0].get("offsets") as PackedFloat32Array).size() == 3)
	var first_indicator_color: Color = trial._indicators[0].get_theme_color("font_color")
	check("precise pulses receive a gold 3/3 mastery readout while Host confirmation remains pending",
		status_label.text.contains("稳拍 3/3")
		and first_indicator_color.is_equal_approx(G08FormulaPracticeTrial.NEEDLE_PRECISION_COLOR))
	trial._input(_key(KEY_SPACE))
	check("extra input cannot double-complete while awaiting Host confirmation", completed_attempts.size() == 1)
	var host_sessions := 0
	check("component success alone leaves Host progression unchanged", host_sessions == 0
		and not trial.resolve_host_result(0, false, host_sessions) and host_sessions == 0
		and trial.phase == G08FormulaPracticeTrial.Phase.FAILED
		and status_label.text.contains("课堂未记录") and status_label.text.contains("稳拍 3/3"))
	trial._input(_key(KEY_R))
	_complete_beats(trial)
	host_sessions = 1
	check("retry succeeds and Host confirms exactly one session", trial.resolve_host_result(0, true, host_sessions)
		and trial.phase == G08FormulaPracticeTrial.Phase.RECORDED
		and status_label.text.contains("课堂已记录练习进度 1/4")
		and status_label.text.contains("稳拍 3/3"))
	trial._input(_key(KEY_ENTER))
	check("Host-recorded result can close before the next E practice", trial.phase == G08FormulaPracticeTrial.Phase.CLOSED)

	check("second Host session advances to a four-beat practice", trial.begin(host_sessions)
		and trial.get_required_beats() == 4)
	trial._input(_key(KEY_1))
	trial._process(trial.current_target_seconds + trial._late_tolerance() + 0.03)
	check("a missed late pulse fails instead of counting", trial.phase == G08FormulaPracticeTrial.Phase.FAILED
		and completed_attempts.size() == 2 and failed_attempts.back() == &"late")
	trial._input(_key(KEY_R))
	_complete_beats_with_offset(trial, 0.10)
	host_sessions = 2
	check("retry completes the second session and waits for Host confirmation", trial.phase == G08FormulaPracticeTrial.Phase.WAITING_FOR_HOST
		and trial.resolve_host_result(1, true, host_sessions) and trial.phase == G08FormulaPracticeTrial.Phase.RECORDED
		and status_label.text.contains("稳拍 0/4"))
	trial._input(_key(KEY_ENTER))

	check("third Host session advances to a five-beat practice", trial.begin(host_sessions)
		and trial.get_required_beats() == 5)
	trial._input(_key(KEY_ESCAPE))
	check("cancelling a session leaves Host progress alone", trial.phase == G08FormulaPracticeTrial.Phase.CLOSED
		and cancelled_sessions == [2] and host_sessions == 2)
	check("third session can be reopened from the same authoritative count", trial.begin(host_sessions))
	trial._input(_key(KEY_2))
	_complete_beats(trial)
	check("five-beat success does not claim a Host write", trial.phase == G08FormulaPracticeTrial.Phase.WAITING_FOR_HOST
		and completed_attempts.size() == 4)
	check("rejected Host confirmation keeps progress at two", not trial.resolve_host_result(2, false, host_sessions)
		and trial.phase == G08FormulaPracticeTrial.Phase.FAILED and host_sessions == 2)
	trial._input(_key(KEY_R))
	_complete_beats(trial)
	host_sessions = 3
	check("a Host-accepted retry records the third session", trial.resolve_host_result(2, true, host_sessions)
		and trial.phase == G08FormulaPracticeTrial.Phase.RECORDED)
	trial._input(_key(KEY_ENTER))

	check("fourth Host session advances to a six-beat practice", trial.begin(host_sessions)
		and trial.get_required_beats() == 6)
	trial._input(_key(KEY_1))
	_complete_beats(trial)
	host_sessions = 4
	check("all four sessions require Host confirmation and then stop", trial.resolve_host_result(3, true, host_sessions)
		and trial.phase == G08FormulaPracticeTrial.Phase.RECORDED and host_sessions == 4
		and not trial.begin(host_sessions))
	check("successful choices include both available rhythms", completed_attempts.any(func(entry: Dictionary) -> bool: return entry.get("rhythm") == &"steady")
		and completed_attempts.any(func(entry: Dictionary) -> bool: return entry.get("rhythm") == &"alternating"))
	trial._input(_joy(JOY_BUTTON_A))
	check("controller accept closes a Host-recorded session", trial.phase == G08FormulaPracticeTrial.Phase.CLOSED)
	check("controller can reopen an outstanding practice", trial.begin(0))
	trial._input(_joy(JOY_BUTTON_A))
	check("controller accept chooses the focused rhythm", trial.phase == G08FormulaPracticeTrial.Phase.RHYTHM)
	trial._input(_joy(JOY_BUTTON_B))
	check("controller cancel returns to the Valley without progress", trial.phase == G08FormulaPracticeTrial.Phase.CLOSED
		and cancelled_sessions.back() == 0)
	trial.queue_free()
	await get_tree().process_frame
	_finish()

func _complete_beats(trial: G08FormulaPracticeTrial) -> void:
	for _beat in range(trial.get_required_beats()):
		if trial.phase != G08FormulaPracticeTrial.Phase.RHYTHM:
			return
		trial._process(trial.current_target_seconds)
		trial._input(_key(KEY_SPACE))

func _complete_beats_with_offset(trial: G08FormulaPracticeTrial, offset_seconds: float) -> void:
	for _beat in range(trial.get_required_beats()):
		if trial.phase != G08FormulaPracticeTrial.Phase.RHYTHM:
			return
		trial._process(trial.current_target_seconds + offset_seconds)
		trial._input(_key(KEY_SPACE))

func _key(code: int) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	return event

func _joy(button_index: int) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = button_index
	event.pressed = true
	return event

func check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("G08_FORMULA_TRIAL_PASS " + label)
	else:
		failed.append(label)
		push_error("G08_FORMULA_TRIAL_FAIL " + label)

func _finish() -> void:
	print("G08_FORMULA_TRIAL_RESULT passed=%d failed=%d" % [passed, failed.size()])
	for label in failed:
		print("G08_FORMULA_TRIAL_FAILURE " + label)
	get_tree().quit(1 if not failed.is_empty() else 0)
