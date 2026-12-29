extends NPSStage
## Original vector-and-text adaptation of Han Li's departure, grounded in CH0001-CH0002.
## Sound is generated locally from a small tonal motif; no sample audio or network is used.

const EVENT_ID := "frm_event_departure_from_home"
const SUBTITLE_ANIMATION_LENGTH := 0.18
const DEPARTURE_TRAVEL_DURATION := 2.8
const GATHER_PICK_DURATION := 1.35
const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")

@export_range(0, 48000, 100) var motif_sample_rate: int = 22000

var _beat := 0
var _departure_elapsed := 0.0
var _gather_elapsed := 0.0
var _detail := ""
var _muted := false
var _caption_motion_paused := false
var _current_caption := ""
var _title: Label
var _body: Label
var _detail_label: Label
var _inspect_button: Button
var _sound_button: Button
var _advance_button: Button
var _sound_status: Label
var _sound: AudioStreamPlayer
var _caption_motion: AnimationPlayer
var _paper_high_contrast := false
var _stage_media: NPSStageMedia
var _media_accent := Color.TRANSPARENT
var _paper_overlay_texture: Texture2D
var _edition_caption: Label

const BEATS: Array[Dictionary] = [
	{
		"title": "CH0001｜村中童年",
		"body": "韩立年约十岁，在家中排行第四。山村生活清苦，他想走出熟悉的村子，看看外面的世界。",
		"cue": "home_at_night"
	},
	{
		"title": "CH0001｜上山拾柴",
		"body": "白日里，韩立上山拾取柴薪，也想着为最亲近的小妹带回她喜欢的红浆果。",
		"cue": "gathering_firewood"
	},
	{
		"title": "CH0001–CH0002｜第一次远行",
		"body": "三叔举荐韩立参加七玄门选拔。一个多月后，韩立随三叔乘车离家；三天后抵达青牛镇，等候门中管事来接。",
		"cue": "leaving_home"
	}
]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	queue_redraw()

func _process(delta: float) -> void:
	if state != "playing":
		return
	if _beat == 1 and _gather_elapsed < GATHER_PICK_DURATION:
		_gather_elapsed = minf(_gather_elapsed + delta, GATHER_PICK_DURATION)
		queue_redraw()
	elif _beat == 2 and _departure_elapsed < DEPARTURE_TRAVEL_DURATION:
		_departure_elapsed = minf(_departure_elapsed + delta, DEPARTURE_TRAVEL_DURATION)
		queue_redraw()

func _input(event: InputEvent) -> void:
	# The authored advance control can sit below a short Windows viewport when
	# text scaling is active. Keep this story beat completable by keyboard.
	if state != "playing" or not (event is InputEventKey):
		return
	var key := event as InputEventKey
	var pressed_key := key.physical_keycode if key.physical_keycode != 0 else key.keycode
	if not key.pressed or key.echo or pressed_key not in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		return
	get_viewport().set_input_as_handled()
	_advance()

func prepare(context: Dictionary, media: Resource, checkpoint: Dictionary) -> void:
	var received_event := str(context.get("event_id", ""))
	if received_event != EVENT_ID:
		token = str(context.get("token", ""))
		stage_failed.emit("frm_event_mismatch", token)
		return
	if state == "detached":
		_reset_local_progress()
		_apply_stage_media(media)
	super.prepare(context, media, checkpoint)
	_refresh()

func play_stage() -> void:
	super.play_stage()
	if state != "playing":
		return
	if _sound.stream != null:
		if not _sound.playing:
			_sound.play()
		_sound.stream_paused = _muted
	cue_reached.emit(str(BEATS[_beat]["cue"]), token)
	_emit_presentation_checkpoint()
	_refresh()
	_play_subtitle_reveal()

func pause_stage() -> void:
	super.pause_stage()
	if state == "paused" and _sound.stream != null:
		_sound.stream_paused = true
	_pause_subtitle_motion()
	_refresh()

func resume_stage() -> void:
	super.resume_stage()
	if state == "playing":
		if _sound.stream != null:
			if not _sound.playing:
				_sound.play()
			_sound.stream_paused = _muted
		if _caption_motion_paused:
			_caption_motion.play()
			_caption_motion_paused = false
		_refresh()

