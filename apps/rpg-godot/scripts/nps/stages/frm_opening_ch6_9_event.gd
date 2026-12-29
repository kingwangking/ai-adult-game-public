extends NPSStage
## Fixed-outcome, source-bounded CH0008/CH0009 presentation.
## Host/Save settlement remains in the existing bridge; this stage only presents.
## Source anchors: BOOK-FRM/02_chapters/CH0008.txt L8-L38 and CH0009.txt L8-L17.

const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")
const CAPTION_PANEL := Rect2(24.0, 218.0, 592.0, 142.0)
const SCENE_HEIGHT := 212.0
const PRIVATE_ART_LOADER := preload("res://scripts/frm/reuse/frm_private_art_trial_loader.gd")
const WRIST_ART_NAME := "CH8-wrist-exam-ART-PROVISIONAL.png"
const WRIST_ART_SHA := "aab87acde6feb79f9c6b7309cba98c8660ab86f761d809f12e07ab1520fdc5cf"

@export var score: NPSStageScore

var _event_beats: Array[Dictionary] = []
var _event_id := ""
var _composition := "stone_chamber"
var _beat := 0
var _motion_time := 0.0
var _motion_visual_origin := 0.0
var _camera_focus_x := 320.0
var _camera_zoom := 1.0
var _camera_tween: Tween
var _title: Label
var _speaker: Label
var _body: Label
var _next_button: Button
var _pause_button: Button
var _skip_button: Button
var _high_contrast := false
var _wrist_art: Texture2D
var _stage_media: NPSStageMedia
var _media_accent := Color.TRANSPARENT
var _paper_overlay_texture: Texture2D
var _edition_caption: Label
var _composition_view: SubViewportContainer
var _composition_instance: NPSStageComposition
var _voice: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	_voice = AudioStreamPlayer.new()
	_voice.name = "BoundVoice"
	_voice.bus = "Master"
	add_child(_voice)
	if OS.is_debug_build() and score != null and score.event_id == "frm_event_formula_assessment":
		_wrist_art = PRIVATE_ART_LOADER.load_enabled_png("OPENING_ART_TRIAL", WRIST_ART_NAME,
			WRIST_ART_SHA, Vector2i(1672, 941), OS.get_environment("OPENING_ART_ROOT"))
	queue_redraw()


func prepare(context: Dictionary, media: Resource, checkpoint: Dictionary) -> void:
	token = str(context.get("token", ""))
	var requested_event := str(context.get("event_id", ""))
	var context_map := str(context.get("map_id", ""))
	if token.is_empty():
		stage_failed.emit("no_token", token)
		return
	if score == null:
		stage_failed.emit("score_missing", token)
		return
	var score_error := score.validation_error()
	if not score_error.is_empty():
		stage_failed.emit("score_invalid:" + score_error, token)
		return
	if requested_event != score.event_id:
		stage_failed.emit("frm_event_mismatch", token)
		return
	if context_map != score.map_id:
		stage_failed.emit("frm_map_mismatch", token)
		return
	_event_id = score.event_id
	_composition = score.composition
	_event_beats = score.beats.duplicate(true)
	_mount_composition()
	_beat = 0
	_motion_time = 0.0
	_camera_focus_x = float(_event_beats[0].get("focus_x", 320.0))
	_camera_zoom = float(_event_beats[0].get("zoom", 1.0))
	_apply_stage_media(media)
	super.prepare(context, media, checkpoint)
	_refresh()


func play_stage() -> void:
	super.play_stage()
	_refresh()
	_refresh_pause_controls()
	if state == "playing" and not _event_beats.is_empty():
		cue_reached.emit(str(_event_beats[_beat]["cue"]), token)
		_emit_presentation_checkpoint()


func _process(delta: float) -> void:
	if state == "playing":
		_motion_time += delta
		if not reduced_motion:
			queue_redraw()


