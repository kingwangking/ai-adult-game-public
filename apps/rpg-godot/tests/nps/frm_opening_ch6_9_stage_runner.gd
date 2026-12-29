extends Node
## Focused validation of the two fixed CH6–9 NPS presentation scenes.

const EVENT_SCENES := [
	{
		"path": "res://scenes/nps/frm_formula_assessment.tscn",
		"event": "frm_event_formula_assessment",
		"beats": 6,
		"required_copy": ["张铁", "口诀", "亲传弟子", "另授"]
	},
	{
		"path": "res://scenes/nps/frm_first_layer_recovery.tscn",
		"event": "frm_event_first_layer_recovery",
		"beats": 4,
		"required_copy": ["石室", "第一层", "经脉", "后遗症"]
	}
]
const VALLEY_SUBSET_SCENE := preload("res://scenes/levels/frm_opening_training_subset.tscn")
const MAP_ID := "frm_map_shenshou_valley"
const COPY_PANEL := Rect2(24.0, 218.0, 592.0, 142.0)

var _passed := 0
var _failures: Array[String] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()

func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("OPENING_CH6_9_STAGE_PASS ", label)
	else:
		_failures.append(label)
		push_error("OPENING_CH6_9_STAGE_FAIL " + label)

func _run() -> void:
	# Keep the user's saved accessibility preferences out of this isolated capture.
	var previous_preferences: UserPrefs = Globals.user_prefs
	Globals.user_prefs = UserPrefs.new()
	_check("valley training subset scene loads", VALLEY_SUBSET_SCENE != null)
	for definition: Dictionary in EVENT_SCENES:
		await _check_event_scene(definition)
	var pause_stage := load(str(EVENT_SCENES[0]["path"])).instantiate() as NPSStage
	add_child(pause_stage)
	pause_stage.prepare({"event_id": EVENT_SCENES[0]["event"], "map_id": MAP_ID, "token": "camera-pause-regression"}, null, {})
	pause_stage.play_stage()
	await _check_camera_pause(pause_stage)
	pause_stage.cleanup_stage()
	pause_stage.queue_free()
	await get_tree().process_frame
	Globals.user_prefs = previous_preferences
	print("OPENING_CH6_9_STAGE_RESULT passed=", _passed, " failed=", _failures.size())
	get_tree().quit(0 if _failures.is_empty() else 2)

