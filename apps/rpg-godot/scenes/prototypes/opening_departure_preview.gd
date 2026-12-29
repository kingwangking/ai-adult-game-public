extends NPSStage
## B1 presentation draft: source-bounded original adaptation. The NPSStage is
## display-only; Host outcome ownership stays with the NPSConductor.

const HOST_EVENT_ID := "frm_event_departure_from_home"
const ART_TRANSITION_SECONDS := 0.55
const CHECKPOINT_VERSION := 1

## Keep the prototype's isolated author-preview behavior by default. A game
## consumer scene sets this false and is then prepared/played only by its
## existing NPSConductor.
@export var standalone_preview: bool = true

const BEATS = [
	["初访 · 前屋", "韩立", "三叔，我回来了。", "b1_return"],
	["初访 · 前屋", "三叔", "下个月门里收徒，我能荐一个孩子去应试。", "b1_uncle_offer"],
	["初访 · 前屋", "父亲", "门派的事我不熟，孩子还小，容我想想。", "b1_father_hesitation"],
	["初访 · 前屋", "三叔", "若考进内门，就有吃住和月钱；没选上，也可能有外门差事。", "b1_terms"],
	["初访 · 前屋", "韩立的心事", "门里的规矩没听全；他只记住了进城挣钱。", "b1_hanli_thought"],
	["初访 · 前屋", "父亲", "既然有这机会，就让他去试试。", "b1_consent"],
	["三叔当日离开", "", "父亲答应让韩立去试试。三叔留银，让家里多照料他，一个多月后再来接。", "b1_same_day_departure"],
	["一个多月后", "", "三叔回来接韩立。父母在门前送行。", "b1_month_later"],
	["离别 · 家门前", "父亲", "到了外面听安排，凡事多忍让，别与人争执。", "b1_father_advice"],
	["离别 · 家门前", "母亲", "好好吃饭睡觉，照顾好身体。", "b1_mother_advice"],
	["离别 · 家门前", "韩立的心事", "挣到钱，就回来。", "b1_return_promise"]
]
var beat := 0
var heading: Label
var speaker: Label
var caption: Label
var next: Button
var pause: Button
var skip: Button
var recap_pending := false
var _prior_save_path := ""
var _prior_debug_keys := false
var _isolated := false
var presentation_event_id := ""
var room_art: TextureRect
var initial_art: Texture2D
var farewell_art: Texture2D
var dialogue_panel: PanelContainer
var caption_slot: Control
var view_scene: Button
var dialogue_column: VBoxContainer
var art_transition_overlay: ColorRect
var art_transition_tween: Tween
var art_transition_active := false
var _art_transition_generation := 0
var _stage_media: NPSStageMedia
var _media_accent := Color.TRANSPARENT
var _paper_overlay_texture: Texture2D
var _paper_overlay: TextureRect
var _edition_caption: Label
var _paper_high_contrast := false