func _build_ui() -> void:
	_title = _label("OpeningBeatTitle", "", Vector2(24, 14), Vector2(590, 40), 22)
	_title.add_theme_color_override("font_color", Color("f0d8a5"))
	_title.add_theme_color_override("font_shadow_color", Color("111510", 0.88))
	_title.add_theme_constant_override("shadow_offset_x", 2)
	_title.add_theme_constant_override("shadow_offset_y", 2)
	_edition_caption = _label("TechnicalEdition", "", Vector2(26, 55), Vector2(440, 18), 10)
	_edition_caption.visible = false
	_apply_caption_accessibility(_edition_caption, 10)
	_speaker = _label("OpeningBeatSpeaker", "", Vector2(43, 224), Vector2(400, 25), 14)
	_speaker.add_theme_color_override("font_color", Color("dfc383"))
	_body = _label("OpeningBeatCaption", "", Vector2(43, 255), Vector2(550, 64), 18)
	_body.add_theme_color_override("font_color", Color("f4ead4"))
	_body.add_theme_constant_override("line_spacing", 2)
	_apply_caption_accessibility(_title, 22)
	_apply_caption_accessibility(_speaker, 14)
	_apply_caption_accessibility(_body, 18)
	_next_button = _button("Continue", "继续", Vector2(462, 329), Vector2(92, 26))
	_next_button.pressed.connect(_advance)
	_skip_button = _button("Skip", "跳过", Vector2(558, 329), Vector2(58, 26))
	_skip_button.pressed.connect(skip_stage)
	_pause_button = _button("Pause", "暂停", Vector2(24, 329), Vector2(82, 26))
	_pause_button.pressed.connect(_toggle_pause)
	_apply_button_style()
	_next_button.grab_focus()


func _label(node_name: String, copy: String, at: Vector2, dimensions: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.name = node_name
	label.position = at
	label.size = dimensions
	label.text = copy
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("f4ead4"))
	add_child(label)
	return label


func _button(node_name: String, copy: String, at: Vector2, dimensions: Vector2) -> Button:
	var button := Button.new()
	button.name = node_name
	button.position = at
	button.size = dimensions
	button.text = copy
	button.add_theme_font_size_override("font_size", 14)
	add_child(button)
	return button


func _apply_button_style() -> void:
	_high_contrast = bool(Globals.user_prefs.high_contrast_ui) if Globals.user_prefs != null else false
	if not InkUi.enabled():
		return
	if _high_contrast:
		for button: Button in [_next_button, _skip_button, _pause_button]:
			for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
				button.remove_theme_stylebox_override(style_name)
			for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
				button.remove_theme_color_override(color_name)
		return
	InkUi.apply_button(_next_button)
	InkUi.apply_button(_skip_button)
	InkUi.apply_button(_pause_button)


func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
	_high_contrast = high_contrast
	super.apply_accessibility_preferences(text_scale, high_contrast)
	if is_instance_valid(_next_button) and is_instance_valid(_skip_button):
		_apply_button_style()


func apply_presentation_preferences(value: bool) -> void:
	super.apply_presentation_preferences(value)
	if _composition_instance != null and not _event_beats.is_empty():
		_composition_instance.apply_beat(_event_beats[_beat], value)
	_motion_visual_origin = _motion_time
	if value:
		if is_instance_valid(_camera_tween):
			_camera_tween.kill()
		_camera_tween = null
		_snap_camera_to_beat()
	queue_redraw()


func capture_presentation_checkpoint() -> Dictionary:
	var snapshot := super.capture_presentation_checkpoint()
	snapshot["version"] = 1
	snapshot["event_id"] = _event_id
	snapshot["cue_id"] = str(_event_beats[clampi(_beat, 0, _event_beats.size() - 1)].get("cue", "")) if not _event_beats.is_empty() else ""
	# Save authored beat boundaries, never a decoded/rendered frame position.
	snapshot["local_elapsed"] = 0.0
	return snapshot


