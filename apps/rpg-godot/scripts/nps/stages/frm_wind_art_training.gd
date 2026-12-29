class_name FRMWindArtTrainingStage
extends NPSStage
## Local multimodal training candidate for CH0074–CH0075. This Stage only
## requests candidate interactions and presents cues; it never changes Host state.

const EVENT_ID := "frm_event_wind_art_training"
const MAP_ID := "frm_map_shenshou_valley"
const HOST_STORY_FLAG_TARGET := "frm.story.wind_art_training.completed"
const SKIP_POLICY := "skip_and_resolve"
const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")
const PRIVATE_VALLEY_PATH := "internal_art/nps-wind-art-wt01/web_nps_wind_art_hd01_wt01_empty_valley_plate_original.png"
const PRIVATE_VALLEY_SHA256 := "26505f8ef16d815009eb794be41abf497154384c9d13bce5a4a37b41ec91641c"
const PRIVATE_WIND_STRIP_PATH := "internal_art/nps-wind-wt06-dot01/wt06_light_wind_306x188_v03.png"
const PRIVATE_WIND_STRIP_SHA256 := "fc80c224d48dd555e47fe794b9e97357a6f5c16bef45df06a569550232d29198"
const PRIVATE_STATIC_PLAYER_FLAG := "FRM_NPS_WIND_PLAYER18_STATIC_TRIAL"
const PRIVATE_STATIC_PLAYER_PATH := "internal_art/native-player18-idle-dot01/player18_down_idle_native_v02.png"
const PRIVATE_STATIC_PLAYER_SHA256 := "290820cd13815db6bc179d587b1c48cecb0f08f2f896a3ea8351a45921af2d94"
const PRIVATE_ART_TRIAL_LOADER := preload("res://scripts/frm/reuse/frm_private_art_trial_loader.gd")
const VALLEY_PANEL := Rect2(18, 56, 306, 188)
const CAMERA_TRANSITION_SECONDS := 0.42
const CAMERA_PROFILES: Array[Dictionary] = [
	{"zoom": 1.0, "focus": Vector2(171, 150)},
	{"zoom": 1.03, "focus": Vector2(170, 150)},
	{"zoom": 1.045, "focus": Vector2(168, 150)},
	{"zoom": 1.06, "focus": Vector2(171, 150)},
	{"zoom": 1.085, "focus": Vector2(180, 151)}
]
const PROVENANCE := {
	"book_id": "BOOK-FRM",
	"source_chapter_ids": ["CH0074", "CH0075"],
	"canonical_timepoint": "Han Li is eighteen; the training covers Wind Art, Luo Yan Step, and the close-range Fireball Technique.",
	"cultivation_gate": "Longchun Gong eighth layer or above; lower or unverified layers are rejected.",
	"known_to_whom": "Han Li performs and explains the techniques; the player receives a training presentation.",
	"asset_rights": "local_internal_unlicensed",
	"event_registration": "integrated_in_host_catalog_no_rewards"
}

@export_range(8000, 48000, 100) var sound_sample_rate: int = 22000

const BEATS: Array[Dictionary] = [
	{
		"title": "CH0074｜山谷修炼",
		"body": "十八岁，长春功第八层。韩立在神手谷温习御风诀与身法。",
		"shot": "远景 · 神手谷",
		"cue": "frm_wind_training_intro"
	},
	{
		"title": "御风诀｜持续行进",
		"body": "御风诀用于持续赶路，施展会不断耗法力。按住演示键看风势，松开即停。",
		"shot": "侧景 · 御风诀",
		"cue": "frm_wind_training_wind_art"
	},
	{
		"title": "罗烟步｜短距腾挪",
		"body": "罗烟步用于短距腾挪，耗体力。观察韩立在近处闪身换位。",
		"shot": "定帧 · 罗烟步",
		"cue": "frm_wind_training_luo_yan_step"
	},
	{
		"title": "CH0075｜两种身法配合",
		"body": "御风诀维持行进，罗烟步瞬间改位；按下演示键观察两种身法衔接。",
		"shot": "连镜 · 御风 → 罗烟",
		"cue": "frm_wind_training_combination"
	},
	{
		"title": "火弹术｜近身边界",
		"body": "韩立此时把火弹留在掌前，近身灼烧目标；本段只练这一用法，远处目标不会出手。",
		"shot": "近景 · 火弹术",
		"cue": "frm_wind_training_fireball_boundary"
	}
]

var _beat := 0
var _eligible := false
var _wind_held := false
var _step_flash := 0.0
var _combo_flash := 0.0
var _fire_flash := 0.0
var _motion_time := 0.0
var _wind_travel_distance := 0.0
var _wind_speed := 0.0
var _muted := false
var _detail := ""

