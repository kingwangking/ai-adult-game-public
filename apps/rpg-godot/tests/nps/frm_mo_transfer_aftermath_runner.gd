extends Node
## Lifecycle, source-bound fact, read-only replay and no-effect checks for CH0051-CH0057.

const EVENT_ID := "frm_event_mo_transfer_aftermath"
const SCENE_PATH := "res://scenes/nps/frm_mo_transfer_aftermath.tscn"
const MANIFEST_PATH := "res://content/narrative/frm_mo_transfer_aftermath_cues.json"
const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")

var _passed := 0
var _failures: Array[String] = []

func _ready() -> void:
	call_deferred("_run")

func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("FRM_MO_AFTER_PASS ", label)
	else:
		_failures.append(label)
		push_error("FRM_MO_AFTER_FAIL " + label)

func _run() -> void:
	var paper_requested := OS.get_cmdline_user_args().has("--mo-ink-paper")
	OS.set_environment("FRM_UI_INK_ART_TRIAL", "1" if paper_requested else "")
	await _test_ink_ui_preferences(paper_requested)
	await _test_fallen_person_layout_toggle()
	var manifest: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
	_check("cue manifest parses", manifest is Dictionary)
	if manifest is Dictionary:
		_check("visuals, audio and adaptation are marked internal and unlicensed", manifest.get("visual_asset_rights") == "local_internal_unlicensed" and manifest.get("audio_asset_rights") == "local_internal_unlicensed" and manifest.get("novel_adaptation_rights") == "internal_rnd_only_not_cleared_for_distribution")
		_check("manifest declares no external media", (manifest.get("external_asset_refs", []) as Array).is_empty())
		var events_by_id: Dictionary = {}
		for event_value in manifest.get("events", []):
			if event_value is Dictionary:
				events_by_id[str(event_value.get("event_id", ""))] = event_value
		var event: Dictionary = events_by_id.get(EVENT_ID, {})
		_check("stable event maps exactly CH0051-CH0057 and all four media", event.get("source_chapters", []) == ["CH0051", "CH0052", "CH0053", "CH0054", "CH0055", "CH0056", "CH0057"] and event.get("media", []) == ["text", "image", "music", "motion"])
		_check("event requests no Host effects", (event.get("host_effects", []) as Array).is_empty())
		_check("only the three approved aftermath facts are authored", _manifest_has_only_approved_facts(event))

	var complete := await _make_stage()
	if complete != null:
		var cues: Array[String] = []
		var outcomes: Array[String] = []
		var outcome_tokens: Array[String] = []
		var interactions: Array[String] = []
		complete.cue_reached.connect(func(cue_id: String, _token: String) -> void: cues.append(cue_id))
		complete.presentation_finished.connect(func(outcome: String, stage_token: String) -> void:
			outcomes.append(outcome)
			outcome_tokens.append(stage_token)
		)
		complete.interaction_requested.connect(func(checkpoint: String, _value: String, _token: String) -> void: interactions.append(checkpoint))
		complete.play_stage()
		_check("authored scene enters the native NPS lifecycle at the first of three facts",
			complete.state == "playing" and cues == ["frm_mo_transfer_han_own_body"]
			and complete.get_node("Title").text.ends_with("· 1/3"))
		_check("Han is alive in his own body", complete.get_node("Story").text.contains("存活") and complete.get_node("Story").text.contains("自己的身体"))
		_check("original local score is available", complete.get_node("ProceduralScore").stream is AudioStreamWAV)
		complete.get_node("Inspect").emit_signal("pressed")
		_check("inspection only repeats the present fact and opens no checkpoint", complete.get_node("Detail").text.contains("自己的身体") and interactions.is_empty() and outcomes.is_empty())
		complete.pause_stage()
		_check("pause also pauses local score and disables local fact controls", complete.state == "paused"
			and complete.get_node("ProceduralScore").stream_paused
			and complete.get_node("Inspect").disabled and complete.get_node("Sound").disabled
			and complete.get_node("Next").disabled and complete.get_node("Skip").disabled)
		complete.resume_stage()
		_check("resume restores local fact controls", complete.state == "playing"
			and not complete.get_node("Inspect").disabled and not complete.get_node("Sound").disabled
			and not complete.get_node("Next").disabled and not complete.get_node("Skip").disabled)
		complete.get_node("Next").emit_signal("pressed")
		_check("next authored fact is Mo's fixed death", complete.get_node("Story").text == "墨大夫已死。"
			and complete.get_node("Title").text.ends_with("· 2/3")
			and cues[-1] == "frm_mo_transfer_mo_dead")
		complete.get_node("Next").emit_signal("pressed")
		_check("Yu leaves in a weakened state on the final fact",
			complete.get_node("Story").text.contains("余子童逃离")
			and complete.get_node("Story").text.contains("衰弱")
			and complete.get_node("Title").text.ends_with("· 3/3"))
		complete.call("_process", 0.35)
		var escape_center := Vector2(159, 174)
		var escape_origin: Vector2 = complete.call("_yu_escape_origin", escape_center)
		var escape_position: Vector2 = complete.call("_yu_escape_position", escape_center, complete.call("_yu_escape_progress"))
		_check("Yu's weakened light now rises from beside the fallen figure and fades along its path",
			escape_position.x > escape_origin.x and escape_position.y < escape_origin.y
			and float(complete.call("_yu_escape_brightness", complete.call("_yu_escape_progress"))) < 0.88)
		_check("Yu's light fully fades at the end of the escape",
			is_zero_approx(float(complete.call("_yu_escape_brightness", 1.0))))
		if OS.get_cmdline_user_args().has("--capture-yu-escape"):
			await _capture_yu_escape()
		complete.get_node("Next").emit_signal("pressed")
		_check("normal completion emits once without Host interaction", outcomes == ["completed"] and interactions.is_empty() and not complete.get_node("ProceduralScore").playing)
		_check("completion carries presentation token only", outcome_tokens == ["test:" + EVENT_ID])

		complete.cleanup_stage()
		complete.prepare({"event_id": EVENT_ID, "token": "test:read-only-replay"}, null, {})
		_check("same stage replay resets progress to the first fact without stored inspection",
			complete.state == "ready" and complete.get("_beat") == 0
			and complete.get_node("Title").text.ends_with("· 1/3")
			and complete.get_node("Detail").text.is_empty())
		complete.play_stage()
		_check("read-only replay restarts its cue and applies no prior completion", cues[-1] == "frm_mo_transfer_han_own_body" and outcomes == ["completed"] and interactions.is_empty())
		complete.abort_stage()
		_check("replay abort remains a presentation result", outcomes == ["completed", "aborted"] and interactions.is_empty())
		complete.queue_free()
		await get_tree().process_frame

	var skipped := await _make_stage()
	if skipped != null:
		var outcomes: Array[String] = []
		var interactions: Array[String] = []
		skipped.presentation_finished.connect(func(outcome: String, _token: String) -> void: outcomes.append(outcome))
		skipped.interaction_requested.connect(func(checkpoint: String, _value: String, _token: String) -> void: interactions.append(checkpoint))
		skipped.play_stage()
		skipped.get_node("Skip").emit_signal("pressed")
		_check("skip emits only the skipped presentation and no checkpoint", outcomes == ["skipped"] and interactions.is_empty())
		skipped.queue_free()
		await get_tree().process_frame

	var aborted := await _make_stage()
	if aborted != null:
		var outcomes: Array[String] = []
		var interactions: Array[String] = []
		aborted.presentation_finished.connect(func(outcome: String, _token: String) -> void: outcomes.append(outcome))
		aborted.interaction_requested.connect(func(checkpoint: String, _value: String, _token: String) -> void: interactions.append(checkpoint))
		aborted.play_stage()
		aborted.abort_stage()
		_check("abort emits only the aborted presentation and no checkpoint", outcomes == ["aborted"] and interactions.is_empty())
		aborted.queue_free()
		await get_tree().process_frame

	var fallback := await _make_stage(-1, "res://content/narrative/missing_mo_aftermath_cues.json")
	if fallback != null:
		fallback.play_stage()
		_check("missing cue file keeps all approved facts readable with local vector fallback", fallback.get("_using_fallback_data") and fallback.get_node("Story").text.contains("存活"))
		fallback.abort_stage()
		fallback.queue_free()
		await get_tree().process_frame

	var silent := await _make_stage(0)
	if silent != null:
		silent.play_stage()
		_check("unavailable score has visible silent fallback and readable story", silent.get_node("FallbackStatus").text.contains("静音") and silent.get_node("Sound").disabled and silent.get_node("Story").text.contains("存活"))
		silent.abort_stage()
		silent.queue_free()
		await get_tree().process_frame

	var wrong_event := load(SCENE_PATH).instantiate() as NPSStage
	add_child(wrong_event)
	var failures: Array[String] = []
	wrong_event.stage_failed.connect(func(reason: String, _token: String) -> void: failures.append(reason))
	wrong_event.prepare({"event_id": "frm_event_mysterious_bottle_sealed", "token": "test:wrong_event"}, null, {})
	_check("scene rejects a different event id", failures == ["frm_event_mismatch"] and wrong_event.state == "detached")
	wrong_event.queue_free()
	await get_tree().process_frame
	_finish()

