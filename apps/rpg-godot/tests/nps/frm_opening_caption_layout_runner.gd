extends Node
## Checks CJK caption wrapping in the two opening route performances at 640x360.

var _passed := 0
var _failures: Array[String] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")


func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("FRM_OPENING_CAPTION_PASS ", label)
	else:
		_failures.append(label)
		push_error("FRM_OPENING_CAPTION_FAIL " + label)


func _run() -> void:
	var viewport := get_viewport()
	var previous_size: Vector2i = viewport.size
	viewport.size = Vector2i(640, 360)
	var prefs: UserPrefs = Globals.user_prefs
	var previous_text_scale := prefs.ui_text_scale if prefs != null else 1.0
	var previous_high_contrast := prefs.high_contrast_ui if prefs != null else false
	if prefs != null:
		prefs.ui_text_scale = 1.4
		prefs.high_contrast_ui = true
	await get_tree().process_frame

	await _check_departure_captions()
	await _check_trial_captions()

	if prefs != null:
		prefs.ui_text_scale = previous_text_scale
		prefs.high_contrast_ui = previous_high_contrast
	viewport.size = previous_size
	print("FRM_OPENING_CAPTION_RESULT passed=", _passed, " failed=", _failures.size())
	get_tree().quit(1 if not _failures.is_empty() else 0)


func _check_departure_captions() -> void:
	var stage := await _make_stage(
		"res://scenes/nps/frm_departure_from_home.tscn",
		"frm_event_departure_from_home",
		"caption:departure"
	)
	if stage == null:
		return
	var departure_title := stage.get_node_or_null("Title") as Label
	var expected_departure_titles: Array[String] = [
		"村中童年 · 1/3",
		"上山拾柴 · 2/3",
		"第一次远行 · 3/3"
	]
	if departure_title == null:
		_check("departure title label exists", false)
	else:
		_check("departure title hides chapter metadata from players",
			not departure_title.text.contains("CH000"))
		var prefs: UserPrefs = Globals.user_prefs
		for scale in [1.0, 1.4]:
			if prefs != null:
				prefs.ui_text_scale = scale
			stage.apply_accessibility_preferences(scale, true)
			for beat_index in range(expected_departure_titles.size()):
				stage.set("_beat", beat_index)
				stage.call("_refresh")
				await get_tree().process_frame
				var title_rect := departure_title.get_global_rect()
				var title_lines := departure_title.get_line_count()
				var visible_title_lines := departure_title.get_visible_line_count()
				var title_context := "departure title %d/3 at %d%%" % [beat_index + 1, roundi(scale * 100.0)]
				_check(title_context + " shows its chapter and progress",
					departure_title.visible and departure_title.text == expected_departure_titles[beat_index])
				_check(title_context + " is fully visible inside the 640x360 viewport",
					visible_title_lines >= title_lines and title_rect.position.x >= 0.0 and title_rect.position.y >= 0.0
					and title_rect.end.x <= 640.0 and title_rect.end.y <= 360.0)
				_check(title_context + " stays on one readable line",
					title_lines == 1 and visible_title_lines == 1)
				_check(title_context + " follows the selected text scale",
					departure_title.get_theme_font_size("font_size") == roundi(22.0 * scale))
		if prefs != null:
			prefs.ui_text_scale = 1.4
		stage.apply_accessibility_preferences(1.4, true)
	await _check_departure_story_detail_stack(stage)
	var gather_duration := float(stage.get_script().get("GATHER_PICK_DURATION"))
	stage.set("_detail", "")
	stage.set("_beat", 1)
	stage.set("_gather_elapsed", 0.0)
	stage.call("_refresh")
	await get_tree().process_frame
	stage.call("_process", gather_duration * 0.45)
	var gather_progress := float(stage.call("_gather_action_progress"))
	_check("Han's berry-gathering action advances as a paced local animation",
		gather_progress > 0.4 and gather_progress < 0.65)
	await _capture_frame("opening-berry-gather.png", "the opening berry action")
	stage.pause_stage()
	var paused_gather_elapsed := float(stage.get("_gather_elapsed"))
	stage.call("_process", 0.25)
	_check("the reach pose freezes while the Stage is paused",
		is_equal_approx(float(stage.get("_gather_elapsed")), paused_gather_elapsed))
	stage.resume_stage()
	stage.call("_process", gather_duration)
	_check("the action settles into a held-berry pose without changing the story beat",
		is_equal_approx(float(stage.call("_gather_action_progress")), 1.0)
		and int(stage.get("_beat")) == 1)
	var story := stage.get_node_or_null("Story") as Label
	_check_caption("departure story", story, 2)
	stage.call("_inspect")
	await get_tree().process_frame
	var detail := stage.get_node_or_null("Detail") as Label
	_check_caption("departure detail", detail, 2)
	stage.call("finish_stage", "completed")
	stage.queue_free()
	await get_tree().process_frame


