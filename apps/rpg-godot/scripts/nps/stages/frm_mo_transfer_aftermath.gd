extends NPSStage
## Code-drawn, source-bounded aftermath adaptation for BOOK-FRM CH0051-CH0057.
## All visuals and the procedural score are local internal unlicensed media. This stage
## only emits presentation cues and lifecycle outcomes; it never requests Host effects.

const EVENT_ID := "frm_event_mo_transfer_aftermath"
const CUE_DATA_PATH := "res://content/narrative/frm_mo_transfer_aftermath_cues.json"
const PRIVATE_ROOM_PATH := "internal_art/nps-moa01/moa01_room_dim_286x218_v01.png"
const PRIVATE_ROOM_SHA256 := "6062272fb44740c5dfdbe02387d6b3e1ac55de2564e7957673b0e2f37b2a661d"
const FALLEN_PERSON_OFFSET := Vector2(26.0, 76.0)
const FALLEN_PERSON_ROTATION := -PI / 2.0
const PRIVATE_ART_TRIAL_LOADER := preload("res://scripts/frm/reuse/frm_private_art_trial_loader.gd")
const STAGE_CONTROL_FACTORY := preload("res://scripts/nps/reuse/nps_stage_control_factory.gd")
const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")
const COPY_PANEL_RECT := Rect2(320.0, 78.0, 300.0, 216.0)

@export var cue_data_path: String = CUE_DATA_PATH
@export_range(0, 48000, 100) var score_sample_rate: int = 22000

const FALLBACK_EVENT: Dictionary = {
	"event_id": EVENT_ID,
	"source_chapters": ["CH0051", "CH0052", "CH0053", "CH0054", "CH0055", "CH0056", "CH0057"],
	"beats": [
		{
			"beat_id": "frm_mo_transfer_han_survives",
			"cue_id": "frm_mo_transfer_han_own_body",
			"title": "CH0057｜韩立醒来",
			"body": "韩立存活。醒来后，他仍在自己的身体里。",
			"detail": "韩立存活，并仍在自己的身体里。",
			"visual": "han_awake"
		},
		{
			"beat_id": "frm_mo_transfer_mo_dead",
			"cue_id": "frm_mo_transfer_mo_dead",
			"title": "CH0057｜墨大夫已死",
			"body": "墨大夫已死。",
			"detail": "墨大夫已死。",
			"visual": "mo_dead"
		},
		{
			"beat_id": "frm_mo_transfer_yu_escapes_weakened",
			"cue_id": "frm_mo_transfer_yu_escapes_weakened",
			"title": "CH0057｜余子童逃离",
			"body": "余子童逃离，离开时已明显衰弱。",
			"detail": "余子童逃离，离开时已明显衰弱。",
			"visual": "yu_escapes"
		}
	]
}

var _event_data: Dictionary = {}
var _beat := 0
var _motion_time := 0.0
var _inspected := false
var _muted := false
var _using_fallback_data := true
var _score_unavailable := false
var _paper_enabled := false
var _paper_high_contrast := false
var _ui_text_scale := 1.0
var _title: Label
var _body: Label
var _detail: Label
var _status: Label
var _inspect_button: Button
var _sound_button: Button
var _next_button: Button
var _skip_button: Button
var _score: AudioStreamPlayer
var _private_room_background: Texture2D

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_event_data = FALLBACK_EVENT.duplicate(true)
	_paper_enabled = InkUi.enabled()
	_load_private_room_background()
	_build_ui()
	_refresh()

func _load_private_room_background(root_override: String = "") -> void:
	_private_room_background = null
	if OS.get_environment("FRM_NPS_MOA01_ROOM_ART_TRIAL") != "1":
		return
	_private_room_background = PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
		"FRM_NPS_MOA01_ROOM_ART_TRIAL", PRIVATE_ROOM_PATH, PRIVATE_ROOM_SHA256, Vector2i(286, 218), root_override
	)
	if _private_room_background == null:
		print("FRM_NPS_MOA01_ROOM_REJECTED fallback=procedural_room")
	else:
		print("FRM_NPS_MOA01_ROOM_ACTIVE scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL")

func prepare(context: Dictionary, media: Resource, checkpoint: Dictionary) -> void:
	token = str(context.get("token", ""))
	if str(context.get("event_id", "")) != EVENT_ID:
		stage_failed.emit("frm_event_mismatch", token)
		return
	if not _load_event_data():
		stage_failed.emit("frm_cue_event_mismatch", token)
		return
	_beat = 0
	_motion_time = 0.0
	_inspected = false
	_muted = false
	_refresh()
	super.prepare(context, media, checkpoint)

