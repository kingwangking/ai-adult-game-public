class_name FRMCaixiaRaidStage
extends NPSStage
## Integrated code-drawn performance for BOOK-FRM CH0076-CH0095.
## It owns local presentation/input only: no Host, Canon, NPC, reward or Save writes.

const EVENT_ID := "frm_event_caixia_raid"
const MAP_ID := "u3_frm_map_caixia_gate_cliff"
const CUE_DATA_PATH := "res://content/narrative/frm_caixia_raid_cues.json"
const CUE_AUDIO := preload("res://scripts/nps/stages/frm_caixia_cue_audio.gd")
const PRIVATE_ART_TRIAL_LOADER := preload("res://scripts/frm/reuse/frm_private_art_trial_loader.gd")
const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")
const CR06B_ART_TRIAL_ENV := "FRM_NPS_CAIXIA_CR06B_ART_TRIAL"
const CR06B_ART_TRIAL_PATH := "internal_art/nps-caixia-cr06b-viewport-dot01/cr06b_death_contract_1024x576_v01.png"
const CR06B_ART_TRIAL_SHA256 := "2df9c2041cd1e816cbbb792bd068c9cae38f06aac1a996a57a3a4a75b65217f3"
const CR06B_ART_TRIAL_SIZE := Vector2i(1024, 576)
const CR07B_ART_TRIAL_ENV := "FRM_NPS_CAIXIA_CR07B_ART_TRIAL"
const CR07B_ART_TRIAL_PATH := "internal_art/nps-caixia-cr07b-viewport-dot01/cr07b_gold_shield_1024x576_v01.png"
const CR07B_ART_TRIAL_SHA256 := "54b939fc0fd182a6d7baa7b6a01cbc572923391461b7e000f74a17cb4a42a34e"
const CR07B_ART_TRIAL_SIZE := Vector2i(1024, 576)
const SUBTITLE_ANIMATION_LENGTH := 0.18

class TimingLaneOverlay extends Node2D:
	var track_rect := Rect2()
	var window_rect := Rect2()
	var center_x := 0.0
	var timing_x := 0.0
	var hit := false
	var high_contrast := false

	func update_lane(show_lane: bool, track: Rect2, accepted_window: Rect2, phase_x: float, target_x: float, is_hit: bool, use_high_contrast: bool) -> void:
		visible = show_lane
		if not show_lane:
			return
		track_rect = track
		window_rect = accepted_window
		timing_x = phase_x
		center_x = target_x
		hit = is_hit
		high_contrast = use_high_contrast
		queue_redraw()

	func _draw() -> void:
		if not visible:
			return
		draw_rect(Rect2(Vector2(18, 214), Vector2(340, 40)), Color(0.0, 0.0, 0.0, 0.58))
		var track_y := track_rect.position.y + track_rect.size.y * 0.5
		var window_color := Color.WHITE if high_contrast else Color("e4c56c")
		var marker_color := Color("90f0c0") if hit else Color("fff4db")
		draw_rect(track_rect, Color("777777") if high_contrast else Color("344039"))
		draw_rect(window_rect, window_color)
		var start_x := window_rect.position.x
		var end_x := window_rect.end.x
		draw_line(Vector2(start_x, track_y - 7.0), Vector2(start_x, track_y + 7.0), Color.BLACK if high_contrast else Color("f5e5b5"), 1.5)
		draw_line(Vector2(end_x, track_y - 7.0), Vector2(end_x, track_y + 7.0), Color.BLACK if high_contrast else Color("f5e5b5"), 1.5)
		draw_line(Vector2(center_x, track_y - 8.0), Vector2(center_x, track_y + 8.0), Color.BLACK if high_contrast else Color("fff0bd"), 1.0)
		draw_circle(Vector2(timing_x, track_y), 8.0, Color(marker_color, 0.24))
		draw_circle(Vector2(timing_x, track_y), 4.5, marker_color)
		draw_string(ThemeDB.fallback_font, Vector2(track_rect.position.x, track_y + 20.0), "等待", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("d8d4c8"))
		draw_string(ThemeDB.fallback_font, Vector2(start_x, track_y + 20.0), "命中区", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE if high_contrast else Color("e4c56c"))
		draw_string(ThemeDB.fallback_font, Vector2(track_rect.end.x - 57.0, track_y + 20.0), "按下操作", HORIZONTAL_ALIGNMENT_RIGHT, -1, 10, Color("d8d4c8"))

@export var cue_data_path: String = CUE_DATA_PATH
@export_range(0, 48000, 100) var sound_sample_rate: int = 22000

const FALLBACK_EVENT := {
	"event_id": EVENT_ID,
	"map_id": MAP_ID,
	"source_chapters": [
		"CH0076", "CH0077", "CH0078", "CH0079", "CH0080", "CH0081", "CH0082",
		"CH0083", "CH0084", "CH0085", "CH0086", "CH0087", "CH0088", "CH0089",
		"CH0090", "CH0091", "CH0092", "CH0093", "CH0094", "CH0095"
	],
	"beats": [
		{"beat_id":"frm_caixia_night_alarm", "cue_id":"frm_caixia_warning_sound_and_firelight", "source_chapters":["CH0076"], "title":"CH0076｜警声与火光", "body":"尖锐警哨划破夜谷，梆声、钟声与呼喊随之响起。韩立登高，只见山上火光与混乱人影。", "detail":"先听清警声，再查看山上火光。厉飞雨尚未带回谈判队的消息。", "visual":"night_alarm", "operation":"recon"},
		{"beat_id":"frm_caixia_li_testimony_and_route", "cue_id":"frm_caixia_li_report_to_li_house", "source_chapters":["CH0077","CH0080"], "title":"CH0077–CH0080｜听取回报，赶往李宅", "body":"厉飞雨讲述谈判队遭连珠弩伏击、分散突围及途中听闻。韩立决定先去李宅会合。", "detail":"听完厉飞雨的回报，选一条取景路线，向李宅推进三步。", "visual":"route_choice", "operation":"route"},
		{"beat_id":"frm_caixia_forest_capture", "cue_id":"frm_caixia_quhun_captures_blue_officer", "source_chapters":["CH0078","CH0079"], "title":"CH0078–CH0079｜林边伏击", "body":"谷口脚步逼近。韩立止住厉飞雨，命曲魂活捉蓝衣执法，其余来敌被杀。联军动向随后由厉飞雨转述。", "detail":"脚步声正在逼近。等光点进入亮区，再按下操作，跟上林边伏击的节拍。", "visual":"forest_approach", "operation":"timing"},
		{"beat_id":"frm_caixia_peak_disguise", "cue_id":"frm_caixia_disguised_peak_entry", "source_chapters":["CH0080","CH0084"], "title":"CH0080–CH0084｜混入落日峰", "body":"得知李长老与张袖儿已上峰，韩立、厉飞雨换断水门衣混入；曲魂留山下。", "detail":"曲魂留在山下。选好观察角度，跟随换装后的两人混入峰上。", "visual":"peak_disguise", "operation":"movement"},
		{"beat_id":"frm_caixia_peak_trap_demo", "cue_id":"frm_caixia_small_hall_trap_demonstration", "source_chapters":["CH0083","CH0084"], "title":"CH0083–CH0084｜山腹机关示警", "body":"王绝楚称落日峰设有机关。二号机关启动，地面震动，小石殿塌陷成坑。", "detail":"王绝楚以整峰机关相威胁；眼前实际塌陷的，只有一座小石殿。", "visual":"small_hall_collapse", "operation":"trap_timing"},
		{"beat_id":"frm_caixia_death_contract", "cue_id":"frm_caixia_fifty_each_death_contract", "source_chapters":["CH0085","CH0086","CH0087"], "title":"CH0085–CH0087｜死契血斗", "body":"双方签下死契，各出五十人混战；仅一方全灭，另一方才能离场。厉飞雨与韩立先后决定参战。", "detail":"分别核对两边名册，双方各五十人。一方全灭，另一方才能离场。", "visual":"death_contract", "operation":"roster"},
		{"beat_id":"frm_caixia_gold_shield", "cue_id":"frm_caixia_yellow_talisman_shield", "source_chapters":["CH0088","CH0089","CH0090"], "title":"CH0088–CH0090｜金色护罩", "body":"黄符化作金罩。天眼只能看出金光上人法力较弱；师叔重击后，凹陷很快复原。", "detail":"等光点进入亮区，跟上三次重击。金罩虽会凹陷，却随即复原。", "visual":"gold_shield", "operation":"shield_timing"},
		{"beat_id":"frm_caixia_gray_talisman", "cue_id":"frm_caixia_gray_sword_talisman_captured", "source_chapters":["CH0090","CH0091","CH0092"], "title":"CH0090–CH0092｜夺下灰色符箓", "body":"灰芒击杀一位师叔；另两位出战，儒生身亡、灰衣剑客重伤。韩立以驱物术截下灰芒，认出小剑符箓。", "detail":"盯住灰芒回旋，等光点进入亮区，随韩立对准那张小剑符。", "visual":"gray_talisman", "operation":"talisman_timing"},
		{"beat_id":"frm_caixia_fixed_victory", "cue_id":"frm_caixia_goldlight_and_jia_defeated", "source_chapters":["CH0093","CH0094"], "title":"CH0093–CH0094｜七玄门胜局", "body":"韩立以火弹击杀金光上人，又以身法击杀贾天龙，七玄门获胜。", "detail":"先跟上撤罩后的火光，再跟上连弩之后的身法，完成两次节拍。", "visual":"fixed_victory", "operation":"final_timing"},
		{"beat_id":"frm_caixia_withdrawal", "cue_id":"frm_caixia_retreat_and_false_rumor", "source_chapters":["CH0095"], "title":"CH0095｜离峰与流言", "body":"联军撤离，韩立下峰找到曲魂，五日后回神手谷。其后流传他遭天雷击死的讹言。", "detail":"核对亲历的战况与坊间流言：韩立已活着回到神手谷，天雷死讯只是讹传。", "visual":"retreat_rumor", "operation":"rumor_check"}
	]
}