var _title: Label
var _shot_label: Label
var _story: Label
var _detail_label: Label
var _status: Label
var _fallback: Label
var _action_button: Button
var _skip_button: Button
var _near_button: Button
var _far_button: Button
var _sound_button: Button
var _next_button: Button
var _wind_sound: AudioStreamPlayer
var _private_valley_background: Texture2D
var _private_wind_strip: Texture2D
var _private_static_player: Texture2D
var _private_static_context: Dictionary = {}
var _paper_high_contrast := false
var _camera_zoom := 1.0
var _camera_focus := Vector2(171, 150)
var _camera_tween: Tween

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_load_private_valley_background()
	_load_private_wind_strip()
	_load_private_static_player()
	_build_ui()
	_refresh()
	queue_redraw()

func _load_private_valley_background() -> void:
	_private_valley_background = PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
		"FRM_NPS_WIND_ART_WT01_TRIAL", PRIVATE_VALLEY_PATH, PRIVATE_VALLEY_SHA256, Vector2i(2688, 1536)
	)
	if OS.get_environment("FRM_NPS_WIND_ART_WT01_TRIAL") == "1":
		if _private_valley_background == null:
			print("FRM_NPS_WIND_ART_WT01_REJECTED fallback=procedural_valley")
		else:
			print("FRM_NPS_WIND_ART_WT01_ACTIVE scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL")

func _load_private_wind_strip() -> void:
	_private_wind_strip = PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
		"FRM_NPS_WIND_ART_WT06_TRIAL", PRIVATE_WIND_STRIP_PATH, PRIVATE_WIND_STRIP_SHA256, Vector2i(306, 188)
	)
	if OS.get_environment("FRM_NPS_WIND_ART_WT06_TRIAL") == "1":
		if _private_wind_strip == null:
			print("FRM_NPS_WIND_ART_WT06_REJECTED fallback=procedural_wind")
		else:
			print("FRM_NPS_WIND_ART_WT06_ACTIVE scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL")

func _load_private_static_player() -> void:
	# #130 Writer 6785cbb5: intro-only private static QA, never motion approval.
	_private_static_player = PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
		PRIVATE_STATIC_PLAYER_FLAG, PRIVATE_STATIC_PLAYER_PATH,
		PRIVATE_STATIC_PLAYER_SHA256, Vector2i(40, 50))
	if _private_static_player != null:
		var pixels := _private_static_player.get_image()
		if pixels == null or pixels.get_format() != Image.FORMAT_RGBA8:
			_private_static_player = null
	if OS.get_environment(PRIVATE_STATIC_PLAYER_FLAG) == "1":
		print("FRM_NPS_WIND_PLAYER18_STATIC_READY=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL/IDENTITY_HOLD/NO_PUBLIC_RIGHTS" % str(_private_static_player != null))

func _private_static_player_is_visible() -> bool:
	# This exact Stage/event is the authored CH0074–75 presentation, including
	# read-only replay. Age/layer/treatment must come from the bridge's actual
	# Campaign snapshot; neither PROVENANCE text nor World art flags prove age.
	return OS.is_debug_build() and OS.get_environment(PRIVATE_STATIC_PLAYER_FLAG) == "1" \
		and _private_static_player != null and _eligible and state in ["playing", "paused"] \
		and _beat == 0 and not _wind_held and _step_flash <= 0.0 \
		and _combo_flash <= 0.0 and _fire_flash <= 0.0 \
		and _private_static_context.get("event_id", "") == EVENT_ID \
		and _private_static_context.get("map_id", "") == MAP_ID \
		and typeof(_private_static_context.get("protagonist_age_min")) == TYPE_INT \
		and typeof(_private_static_context.get("protagonist_age_max")) == TYPE_INT \
		and _private_static_context.get("protagonist_age_min") == 18 \
		and _private_static_context.get("protagonist_age_max") == 18 \
		and typeof(_private_static_context.get("changchun_gong_layer")) == TYPE_INT \
		and _private_static_context.get("changchun_gong_layer") >= 8 \
		and typeof(_private_static_context.get("training_prerequisite_verified")) == TYPE_BOOL \
		and _private_static_context.get("training_prerequisite_verified", false) == true

func prepare(context: Dictionary, media: Resource, checkpoint: Dictionary) -> void:
	_private_static_context.clear()
	token = str(context.get("token", ""))
	if str(context.get("event_id", "")) != EVENT_ID:
		stage_failed.emit("frm_event_mismatch", token)
		return
	if str(context.get("map_id", "")) != MAP_ID:
		stage_failed.emit("frm_map_mismatch", token)
		return
	var layer_value: Variant = context.get("changchun_gong_layer", null)
	var layer_checkpoint_met := layer_value is int and int(layer_value) >= 8
	var treatment_receipt_verified := bool(context.get("training_prerequisite_verified", false))
	if not layer_checkpoint_met and not treatment_receipt_verified:
		if not (layer_value is int):
			stage_failed.emit("cultivation_layer_unverified", token)
			_status.text = "请先将长春功修至第八层，或完成此前的救治，再开始练习。"
			return
		stage_failed.emit("cultivation_layer_required", token)
		_status.text = "长春功尚未修至第八层；完成此前的救治后也可开始练习。"
		return
	if state != "detached":
		stage_failed.emit("invalid_state", token)
		return
	_eligible = true
	_private_static_context = context.duplicate(true)
	_reset_local_progress()
	super.prepare(context, media, checkpoint)
	_refresh()
	queue_redraw()

