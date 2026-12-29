extends Node
## Exercises actual Theora playback, pause/resume, natural completion and failures.
## `mode=manual` opens a technical GUI inspection loop and never emits the automated PASS marker.

const VIDEO_SCENE_PATH := "res://scenes/nps/video_stage.tscn"
const FIXTURE_PATH := "res://tests/fixtures/gv001/program-test.ogv"
const VIDEO_MEDIA_SCRIPT = preload("res://scripts/nps/video_stage_media.gd")
const MANUAL_CLASSIFICATION := "MANUAL_TECHNICAL_NOT_AUTOPASS"
const MANUAL_DIAGNOSTIC_INTERVAL_SECONDS := 1.0

var _passed := 0
var _failures: Array[String] = []
var _saved_reduced_motion := false
var _has_saved_preferences := false
var _manual_mode := false
var _manual_shutdown := false
var _manual_stage: NPSVideoStage
var _manual_media: NPSVideoStageMedia
var _manual_status_label: Label
var _manual_reduced_motion_toggle: CheckButton
var _manual_replay_button: Button
var _manual_elapsed := 0.0
var _manual_diagnostic_elapsed := 0.0
var _manual_max_stream_position := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_manual_mode = OS.get_cmdline_user_args().has("mode=manual")
	if _manual_mode:
		var main_window := get_tree().root
		if not main_window.close_requested.is_connected(_on_manual_window_close_requested):
			main_window.close_requested.connect(_on_manual_window_close_requested)
		call_deferred("_run_manual")
	else:
		call_deferred("_run")

func _process(delta: float) -> void:
	if not _manual_mode or not is_instance_valid(_manual_stage):
		return
	_manual_elapsed += maxf(delta, 0.0)
	_manual_diagnostic_elapsed += maxf(delta, 0.0)
	if is_instance_valid(_manual_stage.video_player):
		_manual_max_stream_position = maxf(_manual_max_stream_position, _manual_stage.video_player.stream_position)
	if _manual_diagnostic_elapsed >= MANUAL_DIAGNOSTIC_INTERVAL_SECONDS:
		_manual_diagnostic_elapsed = fmod(_manual_diagnostic_elapsed, MANUAL_DIAGNOSTIC_INTERVAL_SECONDS)
		_emit_manual_diagnostic()

func _input(event: InputEvent) -> void:
	if not _manual_mode or _manual_shutdown or not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if key_event.pressed and not key_event.echo and key_event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_exit_manual_mode("escape")

func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("GV001_VIDEO_PASS ", label)
	else:
		_failures.append(label)
		push_error("GV001_VIDEO_FAIL " + label)

