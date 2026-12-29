extends Node

const AUDIO_EXIT_QUIESCENCE = preload("res://tests/support/audio_exit_quiescence.gd")
## Focused Stage regression for source gating, candidate interactions, media and lifecycle.

const StageScene = preload("res://scenes/nps/frm_wind_art_training.tscn")
const EVENT_ID := "frm_event_wind_art_training"
const MAP_ID := "frm_map_shenshou_valley"
const STATIC_PLAYER_FLAG := "FRM_NPS_WIND_PLAYER18_STATIC_TRIAL"
const STATIC_PLAYER_PATH := "internal_art/native-player18-idle-dot01/player18_down_idle_native_v02.png"
const STATIC_PLAYER_SHA256 := "290820cd13815db6bc179d587b1c48cecb0f08f2f896a3ea8351a45921af2d94"
const PRIVATE_ART_TRIAL_LOADER := preload("res://scripts/frm/reuse/frm_private_art_trial_loader.gd")

var _passed := 0
var _failures: Array[String] = []

func _ready() -> void:
	call_deferred("_run")

func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("FRM_WIND_STAGE_PASS ", label)
	else:
		_failures.append(label)
		push_error("FRM_WIND_STAGE_FAIL " + label)

func _visible_copy_is_player_facing(stage: NPSStage) -> bool:
	var visible_text := str(stage.get_node("Story").text) + "\n" + str(stage.get_node("Status").text) + "\n" + str(stage.get_node("Detail").text)
	for internal_term in ["Host", "cue", "候选互动", "舞台", "角色坐标", "事件结算", "资源系统"]:
		if visible_text.contains(internal_term):
			return false
	return true

func _check_paper_layout(stage: NPSStage) -> void:
	var ink_ui = load("res://scripts/ui/frm_ui_ink_trial.gd")
	var prefs = Globals.user_prefs
	var original_scale: float = prefs.ui_text_scale if prefs != null else 1.0
	var original_contrast: bool = prefs.high_contrast_ui if prefs != null else false
	var story := stage.get_node("Story") as Label
	var detail := stage.get_node("Detail") as Label
	var controls: Array[Button] = []
	for node_name in ["Action", "NearTarget", "FarTarget", "Sound", "Next", "Skip"]:
		controls.append(stage.get_node(node_name) as Button)
	stage.apply_accessibility_preferences(1.4, false)
	for control: Button in controls:
		_check("wind control trial styling %s" % control.name,
			control.has_theme_stylebox_override("normal") == ink_ui.enabled())
	for beat_index in range(5):
		stage.set("_beat", beat_index)
		stage.set("_detail", "御风诀维持前行，罗烟步随即闪身换位；御风消耗法力，腾挪消耗体力。")
		stage.call("_refresh")
		await get_tree().process_frame
		_check("wind captions fit separately at 140 percent beat %d" % beat_index,
			story.position.y + story.get_minimum_size().y <= detail.position.y
			and detail.position.y + detail.get_minimum_size().y <= 262.0
			and story.get_line_count() == story.get_visible_line_count()
			and detail.get_line_count() == detail.get_visible_line_count())
	stage.apply_accessibility_preferences(1.4, true)
	var native_controls := true
	for control: Button in controls:
		native_controls = native_controls and not control.has_theme_stylebox_override("normal")
	_check("wind high contrast restores native controls and light captions",
		native_controls and story.get_theme_color("font_color") == Color.WHITE
		and detail.get_theme_color("font_color") == Color.WHITE)
	stage.set("_beat", 0)
	stage.set("_detail", "")
	stage.apply_accessibility_preferences(original_scale, original_contrast)
	stage.call("_refresh")