func skip_stage() -> void:
	finish_stage("skipped")

func abort_stage() -> void:
	finish_stage("aborted")

func finish_stage(outcome: String = "completed") -> void:
	if state not in ["playing", "paused"]:
		return
	_stop_sound()
	_stop_subtitle_motion()
	super.finish_stage(outcome)
	_refresh()

func cleanup_stage() -> void:
	_stop_sound()
	_stop_subtitle_motion()
	_reset_local_progress()
	_apply_stage_media(null)
	super.cleanup_stage()
	_refresh()


func apply_presentation_preferences(value: bool) -> void:
	super.apply_presentation_preferences(value)
	if value:
		# Do not leave a partially transparent or moving caption when the option
		# changes while the Stage is active.
		_reset_subtitle_presentation()
	queue_redraw()


func capture_presentation_checkpoint() -> Dictionary:
	var snapshot := super.capture_presentation_checkpoint()
	snapshot["version"] = 1
	snapshot["event_id"] = EVENT_ID
	snapshot["cue_id"] = str(BEATS[clampi(_beat, 0, BEATS.size() - 1)].get("cue", ""))
	snapshot["local_elapsed"] = _gather_elapsed if _beat == 1 else _departure_elapsed if _beat == 2 else 0.0
	return snapshot


func restore_presentation_checkpoint(snapshot: Dictionary) -> void:
	super.restore_presentation_checkpoint(snapshot)
	_reset_local_progress()
	var version_value: Variant = snapshot.get("version", 0)
	var event_value: Variant = snapshot.get("event_id", "")
	if typeof(version_value) != TYPE_INT or version_value != 1 \
		or typeof(event_value) != TYPE_STRING or event_value != EVENT_ID:
		_refresh()
		return
	var cue_value: Variant = snapshot.get("cue_id", "")
	var requested_cue: String = cue_value if typeof(cue_value) == TYPE_STRING else ""
	var restored_beat := _beat_for_cue(requested_cue)
	# Invalid or outdated authored cue IDs intentionally restart this event at
	# its first stable beat; an array index is never trusted across editions.
	_beat = maxi(0, restored_beat)
	var elapsed_value: Variant = snapshot.get("local_elapsed", 0.0)
	var local_elapsed := 0.0
	if typeof(elapsed_value) in [TYPE_INT, TYPE_FLOAT]:
		var numeric_elapsed := float(elapsed_value)
		if is_finite(numeric_elapsed):
			local_elapsed = maxf(0.0, numeric_elapsed)
	if _beat == 1:
		_gather_elapsed = clampf(local_elapsed, 0.0, GATHER_PICK_DURATION)
	elif _beat == 2:
		_departure_elapsed = clampf(local_elapsed, 0.0, DEPARTURE_TRAVEL_DURATION)
	_detail = ""
	_refresh()

func _build_ui() -> void:
	_title = _label("Title", "离开村庄", Vector2(22, 17), Vector2(600, 50), 22)
	_apply_caption_accessibility(_title, 22)
	_body = _label("Story", "", Vector2(329, 91), Vector2(285, 118), 16)
	_apply_caption_accessibility(_body, 16)
	_detail_label = _label("Detail", "", Vector2(329, 212), Vector2(285, 64), 12)
	_apply_caption_accessibility(_detail_label, 12)
	_sound_status = _label("SoundFallback", "", Vector2(330, 282), Vector2(285, 18), 13)
	_sound_status.add_theme_color_override("font_color", Color("ffd58a"))
	_edition_caption = _label("TechnicalEdition", "", Vector2(22, 68), Vector2(288, 18), 10)
	_edition_caption.visible = false
	_apply_caption_accessibility(_edition_caption, 10)

	_inspect_button = _button("Inspect", "查看时点线索", Vector2(20, 305), Vector2(140, 43))
	_inspect_button.pressed.connect(_inspect)
	_sound_button = _button("Sound", "声景：开", Vector2(169, 305), Vector2(140, 43))
	_sound_button.pressed.connect(_toggle_sound)
	_advance_button = _button("Advance", "继续", Vector2(465, 305), Vector2(155, 43))
	_advance_button.pressed.connect(_advance)
	_advance_button.grab_focus()
	_build_subtitle_animation()
	_apply_paper_controls()

	_sound = AudioStreamPlayer.new()
	_sound.name = "ProceduralSound"
	_sound.process_mode = Node.PROCESS_MODE_ALWAYS
	_sound.bus = "Music"
	_sound.volume_db = -19.0
	_sound.stream = _make_local_motif(motif_sample_rate)
	add_child(_sound)
	if _sound.stream == null:
		_sound_status.text = "本地声景不可用：静默演出仍可继续。"
		_sound_button.disabled = true

	_refresh()

