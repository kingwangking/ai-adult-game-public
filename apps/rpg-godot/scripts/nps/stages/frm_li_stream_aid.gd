class_name FRMLiStreamAidStage
extends NPSStage
## Code-authored stream-side medical performance; it never writes Host state.

const EVENT_ID := "frm_event_li_stream_aid"
const MAP_ID := "u3_frm_map_caixia_gate_cliff"
const APPROACH_DURATION := 0.46
const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")
const PRIVATE_ART_TRIAL_LOADER = preload("res://scripts/frm/reuse/frm_private_art_trial_loader.gd")
const DOT02_ART_TRIAL_ENV := "FRM_NPS_LI_STREAM_DOT02_TRIAL"
const DOT02_ART_TRIAL_PATH := "internal_art/nps-li-stream-dot02/outputs/li_stream_l01b_dry_bank_338x208_v01.png"
const DOT02_ART_TRIAL_SHA256 := "b636600b2b448b06f9f4e6a7f6b78862b7e72e4ee09306029b3302a79715e21d"
const DOT02_ART_TRIAL_SIZE := Vector2i(338, 208)
const WATERMASK_DOT01_ART_TRIAL_ENV := "FRM_NPS_LI_STREAM_WATERMASK_DOT01_TRIAL"
const WATERMASK_DOT01_ART_TRIAL_PATH := "internal_art/nps-li-stream-watermask-dot01/outputs/l01b_water_allowmask_338x208_v01.png"
const WATERMASK_DOT01_ART_TRIAL_SHA256 := "fdd53c96094dca2762b24d6a729580432c39b7c754dbe2b47011a4fcb72421f3"
const WATERMASK_DOT01_ART_TRIAL_SIZE := Vector2i(338, 208)
const WATERMASK_GLOW_SHADER = preload("res://scripts/nps/stages/frm_li_stream_water_glint.gdshader")
const STREAM_PANEL_RECT := Rect2(18, 62, 338, 208)
const PROVENANCE := {
	"book_id": "BOOK-FRM",
	"source_chapter_ids": ["CH0020", "CH0021"],
	"canonical_timepoint": "Same outing as the informal gate contest; the following day is included.",
	"protagonist_age_stage": "Han Li is fourteen after the CH0015 time jump; Li Feiyu's exact age is unstated.",
	"known_to_whom": "Han recognizes the pill from prior medical experience; Li knows his own condition and choice.",
	"asset_rights": "local_internal_unlicensed"
}

@export_range(0, 48000, 100) var sound_sample_rate: int = 22000

var _beat := 0
var _approached := false
var _needle_steps := 0
var _pill_inspected := false
var _recovery_steps := 0
var _response_steps := 0
var _inspection_index := 0
var _muted := false
var _animation_time := 0.0
var _feedback_strength := 0.0
var _approach_elapsed := 0.0
var _detail := ""
var _dot02_background: Texture2D
var _watermask_dot01_texture: Texture2D
var _watermask_dot01_overlay: TextureRect
var _watermask_dot01_material: ShaderMaterial

var _title: Label
var _body: Label
var _detail_label: Label
var _status_label: Label
var _fallback_label: Label
var _action_button: Button
var _inspect_button: Button
var _sound_button: Button
var _skip_button: Button
var _advance_button: Button
var _sound: AudioStreamPlayer
var _paper_high_contrast := false

const BEATS: Array[Dictionary] = [
	{
		"title": "CH0020｜松林外的小溪",
		"body": "离开山崖后，韩立来到偏僻溪边。上游传来呻吟；他循声发现一名内门弟子急剧发抖。",
		"cue": "stream_distress"
	},
	{
		"title": "CH0020｜溪边急救",
		"body": "韩立判断对方正遭急症，取出银针，依次为厉飞雨施针。",
		"cue": "triage_begins"
	},
	{
		"title": "CH0020｜短暂醒转",
		"body": "一番处置后，厉飞雨恢复神智。韩立说明这次只能暂时救醒；病症仍待处理，墨大夫不在山上。",
		"cue": "li_awakens"
	},
	{
		"title": "CH0020｜认出药丸",
		"body": "厉飞雨示意身上有药。韩立找到小玉瓶，凭先前用药经验认出其中的粉红药丸。",
		"cue": "pill_identified"
	},
	{
		"title": "CH0021｜药力与痛楚",
		"body": "厉飞雨选择服下药丸。药力让他重新有力气，也带来剧烈痛楚；韩立守在旁边等候。",
		"cue": "dose_and_pain"
	},
	{
		"title": "CH0021｜刀锋相逼",
		"body": "缓过一阵后，厉飞雨突然持刀逼问。韩立没有还手，解释自己救人的理由，并答应保守秘密。",
		"cue": "blade_threat"
	},
	{
		"title": "CH0021｜溪边约定",
		"body": "厉飞雨收刀后留下一道浅痕，并许下人情。止痛药还需之后配制，韩立约在次日午时送去。",
		"cue": "parting_promise"
	}
]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_load_dot02_background()
	_build_ui()
	_refresh()
	queue_redraw()

