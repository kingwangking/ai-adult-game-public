class_name FRMReturnHomeStage
extends NPSStage
## CH0096–CH0099 integrated local-only performance. It emits presentation cues
## and lifecycle signals only; Host settlement and Canon remain elsewhere.

const EVENT_ID := "frm_event_frm_return_home"
const MAP_ID := "frm_map_rural_village"
const HOST_STORY_FLAG_TARGET := "frm.story.frm_return_home.completed"
const SKIP_POLICY := "skip_and_resolve"
const CUE_DATA_PATH := "res://content/narrative/frm_return_home_cues.json"
const RH02_HD_TRIAL_PATH := "internal_art/nps-return-home-hd-dot01/rh02_still_612x356_v01.png"
const RH02_HD_TRIAL_SHA256 := "a67b6088b2ae6eb22d896bde6325e53e83cda652a37d97be0e662199480ea8c6"
const RH04_HD_TRIAL_PATH := "internal_art/nps-return-home-hd-dot01/rh04_still_612x356_v01.png"
const RH04_HD_TRIAL_SHA256 := "7774919b8d76e979a8f0901cc5aca8054e895b191e26f70c7e1b4fe763edf33e"
const RH02_FALLBACK_TRIAL_PATH := "internal_art/nps-return-home-dot01/rh02_still_306x178_v01.png"
const RH02_FALLBACK_TRIAL_SHA256 := "0e15ff1924736214061bb1c577600a690f0a1ab81dd8fba410c2bfd7f4c90f2f"
const RH04_FALLBACK_TRIAL_PATH := "internal_art/nps-return-home-dot01/rh04_still_306x178_v01.png"
const RH04_FALLBACK_TRIAL_SHA256 := "fe6ec80091789792147e1910767c8d9f33c075ee692f3cb37cc81db9175a9646"
const RH05_HD_TRIAL_PATH := "internal_art/nps-return-home-dot01/rh05_still_612x356_v01.png"
const RH05_HD_TRIAL_SHA256 := "c985cb8da1529760dcff2ba426dd0b7a879b78b0ebbc81911ad7dfe5bc64f476"
const RH05_TRIAL_PATH := "internal_art/nps-return-home-dot01/rh05_still_306x178_v01.png"
const RH05_TRIAL_SHA256 := "f4334af198b11896e592ec72e19a3ac1685623f37e1c894027cba7774e26f306"
const HD_TRIAL_SIZE := Vector2i(612, 356)
const FALLBACK_TRIAL_SIZE := Vector2i(306, 178)
const PRIVATE_ART_TRIAL_LOADER := preload("res://scripts/frm/reuse/frm_private_art_trial_loader.gd")
const STAGE_CONTROL_FACTORY := preload("res://scripts/nps/reuse/nps_stage_control_factory.gd")
const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")

@export_range(8000, 48000, 100) var sound_sample_rate: int = 22000

var _cue_data: Dictionary = {}
var _beats: Array[Dictionary] = []
var _cue_error := ""
var _beat := 0
var _elapsed := 0.0
var _beat_elapsed := 0.0
var _muted := false
var _detail := ""
var _rh02_trial_texture: Texture2D
var _rh04_trial_texture: Texture2D
var _rh05_trial_texture: Texture2D
var _paper_enabled := false
var _paper_high_contrast := false
var _ui_text_scale := 1.0

var _header: Label
var _title: Label
var _story_scroll: ScrollContainer
var _story_content: VBoxContainer
var _story: Label
var _source_note: Label
var _status: Label
var _detail_label: Label
var _inspect_button: Button
var _sound_button: Button
var _advance_button: Button
var _ambience: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	_load_rh02_trial()
	_load_rh04_trial()
	_load_cue_data()
	_refresh()
	queue_redraw()

func prepare(context: Dictionary, _media: Resource, _checkpoint: Dictionary) -> void:
	token = str(context.get("token", ""))
	if str(context.get("event_id", "")) != EVENT_ID:
		stage_failed.emit("frm_event_mismatch", token)
		return
	if str(context.get("map_id", "")) != MAP_ID:
		stage_failed.emit("frm_map_mismatch", token)
		return
	if not _cue_error.is_empty():
		stage_failed.emit(_cue_error, token)
		return
	if state != "detached":
		stage_failed.emit("invalid_state", token)
		return
	_reset_local_progress()
	_load_rh05_trial()
	super.prepare(context, null, {})
	_refresh()
	queue_redraw()

func play_stage() -> void:
	super.play_stage()
	if state != "playing":
		return
	_start_audio()
	_refresh()
	_emit_current_cue()

func pause_stage() -> void:
	super.pause_stage()
	if state == "paused" and is_instance_valid(_ambience):
		_ambience.stream_paused = true
	_refresh()

func resume_stage() -> void:
	super.resume_stage()
	if state == "playing":
		_start_audio()
	_refresh()

func skip_stage() -> void:
	_stop_audio()
	super.skip_stage()
	_refresh()

func abort_stage() -> void:
	_stop_audio()
	super.abort_stage()
	_refresh()

func cleanup_stage() -> void:
	_stop_audio()
	_rh05_trial_texture = null
	_reset_local_progress()
	super.cleanup_stage()
	_refresh()
	queue_redraw()

func _process(delta: float) -> void:
	if state != "playing":
		return
	_elapsed += delta
	_beat_elapsed += delta
	queue_redraw()