func play_stage() -> void:
	if not _eligible:
		return
	super.play_stage()
	if state != "playing":
		return
	_start_sound()
	_refresh()
	cue_reached.emit(str(BEATS[_beat]["cue"]), token)

func pause_stage() -> void:
	# A held input is ended before the state transition so its single release
	# receipt cannot be emitted after the Stage has entered the paused state.
	if state == "playing" and _wind_held:
		_action_up()
	super.pause_stage()
	if state == "paused":
		if _camera_tween != null and _camera_tween.is_valid():
			_camera_tween.pause()
		_wind_sound.stream_paused = true
	_refresh()
	queue_redraw()

func resume_stage() -> void:
	super.resume_stage()
	if state == "playing":
		if _camera_tween != null and _camera_tween.is_valid():
			_camera_tween.play()
		_start_sound()
	_refresh()

func skip_stage() -> void:
	if _wind_held:
		_action_up()
	_stop_sound()
	_reset_camera()
	super.skip_stage()
	_refresh()
	queue_redraw()

func abort_stage() -> void:
	if _wind_held:
		_action_up()
	_stop_sound()
	_reset_camera()
	super.abort_stage()
	_refresh()
	queue_redraw()

func cleanup_stage() -> void:
	_stop_sound()
	_reset_camera()
	_reset_local_progress()
	_eligible = false
	_private_static_context.clear()
	super.cleanup_stage()
	_refresh()
	queue_redraw()

func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
	_paper_high_contrast = high_contrast
	super.apply_accessibility_preferences(text_scale, high_contrast)
	_apply_paper_controls()
	queue_redraw()

func _apply_paper_controls() -> void:
	if not InkUi.enabled():
		return
	for button: Button in [_action_button, _near_button, _far_button, _sound_button, _next_button, _skip_button]:
		if not is_instance_valid(button):
			continue
		if not _paper_high_contrast:
			InkUi.apply_button(button, true)
		else:
			for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
				button.remove_theme_stylebox_override(style_name)
			for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
				button.remove_theme_color_override(color_name)

func _process(delta: float) -> void:
	if state != "playing":
		return
	_motion_time += delta
	if _wind_held:
		# This is a local presentation cue, not a simulated Host movement or mana cost.
		_wind_speed = minf(_wind_speed + delta * 42.0, 108.0)
		_wind_travel_distance = minf(_wind_travel_distance + _wind_speed * delta, 180.0)
	_step_flash = maxf(0.0, _step_flash - delta)
	_combo_flash = maxf(0.0, _combo_flash - delta)
	_fire_flash = maxf(0.0, _fire_flash - delta)
	queue_redraw()

func _build_ui() -> void:
	_title = _label("Title", "CH0074–CH0075｜御风诀与罗烟步", Vector2(18, 12), Vector2(510, 34), 19)
	_skip_button = _button("Skip", "跳过", Vector2(540, 14), Vector2(82, 30))
	_skip_button.pressed.connect(skip_stage)
	_shot_label = _label("Shot", "", Vector2(28, 62), Vector2(282, 18), 10)
	_shot_label.add_theme_color_override("font_color", Color("f0d59c"))
	_shot_label.add_theme_color_override("font_outline_color", Color("182426"))
	_shot_label.add_theme_constant_override("outline_size", 2)
	_story = _label("Story", "", Vector2(352, 68), Vector2(270, 105), 14)
	register_accessible_caption(_story, 14, InkUi.INK if InkUi.enabled() else Color("f4ead4"))
	_detail_label = _label("Detail", "", Vector2(352, 178), Vector2(270, 78), 12)
	register_accessible_caption(_detail_label, 12, InkUi.INK if InkUi.enabled() else Color("f4ead4"))
	_status = _label("Status", "山谷中的练习尚未开始。", Vector2(18, 269), Vector2(604, 20), 11)
	_status.add_theme_color_override("font_color", Color("d8c796"))
	_fallback = _label("Fallback", "", Vector2(18, 250), Vector2(320, 17), 10)
	_fallback.add_theme_color_override("font_color", Color("ffd58a"))

	_action_button = _button("Action", "按住：御风诀", Vector2(18, 302), Vector2(140, 38))
	_action_button.button_down.connect(_action_down)
	_action_button.button_up.connect(_action_up)
	_near_button = _button("NearTarget", "近处目标", Vector2(164, 302), Vector2(100, 38))
	_near_button.pressed.connect(_fire_near)
	_far_button = _button("FarTarget", "远处目标", Vector2(270, 302), Vector2(100, 38))
	_far_button.pressed.connect(_fire_far)
	_sound_button = _button("Sound", "声景：开", Vector2(376, 302), Vector2(92, 38))
	_sound_button.pressed.connect(_toggle_sound)
	_next_button = _button("Next", "继续", Vector2(474, 302), Vector2(148, 38))
	_next_button.pressed.connect(_advance)

	_wind_sound = AudioStreamPlayer.new()
	_wind_sound.name = "ProceduralWindSound"
	_wind_sound.process_mode = Node.PROCESS_MODE_ALWAYS
	_wind_sound.volume_db = -25.0
	_wind_sound.stream = _make_wind_sound(sound_sample_rate)
	_wind_sound.stream_paused = true
	add_child(_wind_sound)
	if _wind_sound.stream == null:
		_fallback.text = "山风暂不可闻，仍可继续练习。"
	_apply_paper_controls()