func _load_dot02_background(root_override: String = "") -> void:
	_dot02_background = null
	_dot02_background = PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
		DOT02_ART_TRIAL_ENV,
		DOT02_ART_TRIAL_PATH,
		DOT02_ART_TRIAL_SHA256,
		DOT02_ART_TRIAL_SIZE,
		root_override
	)
	if OS.get_environment(DOT02_ART_TRIAL_ENV) == "1":
		if _dot02_background == null:
			print("FRM_NPS_LI_STREAM_DOT02_REJECTED fallback=procedural_stream reason=missing_or_sha_or_dimensions_mismatch")
		else:
			print("FRM_NPS_LI_STREAM_DOT02_ACTIVE resolution=338x208 scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL")
	_load_watermask_dot01(root_override)
	queue_redraw()

func _load_watermask_dot01(root_override: String = "") -> void:
	_watermask_dot01_texture = null
	_watermask_dot01_material = null
	if is_instance_valid(_watermask_dot01_overlay):
		_watermask_dot01_overlay.visible = false
		_watermask_dot01_overlay.texture = null
		_watermask_dot01_overlay.material = null
	if OS.get_environment(WATERMASK_DOT01_ART_TRIAL_ENV) != "1":
		return
	if OS.get_environment(DOT02_ART_TRIAL_ENV) != "1" or _dot02_background == null:
		print("FRM_NPS_LI_STREAM_WATERMASK_DOT01_REJECTED reason=parent_background_not_active")
		return
	_watermask_dot01_texture = PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
		WATERMASK_DOT01_ART_TRIAL_ENV,
		WATERMASK_DOT01_ART_TRIAL_PATH,
		WATERMASK_DOT01_ART_TRIAL_SHA256,
		WATERMASK_DOT01_ART_TRIAL_SIZE,
		root_override
	)
	if _watermask_dot01_texture == null:
		print("FRM_NPS_LI_STREAM_WATERMASK_DOT01_REJECTED reason=missing_or_sha_or_dimensions_mismatch")
		return
	if not is_instance_valid(_watermask_dot01_overlay):
		_watermask_dot01_overlay = TextureRect.new()
		_watermask_dot01_overlay.name = "WatermaskDot01Glint"
		_watermask_dot01_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_watermask_dot01_overlay.stretch_mode = TextureRect.STRETCH_SCALE
		_watermask_dot01_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_watermask_dot01_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_watermask_dot01_overlay.focus_mode = Control.FOCUS_NONE
		add_child(_watermask_dot01_overlay)
	_watermask_dot01_overlay.position = STREAM_PANEL_RECT.position
	_watermask_dot01_overlay.size = STREAM_PANEL_RECT.size
	_watermask_dot01_overlay.texture = _watermask_dot01_texture
	_watermask_dot01_material = ShaderMaterial.new()
	_watermask_dot01_material.shader = WATERMASK_GLOW_SHADER
	_watermask_dot01_material.set_shader_parameter("phase", _animation_time)
	_watermask_dot01_overlay.material = _watermask_dot01_material
	_sync_watermask_dot01_visibility()
	print("FRM_NPS_LI_STREAM_WATERMASK_DOT01_ACTIVE resolution=338x208 scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL alpha_only=true")

func _sync_watermask_dot01_visibility() -> void:
	if not is_instance_valid(_watermask_dot01_overlay):
		return
	_watermask_dot01_overlay.visible = _watermask_dot01_texture != null and state in ["playing", "paused"]

func prepare(context: Dictionary, media: Resource, checkpoint: Dictionary) -> void:
	token = str(context.get("token", ""))
	if str(context.get("event_id", "")) != EVENT_ID:
		stage_failed.emit("frm_event_mismatch", token)
		return
	if context.has("map_id") and str(context.get("map_id", "")) != MAP_ID:
		stage_failed.emit("frm_map_mismatch", token)
		return
	super.prepare(context, media, checkpoint)

func play_stage() -> void:
	super.play_stage()
	if state != "playing":
		_sync_watermask_dot01_visibility()
		return
	_sync_watermask_dot01_visibility()
	if _sound.stream != null and not _sound.playing:
		_sound.play()
	_sound.stream_paused = _muted
	_refresh()
	cue_reached.emit(str(BEATS[_beat]["cue"]), token)

