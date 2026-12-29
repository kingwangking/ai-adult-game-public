extends Node

const AUDIO_EXIT_QUIESCENCE = preload("res://tests/support/audio_exit_quiescence.gd")
## Focused lifecycle/negative tests for the two source-grounded FRM performances.

var _passed := 0
var _failures: Array[String] = []
var _test_user_prefs: UserPrefs
var _saved_reduced_motion := false
var _has_saved_reduced_motion := false

func _ready() -> void:
	call_deferred("_run")

func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("FRM_NPS_PASS ", label)
	else:
		_failures.append(label)
		push_error("FRM_NPS_FAIL " + label)

func _run() -> void:
	var prefs: UserPrefs = Globals.user_prefs
	if prefs != null:
		_test_user_prefs = prefs
		_saved_reduced_motion = prefs.reduced_motion
		_has_saved_reduced_motion = true
		prefs.reduced_motion = false
	var previous_contrast := prefs.high_contrast_ui if prefs != null else false
	if prefs != null:
		prefs.high_contrast_ui = true
	var departure := await _make_stage(
		"res://scenes/nps/frm_departure_from_home.tscn", "frm_event_departure_from_home")
	if departure != null:
		_check("departure reads persisted high contrast during initial caption registration",
			bool(departure.get("_paper_high_contrast"))
			and (departure.get_node("Story") as Label).get_theme_color("font_color") == Color.WHITE
			and not (departure.get_node("Advance") as Button).has_theme_stylebox_override("normal"))
	if prefs != null:
		prefs.high_contrast_ui = previous_contrast
	if departure == null:
		_finish()
		return
	var departure_outcomes: Array[String] = []
	departure.presentation_finished.connect(func(outcome: String, _token: String) -> void:
		departure_outcomes.append(outcome))
	departure.play_stage()
	_check("departure stage enters normal play", departure.state == "playing")
	var ink_ui = load("res://scripts/ui/frm_ui_ink_trial.gd")
	var advance_button := departure.get_node("Advance") as Button
	departure.apply_accessibility_preferences(1.0, false)
	_check("departure reuses the verified paper kit only when its trial is enabled",
		(advance_button.get_theme_stylebox("normal") is StyleBoxTexture) == ink_ui.enabled())
	if ink_ui.enabled():
		_check("departure caption and live control labels use readable ink on paper",
			(departure.get_node("Story") as Label).get_theme_color("font_color") == ink_ui.INK
			and advance_button.get_theme_color("font_color") == ink_ui.INK)
		departure.apply_accessibility_preferences(1.4, true)
		_check("departure high contrast restores native dark controls and light captions",
			not advance_button.has_theme_stylebox_override("normal")
			and (departure.get_node("Story") as Label).get_theme_color("font_color") == Color.WHITE)
		departure.apply_accessibility_preferences(1.0, false)
		_check("departure paper controls restore after high contrast without advancing the story",
			advance_button.get_theme_stylebox("normal") is StyleBoxTexture and departure.get("_beat") == 0)
	var departure_story := departure.get_node("Story") as Label
	var departure_caption_motion := departure.get_node("SubtitleAnimationPlayer") as AnimationPlayer
	departure_caption_motion.advance(0.09)
	_check("departure subtitle enters through its stage-owned AnimationPlayer",
		departure_caption_motion.is_playing() and departure_story.modulate.a > 0.0 and departure_story.modulate.a < 1.0)
	_check("departure motif uses the existing Music bus", departure.get_node("ProceduralSound").stream is AudioStreamWAV
		and (departure.get_node("ProceduralSound") as AudioStreamPlayer).bus == "Music")
	_check("departure source text identifies age and household position", departure.get_node("Story").text.contains("十岁") and departure.get_node("Story").text.contains("第四"))
	departure.get_node("Inspect").emit_signal("pressed")
	_check("departure inspection changes local detail", departure.get_node("Detail").text.contains("父母") and departure.get_node("Detail").text.contains("幼妹"))
	var subtitle_alpha_before_pause := departure_story.modulate.a
	departure.pause_stage()
	for _frame in range(3):
		await get_tree().process_frame
	_check("departure pause freezes subtitle motion and pauses the motif",
		departure.state == "paused" and departure.get_node("ProceduralSound").stream_paused
		and is_equal_approx(departure_story.modulate.a, subtitle_alpha_before_pause))
	departure.resume_stage()
	departure_caption_motion.advance(0.2)
	_check("departure resume restores audio and the same readable subtitle",
		departure.state == "playing" and not departure.get_node("ProceduralSound").stream_paused
		and is_equal_approx(departure_story.modulate.a, 1.0))
	departure.get_node("Sound").emit_signal("pressed")
	_check("player can mute authored motif", departure.get_node("Sound").text == "声景：关" and departure.get_node("ProceduralSound").stream_paused)
	departure.get_node("Advance").emit_signal("pressed")
	_check("departure advances to firewood beat", departure.get("_beat") == 1 and departure.get_node("Story").text.contains("拾取柴薪"))
	departure.get_node("Advance").emit_signal("pressed")
	_check("departure reaches Qingniu handoff beat", departure.get("_beat") == 2 and departure.get_node("Story").text.contains("青牛镇"))
	departure.call("_process", 0.75)
	_check("leaving-home beat rolls the cart forward with local wheel motion",
		float(departure.get("_departure_elapsed")) > 0.0 and float(departure.call("_departure_cart_offset")) > 0.0)
	if OS.get_cmdline_user_args().has("--capture-opening-departure"):
		await _capture_opening_departure()
	departure.call("_process", 3.0)
	_check("departing cart remains within its illustration panel at the last frame",
		float(departure.call("_departure_cart_offset")) + 194.0 + 58.0 <= 290.0)
	departure.get_node("Advance").emit_signal("pressed")
	_check("departure completes through Stage signal", departure_outcomes == ["completed"])
	departure.cleanup_stage()
	_check("cleanup resets departure beat, detail, mute and audio pause for replay",
		departure.state == "detached" and int(departure.get("_beat")) == 0
		and is_zero_approx(float(departure.get("_departure_elapsed")))
		and str(departure.get_node("Detail").text).is_empty()
		and not (departure.get_node("ProceduralSound") as AudioStreamPlayer).playing
		and not (departure.get_node("ProceduralSound") as AudioStreamPlayer).stream_paused)
	departure.prepare({"event_id": "frm_event_departure_from_home", "token": "readonly:departure-replay"}, null, {})
	departure.play_stage()
	_check("same-instance read-only replay starts at the first departure cue",
		departure.state == "playing" and int(departure.get("_beat")) == 0
		and is_zero_approx(float(departure.get("_departure_elapsed")))
		and departure.get_node("Story").text.contains("十岁")
		and departure.get_node("Sound").text == "声景：开")
	departure.get_node("Sound").emit_signal("pressed")
	departure.skip_stage()
	departure.skip_stage()
	_check("replay skip stops muted audio and emits only one local outcome",
		departure_outcomes == ["completed", "skipped"] and departure.state == "skipped"
		and not (departure.get_node("ProceduralSound") as AudioStreamPlayer).playing
		and not (departure.get_node("ProceduralSound") as AudioStreamPlayer).stream_paused
		and not departure.visible and str(departure.get_node("Story").text).is_empty()
		and not departure_caption_motion.is_playing() and not departure_caption_motion.is_animation_active())
	departure.cleanup_stage()
	departure.queue_free()
	await get_tree().process_frame

	var fallback := await _make_stage(
		"res://scenes/nps/frm_departure_from_home.tscn", "frm_event_departure_from_home", 0)
	if fallback != null:
		fallback.play_stage()
		_check("invalid generated-audio configuration uses visible silent fallback", fallback.get_node("ProceduralSound").stream == null and fallback.get_node("SoundFallback").text.contains("静默演出"))
		_check("silent fallback keeps narrative action enabled", not fallback.get_node("Advance").disabled)
		var fallback_caption_motion := fallback.get_node("SubtitleAnimationPlayer") as AnimationPlayer
		var fallback_story := fallback.get_node("Story") as Label
		fallback_caption_motion.advance(0.08)
		_check("silent fallback still runs the accessible subtitle entrance", fallback_caption_motion.is_playing() and fallback_story.modulate.a > 0.0)
		fallback.pause_stage()
		var fallback_caption_alpha := fallback_story.modulate.a
		for _frame in range(2):
			await get_tree().process_frame
		_check("silent fallback pause freezes subtitle motion", is_equal_approx(fallback_story.modulate.a, fallback_caption_alpha))
		fallback.resume_stage()
		fallback_caption_motion.advance(0.2)
		_check("silent fallback resumes subtitle motion without a sound stream", is_equal_approx(fallback_story.modulate.a, 1.0))
		fallback.abort_stage()
		_check("fallback abort emits aborted without falsely completing", fallback.state == "aborted")
		fallback.queue_free()
		await get_tree().process_frame

	var mismatched := load("res://scenes/nps/frm_departure_from_home.tscn").instantiate() as NPSStage
	add_child(mismatched)
	var failures: Array[String] = []
	mismatched.stage_failed.connect(func(reason: String, _token: String) -> void: failures.append(reason))
	mismatched.prepare({"event_id": "not_frm_departure", "token": "negative:1"}, null, {})
	_check("wrong source event fails closed", failures == ["frm_event_mismatch"] and mismatched.state == "detached")
	mismatched.queue_free()
	await get_tree().process_frame

	var trial := await _make_stage(
		"res://scenes/nps/frm_qixuan_admission_trial.tscn", "frm_event_qixuan_admission_trial")
	if trial != null:
		var outcomes: Array[String] = []
		var trial_story := trial.get_node("Story") as Label
		var trial_detail := trial.get_node("Detail") as Label
		var trial_advance := trial.get_node("Advance") as Button
		var trial_skip_button := trial.get_node("Skip") as Button
		trial.apply_accessibility_preferences(1.0, false)
		_check("admission controls use the verified paper kit only when its trial is enabled",
			trial_advance.has_theme_stylebox_override("normal") == ink_ui.enabled()
			and trial_skip_button.has_theme_stylebox_override("normal") == ink_ui.enabled())
		if ink_ui.enabled():
			_check("admission captions and controls use readable ink on paper",
				trial_story.get_theme_color("font_color") == ink_ui.INK
				and trial_detail.get_theme_color("font_color") == ink_ui.INK
				and trial_advance.get_theme_color("font_color") == ink_ui.INK)
		trial.apply_accessibility_preferences(1.4, true)
		_check("admission high contrast restores native controls and light captions",
			not trial_advance.has_theme_stylebox_override("normal")
			and not trial_skip_button.has_theme_stylebox_override("normal")
			and trial_story.get_theme_color("font_color") == Color.WHITE
			and trial_detail.get_theme_color("font_color") == Color.WHITE)
		trial.apply_accessibility_preferences(1.0, false)
		_check("admission paper styling restores without advancing the story",
			trial_advance.has_theme_stylebox_override("normal") == ink_ui.enabled()
			and trial_skip_button.has_theme_stylebox_override("normal") == ink_ui.enabled()
			and trial_story.get_theme_color("font_color") == (ink_ui.INK if ink_ui.enabled() else Color("f4ead4"))
			and trial.get("_beat") == 0 and trial.get("_climb_steps") == 0)
		trial.presentation_finished.connect(func(outcome: String, _token: String) -> void: outcomes.append(outcome))
		trial.play_stage()
		trial.apply_accessibility_preferences(1.4, false)
		for beat_index in range(3):
			trial.set("_beat", beat_index)
			trial.call("_refresh")
			await get_tree().process_frame
			_check("admission story is fully visible at 140 percent on beat %d" % beat_index,
				trial_story.get_line_count() == trial_story.get_visible_line_count())
			trial.call("_inspect")
			await get_tree().process_frame
			_check("admission detail stays within its paper bounds at 140 percent on beat %d" % beat_index,
				trial_detail.get_line_count() == trial_detail.get_visible_line_count()
				and trial_detail.position.y >= 74.0
				and trial_detail.position.y + trial_detail.size.y <= 294.0)
			_check("admission story text ends before detail begins at 140 percent on beat %d" % beat_index,
				trial_story.position.y + trial_story.get_minimum_size().y <= trial_detail.position.y)
		trial.set("_beat", 1)
		trial.set("_detail", "韩立攀至崖侧时已力竭，值守师兄及时伸手扶住他；他仍未登顶。")
		trial.call("_refresh")
		await get_tree().process_frame
		_check("admission longest climb detail fits at 140 percent",
			trial_detail.get_line_count() == trial_detail.get_visible_line_count())
		trial.set("_beat", 0)
		trial.set("_detail", "")
		trial.call("_refresh")
		trial.apply_accessibility_preferences(1.0, false)
		_check("admission presentation begins at sourced arrival", trial.get_node("Story").text.contains("彩霞山"))
		trial.get_node("Advance").emit_signal("pressed")
		_check("trial enters CH0004 supervised climb", trial.get("_beat") == 1 and trial.get_node("Story").text.contains("限时到顶"))
		_check("cannot advance before operating the storyboard", trial.get_node("Advance").disabled)
		var phase_before_climb: float = trial.get("_climb_motion_phase")
		trial.get_node("Climb").emit_signal("pressed")
		_check("climb input starts an alternating grip animation", float(trial.get("_climb_motion_phase")) > phase_before_climb
			and float(trial.get("_climb_grip_flash")) > 0.0)
		if OS.get_cmdline_user_args().has("--capture-qixuan-climb"):
			await _capture_qixuan_climb()
		trial.pause_stage()
		var progress_when_paused: float = trial.get("_climb_progress")
		var phase_when_paused: float = trial.get("_climb_motion_phase")
		for _i in range(3):
			await get_tree().process_frame
		_check("paused rope and climber animation do not advance", is_equal_approx(trial.get("_climb_progress"), progress_when_paused)
			and is_equal_approx(trial.get("_climb_motion_phase"), phase_when_paused))
		trial.resume_stage()
		for _i in range(30):
			await get_tree().process_frame
		_check("rope and alternating climb pose animate after resume", trial.get("_climb_progress") > progress_when_paused
			and trial.get("_climb_motion_phase") > phase_when_paused)
		if OS.get_cmdline_user_args().has("--capture-qixuan-climb"):
			await get_tree().process_frame
			_save_trial_capture("qixuan-climb-grip")
		trial.get_node("Climb").emit_signal("pressed")
		trial.get_node("Climb").emit_signal("pressed")
		_check("three inputs complete only local partial climb", trial.get("_climb_steps") == 3 and trial.get("_climb_progress") < 0.5)
		_check("exhausted Han waits for the supervising catch before result", trial.get_node("Advance").disabled
			and trial.get_node("Detail").text.contains("力竭") and trial.get_node("Detail").text.contains("扶住"))
		trial.get_node("Advance").emit_signal("pressed")
		_check("rapid result input waits for the climb and supervising catch",
			trial.get("_beat") == 1 and trial.get_node("Advance").disabled)
		trial.call("_process", 1.0)
		trial.call("_process", 0.0)
		_check("supervising sleeve begins after Han reaches the rope endpoint",
			float(trial.get("_supervisor_catch_elapsed")) == 0.0
			and float(trial.call("_supervisor_catch_progress")) == 0.0)
		trial.call("_process", 0.35)
		_check("catch animation visibly reaches toward Han", float(trial.call("_supervisor_catch_progress")) > 0.2
			and float(trial.call("_supervisor_catch_progress")) < 1.0)
		var rescue_progress: float = trial.call("_supervisor_catch_progress")
		var rescue_camera_scale: float = trial.call("_rescue_camera_scale", rescue_progress)
		_check("camera gently pushes toward the rescue and settles at both ends",
			rescue_camera_scale > 1.0 and rescue_camera_scale <= 1.045
			and is_equal_approx(float(trial.call("_rescue_camera_scale", 0.0)), 1.0)
			and is_equal_approx(float(trial.call("_rescue_camera_scale", 1.0)), 1.0))
		if OS.get_cmdline_user_args().has("--capture-qixuan-climb"):
			await get_tree().process_frame
			_save_trial_capture("qixuan-supervisor-catch")
		trial.pause_stage()
		var catch_when_paused: float = trial.get("_supervisor_catch_elapsed")
		trial.call("_process", 0.2)
		for _i in range(3):
			await get_tree().process_frame
		_check("pause freezes the rescue reach", is_equal_approx(trial.get("_supervisor_catch_elapsed"), catch_when_paused))
		trial.resume_stage()
		trial.call("_process", 0.2)
		_check("rescue finishes before the fixed result becomes available",
			float(trial.call("_supervisor_catch_progress")) == 1.0 and not trial.get_node("Advance").disabled)
		trial.get_node("Advance").emit_signal("pressed")
		_check("story preserves missed cutoff and record-pupil result", trial.get("_beat") == 2 and trial.get_node("Story").text.contains("记名弟子"))
		trial.get_node("Inspect").emit_signal("pressed")
		_check("placement story and inspection preserve destination and disciple placement",
			trial.get_node("Story").text.contains("神手谷")
			and trial.get_node("Detail").text.contains("墨大夫门下")
			and trial.get_node("Detail").text.contains("记名弟子"))
		trial.get_node("Advance").emit_signal("pressed")
		_check("admission sequence completes", outcomes == ["completed"])
		trial.cleanup_stage()
		trial.queue_free()
		await get_tree().process_frame

	var replay := await _make_stage(
		"res://scenes/nps/frm_qixuan_admission_trial.tscn", "frm_event_qixuan_admission_trial")
	if replay != null:
		replay.play_stage()
		_check("new stage instance replays from arrival with no inherited climb", replay.get("_beat") == 0 and replay.get("_climb_steps") == 0)
		var replay_skip_button := replay.get_node_or_null("Skip") as Button
		_check("admission exposes a keyboard-focusable skip control",
			replay_skip_button != null and replay_skip_button.focus_mode != Control.FOCUS_NONE)
		if replay_skip_button != null:
			replay_skip_button.emit_signal("pressed")
		_check("admission skip control uses the existing Stage skip lifecycle", replay.state == "skipped")
		replay.cleanup_stage()
		replay.queue_free()
		await get_tree().process_frame

	var conductor_scene := load("res://scenes/nps/conductor.tscn") as PackedScene
	_check("existing NPSConductor scene loads", conductor_scene != null)
	if conductor_scene != null:
		var conductor := conductor_scene.instantiate() as NPSConductor
		add_child(conductor)
		await get_tree().process_frame
		var conductor_outcomes: Array[String] = []
		conductor.ended.connect(func(_event: String, outcome: String) -> void: conductor_outcomes.append(outcome))
		var departure_scene := load("res://scenes/nps/frm_departure_from_home.tscn") as PackedScene
		var departure_sequence: Array[PackedScene] = [departure_scene]
		_check("departure Stage starts through existing conductor", conductor.start_presentation("frm_event_departure_from_home", departure_sequence))
		_check("conductor supplies the stable source event ID", conductor.active and conductor.current.state == "playing")
		conductor.abort_all()
		for _i in range(3):
			await get_tree().process_frame
		_check("conductor abort restores the caller pause state", conductor_outcomes == ["aborted"] and not get_tree().paused and not conductor.active)
		var trial_scene := load("res://scenes/nps/frm_qixuan_admission_trial.tscn") as PackedScene
		var trial_sequence: Array[PackedScene] = [trial_scene]
		_check("admission Stage starts through existing conductor", conductor.start_presentation("frm_event_qixuan_admission_trial", trial_sequence))
		_check("conductor mounted the trial storyboard", conductor.current != null and conductor.current.get_node("Climb") != null)
		conductor.skip_all()
		for _i in range(3):
			await get_tree().process_frame
		_check("conductor skip follows normal Stage outcome and restores world", conductor_outcomes == ["aborted", "skipped"] and not get_tree().paused and not conductor.active)
		conductor.queue_free()
		await get_tree().process_frame

	_finish()