func _ready() -> void:
	if standalone_preview and not OS.is_debug_build():
		get_tree().quit(1)
		return
	if standalone_preview:
		_prior_save_path = SaveFileManager.test_save_file_path
		_prior_debug_keys = Debugger.is_processing_unhandled_key_input()
		_isolated = true
		SaveFileManager.test_save_file_path = "user://opening-departure-preview/save.tres"
		Debugger.set_process_unhandled_key_input(false)
	var background := ColorRect.new()
	background.color = Color("263b3e")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	var loader = preload("res://scripts/frm/reuse/frm_private_art_trial_loader.gd")
	var texture: Texture2D = loader.load_enabled_png("OPENING_ART_TRIAL", "GCH-OPEN-01-B1-01-front-room-with-family-ART-PROVISIONAL.png", "17a5ef99716957aecd6962d736427e06503485c30e0e7f1d154ca66576939974", Vector2i(1672, 941), OS.get_environment("OPENING_ART_ROOT"))
	initial_art = texture
	farewell_art = loader.load_enabled_png("OPENING_ART_TRIAL", "GCH-OPEN-01-B1-02-month-later-farewell-ART-PROVISIONAL.png", "db0b91e9360dcfb13f12089617cdf7d73e8f51bbddcb9ef6d689f796ef2e192f", Vector2i(1672, 941), OS.get_environment("OPENING_ART_ROOT"))
	if texture != null or farewell_art != null:
		room_art = TextureRect.new()
		room_art.texture = texture
		room_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		room_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		room_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		room_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(room_art)
	# Beat 6 describes the same-day departure, while the only second plate is
	# explicitly a month later. Fade through a neutral interval instead of
	# showing that later farewell under same-day text.
	art_transition_overlay = ColorRect.new()
	art_transition_overlay.name = "TimeTransitionOverlay"
	art_transition_overlay.color = Color("172326")
	art_transition_overlay.modulate.a = 0.0
	art_transition_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art_transition_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(art_transition_overlay)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	add_child(margin)
	var layout := HBoxContainer.new()
	layout.add_theme_constant_override("separation", 0)
	margin.add_child(layout)
	var open_space := Control.new()
	open_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	open_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(open_space)
	var column := VBoxContainer.new()
	dialogue_column = column
	column.custom_minimum_size.x = minf(190.0, size.x * 0.30)
	column.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	column.add_theme_constant_override("separation", 10)
	layout.add_child(column)
	resized.connect(_update_art_frame)
	heading = Label.new()
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	heading.offset_left = 20
	heading.offset_top = 20
	heading.offset_right = 300
	heading.offset_bottom = 50
	add_child(heading)
	register_accessible_caption(heading, 14)
	view_scene = Button.new()
	view_scene.text = "查看场景"
	view_scene.custom_minimum_size = Vector2(150, 42)
	view_scene.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	view_scene.offset_left = 20
	view_scene.offset_top = 58
	view_scene.offset_right = 170
	view_scene.offset_bottom = 100
	view_scene.pressed.connect(_toggle_scene_view)
	add_child(view_scene)
	var space := Control.new()
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(space)
	var panel := PanelContainer.new()
	dialogue_panel = panel
	panel.item_rect_changed.connect(func(): _update_art_frame.call_deferred())
	_paper_overlay = TextureRect.new()
	_paper_overlay.name = "PaperOverlay"
	_paper_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_paper_overlay.stretch_mode = TextureRect.STRETCH_SCALE
	_paper_overlay.modulate = Color(1.0, 1.0, 1.0, 0.18)
	_paper_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paper_overlay.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_paper_overlay.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_paper_overlay.visible = false
	panel.add_child(_paper_overlay)
	column.add_child(panel)
	var dialogue := VBoxContainer.new()
	dialogue.add_theme_constant_override("separation", 6)
	panel.add_child(dialogue)
	_edition_caption = Label.new()
	_edition_caption.name = "TechnicalEdition"
	_edition_caption.add_theme_font_size_override("font_size", 10)
	_edition_caption.visible = false
	dialogue.add_child(_edition_caption)
	register_accessible_caption(_edition_caption, 10)
	speaker = Label.new()
	dialogue.add_child(speaker)
	register_accessible_caption(speaker, 14)
	caption_slot = Control.new()
	caption_slot.name = "CaptionReservedSpace"
	caption_slot.custom_minimum_size.y = 140.0
	caption_slot.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	caption_slot.clip_contents = true
	dialogue.add_child(caption_slot)
	caption = Label.new()
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption_slot.add_child(caption)
	register_accessible_caption(caption, 16)
	pause = Button.new()
	pause.text = "暂停"
	pause.custom_minimum_size.y = 34
	pause.pressed.connect(_pause_pressed)
	var control_row := HBoxContainer.new()
	control_row.add_theme_constant_override("separation", 6)
	dialogue.add_child(control_row)
	control_row.add_child(pause)
	skip = Button.new()
	skip.text = "跳过"
	skip.custom_minimum_size.y = 34
	skip.pressed.connect(_skip_exchange)
	control_row.add_child(skip)
	next = Button.new()
	next.custom_minimum_size.y = 34
	next.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next.pressed.connect(_advance)
	dialogue.add_child(next)
	presentation_finished.connect(_finished)
	if standalone_preview:
		prepare({"token": "b1-author-preview"}, null, {})
		play_stage()
	_refresh()
	call_deferred("_update_art_frame")
	next.grab_focus()
	if Globals.user_prefs != null:
		apply_accessibility_preferences(Globals.user_prefs.ui_text_scale, Globals.user_prefs.high_contrast_ui)

func _exit_tree() -> void:
	_cancel_art_transition()
	if _isolated:
		SaveFileManager.test_save_file_path = _prior_save_path
		Debugger.set_process_unhandled_key_input(_prior_debug_keys)

