extends Node
var passed := 0
var failed := 0
func check(label: String, value: bool) -> void:
	if value: passed += 1
	else:
		failed += 1
		push_error("TYPE_GAMEPLAY_FAIL " + label)
func _ready() -> void:
	call_deferred("_run")
func _run() -> void:
	SaveFileManager.test_save_file_path = "user://type-practice.tres"
	DataManager.reset_file_data()
	var original := FRMPracticeSession.new()
	check("original parameters preserved", original.profile.breath_count == 3 and original.profile.beat_timeout == 1.15)
	check("original begins", original.begin())
	original.record_breath(true)
	original.record_breath(false)
	original.record_breath(true)
	check("finite phase completes with feedback", not original.active and original.hits == 2 and original.beat == 3)
	check("duplicate input ignored", not original.record_breath(true) and original.hits == 2)
	var station := (load("res://content/production/type-engine/practice-station.tscn") as PackedScene).instantiate() as FRMPracticeStation
	add_child(station)
	station.set_process(false)
	var intents: Array[String] = []
	station.event_requested.connect(func(id: String): intents.append(id))
	station.bind_read_model(func(_event: String, _flag: String): return false)
	check("second consumer distinct parameters", station.profile.breath_count == 2 and station.profile.beat_center == 0.8)
	(station.get_child(1) as Button).grab_focus()
	check("second consumer begins", station.begin())
	station._elapsed = station.profile.beat_center
	var breath_key := InputEventKey.new()
	breath_key.keycode = KEY_SPACE
	breath_key.physical_keycode = KEY_SPACE
	breath_key.pressed = true
	Input.parse_input_event(breath_key)
	Input.flush_buffered_events()
	await get_tree().process_frame
	breath_key = breath_key.duplicate()
	breath_key.pressed = false
	Input.parse_input_event(breath_key)
	Input.flush_buffered_events()
	await get_tree().process_frame
	breath_key = null
	check("Space reaches practice instead of restarting focused Start button", station.session.beat == 1 and station.session.hits == 1)
	station.begin()
	check("early request denied", not station.request_result())
	station.breath(true)
	station.breath(false)
	check("missing prerequisite denied", not station.request_result() and intents.is_empty())
	station.bind_read_model(func(event: String, flag: String): return event == "frm_event_qixuan_admission_trial" and flag == "frm.story.qixuan_named_disciple.placed")
	check("approved request dispatched once", station.request_result() and intents == ["frm_event_formula_assessment"])
	check("inflight duplicate denied", not station.request_result())
	check("request is not a Host receipt", DataManager.get_file_data().nps_activations.is_empty())
	Input.action_press("ui_accept")
	station.acknowledge_request()
	check("return cannot reuse held accept to replay", not station.request_result())
	Input.action_release("ui_accept")
	station._process(0.0)
	station.request_event = "unapproved_event"
	check("unapproved event denied", not station.request_result())
	station.session.cancel()
	check("cancel resets local feedback", station.session.beat == 0 and station.session.hits == 0 and not station.session.active)
	station.queue_free()
	await get_tree().process_frame
	SaveFileManager.test_save_file_path = ""
	print("TYPE_GAMEPLAY_COMPOSITION_RESULT passed=", passed, " failed=", failed)
	get_tree().quit(0 if failed == 0 else 1)