const TIMING_CENTER := 0.54
const TIMING_WINDOW := 0.13
const TIMING_TRACK_START := 23.0
const TIMING_TRACK_LENGTH := 326.0
const TIMING_TRACK_Y := 228.0
const ROUTE_STEPS_REQUIRED := 3
const ROSTER_PER_SIDE := 50
const ROSTER_STEP := 10
const SHIELD_TIMED_HITS_REQUIRED := 3
const FINAL_TIMING_HITS_REQUIRED := 2
const FIRELINE_FOCUS_SECONDS := 0.42
const FIRELINE_FOCUS_SIZE_FRACTION := Vector2(0.46, 0.52)
const FIRELINE_FOCUS_CENTER_FRACTION := Vector2(0.82, 0.75)

var _event_data: Dictionary = {}
var _beats: Array = []
var _beat := 0
var _timing_phase := 0.0
var _route := ""
var _route_steps := 0
var _heard_warning := false
var _seen_firelight := false
var _checked_battle_fact := false
var _checked_rumor := false
var _operation_done := false
var _inspection_index := 0
var _detail_text := ""
var _left_roster_count := 0
var _right_roster_count := 0
var _shield_timed_hits := 0
var _final_timing_hits := 0
var _muted := false
var _using_fallback_data := false
var _sound_unavailable := false
var _cue_sound_unavailable := false
var _paper_enabled := false
var _paper_high_contrast := false
var _motion_time := 0.0
var _tremor := 0.0
var _current_subtitle := ""
var _caption_cue_id := ""
var _caption_motion_paused := false
var _cue_audio_cache: Dictionary = {}
var _fireline_focus_active := false
var _fireline_focus_elapsed := 0.0
var _fireline_focus_start_position := Vector2.ZERO
var _fireline_focus_start_size := Vector2.ZERO
var _fireline_focus_target_position := Vector2.ZERO
var _fireline_focus_target_size := Vector2.ZERO
var _fireline_overlay: Node2D

var _title: Label
var _source: Label
var _reading_panel: ColorRect
var _story: Label
var _detail: Label
var _status: Label
var _sound_fallback: Label
var _inspect_button: Button
var _action_button: Button
var _choice_a: Button
var _choice_b: Button
var _advance_button: Button
var _sound_button: Button
var _skip_button: Button
var _sound: AudioStreamPlayer
var _cue_sound: AudioStreamPlayer
var _caption_motion: AnimationPlayer
var _timing_lane_overlay: TimingLaneOverlay
@onready var _cinematic: FRMCinematicArt = $CinematicArt

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_paper_enabled = InkUi.enabled()
	_event_data = FALLBACK_EVENT.duplicate(true)
	_beats = (_event_data.get("beats", []) as Array).duplicate(true)
	_build_timing_lane_overlay()
	_build_ui()
	var initial_scale := Globals.user_prefs.ui_text_scale if Globals.user_prefs != null else 1.0
	var initial_high_contrast := Globals.user_prefs.high_contrast_ui if Globals.user_prefs != null else false
	apply_accessibility_preferences(initial_scale, initial_high_contrast)
	_build_fireline_overlay()
	_load_private_stills()
	_reset_fireline_focus()
	cue_reached.connect(_play_cue_accent)
	_refresh()
	queue_redraw()

func _load_private_stills(root_override: String = "") -> void:
	_cinematic.trial_frames.erase("death_contract")
	_cinematic.trial_frames.erase("gold_shield")
	var candidate_root_override := root_override
	if candidate_root_override.is_empty() and OS.has_feature("editor"):
		# Keep these private authoring-only images outside Godot's export resource table.
		candidate_root_override = ProjectSettings.globalize_path("res://")
	if OS.get_environment(CR06B_ART_TRIAL_ENV) == "1":
		var death_contract_texture: Texture2D = PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
			CR06B_ART_TRIAL_ENV,
			CR06B_ART_TRIAL_PATH,
			CR06B_ART_TRIAL_SHA256,
			CR06B_ART_TRIAL_SIZE,
			candidate_root_override
		)
		if death_contract_texture == null:
			print("FRM_NPS_CAIXIA_CR06B_ART_TRIAL_REJECTED fallback=existing_death_contract_atlas")
		else:
			_cinematic.trial_frames["death_contract"] = death_contract_texture
			print("FRM_NPS_CAIXIA_CR06B_ART_TRIAL_ACTIVE sha256=%s size=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % [CR06B_ART_TRIAL_SHA256, str(CR06B_ART_TRIAL_SIZE)])
	else:
		print("FRM_NPS_CAIXIA_CR06B_ART_TRIAL_DISABLED reason=explicit_internal_trial_flag_required")
	if OS.get_environment(CR07B_ART_TRIAL_ENV) == "1":
		var gold_shield_texture: Texture2D = PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
			CR07B_ART_TRIAL_ENV,
			CR07B_ART_TRIAL_PATH,
			CR07B_ART_TRIAL_SHA256,
			CR07B_ART_TRIAL_SIZE,
			candidate_root_override
		)
		if gold_shield_texture == null:
			print("FRM_NPS_CAIXIA_CR07B_ART_TRIAL_REJECTED fallback=existing_gold_shield_atlas")
		else:
			_cinematic.trial_frames["gold_shield"] = gold_shield_texture
			print("FRM_NPS_CAIXIA_CR07B_ART_TRIAL_ACTIVE sha256=%s size=%s cue=gold_shield scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % [CR07B_ART_TRIAL_SHA256, str(CR07B_ART_TRIAL_SIZE)])
	else:
		print("FRM_NPS_CAIXIA_CR07B_ART_TRIAL_DISABLED reason=explicit_internal_trial_flag_required")

func prepare(context: Dictionary, media: Resource, checkpoint: Dictionary) -> void:
	token = str(context.get("token", ""))
	if str(context.get("event_id", "")) != EVENT_ID:
		stage_failed.emit("frm_event_mismatch", token)
		return
	if context.has("map_id") and str(context.get("map_id", "")) != MAP_ID:
		stage_failed.emit("frm_map_mismatch", token)
		return
	if not _load_cue_data():
		stage_failed.emit("frm_cue_event_mismatch", token)
		return
	_reset_performance()
	super.prepare(context, media, checkpoint)
	_refresh()
	queue_redraw()

func play_stage() -> void:
	super.play_stage()
	if state != "playing":
		return
	_start_sound()
	_cinematic.set_active(true)
	_emit_current_cue()
	_refresh()
	_play_subtitle_reveal()

func pause_stage() -> void:
	super.pause_stage()
	if state == "paused":
		_cinematic.set_active(false)
		if is_instance_valid(_sound) and _sound.stream != null:
			_sound.stream_paused = true
		if is_instance_valid(_cue_sound) and _cue_sound.stream != null:
			_cue_sound.stream_paused = true
		_pause_subtitle_motion()
	_refresh()

func resume_stage() -> void:
	super.resume_stage()
	if state == "playing":
		_start_sound()
		_cinematic.set_active(true)
		if _caption_motion_paused:
			_caption_motion.play()
			_caption_motion_paused = false
	_refresh()

func finish_stage(outcome: String = "completed") -> void:
	if state not in ["playing", "paused"]:
		return
	_stop_sound()
	_stop_subtitle_motion()
	_cinematic.stop_motion()
	super.finish_stage(outcome)
	_refresh()

func skip_stage() -> void:
	_stop_sound()
	_stop_subtitle_motion()
	_cinematic.stop_motion()
	super.skip_stage()
	_refresh()

func abort_stage() -> void:
	_stop_sound()
	_stop_subtitle_motion()
	_cinematic.stop_motion()
	super.abort_stage()
	_refresh()

func cleanup_stage() -> void:
	_stop_sound()
	_stop_subtitle_motion()
	super.cleanup_stage()
	_refresh()
	_cinematic.reset_visual()
	queue_redraw()

func _process(delta: float) -> void:
	if state != "playing":
		return
	_motion_time += delta
	_timing_phase = fposmod(_timing_phase + delta * 0.72, 1.0)
	_tremor = move_toward(_tremor, 0.0, delta * 1.4)
	_update_fireline_focus(delta)
	_sync_timing_lane_overlay()
	queue_redraw()

func _load_cue_data() -> bool:
	_using_fallback_data = true
	_event_data = FALLBACK_EVENT.duplicate(true)
	_beats = (_event_data.get("beats", []) as Array).duplicate(true)
	if not FileAccess.file_exists(cue_data_path):
		return true
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(cue_data_path))
	if not parsed is Dictionary:
		return false
	if str(parsed.get("event_id", "")) != EVENT_ID or str(parsed.get("map_id", "")) != MAP_ID:
		return false
	var candidate_beats: Variant = parsed.get("beats", null)
	if not candidate_beats is Array or candidate_beats.is_empty():
		return false
	for value in candidate_beats:
		if not value is Dictionary:
			return false
		if str(value.get("beat_id", "")).is_empty() or str(value.get("cue_id", "")).is_empty():
			return false
		if str(value.get("body", "")).is_empty() or str(value.get("operation", "")).is_empty():
			return false
	_event_data = parsed.duplicate(true)
	_beats = candidate_beats.duplicate(true)
	_using_fallback_data = false
	return true