func _test_ink_ui_preferences(paper_requested: bool) -> void:
	var stage := await _make_stage()
	if stage == null:
		return
	var paper_active := bool(stage.get("_paper_enabled"))
	if paper_requested and not paper_active:
		print("FRM_MO_INK_PAPER_NOT_VERIFIED reason=ink_art_trial_unavailable")

	var panel_value: Variant = stage.get_script().get("COPY_PANEL_RECT")
	var expected_copy_panel := Rect2(320.0, 78.0, 300.0, 216.0)
	var room_panel := Rect2(17.0, 76.0, 286.0, 218.0)
	_check("copy panel stays inside the stage and clear of the room illustration",
		panel_value is Rect2 and panel_value == expected_copy_panel
		and expected_copy_panel.position.x >= 303.0
		and expected_copy_panel.end.x <= stage.size.x and expected_copy_panel.end.y <= stage.size.y
		and not expected_copy_panel.intersects(room_panel))

	var body := stage.get_node("Story") as Label
	var detail := stage.get_node("Detail") as Label
	var status := stage.get_node("FallbackStatus") as Label
	var title := stage.get_node("Title") as Label
	var buttons: Array[Button] = [
		stage.get_node("Inspect") as Button,
		stage.get_node("Sound") as Button,
		stage.get_node("Next") as Button,
		stage.get_node("Skip") as Button,
	]
	stage.apply_accessibility_preferences(1.0, false)
	if paper_active:
		var paper_buttons_ready := true
		for button in buttons:
			paper_buttons_ready = paper_buttons_ready \
				and button.has_theme_stylebox_override("normal") \
				and button.has_theme_stylebox_override("hover") \
				and button.has_theme_stylebox_override("focus") \
				and button.get_theme_stylebox("normal") is StyleBoxTexture \
				and button.get_combined_minimum_size().x <= button.size.x
		_check("InkUi paper labels and normal, hover, focus button states are applied",
			title.get_theme_color("font_color") == Color("f1eee5")
			and body.get_theme_color("font_color") == InkUi.INK
			and detail.get_theme_color("font_color") == InkUi.INK
			and status.get_theme_color("font_color") == InkUi.INK
			and paper_buttons_ready)
	else:
		var fallback_buttons_unthemed := true
		for button in buttons:
			fallback_buttons_unthemed = fallback_buttons_unthemed \
				and not button.has_theme_stylebox_override("normal")
		_check("missing or disabled InkUi keeps the original dark caption and native button fallback",
			not paper_active
			and title.get_theme_color("font_color") == Color("f1eee5")
			and body.get_theme_color("font_color") == Color("f1eee5")
			and detail.get_theme_color("font_color") == Color("bdc7c8")
			and status.get_theme_color("font_color") == Color("d2b982")
			and buttons.all(func(button: Button) -> bool: return button.get_theme_font_size("font_size") == 15)
			and fallback_buttons_unthemed)

	stage.apply_accessibility_preferences(1.4, true)
	var high_contrast_text_fits := true
	for beat_index in range(3):
		stage.set("_beat", beat_index)
		stage.set("_inspected", true)
		stage.set("_score_unavailable", true)
		stage.call("_refresh")
		await get_tree().process_frame
		high_contrast_text_fits = high_contrast_text_fits \
			and _caption_fits_box(title) and _caption_fits_box(body) \
			and _caption_fits_box(detail) and _caption_fits_box(status)
	var high_contrast_buttons_native := true
	for button in buttons:
		high_contrast_buttons_native = high_contrast_buttons_native \
			and button.get_theme_font_size("font_size") == 21 \
			and button.get_combined_minimum_size().x <= button.size.x \
			and not button.has_theme_stylebox_override("normal") \
			and not button.has_theme_color_override("font_color")
	_check("140% high contrast keeps every caption inside its fixed area and returns buttons to native states",
			title.get_theme_font_size("font_size") == 29
		and body.get_theme_font_size("font_size") == 28
		and detail.get_theme_font_size("font_size") == 21
		and status.get_theme_font_size("font_size") == 17
		and title.get_theme_color("font_color") == Color.WHITE
		and body.get_theme_color("font_color") == Color.WHITE
		and detail.get_theme_color("font_color") == Color.WHITE
		and status.get_theme_color("font_color") == Color.WHITE
		and body.get_theme_constant("outline_size") == 2
		and bool(stage.get("_paper_high_contrast"))
			and high_contrast_text_fits and high_contrast_buttons_native
			and title.get_line_count() == 1 and _caption_fits_width(title))

	var next_button := stage.get_node("Next") as Button
	next_button.grab_focus()
	await get_tree().process_frame
	_check("Continue button accepts keyboard focus with native high-contrast controls",
		stage.get_viewport().gui_get_focus_owner() == next_button
		and not next_button.has_theme_stylebox_override("focus"))

	stage.apply_accessibility_preferences(0.9, false)
	var restored_button_states := true
	for button in buttons:
		if paper_active:
			restored_button_states = restored_button_states \
				and button.has_theme_stylebox_override("normal") \
				and button.has_theme_stylebox_override("hover") \
				and button.has_theme_stylebox_override("focus")
		else:
			restored_button_states = restored_button_states \
				and not button.has_theme_stylebox_override("normal")
	_check("returning to 90% non-high-contrast restores the selected text and button theme",
		title.get_theme_font_size("font_size") == 19
		and title.get_theme_color("font_color") == Color("f1eee5")
		and body.get_theme_font_size("font_size") == 18
		and body.get_theme_color("font_color") == (InkUi.INK if paper_active else Color("f1eee5"))
		and detail.get_theme_color("font_color") == (InkUi.INK if paper_active else Color("bdc7c8"))
		and status.get_theme_color("font_color") == (InkUi.INK if paper_active else Color("d2b982"))
		and restored_button_states
		and not bool(stage.get("_paper_high_contrast")))
	stage.cleanup_stage()
	stage.queue_free()
	await get_tree().process_frame