func prepare(context: Dictionary, media: Resource, checkpoint: Dictionary) -> void:
	presentation_event_id = str(context.get("event_id", ""))
	if not standalone_preview and presentation_event_id != HOST_EVENT_ID:
		token = str(context.get("token", ""))
		if token.is_empty():
			stage_failed.emit("no_token", token)
		else:
			state = "ready"
			stage_failed.emit("event_mismatch", token)
		return
	if state == "detached":
		_apply_stage_media(media)
	super.prepare(context, media, checkpoint)
	_refresh()

func play_stage() -> void:
	var starting_from_ready := state == "ready"
	super.play_stage()
	if not starting_from_ready or state != "playing":
		return
	_refresh()
	cue_reached.emit(_cue_id_for_beat(beat), token)
	_emit_presentation_checkpoint()

func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
	super.apply_accessibility_preferences(text_scale, high_contrast)
	_paper_high_contrast = high_contrast
	if caption_slot != null:
		caption_slot.custom_minimum_size.y = roundi(120.0 * clampf(text_scale, 0.9, 1.4) + 4.0)
	for control in [pause, skip, next, view_scene]:
		if control == null:
			continue
		control.add_theme_font_size_override("font_size", roundi(14.0 * clampf(text_scale, 0.9, 1.4)))
		for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			if high_contrast:
				control.add_theme_color_override(color_name, Color.WHITE)
			else:
				control.remove_theme_color_override(color_name)
	if is_instance_valid(_edition_caption):
		_edition_caption.add_theme_font_size_override("font_size", roundi(10.0 * clampf(text_scale, 0.9, 1.4)))
	_refresh_media_appearance()
	if reduced_motion and (art_transition_active or beat == 6 or beat == 7):
		_settle_art_for_current_beat()

func apply_presentation_preferences(value: bool) -> void:
	super.apply_presentation_preferences(value)
	if value and (art_transition_active or beat == 6 or beat == 7):
		_settle_art_for_current_beat()

func _refresh() -> void:
	if room_art != null:
		if beat == 6:
			room_art.texture = initial_art
			room_art.visible = room_art.texture != null
			if room_art.visible or farewell_art != null:
				art_transition_overlay.modulate.a = 0.0
				_start_art_transition(1.0, true)
			else:
				_cancel_art_transition()
				art_transition_overlay.modulate.a = 0.0
		elif beat == 7:
			room_art.texture = farewell_art
			room_art.visible = room_art.texture != null
			if room_art.visible:
				# Set the curtain before exposing the later plate. This also covers
				# recap-skip paths that jump directly from an early beat to beat 7.
				art_transition_overlay.modulate.a = 1.0
				_start_art_transition(0.0, false)
			else:
				_cancel_art_transition()
				art_transition_overlay.modulate.a = 0.0
		else:
			_cancel_art_transition()
			room_art.texture = initial_art
			room_art.visible = room_art.texture != null
			art_transition_overlay.modulate.a = 0.0
	_set_scene_view_available(beat != 6 and not art_transition_active)
	heading.text = BEATS[beat][0]
	speaker.text = BEATS[beat][1]
	caption.text = BEATS[beat][2]
	if beat == BEATS.size() - 1:
		next.text = "跟三叔出发" if standalone_preview else "完成演出"
	else:
		next.text = "继续"

func _advance() -> void:
	if state != "playing" or art_transition_active:
		return
	if recap_pending:
		recap_pending = false
		if beat >= 7:
			finish_stage("skipped")
			return
		beat = 7
		_refresh()
		_emit_stable_beat()
		return
	if beat == BEATS.size() - 1:
		finish_stage()
		return
	beat += 1
	_refresh()
	_emit_stable_beat()

func _skip_exchange() -> void:
	if state != "playing" or recap_pending:
		return
	# Skip remains available during an art transition; settle to the current
	# beat's intended plate before replacing the caption with the recap.
	_settle_art_for_current_beat()
	recap_pending = true
	_show_recap()
	_emit_presentation_checkpoint()

func skip_stage() -> void:
	# Conductor skip requests must preserve this stage's authored two-part recap
	# path; a generic NPSStage skip would finish immediately and hide required
	# story context. A paused presentation resumes only to show the recap controls.
	if state == "paused":
		_pause_pressed()
	if state == "playing" and not recap_pending:
		_skip_exchange()