func pause_stage() -> void:
	super.pause_stage()
	_sync_watermask_dot01_visibility()
	if state == "paused" and _sound.stream != null:
		_sound.stream_paused = true
	_refresh()

func resume_stage() -> void:
	super.resume_stage()
	_sync_watermask_dot01_visibility()
	if state == "playing" and _sound.stream != null:
		if not _sound.playing:
			_sound.play()
		_sound.stream_paused = _muted
	_refresh()

func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
	_paper_high_contrast = high_contrast
	super.apply_accessibility_preferences(text_scale, high_contrast)
	_apply_paper_controls()
	queue_redraw()

func _apply_paper_controls() -> void:
	if not InkUi.enabled():
		return
	for button: Button in [_action_button, _inspect_button, _sound_button, _skip_button, _advance_button]:
		if not is_instance_valid(button):
			continue
		if not _paper_high_contrast:
			InkUi.apply_button(button, true)
		else:
			for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
				button.remove_theme_stylebox_override(style_name)
			for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
				button.remove_theme_color_override(color_name)

func skip_stage() -> void:
	_stop_sound()
	super.skip_stage()
	_sync_watermask_dot01_visibility()

func abort_stage() -> void:
	_stop_sound()
	super.abort_stage()
	_sync_watermask_dot01_visibility()

func cleanup_stage() -> void:
	_stop_sound()
	super.cleanup_stage()
	_sync_watermask_dot01_visibility()

func _process(delta: float) -> void:
	if state != "playing":
		return
	_animation_time += delta
	if is_instance_valid(_watermask_dot01_material):
		_watermask_dot01_material.set_shader_parameter("phase", _animation_time)
		_watermask_dot01_overlay.queue_redraw()
	_feedback_strength = move_toward(_feedback_strength, 0.0, delta * 3.0)
	if _beat == 0 and _approached and _approach_elapsed < APPROACH_DURATION:
		_approach_elapsed = minf(_approach_elapsed + delta, APPROACH_DURATION)
		if _approach_elapsed >= APPROACH_DURATION:
			_refresh()
	queue_redraw()

func _build_ui() -> void:
	_title = _label("Title", "CH0020–CH0021｜溪边施救", Vector2(19, 13), Vector2(604, 40), 20)
	_body = _label("Story", "", Vector2(374, 70), Vector2(246, 132), 16)
	register_accessible_caption(_body, 16, InkUi.INK if InkUi.enabled() else Color("f4ead4"))
	_detail_label = _label("Detail", "", Vector2(374, 210), Vector2(246, 84), 13)
	register_accessible_caption(_detail_label, 13, InkUi.INK if InkUi.enabled() else Color("f4ead4"))
	_status_label = _label("Status", "循声靠近上游。", Vector2(20, 284), Vector2(590, 19), 11)
	_status_label.add_theme_color_override("font_color", Color("d4c49c"))
	_fallback_label = _label("SoundFallback", "", Vector2(20, 265), Vector2(330, 17), 11)
	_fallback_label.add_theme_color_override("font_color", Color("ffd58a"))

	_action_button = _button("Action", "循声靠近", Vector2(20, 311), Vector2(135, 36))
	_action_button.pressed.connect(_act)
	_inspect_button = _button("Inspect", "查看线索", Vector2(162, 311), Vector2(116, 36))
	_inspect_button.pressed.connect(_inspect)
	_sound_button = _button("Sound", "声景：开", Vector2(285, 311), Vector2(102, 36))
	_sound_button.pressed.connect(_toggle_sound)
	_skip_button = _button("Skip", "跳过", Vector2(394, 311), Vector2(88, 36))
	_skip_button.pressed.connect(skip_stage)
	_advance_button = _button("Advance", "继续", Vector2(489, 311), Vector2(131, 36))
	_advance_button.pressed.connect(_advance)
	_advance_button.grab_focus()

	_sound = AudioStreamPlayer.new()
	_sound.name = "ProceduralSound"
	_sound.process_mode = Node.PROCESS_MODE_ALWAYS
	_sound.volume_db = -20.0
	_sound.stream = _make_local_soundscape(sound_sample_rate)
	add_child(_sound)
	if _sound.stream == null:
		_fallback_label.text = "本地声景不可用：静态画面与字幕仍可继续。"
		_sound_button.disabled = true
	_apply_paper_controls()