func _build_ui() -> void:
	_paper_enabled = InkUi.enabled()
	_header = _label("Header", "离门、返乡与远望", Vector2(18, 8), Vector2(280, 40) if _paper_enabled else Vector2(604, 28), 19)
	_title = _label("Title", "", Vector2(342, 12) if _paper_enabled else Vector2(18, 38), Vector2(280, 30) if _paper_enabled else Vector2(604, 22), 13)
	_story_scroll = ScrollContainer.new()
	_story_scroll.name = "StoryViewport"
	_story_scroll.position = Vector2(342, 48) if _paper_enabled else Vector2(342, 66)
	_story_scroll.size = Vector2(280, 122) if _paper_enabled else Vector2(280, 130)
	_story_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_story_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_story_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	_story_scroll.clip_contents = true
	add_child(_story_scroll)
	_story_content = VBoxContainer.new()
	_story_content.name = "Content"
	_story_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_story_content.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_story_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_story_scroll.add_child(_story_content)
	_story = STAGE_CONTROL_FACTORY.add_label(
		_story_content, "Story", "", Vector2.ZERO, Vector2(280, 0), 10, Color("f2eadb"))
	_story.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_story.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_story.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_source_note = _label("SourceNote", "", Vector2(342, 174) if _paper_enabled else Vector2(342, 200), Vector2(280, 22) if _paper_enabled else Vector2(280, 42), 8)
	_status = _label("Status", "轻按继续，观看下一幕。", Vector2(342, 200) if _paper_enabled else Vector2(342, 244), Vector2(280, 18) if _paper_enabled else Vector2(280, 10), 8)
	_detail_label = _label("Detail", "", Vector2(26, 259) if _paper_enabled else Vector2(18, 257), Vector2(588, 42) if _paper_enabled else Vector2(604, 42), 11)
	if _paper_enabled:
		# This heading sits above the illustration on the dark stage, outside paper.
		register_accessible_caption(_header, 19, Color("f4ead4"))
		register_accessible_caption(_title, 13, InkUi.INK)
		register_accessible_caption(_story, 10, InkUi.INK)
		register_accessible_caption(_source_note, 8, InkUi.INK)
		register_accessible_caption(_status, 8, InkUi.INK)
		register_accessible_caption(_detail_label, 11, InkUi.INK)
	else:
		register_accessible_caption(_story, 10)
		_source_note.add_theme_color_override("font_color", Color("d2c39e"))
		_status.add_theme_color_override("font_color", Color("d9c792"))

	_inspect_button = _button("Inspect", "展开本段细节", Vector2(18, 311), Vector2(136, 36))
	_inspect_button.pressed.connect(_inspect_current)
	_sound_button = _button("Sound", "声景：开", Vector2(163, 311), Vector2(112, 36))
	_sound_button.pressed.connect(_toggle_sound)
	_advance_button = _button("Advance", "继续", Vector2(486, 311), Vector2(136, 36))
	_advance_button.pressed.connect(_advance)

	_ambience = AudioStreamPlayer.new()
	_ambience.name = "ProceduralAmbience"
	_ambience.process_mode = Node.PROCESS_MODE_ALWAYS
	_ambience.volume_db = -25.0
	_ambience.stream = _make_ambience(sound_sample_rate)
	_ambience.stream_paused = true
	add_child(_ambience)
	_apply_paper_controls()
	_apply_accessible_button_scale(Globals.user_prefs.ui_text_scale if Globals.user_prefs != null else 1.0)

func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
	_ui_text_scale = clampf(text_scale, 0.9, 1.4)
	_paper_high_contrast = high_contrast
	super.apply_accessibility_preferences(text_scale, high_contrast)
	if _paper_enabled:
		_apply_accessible_button_scale(_ui_text_scale)
	_apply_paper_controls()
	queue_redraw()

func _apply_accessible_button_scale(text_scale: float) -> void:
	var scaled_size := maxi(1, roundi(11.0 * clampf(text_scale, 0.9, 1.4)))
	for button: Button in [_inspect_button, _sound_button, _advance_button]:
		if is_instance_valid(button):
			button.add_theme_font_size_override("font_size", scaled_size)

func _apply_paper_controls() -> void:
	if not _paper_enabled:
		return
	for button: Button in [_inspect_button, _sound_button, _advance_button]:
		if not is_instance_valid(button):
			continue
		if not _paper_high_contrast:
			InkUi.apply_button(button, true)
		else:
			for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
				button.remove_theme_stylebox_override(style_name)
			for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
				button.remove_theme_color_override(color_name)

func _load_cue_data() -> void:
	if not FileAccess.file_exists(CUE_DATA_PATH):
		_cue_error = "cue_data_missing"
		return
	var file := FileAccess.open(CUE_DATA_PATH, FileAccess.READ)
	if file == null:
		_cue_error = "cue_data_unreadable"
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		_cue_error = "cue_data_invalid"
		return
	_cue_data = parsed
	var contract: Variant = _cue_data.get("contract", {})
	if not contract is Dictionary:
		_cue_error = "cue_contract_invalid"
		return
	if str(contract.get("event_id", "")) != EVENT_ID \
		or str(contract.get("map_id", "")) != MAP_ID \
		or str(contract.get("host_story_flag_target", "")) != HOST_STORY_FLAG_TARGET \
		or str(contract.get("skip_policy", "")) != SKIP_POLICY:
		_cue_error = "cue_contract_mismatch"
		return
	var raw_beats: Variant = _cue_data.get("beats", [])
	if not raw_beats is Array or raw_beats.size() != 7:
		_cue_error = "cue_beats_invalid"
		return
	var seen_ids: Dictionary = {}
	for raw_beat in raw_beats:
		if not raw_beat is Dictionary:
			_cue_error = "cue_beat_invalid"
			return
		var beat: Dictionary = raw_beat
		var cue_id := str(beat.get("cue_id", ""))
		var inspect_id := str(beat.get("inspect_cue_id", ""))
		if cue_id.is_empty() or inspect_id.is_empty() or seen_ids.has(cue_id) or seen_ids.has(inspect_id):
			_cue_error = "cue_id_invalid"
			return
		seen_ids[cue_id] = true
		seen_ids[inspect_id] = true
		_beats.append(beat)