func _check_event_scene(definition: Dictionary) -> void:
	var event_id := str(definition["event"])
	var scene_path := str(definition["path"])
	var packed := load(scene_path) as PackedScene
	_check(event_id + " scene resource loads", packed != null)
	if packed == null:
		return
	var bridge: Node = load("res://scripts/nps/frm_campaign_host_bridge.gd").new()
	_check(event_id + " maps to Shenshou Valley", bool(bridge.call("_event_map_matches", event_id, MAP_ID)))
	bridge.free()
	_check(event_id + " is a story-only approved event",
		NPSApprovedEventCatalog.get_definition(event_id).get("allowed_effects", {}) == {})
	_check_event_rejection(packed, event_id, {"event_id": "wrong_event", "map_id": MAP_ID, "token": "bad-event"}, "wrong event")
	_check_event_rejection(packed, event_id, {"event_id": event_id, "map_id": "frm_map_rural_village", "token": "bad-map"}, "wrong map")
	_check_event_rejection(packed, event_id, {"event_id": event_id, "map_id": MAP_ID, "token": ""}, "empty token")

	var stage := packed.instantiate() as NPSStage
	_check(event_id + " instantiates only an NPSStage", stage != null)
	if stage == null:
		return
	add_child(stage)
	var wrist_path := OS.get_environment("OPENING_ART_ROOT").path_join("CH8-wrist-exam-ART-PROVISIONAL.png")
	var expects_wrist := event_id == "frm_event_formula_assessment" and OS.is_debug_build() \
		and OS.get_environment("OPENING_ART_TRIAL") == "1" and FileAccess.file_exists(wrist_path) \
		and FileAccess.get_sha256(wrist_path).to_lower() == "aab87acde6feb79f9c6b7309cba98c8660ab86f761d809f12e07ab1520fdc5cf"
	_check(event_id + " consumes only the opt-in matching wrist image or keeps its existing fallback",
		(stage.get("_wrist_art") != null) == expects_wrist)
	var observed_cues: Array[String] = []
	var finish_outcomes: Array[String] = []
	stage.cue_reached.connect(func(cue_id: String, _token: String) -> void: observed_cues.append(cue_id))
	stage.presentation_finished.connect(func(outcome: String, _token: String) -> void: finish_outcomes.append(outcome))
	stage.prepare({"event_id": event_id, "map_id": MAP_ID, "token": event_id + ":stage:1"}, null, {})
	_check(event_id + " accepts exact event/map and becomes ready", stage.state == "ready")
	stage.play_stage()
	_check(event_id + " begins with its authored first cue", stage.state == "playing" and observed_cues.size() == 1)
	if event_id == "frm_event_formula_assessment":
		await _check_formula_exam_motion(stage)
	var body := stage.get_node_or_null("OpeningBeatCaption") as Label
	_check(event_id + " exposes a visible accessible caption", body != null and body.is_visible_in_tree() and not body.text.is_empty())
	var title := stage.get_node_or_null("OpeningBeatTitle") as Label
	var speaker := stage.get_node_or_null("OpeningBeatSpeaker") as Label
	var prefs: UserPrefs = Globals.user_prefs
	var previous_scale := prefs.ui_text_scale if prefs != null else 1.0
	var previous_contrast := prefs.high_contrast_ui if prefs != null else false
	if prefs != null:
		prefs.ui_text_scale = 1.4
		prefs.high_contrast_ui = true
	stage.apply_accessibility_preferences(1.4, true)
	if body != null and title != null:
		for beat_index in range(int(definition["beats"])):
			stage.set("_beat", beat_index)
			stage.call("_refresh")
			await get_tree().process_frame
			var body_rect := body.get_global_rect()
			var title_rect := title.get_global_rect()
			var speaker_rect := speaker.get_global_rect() if speaker != null else Rect2()
			_check(event_id + " beat %d caption remains fully readable at large high-contrast settings" % (beat_index + 1),
				body.get_visible_line_count() >= body.get_line_count()
				and body_rect.position.x >= COPY_PANEL.position.x and body_rect.position.y >= COPY_PANEL.position.y
				and body_rect.end.x <= COPY_PANEL.end.x and body_rect.end.y <= COPY_PANEL.end.y)
			_check(event_id + " beat %d speaker label is visible and does not collide with caption" % (beat_index + 1),
				speaker != null and speaker.visible and speaker.get_visible_line_count() >= speaker.get_line_count()
				and speaker_rect.end.x <= COPY_PANEL.end.x and speaker_rect.end.y <= body_rect.position.y
				and speaker_rect.position.y >= COPY_PANEL.position.y)
			_check(event_id + " beat %d title remains inside the viewport at large text" % (beat_index + 1),
				title.get_visible_line_count() >= title.get_line_count()
				and title_rect.position.x >= 0.0 and title_rect.position.y >= 0.0
				and title_rect.end.x <= 640.0 and title_rect.end.y <= 360.0)
	if prefs != null:
		prefs.ui_text_scale = previous_scale
		prefs.high_contrast_ui = previous_contrast
	stage.apply_accessibility_preferences(previous_scale, previous_contrast)
	stage.set("_beat", 0)
	stage.call("_refresh")
	await _capture(event_id, 0)
	if body != null:
		var full_text := ""
		for beat: Dictionary in stage.get("_event_beats"):
			full_text += str(beat.get("body", "")) + "\n"
		for required: String in definition["required_copy"]:
			_check(event_id + " includes story beat " + required, full_text.contains(required))
		for technical: String in ["Host", "NPS", "cue", "存档"]:
			_check(event_id + " keeps technical text out of player captions", not full_text.contains(technical))
		for meta_copy: String in ["CH000", "CH10", "通往后续章节", "目前没有通往"]:
			_check(event_id + " keeps production metadata out of player captions", not full_text.contains(meta_copy))
	for beat_index in range(int(definition["beats"]) - 1):
		stage.call("_advance")
		_check(event_id + " advances authored beat %d" % (beat_index + 2), int(stage.get("_beat")) == beat_index + 1)
		await _capture(event_id, beat_index + 1)
	stage.call("_advance")
	_check(event_id + " completes once after its final beat",
		stage.state == "completed" and finish_outcomes == ["completed"]
		and observed_cues.size() == int(definition["beats"]))
	stage.cleanup_stage()
	stage.queue_free()
	await get_tree().process_frame