func restore_presentation_checkpoint(snapshot: Dictionary) -> void:
	super.restore_presentation_checkpoint(snapshot)
	if _event_beats.is_empty():
		return
	var restored_beat := -1
	var version_value: Variant = snapshot.get("version", 0)
	var event_value: Variant = snapshot.get("event_id", "")
	var cue_value: Variant = snapshot.get("cue_id", "")
	var elapsed_value: Variant = snapshot.get("local_elapsed", 0.0)
	var elapsed_is_safe := false
	if typeof(elapsed_value) in [TYPE_INT, TYPE_FLOAT]:
		elapsed_is_safe = is_finite(float(elapsed_value))
	if typeof(version_value) == TYPE_INT and version_value == 1 \
		and typeof(event_value) == TYPE_STRING and event_value == _event_id \
		and typeof(cue_value) == TYPE_STRING and elapsed_is_safe:
		var requested_cue: String = cue_value
		for index in _event_beats.size():
			if str(_event_beats[index].get("cue", "")) == requested_cue:
				restored_beat = index
				break
	# Unknown cues or an event mismatch fall back to this event's first authored beat.
	_beat = maxi(0, restored_beat)
	_motion_time = 0.0
	_motion_visual_origin = 0.0
	_snap_camera_to_beat()
	_refresh()


func _emit_presentation_checkpoint() -> void:
	presentation_checkpoint.emit(capture_presentation_checkpoint(), token)


func _apply_stage_media(media: Resource) -> void:
	_stage_media = media as NPSStageMedia if media is NPSStageMedia else null
	_media_accent = _stage_media.accent if _stage_media != null else Color.TRANSPARENT
	_paper_overlay_texture = _stage_media.texture if _stage_media != null \
		and _stage_media.texture_role == "paper_overlay" else null
	_edition_caption.text = _stage_media.edition_caption if _stage_media != null else ""
	_edition_caption.visible = _stage_media != null and not _edition_caption.text.is_empty()
	queue_redraw()


func _draw_media_paper_overlay(target: Rect2) -> void:
	if _paper_overlay_texture == null or target.size.x <= 0.0 or target.size.y <= 0.0:
		return
	var inset := Rect2(target.position + Vector2(2.0, 2.0), target.size - Vector2(4.0, 4.0))
	var tint := _media_accent
	tint.a = 0.20
	draw_texture_rect(_paper_overlay_texture, inset, false, tint)


func pause_stage() -> void:
	super.pause_stage()
	if _composition_instance != null: _composition_instance.set_paused(true)
	if _voice != null: _voice.stream_paused = true
	if state == "paused" and is_instance_valid(_camera_tween) and _camera_tween.is_valid():
		_camera_tween.pause()
	_refresh_pause_controls()


func resume_stage() -> void:
	super.resume_stage()
	if _composition_instance != null: _composition_instance.set_paused(false)
	if _voice != null: _voice.stream_paused = false
	if state == "playing" and is_instance_valid(_camera_tween) and _camera_tween.is_valid():
		_camera_tween.play()
	_refresh_pause_controls()


func _toggle_pause() -> void:
	if state == "playing":
		pause_stage()
	elif state == "paused":
		resume_stage()


func _refresh_pause_controls() -> void:
	if is_instance_valid(_pause_button):
		_pause_button.text = "继续演出" if state == "paused" else "暂停"
	if is_instance_valid(_next_button):
		_next_button.disabled = state == "paused"
	if is_instance_valid(_skip_button):
		_skip_button.disabled = state == "paused"


func _advance() -> void:
	if state != "playing" or _event_beats.is_empty():
		return
	if _beat >= _event_beats.size() - 1:
		finish_stage("completed")
		return
	_beat += 1
	_motion_time = 0.0
	_motion_visual_origin = 0.0
	_refresh()
	_animate_camera_to_beat()
	cue_reached.emit(str(_event_beats[_beat]["cue"]), token)
	_emit_presentation_checkpoint()


func cleanup_stage() -> void:
	_clear_composition()
	if _voice != null: _voice.stop()
	if is_instance_valid(_camera_tween):
		_camera_tween.kill()
	_camera_tween = null
	_beat = 0
	_motion_time = 0.0
	_motion_visual_origin = 0.0
	_camera_focus_x = 320.0
	_camera_zoom = 1.0
	_apply_stage_media(null)
	super.cleanup_stage()
	_refresh()


func finish_stage(outcome: String = "completed") -> void:
	if state not in ["playing", "paused"]:
		return
	if _composition_instance != null: _composition_instance.cleanup()
	if _voice != null: _voice.stop()
	if is_instance_valid(_camera_tween):
		_camera_tween.kill()
	_camera_tween = null
	super.finish_stage(outcome)