func _inspect_current() -> void:
	if state != "playing" or _beats.is_empty():
		return
	var beat := _current_beat()
	_detail = _player_detail(beat)
	_detail_label.text = _detail
	cue_reached.emit(str(beat.get("inspect_cue_id", "")), token)

func _advance() -> void:
	if state != "playing" or _beats.is_empty():
		return
	if _beat >= _beats.size() - 1:
		_stop_audio()
		finish_stage("completed")
		_refresh()
		return
	_beat += 1
	_beat_elapsed = 0.0
	_detail = ""
	_refresh()
	queue_redraw()
	_emit_current_cue()

func _toggle_sound() -> void:
	if state != "playing" or _ambience.stream == null:
		return
	_muted = not _muted
	_ambience.stream_paused = _muted
	_sound_button.text = "声景：关" if _muted else "声景：开"

func _emit_current_cue() -> void:
	if _beats.is_empty():
		return
	cue_reached.emit(str(_current_beat().get("cue_id", "")), token)

func _current_beat() -> Dictionary:
	if _beats.is_empty():
		return {}
	return _beats[clampi(_beat, 0, _beats.size() - 1)]

func _start_audio() -> void:
	if not is_instance_valid(_ambience) or _ambience.stream == null:
		return
	if not _ambience.playing:
		_ambience.play()
	_ambience.stream_paused = _muted

func _stop_audio() -> void:
	if not is_instance_valid(_ambience):
		return
	_ambience.stop()
	_ambience.stream_paused = false

func _refresh() -> void:
	if not is_instance_valid(_title) or _beats.is_empty():
		if is_instance_valid(_status) and not _cue_error.is_empty():
			_status.text = "本地 Cue 无法读取：%s。" % _cue_error
		return
	var beat := _current_beat()
	var player_title := str(beat.get("title", ""))
	if player_title.begins_with("CH") and player_title.contains("｜"):
		player_title = player_title.substr(player_title.find("｜") + 1)
	_title.text = player_title
	var next_story := _player_story(beat)
	if _story.text != next_story:
		_story.text = next_story
		_story_scroll.scroll_vertical = 0
		_story_scroll.queue_sort()
	_source_note.text = "时间：%s" % _player_time_context(str(beat.get("time_mode", "")))
	_detail_label.text = _detail if not _detail.is_empty() else _player_audio_caption(beat)
	var current_beat_index := clampi(_beat, 0, _beats.size() - 1)
	var is_final_beat := current_beat_index == _beats.size() - 1
	var status_instruction := "轻按结束演出，返回地图。" if is_final_beat else "轻按继续，观看下一幕。"
	_status.text = "%d/%d · %s" % [current_beat_index + 1, _beats.size(), status_instruction]
	_inspect_button.disabled = state != "playing"
	_sound_button.disabled = state != "playing" or _ambience.stream == null
	_sound_button.text = "声景：关" if _muted else "声景：开"
	_advance_button.disabled = state != "playing"
	_advance_button.text = "结束演出" if is_final_beat else "继续"

func _player_time_context(time_mode: String) -> String:
	match time_mode:
		"authored_summary": return "往事回顾"
		"narrative_cutaway": return "厉飞雨屋内"
		"summary_only_not_real_time_play": return "多年后 · 旁白"
		"summary_only_five_day_travel": return "五日东行"
		"source_event_summary": return "村外远望"
		_: return "旅途片段"

func _player_story(beat: Dictionary) -> String:
	var body := str(beat.get("body", ""))
	match str(beat.get("cue_id", "")):
		"frm_return_home_talisman_limits":
			body = body.replace("这里记录的是他对这一枚符箓的亲测。", "这是韩立对这一枚符箓的亲测。")
		"frm_return_home_departure_from_seven_xuan":
			body = body.replace("原文在此没有展开交易的具体条款。", "")
		"frm_return_home_letter_and_medicine":
			body = body.replace("文字在此以原创摘要呈现，不复刻原信。", "")
		"frm_return_home_five_day_journey":
			body = body.replace(
				"车程以五日时间卡压缩呈现；本舞台不把数日路途伪装成一段即时探索，也不建立未核实的沿途地图。",
				"五日车程转瞬而过。"
			)
		"frm_return_home_walk_away":
			body = body.replace("舞台以一条渐远的山路收束，不生成新的家庭会面或改变原著离开的结果。", "")
	return body.strip_edges()

func _player_detail(beat: Dictionary) -> String:
	match str(beat.get("cue_id", "")):
		"frm_return_home_talisman_limits":
			return "小剑符的寒光随数次驱动而渐弱。护罩符是否相同，仍只是韩立的推测。"
		"frm_return_home_departure_from_seven_xuan":
			return "韩立已在原定午间会面前离开了彩霞山。"
		"frm_return_home_letter_and_medicine":
			return "几只小药瓶与一张便笺，就留在屋中。"
		"frm_return_home_later_years_timecard":
			return "这些事都发生在韩立离山之后。"
		"frm_return_home_five_day_journey":
			return "曲魂陪着韩立，一同乘车东行。"
		"frm_return_home_distant_wedding_and_parents":
			return "韩立藏身树后，没有上前相认。"
		"frm_return_home_walk_away":
			return "记下亲人面容后，韩立继续远行。"
	return ""