func _act() -> void:
	if state != "playing":
		return
	_feedback_strength = 1.0
	match _beat:
		0:
			_approached = true
			_approach_elapsed = 0.0
			_detail = "韩立循着声音走向上游。"
			cue_reached.emit("follow_stream", token)
		1:
			if _needle_steps < 3:
				_needle_steps += 1
			_detail = "韩立继续施救，步骤进度 %d/3。" % _needle_steps
			cue_reached.emit("needle_gesture_%d" % _needle_steps, token)
		3:
			_pill_inspected = true
			_detail = "韩立认出抽髓丸：它能透支身体换取一时力量，后续痛苦与代价都很重。"
			cue_reached.emit("pill_explained", token)
		4:
			if _recovery_steps < 3:
				_recovery_steps += 1
			_detail = [
					"药力发作，厉飞雨忍受痛苦。",
					"他仍在承受抽髓般的剧痛；韩立没有离开。",
					"痛楚渐缓，厉飞雨恢复坐起调息。"
			][_recovery_steps - 1]
			cue_reached.emit("wait_through_pain_%d" % _recovery_steps, token)
		5:
			if _response_steps < 2:
				_response_steps += 1
			if _response_steps == 1:
				_detail = "韩立说自己救人是出于所学医术；刀锋稍稍移开，却仍在颈边。"
			else:
				_detail = "韩立答应立誓保密。厉飞雨收刀时，浅浅血痕已经留在韩立颈侧。"
			cue_reached.emit("fixed_response_%d" % _response_steps, token)
	_refresh()
	queue_redraw()

func _inspect() -> void:
	if state != "playing":
		return
	var details_by_beat: Array[Array] = [
		[
			"小溪在松林外的偏僻处；上游传来断续呻吟。",
			"韩立走近后才看清，倒地者穿着内门弟子服。"
		],
		[
			"对方面朝地面、四肢发抖。韩立判断为急症。",
			"韩立依次落针，仍在为厉飞雨施救。"
		],
		[
			"厉飞雨醒来后仍很虚弱。韩立认为眼下只能暂时救醒。",
			"墨大夫此时不在山上；没有新的治愈结果。"
		],
		[
			"小玉瓶中的粉红药丸带有强烈异味。",
			"韩立凭过去的用药经验认出药丸。"
		],
		[
			"厉飞雨明知药有代价，仍选择服下。",
			"药力让厉飞雨一时恢复力气，剧痛随之而来。"
		],
		[
			"厉飞雨以刀逼问，韩立没有反击或进入战斗。",
			"刀锋划过韩立颈侧，留下浅浅血痕。"
		],
		[
			"两人约定次日午时在神手谷门口交接止痛药。",
			"止痛药还需之后配制，约定在次日午时交接。"
		]
	]
	var details: Array = details_by_beat[_beat]
	_detail = str(details[_inspection_index % details.size()])
	_inspection_index += 1
	_detail_label.text = _detail
	cue_reached.emit("inspect_beat_%d_%d" % [_beat, _inspection_index], token)

func _toggle_sound() -> void:
	if state != "playing" or _sound.stream == null:
		return
	_muted = not _muted
	_sound.stream_paused = _muted
	_sound_button.text = "声景：关" if _muted else "声景：开"

func _advance() -> void:
	if state != "playing" or not _can_advance():
		return
	if _beat >= BEATS.size() - 1:
		_stop_sound()
		finish_stage("completed")
		_sync_watermask_dot01_visibility()
		return
	_beat += 1
	_detail = ""
	_feedback_strength = 0.0
	_inspection_index = 0
	_refresh()
	queue_redraw()
	cue_reached.emit(str(BEATS[_beat]["cue"]), token)

func _can_advance() -> bool:
	match _beat:
		0: return _approached and _approach_elapsed >= APPROACH_DURATION
		1: return _needle_steps >= 3
		3: return _pill_inspected
		4: return _recovery_steps >= 3
		5: return _response_steps >= 2
		_: return true

func _refresh() -> void:
	if _title == null:
		return
	_sync_watermask_dot01_visibility()
	_title.text = str(BEATS[_beat]["title"])
	_body.text = str(BEATS[_beat]["body"])
	_detail_label.text = _detail
	_status_label.text = _status_copy()
	_action_button.visible = _beat in [0, 1, 3, 4, 5]
	_action_button.text = _action_copy()
	_action_button.disabled = state != "playing" or _action_complete()
	_inspect_button.disabled = state != "playing"
	_sound_button.visible = _sound.stream != null
	_sound_button.disabled = state != "playing" or _sound.stream == null
	_skip_button.disabled = state != "playing"
	_advance_button.disabled = state != "playing" or not _can_advance()
	_advance_button.text = str(BEATS[_beat].get("advance", "继续"))
	if _beat == BEATS.size() - 1:
		_advance_button.text = "结束溪边场景"

