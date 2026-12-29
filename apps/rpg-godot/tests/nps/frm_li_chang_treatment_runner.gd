extends Node

const AUDIO_EXIT_QUIESCENCE = preload("res://tests/support/audio_exit_quiescence.gd")
## Standalone checks for this candidate Stage; no Host event registration is implied.

const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")

var _passed := 0
var _failures: Array[String] = []

func _ready() -> void:
	var paper_requested := OS.get_cmdline_user_args().has("--li-ink-paper")
	OS.set_environment("FRM_UI_INK_ART_TRIAL", "1" if paper_requested else "")
	call_deferred("_run", paper_requested)

func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("FRM_LI_CHANG_TREATMENT_PASS ", label)
	else:
		_failures.append(label)
		push_error("FRM_LI_CHANG_TREATMENT_FAIL " + label)

func _run(paper_requested: bool) -> void:
	var packed := load("res://scenes/nps/frm_li_chang_treatment.tscn") as PackedScene
	_check("candidate scene loads from its independent path", packed != null)
	if packed == null:
		_finish()
		return

	var wrong_event := packed.instantiate() as NPSStage
	_check("candidate scene root implements NPSStage", wrong_event is FRMLiChangTreatmentStage)
	if wrong_event == null:
		_finish()
		return
	add_child(wrong_event)
	var event_failures: Array[String] = []
	wrong_event.stage_failed.connect(func(reason: String, _token: String) -> void: event_failures.append(reason))
	wrong_event.prepare({"event_id": "wrong_event", "token": "contract:wrong-event"}, null, {})
	_check("unknown local event identity fails closed", event_failures == ["frm_event_mismatch"] and wrong_event.state == "detached")
	wrong_event.queue_free()
	await get_tree().process_frame

	var wrong_map := packed.instantiate() as NPSStage
	add_child(wrong_map)
	var map_failures: Array[String] = []
	wrong_map.stage_failed.connect(func(reason: String, _token: String) -> void: map_failures.append(reason))
	wrong_map.prepare({
		"event_id": FRMLiChangTreatmentStage.EVENT_ID,
		"map_id": "unexpected_map",
		"token": "contract:wrong-map"
	}, null, {})
	_check("unexpected map context fails closed", map_failures == ["frm_map_mismatch"] and wrong_map.state == "detached")
	wrong_map.queue_free()
	await get_tree().process_frame

	var missing_token := packed.instantiate() as NPSStage
	add_child(missing_token)
	var token_failures: Array[String] = []
	missing_token.stage_failed.connect(func(reason: String, _token: String) -> void: token_failures.append(reason))
	missing_token.prepare({"event_id": FRMLiChangTreatmentStage.EVENT_ID}, null, {})
	_check("missing playback token fails through the shared Stage contract", token_failures == ["no_token"] and missing_token.state == "detached")
	missing_token.queue_free()
	await get_tree().process_frame

	var host_definition := NPSApprovedEventCatalog.get_definition(FRMLiChangTreatmentStage.EVENT_ID)
	_check("event has only its Integrator-approved no-reward Host story flag",
		FRMLiChangTreatmentStage.EVENT_ID == "frm_event_li_chang_treatment"
		and host_definition.get("business_plan", {}).get("story_flag") == "frm.story.li_chang_treatment.completed"
		and host_definition.get("allowed_effects", {}).is_empty()
		and host_definition.get("mandatory", []).is_empty())

	var prefs: UserPrefs = Globals.user_prefs
	var original_text_scale := prefs.ui_text_scale if prefs != null else 1.0
	var original_high_contrast := prefs.high_contrast_ui if prefs != null else false
	if prefs != null:
		prefs.ui_text_scale = 1.4
		prefs.high_contrast_ui = true
	var ready_tokens: Array[String] = []
	var stage: NPSStage = await _make_stage(packed, "contract:valid", ready_tokens)
	if prefs != null:
		prefs.ui_text_scale = original_text_scale
		prefs.high_contrast_ui = original_high_contrast
	if stage == null:
		_finish()
		return
	var ink_active := InkUi.enabled()
	if paper_requested and not ink_active:
		print("FRM_LI_CHANG_TREATMENT_INK_UI_ON_NOT_VERIFIED reason=ink_art_trial_unavailable")
	elif not paper_requested:
		print("FRM_LI_CHANG_TREATMENT_INK_UI_ON_NOT_VERIFIED reason=trial_not_requested")
	var status_label := stage.get_node("Status") as Label
	var handbook_body := stage.get_node("HandbookBody") as Label
	_check("provenance names only CH0070–CH0073 and local-only rights",
		FRMLiChangTreatmentStage.PROVENANCE.get("source_chapter_ids") == ["CH0070", "CH0071", "CH0072", "CH0073"]
		and FRMLiChangTreatmentStage.PROVENANCE.get("asset_rights") == "local_internal_unlicensed")
	var detail_and_handbook_copy: Array[String] = []
	for note_group in FRMLiChangTreatmentStage.INSPECTION_NOTES:
		for note in note_group:
			detail_and_handbook_copy.append(str(note))
	detail_and_handbook_copy.append_array(FRMLiChangTreatmentStage.NEEDLE_DETAILS)
	detail_and_handbook_copy.append_array(FRMLiChangTreatmentStage.WAIT_DETAILS)
	var has_production_meta_copy := false
	for copy in detail_and_handbook_copy:
		for internal_phrase in ["玩家", "原著", "分镜", "本舞台", "失败分支", "失败倒计时", "奖励"]:
			has_production_meta_copy = has_production_meta_copy or copy.contains(internal_phrase)
	_check("handbook and treatment details use scene facts while retaining the risk and consent notes",
		not has_production_meta_copy
		and FRMLiChangTreatmentStage.INSPECTION_NOTES[1][1].contains("一半把握")
		and FRMLiChangTreatmentStage.INSPECTION_NOTES[1][2].contains("李氏听清风险后")
		and FRMLiChangTreatmentStage.INSPECTION_NOTES[2][0].contains("李氏听过风险后"))
	var max_caption_length := 0
	for beat in FRMLiChangTreatmentStage.BEATS:
		max_caption_length = maxi(max_caption_length, str(beat.get("subtitle", "")).length())
	_check("treatment subtitles stay concise enough for the caption panel", max_caption_length <= 48)
	_check("valid candidate prepares with its exact token", stage.state == "ready" and ready_tokens == ["contract:valid"])
	_check("ready status does not imply that the treatment can already continue",
		status_label.text == "准备开始救治。" and not status_label.text.contains("可继续")
		and stage.get_node("Advance").disabled)
	var ink_buttons: Array[Button] = [
		stage.get_node("Action") as Button,
		stage.get_node("Inspect") as Button,
		stage.get_node("Sound") as Button,
		stage.get_node("Advance") as Button,
	]
	stage.apply_accessibility_preferences(1.0, false)
	if ink_active:
		var paper_states_applied := true
		for button in ink_buttons:
			paper_states_applied = paper_states_applied \
				and button.has_theme_stylebox_override("normal") \
				and button.has_theme_stylebox_override("hover") \
				and button.has_theme_stylebox_override("pressed") \
				and button.has_theme_stylebox_override("disabled") \
				and button.has_theme_stylebox_override("focus") \
				and button.get_theme_stylebox("normal") is StyleBoxTexture \
				and button.get_theme_stylebox("disabled") is StyleBoxTexture \
				and button.get_theme_stylebox("focus") is StyleBoxFlat \
				and button.get_theme_color("font_color") == InkUi.INK \
				and button.get_theme_color("font_disabled_color") == Color("6b756d") \
				and button.get_combined_minimum_size().x <= button.size.x
		_check("all four LC controls use compact InkUi normal, hover, disabled and focus art",
			paper_states_applied
			and ink_buttons[3].disabled
			and ink_buttons[3].has_theme_stylebox_override("disabled"))
	else:
		var native_fallback := true
		for button in ink_buttons:
			native_fallback = native_fallback and not button.has_theme_stylebox_override("normal")
		_check("unavailable or disabled InkUi keeps all four controls on the native fallback", native_fallback)
	stage.apply_accessibility_preferences(1.4, true)
	var high_contrast_buttons_native := true
	for button in ink_buttons:
		high_contrast_buttons_native = high_contrast_buttons_native \
			and button.get_theme_font_size("font_size") == 17 \
			and button.get_combined_minimum_size().x <= button.size.x \
			and not button.has_theme_stylebox_override("normal") \
			and not button.has_theme_stylebox_override("focus") \
			and not button.has_theme_color_override("font_color") \
			and not button.has_theme_color_override("font_disabled_color")
	_check("140% high contrast restores native readable controls without changing ready gating",
		high_contrast_buttons_native and ink_buttons[3].disabled and stage.get("_paper_high_contrast"))
	stage.apply_accessibility_preferences(1.0, false)
	if ink_active:
		var restored_paper_buttons := true
		for button in ink_buttons:
			restored_paper_buttons = restored_paper_buttons \
				and button.has_theme_stylebox_override("normal") \
				and button.has_theme_stylebox_override("focus") \
				and button.get_theme_font_size("font_size") == 12
		_check("returning to 100% restores the paper buttons and their focus state", restored_paper_buttons)
	else:
		var native_buttons_restored := true
		for button in ink_buttons:
			native_buttons_restored = native_buttons_restored \
				and not button.has_theme_stylebox_override("normal") \
				and button.get_theme_font_size("font_size") == 12
		_check("returning to 100% keeps the native button fallback", native_buttons_restored)
	stage.apply_accessibility_preferences(1.4, true)

	var cues: Array[String] = []
	var interactions: Array[String] = []
	var outcomes: Array[String] = []
	stage.cue_reached.connect(func(cue: String, _token: String) -> void: cues.append(cue))
	stage.interaction_requested.connect(func(checkpoint: String, _value: String, _token: String) -> void: interactions.append(checkpoint))
	stage.presentation_finished.connect(func(outcome: String, _token: String) -> void: outcomes.append(outcome))
	stage.play_stage()
	var advance_button := stage.get_node("Advance") as Button
	stage.apply_accessibility_preferences(1.0, false)
	advance_button.grab_focus()
	await get_tree().process_frame
	if ink_active:
		_check("paper Continue keeps keyboard focus on the InkUi ring", advance_button.has_theme_stylebox_override("focus")
			and stage.get_viewport().gui_get_focus_owner() == advance_button and not advance_button.disabled)
	stage.apply_accessibility_preferences(1.4, true)
	_check("140% high contrast keeps Continue focused with the native ring",
		stage.get_viewport().gui_get_focus_owner() == advance_button
		and not advance_button.has_theme_stylebox_override("focus") and not advance_button.disabled)
	var cinematic := stage.get_node("CinematicArt") as FRMCinematicArt
	var ambient := stage.get_node("ProceduralSound") as AudioStreamPlayer
	var feedback := stage.get_node("FeedbackSound") as AudioStreamPlayer
	var caption_motion := stage.get_node("SubtitleAnimationPlayer") as AnimationPlayer
	var story := stage.get_node("Story") as Label
	var focus_glow := stage.get_node("CinematicArt/CameraRig/FocusGlow") as TextureRect
	_check("default atlas keeps subtitle, handbook and status copy on readable backdrops",
		cinematic.visible and cinematic.atlas_available and _visible_copy_backdrop_count(stage) == 2)
	_check("treatment SVG resolves through the imported resource path",
		ResourceLoader.exists(FRMCinematicArt.TREATMENT_ATLAS) and cinematic.atlas_available)
	_check("cinematic focus glow resolves through its imported resource path", focus_glow.texture != null)
	_check("opening subtitle, authored illustration and locally generated sound are ready",
		stage.state == "playing" and cues == ["patient_seen"]
		and stage.get_node("Title").text.contains("李长老")
		and stage.get_node("Story").text.contains("毒斑")
		and status_label.text == "李长老仍昏迷，可继续。"
		and ambient.stream is AudioStreamWAV and feedback.stream is AudioStreamWAV
		and ambient.bus == "Music" and feedback.bus == "SFX"
		and cinematic.atlas_available and cinematic.visible
		and handbook_body.text.contains("病情与处置记录")
		and not handbook_body.text.contains("互动")
		and not handbook_body.text.contains("既定事实")
		and caption_motion != null)
	var atmosphere := stage.get_node_or_null("CinematicArt/TreatmentAtmosphereTint") as ColorRect
	_check("the treatment stage adds a non-interactive color wash above its existing illustration",
		atmosphere != null and atmosphere.mouse_filter == Control.MOUSE_FILTER_IGNORE
		and atmosphere.get_parent() == cinematic)
	if atmosphere != null:
		stage.call("_process", FRMLiChangTreatmentStage.ATMOSPHERE_BLEND_SECONDS * 0.5)
		var opening_midpoint := atmosphere.color
		stage.call("_process", FRMLiChangTreatmentStage.ATMOSPHERE_BLEND_SECONDS * 0.5)
		_check("opening sickroom wash enters smoothly and settles on its muted tone",
			opening_midpoint.a > 0.0 and opening_midpoint.a < FRMLiChangTreatmentStage.BEAT_ATMOSPHERE[0].a
			and atmosphere.color.is_equal_approx(FRMLiChangTreatmentStage.BEAT_ATMOSPHERE[0]))
	_check("caption honors the saved large-text and high-contrast preferences",
		prefs != null and story.get_theme_font_size("font_size") == 20
		and story.get_theme_color("font_color") == Color.WHITE)
	_check("scene audio routes to the existing Music and SFX buses", ambient.bus == "Music" and feedback.bus == "SFX")
	var opening_tone := stage.call("_make_beat_tone", 22000, 0) as AudioStreamWAV
	var risk_tone := stage.call("_make_beat_tone", 22000, 1) as AudioStreamWAV
	var opening_tone_repeat := stage.call("_make_beat_tone", 22000, 0) as AudioStreamWAV
	_check("treatment beats use deterministic local tones over a quiet bed",
		opening_tone != null and risk_tone != null and opening_tone.data != risk_tone.data
		and opening_tone.data == opening_tone_repeat.data
		and feedback.stream is AudioStreamWAV and (feedback.stream as AudioStreamWAV).data == opening_tone.data
		and feedback.stream != stage.get("_feedback_base_stream"))
	_check("invalid beat tone inputs keep silent fallback available",
		stage.call("_make_beat_tone", 0, 0) == null
		and stage.call("_make_beat_tone", 22000, 99) == null)
	var art_size: Vector2 = cinematic.size
	_check("treatment artwork keeps the atlas 16:9 composition",
		absf(art_size.x / art_size.y - 16.0 / 9.0) < 0.005)
	_check_visual_cue(stage, "patient_seen", 0)
	caption_motion.advance(0.08)
	_check("caption enters through the scene-owned AnimationPlayer and stays readable", caption_motion.is_playing()
		and story.visible and story.modulate.a > 0.0 and story.modulate.a < 1.0)
	cinematic._process(0.1)
	_check("camera drift and soft transition are active during playback",
		cinematic.is_active and (stage.get_node("CinematicArt/CameraRig") as Control).scale.x > 1.0
		and (stage.get_node("CinematicArt/Transition") as ColorRect).color.a > 0.0)
	_check("stage has no Host reward or interaction controls",
		stage.get_node_or_null("Inspect") is Button and stage.get_node_or_null("Action") is Button
		and stage.get_node_or_null("Advance") is Button
		and stage.get_node_or_null("Reward") == null and stage.get_node_or_null("XP") == null)

	stage.get_node("Inspect").pressed.emit()
	_check("player can inspect a paraphrased case note", stage.get_node("HandbookBody").text.contains("门派人情"))
	caption_motion.advance(0.06)
	var animation_before_pause: float = stage.get("_animation_time")
	var camera_before_pause: Vector2 = (stage.get_node("CinematicArt/CameraRig") as Control).scale
	var caption_alpha_before_pause: float = story.modulate.a
	stage.pause_stage()
	_check("pause suspends camera motion and both procedural players", stage.state == "paused"
		and ambient.stream_paused and feedback.stream_paused and not cinematic.is_active
		and status_label.text == "演出已暂停。")
	cinematic._process(0.5)
	for _i in range(4):
		await get_tree().process_frame
	_check("paused camera composition remains frozen", (stage.get_node("CinematicArt/CameraRig") as Control).scale == camera_before_pause)
	_check("paused subtitle keyframes remain frozen", is_equal_approx(story.modulate.a, caption_alpha_before_pause))
	_check("drawn treatment animation remains frozen while paused",
		is_equal_approx(float(stage.get("_animation_time")), animation_before_pause))
	stage.resume_stage()
	caption_motion.advance(0.2)
	_check("resume restores the same patient beat and camera motion", stage.state == "playing"
		and int(stage.get("_beat")) == 0 and cinematic.is_active
		and is_equal_approx(story.modulate.a, 1.0))
	stage.get_node("Sound").pressed.emit()
	_check("sound can be muted without hiding the notes or subtitle",
		stage.get_node("Sound").text == "声景：关" and ambient.stream_paused
		and stage.get_node("Story").text.contains("毒斑"))
	stage.get_node("Sound").pressed.emit()
	_check("sound can be restored", stage.get_node("Sound").text == "声景：开" and not ambient.stream_paused)

	stage.get_node("Advance").pressed.emit()
	_check("risk disclosure precedes the family decision", int(stage.get("_beat")) == 1
		and stage.get_node("Story").text.contains("一半")
		and status_label.text == "已说明救治风险，可继续。")
	_check("risk beat changes to its lower, unresolved cue tone",
		feedback.stream is AudioStreamWAV and (feedback.stream as AudioStreamWAV).data == risk_tone.data
		and (feedback.stream as AudioStreamWAV).data != opening_tone.data)
	_check_visual_cue(stage, "risk_explained", 1)
	stage.get_node("Advance").pressed.emit()
	_check("Li Shi's consent and guarantee are explicit and fixed", int(stage.get("_beat")) == 2
		and stage.get_node("Story").text.contains("李氏")
		and stage.get_node("Story").text.contains("主动同意")
		and status_label.text == "李氏已作决定，可继续。")
	_check_visual_cue(stage, "family_consents", 2)
	stage.get_node("Advance").pressed.emit()
	_check("medicine administration follows consent", int(stage.get("_beat")) == 3
		and stage.get_node("Story").text.contains("由李氏喂下")
		and stage.get_node("Advance").disabled
		and status_label.text == "观察初期药效。")
	_check_visual_cue(stage, "medicine_given", 3)
	stage.call("_advance_camera_focus", FRMLiChangTreatmentStage.MEDICINE_CLOSEUP_SECONDS * 0.5)
	var medicine_focus_midpoint := cinematic.scale.x
	stage.call("_advance_camera_focus", FRMLiChangTreatmentStage.MEDICINE_CLOSEUP_SECONDS * 0.5)
	_check("the medicine handoff gets a short stage-local close-up centered on the bedside action",
		medicine_focus_midpoint > 1.0 and medicine_focus_midpoint < FRMLiChangTreatmentStage.MEDICINE_CLOSEUP_SCALE
		and is_equal_approx(cinematic.scale.x, FRMLiChangTreatmentStage.MEDICINE_CLOSEUP_SCALE)
		and cinematic.pivot_offset.is_equal_approx(Vector2(
			cinematic.size.x * FRMLiChangTreatmentStage.MEDICINE_FOCUS_POINT.x,
			cinematic.size.y * FRMLiChangTreatmentStage.MEDICINE_FOCUS_POINT.y)))
	if atmosphere != null:
		stage.call("_process", FRMLiChangTreatmentStage.ATMOSPHERE_BLEND_SECONDS * 0.5)
		var medicine_midpoint := atmosphere.color
		stage.call("_process", FRMLiChangTreatmentStage.ATMOSPHERE_BLEND_SECONDS * 0.5)
		_check("warm medicine observation settles on its own gentle treatment wash",
			medicine_midpoint.a > 0.0 and not medicine_midpoint.is_equal_approx(FRMLiChangTreatmentStage.BEAT_ATMOSPHERE[3])
			and atmosphere.color.is_equal_approx(FRMLiChangTreatmentStage.BEAT_ATMOSPHERE[3]))
		await _capture_preview_frame("medicine_given")
	stage.call("_advance")
	_check("medicine observation cannot be skipped through the local interaction gate", int(stage.get("_beat")) == 3)
	stage.get_node("Action").pressed.emit()
	_check("medicine observation does not claim a cure", int(stage.get("_action_steps")) == 1
		and stage.get_node("Detail").text.contains("毒斑略有消退")
		and stage.get_node("Detail").text.contains("仍然昏迷")
		and status_label.text == "初期观察完成；李长老仍未醒来，可继续。")
	stage.get_node("Advance").pressed.emit()
	_check("residual poison follows the limited initial improvement", int(stage.get("_beat")) == 4
		and stage.get_node("Story").text.contains("余毒仍在")
		and int(stage.get("_action_steps")) == 0
		and status_label.text == "针序步骤 · 0/3"
		and stage.get_node("Action").text == "针序步骤 · 0/3")
	_check_visual_cue(stage, "residual_toxin_found", 4)
	if atmosphere != null:
		stage.call("_process", FRMLiChangTreatmentStage.ATMOSPHERE_BLEND_SECONDS * 0.5)
		var residual_midpoint := atmosphere.color
		stage.call("_process", FRMLiChangTreatmentStage.ATMOSPHERE_BLEND_SECONDS * 0.5)
		_check("the unresolved toxin cue shifts from warm medicine to a distinct green tint",
			not residual_midpoint.is_equal_approx(FRMLiChangTreatmentStage.BEAT_ATMOSPHERE[3])
			and atmosphere.color.is_equal_approx(FRMLiChangTreatmentStage.BEAT_ATMOSPHERE[4]))
		_check("the bedside close-up releases when the stage returns to the unresolved residual-toxin scene",
			is_equal_approx(cinematic.scale.x, 1.0)
			and cinematic.pivot_offset.is_equal_approx(cinematic.size * 0.5))
		await _capture_preview_frame("residual_toxin")
	for _i in range(3):
		stage.get_node("Action").pressed.emit()
	_check("needle motions are local-only and have no skill check", int(stage.get("_action_steps")) == 3
		and stage.get_node("Detail").text.contains("以内力相助")
		and not stage.get_node("Advance").disabled
		and status_label.text == "针序步骤已完成，可继续。"
		and stage.get_node("Action").text == "针序步骤 · 3/3")
	stage.get_node("Advance").pressed.emit()
	_check("the closed-door wait follows the treatment sequence", int(stage.get("_beat")) == 5
		and stage.get_node("Story").text.contains("久久无声")
		and status_label.text == "门外等候 · 0/3")
	_check_visual_cue(stage, "quiet_wait", 5)
	await _capture_preview_frame("quiet_wait")
	for _i in range(3):
		stage.get_node("Action").pressed.emit()
	_check("waiting cannot become a failure timer", int(stage.get("_action_steps")) == 3
		and stage.get_node("Detail").text.contains("门外仍在等候消息")
		and status_label.text == "等候结束，可继续。")
	stage.get_node("Advance").pressed.emit()
	_check("fixed toxin-removal result comes after the wait", int(stage.get("_beat")) == 6
		and stage.get_node("Story").text.contains("余毒已清")
		and stage.get_node("Story").text.contains("翌日才会醒来")
		and status_label.text == "余毒已清，李长老仍需休息。")
	_check_visual_cue(stage, "treatment_confirmed", 6)
	_check("the recovering patient remains still during the treatment result", is_zero_approx(float(stage.call("_patient_breath_offset"))))
	stage.get_node("Advance").pressed.emit()
	_check("family confirmation follows the fixed cure", int(stage.get("_beat")) == 7
		and stage.get_node("Story").text.contains("调养药方")
		and status_label.text == "李氏已复查，可结束救治。")
	_check_visual_cue(stage, "family_rechecks_patient", 7)
	stage.set("_animation_time", 0.0)
	_check("quiet breathing begins only in the next-day recheck scene",
		is_zero_approx(float(stage.call("_patient_breath_offset"))))
	stage.call("_process", 0.5)
	var recheck_breath := float(stage.call("_patient_breath_offset"))
	_check("Li Chang stays asleep while the blanket shows a subtle breathing motion", recheck_breath > 0.75)
	stage.pause_stage()
	var paused_recheck_time := float(stage.get("_animation_time"))
	stage.call("_process", 0.5)
	_check("the recheck breathing animation pauses with its Stage", is_equal_approx(float(stage.get("_animation_time")), paused_recheck_time))
	stage.resume_stage()
	await _capture_preview_frame("family_recheck")
	stage.get_node("Inspect").pressed.emit()
	_check("follow-up handout describes the observed residue without granting items",
		stage.get_node("HandbookBody").text.contains("黑色毒血")
		and stage.get_node_or_null("Reward") == null)
	stage.get_node("Advance").pressed.emit()
	_check("complete performance emits completed only at its authored end", outcomes == ["completed"] and stage.state == "completed")
	_check("completed status does not invite another advance", status_label.text == "救治已结束。"
		and not status_label.text.contains("可继续"))
	_check("completed performance hides all artwork-specific reading backdrops",
		_visible_copy_backdrop_count(stage) == 0)
	_check("presentation emitted no Host checkpoint or gameplay outcome", interactions.is_empty())
	stage.skip_stage()
	stage.abort_stage()
	_check("completed result cannot be returned again by later terminal calls",
		outcomes == ["completed"] and stage.state == "completed" and interactions.is_empty())
	stage.cleanup_stage()
	_check("cleanup resets the same instance for replay", stage.state == "detached"
		and int(stage.get("_beat")) == 0 and int(stage.get("_action_steps")) == 0
		and _visible_copy_backdrop_count(stage) == 0
		and cinematic.current_cue.is_empty() and not cinematic.visible and not cinematic.is_active
		and cinematic.mouse_filter == Control.MOUSE_FILTER_IGNORE)
	stage.prepare({"event_id": FRMLiChangTreatmentStage.EVENT_ID, "token": "replay:skipped"}, null, {})
	await get_tree().process_frame
	cues.clear()
	stage.play_stage()
	stage.get_node("Sound").pressed.emit()
	stage.skip_stage()
	_check("skip ends as skipped rather than successful completion", stage.state == "skipped"
		and outcomes == ["completed", "skipped"] and cues == ["patient_seen"]
		and status_label.text == "演出已跳过。" and not status_label.text.contains("可继续")
		and _visible_copy_backdrop_count(stage) == 0
		and not ambient.playing and not feedback.playing and not cinematic.visible and not cinematic.is_active)
	stage.skip_stage()
	_check("muted read-only replay still returns one skipped result",
		outcomes == ["completed", "skipped"] and interactions.is_empty()
		and not ambient.playing and not feedback.playing and not ambient.stream_paused and not feedback.stream_paused)
	stage.cleanup_stage()
	stage.prepare({"event_id": FRMLiChangTreatmentStage.EVENT_ID, "token": "replay:aborted"}, null, {})
	await get_tree().process_frame
	stage.play_stage()
	stage.abort_stage()
	_check("abort remains distinct from both completion and skip", stage.state == "aborted"
		and outcomes == ["completed", "skipped", "aborted"]
		and status_label.text == "演出已中止。" and not status_label.text.contains("可继续")
		and _visible_copy_backdrop_count(stage) == 0
		and not ambient.playing and not feedback.playing and not cinematic.visible and not cinematic.is_active)
	stage.cleanup_stage()
	stage.cleanup_stage()
	_check("cleanup is idempotent", stage.state == "detached")
	stage.queue_free()
	await get_tree().process_frame

	var silent_tokens: Array[String] = []
	var silent: NPSStage = await _make_stage(packed, "contract:silent", silent_tokens, 0)
	if silent != null:
		silent.play_stage()
		var silent_fallback := silent.get_node("SoundFallback") as Label
		var silent_ambient := silent.get_node("ProceduralSound") as AudioStreamPlayer
		_check("invalid local audio falls back to captions, handbook and code-drawn art",
			silent_fallback.visible and silent_fallback.text.contains("仍可继续")
			and silent_ambient.stream == null and silent.get_node("Story").text.contains("毒斑"))
		silent.abort_stage()
		_check("fallback abort does not report treatment completion", silent.state == "aborted")
		silent.cleanup_stage()
		silent.queue_free()
		await get_tree().process_frame

	var art_fallback: NPSStage = await _make_stage(packed, "contract:visual-fallback", [], -1,
		"res://content/narrative/visuals/missing_li_atlas.svg")
	if art_fallback != null:
		art_fallback.play_stage()
		_check("drawn-art fallback keeps its existing panels without duplicate reading backdrops",
			_visible_copy_backdrop_count(art_fallback) == 0)
		_check("missing illustration falls back to its local drawn scene without blocking sound or subtitles",
			not (art_fallback.get_node("CinematicArt") as FRMCinematicArt).atlas_available
			and art_fallback.get_node("SoundFallback").text.contains("视效资源不可用")
			and art_fallback.get_node("ProceduralSound").stream is AudioStreamWAV
			and art_fallback.get_node("Story").text.contains("毒斑"))
		var fallback_atmosphere := art_fallback.get_node_or_null("CinematicArt/TreatmentAtmosphereTint") as ColorRect
		if fallback_atmosphere != null:
			art_fallback.call("_process", FRMLiChangTreatmentStage.ATMOSPHERE_BLEND_SECONDS)
			_check("drawn-art fallback uses the same opening mood wash",
				fallback_atmosphere.color.is_equal_approx(FRMLiChangTreatmentStage.BEAT_ATMOSPHERE[0]))
			await _capture_preview_frame("fallback_opening")
		var art_fallback_cues: Array[String] = []
		art_fallback.cue_reached.connect(func(cue: String, _token: String) -> void: art_fallback_cues.append(cue))
		art_fallback.get_node("Advance").pressed.emit()
		_check("visual fallback still accepts the existing player-paced cue transition",
			art_fallback_cues == ["risk_explained"] and int(art_fallback.get("_beat")) == 1)
		art_fallback.abort_stage()
		art_fallback.cleanup_stage()
		art_fallback.queue_free()
		await get_tree().process_frame

	_finish()