func _caption_fits_box(label: Label) -> bool:
	var measured_height := float(label.get_line_count() * label.get_line_height()) \
		+ float(label.get_theme_constant("outline_size"))
	return measured_height <= label.size.y

func _caption_fits_width(label: Label) -> bool:
	var font := label.get_theme_font("font")
	var text_width := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
		label.get_theme_font_size("font_size")).x
	return text_width + float(label.get_theme_constant("outline_size")) * 2.0 <= label.size.x

func _test_fallen_person_layout_toggle() -> void:
	const ROOM_ENV := "FRM_NPS_MOA01_ROOM_ART_TRIAL"
	const ROOM_RELATIVE_PATH := "internal_art/nps-moa01/moa01_room_dim_286x218_v01.png"
	const ROOM_SHA256 := "6062272fb44740c5dfdbe02387d6b3e1ac55de2564e7957673b0e2f37b2a661d"
	var previous_room_env := OS.get_environment(ROOM_ENV)
	var project_root := ProjectSettings.globalize_path("res://")
	var room_path := project_root.path_join(ROOM_RELATIVE_PATH)
	var room_source_exists := FileAccess.file_exists(room_path)
	var room_source_valid := false
	if room_source_exists:
		room_source_valid = FileAccess.get_sha256(room_path).to_lower() == ROOM_SHA256
		_check("MOA01 room art source matches its pinned SHA-256", room_source_valid)
	else:
		print("FRM_MO_AFTER_PRIVATE_ART_ON_NOT_VERIFIED sidecar_missing=moa01_room_dim_286x218_v01.png")

	OS.set_environment(ROOM_ENV, "")
	var off_stage := await _make_stage()
	if off_stage != null:
		_check("room art trial OFF keeps the procedural background and the awake figure upright",
			off_stage.get("_private_room_background") == null
			and str(off_stage.call("_current_visual")) == "han_awake"
			and _fallen_drawing_contract(off_stage))
		for cue_index in [1, 2]:
			off_stage.set("_beat", cue_index)
			off_stage.call("_refresh")
			_check("OFF fallen cue %d stays in the room frame" % cue_index,
				str(off_stage.call("_current_visual")) == ("mo_dead" if cue_index == 1 else "yu_escapes")
				and _fallen_person_fits_frame(off_stage))
		off_stage.cleanup_stage()
		off_stage.queue_free()
		await get_tree().process_frame

	var on_stage := await _make_stage()
	if on_stage != null:
		OS.set_environment(ROOM_ENV, "1")
		var missing_root := OS.get_user_data_dir().path_join("moa01-missing-art-%d" % Time.get_ticks_usec())
		on_stage.call("_load_private_room_background", missing_root)
		var missing_sidecar_falls_back := on_stage.get("_private_room_background") == null
		if room_source_valid:
			on_stage.call("_load_private_room_background", project_root)
		var room_texture := on_stage.get("_private_room_background") as Texture2D
		if room_source_valid:
			_check("missing sidecar falls back and valid MOA01 ON loads the checked 286x218 still",
				missing_sidecar_falls_back and room_texture != null and room_texture.get_size() == Vector2(286, 218))
		else:
			_check("missing MOA01 sidecar keeps the procedural room fallback", missing_sidecar_falls_back)
			if room_source_exists:
				print("FRM_MO_AFTER_PRIVATE_ART_ON_NOT_VERIFIED reason=source_sha_mismatch")
		for cue_index in [1, 2]:
			on_stage.set("_beat", cue_index)
			on_stage.call("_refresh")
			_check("ON fallen cue %d stays clear of the table and inside the floor frame" % cue_index,
				str(on_stage.call("_current_visual")) == ("mo_dead" if cue_index == 1 else "yu_escapes")
				and _fallen_person_fits_frame(on_stage)
				and _fallen_drawing_contract(on_stage))
		OS.set_environment(ROOM_ENV, "")
		on_stage.call("_load_private_room_background", project_root)
		_check("turning room art OFF on the same stage clears its texture",
			on_stage.get("_private_room_background") == null
			and _fallen_person_fits_frame(on_stage))
		on_stage.cleanup_stage()
		on_stage.queue_free()
		await get_tree().process_frame
	else:
		_check("room art trial ON stage can be created", false)
	OS.set_environment(ROOM_ENV, previous_room_env)