func _run() -> void:
	if Globals.user_prefs != null:
		_saved_reduced_motion = Globals.user_prefs.reduced_motion
		_has_saved_preferences = true
		Globals.user_prefs.reduced_motion = false
	var fixture_stream := ResourceLoader.load(FIXTURE_PATH) as VideoStream
	_check("synthetic Ogg Theora/Vorbis fixture loads as a VideoStream", fixture_stream != null)
	if fixture_stream == null:
		_finish()
		return

	var fixture_sha := FileAccess.get_sha256(FIXTURE_PATH)
	var media := _make_media(fixture_stream, FIXTURE_PATH, fixture_sha)
	var stage := _new_stage("video:playback")
	if stage == null:
		_finish()
		return
	var ready_tokens: Array[String] = []
	var failed_reasons: Array[String] = []
	var outcomes: Array[String] = []
	stage.ready_for_play.connect(func(value: String) -> void: ready_tokens.append(value))
	stage.stage_failed.connect(func(reason: String, _value: String) -> void: failed_reasons.append(reason))
	stage.presentation_finished.connect(func(outcome: String, _value: String) -> void: outcomes.append(outcome))
	stage.prepare({"token": "video:playback"}, media, {})
	await get_tree().process_frame
	_check("valid resource becomes ready with its request token", ready_tokens == ["video:playback"] and stage.state == "ready")
	_check("caption and audio controls are populated from the resource", stage.caption_label.text == media.caption and stage.video_player.bus == &"Master")
	stage.apply_accessibility_preferences(1.4, true)
	_check("video captions honor large-text and high-contrast preferences", stage.caption_label.get_theme_font_size("font_size") == 25 and stage.caption_label.get_theme_color("font_color") == Color.WHITE)
	stage.apply_accessibility_preferences(1.0, false)
	stage.mute_button.emit_signal("pressed")
	_check("mute control sets the native video audio gain to zero", is_zero_approx(stage.video_player.volume) and stage.mute_button.text == "开启声音")
	stage.mute_button.emit_signal("pressed")
	_check("audio can be restored without restarting video", is_equal_approx(stage.video_player.volume, 1.0))
	stage.play_stage()
	await get_tree().create_timer(0.45).timeout
	var first_position := stage.video_player.stream_position
	_check("native VideoStreamPlayer is playing and advances beyond its first frame", stage.video_player.is_playing() and first_position > 0.15)
	stage.call("_continue_playback")
	_check("Continue cannot report completion while normal video is still playing", outcomes.is_empty() and stage.state == "playing")
	stage.pause_stage()
	var paused_position := stage.video_player.stream_position
	await get_tree().create_timer(0.4).timeout
	_check("pause freezes native video time", stage.state == "paused" and stage.video_player.paused and absf(stage.video_player.stream_position - paused_position) < 0.04)
	stage.resume_stage()
	await get_tree().create_timer(0.45).timeout
	_check("resume continues from the paused position", stage.state == "playing" and not stage.video_player.paused and stage.video_player.stream_position > paused_position + 0.15)
	var deadline := Time.get_ticks_msec() + 6000
	while outcomes.is_empty() and failed_reasons.is_empty() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	if outcomes.is_empty() or not failed_reasons.is_empty():
		print("GV001_VIDEO_DIAG state=%s position=%.3f playing=%s paused=%s outcomes=%s failures=%s duration=%.3f" % [stage.state, stage.video_player.stream_position, stage.video_player.is_playing(), stage.video_player.paused, outcomes, failed_reasons, media.expected_duration_seconds])
	_check("natural stream completion emits exactly one completed outcome", outcomes == ["completed"] and failed_reasons.is_empty() and stage.state == "completed")
	_check("completed playback stops its decoder", not stage.video_player.is_playing())
	stage.cleanup_stage()
	_check("cleanup is idempotent and releases the active stream", stage.state == "detached" and stage.video_player.stream == null)
	stage.cleanup_stage()
	stage.queue_free()
	await get_tree().process_frame

	await _test_abort_and_skip(media)
	await _test_source_path(media)
	await _test_reduced_motion(media)
	await _test_pause_reduced_motion_transition(media)
	await _test_invalid_media(media)
	await _test_corrupt_file()
	_finish()

func _run_manual() -> void:
	if Globals.user_prefs != null:
		_saved_reduced_motion = Globals.user_prefs.reduced_motion
		_has_saved_preferences = true
		# This runner changes only the in-memory value, so the manual inspection
		# opens in normal playback and never writes the user's preference file.
		Globals.user_prefs.reduced_motion = false
	var fixture_stream := ResourceLoader.load(FIXTURE_PATH) as VideoStream
	if fixture_stream == null:
		print("GV001_VIDEO_MANUAL mode=manual classification=%s status=PREREQUISITE_FAILED reason=fixture_missing autopass=false" % MANUAL_CLASSIFICATION)
		_restore_reduced_motion_preference()
		get_tree().quit(2)
		return
	var fixture_sha := FileAccess.get_sha256(FIXTURE_PATH)
	_manual_media = _make_media(fixture_stream, FIXTURE_PATH, fixture_sha)
	var stage_ready := await _create_manual_stage()
	if not stage_ready:
		print("GV001_VIDEO_MANUAL mode=manual classification=%s status=PREREQUISITE_FAILED reason=stage_prepare_failed autopass=false" % MANUAL_CLASSIFICATION)
		_restore_reduced_motion_preference()
		get_tree().quit(2)
		return
	_build_manual_overlay()
	_manual_stage.playback_button.focus_mode = Control.FOCUS_ALL
	_manual_stage.continue_button.focus_mode = Control.FOCUS_ALL
	_manual_stage.skip_button.focus_mode = Control.FOCUS_ALL
	_manual_stage.mute_button.focus_mode = Control.FOCUS_ALL
	_configure_manual_focus_order(false, true)
	_manual_stage.playback_button.grab_focus()
	_manual_stage.play_stage()
	_set_manual_status("正常播放已开始。请用 Stage 底部按钮或 Tab/Enter/Space 检查暂停、继续、静音和跳过。")
	print("GV001_VIDEO_MANUAL mode=manual classification=%s status=OPEN autopass=false fixture=%s sha256=%s expected_duration=%.2fs controls=mouse+keyboard_focus+window_close" % [MANUAL_CLASSIFICATION, FIXTURE_PATH, fixture_sha, _manual_media.expected_duration_seconds])
	_emit_manual_diagnostic()