func _animate_camera_to_beat() -> void:
	if is_instance_valid(_camera_tween):
		_camera_tween.kill()
	_camera_tween = null
	if reduced_motion:
		_snap_camera_to_beat()
		return
	var beat: Dictionary = _event_beats[_beat]
	_camera_tween = create_tween()
	_camera_tween.set_trans(Tween.TRANS_CUBIC)
	_camera_tween.set_ease(Tween.EASE_IN_OUT)
	_camera_tween.tween_property(self, "_camera_focus_x", float(beat.get("focus_x", 320.0)), 0.52)
	_camera_tween.parallel().tween_property(self, "_camera_zoom", float(beat.get("zoom", 1.0)), 0.52)


func _snap_camera_to_beat() -> void:
	if _event_beats.is_empty():
		_camera_focus_x = 320.0
		_camera_zoom = 1.0
		return
	var beat: Dictionary = _event_beats[clampi(_beat, 0, _event_beats.size() - 1)]
	_camera_focus_x = float(beat.get("focus_x", 320.0))
	_camera_zoom = float(beat.get("zoom", 1.0))


func _refresh() -> void:
	if _title == null or _event_beats.is_empty():
		return
	var beat: Dictionary = _event_beats[_beat]
	_title.text = str(beat["title"])
	_edition_caption.visible = state not in ["detached", "completed", "skipped", "aborted", "failed"] and not _edition_caption.text.is_empty()
	_speaker.text = str(beat.get("speaker", ""))
	_body.text = str(beat["body"])
	if _voice != null: _voice.stop()
	if score.text_bindings != null and beat.has("text_id"):
		var resolved := score.text_bindings.resolve(str(beat.text_id), str(beat.body))
		_body.text = resolved.text
		if _voice != null and state == "playing":
			_voice.stop()
			_voice.stream = resolved.voice
			if _voice.stream != null: _voice.play()
	if _composition_instance != null:
		_composition_instance.apply_beat(beat, reduced_motion or state != "playing")
	_next_button.text = score.return_label if _beat == _event_beats.size() - 1 else "继续"
	queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if state != "playing" or not event.is_action_pressed("ui_accept", false, true):
		return
	var focus := get_viewport().gui_get_focus_owner()
	if focus is BaseButton and is_ancestor_of(focus):
		return # The focused button owns the press/release pair; do not advance twice.
	get_viewport().set_input_as_handled()
	_advance()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("14171c"))
	if _high_contrast:
		draw_rect(CAPTION_PANEL, Color.BLACK)
	elif InkUi.enabled():
		draw_style_box(InkUi.panel(), CAPTION_PANEL)
	else:
		draw_rect(CAPTION_PANEL, Color("1a211f", 0.96))
	if not _high_contrast:
		_draw_media_paper_overlay(CAPTION_PANEL)
	if _composition_instance != null:
		pass # The local SubViewport owns visual roles and camera; caption rail stays here.
	elif _wrist_art != null and _current_visual() == "han_exam":
		# An authored insert shot, not a replacement for later shoulder/acceptance action.
		# Keep the wrist above the existing subtitle rail; pause freezes the small push-in.
		var shot_scale := 1.0 + minf(_visual_motion_time() / 4.0, 1.0) * 0.012
		var shot_size := Vector2(640.0, 360.0) * shot_scale
		draw_texture_rect(_wrist_art, Rect2((Vector2(640.0, 360.0) - shot_size) * 0.5, shot_size), false)
	else:
		_draw_room()
		var focus := Vector2(_camera_focus_x, SCENE_HEIGHT * 0.52)
		var transform_scale := Vector2(_camera_zoom, _camera_zoom)
		draw_set_transform(Vector2(320.0, SCENE_HEIGHT * 0.52) - focus * transform_scale, 0.0, transform_scale)
		_draw_moment(_current_visual())
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _high_contrast:
		draw_rect(CAPTION_PANEL, Color.WHITE, false, 2.0)
	elif InkUi.enabled():
		if _media_accent.a > 0.0:
			draw_rect(CAPTION_PANEL, _media_accent, false, 1.0)
	else:
		draw_rect(CAPTION_PANEL, _media_accent if _media_accent.a > 0.0 else Color("c8ad78"), false, 1.5)