func _make_stage(path: String, event_id: String, sample_rate: int = -1) -> NPSStage:
	var packed := load(path) as PackedScene
	_check("stage scene loads: " + path.get_file(), packed != null)
	if packed == null:
		return null
	var instance := packed.instantiate() as NPSStage
	_check("loaded scene implements NPSStage: " + path.get_file(), instance != null)
	if instance == null:
		return null
	if sample_rate >= 0:
		instance.set("motif_sample_rate", sample_rate)
	add_child(instance)
	instance.prepare({"event_id": event_id, "token": "test:%s" % event_id}, null, {})
	await get_tree().process_frame
	_check("stage prepares: " + event_id, instance.state == "ready")
	return instance

func _finish() -> void:
	_restore_reduced_motion_preference()
	await AUDIO_EXIT_QUIESCENCE.stop_and_drain(get_tree())
	print("FRM_NPS_RESULT passed=", _passed, " failed=", _failures.size())
	get_tree().quit(0 if _failures.is_empty() else 2)

func _exit_tree() -> void:
	_restore_reduced_motion_preference()

func _restore_reduced_motion_preference() -> void:
	if not _has_saved_reduced_motion:
		return
	if is_instance_valid(_test_user_prefs):
		_test_user_prefs.reduced_motion = _saved_reduced_motion
	_test_user_prefs = null
	_has_saved_reduced_motion = false