func _create_manual_stage() -> bool:
	var packed := ResourceLoader.load(VIDEO_SCENE_PATH) as PackedScene
	if packed == null:
		return false
	var stage := packed.instantiate() as NPSVideoStage
	if stage == null:
		return false
	stage.name = "VideoStageManualInspection"
	_manual_stage = stage
	_manual_max_stream_position = 0.0
	add_child(stage)
	stage.presentation_finished.connect(func(outcome: String, token_value: String) -> void:
		if stage != _manual_stage or _manual_shutdown:
			return
		var reason := "reduced_motion_continue" if _manual_reduced_motion_toggle != null and _manual_reduced_motion_toggle.button_pressed else "stage_outcome"
		var max_position := _manual_max_stream_position
		if is_instance_valid(stage.video_player):
			max_position = maxf(max_position, stage.video_player.stream_position)
		var message := ""
		if reason == "reduced_motion_continue":
			message = "低动态替代已继续退出。可重播检查。"
		elif outcome == "completed":
			message = "自然播放完成。结果保留在屏幕上；可重播或关闭窗口。"
		else:
			message = "Stage 以 %s 结束。可重播继续检查。" % outcome
		_set_manual_status(message)
		# Keep keyboard users on a live toolbar control after the Stage disables
		# its own buttons, so replay remains immediately reachable.
		call_deferred("_configure_manual_focus_order", true, false)
		print("GV001_VIDEO_MANUAL_EVENT action=%s outcome=%s token=%s last_stream_position=%.3f state=%s" % [reason, outcome, token_value, max_position, stage.state])
	)
	stage.stage_failed.connect(func(reason: String, token_value: String) -> void:
		if stage != _manual_stage or _manual_shutdown:
			return
		_set_manual_status("播放失败：%s。已显示资源 fallback 文案；可重播或关闭窗口。" % reason)
		call_deferred("_configure_manual_focus_order", true, false)
		print("GV001_VIDEO_MANUAL_EVENT action=decoder_failure reason=%s token=%s state=%s fallback_visible=%s" % [reason, token_value, stage.state, stage.fallback_label.is_visible_in_tree()])
	)
	stage.prepare({"token": "video:manual:%d" % Time.get_ticks_msec()}, _manual_media, {})
	await get_tree().process_frame
	return stage.state == "ready"

func _build_manual_overlay() -> void:
	var panel := PanelContainer.new()
	panel.name = "ManualTechnicalInspection"
	# Replayed stages are appended later; keep the manual controls above their video.
	panel.z_index = 100
	panel.position = Vector2(12, 12)
	panel.size = Vector2(616, 150)
	panel.custom_minimum_size = panel.size
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.025, 0.035, 0.055, 0.88)
	panel_style.border_color = Color(0.78, 0.69, 0.49, 0.92)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(5)
	panel_style.content_margin_left = 9.0
	panel_style.content_margin_right = 9.0
	panel_style.content_margin_top = 6.0
	panel_style.content_margin_bottom = 6.0
	panel.add_theme_stylebox_override("panel", panel_style)
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3)
	panel.add_child(column)
	var heading := Label.new()
	heading.text = "GV-001 视频 Stage 技术手验 · MANUAL TECHNICAL · NOT_AUTOPASS"
	heading.add_theme_font_size_override("font_size", 15)
	column.add_child(heading)
	var instructions := Label.new()
	instructions.text = "测试：暂停/继续 → 静音/恢复 → 勾选低动态并确认静态字幕可读，再关闭低动态；重播后可等待自然结束或按跳过。Stage 底部控件支持鼠标与 Tab/Shift+Tab + Enter/Space；Esc 或窗口关闭退出。"
	instructions.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	instructions.custom_minimum_size = Vector2(590, 40)
	column.add_child(instructions)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	column.add_child(actions)
	_manual_reduced_motion_toggle = CheckButton.new()
	_manual_reduced_motion_toggle.text = "低动态（切换静态字幕）"
	_manual_reduced_motion_toggle.focus_mode = Control.FOCUS_ALL
	_manual_reduced_motion_toggle.toggled.connect(_on_manual_reduced_motion_toggled)
	actions.add_child(_manual_reduced_motion_toggle)
	_manual_replay_button = Button.new()
	_manual_replay_button.text = "重播"
	_manual_replay_button.focus_mode = Control.FOCUS_ALL
	_manual_replay_button.pressed.connect(_restart_manual_stage)
	actions.add_child(_manual_replay_button)
	_manual_status_label = Label.new()
	_manual_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_manual_status_label.text = "等待 Stage 启动。"
	column.add_child(_manual_status_label)