func _clear_composition() -> void:
	if is_instance_valid(_composition_instance):
		_composition_instance.cleanup()
	_composition_instance = null
	if is_instance_valid(_composition_view):
		_composition_view.free()
	_composition_view = null

func _mount_composition() -> void:
	_clear_composition()
	if score.composition_scene == null:
		return
	_composition_view = SubViewportContainer.new()
	_composition_view.name = "CompositionView"
	_composition_view.size = Vector2(640, 212)
	_composition_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_composition_view)
	move_child(_composition_view, 0)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(640, 212)
	viewport.disable_3d = true
	viewport.transparent_bg = false
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_composition_view.add_child(viewport)
	_composition_instance = score.composition_scene.instantiate() as NPSStageComposition
	viewport.add_child(_composition_instance)

func _draw_room() -> void:
	if _composition == "examination_hall":
		_draw_exam_hall()
	else:
		_draw_stone_chamber()


func _draw_exam_hall() -> void:
	draw_rect(Rect2(0, 0, 640, SCENE_HEIGHT), Color("344039"))
	draw_rect(Rect2(0, 0, 640, 28), Color("252d29"))
	for x in [36.0, 82.0, 556.0, 602.0]:
		draw_rect(Rect2(x, 28, 9, 174), Color("4d463b"))
		draw_line(Vector2(x + 4, 28), Vector2(x + 4, 202), Color("8b7656", 0.45), 1.0)
	draw_rect(Rect2(96, 53, 448, 5), Color("857458"))
	draw_rect(Rect2(113, 58, 414, 2), Color("b2a17c", 0.58))
	# A low examination table and restrained lattice imply the valley's clinic hall.
	draw_rect(Rect2(76, 155, 126, 10), Color("53483a"))
	draw_rect(Rect2(82, 165, 7, 48), Color("3c3932"))
	draw_rect(Rect2(189, 165, 7, 48), Color("3c3932"))
	draw_rect(Rect2(0, 207, 640, 19), Color("574d40"))
	draw_line(Vector2(0, 207), Vector2(640, 207), Color("a4916d", 0.65), 1.5)
	for x in range(0, 640, 38):
		draw_line(Vector2(x, 208), Vector2(x + 28, 226), Color("71624d", 0.44), 1.0)
	draw_rect(Rect2(430, 68, 116, 76), Color("27312d"))
	draw_rect(Rect2(436, 74, 104, 64), Color("5b6759"))
	for x in [470.0, 505.0]:
		draw_line(Vector2(x, 74), Vector2(x, 138), Color("29312b"), 3.0)
	draw_line(Vector2(436, 106), Vector2(540, 106), Color("29312b"), 3.0)


func _draw_stone_chamber() -> void:
	draw_rect(Rect2(0, 0, 640, SCENE_HEIGHT), Color("333a3c"))
	for x in [18.0, 78.0, 142.0, 498.0, 560.0, 622.0]:
		draw_line(Vector2(x, 0), Vector2(x + (x - 320.0) * 0.08, 206), Color("697071", 0.31), 1.0)
	draw_arc(Vector2(320, 54), 238, PI, TAU, 48, Color("777b77", 0.36), 2.0)
	draw_arc(Vector2(320, 54), 220, PI, TAU, 48, Color("242b2d"), 4.0)
	draw_rect(Rect2(0, 207, 640, 19), Color("484b47"))
	draw_line(Vector2(0, 207), Vector2(640, 207), Color("a39a83", 0.6), 1.5)
	# The dim doorway and stone sill establish an enclosed practice room without borrowed art.
	draw_rect(Rect2(514, 76, 82, 130), Color("24292a"))
	draw_rect(Rect2(522, 84, 66, 121), Color("182022"))
	draw_line(Vector2(514, 76), Vector2(514, 206), Color("8b826d", 0.7), 3.0)
	draw_line(Vector2(596, 76), Vector2(596, 206), Color("8b826d", 0.7), 3.0)
	draw_rect(Rect2(218, 190, 204, 17), Color("615d52"))
	draw_rect(Rect2(225, 186, 190, 6), Color("8b8068"))


func _current_visual() -> String:
	return str(_event_beats[_beat].get("visual", "")) if not _event_beats.is_empty() else ""