func _player_audio_caption(beat: Dictionary) -> String:
	match str(beat.get("cue_id", "")):
		"frm_return_home_talisman_limits": return "谷风掠过，符箓轻鸣。"
		"frm_return_home_departure_from_seven_xuan": return "破晓山风，脚步渐远。"
		"frm_return_home_letter_and_medicine": return "屋内一片静，纸页轻触木桌。"
		"frm_return_home_later_years_timecard": return "一声低鸣，岁月远去。"
		"frm_return_home_five_day_journey": return "木轮轻响，风声相随。"
		"frm_return_home_distant_wedding_and_parents": return "远处传来柔和的婚庆乐声。"
		"frm_return_home_walk_away": return "婚乐渐远，脚步声随山路而去。"
	return str(beat.get("audio_caption", ""))

func _reset_local_progress() -> void:
	_beat = 0
	_elapsed = 0.0
	_beat_elapsed = 0.0
	_muted = false
	_detail = ""
	if is_instance_valid(_sound_button):
		_sound_button.text = "声景：开"

func _make_ambience(sample_rate: int) -> AudioStreamWAV:
	if sample_rate < 8000 or sample_rate > 48000:
		return null
	var frame_count := sample_rate * 4
	var fade_frames := maxi(1, sample_rate / 12)
	var pcm := PackedByteArray()
	pcm.resize(frame_count * 2)
	for frame in range(frame_count):
		var time := float(frame) / float(sample_rate)
		var wind := sin(TAU * 61.74 * time) * 0.018 + sin(TAU * 92.5 * time) * 0.009
		var road_pulse := sin(TAU * 2.0 * time) * sin(TAU * 330.0 * time) * 0.012
		var high_tone := sin(TAU * 440.0 * time) * 0.004
		var fade := minf(1.0, minf(float(frame) / float(fade_frames), float(frame_count - frame - 1) / float(fade_frames)))
		var sample := (wind + road_pulse + high_tone) * fade
		pcm.encode_s16(frame * 2, int(clamp(sample, -0.5, 0.5) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frame_count
	stream.data = pcm
	return stream

func _label(node_name: String, text_value: String, at: Vector2, dimensions: Vector2, font_size: int) -> Label:
	return STAGE_CONTROL_FACTORY.add_label(self, node_name, text_value, at, dimensions, font_size, Color("f2eadb"))

func _button(node_name: String, text_value: String, at: Vector2, dimensions: Vector2) -> Button:
	return STAGE_CONTROL_FACTORY.add_button(self, node_name, text_value, at, dimensions, 11)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("141b1c"))
	var panel := Rect2(18, 66, 306, 178)
	draw_rect(panel, Color("26302d"))
	draw_rect(panel, Color("c7b58b"), false, 1.0)
	if _beats.is_empty():
		return
	var visual := str(_current_beat().get("visual", ""))
	var private_trial := false
	match visual:
		"talisman_limits":
			_draw_talisman(panel)
		"gate_departure":
			if _rh02_trial_texture != null:
				draw_texture_rect(_rh02_trial_texture, panel, false)
				_draw_rh02_trial_label(panel)
				private_trial = true
			else:
				_draw_gate(panel)
		"medicine_letter":
			_draw_letter(panel)
		"later_years_timecard":
			if _rh04_trial_texture != null:
				draw_texture_rect(_rh04_trial_texture, panel, false)
				_draw_rh04_trial_labels(panel)
				private_trial = true
			else:
				_draw_timecard(panel)
		"five_day_carriage":
			if _rh05_trial_texture != null:
				# RH05 is one still frame; do not layer the procedural moving cart over it.
				draw_texture_rect(_rh05_trial_texture, panel, false)
				_draw_rh05_trial_label(panel)
				private_trial = true
			else:
				_draw_carriage(panel)
		"distant_family_wedding":
			_draw_wedding(panel)
		"walk_away":
			_draw_walk_away(panel)
		_:
			visual = "unconfigured"
	_draw_illustration_captions(panel, visual, private_trial)
	if _paper_enabled:
		var copy_panel := Rect2(326, 4, 306, 244)
		var detail_panel := Rect2(10, 254, 620, 51)
		if _paper_high_contrast:
			for copy_rect in [copy_panel, detail_panel]:
				draw_rect(copy_rect, Color.BLACK)
				draw_rect(copy_rect, Color.WHITE, false, 2.0)
		else:
			draw_style_box(InkUi.panel(), copy_panel)
			draw_style_box(InkUi.panel(true), detail_panel)

func _illustration_caption_specs(visual: String, private_trial: bool = false) -> Array[Dictionary]:
	var captions: Array[Dictionary] = []
	match visual:
		"talisman_limits":
			captions.append({"at": Vector2(14, 24), "text": "小剑符 · 寒光渐弱", "base_size": 11, "color": Color("e0d4b3")})
			captions.append({"at": Vector2(14, 145), "text": "約一刻鐘　·　二十丈內較穩", "base_size": 10, "color": Color("eee4cd")})
			captions.append({"at": Vector2(14, 165), "text": "·　三十丈外墜落", "base_size": 10, "color": Color("eee4cd")})
		"gate_departure":
			captions.append({"at": Vector2(14, 24), "text": "破曉 · 會面提前半日", "base_size": 11, "color": Color("f6ebd1") if private_trial else Color("e0d4b3")})
		"medicine_letter":
			captions.append({"at": Vector2(14, 20), "text": "厉飞雨屋内 · 药瓶与便笺", "base_size": 11, "color": Color("e0d4b3")})
		"later_years_timecard":
			if private_trial:
				captions.append({"at": Vector2(14, 24), "text": "離山後 · 後續數年", "base_size": 11, "color": Color("f6ebd1")})
				captions.append({"at": Vector2(78, 160), "text": "岁月流转", "base_size": 11, "color": Color("f6ebd1")})
			else:
				captions.append({"at": Vector2(36, 55), "text": "離山後", "base_size": 10, "color": Color("e9dfc8")})
				captions.append({"at": Vector2(160, 55), "text": "後續數年", "base_size": 10, "color": Color("e9dfc8")})
				captions.append({"at": Vector2(78, 143), "text": "岁月流转", "base_size": 11, "color": Color("e0d4b3")})
		"five_day_carriage":
			captions.append({"at": Vector2(14, 22), "text": "东行 · 五日车程", "base_size": 11, "color": Color("e0d4b3")})
		"distant_family_wedding":
			captions.append({"at": Vector2(14, 22), "text": "村中婚慶 · 遠處觀望", "base_size": 11, "color": Color("e0d4b3")})
		"walk_away":
			captions.append({"at": Vector2(14, 22), "text": "記下親人面容 · 繼續遠行", "base_size": 11, "color": Color("e0d4b3")})
		_:
			captions.append({"at": Vector2(14, 30), "text": "叙事画面待配置", "base_size": 14, "color": Color("f2eadb")})
	return captions

func _illustration_caption_layout(panel: Rect2, at: Vector2, text_value: String, base_size: int) -> Dictionary:
	var font_size := maxi(1, roundi(float(base_size) * _ui_text_scale))
	var font := ThemeDB.fallback_font
	var text_width := font.get_string_size(text_value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var outline := 2.0 if _paper_high_contrast else 0.0
	var ascent := font.get_ascent(font_size)
	var descent := font.get_descent(font_size)
	var bounds := Rect2(
		Vector2(at.x, at.y - ascent - outline),
		Vector2(text_width, ascent + descent + outline * 2.0)
	)
	var max_width := panel.size.x - at.x - 8.0
	return {
		"font_size": font_size,
		"outline_size": int(outline),
		"ink": Color.WHITE if _paper_high_contrast else Color("f4ead4"),
		"bounds": bounds,
		"max_width": max_width,
		"fits": bounds.position.x >= 4.0
			and bounds.position.y >= 0.0
			and bounds.end.x <= panel.size.x - 4.0
			and bounds.end.y <= panel.size.y
			and text_width <= max_width
	}

func _draw_illustration_caption(panel: Rect2, caption: Dictionary) -> void:
	var at: Vector2 = caption.get("at", Vector2.ZERO)
	var text_value := str(caption.get("text", ""))
	var layout := _illustration_caption_layout(panel, at, text_value, int(caption.get("base_size", 11)))
	var position := panel.position + at
	var font_size := int(layout["font_size"])
	if _paper_high_contrast:
		draw_string_outline(ThemeDB.fallback_font, position, text_value, HORIZONTAL_ALIGNMENT_LEFT, -1.0,
			font_size, int(layout["outline_size"]), Color.BLACK)
	draw_string(ThemeDB.fallback_font, position, text_value, HORIZONTAL_ALIGNMENT_LEFT, -1.0,
		font_size, Color(layout["ink"]) if _paper_high_contrast else Color(caption.get("color", Color("f4ead4"))))

func _draw_illustration_caption_backplate(panel: Rect2, caption: Dictionary, plate_origin: Vector2) -> void:
	var at: Vector2 = caption.get("at", Vector2.ZERO)
	var text_value := str(caption.get("text", ""))
	var layout := _illustration_caption_layout(panel, at, text_value, int(caption.get("base_size", 11)))
	var bounds: Rect2 = layout["bounds"]
	var plate := Rect2(
		Vector2(plate_origin.x, minf(plate_origin.y, bounds.position.y - 5.0)),
		Vector2(minf(bounds.size.x + 14.0, panel.size.x - plate_origin.x - 7.0), bounds.size.y + 10.0)
	)
	draw_rect(Rect2(panel.position + plate.position, plate.size), Color("192321", 0.84))

func _draw_illustration_captions(panel: Rect2, visual: String, private_trial: bool) -> void:
	for caption: Dictionary in _illustration_caption_specs(visual, private_trial):
		_draw_illustration_caption(panel, caption)

func _draw_talisman(panel: Rect2) -> void:
	var center := panel.position + Vector2(152, 112)
	draw_circle(center, 47.0, Color("46524f"))
	draw_arc(center, 42.0, 0.1, TAU - 0.1, 48, Color("b4baad", 0.58), 1.2)
	draw_arc(center, 74.0, 0.2, TAU - 0.2, 48, Color("8d978f", 0.38), 1.0)
	draw_line(center + Vector2(-115, 18), center + Vector2(120, 18), Color("9f9f91", 0.8), 1.2)
	for x in [-78.0, -30.0, 22.0, 76.0]:
		draw_circle(center + Vector2(x, 18), 2.2, Color("d3c49c"))
	var drift := sin(_elapsed * 1.8) * 5.0
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-17.0 + drift, -33), center + Vector2(6.0 + drift, -45),
		center + Vector2(18.0 + drift, -31), center + Vector2(4.0 + drift, -8),
		center + Vector2(-10.0 + drift, -13)
	]), Color("c6c9c1"))
	draw_line(center + Vector2(-11 + drift, -12), center + Vector2(12 + drift, -35), Color("e7e2d5"), 1.2)