func _configure_manual_focus_order(focus_replay: bool = false, focus_playback: bool = false) -> void:
	if not is_instance_valid(_manual_reduced_motion_toggle) or not is_instance_valid(_manual_replay_button):
		return
	var candidates: Array[BaseButton] = []
	candidates.append(_manual_reduced_motion_toggle)
	if is_instance_valid(_manual_stage):
		candidates.append(_manual_stage.playback_button)
		candidates.append(_manual_stage.continue_button)
		candidates.append(_manual_stage.skip_button)
		candidates.append(_manual_stage.mute_button)
	candidates.append(_manual_replay_button)
	var controls: Array[BaseButton] = []
	for button in candidates:
		if not is_instance_valid(button) or not button.is_visible_in_tree() or button.disabled:
			continue
		if button.focus_mode == Control.FOCUS_NONE:
			continue
		controls.append(button)
	if controls.is_empty():
		return
	# Stage and toolbar controls are under separate root Controls. Explicit next
	# and previous links make Tab and Shift+Tab cross that boundary predictably.
	for index in range(controls.size()):
		var current := controls[index]
		var next := controls[(index + 1) % controls.size()]
		var previous := controls[(index + controls.size() - 1) % controls.size()]
		current.focus_next = current.get_path_to(next)
		current.focus_previous = current.get_path_to(previous)
	if focus_replay and controls.has(_manual_replay_button):
		_manual_replay_button.grab_focus()
		return
	if focus_playback and is_instance_valid(_manual_stage) and controls.has(_manual_stage.playback_button):
		_manual_stage.playback_button.grab_focus()
		return
	var focus_owner := get_viewport().gui_get_focus_owner()
	if focus_owner is BaseButton and controls.has(focus_owner as BaseButton):
		return
	controls[0].grab_focus()

func _on_manual_reduced_motion_toggled(enabled: bool) -> void:
	if Globals.user_prefs != null:
		Globals.user_prefs.reduced_motion = enabled
	if is_instance_valid(_manual_stage):
		_manual_stage.apply_presentation_preferences(enabled)
	_configure_manual_focus_order()
	var detail := "静态替代已显示；请检查文案可读，并用 Stage 的继续按钮退出。" if enabled else "低动态已关闭；活动演出从稳定起点播放。"
	_set_manual_status(detail)
	print("GV001_VIDEO_MANUAL_EVENT action=reduced_motion enabled=%s state=%s fallback_visible=%s fallback_text=%s" % [enabled, _manual_stage.state if is_instance_valid(_manual_stage) else "none", _manual_stage.fallback_label.is_visible_in_tree() if is_instance_valid(_manual_stage.fallback_label) else false, _manual_stage.fallback_label.text if is_instance_valid(_manual_stage.fallback_label) else ""])

func _restart_manual_stage() -> void:
	if _manual_shutdown:
		return
	if is_instance_valid(_manual_stage):
		_manual_stage.cleanup_stage()
		_manual_stage.queue_free()
		_manual_stage = null
	await get_tree().process_frame
	var stage_ready := await _create_manual_stage()
	if not stage_ready:
		_set_manual_status("重播准备失败；查看日志并关闭窗口。")
		print("GV001_VIDEO_MANUAL_EVENT action=replay status=FAILED")
		return
	_manual_stage.playback_button.focus_mode = Control.FOCUS_ALL
	_manual_stage.continue_button.focus_mode = Control.FOCUS_ALL
	_manual_stage.skip_button.focus_mode = Control.FOCUS_ALL
	_manual_stage.mute_button.focus_mode = Control.FOCUS_ALL
	_configure_manual_focus_order(false, true)
	_manual_stage.playback_button.grab_focus()
	_manual_stage.play_stage()
	_set_manual_status("重播已开始。Stage 结果不会自动判 PASS。")
	print("GV001_VIDEO_MANUAL_EVENT action=replay state=%s" % _manual_stage.state)