func _fallen_person_fits_frame(stage: NPSStage) -> bool:
	var center := Vector2(159.0, 174.0)
	var origin: Vector2 = stage.call("_fallen_person_origin", center)
	if not is_equal_approx(float(stage.get_script().get("FALLEN_PERSON_ROTATION")), -PI / 2.0):
		return false
	# Rotated bounds of the existing head, outlined torso, and legs.
	var figure_bounds := Rect2(origin + Vector2(-53.0, -20.5), Vector2(119.5, 41.0))
	var room_frame := Rect2(17.0, 76.0, 286.0, 218.0)
	var escape_origin: Vector2 = stage.call("_yu_escape_origin", center)
	for progress: float in [0.0, 0.5, 1.0]:
		if not room_frame.has_point(stage.call("_yu_escape_position", center, progress)):
			return false
	return room_frame.encloses(figure_bounds) \
		and figure_bounds.position.x > room_frame.position.x + 90.0 \
		and figure_bounds.end.y <= 271.5 and figure_bounds.end.y >= 268.0 \
		and room_frame.has_point(escape_origin) and escape_origin.distance_to(origin) < 40.0

func _fallen_drawing_contract(stage: NPSStage) -> bool:
	var source := str(stage.get_script().source_code)
	var draw_start := source.find("func _draw() -> void:")
	var awake_start := source.find("\"han_awake\":", draw_start)
	var mo_start := source.find("\"mo_dead\":", awake_start)
	var yu_start := source.find("\"yu_escapes\":", mo_start)
	var pose_end := source.find("func _fallen_person_origin", yu_start)
	if awake_start < 0 or mo_start <= awake_start or yu_start <= mo_start or pose_end <= yu_start:
		return false
	var awake_branch := source.substr(awake_start, mo_start - awake_start)
	var mo_branch := source.substr(mo_start, yu_start - mo_start)
	var yu_branch := source.substr(yu_start, pose_end - yu_start)
	return awake_branch.contains("_draw_abstract_person(center,") \
		and awake_branch.contains("draw_arc(center, halo_radius") \
		and mo_branch.contains("_draw_fallen_person(center,") \
		and not mo_branch.contains("_draw_abstract_person") \
		and not mo_branch.contains("draw_line") and not mo_branch.contains("draw_circle") \
		and yu_branch.contains("_draw_fallen_person(center,") \
		and yu_branch.contains("_draw_yu_escape(center)") \
		and source.contains("draw_set_transform(_fallen_person_origin(center), FALLEN_PERSON_ROTATION") \
		and source.contains("draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)")