func _draw_gate(panel: Rect2) -> void:
	draw_rect(Rect2(panel.position, panel.size), Color("364143"))
	draw_circle(panel.position + Vector2(252, 49), 17.0, Color("d1b47e", 0.74))
	draw_colored_polygon(_gate_distant_terrain_polygon(panel), Color("57635e"))
	draw_colored_polygon(_gate_foreground_terrain_polygon(panel), Color("303a38"))
	var gate := Rect2(panel.position + Vector2(37, 99), Vector2(62, 57))
	draw_rect(gate, Color("9c8665"))
	draw_rect(Rect2(gate.position + Vector2(8, 12), Vector2(46, 44)), Color("222a29"))
	draw_line(panel.position + Vector2(0, 157), panel.position + Vector2(306, 157), Color("b6a67d", 0.7), 1.0)
	_draw_person(panel.position + Vector2(164, 154), Color("7d8178"), 0.72)

func _gate_distant_terrain_polygon(panel: Rect2) -> PackedVector2Array:
	return PackedVector2Array([
		panel.position + Vector2(0, 126), panel.position + Vector2(72, 51),
		panel.position + Vector2(139, 130), panel.position + Vector2(222, 43),
		panel.position + Vector2(panel.size.x, 131), panel.position + panel.size,
		panel.position + Vector2(0, panel.size.y)
	])