func _reset_performance() -> void:
	_beat = 0
	_timing_phase = 0.0
	_route = ""
	_route_steps = 0
	_heard_warning = false
	_seen_firelight = false
	_checked_battle_fact = false
	_checked_rumor = false
	_operation_done = false
	_inspection_index = 0
	_detail_text = ""
	_left_roster_count = 0
	_right_roster_count = 0
	_shield_timed_hits = 0
	_final_timing_hits = 0
	_muted = false
	_motion_time = 0.0
	_tremor = 0.0
	_current_subtitle = ""
	_caption_cue_id = ""
	_caption_motion_paused = false
	_reset_fireline_focus()
	_stop_subtitle_motion()
	if is_instance_valid(_sound):
		_sound.stream_paused = false
		_sound.stop()
	if is_instance_valid(_cue_sound):
		_cue_sound.stream_paused = false
		_cue_sound.stop()
	_cinematic.set_active(false)

func _current_beat() -> Dictionary:
	if _beats.is_empty() or _beat < 0 or _beat >= _beats.size():
		return {}
	return _beats[_beat] as Dictionary

func _current_operation() -> String:
	return str(_current_beat().get("operation", ""))

func _build_ui() -> void:
	# The atlas fills the Stage, so this child panel must sit above it and behind
	# the labels. The parent _draw() panel alone is covered by CinematicArt.
	_reading_panel = ColorRect.new()
	_reading_panel.name = "ReadingPanel"
	_reading_panel.position = Vector2(366, 74)
	_reading_panel.size = Vector2(258, 193)
	_reading_panel.color = Color(0.0, 0.0, 0.0, 0.96) if _high_contrast_enabled() else Color(0.055, 0.075, 0.09, 0.88)
	_reading_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_reading_panel)
	_title = _label("Title", "CH0076–CH0095｜彩霞山夜袭与落日峰血斗", Vector2(18, 10), Vector2(488, 34), 19)
	_source = _label("Source", "BOOK-FRM · 原创措辞 / 本地分层视效", Vector2(20, 40), Vector2(410, 17), 10)
	_source.add_theme_color_override("font_color", Color("c7b992"))
	_story = _label("Story", "", Vector2(374, 78), Vector2(246, 128), 15)
	_apply_caption_accessibility(_story, 14)
	_detail = _label("Detail", "", Vector2(374, 210), Vector2(246, 52), 12)
	_status = _label("Status", "准备查看战况；演出操作不改变固定战果。", Vector2(20, 276), Vector2(600, 20), 11)
	_status.add_theme_color_override("font_color", Color("d8c99e"))
	_sound_fallback = _label("SoundFallback", "", Vector2(20, 257), Vector2(600, 18), 10)
	_sound_fallback.add_theme_color_override("font_color", Color("ffd58a"))

	_inspect_button = _button("Inspect", "查看线索", Vector2(18, 310), Vector2(100, 36))
	_inspect_button.pressed.connect(_inspect)
	_action_button = _button("Action", "操作", Vector2(124, 310), Vector2(122, 36))
	_action_button.pressed.connect(_act)
	_choice_a = _button("ChoiceA", "路线甲", Vector2(252, 310), Vector2(110, 36))
	_choice_a.pressed.connect(_on_choice_a)
	_choice_b = _button("ChoiceB", "路线乙", Vector2(368, 310), Vector2(110, 36))
	_choice_b.pressed.connect(_on_choice_b)
	_advance_button = _button("Advance", "继续", Vector2(484, 310), Vector2(136, 36))
	_advance_button.pressed.connect(_advance)
	_advance_button.grab_focus()
	_sound_button = _button("Sound", "声景：开", Vector2(500, 12), Vector2(102, 28))
	_sound_button.pressed.connect(_toggle_sound)
	_skip_button = _button("Skip", "跳过本演出", Vector2(500, 43), Vector2(102, 28))
	_skip_button.pressed.connect(skip_stage)
	_build_subtitle_animation()

	_sound = AudioStreamPlayer.new()
	_sound.name = "ProceduralSound"
	_sound.process_mode = Node.PROCESS_MODE_ALWAYS
	_sound.bus = "Music"
	_sound.volume_db = -23.0
	_sound.stream = _make_soundscape(sound_sample_rate)
	_sound_unavailable = _sound.stream == null
	_sound_button.disabled = _sound_unavailable
	add_child(_sound)

	_cue_sound = AudioStreamPlayer.new()
	_cue_sound.name = "ProceduralCueAccent"
	_cue_sound.process_mode = Node.PROCESS_MODE_ALWAYS
	_cue_sound.bus = "SFX"
	_cue_sound.volume_db = -18.0
	_cue_sound.stream = CUE_AUDIO.build_accent("frm_caixia_default", sound_sample_rate)
	_cue_sound_unavailable = _cue_sound.stream == null
	add_child(_cue_sound)

func _build_timing_lane_overlay() -> void:
	_timing_lane_overlay = TimingLaneOverlay.new()
	_timing_lane_overlay.name = "TimingLaneOverlay"
	_timing_lane_overlay.position = Vector2.ZERO
	_timing_lane_overlay.visible = false
	add_child(_timing_lane_overlay)

func _sync_timing_lane_overlay() -> void:
	if not is_instance_valid(_timing_lane_overlay):
		return
	var track := Rect2(TIMING_TRACK_START, TIMING_TRACK_Y - 3.0, TIMING_TRACK_LENGTH, 6.0)
	var timing_x := TIMING_TRACK_START + _timing_phase * TIMING_TRACK_LENGTH
	var center_x := TIMING_TRACK_START + TIMING_CENTER * TIMING_TRACK_LENGTH
	_timing_lane_overlay.update_lane(
		visible and _uses_timing_lane(), track, _timing_window_rect(), timing_x, center_x,
		_timing_hit(), _high_contrast_enabled()
	)

func _label(node_name: String, content: String, at: Vector2, dimensions: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.name = node_name
	label.position = at
	label.size = dimensions
	label.text = content
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("f1e8d6"))
	add_child(label)
	return label

func _button(node_name: String, content: String, at: Vector2, dimensions: Vector2) -> Button:
	var button := Button.new()
	button.name = node_name
	button.position = at
	button.size = dimensions
	button.text = content
	button.add_theme_font_size_override("font_size", 12)
	add_child(button)
	return button