func _check_camera_profiles(stage: NPSStage) -> void:
	var frame := Rect2(18, 56, 306, 188)
	var texture_size := Vector2(2688, 1536)
	var art_bounds: Array[Rect2] = [
		Rect2(126, 155, 160, 70), # Intro actor and practice target.
		Rect2(23, 121, 264, 108), # Wind streaks, running actor, ribbons and target.
		Rect2(125, 145, 161, 77), # Step actor and practice target.
		Rect2(95, 128, 123, 103), # Combination route, ribbons, ghost and actor.
		Rect2(125, 150, 189, 75) # Close/far targets, hand flame and actor.
	]
	var zooms: Array[float] = []
	for beat_index in range(5):
		var profile: Dictionary = stage.call("_camera_profile_for_beat", beat_index)
		var zoom := float(profile["zoom"])
		var focus: Vector2 = profile["focus"]
		zooms.append(zoom)
		var source: Rect2 = stage.call("_camera_source_rect_for", texture_size, zoom, focus, frame)
		var strip_source: Rect2 = stage.call("_camera_source_rect_for", Vector2(306, 188), zoom, focus, frame)
		var source_in_bounds := (source.position.x >= 0.0 and source.position.y >= 0.0
			and source.end.x <= texture_size.x and source.end.y <= texture_size.y)
		var strip_in_bounds := (strip_source.position.x >= 0.0 and strip_source.position.y >= 0.0
			and strip_source.end.x <= 306.0 and strip_source.end.y <= 188.0)
		var crop_alignment := (is_equal_approx(source.position.x / texture_size.x, strip_source.position.x / 306.0)
			and is_equal_approx(source.position.y / texture_size.y, strip_source.position.y / 188.0)
			and is_equal_approx(source.size.x / texture_size.x, strip_source.size.x / 306.0)
			and is_equal_approx(source.size.y / texture_size.y, strip_source.size.y / 188.0))
		var projected: Rect2 = stage.call("_camera_profile_draw_rect", art_bounds[beat_index], zoom, focus, frame)
		var art_in_frame := (projected.position.x >= frame.position.x and projected.position.y >= frame.position.y
			and projected.end.x <= frame.end.x and projected.end.y <= frame.end.y)
		_check("wind beat %d source crop and WT06 remain aligned inside the fixed panel" % beat_index,
			source_in_bounds and strip_in_bounds and crop_alignment)
		_check("wind beat %d actor and target silhouettes remain inside panel after reframe" % beat_index,
			art_in_frame)
	_check("five wind beats use distinct restrained framing rather than a static plate",
		zooms.size() == 5 and zooms[0] == 1.0 and zooms[4] > zooms[3] and zooms[3] > zooms[2]
		and zooms[2] > zooms[1] and zooms[1] > zooms[0] and zooms[4] <= 1.09)

func _check_camera_tween_lifecycle() -> void:
	var stage := await _make_stage(8)
	var image := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	image.fill(Color("53645a"))
	stage.set("_private_valley_background", ImageTexture.create_from_image(image))
	var next_rect := (stage.get_node("Next") as Button).get_rect()
	var skip_rect := (stage.get_node("Skip") as Button).get_rect()
	stage.play_stage()
	stage.get_node("Next").pressed.emit()
	var wind_profile: Dictionary = stage.call("_camera_profile_for_beat", 1)
	_check("advancing a playable beat starts a local camera tween without changing controls",
		stage.get("_camera_tween") != null and stage.get_node("Next").visible
		and stage.get_node("Skip").visible and next_rect.position == Vector2(474, 302)
		and skip_rect.position == Vector2(540, 14))
	await get_tree().create_timer(0.12).timeout
	stage.pause_stage()
	var paused_zoom := float(stage.get("_camera_zoom"))
	await get_tree().create_timer(0.12).timeout
	_check("pausing the presentation freezes its local camera interpolation",
		stage.state == "paused" and is_equal_approx(float(stage.get("_camera_zoom")), paused_zoom)
		and (stage.get_node("Action") as Button).disabled
		and (stage.get_node("Next") as Button).disabled
		and (stage.get_node("Skip") as Button).disabled
		and (stage.get_node("Sound") as Button).disabled)
	stage.resume_stage()
	await get_tree().create_timer(0.5).timeout
	_check("resuming finishes the same beat framing without affecting stage progression",
		stage.state == "playing" and int(stage.get("_beat")) == 1
		and is_equal_approx(float(stage.get("_camera_zoom")), float(wind_profile["zoom"]))
		and stage.get("_camera_focus") == wind_profile["focus"]
		and (stage.get_node("Next") as Button).get_rect() == next_rect
		and (stage.get_node("Skip") as Button).get_rect() == skip_rect)
	stage.get_node("Next").pressed.emit()
	var second_profile: Dictionary = stage.call("_camera_profile_for_beat", 2)
	_check("next beat transitions from the current view instead of snapping to the establishing shot",
		stage.get("_camera_tween") != null and float(stage.get("_camera_zoom")) >= float(wind_profile["zoom"])
		and float(second_profile["zoom"]) > float(wind_profile["zoom"]) and int(stage.get("_beat")) == 2)
	stage.get_node("Skip").pressed.emit()
	_check("Skip kills the local tween and restores a neutral frame immediately",
		stage.state == "skipped" and stage.get("_camera_tween") == null
		and is_equal_approx(float(stage.get("_camera_zoom")), 1.0)
		and stage.get("_camera_focus") == Vector2(171, 150))
	stage.cleanup_stage()
	_check("cleanup remains idempotent for the local framing state",
		stage.state == "detached" and stage.get("_camera_tween") == null
		and is_equal_approx(float(stage.get("_camera_zoom")), 1.0))
	stage.prepare({"event_id": EVENT_ID, "map_id": MAP_ID, "token": "wind-camera:complete",
		"changchun_gong_layer": 8}, null, {})
	stage.play_stage()
	for _beat_index in range(5):
		stage.get_node("Next").pressed.emit()
	_check("natural completion stops interpolation and returns the Stage to its neutral frame",
		stage.state == "completed" and stage.get("_camera_tween") == null
		and is_equal_approx(float(stage.get("_camera_zoom")), 1.0)
		and stage.get("_camera_focus") == Vector2(171, 150))
	stage.cleanup_stage()
	stage.queue_free()
	await get_tree().process_frame