func _set_manual_status(value: String) -> void:
	if is_instance_valid(_manual_status_label):
		_manual_status_label.text = value

func _emit_manual_diagnostic() -> void:
	if not is_instance_valid(_manual_stage):
		return
	var stage := _manual_stage
	var player_position := stage.video_player.stream_position if is_instance_valid(stage.video_player) else -1.0
	var is_playing := stage.video_player.is_playing() if is_instance_valid(stage.video_player) else false
	var player_paused := stage.video_player.paused if is_instance_valid(stage.video_player) else false
	var fallback_visible := stage.fallback_label.is_visible_in_tree() if is_instance_valid(stage.fallback_label) else false
	var bus_index := AudioServer.get_bus_index(_manual_media.audio_bus) if _manual_media != null else -1
	var peak_left_db := -200.0
	var peak_right_db := -200.0
	if bus_index >= 0:
		peak_left_db = AudioServer.get_bus_peak_volume_left_db(bus_index, 0)
		peak_right_db = AudioServer.get_bus_peak_volume_right_db(bus_index, 0)
	var focus_owner := get_viewport().gui_get_focus_owner()
	var focus_path := str(focus_owner.get_path()) if focus_owner != null else "none"
	print("GV001_VIDEO_MANUAL_DIAG elapsed=%.1fs token=%s state=%s stream_position=%.3f is_playing=%s player_paused=%s audio_muted=%s reduced_motion=%s fallback_visible=%s controls=[playback:%s/%s mute:%s/%s continue:%s/%s skip:%s/%s] focus=%s audio_bus=%s peak_left=%.1fdB peak_right=%.1fdB" % [
		_manual_elapsed, stage.token, stage.state, player_position, is_playing, player_paused, stage.get("_audio_muted"), stage.reduced_motion, fallback_visible,
		stage.playback_button.text, stage.playback_button.disabled, stage.mute_button.text, stage.mute_button.disabled,
		stage.continue_button.text, stage.continue_button.disabled, stage.skip_button.text, stage.skip_button.disabled,
		focus_path, _manual_media.audio_bus if _manual_media != null else &"none", peak_left_db, peak_right_db
	])

func _on_manual_window_close_requested() -> void:
	_exit_manual_mode("window_close")

func _exit_manual_mode(reason: String) -> void:
	if _manual_shutdown:
		return
	_manual_shutdown = true
	if is_instance_valid(_manual_stage):
		_manual_stage.cleanup_stage()
		_manual_stage.queue_free()
		_manual_stage = null
	_restore_reduced_motion_preference()
	print("GV001_VIDEO_MANUAL_EXIT classification=%s reason=%s autopass=false" % [MANUAL_CLASSIFICATION, reason])
	get_tree().quit(0)

func _restore_reduced_motion_preference() -> void:
	if _has_saved_preferences and Globals.user_prefs != null:
		Globals.user_prefs.reduced_motion = _saved_reduced_motion

func _make_media(stream: VideoStream, source_path: String, sha256: String) -> NPSVideoStageMedia:
	var media := VIDEO_MEDIA_SCRIPT.new() as NPSVideoStageMedia
	media.stream = stream
	media.source_path = source_path
	media.usage_id = "gv001-program-test-video"
	media.sha256 = sha256
	media.expected_duration_seconds = 3.0
	media.caption = "合成测试片：画面与声音均由 FFmpeg 测试信号生成。"
	media.fallback_copy = "测试演出无法播放时显示的可读替代文案。"
	media.reduced_motion_copy = "减少动态模式的静态字幕替代。"
	return media

func _new_stage(token_value: String) -> NPSVideoStage:
	var packed := ResourceLoader.load(VIDEO_SCENE_PATH) as PackedScene
	if packed == null:
		_check("video stage scene loads", false)
		return null
	var stage := packed.instantiate() as NPSVideoStage
	if stage == null:
		_check("video stage scene implements the NPSStage contract", false)
		return null
	stage.name = token_value.replace(":", "_")
	add_child(stage)
	return stage