func _check_formula_exam_motion(stage: NPSStage) -> void:
	stage.set("_motion_time", 0.0)
	var reach_start := float(stage.call("_exam_reach_progress"))
	stage.set("_motion_time", 0.375)
	var reach_mid := float(stage.call("_exam_reach_progress"))
	stage.set("_motion_time", 0.75)
	var reach_end := float(stage.call("_exam_reach_progress"))
	var han_start: Vector2 = stage.call("_exam_wrist_position", Vector2(354.0, 199.0), 1.42, 1, 0.0)
	var mo_start: Vector2 = stage.call("_exam_wrist_position", Vector2(500.0, 199.0), 1.33, -1, 0.0)
	var han_contact: Vector2 = stage.call("_exam_wrist_position", Vector2(354.0, 199.0), 1.42, 1, reach_end)
	var mo_contact: Vector2 = stage.call("_exam_wrist_position", Vector2(500.0, 199.0), 1.33, -1, reach_end)
	_check("formula exam hands extend from opposite sides and meet at the wrist",
		reach_start == 0.0 and reach_mid > 0.45 and reach_mid < 0.55 and reach_end >= 0.99
		and han_start.distance_to(mo_start) > 80.0 and han_contact.distance_to(mo_contact) < 6.0)
	stage.set("_motion_time", 0.0)
	var cooling_start := float(stage.call("_cooling_pulse"))
	stage.set("_motion_time", 0.56)
	var cooling_peak := float(stage.call("_cooling_pulse"))
	_check("the localized cooling cue remains a gentle pulse",
		cooling_start > 0.45 and cooling_start < 0.55 and cooling_peak > 0.98)
	stage.set("_motion_time", 0.2)
	stage.pause_stage()
	await get_tree().process_frame
	await get_tree().process_frame
	var paused_time := float(stage.get("_motion_time"))
	stage.resume_stage()
	_check("pausing freezes the exam animation clock", paused_time >= 0.19 and paused_time <= 0.21
		and is_equal_approx(float(stage.get("_motion_time")), paused_time) and stage.state == "playing")
	stage.set("_motion_time", 0.0)

func _check_camera_pause(stage: NPSStage) -> void:
	stage.set("_beat", 0)
	stage.call("_refresh")
	stage.call("_advance")
	await get_tree().create_timer(0.08).timeout
	stage.pause_stage()
	var zoom_before := float(stage.get("_camera_zoom"))
	var focus_before := float(stage.get("_camera_focus_x"))
	await get_tree().create_timer(0.35).timeout
	_check("Stage pause freezes camera tween and disables next and skip controls",
		stage.state == "paused" and is_equal_approx(float(stage.get("_camera_zoom")), zoom_before)
		and is_equal_approx(float(stage.get("_camera_focus_x")), focus_before)
		and (stage.get_node("Continue") as Button).disabled
		and (stage.get_node("Skip") as Button).disabled)
	(stage.get_node("Pause") as Button).pressed.emit()
	await get_tree().create_timer(0.6).timeout
	_check("the visible pause control resumes the remaining camera movement",
		stage.state == "playing" and not (stage.get_node("Continue") as Button).disabled
		and not is_equal_approx(float(stage.get("_camera_focus_x")), focus_before))
	stage.set("_beat", 0)
	stage.call("_refresh")

func _capture(event_id: String, beat: int) -> void:
	var folder := OS.get_environment("FRM_OPENING_STAGE_CAPTURE_DIR")
	if folder.is_empty() or DisplayServer.get_name() == "headless":
		return
	var absolute := ProjectSettings.globalize_path(folder)
	DirAccess.make_dir_recursive_absolute(absolute)
	await RenderingServer.frame_post_draw
	var frame := get_viewport().get_texture().get_image()
	var path := absolute.path_join("%s-%02d.png" % [event_id, beat + 1])
	_check("native frame saved " + path, frame != null and frame.save_png(path) == OK)

func _check_event_rejection(packed: PackedScene, expected_event: String, context: Dictionary, label: String) -> void:
	var stage := packed.instantiate() as NPSStage
	if stage == null:
		_check(expected_event + " rejects " + label + " (stage loads)", false)
		return
	add_child(stage)
	var rejected := [false]
	stage.stage_failed.connect(func(_reason: String, _token: String) -> void: rejected[0] = true)
	stage.prepare(context, null, {})
	_check(expected_event + " rejects " + label, bool(rejected[0]))
	stage.queue_free()
	await get_tree().process_frame