func _load_event_data() -> bool:
	_using_fallback_data = true
	_event_data = FALLBACK_EVENT.duplicate(true)
	if not FileAccess.file_exists(cue_data_path):
		return true
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(cue_data_path))
	if not parsed is Dictionary:
		return true
	var events: Variant = parsed.get("events", [])
	if not events is Array:
		return true
	for value in events:
		if not value is Dictionary or str(value.get("event_id", "")) != EVENT_ID:
			continue
		var beats: Variant = value.get("beats", null)
		if not beats is Array or beats.is_empty():
			return true
		for beat_value in beats:
			if not beat_value is Dictionary or str(beat_value.get("cue_id", "")).is_empty():
				return true
		_event_data = value.duplicate(true)
		_using_fallback_data = false
		return true
	return true

func play_stage() -> void:
	super.play_stage()
	if state != "playing":
		return
	_start_score()
	_refresh()
	_emit_current_cue()

func pause_stage() -> void:
	super.pause_stage()
	if state == "paused" and is_instance_valid(_score) and _score.stream != null:
		_score.stream_paused = true
	_refresh()

func resume_stage() -> void:
	super.resume_stage()
	if state == "playing":
		_start_score()
	_refresh()

func finish_stage(outcome: String = "completed") -> void:
	if state not in ["playing", "paused"]:
		return
	_stop_score()
	super.finish_stage(outcome)

func skip_stage() -> void:
	_stop_score()
	super.skip_stage()

func abort_stage() -> void:
	_stop_score()
	super.abort_stage()

func cleanup_stage() -> void:
	_stop_score()
	super.cleanup_stage()

func _process(delta: float) -> void:
	if state != "playing":
		return
	_motion_time += delta
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("10151d"))
	if _paper_high_contrast:
		draw_rect(COPY_PANEL_RECT, Color.BLACK)
		draw_rect(COPY_PANEL_RECT, Color.WHITE, false, 2.0)
	elif _paper_enabled:
		draw_style_box(InkUi.panel(), COPY_PANEL_RECT)
	draw_rect(Rect2(17, 76, 286, 218), Color("171e28"))
	if _private_room_background != null:
		draw_texture_rect(_private_room_background, Rect2(17, 76, 286, 218), false)
	draw_rect(Rect2(17, 76, 286, 218), Color("66717c"), false, 1.0)
	if _private_room_background == null:
		draw_line(Vector2(34, 271), Vector2(286, 271), Color("48515c"), 1.0)
	var center := Vector2(159, 174)
	match _current_visual():
		"han_awake":
			var breathe := 0.5 + 0.5 * sin(_motion_time * 1.4)
			var halo_radius := 55.0 + breathe * 3.0
			draw_arc(center, halo_radius, 0.0, TAU, 64, Color(0.12, 0.19, 0.22, 0.32), 3.0)
			draw_arc(center, halo_radius, 0.0, TAU, 64, Color(0.72, 0.83, 0.79, 0.48 + breathe * 0.12), 1.5)
			_draw_abstract_person(center, Color("91a9ad"))
		"mo_dead":
			_draw_fallen_person(center, Color("78818a"))
		"yu_escapes":
			_draw_fallen_person(center, Color("829198"))
			_draw_yu_escape(center)

func _fallen_person_origin(center: Vector2) -> Vector2:
	return center + FALLEN_PERSON_OFFSET

func _yu_escape_origin(center: Vector2) -> Vector2:
	return _fallen_person_origin(center) + Vector2(-30.0, -18.0)

func _yu_escape_progress() -> float:
	return clampf(_motion_time / 3.6, 0.0, 1.0)

func _yu_escape_position(center: Vector2, progress: float) -> Vector2:
	var origin := _yu_escape_origin(center)
	var destination := Vector2(278.0, 96.0)
	var eased := progress * progress * (3.0 - 2.0 * progress)
	return origin.lerp(destination, eased) + Vector2(0.0, -sin(progress * PI) * 16.0)

func _yu_escape_brightness(progress: float) -> float:
	return lerpf(0.88, 0.0, progress)