func _test_abort_and_skip(media: NPSVideoStageMedia) -> void:
	var aborted := _new_stage("video:abort")
	if aborted == null:
		return
	var abort_outcomes: Array[String] = []
	aborted.presentation_finished.connect(func(outcome: String, _token: String) -> void: abort_outcomes.append(outcome))
	aborted.prepare({"token": "video:abort"}, media, {})
	aborted.play_stage()
	await get_tree().create_timer(0.35).timeout
	var before_abort := aborted.video_player.stream_position
	aborted.abort_stage()
	var stopped_at := aborted.video_player.stream_position
	await get_tree().create_timer(0.25).timeout
	_check("abort stops playback and emits one aborted outcome", abort_outcomes == ["aborted"] and not aborted.video_player.is_playing() and absf(aborted.video_player.stream_position - stopped_at) < 0.04 and before_abort > 0.05)
	aborted.cleanup_stage()
	aborted.queue_free()
	await get_tree().process_frame

	var skipped := _new_stage("video:skip")
	if skipped == null:
		return
	var skip_outcomes: Array[String] = []
	skipped.presentation_finished.connect(func(outcome: String, _token: String) -> void: skip_outcomes.append(outcome))
	skipped.prepare({"token": "video:skip"}, media, {})
	skipped.play_stage()
	await get_tree().create_timer(0.3).timeout
	skipped.skip_stage()
	_check("skip stops a playing stream and reports the skipped outcome", skip_outcomes == ["skipped"] and not skipped.video_player.is_playing() and skipped.state == "skipped")
	skipped.cleanup_stage()
	skipped.queue_free()
	await get_tree().process_frame

func _test_source_path(reference_media: NPSVideoStageMedia) -> void:
	var sources := [FIXTURE_PATH, ProjectSettings.globalize_path(FIXTURE_PATH)]
	var labels := ["res:// media source", "external absolute media source"]
	for index in range(sources.size()):
		var media := _make_media(null, str(sources[index]), reference_media.sha256)
		var stage := _new_stage("video:path-%d" % index)
		if stage == null:
			return
		stage.prepare({"token": "video:path-%d" % index}, media, {})
		stage.play_stage()
		await get_tree().create_timer(0.35).timeout
		_check("%s resolves and advances through native playback" % labels[index], stage.state == "playing" and stage.video_player.is_playing() and stage.video_player.stream_position > 0.1)
		stage.abort_stage()
		stage.cleanup_stage()
		stage.queue_free()
		await get_tree().process_frame

func _test_invalid_media(valid_media: NPSVideoStageMedia) -> void:
	var absent := _make_media(null, "res://tests/fixtures/gv001/missing.ogv", "")
	var missing_stage := _new_stage("video:missing")
	if missing_stage == null:
		return
	var missing_reasons: Array[String] = []
	missing_stage.stage_failed.connect(func(reason: String, _token: String) -> void: missing_reasons.append(reason))
	missing_stage.prepare({"token": "video:missing"}, absent, {})
	_check("missing video path fails closed and presents the resource fallback", missing_reasons == ["media_stream_missing"] and missing_stage.fallback_label.visible and missing_stage.fallback_label.text == absent.fallback_copy)
	missing_stage.cleanup_stage()
	missing_stage.queue_free()
	await get_tree().process_frame

	var wrong_hash := _make_media(valid_media.stream, valid_media.source_path, "0".repeat(64))
	var hash_stage := _new_stage("video:bad-hash")
	if hash_stage == null:
		return
	var hash_reasons: Array[String] = []
	hash_stage.stage_failed.connect(func(reason: String, _token: String) -> void: hash_reasons.append(reason))
	hash_stage.prepare({"token": "video:bad-hash"}, wrong_hash, {})
	_check("resource hash mismatch is rejected before decoder playback", hash_reasons == ["media_hash_mismatch"] and not hash_stage.video_player.is_playing())
	hash_stage.cleanup_stage()
	hash_stage.queue_free()
	await get_tree().process_frame

func _test_reduced_motion(media: NPSVideoStageMedia) -> void:
	var stage := _new_stage("video:reduced-motion")
	if stage == null:
		return
	var outcomes: Array[String] = []
	stage.presentation_finished.connect(func(outcome: String, _token: String) -> void: outcomes.append(outcome))
	stage.prepare({"token": "video:reduced-motion"}, media, {})
	stage.apply_presentation_preferences(true)
	stage.play_stage()
	await get_tree().create_timer(0.3).timeout
	_check("reduced-motion preference shows static copy without starting video", stage.reduced_motion and not stage.video_player.is_playing() and stage.fallback_label.visible and stage.fallback_label.text == media.reduced_motion_copy)
	stage.call("_continue_playback")
	_check("static reduced-motion alternative retains a working Continue exit", outcomes == ["completed"] and stage.state == "completed")
	stage.cleanup_stage()
	stage.queue_free()
	await get_tree().process_frame