func _make_stage(packed: PackedScene, token: String, ready_tokens: Array[String], sample_rate: int = -1, atlas_path_override: String = "") -> NPSStage:
	var stage := packed.instantiate() as NPSStage
	if stage == null:
		_check("candidate scene retains a typed NPSStage root", false)
		return null
	if sample_rate >= 0:
		stage.set("sound_sample_rate", sample_rate)
	if not atlas_path_override.is_empty():
		stage.get_node("CinematicArt").set("atlas_path_override", atlas_path_override)
	add_child(stage)
	stage.ready_for_play.connect(func(ready_token: String) -> void: ready_tokens.append(ready_token))
	stage.prepare({"event_id": FRMLiChangTreatmentStage.EVENT_ID, "map_id": FRMLiChangTreatmentStage.MAP_ID, "token": token}, null, {})
	await get_tree().process_frame
	_check("valid local preparation reaches Ready", stage.state == "ready")
	return stage

func _check_visual_cue(stage: NPSStage, cue: String, frame_index: int) -> void:
	var cinematic := stage.get_node("CinematicArt") as FRMCinematicArt
	var backdrop := stage.get_node("CinematicArt/CameraRig/Backdrop") as TextureRect
	if cinematic.trial_frames.has(cue):
		_check("private trial still keeps the existing reading backdrops visible",
			cinematic.visible and cinematic.atlas_available and _visible_copy_backdrop_count(stage) >= 2)
	var atlas_frame := backdrop.texture as AtlasTexture if backdrop.texture is AtlasTexture else null
	var expected_region := Rect2(Vector2((frame_index % 2) * 640, int(frame_index / 2) * 360), Vector2(640, 360))
	if cinematic.trial_frames.has(cue):
		var high_resolution_trial := (cue == "residual_toxin_found" and OS.get_environment("FRM_NPS_LICHANG_LC05_VIEWPORT_TRIAL") == "1") or (cue in ["medicine_given", "quiet_wait"] and OS.get_environment("FRM_NPS_LICHANG_LC04_LC06_VIEWPORT_TRIAL") == "1")
		var expected_trial_size := Vector2(1024, 576) if high_resolution_trial else Vector2(306, 172)
		_check("private cue art replaces %s in the existing cinematic layer" % cue,
			cinematic.atlas_available and cinematic.current_cue == cue
			and backdrop.texture == cinematic.trial_frames[cue]
			and backdrop.texture.get_size() == expected_trial_size)
	else:
		_check("cue art maps %s to its existing atlas frame" % cue,
			cinematic.atlas_available and cinematic.current_cue == cue and atlas_frame != null
			and atlas_frame.region == expected_region)