func _draw_yu_escape(center: Vector2) -> void:
	var progress := _yu_escape_progress()
	var origin := _yu_escape_origin(center)
	var orb := _yu_escape_position(center, progress)
	var brightness := _yu_escape_brightness(progress)
	var pulse := 0.94 + 0.06 * sin(_motion_time * 8.0)
	# A faint path starts beside the fallen figure and arcs toward the scene edge.
	for segment in range(6):
		var from_progress := progress * float(segment) / 6.0
		var to_progress := progress * float(segment + 1) / 6.0
		var from_point := _yu_escape_position(center, from_progress)
		var to_point := _yu_escape_position(center, to_progress)
		var trail_alpha := brightness * (0.10 + float(segment) * 0.012)
		draw_line(from_point, to_point, Color(0.38, 0.79, 0.55, trail_alpha), 1.2)
	var origin_focus := (1.0 - progress) * brightness
	if origin_focus > 0.02:
		draw_arc(origin, 12.0 + sin(_motion_time * 5.0) * 2.0, 0.0, TAU, 32,
			Color(0.50, 0.84, 0.61, origin_focus * 0.28), 1.2)
	var orb_radius := lerpf(11.0, 4.5, progress) * pulse
	draw_circle(orb, orb_radius, Color(0.38, 0.79, 0.55, brightness * 0.76))
	draw_circle(orb, orb_radius * 0.38, Color(0.70, 0.95, 0.72, brightness))
	for index in range(4):
		var tail_progress := maxf(0.0, progress - float(index + 1) * 0.045)
		var tail_point := _yu_escape_position(center, tail_progress)
		var tail_alpha := brightness * (0.24 - float(index) * 0.045)
		draw_circle(tail_point, 2.4 - float(index) * 0.35, Color(0.38, 0.79, 0.55, tail_alpha))

func _draw_fallen_person(center: Vector2, tint: Color) -> void:
	# Reuse the same faceless vector figure, rotated onto the room floor.
	draw_set_transform(_fallen_person_origin(center), FALLEN_PERSON_ROTATION, Vector2.ONE)
	_draw_abstract_person(Vector2.ZERO, tint)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_abstract_person(origin: Vector2, tint: Color) -> void:
	# Keep the existing actor legible against the provisional grey stone wall.
	var edge := Color("263139")
	draw_circle(origin + Vector2(0, -38), 15.0, edge)
	draw_rect(Rect2(origin + Vector2(-19, -22), Vector2(38, 62)), edge)
	draw_line(origin + Vector2(-10, 34), origin + Vector2(-16, 62), edge, 9.0)
	draw_line(origin + Vector2(10, 34), origin + Vector2(16, 62), edge, 9.0)
	draw_circle(origin + Vector2(0, -38), 13.0, tint)
	draw_rect(Rect2(origin + Vector2(-17, -20), Vector2(34, 58)), tint)
	draw_line(origin + Vector2(-10, 34), origin + Vector2(-16, 62), tint, 6.0)
	draw_line(origin + Vector2(10, 34), origin + Vector2(16, 62), tint, 6.0)

func _build_ui() -> void:
	_title = _label("Title", "", Vector2(21, 16), Vector2(596, 45), 21)
	register_accessible_caption(_title, 21, Color("f1eee5"))
	_body = _label("Story", "", Vector2(327, 88), Vector2(292, 93), 20)
	register_accessible_caption(_body, 20, InkUi.INK if _paper_enabled else Color("f1eee5"))
	_detail = _label("Detail", "", Vector2(327, 187), Vector2(292, 68), 15)
	register_accessible_caption(_detail, 15, InkUi.INK if _paper_enabled else Color("bdc7c8"))
	_status = _label("FallbackStatus", "", Vector2(328, 260), Vector2(292, 28), 12)
	register_accessible_caption(_status, 12, InkUi.INK if _paper_enabled else Color("d2b982"))

	_inspect_button = _button("Inspect", "重看当前事实", Vector2(20, 307), Vector2(135, 39))
	_inspect_button.pressed.connect(_inspect)
	_sound_button = _button("Sound", "配乐：开", Vector2(162, 307), Vector2(108, 39))
	_sound_button.pressed.connect(_toggle_sound)
	_next_button = _button("Next", "继续", Vector2(378, 307), Vector2(112, 39))
	_next_button.pressed.connect(_advance)
	_skip_button = _button("Skip", "跳过", Vector2(497, 307), Vector2(121, 39))
	_skip_button.pressed.connect(skip_stage)
	_next_button.grab_focus()

	_score = AudioStreamPlayer.new()
	_score.name = "ProceduralScore"
	_score.process_mode = Node.PROCESS_MODE_ALWAYS
	_score.volume_db = -26.0
	_score.stream = _make_local_score(score_sample_rate)
	add_child(_score)
	if _score.stream == null:
		_score_unavailable = true
		_sound_button.text = "配乐不可用"
		_sound_button.disabled = true
	var initial_scale := Globals.user_prefs.ui_text_scale if Globals.user_prefs != null else 1.0
	var initial_high_contrast := Globals.user_prefs.high_contrast_ui if Globals.user_prefs != null else false
	apply_accessibility_preferences(initial_scale, initial_high_contrast)

func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
	_ui_text_scale = clampf(text_scale, 0.9, 1.4)
	_paper_high_contrast = high_contrast
	super.apply_accessibility_preferences(text_scale, high_contrast)
	_apply_accessible_button_scale(_ui_text_scale)
	_apply_paper_controls()
	queue_redraw()