func _make_stage(layer: Variant = 8, with_layer: bool = true, treatment_receipt_verified := false) -> NPSStage:
	var stage := StageScene.instantiate() as NPSStage
	add_child(stage)
	await get_tree().process_frame
	var context := {"event_id": EVENT_ID, "map_id": MAP_ID, "token": "wind-stage:test"}
	if with_layer:
		context["changchun_gong_layer"] = layer
	context["training_prerequisite_verified"] = treatment_receipt_verified
	stage.prepare(context, null, {})
	await get_tree().process_frame
	return stage

func _static_player_context() -> Dictionary:
	return {
		"event_id": EVENT_ID,
		"map_id": MAP_ID,
		"token": "wind-static-trial:test",
		"protagonist_age_min": 18,
		"protagonist_age_max": 18,
		"changchun_gong_layer": 8,
		"training_prerequisite_verified": true
	}

func _make_static_trial_stage(context: Dictionary, texture: Texture2D = null) -> NPSStage:
	var stage := StageScene.instantiate() as NPSStage
	add_child(stage)
	await get_tree().process_frame
	# Headless source runners execute beside the engine binary, not the game
	# sidecar. Inject only the exact byte-checked test texture after validating it
	# from the project's real ignored internal_art path below.
	if texture != null and stage.get("_private_static_player") == null:
		stage.set("_private_static_player", texture)
	stage.prepare(context, null, {})
	await get_tree().process_frame
	return stage