func _action_down() -> void:
	if state != "playing":
		return
	if _beat == 1:
		if _wind_held:
			return
		_wind_held = true
		_wind_travel_distance = 0.0
		_wind_speed = 0.0
		_detail = "风势随着按住逐渐增强；施展御风诀赶路时，法力会持续消耗。"
		interaction_requested.emit("frm.training.wind_art", "hold_started", token)
		cue_reached.emit("frm_wind_art_hold_started", token)
	elif _beat == 2 or _beat == 3:
		_perform_step()
	_refresh()
	queue_redraw()

func _action_up() -> void:
	if not _wind_held:
		return
	_wind_held = false
	_detail = "你松开手，风势便收住，行进也止住。"
	interaction_requested.emit("frm.training.wind_art", "hold_ended", token)
	cue_reached.emit("frm_wind_art_hold_ended", token)
	_refresh()
	queue_redraw()

func _perform_step() -> void:
	_step_flash = 0.45
	if _beat == 3:
		_combo_flash = 0.9
		_detail = "御风诀维持前行，罗烟步随即闪身换位；御风消耗法力，腾挪消耗体力。"
	else:
		_detail = "罗烟步一闪，身形轻跃；短距腾挪会消耗体力。"
	interaction_requested.emit("frm.training.luo_yan_step", "short_step", token)
	cue_reached.emit("frm_luo_yan_short_step", token)

func _fire_near() -> void:
	if state != "playing" or _beat != 4:
		return
	_fire_flash = 0.7
	_detail = "掌前火光一闪，近身出手可灼伤目标；本次练习只用掌前火焰。"
	interaction_requested.emit("frm.training.fireball", "near_contact_candidate", token)
	cue_reached.emit("frm_fireball_near_hand_contact", token)
	_refresh()
	queue_redraw()

func _fire_far() -> void:
	if state != "playing" or _beat != 4:
		return
	_detail = "目标太远，韩立收住掌前火光；此处不练远距发射。"
	cue_reached.emit("frm_fireball_far_target_blocked", token)
	_refresh()
	queue_redraw()

func _advance() -> void:
	if state != "playing":
		return
	if _beat >= BEATS.size() - 1:
		_wind_held = false
		_reset_camera()
		finish_stage("completed")
		_stop_sound()
		_refresh()
		return
	if _beat == 1 and _wind_held:
		_action_up()
	_beat += 1
	_transition_camera_to_beat(_beat, true)
	_detail = ""
	_refresh()
	queue_redraw()
	cue_reached.emit(str(BEATS[_beat]["cue"]), token)

func _toggle_sound() -> void:
	if state == "paused":
		return
	_muted = not _muted
	if _muted:
		_wind_sound.stream_paused = true
	elif state == "playing":
		_start_sound()
	_refresh()

func _start_sound() -> void:
	if _wind_sound.stream == null:
		return
	if not _wind_sound.playing:
		_wind_sound.play()
	_wind_sound.stream_paused = _muted

func _stop_sound() -> void:
	if is_instance_valid(_wind_sound):
		_wind_sound.stop()
		_wind_sound.stream_paused = false