func _act() -> void:
	if state != "playing":
		return
	var cue := ""
	match _current_operation():
		"recon":
			_heard_warning = true
			_detail_text = "警哨先起，梆声、钟声随后交叠；警报来自山上。"
			cue = "frm_caixia_observe_warning_sequence"
		"route":
			if _route.is_empty() or _route_steps >= ROUTE_STEPS_REQUIRED:
				return
			_route_steps += 1
			_detail_text = "分镜推进 %d/%d：镜头沿所选取景线前进，仍汇向李长老住处；不改变韩立的会合决定。" % [_route_steps, ROUTE_STEPS_REQUIRED]
			cue = "frm_caixia_route_step_%d" % _route_steps
		"timing":
			if not _timing_input("frm_caixia_forest_signal"):
				return
		"movement":
			if _route.is_empty() or _route_steps >= ROUTE_STEPS_REQUIRED:
				return
			_route_steps += 1
			_detail_text = "行进镜头 %d/%d；韩立与厉飞雨仍在拥挤人流中，曲魂留在山下。" % [_route_steps, ROUTE_STEPS_REQUIRED]
			cue = "frm_caixia_peak_entry_step_%d" % _route_steps
		"trap_timing":
			if not _operation_done:
				if not _timing_input("frm_caixia_trap_listen"):
					return
				_operation_done = true
				_tremor = 1.0
				_detail_text = "你抓住地动的声画节奏；一座小石殿坍塌、深坑显现。没有验证整峰是否能坍塌。"
				cue = "frm_caixia_small_hall_falls"
		"roster":
			return
		"shield_timing":
			if _shield_timed_hits >= SHIELD_TIMED_HITS_REQUIRED:
				return
			if not _timing_hit():
				_detail_text = "错过护罩回弹节奏；可再试一次，剧情战果不受影响。"
				cue = "frm_caixia_shield_timing_retry"
			else:
				_shield_timed_hits += 1
				_detail_text = "记录到护罩凹陷后复原的第 %d/%d 次节奏。它仍未被击破。" % [_shield_timed_hits, SHIELD_TIMED_HITS_REQUIRED]
				cue = "frm_caixia_shield_timing_%d" % _shield_timed_hits
		"talisman_timing":
			if not _timing_hit():
				_detail_text = "灰芒已掠过镜头；等待下一次回旋再对准，不影响韩立夺符。"
				cue = "frm_caixia_talisman_timing_retry"
			else:
				_operation_done = true
				_detail_text = "镜头锁定回旋轨迹；韩立以驱物术夺下小剑符，灰衣剑客仍重伤存活。"
				cue = "frm_caixia_han_takes_talisman"
		"final_timing":
			if _final_timing_hits >= FINAL_TIMING_HITS_REQUIRED:
				return
			if not _timing_hit():
				_detail_text = "没有对上镜头节拍；再等下一轮火光与弩箭 cue。固定战果不变。"
				cue = "frm_caixia_final_timing_retry"
			else:
				_final_timing_hits += 1
				if _final_timing_hits == 1:
					_detail_text = "镜头跟上撤罩后的火光；金光上人按原文结果被韩立击杀。"
					cue = "frm_caixia_goldlight_falls"
				else:
					_detail_text = "镜头跟上连弩之后的身法；贾天龙按原文结果被韩立击杀，七玄门获胜。"
					cue = "frm_caixia_jia_falls"
		"rumor_check":
			return
		_:
			return
	if not cue.is_empty():
		cue_reached.emit(cue, token)
	_refresh()
	queue_redraw()

func _inspect() -> void:
	if state != "playing":
		return
	var cue := ""
	match _current_operation():
		"recon":
			_seen_firelight = true
			_begin_fireline_focus()
			_detail_text = "火光分布在彩霞山多处；具体敌方部署仍不可见。"
			cue = "frm_caixia_observe_firelight"
		"trap_timing":
			_detail_text = "王绝楚声称机关可使落日峰坍塌；随后证明只摧毁一座小石殿。"
			cue = "frm_caixia_inspect_claim_vs_evidence"
		"roster":
			_detail_text = "死契限定一方全灭才可离场；双方各需核到五十人。"
			cue = "frm_caixia_inspect_contract"
		"rumor_check":
			_detail_text = "战场实况是联军撤离、韩立回到神手谷；天雷劈死之说是讹传。"
			cue = "frm_caixia_inspect_rumor_boundary"
		_:
			var beat := _current_beat()
			var details: Array = [str(beat.get("detail", "")), str(beat.get("body", ""))]
			_detail_text = details[_inspection_index % details.size()]
			_inspection_index += 1
			cue = "frm_caixia_inspect_%s_%d" % [str(beat.get("beat_id", "beat")), _inspection_index]
	if not cue.is_empty():
		cue_reached.emit(cue, token)
	_refresh()
	queue_redraw()

func _choose_route(route_id: String) -> void:
	if state != "playing" or _current_operation() not in ["route", "movement"]:
		return
	_route = route_id
	_route_steps = 0
	_operation_done = true
	if _current_operation() == "route":
		_detail_text = "取景线已选：%s。两条示意线都通向李宅，不改变韩立的会合决定。" % _route_copy(route_id)
	else:
		_detail_text = "取景线已选：%s。只改变镜头与观察先后，不改变易装混入的结果。" % _route_copy(route_id)
	cue_reached.emit("frm_caixia_route_selected_%s" % route_id, token)
	_refresh()
	queue_redraw()

func _on_choice_a() -> void:
	match _current_operation():
		"route": _choose_route("forest_edge")
		"movement": _choose_route("crowd_left")
		"roster": _on_roster_count("seven_xuan")
		"rumor_check":
			_checked_battle_fact = true
			_detail_text = "现场记录：联军撤离，韩立回到神手谷。"
			cue_reached.emit("frm_caixia_verify_battle_fact", token)
			_refresh()
		"_": pass

func _on_choice_b() -> void:
	match _current_operation():
		"route": _choose_route("ridge_line")
		"movement": _choose_route("crowd_right")
		"roster": _on_roster_count("allied")
		"rumor_check":
			_checked_rumor = true
			_detail_text = "坊间流言称韩立被天雷劈死；这与他已回神手谷的事实相反。"
			cue_reached.emit("frm_caixia_mark_false_rumor", token)
			_refresh()
		"_": pass

func _timing_input(cue_prefix: String) -> bool:
	if _timing_hit():
		_operation_done = true
		_detail_text = "节奏对齐。动作分镜向前推进；原著固定事件不受输入改变。"
		cue_reached.emit(cue_prefix + "_timed", token)
		_refresh()
		queue_redraw()
		return true
	_detail_text = "还没对准节拍。等待波形进入亮区后再试；可直接跳过演出。"
	cue_reached.emit(cue_prefix + "_retry", token)
	_refresh()
	return false

func _timing_hit() -> bool:
	return absf(_timing_phase - TIMING_CENTER) <= TIMING_WINDOW

func _uses_timing_lane() -> bool:
	return _current_operation() in ["timing", "trap_timing", "shield_timing", "talisman_timing", "final_timing"]

func _timing_window_rect() -> Rect2:
	var window_start := TIMING_TRACK_START + (TIMING_CENTER - TIMING_WINDOW) * TIMING_TRACK_LENGTH
	var window_width := TIMING_WINDOW * 2.0 * TIMING_TRACK_LENGTH
	return Rect2(window_start, TIMING_TRACK_Y - 5.0, window_width, 10.0)

func _advance() -> void:
	if state != "playing" or not _can_advance():
		return
	if _beat >= _beats.size() - 1:
		finish_stage("completed")
		return
	_beat += 1
	_timing_phase = 0.0
	_inspection_index = 0
	_detail_text = ""
	_reset_fireline_focus()
	if _current_operation() in ["route", "movement"]:
		_route = ""
		_route_steps = 0
		_operation_done = false
	if _current_operation() not in ["route", "movement", "roster", "recon"]:
		_operation_done = false
	_refresh()
	queue_redraw()
	_emit_current_cue()

func _can_advance() -> bool:
	match _current_operation():
		"recon": return _heard_warning and _seen_firelight
		"route", "movement": return not _route.is_empty() and _route_steps >= ROUTE_STEPS_REQUIRED
		"timing", "trap_timing", "talisman_timing": return _operation_done
		"roster": return _left_roster_count >= ROSTER_PER_SIDE and _right_roster_count >= ROSTER_PER_SIDE
		"shield_timing": return _shield_timed_hits >= SHIELD_TIMED_HITS_REQUIRED
		"final_timing": return _final_timing_hits >= FINAL_TIMING_HITS_REQUIRED
		"rumor_check": return _checked_battle_fact and _checked_rumor
		_: return true

func _reset_fireline_focus() -> void:
	_fireline_focus_active = false
	_fireline_focus_elapsed = 0.0
	if is_instance_valid(_fireline_overlay):
		_fireline_overlay.visible = false
		_fireline_overlay.modulate.a = 0.0
	var focus := get_node_or_null("CinematicArt/CameraRig/FocusGlow") as TextureRect
	if focus == null or not is_instance_valid(_cinematic):
		return
	focus.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	focus.position = Vector2.ZERO
	focus.size = _cinematic.size

