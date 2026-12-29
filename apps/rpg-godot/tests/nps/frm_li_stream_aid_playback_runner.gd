extends Node
## Exercises the authored visual, audio, interaction and fixed outcome sequence.

const DOT02_ART_TRIAL_ENV := "FRM_NPS_LI_STREAM_DOT02_TRIAL"
const DOT02_ART_TRIAL_PATH := "internal_art/nps-li-stream-dot02/outputs/li_stream_l01b_dry_bank_338x208_v01.png"
const DOT02_ART_TRIAL_SHA256 := "b636600b2b448b06f9f4e6a7f6b78862b7e72e4ee09306029b3302a79715e21d"
const DOT02_ART_TRIAL_SIZE := Vector2i(338, 208)
const WATERMASK_DOT01_ART_TRIAL_ENV := "FRM_NPS_LI_STREAM_WATERMASK_DOT01_TRIAL"
const WATERMASK_DOT01_ART_TRIAL_PATH := "internal_art/nps-li-stream-watermask-dot01/outputs/l01b_water_allowmask_338x208_v01.png"
const WATERMASK_DOT01_ART_TRIAL_SHA256 := "fdd53c96094dca2762b24d6a729580432c39b7c754dbe2b47011a4fcb72421f3"
const WATERMASK_DOT01_ART_TRIAL_SIZE := Vector2i(338, 208)
const PRIVATE_ART_TRIAL_LOADER = preload("res://scripts/frm/reuse/frm_private_art_trial_loader.gd")
const AUDIO_EXIT_QUIESCENCE = preload("res://tests/support/audio_exit_quiescence.gd")

var _passed := 0
var _failures: Array[String] = []

func _ready() -> void:
	call_deferred("_run")

func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("FRM_LI_PLAYBACK_PASS ", label)
	else:
		_failures.append(label)
		push_error("FRM_LI_PLAYBACK_FAIL " + label)