func _check_static_player_art_trial() -> void:
	var previous_flag := OS.get_environment(STATIC_PLAYER_FLAG)
	var project_root := ProjectSettings.globalize_path("res://")
	var static_script := load("res://scripts/nps/stages/frm_wind_art_training.gd") as Script
	var static_constants := static_script.get_script_constant_map() if static_script != null else {}
	_check("Stage opt-in, path and expected SHA match the narrowly authorized v02 asset",
		static_constants.get("PRIVATE_STATIC_PLAYER_FLAG", "") == STATIC_PLAYER_FLAG
		and static_constants.get("PRIVATE_STATIC_PLAYER_PATH", "") == STATIC_PLAYER_PATH
		and static_constants.get("PRIVATE_STATIC_PLAYER_SHA256", "") == STATIC_PLAYER_SHA256)
	OS.set_environment(STATIC_PLAYER_FLAG, "")
	var valid_context := _static_player_context()
	var disabled_stage := await _make_static_trial_stage(valid_context)
	disabled_stage.play_stage()
	_check("static Player18 trial stays off without its dedicated opt-in flag",
		disabled_stage.get("_private_static_player") == null
		and not bool(disabled_stage.call("_private_static_player_is_visible")))
	disabled_stage.cleanup_stage()
	disabled_stage.queue_free()
	await get_tree().process_frame

	OS.set_environment(STATIC_PLAYER_FLAG, "1")
	var valid_texture: Texture2D = PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
		STATIC_PLAYER_FLAG, STATIC_PLAYER_PATH, STATIC_PLAYER_SHA256, Vector2i(40, 50), project_root)
	var png_path := project_root.path_join(STATIC_PLAYER_PATH)
	_check("the authorized v02 source PNG matches the exact SHA, size and decodes",
		FileAccess.file_exists(png_path)
		and FileAccess.get_sha256(png_path).to_lower() == STATIC_PLAYER_SHA256
		and valid_texture != null and valid_texture.get_size() == Vector2(40, 50)
		and valid_texture.get_image() != null
		and valid_texture.get_image().get_format() == Image.FORMAT_RGBA8)
	var rejected_hash: Texture2D = PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
		STATIC_PLAYER_FLAG, STATIC_PLAYER_PATH,
		"0000000000000000000000000000000000000000000000000000000000000000",
		Vector2i(40, 50), project_root)
	var rejected_size: Texture2D = PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
		STATIC_PLAYER_FLAG, STATIC_PLAYER_PATH, STATIC_PLAYER_SHA256, Vector2i(39, 50), project_root)
	var missing_asset: Texture2D = PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
		STATIC_PLAYER_FLAG, STATIC_PLAYER_PATH.path_join("missing.png"), STATIC_PLAYER_SHA256,
		Vector2i(40, 50), project_root)
	_check("bad SHA, wrong dimensions, and missing PNG all reject the candidate",
		rejected_hash == null and rejected_size == null and missing_asset == null)
	if valid_texture == null:
		OS.set_environment(STATIC_PLAYER_FLAG, previous_flag)
		return

	var valid_stage := await _make_static_trial_stage(valid_context, valid_texture)
	valid_stage.play_stage()
	_check("exact age 18, layer 8, treatment receipt, Valley event and beat 0 permit only the opted-in static intro",
		valid_stage.state == "playing" and int(valid_stage.get("_beat")) == 0
		and bool(valid_stage.call("_private_static_player_is_visible")))
	valid_stage.pause_stage()
	_check("the same static intro remains eligible while the exact Stage is paused",
		valid_stage.state == "paused" and bool(valid_stage.call("_private_static_player_is_visible")))
	valid_stage.resume_stage()
	for beat_index in range(1, 5):
		(valid_stage.get_node("Next") as Button).pressed.emit()
		await get_tree().process_frame
		_check("static Player18 is rejected for moving/action beat %d" % beat_index,
			int(valid_stage.get("_beat")) == beat_index
			and not bool(valid_stage.call("_private_static_player_is_visible")))
	valid_stage.cleanup_stage()
	_check("cleanup clears the per-presentation static-art context",
		(valid_stage.get("_private_static_context") as Dictionary).is_empty()
		and not bool(valid_stage.call("_private_static_player_is_visible")))
	valid_stage.queue_free()
	await get_tree().process_frame

	var negative_cases: Array[Dictionary] = [
		{"name": "age 17", "overrides": {"protagonist_age_min": 17, "protagonist_age_max": 17}},
		{"name": "unverified age", "overrides": {"protagonist_age_min": null, "protagonist_age_max": null}},
		{"name": "string age", "overrides": {"protagonist_age_min": "18", "protagonist_age_max": "18"}},
		{"name": "layer 7", "overrides": {"changchun_gong_layer": 7}},
		{"name": "missing treatment receipt", "overrides": {"training_prerequisite_verified": false}},
		{"name": "wrong event", "overrides": {"event_id": "frm_event_caixia_raid"}},
		{"name": "wrong map", "overrides": {"map_id": "u3_frm_map_caixia_gate_cliff"}}
	]
	for test_case: Dictionary in negative_cases:
		var test_context := _static_player_context()
		var overrides: Dictionary = test_case["overrides"]
		for key: Variant in overrides:
			test_context[key] = overrides[key]
		var candidate := await _make_static_trial_stage(test_context, valid_texture)
		candidate.play_stage()
		_check("static Player18 fails closed for %s" % str(test_case["name"]),
			not bool(candidate.call("_private_static_player_is_visible")))
		candidate.cleanup_stage()
		candidate.queue_free()
		await get_tree().process_frame

	var skipped := await _make_static_trial_stage(_static_player_context(), valid_texture)
	skipped.play_stage()
	skipped.skip_stage()
	_check("Skip immediately removes static-art eligibility and cleanup discards context",
		skipped.state == "skipped"
		and not bool(skipped.call("_private_static_player_is_visible")))
	skipped.cleanup_stage()
	_check("skipped Stage cleanup clears the trial context",
		(skipped.get("_private_static_context") as Dictionary).is_empty())
	skipped.queue_free()
	await get_tree().process_frame
	OS.set_environment(STATIC_PLAYER_FLAG, previous_flag)