func _begin_fireline_focus() -> void:
	var focus := get_node_or_null("CinematicArt/CameraRig/FocusGlow") as TextureRect
	if focus == null or not is_instance_valid(_cinematic):
		return
	focus.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	focus.position = Vector2.ZERO
	focus.size = _cinematic.size
	_fireline_focus_start_position = focus.position
	_fireline_focus_start_size = focus.size
	_fireline_focus_target_size = _cinematic.size * FIRELINE_FOCUS_SIZE_FRACTION
	var target_center := _cinematic.size * FIRELINE_FOCUS_CENTER_FRACTION
	_fireline_focus_target_position = target_center - _fireline_focus_target_size * Vector2(0.52, 0.48)
	_fireline_focus_elapsed = 0.0
	_fireline_focus_active = true
	if is_instance_valid(_fireline_overlay):
		_fireline_overlay.visible = true
		_fireline_overlay.modulate.a = 0.0

func _update_fireline_focus(delta: float) -> void:
	if not _fireline_focus_active:
		return
	var focus := get_node_or_null("CinematicArt/CameraRig/FocusGlow") as TextureRect
	if focus == null:
		_fireline_focus_active = false
		return
	_fireline_focus_elapsed = minf(FIRELINE_FOCUS_SECONDS, _fireline_focus_elapsed + delta)
	var progress := _fireline_focus_elapsed / FIRELINE_FOCUS_SECONDS
	var eased := progress * progress * (3.0 - 2.0 * progress)
	focus.position = _fireline_focus_start_position.lerp(_fireline_focus_target_position, eased)
	focus.size = _fireline_focus_start_size.lerp(_fireline_focus_target_size, eased)
	if is_instance_valid(_fireline_overlay):
		_fireline_overlay.modulate.a = eased * 0.88
	if progress >= 1.0:
		_fireline_focus_active = false

func _build_fireline_overlay() -> void:
	var camera_rig := get_node_or_null("CinematicArt/CameraRig") as Control
	if camera_rig == null:
		return
	_fireline_overlay = Node2D.new()
	_fireline_overlay.name = "FirelineFocusOverlay"
	_fireline_overlay.visible = false
	_fireline_overlay.modulate.a = 0.0
	camera_rig.add_child(_fireline_overlay)
	var corner_paths: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(230, 139), Vector2(230, 129), Vector2(242, 129)]),
		PackedVector2Array([Vector2(302, 129), Vector2(314, 129), Vector2(314, 140)]),
		PackedVector2Array([Vector2(230, 164), Vector2(230, 175), Vector2(242, 175)]),
		PackedVector2Array([Vector2(302, 175), Vector2(314, 175), Vector2(314, 164)])
	]
	for index in range(corner_paths.size()):
		var corner := Line2D.new()
		corner.name = "FirelineBracket%d" % index
		corner.points = corner_paths[index]
		corner.width = 1.5
		corner.default_color = Color(1.0, 0.79, 0.50, 0.92)
		_fireline_overlay.add_child(corner)
	var ridge := Line2D.new()
	ridge.name = "DistantFireline"
	ridge.points = PackedVector2Array([Vector2(238, 163), Vector2(255, 155), Vector2(276, 151), Vector2(294, 157), Vector2(307, 164)])
	ridge.width = 1.0
	ridge.default_color = Color(1.0, 0.73, 0.41, 0.62)
	_fireline_overlay.add_child(ridge)

func _on_roster_count(side: String) -> void:
	if state != "playing" or _current_operation() != "roster":
		return
	if side == "seven_xuan" and _left_roster_count < ROSTER_PER_SIDE:
		_left_roster_count = mini(_left_roster_count + ROSTER_STEP, ROSTER_PER_SIDE)
		_detail_text = "七玄门名册核对：%d/50。" % _left_roster_count
		cue_reached.emit("frm_caixia_roster_seven_xuan_%d" % _left_roster_count, token)
	elif side == "allied" and _right_roster_count < ROSTER_PER_SIDE:
		_right_roster_count = mini(_right_roster_count + ROSTER_STEP, ROSTER_PER_SIDE)
		_detail_text = "联军名册核对：%d/50。" % _right_roster_count
		cue_reached.emit("frm_caixia_roster_allied_%d" % _right_roster_count, token)
	_refresh()
	queue_redraw()

func _toggle_sound() -> void:
	if state != "playing" or (_sound_unavailable and _cue_sound_unavailable):
		return
	_muted = not _muted
	if is_instance_valid(_sound) and _sound.stream != null:
		_sound.stream_paused = _muted
	if is_instance_valid(_cue_sound) and _cue_sound.stream != null:
		_cue_sound.stream_paused = _muted
	_sound_button.text = "声景：关" if _muted else "声景：开"
	_refresh()

func _refresh() -> void:
	if _title == null or _beats.is_empty():
		return
	var beat := _current_beat()
	var presentation_visible := state not in ["detached", "completed", "skipped", "aborted", "failed"]
	visible = presentation_visible
	if not presentation_visible:
		_cinematic.reset_visual()
	else:
		_cinematic.present_cue(str(beat.get("visual", "")))
	_apply_reading_layout()
	_title.text = str(beat.get("title", "彩霞山演出"))
	_title.visible = presentation_visible
	_story.visible = presentation_visible
	_detail.visible = presentation_visible
	if presentation_visible:
		var next_subtitle := str(beat.get("body", ""))
		if next_subtitle != _current_subtitle:
			_current_subtitle = next_subtitle
			if state == "playing":
				_play_subtitle_reveal()
			else:
				_reset_subtitle_presentation()
		_story.text = next_subtitle
		var detail_copy := _detail_text if not _detail_text.is_empty() else str(beat.get("detail", ""))
		if _detail_text.is_empty() and str(beat.get("beat_id", "")) == "frm_caixia_gold_shield":
			# Keep the source fact and fixed-outcome boundary while fitting the 52px
			# reading slot; the full scene context remains in the body subtitle.
			detail_copy = "等光点进入亮区，跟上三次重击。金罩凹陷后随即复原。"
		_detail.text = detail_copy
	else:
		_current_subtitle = ""
		_story.modulate = Color.WHITE
		_story.text = ""
		_detail.text = ""
	var fallback_messages: Array[String] = []
	if _sound_unavailable and _cue_sound_unavailable:
		fallback_messages.append("静音回退；字幕与输入仍可继续。")
	elif _sound_unavailable or _cue_sound_unavailable:
		fallback_messages.append("部分声效不可用，字幕与输入仍可继续。")
	elif _using_fallback_data:
		fallback_messages.append("Cue 文件回退（内置源事实）。")
	if not _cinematic.atlas_available:
		fallback_messages.append("视效资源不可用（保留文字与分镜）。")
	var caption_cue_id := _caption_cue_id if not _caption_cue_id.is_empty() else str(beat.get("cue_id", ""))
	var audio_caption := _audio_caption(caption_cue_id)
	var mute_copy := "已静音" if _muted else "可静音"
	_sound_fallback.text = "音效字幕：%s · %s %s" % [audio_caption, mute_copy, " ".join(fallback_messages)]
	var operation := _current_operation()
	var active := state == "playing"
	_inspect_button.visible = operation in ["recon", "trap_timing", "roster", "rumor_check"]
	_inspect_button.disabled = not active
	_inspect_button.text = "看火线" if operation == "recon" else ("查威胁" if operation == "trap_timing" else ("读规则" if operation == "roster" else "辨别流言"))
	_action_button.visible = operation in ["recon", "route", "timing", "movement", "trap_timing", "shield_timing", "talisman_timing", "final_timing"]
	_action_button.disabled = not active or _action_complete()
	_action_button.text = _action_copy()
	_choice_a.visible = operation in ["route", "movement", "roster", "rumor_check"]
	_choice_b.visible = operation in ["route", "movement", "roster", "rumor_check"]
	_choice_a.disabled = not active or _choice_disabled("a")
	_choice_b.disabled = not active or _choice_disabled("b")
	_choice_a.text = _choice_copy("a")
	_choice_b.text = _choice_copy("b")
	_advance_button.disabled = not active or not _can_advance()
	_advance_button.text = "回到地图" if _beat >= _beats.size() - 1 else "继续"
	_skip_button.disabled = not active
	_sound_button.disabled = (_sound_unavailable and _cue_sound_unavailable) or state != "playing"
	_sound_button.text = "声景：关" if _muted else "声景：开"
	_status.text = _status_copy()
	_sync_timing_lane_overlay()

func _action_copy() -> String:
	match _current_operation():
		"recon": return "听警报"
		"route": return "前进 %d/%d" % [_route_steps, ROUTE_STEPS_REQUIRED]
		"timing": return "示意曲魂 · 对拍"
		"movement": return "推进镜头 %d/%d" % [_route_steps, ROUTE_STEPS_REQUIRED]
		"trap_timing": return "听震 · 对拍"
		"shield_timing": return "记录护罩节拍 · %d/%d" % [_shield_timed_hits, SHIELD_TIMED_HITS_REQUIRED]
		"talisman_timing": return "追踪灰芒 · 对拍"
		"final_timing": return "同步战斗镜头 · %d/%d" % [_final_timing_hits, FINAL_TIMING_HITS_REQUIRED]
		_: return "操作"