func _check_departure_story_detail_stack(stage: NPSStage) -> void:
	var prefs: UserPrefs = Globals.user_prefs
	if prefs != null:
		prefs.ui_text_scale = 1.4
	stage.apply_accessibility_preferences(1.4, true)
	var panel := Rect2(320, 82, 308, 221)
	for beat_index in range(3):
		stage.set("_beat", beat_index)
		stage.set("_detail", "")
		stage.call("_refresh")
		await get_tree().process_frame
		stage.call("_inspect")
		await get_tree().process_frame
		_check_departure_story_detail_geometry(stage, beat_index, "during subtitle entrance", panel)
		await get_tree().create_timer(0.22).timeout
		await get_tree().process_frame
		_check_departure_story_detail_geometry(stage, beat_index, "after subtitle entrance", panel)
	stage.set("_detail", "")
	stage.call("_refresh")
	await get_tree().process_frame


func _check_departure_story_detail_geometry(stage: NPSStage, beat_index: int, phase: String, panel: Rect2) -> void:
	var story := stage.get_node_or_null("Story") as Label
	var detail := stage.get_node_or_null("Detail") as Label
	if story == null or detail == null:
		_check("departure beat %d %s story and detail exist" % [beat_index + 1, phase], false)
		return
	var story_rect := story.get_global_rect()
	var detail_rect := detail.get_global_rect()
	var context := "departure beat %d %s" % [beat_index + 1, phase]
	_check(context + " has no story/detail rectangle overlap", not story_rect.intersects(detail_rect))
	_check(context + " keeps every story line visible",
		story.visible and story.get_line_count() >= 2 and story.get_visible_line_count() >= story.get_line_count()
		and story.size.y >= story.get_combined_minimum_size().y)
	_check(context + " keeps every Inspect line visible",
		detail.visible and detail.get_line_count() >= 2 and detail.get_visible_line_count() >= detail.get_line_count()
		and detail.size.y >= detail.get_combined_minimum_size().y)
	_check(context + " keeps story and Inspect inside the copy panel",
		_rect_inside(story_rect, panel) and _rect_inside(detail_rect, panel))
	for button_name in ["Inspect", "Sound", "Advance"]:
		var button := stage.get_node_or_null(button_name) as Button
		if button == null:
			_check(context + " %s button exists" % button_name, false)
			continue
		var button_rect := button.get_global_rect()
		_check(context + " keeps %s button in the viewport and clear of copy" % button_name,
			_rect_inside(button_rect, Rect2(0, 0, 640, 360))
			and not button_rect.intersects(story_rect) and not button_rect.intersects(detail_rect))
	var sound_status := stage.get_node_or_null("SoundFallback") as Label
	if sound_status != null and sound_status.visible:
		var status_rect := sound_status.get_global_rect()
		var inspect_button := stage.get_node_or_null("Inspect") as Button
		_check(context + " keeps sound fallback clear of Inspect and buttons",
			inspect_button != null and _rect_inside(status_rect, panel) and not status_rect.intersects(detail_rect)
			and status_rect.end.y <= inspect_button.get_global_rect().position.y)


func _rect_inside(inner: Rect2, outer: Rect2) -> bool:
	return (
		inner.position.x >= outer.position.x and inner.position.y >= outer.position.y
		and inner.end.x <= outer.end.x and inner.end.y <= outer.end.y
	)