func _pause_pressed() -> void:
	if state == "playing":
		pause_stage()
	elif state == "paused":
		resume_stage()
	pause.text = "继续播放" if state == "paused" else "暂停"
	next.disabled = state != "playing" or art_transition_active
	skip.disabled = state != "playing"

func pause_stage() -> void:
	super.pause_stage()
	if state == "paused" and art_transition_active and art_transition_tween != null and art_transition_tween.is_valid():
		art_transition_tween.pause()

func resume_stage() -> void:
	super.resume_stage()
	if state == "playing" and art_transition_active and art_transition_tween != null and art_transition_tween.is_valid():
		art_transition_tween.play()

func _finished(_outcome: String, _token: String) -> void:
	_settle_art_for_current_beat()
	caption.text = "演出预览结束。没有修改章节、人物、奖励或正式存档。" if standalone_preview else "演出结束，正在返回游戏。"
	next.disabled = true
	pause.disabled = true
	skip.disabled = true

func cleanup_stage() -> void:
	_settle_art_for_current_beat()
	super.cleanup_stage()
	if is_instance_valid(next):
		next.disabled = true

func _start_art_transition(target_alpha: float, hide_room_on_finish: bool) -> void:
	_cancel_art_transition()
	if art_transition_overlay == null:
		return
	if reduced_motion:
		art_transition_overlay.modulate.a = target_alpha
		if hide_room_on_finish and is_instance_valid(room_art):
			room_art.visible = false
		art_transition_active = false
		art_transition_tween = null
		if is_instance_valid(next):
			next.disabled = state != "playing"
		_set_scene_view_available(beat != 6)
		return
	_art_transition_generation += 1
	var generation := _art_transition_generation
	art_transition_active = true
	if next != null:
		next.disabled = true
	art_transition_tween = create_tween()
	art_transition_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	art_transition_tween.set_trans(Tween.TRANS_SINE)
	art_transition_tween.set_ease(Tween.EASE_IN_OUT)
	art_transition_tween.tween_property(art_transition_overlay, "modulate:a", target_alpha, ART_TRANSITION_SECONDS)
	art_transition_tween.finished.connect(_art_transition_finished.bind(generation, target_alpha, hide_room_on_finish))
	if state == "paused":
		art_transition_tween.pause()

func _art_transition_finished(generation: int, target_alpha: float, hide_room_on_finish: bool) -> void:
	if generation != _art_transition_generation or not is_instance_valid(art_transition_overlay):
		return
	art_transition_overlay.modulate.a = target_alpha
	if hide_room_on_finish and is_instance_valid(room_art):
		room_art.visible = false
	art_transition_active = false
	art_transition_tween = null
	if is_instance_valid(next):
		next.disabled = state != "playing"
	_set_scene_view_available(beat != 6)

func _cancel_art_transition() -> void:
	_art_transition_generation += 1
	art_transition_active = false
	if art_transition_tween != null and art_transition_tween.is_valid():
		art_transition_tween.kill()
	art_transition_tween = null

func _settle_art_for_current_beat() -> void:
	_cancel_art_transition()
	if not is_instance_valid(art_transition_overlay):
		return
	if not is_instance_valid(room_art):
		art_transition_overlay.modulate.a = 0.0
		return
	if beat == 6:
		room_art.texture = initial_art
		room_art.visible = false
		art_transition_overlay.modulate.a = 1.0
	elif beat >= 7:
		room_art.texture = farewell_art
		room_art.visible = room_art.texture != null
		art_transition_overlay.modulate.a = 0.0
	else:
		room_art.texture = initial_art
		room_art.visible = room_art.texture != null
		art_transition_overlay.modulate.a = 0.0
	if is_instance_valid(next):
		next.disabled = state != "playing"
	_set_scene_view_available(beat != 6)

func _apply_stage_media(media: Resource) -> void:
	_stage_media = media as NPSStageMedia if media is NPSStageMedia else null
	_media_accent = _stage_media.accent if _stage_media != null else Color.TRANSPARENT
	_paper_overlay_texture = _stage_media.texture if _stage_media != null \
		and _stage_media.texture_role == "paper_overlay" else null
	_refresh_media_appearance()