func _action_complete() -> bool:
	match _current_operation():
		"recon": return _heard_warning
		"route", "movement": return _route.is_empty() or _route_steps >= ROUTE_STEPS_REQUIRED
		"timing", "trap_timing", "talisman_timing": return _operation_done
		"shield_timing": return _shield_timed_hits >= SHIELD_TIMED_HITS_REQUIRED
		"final_timing": return _final_timing_hits >= FINAL_TIMING_HITS_REQUIRED
		_: return false

func _choice_disabled(which: String) -> bool:
	var operation := _current_operation()
	if operation in ["route", "movement"]:
		return not _route.is_empty()
	if operation == "roster":
		return (_left_roster_count >= ROSTER_PER_SIDE) if which == "a" else (_right_roster_count >= ROSTER_PER_SIDE)
	if operation == "rumor_check":
		return _checked_battle_fact if which == "a" else _checked_rumor
	return true

func _choice_copy(which: String) -> String:
	var operation := _current_operation()
	if operation == "route":
		return "林缘取景" if which == "a" else "高处取景"
	if operation == "movement":
		return "人流左侧" if which == "a" else "人流右侧"
	if operation == "roster":
		return "七玄门 %d/50" % _left_roster_count if which == "a" else "联军 %d/50" % _right_roster_count
	if operation == "rumor_check":
		return "核对现场" if which == "a" else "查看传言"
	return "路线甲" if which == "a" else "路线乙"

func _route_copy(route_id: String) -> String:
	match route_id:
		"forest_edge": return "林缘听声"
		"ridge_line": return "高处看火"
		"crowd_left": return "人流左侧"
		"crowd_right": return "人流右侧"
		_: return route_id

func _status_copy() -> String:
	if state == "paused":
		return "演出已暂停；继续后可从当前操作接上。"
	if state == "ready":
		return "演出已就绪，按继续开始。"
	if state == "completed":
		return "演出已完成，可以返回地图。"
	if state == "skipped":
		return "演出已跳过。"
	if state == "aborted":
		return "演出已中止。"
	if state == "failed":
		return "演出启动失败，请返回地图。"
	if state == "detached":
		return "演出尚未开始。"
	if state != "playing":
		return "演出当前不可用。"
	if _using_fallback_data:
		return "本地 Cue 文件不可用，使用内置源事实回退。"
	var operation := _current_operation()
	if operation == "recon":
		if _can_advance():
			return "警报与火光均已查看，可以继续。"
		if not _heard_warning and not _seen_firelight:
			return "先听警报，再查看远处火光。"
		if not _seen_firelight:
			return "还需查看远处火光。"
		return "还需听取警报。"
	if operation in ["route", "movement"]:
		if _route.is_empty():
			return "先选取景线，再推进镜头。"
		if _can_advance():
			return "取景线已推进 %d/%d，可以继续。" % [_route_steps, ROUTE_STEPS_REQUIRED]
		return "镜头推进 %d/%d；继续推进。" % [_route_steps, ROUTE_STEPS_REQUIRED]
	if operation in ["timing", "trap_timing", "shield_timing", "talisman_timing", "final_timing"]:
		if _can_advance():
			return "本段节奏已记录，可以继续。"
		return "等待光点进入亮区。按键只同步镜头/动作节奏，不改战斗胜负。"
	if operation == "roster":
		if _can_advance():
			return "七玄门与联军名册均为 50/50，可以继续。"
		return "名册：七玄门 %d/50，联军 %d/50。" % [_left_roster_count, _right_roster_count]
	if operation == "rumor_check":
		if _can_advance():
			return "战况与讹传均已核对，可以回到地图。"
		if not _checked_battle_fact and not _checked_rumor:
			return "核对现场战况，并查看天雷死讯的传言。"
		if not _checked_battle_fact:
			return "还需核对现场战况。"
		return "还需查看天雷死讯的传言。"
	return "可查看线索、操作分镜、暂停、静音或跳过。"

func _emit_current_cue() -> void:
	var cue := str(_current_beat().get("cue_id", ""))
	if not cue.is_empty():
		cue_reached.emit(cue, token)

func _start_sound() -> void:
	if is_instance_valid(_sound) and _sound.stream != null:
		if not _sound.playing:
			_sound.play()
		_sound.stream_paused = _muted
	if is_instance_valid(_cue_sound):
		_cue_sound.stream_paused = _muted

func _stop_sound() -> void:
	if is_instance_valid(_sound):
		_sound.stop()
		_sound.stream_paused = false
	if is_instance_valid(_cue_sound):
		_cue_sound.stop()
		_cue_sound.stream_paused = false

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
	animation.track_insert_key(position_track, 0.0, Vector2(374, 82))
	animation.track_insert_key(position_track, SUBTITLE_ANIMATION_LENGTH, Vector2(374, 78))
	var library := AnimationLibrary.new()
	var error := library.add_animation("subtitle_enter", animation)
	if error == OK:
		_caption_motion.add_animation_library("", library)

func _play_subtitle_reveal() -> void:
	if not is_instance_valid(_caption_motion) or not _caption_motion.has_animation("subtitle_enter"):
		_story.modulate = Color.WHITE
		return
	_caption_motion_paused = false
	_caption_motion.stop()
	_story.position = Vector2(_story_origin_x(), 82)
	_story.modulate = Color(1.0, 1.0, 1.0, 0.0)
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
	if is_instance_valid(_story):
		_story.position = Vector2(_story_origin_x(), 78)
		_story.modulate = Color.WHITE

func _uses_cr07b_shield_reading_layout() -> bool:
	return (
		is_instance_valid(_cinematic)
		and _cinematic.art_pack == "caixia_raid"
		and _cinematic.current_cue == "gold_shield"
		and _cinematic.trial_frames.get("gold_shield") is Texture2D
	)

func _story_origin_x() -> float:
	return 422.0 if _uses_cr07b_shield_reading_layout() else 374.0

func _apply_reading_layout() -> void:
	if not is_instance_valid(_reading_panel) or not is_instance_valid(_story) or not is_instance_valid(_detail):
		return
	var trial_layout := _uses_cr07b_shield_reading_layout()
	_reading_panel.position = Vector2(414, 74) if trial_layout else Vector2(366, 74)
	_reading_panel.size = Vector2(210, 193) if trial_layout else Vector2(258, 193)
	_story.position.x = 422.0 if trial_layout else 374.0
	_story.size.x = 198.0 if trial_layout else 246.0
	_detail.position.x = 422.0 if trial_layout else 374.0
	_detail.size.x = 198.0 if trial_layout else 246.0
	_sync_subtitle_position_track()

func _sync_subtitle_position_track() -> void:
	if not is_instance_valid(_caption_motion) or not _caption_motion.has_animation("subtitle_enter"):
		return
	var animation := _caption_motion.get_animation("subtitle_enter") as Animation
	var track := animation.find_track(NodePath("Story:position"), Animation.TYPE_VALUE)
	if track < 0:
		return
	for key_index in range(animation.track_get_key_count(track)):
		var key_position: Vector2 = animation.track_get_key_value(track, key_index)
		key_position.x = _story_origin_x()
		animation.track_set_key_value(track, key_index, key_position)

func _apply_caption_accessibility(label: Label, base_size: int) -> void:
	register_accessible_caption(label, base_size, Color("f1e8d6"))

func _high_contrast_enabled() -> bool:
	return Globals.user_prefs != null and Globals.user_prefs.high_contrast_ui

func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
	_paper_high_contrast = high_contrast
	super.apply_accessibility_preferences(text_scale, high_contrast)
	_apply_paper_controls()
	queue_redraw()

func _apply_paper_controls() -> void:
	if not _paper_enabled:
		return
	for button: Button in [_inspect_button, _action_button, _choice_a, _choice_b, _advance_button, _sound_button, _skip_button]:
		if not is_instance_valid(button):
			continue
		if not _paper_high_contrast:
			InkUi.apply_button(button, true)
		else:
			for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
				button.remove_theme_stylebox_override(style_name)
			for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
				button.remove_theme_color_override(color_name)

func _audio_caption(cue_id: String) -> String:
	match CUE_AUDIO.category_for(cue_id):
		"alarm": return "警笛与远处钟声"
		"impact": return "低沉冲击音"
		"shield": return "护罩共鸣音"
		"contract": return "低频节拍"
		"rumor": return "轻风氛围音"
		"flight": return "掠空音"
		"combat": return "交锋提示音"
		"movement": return "行进提示音"
		_: return "轻提示音"