func _action_copy() -> String:
	match _beat:
		0: return "循声靠近"
		1: return "施针 · %d/3" % _needle_steps
		3: return "辨认药丸"
		4: return "守候 · %d/3" % _recovery_steps
		5: return "回应与立誓 · %d/2" % _response_steps
		_: return "继续"

func _action_complete() -> bool:
	match _beat:
		0: return _approached
		1: return _needle_steps >= 3
		3: return _pill_inspected
		4: return _recovery_steps >= 3
		5: return _response_steps >= 2
		_: return true

func _status_copy() -> String:
	match _beat:
		0:
			if not _approached:
				return "循声靠近上游。"
			if _approach_elapsed < APPROACH_DURATION:
				return "韩立正循声走向上游。"
			return "韩立已走到上游，可继续。"
		1:
			return "施针 · %d/3%s" % [_needle_steps, "，可继续" if _needle_steps >= 3 else ""]
		2:
			return "厉飞雨暂时醒转，可继续。"
		3:
			return "药丸已辨认，可继续。" if _pill_inspected else "查看药丸。"
		4:
			return "守候 · %d/3%s" % [_recovery_steps, "，可继续" if _recovery_steps >= 3 else ""]
		5:
			return "回应 · %d/2%s" % [_response_steps, "，可继续" if _response_steps >= 2 else ""]
		6:
			return "约定次日午时送去止痛药。"
		_:
			return "可继续。"