func _test_pause_reduced_motion_transition(media: NPSVideoStageMedia) -> void:
	var stage := _new_stage("video:pause-reduced-motion")
	if stage == null:
		return
	stage.prepare({"token": "video:pause-reduced-motion"}, media, {})
	stage.play_stage()
	await get_tree().create_timer(0.35).timeout
	stage.pause_stage()
	var paused_position := stage.video_player.stream_position
	stage.apply_presentation_preferences(true)
	_check("reduced-motion stops a paused native stream and offers static copy", stage.state == "paused"
		and not stage.video_player.is_playing() and stage.fallback_label.visible)
	stage.apply_presentation_preferences(false)
	_check("turning reduced motion off keeps the presentation paused", stage.state == "paused"
		and not stage.video_player.is_playing() and stage.video_player.paused)
	stage.resume_stage()
	await get_tree().create_timer(0.35).timeout
	_check("resume restarts a stopped clip at its stable beginning and advances", stage.state == "playing"
		and stage.video_player.is_playing() and not stage.video_player.paused
		and stage.video_player.stream_position > 0.1 and paused_position > 0.1)
	stage.abort_stage()
	stage.cleanup_stage()
	stage.queue_free()
	await get_tree().process_frame

func _test_corrupt_file() -> void:
	var corrupt_path := OS.get_user_data_dir().path_join("gv001-corrupt-%d.ogv" % Time.get_ticks_usec())
	var corrupt_file := FileAccess.open(corrupt_path, FileAccess.WRITE)
	if corrupt_file != null:
		var invalid_ogg := PackedByteArray()
		invalid_ogg.resize(256)
		invalid_ogg.fill(0x41)
		invalid_ogg[0] = 0x4f
		invalid_ogg[1] = 0x67
		invalid_ogg[2] = 0x67
		invalid_ogg[3] = 0x53
		corrupt_file.store_buffer(invalid_ogg)
		corrupt_file.close()
	var corrupt_sha := FileAccess.get_sha256(corrupt_path) if corrupt_file != null else ""
	var corrupt_media := _make_media(null, corrupt_path, corrupt_sha)
	var stage := _new_stage("video:corrupt")
	if stage == null:
		if corrupt_file != null:
			DirAccess.remove_absolute(corrupt_path)
		return
	var reasons: Array[String] = []
	var outcomes: Array[String] = []
	stage.stage_failed.connect(func(reason: String, _token: String) -> void: reasons.append(reason))
	stage.presentation_finished.connect(func(outcome: String, _token: String) -> void: outcomes.append(outcome))
	stage.prepare({"token": "video:corrupt"}, corrupt_media, {})
	_check("Ogg-shaped bytes over 128 bytes with a matching configured hash reach native playback", corrupt_file != null
		and reasons.is_empty() and stage.state == "ready" and stage.video_player.stream != null)
	stage.play_stage()
	var failure_deadline := Time.get_ticks_msec() + 3500
	while reasons.is_empty() and outcomes.is_empty() and Time.get_ticks_msec() < failure_deadline:
		await get_tree().process_frame
	_check("invalid matching-hash Ogg fails within the playback watchdog and never completes", reasons.size() == 1
		and reasons[0] in ["playback_start_timeout", "playback_stalled", "playback_ended_before_progress", "early_playback_end"]
		and outcomes.is_empty() and stage.state == "failed" and stage.fallback_label.visible)
	stage.cleanup_stage()
	stage.queue_free()
	if corrupt_file != null:
		DirAccess.remove_absolute(corrupt_path)
	await get_tree().process_frame

func _finish() -> void:
	if _has_saved_preferences and Globals.user_prefs != null:
		Globals.user_prefs.reduced_motion = _saved_reduced_motion
	print("GV001_VIDEO_RESULT passed=%d failed=%d" % [_passed, _failures.size()])
	if not _failures.is_empty():
		get_tree().quit(1)
	else:
		get_tree().quit(0)