func _run() -> void:
	await _check_static_player_art_trial()
	var low := StageScene.instantiate() as NPSStage
	add_child(low)
	await get_tree().process_frame
	var low_failures: Array[String] = []
	low.stage_failed.connect(func(reason: String, _token: String) -> void: low_failures.append(reason))
	low.prepare({"event_id": EVENT_ID, "map_id": MAP_ID, "token": "wind-stage:low", "changchun_gong_layer": 7}, null, {})
	_check("below eighth layer remains detached with disabled controls", low.state == "detached"
		and low.get_node("Action").disabled and not bool(low.get("_eligible")))
	_check("below eighth layer is rejected explicitly", low_failures == ["cultivation_layer_required"])
	_check("below-layer status tells the player what will open practice",
		low.get_node("Status").text.contains("尚未修至第八层")
		and low.get_node("Status").text.contains("完成此前的救治")
		and _visible_copy_is_player_facing(low))
	low.queue_free()
	await get_tree().process_frame

	var unknown := await _make_stage(null, false)
	_check("unverified cultivation layer remains locked", unknown.state == "detached"
		and unknown.get_node("Action").disabled and not bool(unknown.get("_eligible")))
	_check("unverified status gives a clear player-facing requirement",
		unknown.get_node("Status").text.contains("修至第八层")
		and unknown.get_node("Status").text.contains("完成此前的救治")
		and _visible_copy_is_player_facing(unknown))
	unknown.queue_free()
	await get_tree().process_frame
	var treatment_authorized := await _make_stage(6, true, true)
	_check("committed treatment receipt authorizes the training checkpoint without speculative layer writes",
		treatment_authorized.state == "ready" and bool(treatment_authorized.get("_eligible"))
		and treatment_authorized.get_node("Status").text.contains("修炼条件已满足")
		and _visible_copy_is_player_facing(treatment_authorized))
	treatment_authorized.queue_free()
	await get_tree().process_frame

	var wrong_event := StageScene.instantiate() as NPSStage
	add_child(wrong_event)
	var mismatch_reasons: Array[String] = []
	wrong_event.stage_failed.connect(func(reason: String, _token: String) -> void: mismatch_reasons.append(reason))
	wrong_event.prepare({"event_id": "wrong_event", "token": "mismatch"}, null, {})
	_check("event mismatch is rejected", mismatch_reasons == ["frm_event_mismatch"])
	wrong_event.queue_free()
	await get_tree().process_frame

	var wrong_map := StageScene.instantiate() as NPSStage
	add_child(wrong_map)
	var map_failures: Array[String] = []
	wrong_map.stage_failed.connect(func(reason: String, _token: String) -> void: map_failures.append(reason))
	wrong_map.prepare({"event_id": EVENT_ID, "map_id": "wrong_map", "token": "map-mismatch",
		"changchun_gong_layer": 8}, null, {})
	_check("map mismatch is rejected", map_failures == ["frm_map_mismatch"])
	wrong_map.queue_free()
	await get_tree().process_frame

	var stage := await _make_stage(8)
	await _check_paper_layout(stage)
	_check_camera_profiles(stage)
	var story_caption := stage.get_node("Story") as Label
	var current_prefs: UserPrefs = Globals.user_prefs
	var caption_ink_ui = load("res://scripts/ui/frm_ui_ink_trial.gd")
	var default_caption_color: Color = caption_ink_ui.INK if caption_ink_ui.enabled() else Color("f4ead4")
	_check("training story caption registers with the shared accessibility route",
		stage.is_in_group("nps_accessibility_stage") and story_caption != null
		and int(story_caption.get_meta("nps_caption_base_font_size", 0)) == 14)
	stage.apply_accessibility_preferences(1.4, true)
	_check("large-text and high-contrast settings update an active Stage caption",
		story_caption.get_theme_font_size("font_size") == 20
		and story_caption.get_theme_color("font_color") == Color.WHITE
		and story_caption.get_theme_constant("outline_size") == 2)
	stage.apply_accessibility_preferences(0.9, false)
	_check("turning accessibility options off restores the scaled caption color and removes outline",
		story_caption.get_theme_font_size("font_size") == 13
		and story_caption.get_theme_color("font_color") == default_caption_color
		and not story_caption.has_theme_color_override("font_outline_color")
		and not story_caption.has_theme_constant_override("outline_size"))
	var saved_scale := current_prefs.ui_text_scale if current_prefs != null else 1.0
	var saved_contrast := current_prefs.high_contrast_ui if current_prefs != null else false
	stage.apply_accessibility_preferences(saved_scale, saved_contrast)
	var cues: Array[String] = []
	var interactions: Array[String] = []
	var interaction_values: Array[String] = []
	var interaction_stage_states: Array[String] = []
	var outcomes: Array[String] = []
	stage.cue_reached.connect(func(cue_id: String, _token: String) -> void: cues.append(cue_id))
	stage.interaction_requested.connect(func(checkpoint_id: String, value: String, _token: String) -> void:
		interactions.append(checkpoint_id)
		interaction_values.append(value)
		interaction_stage_states.append(stage.state))
	stage.presentation_finished.connect(func(outcome: String, _token: String) -> void: outcomes.append(outcome))
	_check("layer eight prepares under the Integrator event and valley IDs", stage.state == "ready"
		and stage.get_node("Title").text.contains("CH0074")
		and stage.get_node("Status").text.contains("修炼条件已满足")
		and _visible_copy_is_player_facing(stage)
		and stage.get_script().get_script_constant_map()["EVENT_ID"] == EVENT_ID
		and stage.get_script().get_script_constant_map()["MAP_ID"] == MAP_ID
		and stage.get_script().get_script_constant_map()["HOST_STORY_FLAG_TARGET"] == "frm.story.wind_art_training.completed")
	_check("stage uses locally generated audio and authored vector fallback", stage.get_node("ProceduralWindSound").stream is AudioStreamWAV)
	_check("stage has no Host, save, campaign or resource state child", stage.get_node_or_null("CampaignState") == null
		and stage.get_node_or_null("Save") == null and stage.get_node_or_null("Host") == null
		and stage.get_node_or_null("Mana") == null and stage.get_node_or_null("Stamina") == null)

	stage.play_stage()
	var skip_control := stage.get_node("Skip") as Button
	_check("playing wind presentation exposes a keyboard-focusable skip beside the title",
		skip_control.visible and not skip_control.disabled and skip_control.focus_mode == Control.FOCUS_ALL
		and not skip_control.get_rect().intersects(stage.get_node("Title").get_rect())
		and skip_control.get_rect().end.x <= 640.0)
	_check("opening emits a presentation cue only", stage.state == "playing"
		and cues == ["frm_wind_training_intro"] and interactions.is_empty())
	_check("opening uses an establishing-shot caption", stage.get_node("Shot").text.contains("远景 · 神手谷"))
	if OS.get_cmdline_user_args().has("--capture-wind-art") and DisplayServer.get_name() != "headless":
		await get_tree().process_frame
		await get_tree().process_frame
		_save_visual_capture("intro")
	var initial_wind_sound := stage.get_node("ProceduralWindSound") as AudioStreamPlayer
	_check("playback starts the procedural wind sound", initial_wind_sound.playing and not initial_wind_sound.stream_paused)
	stage.get_node("Sound").pressed.emit()
	_check("mute control pauses the active procedural sound", bool(stage.get("_muted"))
		and stage.get_node("Sound").text == "声景：静音" and initial_wind_sound.stream_paused)
	stage.get_node("Sound").pressed.emit()
	_check("unmute resumes sound on the same Stage instance", not bool(stage.get("_muted"))
		and stage.get_node("Sound").text == "声景：开"
		and initial_wind_sound.playing and not initial_wind_sound.stream_paused)
	stage.get_node("Next").emit_signal("pressed")
	_check("wind lesson presents continuous mana consumption without a numeric canonical cost",
		stage.get_node("Story").text.contains("不断耗法力") and not stage.get_node("Story").text.contains("每秒")
		and stage.get_node("Shot").text.contains("侧景 · 御风诀"))
	stage.get_node("Action").emit_signal("button_down")
	_check("wind hold requests a candidate start and animates locally", interactions == ["frm.training.wind_art"]
		and interaction_values == ["hold_started"] and bool(stage.get("_wind_held"))
		and stage.get_node("Detail").text.contains("风势随着按住逐渐增强")
		and stage.get_node("Detail").text.contains("法力会持续消耗")
		and _visible_copy_is_player_facing(stage))
	if OS.get_cmdline_user_args().has("--capture-wind-art"):
		await _capture_wind_travel(stage)
	stage.call("_process", 0.6)
	_check("held Wind Art visibly advances Han with local acceleration", float(stage.get("_wind_travel_distance")) > 0.0
		and float(stage.get("_wind_speed")) > 0.0 and float(stage.call("_wind_character_x")) > 163.0)
	stage.pause_stage()
	_check("pause releases the candidate wind hold and pauses sound", interactions.size() == 2
		and interaction_values[1] == "hold_ended" and stage.state == "paused"
		and interaction_stage_states[1] == "playing"
		and stage.get_node("ProceduralWindSound").stream_paused)
	stage.resume_stage()
	stage.get_node("Action").emit_signal("button_up")
	_check("resumed wind hold stays stopped after pause", interactions.size() == 2 and not bool(stage.get("_wind_held"))
		and stage.get_node("Detail").text.contains("风势便收住")
		and _visible_copy_is_player_facing(stage))
	stage.get_node("Next").emit_signal("pressed")
	_check("later training shots reset the held wind travel framing",
		is_equal_approx(float(stage.call("_wind_character_x")), 163.0))
	stage.get_node("Action").emit_signal("button_down")
	_check("Luo Yan Step proposes a short step and only stamina-side semantics", interactions.size() == 3
		and interactions[2] == "frm.training.luo_yan_step" and interaction_values[2] == "short_step"
		and stage.get_node("Detail").text.contains("短距腾挪会消耗体力")
		and _visible_copy_is_player_facing(stage))
	stage.get_node("Next").emit_signal("pressed")
	stage.get_node("Action").emit_signal("button_down")
	_check("combined lesson keeps the same local step candidate", interactions.size() == 4
		and interactions[3] == "frm.training.luo_yan_step")
	_check("combined lesson stages a linked wind-to-step move without world-state writes",
		stage.get_node("Shot").text.contains("连镜 · 御风 → 罗烟")
		and stage.get_node("Detail").text.contains("御风诀维持前行")
		and stage.get_node("Detail").text.contains("腾挪消耗体力")
		and float(stage.get("_combo_flash")) > 0.0 and _visible_copy_is_player_facing(stage))
	stage.apply_accessibility_preferences(1.4, true)
	_check("large-text combination caption stays within its assigned story area",
		story_caption.get_line_count() <= 4 and story_caption.size.y >= 105.0)
	if DisplayServer.get_name() == "headless":
		print("FRM_WIND_STAGE_PREVIEW_SKIPPED headless display driver")
	else:
		await get_tree().process_frame
		await get_tree().process_frame
		var combination_image := stage.get_viewport().get_texture().get_image()
		var combination_image_path := "user://wind_training_combo_preview.png"
		var combination_image_error := combination_image.save_png(combination_image_path) if combination_image != null else ERR_UNAVAILABLE
		_check("Godot rendered a reusable combination-beat preview image",
			combination_image != null and combination_image_error == OK
			and combination_image.get_width() >= 640 and combination_image.get_height() >= 350)
		if combination_image != null:
			print("FRM_WIND_STAGE_PREVIEW path=", ProjectSettings.globalize_path(combination_image_path),
				" size=", combination_image.get_width(), "x", combination_image.get_height())
	stage.apply_accessibility_preferences(saved_scale, saved_contrast)
	stage.get_node("Next").emit_signal("pressed")
	stage.get_node("NearTarget").emit_signal("pressed")
	if OS.get_cmdline_user_args().has("--capture-wind-art") and DisplayServer.get_name() != "headless":
		await get_tree().process_frame
		await get_tree().process_frame
		_save_visual_capture("fireball-near-and-far-targets")
	_check("near fireball requests close contact without a projectile", interactions.size() == 5
		and interactions[4] == "frm.training.fireball" and interaction_values[4] == "near_contact_candidate"
		and stage.get_node("Detail").text.contains("近身出手可灼伤目标")
		and stage.get_node("Detail").text.contains("本次练习只用掌前火焰") and _visible_copy_is_player_facing(stage))
	var before_far := interactions.size()
	stage.get_node("FarTarget").emit_signal("pressed")
	_check("far fireball boundary emits only a cue, no interaction or hit result", interactions.size() == before_far
		and cues.has("frm_fireball_far_target_blocked")
		and stage.get_node("Detail").text.contains("韩立收住掌前火光")
		and stage.get_node("Detail").text.contains("此处不练远距发射")
		and _visible_copy_is_player_facing(stage))
	stage.get_node("Next").emit_signal("pressed")
	_check("normal completion is a presentation outcome with no Host settlement", outcomes == ["completed"]
		and stage.state == "completed" and interactions.size() == 5)
	stage.get_node("Sound").pressed.emit()
	_check("completed Stage can mute before lifecycle cleanup", bool(stage.get("_muted"))
		and stage.get_node("Sound").text == "声景：静音")
	stage.cleanup_stage()
	_check("cleanup resets local training progress only", stage.state == "detached" and int(stage.get("_beat")) == 0)
	var replay_context := {"event_id": EVENT_ID, "map_id": MAP_ID, "token": "wind-stage:reuse"}
	replay_context["changchun_gong_layer"] = 8
	stage.prepare(replay_context, null, {})
	stage.play_stage()
	var replay_sound := stage.get_node("ProceduralWindSound") as AudioStreamPlayer
	_check("same-instance cleanup and replay restores the default audible sound state",
		stage.state == "playing" and not bool(stage.get("_muted"))
		and stage.get_node("Sound").text == "声景：开"
		and replay_sound.playing and not replay_sound.stream_paused)
	stage.cleanup_stage()
	stage.queue_free()
	await get_tree().process_frame

	var skipped := await _make_stage(8)
	var skipped_outcomes: Array[String] = []
	skipped.presentation_finished.connect(func(outcome: String, _token: String) -> void: skipped_outcomes.append(outcome))
	skipped.play_stage()
	skipped.get_node("Skip").pressed.emit()
	_check("skip reports presentation-only outcome for skip_and_resolve Host policy", skipped_outcomes == ["skipped"]
		and skipped.get_script().get_script_constant_map()["SKIP_POLICY"] == "skip_and_resolve"
		and skipped.get_node("Skip").disabled
		and not skipped.get_node("ProceduralWindSound").playing)
	skipped.queue_free()
	await get_tree().process_frame
	await _check_camera_tween_lifecycle()

	await AUDIO_EXIT_QUIESCENCE.stop_and_drain(get_tree())
	print("FRM_WIND_STAGE_RESULT passed=%d failed=%d" % [_passed, _failures.size()])
	get_tree().quit(0 if _failures.is_empty() else 2)