func _draw_moment(visual: String) -> void:
	var floor_y := SCENE_HEIGHT - 13.0
	var motion_time := _visual_motion_time()
	var breath := sin(motion_time * 2.0) * 1.5
	match visual:
		"zhang":
			_draw_person(Vector2(260, floor_y), Color("66765f"), 1.32, "downcast", -1)
			_draw_person(Vector2(390, floor_y), Color("806a53"), 1.35, "watch", -1)
			_draw_person(Vector2(520, floor_y), Color("393f3b"), 1.28, "seated", -1)
			_draw_book_table()
		"zhang_result":
			_draw_person(Vector2(202, floor_y), Color("66765f"), 1.36, "downcast", -1)
			_draw_person(Vector2(413, floor_y), Color("806a53"), 1.34, "turn", -1)
			_draw_person(Vector2(526, floor_y), Color("393f3b"), 1.28, "observe", -1)
			_draw_book_table()
			draw_arc(Vector2(412, floor_y - 64), 37.0, -0.3, 0.7, 28, Color("aaa995", 0.28), 1.5)
		"han_exam":
			var han_position := Vector2(354, floor_y)
			var mo_position := Vector2(500, floor_y)
			var han_scale := 1.42
			var mo_scale := 1.33
			var reach := _exam_reach_progress()
			_draw_person(Vector2(180, floor_y), Color("66765f"), 1.12, "watch", 1)
			# Han and Mo face one another and gradually meet at Han's outstretched wrist.
			_draw_person(han_position, Color("806a53"), han_scale, "examined", 1, breath)
			_draw_person(mo_position, Color("393f3b"), mo_scale, "exam", -1, breath)
			_draw_book_table()
			var han_wrist := _exam_wrist_position(han_position, han_scale, 1, reach)
			var mo_wrist := _exam_wrist_position(mo_position, mo_scale, -1, reach)
			var contact := han_wrist.lerp(mo_wrist, 0.5)
			var contact_strength := clampf((reach - 0.78) / 0.22, 0.0, 1.0) * 0.45
			_draw_cooling_sensation(contact, contact_strength)
		"han_result":
			var han_position := Vector2(277, floor_y)
			var han_scale := 1.38
			_draw_person(han_position, Color("806a53"), han_scale, "steady", 1, breath)
			_draw_person(Vector2(417, floor_y), Color("393f3b"), 1.36, "observe", -1, breath)
			var han_wrist := han_position + Vector2(25.0, -24.0) * han_scale
			_draw_cooling_sensation(han_wrist, 0.58)
		"split_paths":
			if _composition == "examination_hall":
				_draw_person(Vector2(238, floor_y), Color("806a53"), 1.34, "steady", 1)
				_draw_person(Vector2(416, floor_y), Color("393f3b"), 1.38, "excited", -1, breath)
				_draw_person(Vector2(535, floor_y), Color("66765f"), 1.36, "accept", -1, breath)
			else:
				_draw_person(Vector2(212, floor_y), Color("806a53"), 1.34, "steady", 1)
				_draw_person(Vector2(425, floor_y), Color("393f3b"), 1.34, "instruct", -1)
				_draw_person(Vector2(537, floor_y), Color("66765f"), 1.36, "accept", -1, breath)
				draw_line(Vector2(178, floor_y + 4), Vector2(330, floor_y + 4), Color("b59d72", 0.68), 2.0)
				draw_line(Vector2(330, floor_y + 4), Vector2(515, floor_y - 16), Color("899d7f", 0.7), 2.0)
		"practice":
			_draw_person(Vector2(322, floor_y + breath), Color("806a53"), 1.44, "seated", 1)
			for index in range(3):
				var radius := 40.0 + index * 15.0 + sin(motion_time + float(index)) * 1.8
				draw_arc(Vector2(322, floor_y - 69), radius, PI * 1.12, PI * 1.88, 36, Color("bdad86", 0.22 - index * 0.035), 1.8)
		"breakthrough":
			_draw_person(Vector2(322, floor_y), Color("806a53"), 1.44, "seated", 1, breath)
			for index in range(4):
				var radius := 26.0 + float(index) * 18.0 + sin(motion_time * 1.4 + float(index)) * 3.0
				draw_arc(Vector2(322, floor_y - 70), radius, 0.0, TAU, 56, Color("d6c89f", 0.34 - float(index) * 0.055), 1.6)
		"strain":
			_draw_person(Vector2(322, floor_y), Color("806a53"), 1.42, "hurt", 1, breath)
			draw_line(Vector2(307, floor_y - 80), Vector2(319, floor_y - 62), Color("d89179", 0.9), 3.0)
			draw_line(Vector2(319, floor_y - 62), Vector2(305, floor_y - 48), Color("d89179", 0.82), 2.0)
		"treatment":
			_draw_person(Vector2(270, floor_y), Color("806a53"), 1.42, "seated", 1, breath)
			_draw_person(Vector2(418, floor_y), Color("393f3b"), 1.34, "treat", -1, breath)
			_draw_medicine_table()
			draw_arc(Vector2(272, floor_y - 71), 34.0 + sin(motion_time) * 2.0, PI, TAU, 36, Color("a9c4a0", 0.34), 2.0)
	_draw_scene_grain()