func _refresh() -> void:
	if not is_instance_valid(_title):
		return
	_title.text = str(BEATS[_beat]["title"])
	_shot_label.text = "镜头 %d/5　%s" % [_beat + 1, str(BEATS[_beat]["shot"])]
	_story.text = str(BEATS[_beat]["body"])
	_status.text = "修炼条件已满足，可以开始练习。" if _eligible else "请先将长春功修至第八层，或完成此前的救治，再开始练习。"
	_detail_label.text = _detail
	_action_button.text = "按住：御风诀" if _beat == 1 else ("试用罗烟步" if _beat in [2, 3] else "当前段无需动作")
	_action_button.disabled = state != "playing" or not (_beat in [1, 2, 3])
	_near_button.visible = _beat == 4
	_far_button.visible = _beat == 4
	_near_button.disabled = state != "playing"
	_far_button.disabled = state != "playing"
	_sound_button.text = "声景：静音" if _muted else "声景：开"
	_sound_button.disabled = state == "paused" or _wind_sound.stream == null
	_next_button.disabled = state != "playing"
	_skip_button.disabled = state != "playing"
	_next_button.text = "结束演示" if _beat == BEATS.size() - 1 else "继续"

func _reset_local_progress() -> void:
	_reset_camera()
	_beat = 0
	_muted = false
	_wind_held = false
	_step_flash = 0.0
	_combo_flash = 0.0
	_fire_flash = 0.0
	_motion_time = 0.0
	_wind_travel_distance = 0.0
	_wind_speed = 0.0
	_detail = ""

func _camera_profile_for_beat(beat_index: int) -> Dictionary:
	return CAMERA_PROFILES[clampi(beat_index, 0, CAMERA_PROFILES.size() - 1)]

func _camera_source_rect_for(texture_size: Vector2, zoom: float, focus: Vector2, frame: Rect2) -> Rect2:
	if texture_size.x <= 0.0 or texture_size.y <= 0.0 or frame.size.x <= 0.0 or frame.size.y <= 0.0:
		return Rect2()
	var safe_zoom := maxf(zoom, 1.0)
	var source_size := texture_size / safe_zoom
	var focus_fraction := Vector2(
		(focus.x - frame.position.x) / frame.size.x,
		(focus.y - frame.position.y) / frame.size.y
	)
	var source_center := focus_fraction * texture_size
	var source_position := source_center - source_size * 0.5
	source_position.x = clampf(source_position.x, 0.0, texture_size.x - source_size.x)
	source_position.y = clampf(source_position.y, 0.0, texture_size.y - source_size.y)
	return Rect2(source_position, source_size)

func _camera_effective_focus(texture_size: Vector2, source_rect: Rect2, frame: Rect2) -> Vector2:
	if texture_size.x <= 0.0 or texture_size.y <= 0.0:
		return frame.get_center()
	var source_center := source_rect.position + source_rect.size * 0.5
	return frame.position + Vector2(source_center.x / texture_size.x * frame.size.x,
		source_center.y / texture_size.y * frame.size.y)

func _camera_profile_draw_rect(local_rect: Rect2, zoom: float, focus: Vector2, frame: Rect2) -> Rect2:
	var origin := frame.get_center() - focus * zoom
	return Rect2(origin + local_rect.position * zoom, local_rect.size * zoom)

func _transition_camera_to_beat(beat_index: int, animate: bool) -> void:
	_stop_camera_tween()
	if _private_valley_background == null:
		_camera_zoom = 1.0
		_camera_focus = VALLEY_PANEL.get_center()
		return
	var profile := _camera_profile_for_beat(beat_index)
	var target_zoom := float(profile["zoom"])
	var target_focus: Vector2 = profile["focus"]
	if not animate:
		_camera_zoom = target_zoom
		_camera_focus = target_focus
		return
	_camera_tween = create_tween()
	_camera_tween.set_trans(Tween.TRANS_SINE)
	_camera_tween.set_ease(Tween.EASE_IN_OUT)
	_camera_tween.set_parallel(true)
	_camera_tween.tween_property(self, "_camera_zoom", target_zoom, CAMERA_TRANSITION_SECONDS)
	_camera_tween.tween_property(self, "_camera_focus", target_focus, CAMERA_TRANSITION_SECONDS)
	_camera_tween.finished.connect(_on_camera_tween_finished)

func _on_camera_tween_finished() -> void:
	_camera_tween = null

func _stop_camera_tween() -> void:
	if _camera_tween != null and _camera_tween.is_valid():
		_camera_tween.kill()
	_camera_tween = null

func _reset_camera() -> void:
	_stop_camera_tween()
	_camera_zoom = 1.0
	_camera_focus = VALLEY_PANEL.get_center()

func _label(node_name: String, value: String, at: Vector2, dimensions: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.name = node_name
	label.position = at
	label.size = dimensions
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("f4ead4"))
	add_child(label)
	return label

func _button(node_name: String, value: String, at: Vector2, dimensions: Vector2) -> Button:
	var button := Button.new()
	button.name = node_name
	button.position = at
	button.size = dimensions
	button.text = value
	button.add_theme_font_size_override("font_size", 11)
	add_child(button)
	return button