func _make_local_motif(sample_rate: int) -> AudioStreamWAV:
	if sample_rate < 8000 or sample_rate > 48000:
		return null
	var frame_count := sample_rate * 4
	var pcm := PackedByteArray()
	pcm.resize(frame_count * 2)
	for frame in range(frame_count):
		var t := float(frame) / float(sample_rate)
		# A quiet, original pair of rounded tones, deliberately not a traditional instrument claim.
		var envelope := 0.55 + 0.12 * sin(TAU * t / 4.0)
		var wave := (sin(TAU * 196.0 * t) * 0.13 + sin(TAU * 293.66 * t) * 0.055) * envelope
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
	_detail = [
		"原著标明韩立当时十岁，家中有父母、兄姐与幼妹。",
		"家人盼他有份安稳营生；韩立也一直想离开村子看看外面。",
		"离家前父母反复叮嘱他在外谨慎，并留意身体。"
	][_beat]
	_detail_label.text = _detail
	_layout_caption_stack()
	cue_reached.emit("departure_detail_%d" % _beat, token)

func _toggle_sound() -> void:
	if state != "playing" or _sound.stream == null:
		return
	_muted = not _muted
	_sound.stream_paused = _muted
	_sound_button.text = "声景：关" if _muted else "声景：开"

func _advance() -> void:
	if state != "playing":
		return
	if _beat >= BEATS.size() - 1:
		finish_stage("completed")
		return
	_beat += 1
	if _beat == 1:
		_gather_elapsed = 0.0
	if _beat == 2:
		_departure_elapsed = 0.0
	_detail = ""
	_refresh()
	cue_reached.emit(str(BEATS[_beat]["cue"]), token)
	_emit_presentation_checkpoint()


func _emit_presentation_checkpoint() -> void:
	presentation_checkpoint.emit(capture_presentation_checkpoint(), token)


func _beat_for_cue(cue_id: String) -> int:
	if cue_id.is_empty():
		return -1
	for index in BEATS.size():
		if str(BEATS[index].get("cue", "")) == cue_id:
			return index
	return -1

func _refresh() -> void:
	if _title == null:
		return
	var presentation_visible := state not in ["detached", "completed", "skipped", "aborted", "failed"]
	visible = presentation_visible
	_title.visible = presentation_visible
	_body.visible = presentation_visible
	_detail_label.visible = presentation_visible
	_edition_caption.visible = presentation_visible and not _edition_caption.text.is_empty()
	_sound_status.visible = presentation_visible and not _sound_status.text.is_empty()
	_inspect_button.visible = presentation_visible
	_sound_button.visible = presentation_visible
	_advance_button.visible = presentation_visible
	_title.text = _title_for_beat(_beat)
	var next_caption := str(BEATS[_beat]["body"]) if presentation_visible else ""
	if next_caption != _current_caption:
		_current_caption = next_caption
		_body.text = next_caption
		if presentation_visible and state == "playing":
			_play_subtitle_reveal()
		else:
			_reset_subtitle_presentation()
	_detail_label.text = _detail if presentation_visible else ""
	_layout_caption_stack()
	_advance_button.text = "踏上远行" if _beat == BEATS.size() - 1 else "下一段"
	_inspect_button.disabled = state != "playing"
	_sound_button.disabled = state != "playing" or _sound.stream == null
	_sound_button.text = "声景：关" if _muted else "声景：开"
	_advance_button.disabled = state != "playing"
	queue_redraw()

func _title_for_beat(beat_index: int) -> String:
	if BEATS.is_empty():
		return "离开村庄"
	var safe_index := clampi(beat_index, 0, BEATS.size() - 1)
	var beat_title := str(BEATS[safe_index].get("title", "离开村庄"))
	var chapter_separator := beat_title.find("｜")
	if chapter_separator >= 0:
		beat_title = beat_title.substr(chapter_separator + 1)
	if beat_title.is_empty():
		beat_title = "离开村庄"
	return "%s · %d/%d" % [beat_title, safe_index + 1, BEATS.size()]