func _draw_person(at: Vector2, robe: Color, scale_factor: float, pose: String, facing: int, motion := 0.0) -> void:
	# Provisional internal-preview silhouettes only: timepoint-appropriate approved
	# character art is unavailable for CH8/9; do not substitute the CH1 age-10 art.
	var sign_x := -1.0 if facing < 0 else 1.0
	var head_y := -66.0 + motion
	if pose == "downcast" or pose == "hurt":
		head_y += 5.0
	var head := at + Vector2(sign_x * 2.0, head_y) * scale_factor
	draw_circle(head, 9.5 * scale_factor, Color("cdb297"))
	var robe_points := PackedVector2Array([
		at + Vector2(-18, -52 + motion * 0.25) * scale_factor,
		at + Vector2(18, -52 + motion * 0.25) * scale_factor,
		at + Vector2(25, -12) * scale_factor,
		at + Vector2(-24, -12) * scale_factor
	])
	draw_colored_polygon(robe_points, robe)
	draw_line(at + Vector2(-18, -50) * scale_factor, at + Vector2(-22, -13) * scale_factor, robe.darkened(0.16), 2.0)
	var shoulder := at + Vector2(sign_x * 13.0, -44.0) * scale_factor
	var hand := at + Vector2(sign_x * 25.0, -24.0) * scale_factor
	match pose:
		"downcast":
			hand = at + Vector2(sign_x * 15.0, -20.0) * scale_factor
			_draw_arm(shoulder, hand, robe.darkened(0.08), scale_factor)
		"exam", "examined":
			hand = _exam_wrist_position(at, scale_factor, facing, _exam_reach_progress())
			_draw_arm(shoulder, hand, robe.darkened(0.08), scale_factor)
		"instruct":
			hand = at + Vector2(sign_x * 40.0, -54.0) * scale_factor
			_draw_arm(shoulder, hand, robe.darkened(0.08), scale_factor)
		"excited":
			hand = at + Vector2(sign_x * 42.0, -62.0 + sin(_visual_motion_time() * 6.0) * 3.0) * scale_factor
			_draw_arm(shoulder, hand, robe.darkened(0.08), scale_factor)
		"accept":
			hand = at + Vector2(sign_x * 29.0, -39.0) * scale_factor
			_draw_arm(shoulder, hand, robe.darkened(0.08), scale_factor)
		"hurt":
			hand = at + Vector2(sign_x * 5.0, -29.0) * scale_factor
			_draw_arm(shoulder, hand, robe.darkened(0.08), scale_factor)
		"treat":
			hand = at + Vector2(sign_x * 24.0, -32.0) * scale_factor
			_draw_arm(shoulder, hand, robe.darkened(0.08), scale_factor)
		"seated":
			_draw_arm(shoulder, at + Vector2(sign_x * 22.0, -13.0) * scale_factor, robe.darkened(0.08), scale_factor)
		"watch", "turn", "observe", "steady":
			_draw_arm(shoulder, hand, robe.darkened(0.08), scale_factor)
	if pose == "seated":
		draw_line(at + Vector2(-9, -13) * scale_factor, at + Vector2(-26, 0) * scale_factor, Color("282a2a"), 5.0 * scale_factor)
		draw_line(at + Vector2(9, -13) * scale_factor, at + Vector2(26, 0) * scale_factor, Color("282a2a"), 5.0 * scale_factor)
	else:
		draw_line(at + Vector2(-8, -12) * scale_factor, at + Vector2(-12, 12) * scale_factor, Color("282a2a"), 4.0 * scale_factor)
		draw_line(at + Vector2(8, -12) * scale_factor, at + Vector2(12, 12) * scale_factor, Color("282a2a"), 4.0 * scale_factor)
	if pose in ["accept", "treat"]:
		draw_circle(hand, 3.0 * scale_factor, Color("d6b89b"))