func _make_wind_sound(sample_rate: int) -> AudioStreamWAV:
	if sample_rate < 8000 or sample_rate > 48000:
		return null
	var frame_count := sample_rate
	var pcm := PackedByteArray()
	pcm.resize(frame_count * 2)
	for frame in range(frame_count):
		var time := float(frame) / float(sample_rate)
		var swell := 0.55 + 0.45 * sin(TAU * 0.7 * time)
		var tone := sin(TAU * 196.0 * time) * 0.035 + sin(TAU * 293.66 * time) * 0.018 + sin(TAU * 392.0 * time) * 0.012
		pcm.encode_s16(frame * 2, int(clamp(tone * swell, -0.5, 0.5) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frame_count
	stream.data = pcm
	return stream

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("142128"))
	_draw_valley()
	var copy_panel := Rect2(338, 56, 288, 206)
	if InkUi.enabled() and not _paper_high_contrast:
		draw_style_box(InkUi.panel(), copy_panel)
	else:
		draw_rect(copy_panel, Color("202c2d"))
		draw_rect(copy_panel, Color("c4b68d"), false, 1.0)

func _draw_valley() -> void:
	var panel := VALLEY_PANEL
	if _private_valley_background != null:
		var background_size := Vector2(_private_valley_background.get_size())
		var source_rect := _camera_source_rect_for(background_size, _camera_zoom, _camera_focus, panel)
		draw_texture_rect_region(_private_valley_background, panel, source_rect, Color.WHITE, false, true)
		# Keep the cue label legible over the brighter source sky.
		draw_rect(Rect2(18, 56, 306, 22), Color("142128", 0.58))
	else:
		# Original authored geometry remains the safe fallback.
		draw_rect(panel, Color("394b50"))
		draw_rect(Rect2(18, 105, 306, 62), Color("7a8170", 0.24))
		draw_circle(Vector2(274, 91), 13.0, Color("e4cc91", 0.54))
		draw_colored_polygon(PackedVector2Array([
		Vector2(18, 168), Vector2(80, 91), Vector2(143, 166), Vector2(207, 82), Vector2(324, 175), Vector2(324, 244), Vector2(18, 244)
		]), Color("53645a"))
		draw_colored_polygon(PackedVector2Array([
		Vector2(18, 194), Vector2(104, 133), Vector2(170, 196), Vector2(243, 121), Vector2(324, 202), Vector2(324, 244), Vector2(18, 244)
		]), Color("69745b"))
		var mist_shift := sin(_motion_time * 0.24) * 12.0
		draw_colored_polygon(PackedVector2Array([
		Vector2(22 + mist_shift, 170), Vector2(79 + mist_shift, 164), Vector2(132 + mist_shift, 171),
		Vector2(177 + mist_shift, 166), Vector2(233 + mist_shift, 173), Vector2(319, 168),
		Vector2(319, 179), Vector2(233 + mist_shift, 183), Vector2(172 + mist_shift, 177),
		Vector2(116 + mist_shift, 184), Vector2(62 + mist_shift, 178), Vector2(22, 184)
		]), Color("d5d4bf", 0.19))
		draw_rect(Rect2(18, 213, 306, 31), Color("6e624c"))
		for x in range(28, 320, 23):
			draw_line(Vector2(x, 213), Vector2(x + 14, 206 + sin(float(x)) * 5.0), Color("b6a477", 0.62), 1.0)
	var character_x := _wind_character_x()
	if _beat == 3 and _combo_flash > 0.0:
		var progress := clampf(1.0 - _combo_flash / 0.9, 0.0, 1.0)
		var eased := progress * progress * (3.0 - 2.0 * progress)
		character_x = lerpf(151.0, 191.0, eased)
	var character_y := 196.0 - (10.0 if _step_flash > 0.0 else 0.0)
	var wind_speed_ratio := clampf(_wind_speed / 108.0, 0.0, 1.0) if _wind_held else 0.0
	var camera_active := _private_valley_background != null
	if camera_active:
		var background_size := Vector2(_private_valley_background.get_size())
		var source_rect := _camera_source_rect_for(background_size, _camera_zoom, _camera_focus, panel)
		var effective_focus := _camera_effective_focus(background_size, source_rect, panel)
		draw_set_transform(panel.get_center() - effective_focus * _camera_zoom, 0.0, Vector2.ONE * _camera_zoom)
	if _beat == 3:
		_draw_combo_route(_combo_flash > 0.0)
		_draw_wind_ribbons(Vector2(157, 182), _combo_flash > 0.0)
		if _combo_flash > 0.0:
			_draw_character_ghost(Vector2(151, 196))
	elif _beat == 1 or _wind_held:
		_draw_wind_ribbons(Vector2(character_x + 3.0, character_y - 12.0), _wind_held)
	if _wind_held:
		_draw_wind_travel(character_x, character_y, wind_speed_ratio)
	if _private_static_player_is_visible():
		# Native 40x50, aligned to the existing procedural foot at at.y + 25.
		draw_texture(_private_static_player, Vector2(character_x - 20.0, character_y - 24.0))
	else:
		_draw_character(Vector2(character_x, character_y), _wind_held, wind_speed_ratio)
	# The transparent producer layer augments only an active wind cue. Keep the
	# original drawn ribbons as the gameplay-safe fallback and motion reference.
	if _private_wind_strip != null and state == "playing" and (_wind_held or (_beat == 3 and _combo_flash > 0.0)):
		if camera_active:
			var strip_size := Vector2(_private_wind_strip.get_size())
			var strip_source := _camera_source_rect_for(strip_size, _camera_zoom, _camera_focus, panel)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_texture_rect_region(_private_wind_strip, panel, strip_source, Color.WHITE, false, true)
			var background_size := Vector2(_private_valley_background.get_size())
			var source_rect := _camera_source_rect_for(background_size, _camera_zoom, _camera_focus, panel)
			var effective_focus := _camera_effective_focus(background_size, source_rect, panel)
			draw_set_transform(panel.get_center() - effective_focus * _camera_zoom, 0.0, Vector2.ONE * _camera_zoom)
		else:
			draw_texture(_private_wind_strip, panel.position)
	if _step_flash > 0.0:
		var step_origin := Vector2(character_x - 14.0, 190.0)
		draw_line(step_origin, step_origin + Vector2(-34, 6), Color("e4d4a3", 0.72), 2.0)
		draw_line(step_origin + Vector2(-5, 9), step_origin + Vector2(-31, 15), Color("c9dfd2", 0.52), 1.5)
	if _beat == 4:
		_draw_target(Vector2(219, 195), _fire_flash > 0.0)
		_draw_target(Vector2(294, 195), false)
		draw_line(Vector2(188, 188), Vector2(207, 188), Color("e2bd7c", 0.66), 1.0)
		draw_line(Vector2(235, 188), Vector2(277, 188), Color("a9b5af", 0.5), 1.0)
	else:
		_draw_target(Vector2(269, 195), false)
	if _beat == 4 and _fire_flash > 0.0:
		draw_circle(Vector2(201, 185), 10.0 + sin(_motion_time * 20.0) * 1.5, Color("ffba58", 0.24))
		draw_circle(Vector2(201, 185), 6.0, Color("ffba58", 0.9))
		draw_circle(Vector2(201, 185), 2.5, Color("fff0b0"))
	if camera_active:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_rect(panel, Color("d5c8aa"), false, 2.0)

func _draw_wind_ribbons(center: Vector2, energized: bool) -> void:
	var strength := 0.52 if energized else 0.28
	for strand in range(3):
		var sway := sin(_motion_time * 3.0 + float(strand)) * 4.0
		draw_arc(center + Vector2(-10.0, float(strand) * 3.0),
			30.0 + float(strand) * 9.0 + sway, 3.5, 5.95, 24,
			Color("bce4dc", strength - float(strand) * 0.09), 1.7)
	draw_line(center + Vector2(-56, 10), center + Vector2(-28, 5), Color("c3e4d8", strength * 0.65), 1.2)
	draw_line(center + Vector2(-61, 18), center + Vector2(-37, 14), Color("c3e4d8", strength * 0.48), 1.0)

func _draw_combo_route(energized: bool) -> void:
	var tint := Color("e5d2a2", 0.78) if energized else Color("c4d1b8", 0.42)
	draw_line(Vector2(112, 219), Vector2(208, 219), tint, 2.0 if energized else 1.0)
	draw_line(Vector2(208, 219), Vector2(198, 214), tint, 2.0 if energized else 1.0)
	draw_line(Vector2(208, 219), Vector2(198, 224), tint, 2.0 if energized else 1.0)
	draw_circle(Vector2(112, 219), 3.0, Color("bce4dc", 0.8))
	draw_circle(Vector2(208, 219), 3.0, Color("e8c77f", 0.9 if energized else 0.56))

func _draw_character_ghost(at: Vector2) -> void:
	draw_circle(at + Vector2(0, -29), 7.0, Color("c9ddcf", 0.28))
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(-10, -21), at + Vector2(10, -21), at + Vector2(15, 9), at + Vector2(-15, 9)
	]), Color("b8d2c6", 0.2))
	draw_line(at + Vector2(-7, 8), at + Vector2(-11, 25), Color("d6ded0", 0.22), 3.0)
	draw_line(at + Vector2(7, 8), at + Vector2(12, 25), Color("d6ded0", 0.22), 3.0)