func _layout_caption_stack() -> void:
	if not is_instance_valid(_body) or not is_instance_valid(_detail_label) or not is_instance_valid(_sound_status):
		return
	if _detail_label.text.is_empty():
		_detail_label.position = Vector2(329, 212)
		_detail_label.size = Vector2(285, 64)
		_sound_status.position.y = 282.0
		return
	# Reserve the subtitle animation's starting y so the detail never crosses
	# the last story line while the caption moves up by four pixels.
	var story_top := maxf(95.0, _body.position.y)
	var story_height := maxf(_body.size.y, _body.get_combined_minimum_size().y)
	var detail_top := maxf(212.0, story_top + story_height + 4.0)
	_detail_label.position = Vector2(329, detail_top)
	_detail_label.size = Vector2(285, maxf(1.0, _detail_label.get_combined_minimum_size().y))
	_sound_status.position.y = maxf(282.0, _detail_label.position.y + _detail_label.size.y + 2.0)

func _apply_caption_accessibility(label: Label, base_size: int) -> void:
	register_accessible_caption(label, base_size, InkUi.INK if InkUi.enabled() else Color("f4ead4"))

func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
	_paper_high_contrast = high_contrast
	super.apply_accessibility_preferences(text_scale, high_contrast)
	_layout_caption_stack()
	_apply_paper_controls()
	queue_redraw()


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

func _apply_paper_controls() -> void:
	if not InkUi.enabled():
		return
	for button: Button in [_inspect_button, _sound_button, _advance_button]:
		if not is_instance_valid(button):
			continue
		if not _paper_high_contrast:
			InkUi.apply_button(button)
		else:
			# Keep the existing native dark controls and light labels in high contrast.
			for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
				button.remove_theme_stylebox_override(style_name)
			for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
				button.remove_theme_color_override(color_name)

func _reset_local_progress() -> void:
	_beat = 0
	_departure_elapsed = 0.0
	_gather_elapsed = 0.0
	_detail = ""
	_muted = false
	_current_caption = ""
	_caption_motion_paused = false
	_stop_subtitle_motion()
	if is_instance_valid(_sound):
		_sound.stop()
		_sound.stream_paused = false
	if is_instance_valid(_sound_button):
		_sound_button.text = "声景：开"

func _stop_sound() -> void:
	if is_instance_valid(_sound):
		_sound.stop()
		_sound.stream_paused = false

func _build_subtitle_animation() -> void:
	_caption_motion = AnimationPlayer.new()
	_caption_motion.name = "SubtitleAnimationPlayer"
	_caption_motion.root_node = NodePath("..")
	_caption_motion.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_caption_motion)
	var animation := Animation.new()
	animation.length = SUBTITLE_ANIMATION_LENGTH
	var opacity_track := animation.add_track(Animation.TYPE_VALUE)
	animation.track_set_path(opacity_track, NodePath("Story:modulate"))
	animation.track_insert_key(opacity_track, 0.0, Color(1.0, 1.0, 1.0, 0.0))
	animation.track_insert_key(opacity_track, SUBTITLE_ANIMATION_LENGTH, Color.WHITE)
	var position_track := animation.add_track(Animation.TYPE_VALUE)
	animation.track_set_path(position_track, NodePath("Story:position"))
	animation.track_insert_key(position_track, 0.0, Vector2(329, 95))
	animation.track_insert_key(position_track, SUBTITLE_ANIMATION_LENGTH, Vector2(329, 91))
	var library := AnimationLibrary.new()
	var error := library.add_animation("subtitle_enter", animation)
	if error == OK:
		_caption_motion.add_animation_library("", library)

func _play_subtitle_reveal() -> void:
	if reduced_motion:
		_reset_subtitle_presentation()
		return
	if not is_instance_valid(_caption_motion) or not _caption_motion.has_animation("subtitle_enter"):
		_body.modulate = Color.WHITE
		return
	_caption_motion_paused = false
	_caption_motion.stop()
	_body.position = Vector2(329, 95)
	_body.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_caption_motion.play("subtitle_enter")