func _refresh_media_appearance() -> void:
	if is_instance_valid(_paper_overlay):
		_paper_overlay.texture = _paper_overlay_texture
		_paper_overlay.visible = _paper_overlay_texture != null and not _paper_high_contrast
	if is_instance_valid(_edition_caption):
		_edition_caption.text = _stage_media.edition_caption if _stage_media != null else ""
		_edition_caption.visible = not _edition_caption.text.is_empty()
	if not is_instance_valid(dialogue_panel):
		return
	var style := StyleBoxFlat.new()
	style.bg_color = Color.BLACK if _paper_high_contrast else Color(0.035, 0.055, 0.06, 0.94)
	style.border_color = Color.WHITE if _paper_high_contrast else \
		(_media_accent if _media_accent.a > 0.0 else Color("947b50"))
	style.set_border_width_all(1)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	dialogue_panel.add_theme_stylebox_override("panel", style)
	if is_instance_valid(_edition_caption):
		_edition_caption.add_theme_color_override("font_color", Color.WHITE if _paper_high_contrast else \
			(_media_accent if _media_accent.a > 0.0 else Color("d8c59d")))

func capture_presentation_checkpoint() -> Dictionary:
	var snapshot := super.capture_presentation_checkpoint()
	snapshot["version"] = CHECKPOINT_VERSION
	snapshot["event_id"] = presentation_event_id if not presentation_event_id.is_empty() else HOST_EVENT_ID
	snapshot["cue_id"] = _cue_id_for_beat(beat)
	snapshot["recap_pending"] = recap_pending
	return snapshot

func restore_presentation_checkpoint(snapshot: Dictionary) -> void:
	super.restore_presentation_checkpoint(snapshot)
	beat = 0
	recap_pending = false
	var version_value: Variant = snapshot.get("version", 0)
	var event_value: Variant = snapshot.get("event_id", "")
	var cue_value: Variant = snapshot.get("cue_id", "")
	var recap_value: Variant = snapshot.get("recap_pending", false)
	if typeof(version_value) != TYPE_INT or version_value != CHECKPOINT_VERSION \
		or typeof(event_value) != TYPE_STRING or event_value != HOST_EVENT_ID \
		or typeof(cue_value) != TYPE_STRING or typeof(recap_value) != TYPE_BOOL:
		_refresh()
		return
	var restored_beat := _beat_for_cue(cue_value)
	if restored_beat < 0:
		_refresh()
		return
	beat = restored_beat
	recap_pending = recap_value
	_refresh()
	if recap_pending:
		_show_recap()

func _beat_for_cue(cue_id: String) -> int:
	for index in BEATS.size():
		if cue_id == _cue_id_for_beat(index):
			return index
	return -1

func _cue_id_for_beat(index: int) -> String:
	return str(BEATS[clampi(index, 0, BEATS.size() - 1)][3])

func _emit_stable_beat() -> void:
	cue_reached.emit(_cue_id_for_beat(beat), token)
	_emit_presentation_checkpoint()

func _emit_presentation_checkpoint() -> void:
	presentation_checkpoint.emit(capture_presentation_checkpoint(), token)

func _show_recap() -> void:
	speaker.text = "本段摘要"
	caption.text = "三叔举荐韩立参加考验，父亲答应让他试试。三叔留银离开，一个多月后回来接人。" if beat < 7 else "父母叮嘱韩立在外忍让、照料身体。韩立将随三叔出发，心里想着挣钱后回来。"
	next.text = "继续到一个多月后" if beat < 7 else ("确认出发（预览结束）" if standalone_preview else "确认")

func _set_scene_view_available(available: bool) -> void:
	if not is_instance_valid(view_scene):
		return
	var should_move_focus := not available and view_scene.has_focus()
	view_scene.visible = available
	view_scene.disabled = not available
	if should_move_focus:
		for fallback: Button in [skip, pause, next]:
			if is_instance_valid(fallback) and fallback.visible and not fallback.disabled:
				fallback.grab_focus()
				return

func _toggle_scene_view() -> void:
	dialogue_panel.visible = not dialogue_panel.visible
	view_scene.text = "返回对白" if not dialogue_panel.visible else "查看场景"
	_update_art_frame.call_deferred()
	if dialogue_panel.visible:
		next.grab_focus()
func _update_art_frame() -> void:
	if not is_instance_valid(dialogue_panel):
		return
	# Keep both source plates at full-screen scale. The fixed right dialogue rail
	# sits in the empty margin of these compositions, away from the family.
	if is_instance_valid(room_art):
		room_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if is_instance_valid(dialogue_column):
		dialogue_column.custom_minimum_size.x = minf(190.0, maxf(160.0, size.x * 0.30))