func _wind_character_x() -> float:
	if _beat != 1:
		return 163.0
	return 163.0 + minf(_wind_travel_distance, 180.0) * 0.4

func _draw_wind_travel(character_x: float, character_y: float, speed_ratio: float) -> void:
	# Wind streaks stream behind Han while he advances along the valley path.
	for streak in range(6):
		var phase := fposmod(_motion_time * (74.0 + speed_ratio * 100.0) + float(streak) * 43.0, 145.0)
		var end_x := character_x - 8.0 - phase
		var length := 17.0 + speed_ratio * 19.0 + float(streak % 3) * 5.0
		var y := 126.0 + float(streak) * 15.0 + sin(_motion_time * 3.2 + float(streak)) * 2.0
		if end_x > 24.0:
			draw_line(Vector2(end_x, y), Vector2(maxf(23.0, end_x - length), y - 2.0),
				Color("c8e5d9", 0.3 + speed_ratio * 0.28), 1.0 + speed_ratio)
	var ground_tail := 17.0 + speed_ratio * 22.0
	draw_line(Vector2(character_x - 4.0, character_y + 11.0),
		Vector2(character_x - ground_tail, character_y + 14.0), Color("e1d2a9", 0.68), 2.0)
	draw_line(Vector2(character_x - 6.0, character_y + 17.0),
		Vector2(character_x - ground_tail - 8.0, character_y + 20.0), Color("c8dfd2", 0.46), 1.5)