func _run() -> void:
	var previous_dot02_environment := OS.get_environment(DOT02_ART_TRIAL_ENV)
	var previous_watermask_environment := OS.get_environment(WATERMASK_DOT01_ART_TRIAL_ENV)
	OS.unset_environment(DOT02_ART_TRIAL_ENV)
	OS.unset_environment(WATERMASK_DOT01_ART_TRIAL_ENV)
	var packed: PackedScene = load("res://scenes/nps/frm_li_stream_aid.tscn") as PackedScene
	if packed == null:
		_check("stable authored scene loads", false)
		_restore_art_environments(previous_dot02_environment, previous_watermask_environment)
		_finish()
		return
	var stage: NPSStage = packed.instantiate() as NPSStage
	if stage == null:
		_check("scene can instantiate a typed NPSStage", false)
		_restore_art_environments(previous_dot02_environment, previous_watermask_environment)
		_finish()
		return
	add_child(stage)
	var cues: Array[String] = []
	var interactions: Array[String] = []
	var outcomes: Array[String] = []
	stage.cue_reached.connect(func(cue: String, _token: String) -> void: cues.append(cue))
	stage.interaction_requested.connect(func(checkpoint: String, _value: String, _token: String) -> void: interactions.append(checkpoint))
	stage.presentation_finished.connect(func(outcome: String, _token: String) -> void: outcomes.append(outcome))
	stage.prepare({"event_id": "frm_event_li_stream_aid", "token": "playback:li-stream"}, null, {})
	await get_tree().process_frame
	_check("Li stream DOT02 trial is opt-in and the default remains procedural",
		stage.get("_dot02_background") == null
		and stage.get("_watermask_dot01_texture") == null
		and stage.get("_watermask_dot01_overlay") == null
		and stage.call("_uses_procedural_parting_ground_stroke")
		and FRMLiStreamAidStage.DOT02_ART_TRIAL_ENV == DOT02_ART_TRIAL_ENV
		and FRMLiStreamAidStage.DOT02_ART_TRIAL_PATH == DOT02_ART_TRIAL_PATH
		and FRMLiStreamAidStage.DOT02_ART_TRIAL_SHA256 == DOT02_ART_TRIAL_SHA256
		and FRMLiStreamAidStage.DOT02_ART_TRIAL_SIZE == DOT02_ART_TRIAL_SIZE
		and FRMLiStreamAidStage.WATERMASK_DOT01_ART_TRIAL_ENV == WATERMASK_DOT01_ART_TRIAL_ENV
		and FRMLiStreamAidStage.WATERMASK_DOT01_ART_TRIAL_PATH == WATERMASK_DOT01_ART_TRIAL_PATH
		and FRMLiStreamAidStage.WATERMASK_DOT01_ART_TRIAL_SHA256 == WATERMASK_DOT01_ART_TRIAL_SHA256
		and FRMLiStreamAidStage.WATERMASK_DOT01_ART_TRIAL_SIZE == WATERMASK_DOT01_ART_TRIAL_SIZE
		and FRMLiStreamAidStage.STREAM_PANEL_RECT == Rect2(18, 62, 338, 208))
	var project_root := ProjectSettings.globalize_path("res://")
	var missing_root := OS.get_user_data_dir().path_join("r2r-li-stream-dot02-missing-%d" % Time.get_ticks_usec())
	OS.set_environment(DOT02_ART_TRIAL_ENV, "1")
	stage.call("_load_dot02_background", missing_root)
	OS.set_environment(WATERMASK_DOT01_ART_TRIAL_ENV, "1")
	stage.call("_load_watermask_dot01", missing_root)
	_check("missing DOT02 sidecar falls back to the original procedural environment",
		stage.get("_dot02_background") == null
		and stage.get("_watermask_dot01_texture") == null
		and stage.call("_uses_procedural_parting_ground_stroke"))
	var wrong_sha := PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
		DOT02_ART_TRIAL_ENV, DOT02_ART_TRIAL_PATH,
		"0000000000000000000000000000000000000000000000000000000000000000",
		DOT02_ART_TRIAL_SIZE, project_root)
	_check("existing private loader rejects an incorrect DOT02 SHA without replacing fallback",
		wrong_sha == null and stage.get("_dot02_background") == null)
	var wrong_size := PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
		DOT02_ART_TRIAL_ENV, DOT02_ART_TRIAL_PATH, DOT02_ART_TRIAL_SHA256,
		Vector2i(337, 208), project_root)
	_check("existing private loader rejects DOT02 dimensions outside the pinned 338x208 size",
		wrong_size == null and stage.get("_dot02_background") == null)
	var fixture_root := OS.get_user_data_dir().path_join("r2r-li-stream-dot02-corrupt-%d" % Time.get_ticks_usec())
	var fixture_path := fixture_root.path_join(DOT02_ART_TRIAL_PATH)
	var fixture_directory := fixture_path.get_base_dir()
	var fixture_mkdir := DirAccess.make_dir_recursive_absolute(fixture_directory)
	var corrupt_file: FileAccess = null
	if fixture_mkdir == OK or fixture_mkdir == ERR_ALREADY_EXISTS:
		corrupt_file = FileAccess.open(fixture_path, FileAccess.WRITE)
	if corrupt_file != null:
		corrupt_file.store_buffer(PackedByteArray([0x89, 0x50, 0x4e, 0x47, 0x00, 0x01]))
		corrupt_file.close()
	stage.call("_load_dot02_background", fixture_root)
	_check("damaged DOT02 sidecar is rejected and the procedural environment remains available",
		corrupt_file != null and stage.get("_dot02_background") == null)
	if corrupt_file != null:
		DirAccess.remove_absolute(fixture_path)
		for directory_path in [
			fixture_directory,
			fixture_root.path_join("internal_art/nps-li-stream-dot02"),
			fixture_root.path_join("internal_art"),
			fixture_root
		]:
			DirAccess.remove_absolute(directory_path)
	var valid_dot02: Texture2D = null
	stage.call("_load_dot02_background", project_root)
	valid_dot02 = stage.get("_dot02_background") as Texture2D
	_check("pinned DOT02 background loads at native 338x208 panel size",
		valid_dot02 != null and Vector2i(valid_dot02.get_size()) == DOT02_ART_TRIAL_SIZE
		and FRMLiStreamAidStage.STREAM_PANEL_RECT.size == Vector2(338, 208)
		and not stage.call("_uses_procedural_parting_ground_stroke"))
	if valid_dot02 != null:
		stage.queue_redraw()
	var watermask_sidecar_path := project_root.path_join(WATERMASK_DOT01_ART_TRIAL_PATH)
	var watermask_sidecar_exists := FileAccess.file_exists(watermask_sidecar_path)
	var valid_watermask := stage.get("_watermask_dot01_texture") as Texture2D
	if watermask_sidecar_exists:
		_check("pinned water permission mask is loaded only over its accepted DOT02 parent",
			valid_watermask != null and Vector2i(valid_watermask.get_size()) == WATERMASK_DOT01_ART_TRIAL_SIZE
			and stage.get("_dot02_background") == valid_dot02
			and _watermask_permissions_valid(valid_watermask))
		var glint_overlay := stage.get("_watermask_dot01_overlay") as TextureRect
		var glint_material := stage.get("_watermask_dot01_material") as ShaderMaterial
		var glint_shader := load("res://scripts/nps/stages/frm_li_stream_water_glint.gdshader") as Shader
		var glint_shader_code := glint_shader.code if glint_shader != null else ""
		_check("glint overlay matches the stream panel, ignores input, and shades alpha only at low opacity",
			glint_overlay != null and glint_overlay.texture == valid_watermask
			and glint_overlay.position == FRMLiStreamAidStage.STREAM_PANEL_RECT.position
			and glint_overlay.size == FRMLiStreamAidStage.STREAM_PANEL_RECT.size
			and glint_overlay.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST
			and glint_overlay.mouse_filter == Control.MOUSE_FILTER_IGNORE
			and glint_material != null and glint_overlay.material == glint_material
			and glint_shader_code.contains("texture(TEXTURE, UV).a")
			and not glint_shader_code.contains("TIME")
			and not glint_shader_code.contains(".rgb")
			and glint_shader_code.contains("* 0.14"))
	else:
		print("FRM_LI_WATERMASK_ON_NOT_VERIFIED reason=private_sidecar_absent")
	var wrong_watermask_sha := PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
		WATERMASK_DOT01_ART_TRIAL_ENV, WATERMASK_DOT01_ART_TRIAL_PATH,
		"0000000000000000000000000000000000000000000000000000000000000000",
		WATERMASK_DOT01_ART_TRIAL_SIZE, project_root)
	_check("existing private loader rejects watermask SHA mismatch",
		wrong_watermask_sha == null and stage.get("_dot02_background") == valid_dot02)
	var wrong_watermask_size := PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
		WATERMASK_DOT01_ART_TRIAL_ENV, WATERMASK_DOT01_ART_TRIAL_PATH,
		WATERMASK_DOT01_ART_TRIAL_SHA256, Vector2i(337, 208), project_root)
	_check("existing private loader rejects watermask size mismatch",
		wrong_watermask_size == null and stage.get("_dot02_background") == valid_dot02)
	stage.call("_load_watermask_dot01", missing_root)
	_check("missing watermask leaves the valid static parent untouched",
		stage.get("_watermask_dot01_texture") == null and stage.get("_dot02_background") == valid_dot02
		and (not is_instance_valid(stage.get("_watermask_dot01_overlay"))
		or not (stage.get("_watermask_dot01_overlay") as TextureRect).visible))
	var bad_mask_root := OS.get_user_data_dir().path_join("r2r-li-watermask-corrupt-%d" % Time.get_ticks_usec())
	var bad_mask_path := bad_mask_root.path_join(WATERMASK_DOT01_ART_TRIAL_PATH)
	var bad_mask_directory := bad_mask_path.get_base_dir()
	var bad_mask_mkdir := DirAccess.make_dir_recursive_absolute(bad_mask_directory)
	var bad_mask_file: FileAccess = null
	if bad_mask_mkdir == OK or bad_mask_mkdir == ERR_ALREADY_EXISTS:
		bad_mask_file = FileAccess.open(bad_mask_path, FileAccess.WRITE)
	if bad_mask_file != null:
		bad_mask_file.store_buffer(PackedByteArray([0x89, 0x50, 0x4e, 0x47, 0x00, 0x01]))
		bad_mask_file.close()
	stage.call("_load_watermask_dot01", bad_mask_root)
	_check("corrupted watermask is rejected while the accepted parent remains stable",
		bad_mask_file != null and stage.get("_watermask_dot01_texture") == null
		and stage.get("_dot02_background") == valid_dot02)
	if bad_mask_file != null:
		DirAccess.remove_absolute(bad_mask_path)
		for directory_path in [
			bad_mask_directory,
			bad_mask_root.path_join("internal_art/nps-li-stream-watermask-dot01"),
			bad_mask_root.path_join("internal_art"),
			bad_mask_root
		]:
			DirAccess.remove_absolute(directory_path)
	OS.set_environment(DOT02_ART_TRIAL_ENV, "0")
	stage.call("_load_dot02_background", project_root)
	_check("watermask cannot outlive or animate without its parent trial",
		stage.get("_dot02_background") == null and stage.get("_watermask_dot01_texture") == null
		and (not is_instance_valid(stage.get("_watermask_dot01_overlay"))
		or not (stage.get("_watermask_dot01_overlay") as TextureRect).visible))
	OS.set_environment(DOT02_ART_TRIAL_ENV, "1")
	stage.call("_load_dot02_background", project_root)
	valid_watermask = stage.get("_watermask_dot01_texture") as Texture2D
	if watermask_sidecar_exists:
		_check("reloading the accepted parent and permission mask restores the local overlay",
			valid_watermask != null and _watermask_permissions_valid(valid_watermask))
	var ink_ui = load("res://scripts/ui/frm_ui_ink_trial.gd")
	var story_label := stage.get_node("Story") as Label
	var detail_label := stage.get_node("Detail") as Label
	var status_label := stage.get_node("Status") as Label
	var action_button := stage.get_node("Action") as Button
	var inspect_button := stage.get_node("Inspect") as Button
	var sound_button := stage.get_node("Sound") as Button
	var skip_button := stage.get_node("Skip") as Button
	var advance_button := stage.get_node("Advance") as Button
	var ui_buttons: Array[Button] = [action_button, inspect_button, sound_button, skip_button, advance_button]
	var user_prefs = Globals.user_prefs
	var saved_scale: float = user_prefs.ui_text_scale if user_prefs != null else 1.0
	var saved_contrast: bool = user_prefs.high_contrast_ui if user_prefs != null else false
	stage.apply_accessibility_preferences(1.0, false)
	var expected_paper_buttons := true
	for button: Button in ui_buttons:
		expected_paper_buttons = expected_paper_buttons and button.has_theme_stylebox_override("normal") == ink_ui.enabled()
	_check("Li stream buttons use the private paper kit only when its trial is enabled", expected_paper_buttons)
	if ink_ui.enabled():
		_check("Li stream story and detail use readable ink on paper",
			story_label.get_theme_color("font_color") == ink_ui.INK
			and detail_label.get_theme_color("font_color") == ink_ui.INK
			and advance_button.get_theme_color("font_color") == ink_ui.INK)
	stage.apply_accessibility_preferences(1.4, true)
	var native_high_contrast := true
	for button: Button in ui_buttons:
		native_high_contrast = native_high_contrast and not button.has_theme_stylebox_override("normal")
	_check("high contrast restores native Li stream controls and light captions",
		native_high_contrast and stage.get("_paper_high_contrast")
		and story_label.get_theme_font_size("font_size") == 22
		and detail_label.get_theme_font_size("font_size") == 18
		and story_label.get_theme_color("font_color") == Color.WHITE
		and detail_label.get_theme_color("font_color") == Color.WHITE)
	stage.apply_accessibility_preferences(1.4, false)
	stage.set("state", "playing")
	for beat_index in range(7):
		stage.set("_beat", beat_index)
		stage.set("_inspection_index", 0)
		stage.set("_detail", "")
		stage.call("_refresh")
		await get_tree().process_frame
		_check("Li stream body fits before detail at 140 percent on beat %d" % beat_index,
			story_label.get_line_count() == story_label.get_visible_line_count()
			and story_label.position.y + story_label.get_minimum_size().y <= detail_label.position.y)
		_check("Li stream story and progress copy stay in player-facing language on beat %d" % beat_index,
			not story_label.text.contains("玩家") and not story_label.text.contains("分镜")
			and not story_label.text.contains("源事实") and not status_label.text.contains("玩家")
			and not status_label.text.contains("分镜") and not status_label.text.contains("源事实"))
		for _detail_variant in range(2):
			stage.call("_inspect")
			await get_tree().process_frame
			_check("Li stream detail fits paper bounds at 140 percent on beat %d" % beat_index,
				detail_label.get_line_count() == detail_label.get_visible_line_count()
				and detail_label.position.y + detail_label.get_minimum_size().y <= 294.0)
			_check("Li stream inspection uses story language on beat %d" % beat_index,
				not detail_label.text.contains("玩家") and not detail_label.text.contains("分镜")
				and not detail_label.text.contains("舞台互动") and not detail_label.text.contains("原著")
				and not detail_label.text.contains("奖励") and not detail_label.text.contains("经验值"))
	stage.set("_beat", 5)
	stage.set("_response_steps", 1)
	stage.call("_act")
	await get_tree().process_frame
	_check("longest generated response detail fits at 140 percent",
		detail_label.get_line_count() == detail_label.get_visible_line_count()
		and detail_label.position.y + detail_label.get_minimum_size().y <= 294.0)
	var buttons_stay_in_bottom_row := true
	for button: Button in ui_buttons:
		buttons_stay_in_bottom_row = (
			buttons_stay_in_bottom_row and button.position.y == 311.0
			and button.position.y + button.size.y <= stage.size.y
		)
	_check("existing continue and action row stays in the viewport at 140 percent", buttons_stay_in_bottom_row)
	stage.set("state", "ready")
	stage.set("_beat", 0)
	stage.set("_inspection_index", 0)
	stage.set("_response_steps", 0)
	stage.set("_feedback_strength", 0.0)
	stage.set("_detail", "")
	stage.call("_refresh")
	stage.apply_accessibility_preferences(saved_scale, saved_contrast)
	stage.play_stage()
	_check("opens on creek arrival with locally generated sound", stage.state == "playing"
		and stage.get_node("Title").text.contains("小溪")
		and status_label.text.contains("循声靠近")
		and stage.get_node("ProceduralSound").stream is AudioStreamWAV)
	var watermask_active := watermask_sidecar_exists and stage.get("_watermask_dot01_texture") != null
	if watermask_active:
		var active_glint_material := stage.get("_watermask_dot01_material") as ShaderMaterial
		var phase_at_play := float(active_glint_material.get_shader_parameter("phase"))
		_check("accepted water glint is visible only while its Stage is playing",
			(stage.get("_watermask_dot01_overlay") as TextureRect).visible
			and is_equal_approx(phase_at_play, float(stage.get("_animation_time"))))
		for _i in range(3):
			await get_tree().process_frame
		_check("water glint phase follows the existing Stage animation clock",
			float(active_glint_material.get_shader_parameter("phase")) > phase_at_play
			and is_equal_approx(float(active_glint_material.get_shader_parameter("phase")), float(stage.get("_animation_time"))))
	_check("source-grounded subtitle is present without copied prose", stage.get_node("Story").text.contains("呻吟")
		and not stage.get_node("Story").text.contains("一字一字"))

	var animation_before_pause: float = stage.get("_animation_time")
	var glint_phase_before_pause := 0.0
	if watermask_active:
		glint_phase_before_pause = float((stage.get("_watermask_dot01_material") as ShaderMaterial).get_shader_parameter("phase"))
	stage.pause_stage()
	_check("pause suspends the soundscape and interactive Stage", stage.state == "paused"
		and stage.get_node("ProceduralSound").stream_paused)
	for _i in range(4):
		await get_tree().process_frame
	_check("drawn water animation does not advance while paused",
		is_equal_approx(float(stage.get("_animation_time")), animation_before_pause))
	if watermask_active:
		var paused_glint := stage.get("_watermask_dot01_overlay") as TextureRect
		var paused_material := stage.get("_watermask_dot01_material") as ShaderMaterial
		_check("permission-masked glint freezes in place while paused and still ignores input",
			paused_glint.visible and paused_glint.mouse_filter == Control.MOUSE_FILTER_IGNORE
			and is_equal_approx(float(paused_material.get_shader_parameter("phase")), glint_phase_before_pause)
			and is_equal_approx(float(paused_material.get_shader_parameter("phase")), float(stage.get("_animation_time"))))
	stage.resume_stage()
	_check("resume restores the same beat", stage.state == "playing" and int(stage.get("_beat")) == 0)
	stage.get_node("Sound").pressed.emit()
	_check("player can mute generated audio without hiding the scene",
		stage.get_node("Sound").text == "声景：关" and stage.get_node("ProceduralSound").stream_paused)
	stage.get_node("Sound").pressed.emit()
	_check("player can restore the soundscape", stage.get_node("Sound").text == "声景：开"
		and not stage.get_node("ProceduralSound").stream_paused)

	stage.get_node("Action").pressed.emit()
	_check("following the sound reveals Li prone while Han approaches",
		bool(stage.get("_approached")) and stage.get_node("Detail").text.contains("上游")
		and status_label.text.contains("正循声走向上游")
		and stage.call("_patient_pose") == &"prone" and stage.call("_han_pose") == &"approaching"
		and stage.get_node("Advance").disabled and float(stage.get("_feedback_strength")) > 0.0)
	var approach_start: Vector2 = stage.call("_approach_position", Vector2(18, 62))
	await get_tree().create_timer(0.20).timeout
	await get_tree().process_frame
	var approach_midpoint: Vector2 = stage.call("_approach_position", Vector2(18, 62))
	var approach_midpoint_elapsed := float(stage.get("_approach_elapsed"))
	_check("Han rushes toward Li with a changing step pose before the next beat", approach_midpoint_elapsed > 0.0
		and approach_midpoint_elapsed < FRMLiStreamAidStage.APPROACH_DURATION
		and approach_midpoint.x < approach_start.x and stage.call("_han_pose") == &"approaching")
	if OS.get_cmdline_user_args().has("--capture-li-stream-approach"):
		await _capture_approach_midpoint()
	var approach_feedback := float(stage.get("_feedback_strength"))
	var approach_elapsed_before_pause := float(stage.get("_approach_elapsed"))
	stage.pause_stage()
	for _i in range(3):
		await get_tree().process_frame
	_check("approach motion and action highlight stay frozen while paused",
		is_equal_approx(float(stage.get("_approach_elapsed")), approach_elapsed_before_pause)
		and is_equal_approx(float(stage.get("_feedback_strength")), approach_feedback))
	stage.resume_stage()
	await get_tree().create_timer(FRMLiStreamAidStage.APPROACH_DURATION + 0.05).timeout
	_check("Han finishes beside Li and the next beat unlocks only after the approach", stage.state == "playing"
		and is_equal_approx(float(stage.get("_approach_elapsed")), FRMLiStreamAidStage.APPROACH_DURATION)
		and status_label.text == "韩立已走到上游，可继续。"
		and stage.call("_han_pose") == &"standing" and not stage.get_node("Advance").disabled)
	stage.get_node("Advance").pressed.emit()
	_check("triage beat begins at the patient", int(stage.get("_beat")) == 1
		and stage.get_node("Story").text.contains("施针")
		and status_label.text == "施针 · 0/3"
		and stage.call("_patient_pose") == &"prone" and stage.call("_han_pose") == &"kneeling")
	stage.call("_advance")
	_check("needle sequence cannot be advanced before its three authored gestures", int(stage.get("_beat")) == 1)
	for _i in range(3):
		stage.get_node("Action").pressed.emit()
	_check("three presses animate the authored needle sequence", int(stage.get("_needle_steps")) == 3
		and stage.get_node("Detail").text.contains("步骤进度 3/3")
		and status_label.text == "施针 · 3/3，可继续")
	stage.get_node("Advance").pressed.emit()
	_check("Han's fixed rescue outcome wakes Li", int(stage.get("_beat")) == 2
		and stage.get_node("Story").text.contains("恢复神智")
		and stage.call("_patient_pose") == &"weak_reclined")
	stage.get_node("Inspect").pressed.emit()
	_check("inspection preserves that the awakening is temporary", stage.get_node("Detail").text.contains("暂时救醒"))
	stage.get_node("Advance").pressed.emit()
	_check("pill beat follows the awakening", int(stage.get("_beat")) == 3
		and stage.get_node("Story").text.contains("小玉瓶"))
	stage.get_node("Action").pressed.emit()
	_check("Han's sourced prior experience identifies the pill", bool(stage.get("_pill_inspected"))
		and stage.get_node("Detail").text.contains("抽髓丸")
		and status_label.text == "药丸已辨认，可继续。"
		and stage.call("_han_pose") == &"vial_examined")
	stage.get_node("Advance").pressed.emit()
	_check("Li's decision to take the medicine remains fixed", int(stage.get("_beat")) == 4
		and stage.get_node("Story").text.contains("选择服下")
		and stage.call("_patient_pose") == &"pain_curled")
	for _i in range(3):
		stage.get_node("Action").pressed.emit()
	_check("abstract pain study completes without a cure claim", int(stage.get("_recovery_steps")) == 3
		and stage.get_node("Detail").text.contains("恢复坐起")
		and status_label.text == "守候 · 3/3，可继续"
		and stage.call("_patient_pose") == &"weak_seated")
	stage.get_node("Advance").pressed.emit()
	_check("recovery leads to the fixed blade threat", int(stage.get("_beat")) == 5
		and stage.get_node("Story").text.contains("持刀逼问")
		and status_label.text == "回应 · 0/2"
		and stage.call("_patient_pose") == &"blade_threat" and stage.call("_han_pose") == &"open_hands")
	var blade_offset_before_response: Vector2 = stage.call("_blade_offset")
	stage.get_node("Action").pressed.emit()
	_check("first nonviolent answer moves the blade away from Han's throat",
		int(stage.get("_response_steps")) == 1 and float(stage.get("_feedback_strength")) > 0.0
		and status_label.text == "回应 · 1/2"
		and stage.call("_blade_offset") != blade_offset_before_response)
	stage.get_node("Action").pressed.emit()
	_check("Han does not retaliate and receives only the fixed shallow cut", int(stage.get("_response_steps")) == 2
		and stage.get_node("Detail").text.contains("浅浅血痕")
		and status_label.text == "回应 · 2/2，可继续"
		and stage.call("_patient_pose") == &"blade_lowered")
	stage.get_node("Advance").pressed.emit()
	_check("parting promise schedules future medicine, not a current item", int(stage.get("_beat")) == 6
		and stage.get_node("Story").text.contains("止痛药还需之后配制")
		and stage.get_node("Story").text.contains("次日午时"))
	stage.get_node("Advance").pressed.emit()
	_check("complete performance exits through the shared signal", outcomes == ["completed"]
		and stage.state == "completed"
		and (not watermask_active or not (stage.get("_watermask_dot01_overlay") as TextureRect).visible))
	_check("only semantic media cues were emitted; no Host gameplay checkpoint or reward was requested",
		cues.has("li_awakens") and cues.has("pill_identified") and interactions.is_empty()
		and stage.get_node_or_null("Reward") == null and stage.get_node_or_null("XP") == null)
	stage.cleanup_stage()
	stage.queue_free()
	await get_tree().process_frame

	OS.set_environment(DOT02_ART_TRIAL_ENV, "0")
	OS.set_environment(WATERMASK_DOT01_ART_TRIAL_ENV, "1")
	var replay: NPSStage = packed.instantiate() as NPSStage
	add_child(replay)
	replay.prepare({"event_id": "frm_event_li_stream_aid", "token": "playback:replay"}, null, {})
	await get_tree().process_frame
	_check("fresh replay opens from the first creek beat with reset local input", int(replay.get("_beat")) == 0
		and int(replay.get("_needle_steps")) == 0 and replay.get_node("Title").text.contains("小溪")
		and replay.get("_dot02_background") == null and replay.get("_watermask_dot01_texture") == null)
	replay.play_stage()
	replay.abort_stage()
	_check("abort remains distinct from the fixed completed story", replay.state == "aborted")
	replay.cleanup_stage()
	replay.queue_free()
	await get_tree().process_frame
	_restore_art_environments(previous_dot02_environment, previous_watermask_environment)

	_finish()