func _check_trial_captions() -> void:
	var stage := await _make_stage(
		"res://scenes/nps/frm_qixuan_admission_trial.tscn",
		"frm_event_qixuan_admission_trial",
		"caption:qixuan"
	)
	if stage == null:
		return
	var trial_title := stage.get_node_or_null("Title") as Label
	_check("trial title hides chapter metadata from players",
		trial_title != null and trial_title.text == "七玄门入门考核")
	var arrival_duration := float(stage.get_script().get("ARRIVAL_SETTLE_DURATION"))
	stage.call("_process", arrival_duration * 0.45)
	var arrival_progress := float(stage.call("_arrival_progress"))
	_check("the CH0003 arrival group takes a short walking step toward the next-day slope",
		arrival_progress > 0.4 and arrival_progress < 0.65 and int(stage.get("_beat")) == 0)
	await _capture_frame("qixuan-arrival-walk.png", "the Qixuan arrival group")
	stage.pause_stage()
	var paused_arrival_elapsed := float(stage.get("_arrival_elapsed"))
	stage.call("_process", 0.25)
	_check("the arrival walk freezes while the Stage is paused",
		is_equal_approx(float(stage.get("_arrival_elapsed")), paused_arrival_elapsed))
	stage.resume_stage()
	stage.call("_process", arrival_duration)
	_check("the arrival tableau settles before the player advances to the trial",
		is_equal_approx(float(stage.call("_arrival_progress")), 1.0) and int(stage.get("_beat")) == 0)
	stage.set("_beat", 1)
	stage.call("_refresh")
	await get_tree().process_frame
	var story := stage.get_node_or_null("Story") as Label
	_check_caption("trial climb story", story, 2)
	stage.call("_climb")
	await get_tree().process_frame
	var detail := stage.get_node_or_null("Detail") as Label
	_check_caption("trial climb detail", detail, 2)
	stage.set("_climb_steps", 3)
	stage.call("_advance")
	await get_tree().process_frame
	_check_caption("trial result story", story, 2)
	stage.call("_inspect")
	await get_tree().process_frame
	_check_caption("trial result detail", detail, 2)
	stage.call("finish_stage", "completed")
	stage.queue_free()
	await get_tree().process_frame


func _make_stage(scene_path: String, event_id: String, token: String) -> NPSStage:
	var packed := load(scene_path) as PackedScene
	_check("stage scene loads: " + scene_path.get_file(), packed != null)
	if packed == null:
		return null
	var stage := packed.instantiate() as NPSStage
	_check("stage scene keeps the NPSStage contract: " + scene_path.get_file(), stage != null)
	if stage == null:
		return null
	add_child(stage)
	await get_tree().process_frame
	var failures: Array[String] = []
	stage.stage_failed.connect(func(reason: String, _token: String) -> void: failures.append(reason))
	stage.prepare({"event_id": event_id, "token": token}, null, {})
	stage.play_stage()
	await get_tree().process_frame
	_check("stage enters playback: " + scene_path.get_file(), stage.state == "playing" and failures.is_empty())
	return stage


func _check_caption(label_name: String, label: Label, minimum_lines: int) -> void:
	if label == null:
		_check(label_name + " label exists", false)
		return
	var rect := label.get_global_rect()
	var line_count := label.get_line_count()
	var visible_lines := label.get_visible_line_count()
	_check(label_name + " wraps CJK text into readable lines",
		label.visible and label.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART
		and line_count >= minimum_lines)
	_check(label_name + " keeps all wrapped lines inside the 640x360 viewport",
		visible_lines >= line_count and rect.position.x >= 0.0 and rect.position.y >= 0.0
		and rect.end.x <= 640.0 and rect.end.y <= 360.0)


func _capture_frame(filename: String, label: String) -> void:
	var capture_dir := OS.get_environment("FRM_OPENING_CAPTURE_DIR")
	if capture_dir.is_empty():
		return
	await get_tree().create_timer(0.20).timeout
	await get_tree().process_frame
	var viewport_texture := get_viewport().get_texture()
	if viewport_texture == null:
		_check("Godot viewport capture available for %s" % label, false)
		return
	var image := viewport_texture.get_image()
	if image == null:
		_check("Godot viewport image available for %s" % label, false)
		return
	var path := capture_dir.path_join(filename)
	var result := image.save_png(path)
	_check("Godot viewport capture saved for %s" % label, result == OK and image.get_width() > 0)
	print("FRM_OPENING_CAPTURE ", label, " ", path, " ", image.get_width(), "x", image.get_height())