func _play_cue_accent(cue_id: String, cue_token: String) -> void:
	if state != "playing" or cue_token != token:
		return
	_caption_cue_id = cue_id
	_refresh()
	if _muted or not is_instance_valid(_cue_sound) or _cue_sound.stream == null:
		return
	var category := CUE_AUDIO.category_for(cue_id)
	if not _cue_audio_cache.has(category):
		_cue_audio_cache[category] = CUE_AUDIO.build_accent(cue_id, sound_sample_rate)
	var accent := _cue_audio_cache.get(category) as AudioStreamWAV
	if accent == null:
		_cue_sound_unavailable = true
		_refresh()
		return
	_cue_sound_unavailable = false
	_cue_sound.stop()
	_cue_sound.stream = accent
	_cue_sound.play()

func _make_soundscape(sample_rate: int) -> AudioStreamWAV:
	if sample_rate < 8000 or sample_rate > 48000:
		return null
	var frame_count := sample_rate * 4
	var edge_frames := maxi(1, sample_rate / 10)
	var pcm := PackedByteArray()
	pcm.resize(frame_count * 2)
	var seed := 77421
	var low_noise := 0.0
	for frame in range(frame_count):
		seed = (seed * 1664525 + 1013904223) & 0x7fffffff
		var white := float(seed & 0xffff) / 32767.5 - 1.0
		low_noise = low_noise * 0.991 + white * 0.009
		var time := float(frame) / float(sample_rate)
		var alarm_pulse := 0.5 + 0.5 * sin(TAU * 0.5 * time)
		var sample_value := low_noise * 0.11 + sin(TAU * 92.5 * time) * 0.022 + sin(TAU * 137.0 * time) * 0.014
		sample_value += sin(TAU * 206.0 * time) * alarm_pulse * 0.008
		var fade := minf(1.0, minf(float(frame) / float(edge_frames), float(frame_count - frame - 1) / float(edge_frames)))
		pcm.encode_s16(frame * 2, int(clampf(sample_value * fade, -0.75, 0.75) * 32767.0))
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
	draw_rect(Rect2(Vector2.ZERO, size), Color("11171c"))
	var panel := Rect2(18, 60, 338, 192)
	if not _cinematic.atlas_available:
		draw_rect(panel, Color("232f35"))
		_draw_current_visual(panel)
	draw_rect(panel, Color("c9b991"), false, 1.5)

func _draw_current_visual(panel: Rect2) -> void:
	var x := panel.position.x
	var y := panel.position.y
	var visual := str(_current_beat().get("visual", "night_alarm"))
	match visual:
		"night_alarm": _draw_night_alarm(panel)
		"route_choice": _draw_route_board(panel, false)
		"forest_approach": _draw_forest(panel)
		"peak_disguise": _draw_route_board(panel, true)
		"small_hall_collapse": _draw_small_hall(panel)
		"death_contract": _draw_contract(panel)
		"gold_shield": _draw_shield(panel)
		"gray_talisman": _draw_talisman(panel)
		"fixed_victory": _draw_victory(panel)
		"retreat_rumor": _draw_retreat(panel)
		_:
			draw_rect(panel, Color("252d34"))
	draw_string(ThemeDB.fallback_font, Vector2(x + 12, y + panel.size.y - 10), visual, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("dbd2bd"))

func _draw_night_alarm(panel: Rect2) -> void:
	var x := panel.position.x
	var y := panel.position.y
	var width := panel.size.x
	var height := panel.size.y
	draw_rect(panel, Color("141a25"))
	draw_circle(Vector2(x + 278, y + 37), 15, Color("d5cda8", 0.72))
	draw_colored_polygon(PackedVector2Array([
		Vector2(x, y + 143), Vector2(x + 58, y + 91), Vector2(x + 111, y + 135),
		Vector2(x + 176, y + 65), Vector2(x + 238, y + 131), Vector2(x + width, y + 88),
		Vector2(x + width, y + height), Vector2(x, y + height)
	]), Color("354345"))
	for index in range(8):
		var fire_x := x + 34.0 + float(index) * 39.0
		var pulse := 0.75 + 0.25 * sin(_motion_time * 4.0 + float(index))
		draw_circle(Vector2(fire_x, y + 119.0 - float(index % 3) * 8.0), 3.0 + pulse * 2.0, Color(0.96, 0.52, 0.24, pulse))
	for index in range(3):
		var radius := 15.0 + fmod(_motion_time * 22.0 + float(index) * 9.0, 55.0)
		draw_arc(Vector2(x + 53, y + 84), radius, -0.7, 0.7, 24, Color(0.83, 0.79, 0.67, 0.28), 1.2)
	if _seen_firelight:
		var focus_alpha := 0.48 + 0.12 * sin(_motion_time * 3.2)
		var ridge_focus := PackedVector2Array([
			Vector2(x + 21, y + 139), Vector2(x + 76, y + 128), Vector2(x + 132, y + 126),
			Vector2(x + 190, y + 117), Vector2(x + 252, y + 119), Vector2(x + width - 20, y + 110)
		])
		draw_polyline(ridge_focus, Color(1.0, 0.72, 0.39, focus_alpha * 0.55), 1.4)
		for index in range(8):
			var fire_x := x + 34.0 + float(index) * 39.0
			var fire_y := y + 119.0 - float(index % 3) * 8.0
			draw_arc(Vector2(fire_x, fire_y), 8.0 + sin(_motion_time * 3.6 + float(index)) * 1.2,
				0.0, TAU, 20, Color(1.0, 0.75, 0.45, focus_alpha * 0.68), 1.1)
	# Only silhouettes and distant alarm lights are depicted; no battle details.
	draw_line(Vector2(x + 16, y + 165), Vector2(x + width - 14, y + 165), Color("a89678"), 2.0)

func _draw_route_board(panel: Rect2, peak: bool) -> void:
	var x := panel.position.x
	var y := panel.position.y
	draw_rect(panel, Color("202a31"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(x + 2, y + 185), Vector2(x + 52, y + 96), Vector2(x + 98, y + 149),
		Vector2(x + 158, y + 61), Vector2(x + 213, y + 138), Vector2(x + 334, y + 82),
		Vector2(x + 334, y + 190)
	]), Color("43534c"))
	var start := Vector2(x + 19, y + 165)
	var end := Vector2(x + 316, y + 93)
	var selected_color := Color("e4c56c") if _route in ["ridge_line", "crowd_right"] else Color("93b6a4")
	var alternate_color := Color("93b6a4") if _route in ["ridge_line", "crowd_right"] else Color("e4c56c")
	var route_a := PackedVector2Array([start, Vector2(x + 88, y + 139), Vector2(x + 168, y + 151), end])
	var route_b := PackedVector2Array([start, Vector2(x + 83, y + 104), Vector2(x + 188, y + 104), end])
	if peak:
		route_a = PackedVector2Array([start, Vector2(x + 79, y + 131), Vector2(x + 179, y + 142), end])
		route_b = PackedVector2Array([start, Vector2(x + 74, y + 112), Vector2(x + 198, y + 76), end])
	for index in range(route_a.size() - 1):
		draw_line(route_a[index], route_a[index + 1], alternate_color.darkened(0.2), 2.0)
		draw_line(route_b[index], route_b[index + 1], selected_color, 2.3)
	draw_circle(start, 5.0, Color("e3d8bb"))
	draw_circle(end, 6.0, Color("d5a15d"))
	var path := route_b if _route in ["ridge_line", "crowd_right"] else route_a
	if not _route.is_empty():
		var step_index := mini(_route_steps, path.size() - 1)
		var marker := path[step_index]
		draw_circle(marker, 7.0, Color("f5e0a0"))
		for i in range(3):
			var cursor := path[mini(i + 1, path.size() - 1)]
			draw_circle(cursor, 2.3, Color(0.94, 0.8, 0.39, 0.42))
	if peak:
		for row in range(3):
			for column in range(7):
				var crowd_x := x + 32 + column * 42 + (row % 2) * 18
				draw_circle(Vector2(crowd_x, y + 158 + row * 7), 2.2, Color("c4b9a2", 0.65))
	else:
		for index in range(6):
			draw_line(Vector2(x + 36 + index * 48, y + 174), Vector2(x + 43 + index * 48, y + 141), Color("344333"), 3.0)