func _gate_foreground_terrain_polygon(panel: Rect2) -> PackedVector2Array:
	return PackedVector2Array([
		panel.position + Vector2(0, 153), panel.position + Vector2(128, 102),
		panel.position + Vector2(219, 147), panel.position + Vector2(306, 91),
		panel.position + panel.size, panel.position + Vector2(0, panel.size.y)
	])

func _draw_letter(panel: Rect2) -> void:
	draw_rect(Rect2(panel.position + Vector2(18, 26), Vector2(270, 132)), Color("4a463e"))
	draw_rect(Rect2(panel.position + Vector2(76, 43), Vector2(129, 91)), Color("d6c9a9"))
	draw_rect(Rect2(panel.position + Vector2(85, 53), Vector2(111, 70)), Color("ece1c9"))
	for line in range(4):
		draw_line(panel.position + Vector2(98, 68 + line * 12), panel.position + Vector2(179 - (line % 2) * 11, 68 + line * 12), Color("857d6d", 0.72), 1.0)
	_draw_bottle(panel.position + Vector2(49, 133), Color("69796d"))
	_draw_bottle(panel.position + Vector2(236, 133), Color("69796d"))

func _draw_timecard(panel: Rect2) -> void:
	draw_rect(Rect2(panel.position + Vector2(15, 24), Vector2(276, 132)), Color("232b2c"))
	draw_rect(Rect2(panel.position + Vector2(24, 34), Vector2(258, 112)), Color("303838"), false, 1.0)
	draw_line(panel.position + Vector2(54, 99), panel.position + Vector2(251, 99), Color("c8b98c", 0.8), 1.2)
	var points := [Vector2(65, 99), Vector2(127, 99), Vector2(192, 99), Vector2(248, 99)]
	for index in range(points.size()):
		var point: Vector2 = panel.position + points[index]
		draw_circle(point, 4.5, Color("d7c28f") if index < 2 else Color("81908b"))
		draw_line(point + Vector2(0, -5), point + Vector2(0, -25 - (index % 2) * 7), Color("8e9a90", 0.65), 1.0)

func _load_rh02_trial(root_override: String = "") -> void:
	if OS.get_environment("FRM_NPS_RETURN_HOME_RH02_TRIAL") != "1":
		return
	_rh02_trial_texture = _load_hd_or_fallback_trial(
		"FRM_NPS_RETURN_HOME_RH02_TRIAL", RH02_HD_TRIAL_PATH, RH02_HD_TRIAL_SHA256,
		RH02_FALLBACK_TRIAL_PATH, RH02_FALLBACK_TRIAL_SHA256, root_override
	)
	if _rh02_trial_texture == null:
		print("FRM_RH02_TRIAL_REJECTED fallback=procedural_gate")
	elif _rh02_trial_texture.get_size() == Vector2(612, 356):
		print("FRM_RH02_TRIAL_ACTIVE resolution=612x356 scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL")
	else:
		print("FRM_RH02_TRIAL_FALLBACK resolution=306x178 scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL")

func _draw_rh02_trial_label(panel: Rect2) -> void:
	# The candidate already contains one back-view figure; no procedural actor is overlaid.
	var caption := _illustration_caption_specs("gate_departure", true)[0]
	_draw_illustration_caption_backplate(panel, caption, Vector2(7, 7))

func _load_rh04_trial(root_override: String = "") -> void:
	if OS.get_environment("FRM_NPS_RETURN_HOME_RH04_TRIAL") != "1":
		return
	_rh04_trial_texture = _load_hd_or_fallback_trial(
		"FRM_NPS_RETURN_HOME_RH04_TRIAL", RH04_HD_TRIAL_PATH, RH04_HD_TRIAL_SHA256,
		RH04_FALLBACK_TRIAL_PATH, RH04_FALLBACK_TRIAL_SHA256, root_override
	)
	if _rh04_trial_texture == null:
		print("FRM_RH04_TRIAL_REJECTED fallback=procedural_timecard")
	elif _rh04_trial_texture.get_size() == Vector2(612, 356):
		print("FRM_RH04_TRIAL_ACTIVE resolution=612x356 scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL")
	else:
		print("FRM_RH04_TRIAL_FALLBACK resolution=306x178 scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL")