func _restore_art_environments(previous_dot02: String, previous_watermask: String) -> void:
	if previous_dot02.is_empty():
		OS.unset_environment(DOT02_ART_TRIAL_ENV)
	else:
		OS.set_environment(DOT02_ART_TRIAL_ENV, previous_dot02)
	if previous_watermask.is_empty():
		OS.unset_environment(WATERMASK_DOT01_ART_TRIAL_ENV)
	else:
		OS.set_environment(WATERMASK_DOT01_ART_TRIAL_ENV, previous_watermask)

func _watermask_permissions_valid(texture: Texture2D) -> bool:
	if texture == null or Vector2i(texture.get_size()) != WATERMASK_DOT01_ART_TRIAL_SIZE:
		return false
	var image := texture.get_image()
	if image == null or image.is_empty():
		return false
	var allowed_pixels := 0
	var minimum_x := image.get_width()
	var maximum_x := -1
	var minimum_y := image.get_height()
	var maximum_y := -1
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			var alpha := image.get_pixel(x, y).a
			if alpha > 0.01 and alpha < 0.99:
				return false
			if alpha > 0.5:
				allowed_pixels += 1
				minimum_x = mini(minimum_x, x)
				maximum_x = maxi(maximum_x, x)
				minimum_y = mini(minimum_y, y)
				maximum_y = maxi(maximum_y, y)
				if x >= 160 or y in [171, 180, 189]:
					return false
	return allowed_pixels == 2503 and minimum_x == 6 and maximum_x == 143 and minimum_y == 81 and maximum_y == 153

func _finish() -> void:
	await AUDIO_EXIT_QUIESCENCE.stop_and_drain(get_tree())
	print("FRM_LI_PLAYBACK_RESULT passed=", _passed, " failed=", _failures.size())
	get_tree().quit(0 if _failures.is_empty() else 2)

func _capture_approach_midpoint() -> void:
	await get_tree().process_frame
	var directory := OS.get_user_data_dir().path_join("r2r-li-stream-aid")
	var mkdir_result := DirAccess.make_dir_recursive_absolute(directory)
	if mkdir_result != OK and mkdir_result != ERR_ALREADY_EXISTS:
		push_error("Cannot create Li stream-aid capture directory: %s" % directory)
		return
	var image := get_viewport().get_texture().get_image()
	if image.is_empty():
		push_error("Li stream-aid approach viewport capture is empty")
		return
	var output_path := directory.path_join("li-stream-han-approach-midway.png")
	var save_result := image.save_png(output_path)
	if save_result != OK:
		push_error("Cannot save Li stream-aid approach capture: %s" % output_path)
	else:
		print("FRM_LI_APPROACH_CAPTURE_SAVED %s size=%s" % [output_path, image.get_size()])