func _draw_forest(panel: Rect2) -> void:
	var x := panel.position.x
	var y := panel.position.y
	draw_rect(panel, Color("131b1b"))
	for index in range(7):
		var trunk_x := x + 15 + index * 50
		draw_line(Vector2(trunk_x, y + 182), Vector2(trunk_x + 4, y + 28), Color("313e34"), 7.0)
		draw_line(Vector2(trunk_x + 3, y + 77), Vector2(trunk_x - 15, y + 60), Color("56634a"), 3.0)
		draw_line(Vector2(trunk_x + 4, y + 105), Vector2(trunk_x + 20, y + 87), Color("56634a"), 3.0)
	for index in range(6):
		var foot_x := x + 61 + fmod(_motion_time * 24.0 + index * 42.0, 245.0)
		draw_circle(Vector2(foot_x, y + 151 + (index % 2) * 10), 2.0, Color("b9ab84", 0.55))
	_draw_silhouette(Vector2(x + 164, y + 155), Color("697465"))
	draw_arc(Vector2(x + 239, y + 129), 18 + fmod(_motion_time * 11.0, 24.0), 0.0, TAU, 28, Color("d1bf82", 0.48), 1.3)
	if _operation_done:
		draw_circle(Vector2(x + 239, y + 129), 6.0, Color("d9bd7d"))

func _draw_small_hall(panel: Rect2) -> void:
	var x := panel.position.x
	var y := panel.position.y
	draw_rect(panel, Color("1d2428"))
	var offset := Vector2(sin(_motion_time * 38.0) * _tremor * 4.0, cos(_motion_time * 31.0) * _tremor * 2.0)
	var hall := Rect2(Vector2(x + 128, y + 94) + offset, Vector2(94, 68))
	if _operation_done:
		draw_colored_polygon(PackedVector2Array([
			Vector2(x + 98, y + 170), Vector2(x + 126, y + 128), Vector2(x + 144, y + 147),
			Vector2(x + 162, y + 110), Vector2(x + 180, y + 143), Vector2(x + 200, y + 122),
			Vector2(x + 238, y + 168)
		]), Color("696254"))
		var pit := PackedVector2Array()
		for index in range(28):
			var angle := TAU * float(index) / 28.0
			pit.append(Vector2(x + 174 + cos(angle) * 68.0, y + 178 + sin(angle) * 12.0))
		draw_colored_polygon(pit, Color("0b0f12"))
		draw_line(Vector2(x + 85, y + 184), Vector2(x + 265, y + 184), Color("a08d6d"), 1.2)
	else:
		draw_colored_polygon(PackedVector2Array([
			hall.position, hall.position + Vector2(47, -24), hall.position + Vector2(94, 0),
			hall.position + Vector2(94, 68), hall.position + Vector2(0, 68)
		]), Color("6c6d66"))
		draw_rect(Rect2(hall.position + Vector2(14, 28), Vector2(18, 40)), Color("32383a"))
	for index in range(5):
		draw_line(Vector2(x + 30 + index * 57, y + 28), Vector2(x + 43 + index * 57, y + 53), Color("776b54", 0.55), 1.2)

func _draw_contract(panel: Rect2) -> void:
	var x := panel.position.x
	var y := panel.position.y
	draw_rect(panel, Color("211e20"))
	draw_rect(Rect2(x + 25, y + 30, 288, 135), Color("5d3532"))
	draw_rect(Rect2(x + 25, y + 30, 288, 135), Color("c4a796"), false, 1.0)
	for side in range(2):
		var count := _left_roster_count if side == 0 else _right_roster_count
		var tint := Color("a9bdab") if side == 0 else Color("b2a3c1")
		for index in range(10):
			var at := Vector2(x + 60 + index * 23, y + 72 + side * 42)
			var lit := index < int(ceil(float(count) / 5.0))
			draw_circle(at, 5.0, tint if lit else Color("574d4a"))
	draw_line(Vector2(x + 48, y + 91), Vector2(x + 303, y + 91), Color("78645e"), 1.0)
	_draw_silhouette(Vector2(x + 52, y + 188), Color("929184"))
	_draw_silhouette(Vector2(x + 286, y + 188), Color("9c8b91"))

func _draw_shield(panel: Rect2) -> void:
	var x := panel.position.x
	var y := panel.position.y
	draw_rect(panel, Color("17191f"))
	_draw_silhouette(Vector2(x + 78, y + 172), Color("8a8277"))
	_draw_silhouette(Vector2(x + 275, y + 173), Color("8b6852"))
	var pulse := 0.5 + 0.5 * sin(_motion_time * 3.2)
	var center := Vector2(x + 205, y + 128)
	draw_arc(center, 50.0 + pulse * 2.0, 0.0, TAU, 56, Color(0.91, 0.78, 0.38, 0.8), 4.0)
	draw_arc(center, 55.0, PI + 0.16, TAU - 0.16, 44, Color(0.96, 0.85, 0.53, 0.24), 9.0)
	for index in range(_shield_timed_hits):
		var dent_angle := -0.9 + float(index) * 0.62
		var point := center + Vector2(cos(dent_angle), sin(dent_angle)) * 50.0
		draw_arc(point, 9.0, dent_angle - 0.5, dent_angle + 0.5, 15, Color("f3daa0"), 2.1)
	draw_line(Vector2(x + 107, y + 183), Vector2(x + 275, y + 183), Color("897c69", 0.5), 1.0)

func _draw_talisman(panel: Rect2) -> void:
	var x := panel.position.x
	var y := panel.position.y
	draw_rect(panel, Color("171d24"))
	_draw_silhouette(Vector2(x + 75, y + 176), Color("868c8a"))
	_draw_silhouette(Vector2(x + 270, y + 173), Color("8d7667"))
	var center := Vector2(x + 173, y + 116)
	var phase := _timing_phase * TAU
	var orbit := Vector2(cos(phase), sin(phase) * 0.58) * 83.0
	var blade := center + orbit
	for index in range(16):
		var t := float(index) / 16.0
		var trail_phase := phase - t * 0.8
		var trail := center + Vector2(cos(trail_phase), sin(trail_phase) * 0.58) * 83.0
		draw_circle(trail, 1.4 * (1.0 - t), Color(0.77, 0.82, 0.86, 0.52 * (1.0 - t)))
	draw_line(blade - Vector2(9, 0), blade + Vector2(9, 0), Color("d9e2e8"), 2.0)
	draw_rect(Rect2(blade.x - 4, blade.y - 6, 8, 12), Color("9aa6ae"))
	if _operation_done:
		draw_circle(center, 8.0, Color("e4c56c"))

func _draw_victory(panel: Rect2) -> void:
	var x := panel.position.x
	var y := panel.position.y
	draw_rect(panel, Color("191d23"))
	for index in range(6):
		var body_x := x + 36 + index * 51
		var alpha := 0.72 if index < 3 else 0.35
		_draw_silhouette(Vector2(body_x, y + 185), Color(0.64, 0.60, 0.53, alpha))
	var flare := 0.56 + 0.2 * sin(_motion_time * 2.4)
	draw_circle(Vector2(x + 172, y + 105), 27.0, Color(0.94, 0.53, 0.23, 0.10 + flare * 0.12))
	draw_circle(Vector2(x + 172, y + 105), 8.0 + flare * 5.0, Color(1.0, 0.68, 0.32, 0.34))
	draw_line(Vector2(x + 24, y + 197), Vector2(x + 313, y + 197), Color("7d766b"), 1.0)

func _draw_retreat(panel: Rect2) -> void:
	var x := panel.position.x
	var y := panel.position.y
	draw_rect(panel, Color("151b22"))
	var mountains := PackedVector2Array([
		Vector2(x, y + 159), Vector2(x + 63, y + 77), Vector2(x + 123, y + 151),
		Vector2(x + 194, y + 56), Vector2(x + 270, y + 154), Vector2(x + 338, y + 88),
		Vector2(x + 338, y + 192), Vector2(x, y + 192)
	])
	draw_colored_polygon(mountains, Color("38443f"))
	var han := Vector2(x + 174 + sin(_motion_time * 0.4) * 20.0, y + 158)
	_draw_silhouette(han, Color("b0a18a"))
	for index in range(5):
		var rumor_x := x + 43 + index * 61
		draw_arc(Vector2(rumor_x, y + 65), 10.0 + fmod(_motion_time * 7.0 + index * 9.0, 20.0), 0.1, 2.7, 20, Color(0.80, 0.72, 0.59, 0.28), 1.2)
	# The lightning rumor is shown as fading hearsay, not an actual event.
	draw_line(Vector2(x + 244, y + 37), Vector2(x + 232, y + 53), Color("897e74", 0.35), 1.5)
	draw_line(Vector2(x + 232, y + 53), Vector2(x + 242, y + 57), Color("897e74", 0.35), 1.5)

func _draw_silhouette(at: Vector2, tint: Color) -> void:
	draw_circle(at + Vector2(0, -23), 6.0, tint)
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(-10, -15), at + Vector2(9, -15), at + Vector2(13, 13),
		at + Vector2(-12, 13)
	]), tint)
	draw_line(at + Vector2(-5, 12), at + Vector2(-8, 27), tint.darkened(0.12), 3.0)
	draw_line(at + Vector2(5, 12), at + Vector2(9, 27), tint.darkened(0.12), 3.0)