func _manifest_has_only_approved_facts(event: Dictionary) -> bool:
	var beats: Variant = event.get("beats", [])
	if not beats is Array or beats.size() != 3:
		return false
	var first: Variant = beats[0]
	var second: Variant = beats[1]
	var third: Variant = beats[2]
	if not first is Dictionary or not second is Dictionary or not third is Dictionary:
		return false
	var first_is_fixed := str(first.get("body", "")) == "韩立存活。醒来后，他仍在自己的身体里。" and str(first.get("detail", "")) == "韩立存活，并仍在自己的身体里。"
	var second_is_fixed := str(second.get("body", "")) == "墨大夫已死。" and str(second.get("detail", "")) == "墨大夫已死。"
	var third_is_fixed := str(third.get("body", "")) == "余子童逃离，离开时已明显衰弱。" and str(third.get("detail", "")) == "余子童逃离，离开时已明显衰弱。"
	return first_is_fixed and second_is_fixed and third_is_fixed

func _make_stage(score_rate: int = -1, cue_path: String = "") -> NPSStage:
	var packed := load(SCENE_PATH) as PackedScene
	_check("scene loads: " + SCENE_PATH.get_file(), packed != null)
	if packed == null:
		return null
	var stage := packed.instantiate() as NPSStage
	_check("scene uses NPSStage lifecycle", stage != null)
	if stage == null:
		return null
	if score_rate >= 0:
		stage.set("score_sample_rate", score_rate)
	if not cue_path.is_empty():
		stage.set("cue_data_path", cue_path)
	add_child(stage)
	var failures: Array[String] = []
	stage.stage_failed.connect(func(reason: String, _token: String) -> void: failures.append(reason))
	stage.prepare({"event_id": EVENT_ID, "token": "test:" + EVENT_ID}, null, {})
	await get_tree().process_frame
	_check("stage prepares without Host work", stage.state == "ready" and failures.is_empty())
	return stage