func _load_rh05_trial(root_override: String = "") -> void:
	_rh05_trial_texture = null
	if OS.get_environment("FRM_NPS_RETURN_HOME_RH05_TRIAL") != "1":
		return
	_rh05_trial_texture = _load_hd_or_fallback_trial(
		"FRM_NPS_RETURN_HOME_RH05_TRIAL", RH05_HD_TRIAL_PATH, RH05_HD_TRIAL_SHA256,
		RH05_TRIAL_PATH, RH05_TRIAL_SHA256, root_override
	)
	if _rh05_trial_texture == null:
		print("FRM_RH05_TRIAL_REJECTED fallback=procedural_carriage")
	elif _rh05_trial_texture.get_size() == Vector2(612, 356):
		print("FRM_RH05_TRIAL_ACTIVE resolution=612x356 motion=still scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL")
	else:
		print("FRM_RH05_TRIAL_ACTIVE resolution=306x178 motion=still scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL")

func _draw_rh05_trial_label(panel: Rect2) -> void:
	var captions := _illustration_caption_specs("five_day_carriage", true)
	if not captions.is_empty():
		_draw_illustration_caption_backplate(panel, captions[0], Vector2(7, 7))

func _load_hd_or_fallback_trial(
	environment_key: String,
	hd_path: String,
	hd_sha256: String,
	fallback_path: String,
	fallback_sha256: String,
	root_override: String
) -> Texture2D:
	var texture := PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
		environment_key, hd_path, hd_sha256, HD_TRIAL_SIZE, root_override
	)
	if texture != null:
		return texture
	return PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
		environment_key, fallback_path, fallback_sha256, FALLBACK_TRIAL_SIZE, root_override
	)

func _draw_rh04_trial_labels(panel: Rect2) -> void:
	# Keep the original time context explicit above the provisional still.
	var captions := _illustration_caption_specs("later_years_timecard", true)
	_draw_illustration_caption_backplate(panel, captions[0], Vector2(7, 7))
	_draw_illustration_caption_backplate(panel, captions[1], Vector2(60, 142))

func _draw_carriage(panel: Rect2) -> void:
	draw_rect(Rect2(panel.position, panel.size), Color("47534b"))
	draw_colored_polygon(_carriage_terrain_polygon(panel), Color("58604c"))
	draw_line(panel.position + Vector2(0, 155), panel.position + Vector2(306, 155), Color("b6a27b"), 2.0)
	var wheel_shift := fmod(_elapsed * 14.0, 28.0)
	var cart_x := 111.0 + wheel_shift
	if cart_x > 202:
		cart_x -= 91.0
	draw_rect(Rect2(panel.position + Vector2(cart_x, 85), Vector2(65, 43)), Color("6a5140"))
	draw_rect(Rect2(panel.position + Vector2(cart_x + 7, 70), Vector2(51, 25)), Color("86705a"))
	draw_circle(panel.position + Vector2(cart_x + 16, 135), 10.0, Color("242827"))
	draw_circle(panel.position + Vector2(cart_x + 52, 135), 10.0, Color("242827"))
	draw_arc(panel.position + Vector2(cart_x + 16, 135), 5.0, 0.0, TAU, 18, Color("c2b696"), 1.0)
	draw_arc(panel.position + Vector2(cart_x + 52, 135), 5.0, 0.0, TAU, 18, Color("c2b696"), 1.0)

func _carriage_terrain_polygon(panel: Rect2) -> PackedVector2Array:
	# Close the ridgeline along the panel bottom; returning to its top-left corner
	# crossed the middle ridge and made Godot's polygon triangulation fail.
	return PackedVector2Array([
		panel.position + Vector2(0, 124), panel.position + Vector2(104, 90),
		panel.position + Vector2(210, 116), panel.position + Vector2(306, 70),
		panel.position + Vector2(306, 178), panel.position + Vector2(0, 178)
	])

func _draw_wedding(panel: Rect2) -> void:
	draw_rect(Rect2(panel.position, panel.size), Color("4e584a"))
	var zoom := _wedding_camera_zoom()
	var focus := panel.position + Vector2(119, 128)
	# A restrained push-in keeps Han and the family in one distant frame.
	draw_set_transform(focus * (1.0 - zoom), 0.0, Vector2.ONE * zoom)
	draw_circle(panel.position + Vector2(260, 39), 18.0, Color("dfc996", 0.52))
	draw_rect(Rect2(panel.position + Vector2(95, 75), Vector2(142, 80)), Color("a79779"))
	draw_colored_polygon(PackedVector2Array([
		panel.position + Vector2(79, 77), panel.position + Vector2(166, 34),
		panel.position + Vector2(253, 77)
	]), Color("725c49"))
	draw_rect(Rect2(panel.position + Vector2(90, 88), Vector2(152, 5)), Color("953f3c"))
	draw_rect(Rect2(panel.position + Vector2(161, 110), Vector2(24, 45)), Color("513d34"))
	var window_glow := 0.28 + sin(_beat_elapsed * 2.2) * 0.05
	draw_rect(Rect2(panel.position + Vector2(112, 108), Vector2(14, 12)), Color("e0bd78", window_glow))
	draw_rect(Rect2(panel.position + Vector2(205, 108), Vector2(14, 12)), Color("e0bd78", window_glow))
	# Keep the parents identifiable as a quiet pair at the house, without adding
	# a greeting or changing Han's decision to remain outside the village.
	_draw_person(panel.position + Vector2(148, 151), Color("746856"), 0.82)
	_draw_person(panel.position + Vector2(198, 151), Color("82735d"), 0.82)
	for x in [50.0, 75.0, 100.0, 125.0, 225.0, 250.0, 275.0]:
		var height := 8.0 + float((int(x) * 7) % 9)
		_draw_person(panel.position + Vector2(x, 162.0 - height), Color("655f51"), 0.48)
	# Han leans into view, then holds behind the tree instead of approaching.
	_draw_observer_peek(panel.position + _observer_position_local(), _observer_peek_amount())
	# Foreground trunk masks part of him and preserves the distance in the shot.
	draw_rect(Rect2(panel.position + Vector2(27, 88), Vector2(9, 80)), Color("443c32"))
	draw_circle(panel.position + Vector2(30, 82), 27.0, Color("3d4c3c", 0.92))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_walk_away(panel: Rect2) -> void:
	draw_rect(Rect2(panel.position, panel.size), Color("3c4944"))
	draw_colored_polygon(PackedVector2Array([
		panel.position + Vector2(0, 101), panel.position + Vector2(58, 68),
		panel.position + Vector2(123, 105), panel.position + Vector2(207, 62),
		panel.position + Vector2(306, 106), panel.position + Vector2(306, 178), panel.position + Vector2(0, 178)
	]), Color("56634f"))
	draw_colored_polygon(PackedVector2Array([
		panel.position + Vector2(77, 178), panel.position + Vector2(128, 119),
		panel.position + Vector2(186, 119), panel.position + Vector2(246, 178)
	]), Color("88785d"))
	for x in [109.0, 145.0, 196.0, 227.0]:
		draw_rect(Rect2(panel.position + Vector2(x, 88), Vector2(18, 18)), Color("827962"))
	var traveler_pose := _walkaway_pose()
	_draw_person_scaled(panel.position + traveler_pose["position"], Color("313638"), 0.95,
		float(traveler_pose["scale"]), float(traveler_pose["gait_phase"]))
	draw_line(panel.position + Vector2(14, 158), panel.position + Vector2(289, 158), Color("d1bd8e", 0.45), 1.0)