func _draw_arm(from: Vector2, to: Vector2, color: Color, scale_factor: float) -> void:
	var elbow := from.lerp(to, 0.48) + Vector2(0, -4.0 * scale_factor)
	draw_line(from, elbow, color, 5.0 * scale_factor)
	draw_line(elbow, to, color, 4.0 * scale_factor)
	draw_circle(to, 2.6 * scale_factor, Color("d6b89b"))


func _exam_reach_progress() -> float:
	if reduced_motion:
		return 1.0
	var progress := clampf(_visual_motion_time() / 0.75, 0.0, 1.0)
	return progress * progress * (3.0 - 2.0 * progress)


func _exam_wrist_position(at: Vector2, scale_factor: float, facing: int, reach: float) -> Vector2:
	var sign_x := -1.0 if facing < 0 else 1.0
	var progress := clampf(reach, 0.0, 1.0)
	var local_wrist := Vector2(sign_x * lerpf(20.0, 52.0, progress), lerpf(-18.0, -32.0, progress))
	return at + local_wrist * scale_factor


func _cooling_pulse() -> float:
	return 0.5 if reduced_motion else 0.5 + 0.5 * sin(_visual_motion_time() * 2.8)


func _draw_cooling_sensation(wrist: Vector2, strength: float) -> void:
	var intensity := clampf(strength, 0.0, 1.0)
	if intensity <= 0.01:
		return
	var pulse := _cooling_pulse()
	draw_circle(wrist, 1.8 + pulse * 0.8, Color("bed5c6", 0.08 * intensity))
	draw_arc(wrist, 5.5 + pulse * 1.5, 0.0, TAU, 32,
		Color("bed5c6", (0.19 + pulse * 0.05) * intensity), 1.0)
	draw_arc(wrist, 9.0 + (1.0 - pulse) * 1.5, 0.0, TAU, 32,
		Color("b9d8cf", (0.09 + pulse * 0.025) * intensity), 0.8)


func _draw_book_table() -> void:
	draw_rect(Rect2(482, 140, 75, 7), Color("6f5842"))
	draw_rect(Rect2(492, 147, 5, 29), Color("484238"))
	draw_rect(Rect2(545, 147, 5, 29), Color("484238"))
	draw_rect(Rect2(499, 128, 34, 11), Color("b7a77c"))
	draw_line(Vector2(516, 129), Vector2(516, 138), Color("665c4a"), 1.0)


func _draw_medicine_table() -> void:
	draw_rect(Rect2(438, 160, 52, 7), Color("645b49"))
	draw_rect(Rect2(444, 167, 4, 28), Color("48463e"))
	draw_rect(Rect2(480, 167, 4, 28), Color("48463e"))
	draw_circle(Vector2(463, 155), 5.5, Color("b8a675"))
	draw_rect(Rect2(459, 150, 8, 5), Color("d0c196"))


func _draw_scene_grain() -> void:
	for x in range(16, 640, 40):
		var opacity := 0.06 + 0.025 * sin(float(x) * 0.1 + _visual_motion_time() * 0.3)
		draw_line(Vector2(x, 20), Vector2(x + 3, SCENE_HEIGHT - 3), Color("e2d5b5", opacity), 0.6)


func _visual_motion_time() -> float:
	return 0.0 if reduced_motion else maxf(0.0, _motion_time - _motion_visual_origin)


func _apply_caption_accessibility(label: Label, base_size: int) -> void:
	register_accessible_caption(label, base_size, InkUi.INK if InkUi.enabled() else Color("f4ead4"))