func _apply_accessible_button_scale(text_scale: float) -> void:
	var scaled_size := maxi(1, roundi(15.0 * clampf(text_scale, 0.9, 1.4)))
	for button: Button in [_inspect_button, _sound_button, _next_button, _skip_button]:
		if is_instance_valid(button):
			button.add_theme_font_size_override("font_size", scaled_size)

func _apply_paper_controls() -> void:
	if not _paper_enabled:
		return
	for button: Button in [_inspect_button, _sound_button, _next_button, _skip_button]:
		if not is_instance_valid(button):
			continue
		if not _paper_high_contrast:
			InkUi.apply_button(button)
		else:
			for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
				button.remove_theme_stylebox_override(style_name)
			for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
				button.remove_theme_color_override(color_name)

func _label(node_name: String, content: String, at: Vector2, dimensions: Vector2, font_size: int) -> Label:
	return STAGE_CONTROL_FACTORY.add_label(self, node_name, content, at, dimensions, font_size, Color("f1eee5"))

func _button(node_name: String, content: String, at: Vector2, dimensions: Vector2) -> Button:
	return STAGE_CONTROL_FACTORY.add_button(self, node_name, content, at, dimensions, 15)

func _make_local_score(sample_rate: int) -> AudioStreamWAV:
	if sample_rate < 8000 or sample_rate > 48000:
		return null
	var frame_count := sample_rate * 5
	var pcm := PackedByteArray()
	pcm.resize(frame_count * 2)
	for frame in range(frame_count):
		var t := float(frame) / float(sample_rate)
		var envelope := 0.48 + 0.10 * cos(TAU * t / 5.0)
		var wave := (sin(TAU * 130.81 * t) * 0.075 + sin(TAU * 196.0 * t) * 0.032) * envelope
		pcm.encode_s16(frame * 2, int(clamp(wave, -0.8, 0.8) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frame_count
	stream.data = pcm
	return stream

func _inspect() -> void:
	if state != "playing":
		return
	_inspected = not _inspected
	_refresh()
	var beat: Dictionary = _current_beat()
	cue_reached.emit(str(beat.get("inspection_cue_id", "frm_mo_transfer_fact_reviewed_%d" % _beat)), token)

func _toggle_sound() -> void:
	if state != "playing" or _score.stream == null:
		return
	_muted = not _muted
	_score.stream_paused = _muted
	_sound_button.text = "配乐：静音" if _muted else "配乐：开"

func _advance() -> void:
	if state != "playing":
		return
	if _beat >= _beats().size() - 1:
		finish_stage("completed")
		return
	_beat += 1
	_motion_time = 0.0
	_inspected = false
	_refresh()
	_emit_current_cue()

func _refresh() -> void:
	var beat := _current_beat()
	var title_text := str(beat.get("title", "CH0057｜变故之后"))
	var beat_count := _beats().size()
	if beat_count > 0:
		title_text += " · %d/%d" % [clampi(_beat, 0, beat_count - 1) + 1, beat_count]
	_title.text = title_text
	_body.text = str(beat.get("body", ""))
	_detail.text = str(beat.get("detail", "")) if _inspected else ""
	var status_messages: Array[String] = []
	if _using_fallback_data:
		status_messages.append("本地备用字幕与矢量图已启用。")
	if _score_unavailable:
		status_messages.append("本地配乐不可用：静音演出仍可继续。")
	_status.text = " ".join(status_messages)
	_next_button.text = "结束" if _beat >= _beats().size() - 1 else "继续"
	var controls_paused := state == "paused"
	_inspect_button.disabled = controls_paused
	_sound_button.disabled = controls_paused or _score_unavailable or _score.stream == null
	_next_button.disabled = controls_paused
	_skip_button.disabled = controls_paused
	_sound_button.text = "配乐：静音" if _muted else "配乐：开"
	queue_redraw()

func _emit_current_cue() -> void:
	var beat := _current_beat()
	cue_reached.emit(str(beat.get("cue_id", "")), token)

func _current_beat() -> Dictionary:
	var beats := _beats()
	if beats.is_empty():
		return {}
	return beats[clampi(_beat, 0, beats.size() - 1)] as Dictionary

func _beats() -> Array:
	var beats: Variant = _event_data.get("beats", [])
	return beats if beats is Array else []

func _current_visual() -> String:
	return str(_current_beat().get("visual", "han_awake"))

func _start_score() -> void:
	if not is_instance_valid(_score) or _score.stream == null:
		return
	if not _score.playing:
		_score.play()
	_score.stream_paused = _muted

func _stop_score() -> void:
	if is_instance_valid(_score) and _score.playing:
		_score.stop()