func _observer_peek_amount() -> float:
	return _ease_progress(_beat_elapsed, 0.0, 1.15)

func _wedding_camera_zoom() -> float:
	return 1.0 + _ease_progress(_beat_elapsed, 0.0, 1.6) * 0.045

func _observer_position_local() -> Vector2:
	return Vector2(36.0 + _observer_peek_amount() * 8.0, 152.0)

func _walkaway_progress() -> float:
	return _ease_progress(_beat_elapsed, 0.0, 3.2)

func _walkaway_pose() -> Dictionary:
	var progress := _walkaway_progress()
	return {
		"position": Vector2(155.0 + progress * 5.0, 163.0 - progress * 43.0),
		"scale": lerpf(1.0, 0.52, progress),
		"gait_phase": _beat_elapsed * TAU * 1.15 if progress < 1.0 else 0.0
	}

func _ease_progress(value: float, start: float, finish: float) -> float:
	var amount := clampf((value - start) / maxf(0.001, finish - start), 0.0, 1.0)
	return amount * amount * (3.0 - 2.0 * amount)

func _draw_observer_peek(at: Vector2, amount: float) -> void:
	var lean := amount * 7.0
	var tint := Color(0.20, 0.24, 0.23, 0.96)
	draw_circle(at + Vector2(2.0 + lean, -21.0), 5.0, Color(0.72, 0.62, 0.51, 0.96))
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(-8.0 + lean, -15.0), at + Vector2(8.0 + lean, -15.0),
		at + Vector2(12.0, 10.0), at + Vector2(-12.0, 10.0)
	]), tint)
	draw_line(at + Vector2(-5.0, 9.0), at + Vector2(-8.0, 22.0), tint.darkened(0.16), 2.0)
	draw_line(at + Vector2(5.0, 9.0), at + Vector2(8.0, 22.0), tint.darkened(0.16), 2.0)

func _draw_person_scaled(at: Vector2, robe: Color, opacity: float, scale: float, gait_phase: float) -> void:
	draw_set_transform(at, 0.0, Vector2.ONE * scale)
	var tint := Color(robe.r, robe.g, robe.b, opacity)
	draw_circle(Vector2(0, -21), 5.0, Color(0.72, 0.62, 0.51, opacity))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8, -15), Vector2(8, -15), Vector2(12, 10), Vector2(-12, 10)
	]), tint)
	var stride := sin(gait_phase) * 4.0
	draw_line(Vector2(-5, 9), Vector2(-8 + stride, 22), tint.darkened(0.16), 2.0)
	draw_line(Vector2(5, 9), Vector2(8 - stride, 22), tint.darkened(0.16), 2.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_bottle(at: Vector2, color: Color) -> void:
	draw_rect(Rect2(at + Vector2(-7, -19), Vector2(14, 7)), color.lightened(0.12))
	draw_rect(Rect2(at + Vector2(-4, -27), Vector2(8, 8)), Color("b8aa88"))
	draw_rect(Rect2(at + Vector2(-11, -12), Vector2(22, 27)), color)
	draw_arc(at + Vector2(0, -1), 11.0, 0.0, PI, 12, Color("d1c29b", 0.65), 1.0)

func _draw_person(at: Vector2, robe: Color, opacity: float) -> void:
	var tint := Color(robe.r, robe.g, robe.b, opacity)
	draw_circle(at + Vector2(0, -21), 5.0, Color(0.72, 0.62, 0.51, opacity))
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(-8, -15), at + Vector2(8, -15), at + Vector2(12, 10), at + Vector2(-12, 10)
	]), tint)
	draw_line(at + Vector2(-5, 9), at + Vector2(-8, 22), tint.darkened(0.16), 2.0)
	draw_line(at + Vector2(5, 9), at + Vector2(8, 22), tint.darkened(0.16), 2.0)