func _capture_opening_departure() -> void:
	await get_tree().create_timer(0.95).timeout
	await get_tree().process_frame
	_save_departure_capture("departure-cart-midway")
	await get_tree().create_timer(1.7).timeout
	await get_tree().process_frame
	_save_departure_capture("departure-cart-away")
	print("FRM_NPS_DEPARTURE_VISUAL_CAPTURE user_data=%s" % OS.get_user_data_dir())

func _save_departure_capture(file_stem: String) -> void:
	var directory := OS.get_user_data_dir().path_join("r2r-opening-departure")
	var mkdir_result := DirAccess.make_dir_recursive_absolute(directory)
	if mkdir_result != OK and mkdir_result != ERR_ALREADY_EXISTS:
		push_error("Cannot create opening departure capture directory: %s" % directory)
		return
	var image := get_viewport().get_texture().get_image()
	if image.is_empty():
		push_error("Opening departure viewport capture is empty: %s" % file_stem)
		return
	var output_path := directory.path_join("%s.png" % file_stem)
	var save_result := image.save_png(output_path)
	if save_result != OK:
		push_error("Cannot save opening departure capture: %s" % output_path)
	else:
		print("FRM_NPS_DEPARTURE_CAPTURE_SAVED %s size=%s" % [output_path, image.get_size()])

func _capture_qixuan_climb() -> void:
	await get_tree().create_timer(0.12).timeout
	await get_tree().process_frame
	_save_trial_capture("qixuan-climb-midway")
	print("FRM_NPS_TRIAL_VISUAL_CAPTURE user_data=%s" % OS.get_user_data_dir())

func _save_trial_capture(file_stem: String) -> void:
	var directory := OS.get_user_data_dir().path_join("r2r-qixuan-admission")
	var mkdir_result := DirAccess.make_dir_recursive_absolute(directory)
	if mkdir_result != OK and mkdir_result != ERR_ALREADY_EXISTS:
		push_error("Cannot create Qixuan admission capture directory: %s" % directory)
		return
	var image := get_viewport().get_texture().get_image()
	if image.is_empty():
		push_error("Qixuan admission viewport capture is empty: %s" % file_stem)
		return
	var output_path := directory.path_join("%s.png" % file_stem)
	var save_result := image.save_png(output_path)
	if save_result != OK:
		push_error("Cannot save Qixuan admission capture: %s" % output_path)
	else:
		print("FRM_NPS_TRIAL_CAPTURE_SAVED %s size=%s" % [output_path, image.get_size()])