func _capture_preview_frame(label: String) -> void:
	var capture_dir := OS.get_environment("FRM_LI_TREATMENT_CAPTURE_DIR")
	if capture_dir.is_empty():
		return
	await get_tree().create_timer(0.26).timeout
	await get_tree().process_frame
	await get_tree().process_frame
	var image := get_viewport().get_texture().get_image()
	var path := capture_dir.path_join("li-treatment-%s.png" % label)
	var result := image.save_png(path)
	_check("Godot viewport capture saved for %s" % label, result == OK and image.get_width() > 0)
	print("FRM_LI_CHANG_TREATMENT_CAPTURE ", path, " ", image.get_width(), "x", image.get_height())
	await get_tree().create_timer(0.32).timeout
	await get_tree().process_frame
	var settled_image := get_viewport().get_texture().get_image()
	var settled_path := capture_dir.path_join("li-treatment-%s-settled.png" % label)
	var settled_result := settled_image.save_png(settled_path)
	_check("Godot settled capture saved for %s" % label, settled_result == OK and settled_image.get_width() > 0)
	print("FRM_LI_CHANG_TREATMENT_CAPTURE ", settled_path, " ", settled_image.get_width(), "x", settled_image.get_height())

func _finish() -> void:
	await AUDIO_EXIT_QUIESCENCE.stop_and_drain(get_tree())
	print("FRM_LI_CHANG_TREATMENT_RESULT passed=", _passed, " failed=", _failures.size())
	get_tree().quit(0 if _failures.is_empty() else 2)

func _visible_copy_backdrop_count(stage: NPSStage) -> int:
	var backdrops: Array = stage.get("_trial_copy_backdrops")
	var count := 0
	for backdrop in backdrops:
		if backdrop is ColorRect and (backdrop as ColorRect).visible:
			count += 1
	return count