func _make_local_soundscape(sample_rate: int) -> AudioStreamWAV:
	if sample_rate < 8000 or sample_rate > 48000:
		return null
	var frame_count := sample_rate * 4
	var fade_frames := maxi(1, sample_rate / 8)
	var pcm := PackedByteArray()
	pcm.resize(frame_count * 2)
	var seed := 11317
	var low_noise := 0.0
	for frame in range(frame_count):
		seed = (seed * 1664525 + 1013904223) & 0x7fffffff
		var white := float(seed & 0xffff) / 32767.5 - 1.0
		low_noise = low_noise * 0.985 + white * 0.015
		var time := float(frame) / float(sample_rate)
		var flow := low_noise * 0.18 + sin(TAU * 174.0 * time) * 0.018 + sin(TAU * 261.63 * time) * 0.009
		var fade := minf(1.0, minf(float(frame) / float(fade_frames), float(frame_count - frame - 1) / float(fade_frames)))
		pcm.encode_s16(frame * 2, int(clamp(flow * fade, -0.8, 0.8) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frame_count
	stream.data = pcm
	return stream

func _stop_sound() -> void:
	if is_instance_valid(_sound) and _sound.playing:
		_sound.stop()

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
	button.add_theme_font_size_override("font_size", 13)
	add_child(button)
	return button

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("151b20"))
	var panel := STREAM_PANEL_RECT
	if _dot02_background == null:
		draw_rect(panel, Color("34413d"))
	else:
		draw_texture_rect(_dot02_background, panel, false)
	_draw_stream_panel(panel)
	draw_rect(panel, Color("d5c8aa"), false, 2.0)
	if InkUi.enabled() and not _paper_high_contrast:
		draw_style_box(InkUi.panel(), Rect2(358, 58, 270, 240))

func _draw_stream_panel(panel: Rect2) -> void:
	var x := panel.position.x
	var y := panel.position.y
	if _dot02_background == null:
		var color_shift := 0.0 if _beat < 4 else 0.08
		draw_rect(panel, Color(0.30 - color_shift, 0.39 - color_shift, 0.35 - color_shift))
		draw_colored_polygon(PackedVector2Array([
			Vector2(x, y + 111), Vector2(x + 74, y + 43), Vector2(x + 139, y + 116),
			Vector2(x + 204, y + 52), Vector2(x + 338, y + 117), Vector2(x + 338, y + 172), Vector2(x, y + 172)
		]), Color("536258"))
		for i in range(5):
			var tree_x := x + 12 + i * 22
			draw_line(Vector2(tree_x, y + 29), Vector2(tree_x + 6, y + 144), Color("27382f"), 4.0)
			draw_line(Vector2(tree_x + 5, y + 57), Vector2(tree_x - 4, y + 76), Color("62755d"), 2.0)
			draw_line(Vector2(tree_x + 6, y + 88), Vector2(tree_x + 16, y + 101), Color("62755d"), 2.0)
		# A stylized bend in the stream, with locally animated highlights.
		draw_colored_polygon(PackedVector2Array([
			Vector2(x + 0, y + 158), Vector2(x + 111, y + 144), Vector2(x + 165, y + 166),
			Vector2(x + 244, y + 149), Vector2(x + 338, y + 164), Vector2(x + 338, y + 208), Vector2(x, y + 208)
		]), Color("536f70"))
		for i in range(5):
			var offset := fmod(_animation_time * 22.0 + float(i) * 51.0, 330.0)
			var water_y := y + 171.0 + float(i % 3) * 9.0
			draw_line(Vector2(x + offset, water_y), Vector2(x + minf(offset + 28.0, 335.0), water_y), Color(0.72, 0.82, 0.76, 0.55), 1.5)
	if _beat == 0:
		if _dot02_background == null:
			draw_circle(Vector2(x + 268, y + 54), 13, Color("e1d2a4"))
		var call_origin := Vector2(x + 203, y + 125)
		for ring in range(3):
			var radius := 7.0 + fposmod(_animation_time * 17.0 + float(ring) * 15.0, 23.0)
			draw_arc(call_origin, radius, -0.75, 0.75, 14, Color(0.79, 0.82, 0.71, 0.52), 1.2)
		if _approached:
			_draw_person(_approach_position(Vector2(x, y)), _han_pose(), Color("6c5749"))
		else:
			_draw_person(Vector2(x + 274, y + 169), _han_pose(), Color("6c5749"))
		_draw_person(Vector2(x + 211, y + 150), _patient_pose(), Color("524b48"))
		if _feedback_strength > 0.0:
			_draw_action_feedback(Vector2(x + 211, y + 150))
	elif _beat in [1, 2]:
		_draw_person(Vector2(x + 211, y + 150), _patient_pose(), Color("524b48"))
		_draw_person(_near_patient_position(Vector2(x, y)), _han_pose(), Color("6c5749"))
		if _beat == 1:
			var needle_points := [Vector2(x + 207, y + 139), Vector2(x + 214, y + 135), Vector2(x + 220, y + 141)]
			for i in range(_needle_steps):
				var point: Vector2 = needle_points[i]
				draw_line(point + Vector2(1, 3), point + Vector2(-1, -3), Color("e2d6b5"), 2.0)
				if i == _needle_steps - 1:
					_draw_action_feedback(point)
		else:
			var breath := sin(_animation_time * 3.2) * 1.5
			draw_arc(Vector2(x + 211, y + 132), 10.0 + breath, -0.15, PI + 0.15, 20, Color("b8c3b1", 0.76), 1.6)
	elif _beat == 3:
		_draw_person(Vector2(x + 203, y + 153), _patient_pose(), Color("514843"))
		_draw_person(_near_patient_position(Vector2(x, y)), _han_pose(), Color("6c5749"))
		_draw_vial(Vector2(x + 250, y + 126))
		if _pill_inspected:
			_draw_action_feedback(Vector2(x + 250, y + 127))
	elif _beat == 4:
		_draw_person(Vector2(x + 202, y + 154), _patient_pose(), Color("584344"))
		_draw_person(_near_patient_position(Vector2(x, y)), _han_pose(), Color("6c5749"))
		var pulse := 8.0 + float(_recovery_steps) * 5.0 + sin(_animation_time * 4.0) * 2.0
		var pain_color := Color("c88a7e") if _recovery_steps < 3 else Color("a9c2ad")
		draw_arc(Vector2(x + 202, y + 130), pulse, 0.1, TAU - 0.1, 28,
			Color(pain_color.r, pain_color.g, pain_color.b, 0.52), 1.5)
		draw_arc(Vector2(x + 202, y + 130), pulse + 9.0, 0.2, TAU - 0.2, 28,
			Color(pain_color.r, pain_color.g, pain_color.b, 0.24), 1.0)
		if _feedback_strength > 0.0:
			_draw_action_feedback(Vector2(x + 202, y + 139))
	elif _beat == 5:
		var han_at := Vector2(x + 196, y + 165)
		var li_at := Vector2(x + 265, y + 152)
		_draw_person(han_at, _han_pose(), Color("6c5749"))
		_draw_person(li_at, _patient_pose(), Color("544a48"))
		var blade_start := li_at + Vector2(-8, -16)
		var blade_end := Vector2(x + 210, y + 143) + _blade_offset()
		draw_line(blade_start, blade_end, Color("d7d0bd"), 3.0)
		draw_line(blade_start + Vector2(0, 2), blade_end + Vector2(0, 2), Color("777975"), 1.0)
		if _response_steps >= 2:
			draw_line(Vector2(x + 191, y + 139), Vector2(x + 200, y + 139), Color("9e5a54"), 1.6)
		if _feedback_strength > 0.0:
			_draw_action_feedback(blade_end)
	else:
		_draw_person(Vector2(x + 184, y + 160), _han_pose(), Color("6c5749"))
		_draw_person(Vector2(x + 277, y + 158), _patient_pose(), Color("544a48"))
		if _uses_procedural_parting_ground_stroke():
			draw_line(Vector2(x + 177, y + 188), Vector2(x + 293, y + 188), Color("a5b3a1"), 1.0)

func _uses_procedural_parting_ground_stroke() -> bool:
	return _dot02_background == null

func _patient_pose() -> StringName:
	match _beat:
		0: return &"distant_prone" if not _approached else &"prone"
		1: return &"prone"
		2, 3: return &"weak_reclined"
		4: return &"weak_seated" if _recovery_steps >= 3 else &"pain_curled"
		5: return &"blade_lowered" if _response_steps >= 2 else &"blade_threat"
		_: return &"standing"

func _han_pose() -> StringName:
	match _beat:
		0:
			if not _approached:
				return &"listening"
			return &"approaching" if _approach_elapsed < APPROACH_DURATION else &"standing"
		1, 4: return &"kneeling"
		3: return &"vial_examined" if _pill_inspected else &"kneeling"
		5: return &"open_hands"
		_: return &"standing"

func _near_patient_position(panel_origin: Vector2) -> Vector2:
	return panel_origin + Vector2(246, 157)

func _approach_position(panel_origin: Vector2) -> Vector2:
	var progress := clampf(_approach_elapsed / APPROACH_DURATION, 0.0, 1.0)
	var eased := progress * progress * (3.0 - 2.0 * progress)
	var starting_point := panel_origin + Vector2(274, 169)
	var patient_side := _near_patient_position(panel_origin)
	var step_bob := sin(progress * TAU * 1.4) * 1.2 if progress < 1.0 else 0.0
	return starting_point.lerp(patient_side, eased) + Vector2(0.0, -step_bob)

func _draw_person(at: Vector2, pose: StringName, robe: Color) -> void:
	var breath := sin(_animation_time * 3.0) * 1.0 if state == "playing" else 0.0
	var shake := sin(_animation_time * 23.0) * _feedback_strength * 1.2
	var skin := Color("c7a58a")
	var dark_robe := robe.darkened(0.12)
	match pose:
		&"distant_prone":
			draw_circle(at + Vector2(-17, -1), 4.0, skin.darkened(0.15))
			draw_line(at + Vector2(-13, 0), at + Vector2(13, 2), robe.darkened(0.2), 6.0)
			draw_line(at + Vector2(7, 2), at + Vector2(20, 7), dark_robe, 3.0)
		&"prone":
			draw_circle(at + Vector2(-22 + shake, -2), 6.0, skin)
			draw_line(at + Vector2(-16 + shake, 0), at + Vector2(18, 4), robe, 10.0)
			draw_line(at + Vector2(10, 4), at + Vector2(27, 12), dark_robe, 5.0)
			draw_line(at + Vector2(4, 3), at + Vector2(16, -8), dark_robe, 4.0)
		&"pain_curled":
			draw_circle(at + Vector2(-8 + shake, -12 + breath), 6.0, skin)
			draw_line(at + Vector2(-4 + shake, -7 + breath), at + Vector2(8, 7), robe, 10.0)
			draw_line(at + Vector2(6, 6), at + Vector2(20, 10), dark_robe, 5.0)
			draw_line(at + Vector2(5, 2), at + Vector2(-1, -1), skin.darkened(0.05), 3.0)
		&"weak_reclined":
			draw_circle(at + Vector2(-10, -15 + breath), 6.0, skin)
			draw_line(at + Vector2(-5, -10 + breath), at + Vector2(7, 5), robe, 10.0)
			draw_line(at + Vector2(4, 2), at + Vector2(20, 8), dark_robe, 5.0)
			draw_line(at + Vector2(-3, -4), at + Vector2(-14, 10), dark_robe, 3.0)
		&"weak_seated":
			draw_circle(at + Vector2(-1, -21 + breath), 6.0, skin)
			draw_line(at + Vector2(0, -14 + breath), at + Vector2(3, 4), robe, 9.0)
			draw_line(at + Vector2(3, 2), at + Vector2(17, 11), dark_robe, 5.0)
			draw_line(at + Vector2(5, 4), at + Vector2(7, 17), dark_robe, 5.0)
			draw_line(at + Vector2(0, -1), at + Vector2(-10, 10), skin.darkened(0.05), 3.0)
		&"kneeling", &"vial_examined":
			draw_circle(at + Vector2(0, -20 + breath), 6.0, skin)
			draw_colored_polygon(PackedVector2Array([
				at + Vector2(-8, -13 + breath), at + Vector2(8, -13 + breath), at + Vector2(10, 2), at + Vector2(-8, 2)
			]), robe)
			draw_line(at + Vector2(-4, 2), at + Vector2(-13, 13), dark_robe, 5.0)
			draw_line(at + Vector2(-13, 13), at + Vector2(1, 17), dark_robe, 5.0)
			draw_line(at + Vector2(6, 2), at + Vector2(15, 12), dark_robe, 5.0)
			var hand_end := at + Vector2(-13, -2)
			if pose == &"vial_examined":
				hand_end = at + Vector2(4, -31)
			draw_line(at + Vector2(-4, -7), hand_end, skin, 3.0)
			if pose == &"vial_examined":
				draw_circle(hand_end, 2.0, Color("d6c590"))
		&"open_hands":
			draw_circle(at + Vector2(0, -20), 6.0, skin)
			draw_colored_polygon(PackedVector2Array([
				at + Vector2(-9, -13), at + Vector2(9, -13), at + Vector2(11, 13), at + Vector2(-11, 13)
			]), robe)
			draw_line(at + Vector2(-7, -7), at + Vector2(-19, -16), skin, 3.0)
			draw_line(at + Vector2(7, -7), at + Vector2(19, -16), skin, 3.0)
			draw_circle(at + Vector2(-20, -17), 2.3, skin)
			draw_circle(at + Vector2(20, -17), 2.3, skin)
			draw_line(at + Vector2(-4, 13), at + Vector2(-9, 27), Color("302f31"), 3.0)
			draw_line(at + Vector2(4, 13), at + Vector2(9, 27), Color("302f31"), 3.0)
		_:
			var walk_phase := _approach_elapsed / APPROACH_DURATION * TAU * 1.4
			var stride := sin(walk_phase) * 3.0 if pose == &"approaching" else 0.0
			var head_bob := breath if pose == &"listening" else (absf(sin(walk_phase)) * 0.8 if pose == &"approaching" else 0.0)
			draw_circle(at + Vector2(0, -20 + head_bob), 6.0, skin)
			draw_colored_polygon(PackedVector2Array([
				at + Vector2(-9, -13 + head_bob), at + Vector2(9, -13 + head_bob), at + Vector2(13, 15), at + Vector2(-12, 15)
			]), robe)
			if pose == &"listening":
				draw_line(at + Vector2(-6, -4), at + Vector2(-15, 1), skin, 2.5)
				draw_line(at + Vector2(5, -4), at + Vector2(13, 1), skin, 2.5)
			elif pose == &"approaching":
				draw_line(at + Vector2(-6, -4), at + Vector2(-15 + stride, 2), skin, 2.5)
				draw_line(at + Vector2(5, -4), at + Vector2(13 + stride, 1), skin, 2.5)
			else:
				draw_line(at + Vector2(-8, 1), at + Vector2(-15, 9), skin, 2.5)
				draw_line(at + Vector2(8, 1), at + Vector2(15, 9), skin, 2.5)
			draw_line(at + Vector2(-5, 14), at + Vector2(-10 - stride, 28), Color("302f31"), 3.0)
			draw_line(at + Vector2(6, 14), at + Vector2(10 - stride, 28), Color("302f31"), 3.0)
			if pose == &"blade_threat" or pose == &"blade_lowered":
				var drop := 13.0 if pose == &"blade_lowered" else 0.0
				draw_line(at + Vector2(-7, -7), at + Vector2(-14, -15 + drop), skin, 3.0)
				draw_circle(at + Vector2(-14, -15 + drop), 2.3, skin)

func _draw_vial(at: Vector2) -> void:
	draw_rect(Rect2(at.x - 11, at.y - 7, 22, 31), Color("b6c3b4", 0.64))
	draw_rect(Rect2(at.x - 6, at.y - 14, 12, 8), Color("d2bd88"))
	draw_circle(at + Vector2(0, 17), 4.0, Color("c77b86"))
	draw_rect(Rect2(at.x - 11, at.y - 7, 22, 31), Color("e0d5ba"), false, 1.5)

func _draw_action_feedback(at: Vector2) -> void:
	if _feedback_strength <= 0.01:
		return
	var radius := 4.0 + (1.0 - _feedback_strength) * 9.0
	var accent := Color(0.91, 0.81, 0.57, _feedback_strength * 0.72)
	draw_arc(at, radius, 0.0, TAU, 24, accent, 1.5)
	draw_circle(at, 1.5 + _feedback_strength, accent)

func _blade_offset() -> Vector2:
	return Vector2(float(_response_steps) * 7.0, float(_response_steps) * 5.0)