func _pause_subtitle_motion() -> void:
	if is_instance_valid(_caption_motion) and _caption_motion.is_playing():
		_caption_motion.pause()
		_caption_motion_paused = true

func _stop_subtitle_motion() -> void:
	_caption_motion_paused = false
	if is_instance_valid(_caption_motion):
		_caption_motion.stop()

func _reset_subtitle_presentation() -> void:
	_stop_subtitle_motion()
	if is_instance_valid(_body):
		_body.position = Vector2(329, 91)
		_body.modulate = Color.WHITE

func _label(node_name: String, content: String, at: Vector2, dimensions: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.name = node_name
	label.position = at
	label.size = dimensions
	label.text = content
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("f4ead4"))
	add_child(label)
	return label

func _button(node_name: String, content: String, at: Vector2, dimensions: Vector2) -> Button:
	var button := Button.new()
	button.name = node_name
	button.position = at
	button.size = dimensions
	button.text = content
	button.add_theme_font_size_override("font_size", 16)
	add_child(button)
	return button

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("171a21"))
	var panel := Rect2(20, 86, 290, 207)
	draw_rect(panel, Color("303b42"))
	var copy_panel := Rect2(320, 82, 308, 221)
	var high_contrast := _paper_high_contrast
	if InkUi.enabled() and not _paper_high_contrast:
		draw_style_box(InkUi.panel(), copy_panel)
		_draw_media_paper_overlay(copy_panel)
	else:
		draw_rect(copy_panel, Color.BLACK if high_contrast else Color("232b29"))
		if not high_contrast:
			_draw_media_paper_overlay(copy_panel)
		draw_rect(copy_panel, Color.WHITE if high_contrast else Color("6c776e"), false, 2.0 if high_contrast else 1.0)
	var x := panel.position.x
	var y := panel.position.y
	match _beat:
		0:
			draw_rect(Rect2(x, y, panel.size.x, panel.size.y), Color("283746"))
			for star in [Vector2(32, 32), Vector2(79, 55), Vector2(195, 28), Vector2(263, 74)]:
				draw_circle(Vector2(x, y) + star, 1.5, Color("d8dfcb", 0.82))
			draw_circle(Vector2(x + 238, y + 36), 15, Color("e8d7a8"))
			draw_circle(Vector2(x + 244, y + 31), 14, Color("283746"))
			draw_rect(Rect2(x + 45, y + 91, 137, 79), Color("98724d"))
			var roof := PackedVector2Array([Vector2(x + 31, y + 98), Vector2(x + 108, y + 42), Vector2(x + 198, y + 98)])
			draw_colored_polygon(roof, Color("473d36"))
			draw_line(Vector2(x + 44, y + 98), Vector2(x + 108, y + 52), Color("77634e"), 2.0)
			draw_line(Vector2(x + 108, y + 52), Vector2(x + 188, y + 98), Color("77634e"), 2.0)
			draw_rect(Rect2(x + 104, y + 124, 27, 46), Color("332f33"))
			draw_rect(Rect2(x + 65, y + 108, 24, 22), Color("473f36"))
			draw_rect(Rect2(x + 69, y + 112, 16, 14), Color("d2aa69"))
			draw_line(Vector2(x + 77, y + 112), Vector2(x + 77, y + 126), Color("76523a"), 2.0)
			draw_line(Vector2(x + 69, y + 119), Vector2(x + 85, y + 119), Color("76523a"), 2.0)
			# Two sleepers make the scene legible without implying an exact family tableau.
			draw_rect(Rect2(x + 59, y + 169, 90, 10), Color("b69b75"))
			draw_circle(Vector2(x + 91, y + 164), 6, Color("d9b891"))
			draw_circle(Vector2(x + 119, y + 164), 6, Color("d9b891"))
		1:
			draw_rect(Rect2(x, y, panel.size.x, panel.size.y), Color("859b8b"))
			draw_colored_polygon(PackedVector2Array([Vector2(x, y + 170), Vector2(x + 80, y + 70), Vector2(x + 176, y + 170)]), Color("53695c"))
			draw_colored_polygon(PackedVector2Array([Vector2(x + 90, y + 170), Vector2(x + 207, y + 55), Vector2(x + 290, y + 170)]), Color("66796b"))
			draw_colored_polygon(PackedVector2Array([Vector2(x + 13, y + 163), Vector2(x + 109, y + 137), Vector2(x + 203, y + 152), Vector2(x + 290, y + 130), Vector2(x + 290, y + 178), Vector2(x + 13, y + 190)]), Color("a9a37c"))
			draw_rect(Rect2(x, y + 170, panel.size.x, 37), Color("455a4b"))
			draw_line(Vector2(x + 22, y + 179), Vector2(x + 278, y + 169), Color("d0c29a"), 2.0)
			for i in range(6):
				draw_line(Vector2(x + 36 + i * 9, y + 153), Vector2(x + 41 + i * 9, y + 168), Color("8e6948"), 4.0)
			# A red-fruited bush and a tied bundle make the two opening errands visible
			# in the same hillside scene the player has just explored.
			for berry in [Vector2(62, 155), Vector2(74, 149), Vector2(88, 158), Vector2(100, 151)]:
				draw_circle(Vector2(x, y) + berry, 3.0, Color("b8514a"))
				draw_circle(Vector2(x, y) + berry + Vector2(-0.8, -0.8), 1.0, Color("f0bf8a"))
			for log_index in range(3):
				var log_start := Vector2(x + 169 + log_index * 3, y + 166 - log_index * 5)
				draw_line(log_start, log_start + Vector2(25, -3), Color("543d2f"), 5.0)
				draw_line(log_start, log_start + Vector2(25, -3), Color("b38a5c"), 2.0)
			_draw_gathering_child(Vector2(x + 146, y + 151), Color("6b4e42"), _gather_action_progress())
		2:
			draw_rect(Rect2(x, y, panel.size.x, panel.size.y), Color("c58d68"))
			draw_colored_polygon(PackedVector2Array([Vector2(x, y + 116), Vector2(x + 73, y + 70), Vector2(x + 138, y + 118), Vector2(x + 211, y + 54), Vector2(x + 290, y + 111), Vector2(x + 290, y + 155), Vector2(x, y + 155)]), Color("8e7864"))
			draw_circle(Vector2(x + 246, y + 38), 17, Color("f1c889"))
			draw_rect(Rect2(x, y + 156, panel.size.x, 51), Color("705c4b"))
			draw_colored_polygon(PackedVector2Array([Vector2(x + 146, y + 207), Vector2(x + 189, y + 156), Vector2(x + 235, y + 156), Vector2(x + 280, y + 207)]), Color("a88b68"))
			draw_line(Vector2(x + 22, y + 169), Vector2(x + 275, y + 169), Color("d2ad75"), 3.0)
			_draw_parent(Vector2(x + 48, y + 143), Color("665449"))
			_draw_parent(Vector2(x + 86, y + 143), Color("776152"))
			_draw_child(Vector2(x + 124, y + 146), Color("6d5546"))
			_draw_departing_cart(Vector2(x, y))
	var scene_border := Color.WHITE if _paper_high_contrast else _media_accent if _media_accent.a > 0.0 else Color("d7c9a9")
	draw_rect(panel, scene_border, false, 2.0)