func _draw_character(at: Vector2, running: bool = false, speed_ratio: float = 0.0) -> void:
	var stride := sin(_motion_time * (7.0 + speed_ratio * 6.0)) * 5.0 * speed_ratio if running else 0.0
	var lean := speed_ratio * 4.0
	draw_circle(at + Vector2(-lean * 0.35, -29), 7.0, Color("d2b193"))
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(-10, -21), at + Vector2(10.0 - lean, -21), at + Vector2(15, 9), at + Vector2(-15, 9)
	]), Color("46515c"))
	draw_line(at + Vector2(-8, -16), at + Vector2(0, -5), Color("b6a47b"), 1.3)
	draw_line(at + Vector2(0, -5), at + Vector2(8, -16), Color("b6a47b"), 1.3)
	draw_line(at + Vector2(-13, 1), at + Vector2(13, 1), Color("d1b77f"), 2.0)
	if running:
		# Opposed leg phases and a trailing sleeve make the forward motion readable at a glance.
		draw_line(at + Vector2(-7, 8), at + Vector2(-11.0 - stride, 25), Color("292a30"), 3.0)
		draw_line(at + Vector2(7, 8), at + Vector2(12.0 + stride, 25), Color("292a30"), 3.0)
		draw_line(at + Vector2(-9, -13), at + Vector2(-21.0 - speed_ratio * 8.0, -6), Color("cfb78e"), 2.0)
		draw_line(at + Vector2(-10, -10), at + Vector2(-25.0 - speed_ratio * 11.0, -7), Color("bce4dc", 0.78), 1.5)
	else:
		draw_line(at + Vector2(-7, 8), at + Vector2(-11, 25), Color("292a30"), 3.0)
		draw_line(at + Vector2(7, 8), at + Vector2(12, 25), Color("292a30"), 3.0)
		var hand_offset := Vector2(25, -16) if _beat in [2, 3, 4] else Vector2(21, -6)
		draw_line(at + Vector2(10, -10), at + hand_offset, Color("cfb78e"), 2.5)
		draw_circle(at + hand_offset, 2.0, Color("e3cba0"))

func _draw_target(at: Vector2, lit: bool) -> void:
	var robe := Color("ffd17b") if lit else Color("9b7665")
	if _private_valley_background != null:
		# The far target overlaps WT01's lower-right stones; keep its practice silhouette readable.
		draw_colored_polygon(PackedVector2Array([
			at + Vector2(-17, 22), at + Vector2(-10, 18), at + Vector2(10, 18),
			at + Vector2(17, 22), at + Vector2(10, 27), at + Vector2(-10, 27)
		]), Color("182626", 0.52))
		draw_circle(at + Vector2(0, -23), 8.0, Color("22302d", 0.8))
		draw_colored_polygon(PackedVector2Array([
			at + Vector2(-12, -18), at + Vector2(12, -18), at + Vector2(16, 13), at + Vector2(-16, 13)
		]), Color("22302d", 0.8))
	draw_circle(at + Vector2(0, -23), 6.0, Color("c6a48b"))
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(-10, -16), at + Vector2(10, -16), at + Vector2(13, 12), at + Vector2(-13, 12)
	]), robe)
	draw_line(at + Vector2(-5, 12), at + Vector2(-8, 25), Color("333033"), 3.0)
	draw_line(at + Vector2(5, 12), at + Vector2(8, 25), Color("333033"), 3.0)
	draw_circle(Vector2(209, 220), 3.0, Color("d9d2be"))
	draw_line(Vector2(212, 218), Vector2(249, 215), Color("d9d2be", 0.8), 1.0)