func _capture_wind_travel(stage: NPSStage) -> void:
	await get_tree().create_timer(1.7).timeout
	await get_tree().process_frame
	_save_visual_capture("wind-hold-midway")
	await get_tree().create_timer(1.7).timeout
	await get_tree().process_frame
	_save_visual_capture("wind-hold-forward")
	stage.get_node("Action").emit_signal("button_up")
	print("FRM_WIND_STAGE_VISUAL_CAPTURE user_data=%s" % OS.get_user_data_dir())

func _save_visual_capture(file_stem: String) -> void:
	var directory := OS.get_user_data_dir().path_join("r2r-wind-art")
	var mkdir_result := DirAccess.make_dir_recursive_absolute(directory)
	if mkdir_result != OK and mkdir_result != ERR_ALREADY_EXISTS:
		push_error("Cannot create Wind Art visual capture directory: %s" % directory)
		return
	var image := get_viewport().get_texture().get_image()
	if image.is_empty():
		push_error("Wind Art viewport capture is empty: %s" % file_stem)
		return
	var output_path := directory.path_join("%s.png" % file_stem)
	var save_result := image.save_png(output_path)
	if save_result != OK:
		push_error("Cannot save Wind Art visual capture: %s" % output_path)
	else:
		print("FRM_WIND_STAGE_CAPTURE_SAVED %s size=%s" % [output_path, image.get_size()])