func _departure_cart_offset() -> float:
	if reduced_motion:
		return 0.0
	var progress := clampf(_departure_elapsed / DEPARTURE_TRAVEL_DURATION, 0.0, 1.0)
	var eased_progress := progress * progress * (3.0 - 2.0 * progress)
	return eased_progress * 36.0

func _gather_action_progress() -> float:
	if reduced_motion:
		return 0.0
	return clampf(_gather_elapsed / GATHER_PICK_DURATION, 0.0, 1.0)

func _draw_gathering_child(at: Vector2, clothing: Color, progress: float) -> void:
	var crouch := smoothstep(0.12, 0.40, progress) * (1.0 - smoothstep(0.58, 0.86, progress)) * 5.0
	var reach := smoothstep(0.20, 0.46, progress) * (1.0 - smoothstep(0.64, 0.88, progress))
	var head_at := at + Vector2(-1.5 * reach, -14.0 + crouch * 0.48)
	draw_circle(head_at, 7.0, Color("d3ac8b"))
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(-7.0, -7.0 + crouch), at + Vector2(7.0, -7.0 + crouch),
		at + Vector2(9.0, 12.0 + crouch), at + Vector2(-7.0, 14.0 + crouch)
	]), clothing)
	draw_line(at + Vector2(-4.0, 13.0 + crouch), at + Vector2(-7.0, 25.0), Color("302e31"), 3.0)
	draw_line(at + Vector2(6.0, 13.0 + crouch), at + Vector2(8.0, 25.0), Color("302e31"), 3.0)
	var shoulder := at + Vector2(-5.0, -2.0 + crouch)
	var resting_hand := at + Vector2(-9.0, 7.0 + crouch)
	var berry_hand := at + Vector2(-39.0, -4.0 + crouch)
	var hand := resting_hand.lerp(berry_hand, reach)
	draw_line(shoulder, hand, clothing.darkened(0.12), 4.0)
	draw_circle(hand, 2.5, Color("d3ac8b"))
	if progress >= 0.9:
		draw_circle(hand + Vector2(1.5, -2.0), 3.0, Color("b8514a"))
		draw_circle(hand + Vector2(0.6, -2.8), 1.0, Color("f0bf8a"))