func _finish() -> void:
	print("FRM_MO_AFTER_RESULT passed=", _passed, " failed=", _failures.size())
	get_tree().quit(0 if _failures.is_empty() else 2)

func _capture_yu_escape() -> void:
	await get_tree().create_timer(0.9).timeout
	await get_tree().process_frame
	_save_escape_capture("yu-escape-midway")
	await get_tree().create_timer(2.2).timeout
	await get_tree().process_frame
	_save_escape_capture("yu-escape-weakened")
	print("FRM_MO_AFTER_VISUAL_CAPTURE user_data=%s" % OS.get_user_data_dir())

func _save_escape_capture(file_stem: String) -> void:
	var directory := OS.get_user_data_dir().path_join("r2r-mo-transfer-aftermath")
	var mkdir_result := DirAccess.make_dir_recursive_absolute(directory)
	if mkdir_result != OK and mkdir_result != ERR_ALREADY_EXISTS:
		push_error("Cannot create Mo aftermath capture directory: %s" % directory)
		return
	var image := get_viewport().get_texture().get_image()
	if image.is_empty():
		push_error("Mo aftermath viewport capture is empty: %s" % file_stem)
		return
	var output_path := directory.path_join("%s.png" % file_stem)
	var save_result := image.save_png(output_path)
	if save_result != OK:
		push_error("Cannot save Mo aftermath capture: %s" % output_path)
	else:
		print("FRM_MO_AFTER_CAPTURE_SAVED %s size=%s" % [output_path, image.get_size()])