func _draw_departing_cart(panel_origin: Vector2) -> void:
	var cart_x := panel_origin.x + 194.0 + _departure_cart_offset()
	var travel_progress := 0.0 if reduced_motion else clampf(_departure_elapsed / DEPARTURE_TRAVEL_DURATION, 0.0, 1.0)
	var cart_y := panel_origin.y + 127.0 - sin(travel_progress * PI) * 1.5
	var wheel_rotation := 0.0 if reduced_motion else _departure_elapsed * 7.5
	# A few dust puffs follow the wheels so the departure reads as movement, not a scene swap.
	if not reduced_motion and _departure_elapsed > 0.0:
		for puff in range(4):
			var drift := fposmod(_departure_elapsed * 34.0 + float(puff) * 12.0, 37.0)
			var opacity := (1.0 - drift / 37.0) * 0.42
			draw_circle(Vector2(cart_x - 5.0 - drift, cart_y + 28.0 + sin(_departure_elapsed * 4.0 + float(puff)) * 2.0),
				2.0 + float(puff % 2), Color("e8caa0", opacity))
	draw_rect(Rect2(cart_x, cart_y, 58, 23), Color("72543d"))
	draw_line(Vector2(cart_x - 3.0, cart_y + 4.0), Vector2(cart_x - 23.0, cart_y - 3.0), Color("604837"), 3.0)
	for wheel_offset in [11.0, 48.0]:
		var wheel_center := Vector2(cart_x + wheel_offset, cart_y + 27.0)
		draw_circle(wheel_center, 9.0, Color("302c2a"))
		draw_line(wheel_center + Vector2(cos(wheel_rotation), sin(wheel_rotation)) * 5.0,
			wheel_center - Vector2(cos(wheel_rotation), sin(wheel_rotation)) * 5.0, Color("c5aa7b"), 1.5)
		draw_line(wheel_center + Vector2(-sin(wheel_rotation), cos(wheel_rotation)) * 5.0,
			wheel_center - Vector2(-sin(wheel_rotation), cos(wheel_rotation)) * 5.0, Color("c5aa7b"), 1.5)
		draw_circle(wheel_center, 3.0, Color("c5aa7b"))

func _draw_child(at: Vector2, clothing: Color) -> void:
	draw_circle(at + Vector2(0, -14), 7, Color("d3ac8b"))
	draw_rect(Rect2(at.x - 7, at.y - 7, 14, 22), clothing)
	draw_line(at + Vector2(-5, 14), at + Vector2(-7, 25), Color("302e31"), 3.0)
	draw_line(at + Vector2(5, 14), at + Vector2(7, 25), Color("302e31"), 3.0)

func _draw_parent(at: Vector2, clothing: Color) -> void:
	draw_circle(at + Vector2(0, -14), 7, Color("c9a285"))
	draw_rect(Rect2(at.x - 8, at.y - 7, 16, 23), clothing)
	draw_line(at + Vector2(-5, 15), at + Vector2(-7, 25), Color("302e31"), 3.0)
	draw_line(at + Vector2(5, 15), at + Vector2(7, 25), Color("302e31"), 3.0)
