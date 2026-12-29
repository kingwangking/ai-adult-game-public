class_name FRMLiChangTreatmentStage
extends NPSStage
## Candidate local-only treatment presentation. It never writes Host state.

const EVENT_ID := "frm_event_li_chang_treatment"
const MAP_ID := "u3_frm_map_li_chang_courtyard"
const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")
const PRIVATE_ART_LOADER := preload("res://scripts/frm/frm_private_art_loader.gd")
const PRIVATE_LC05_VIEWPORT_PATH := "internal_art/nps-lichang-lc05-viewport/lc05_still_1024x576_v01.png"
const PRIVATE_LC05_VIEWPORT_SHA256 := "c22e58d5779be328c3ab4a1e59cf4958556343df42c3c01fe5b389556599eab8"
const PRIVATE_OTHER_VIEWPORT_STILLS := {
	"medicine_given": ["lc04_still_1024x576_v01.png", "30020ce1706f8e9c5478f3d881035dffc2a195b68fb2a7ae809e01add665952e"],
	"quiet_wait": ["lc06_still_1024x576_v01.png", "b3ec86ad9d6df98d5d852be99d22d03b38d5b042bacceb30d2f23225cdbde49a"]
}
const PRIVATE_STILLS := {
	"medicine_given": ["lc04_still_306x172_v01.png", "764a3a87830ba60a8976c473ae97f00ee00166778b444063ba25feb6f3953a7f"],
	"residual_toxin_found": ["lc05_still_306x172_v01.png", "4da5f70568f20808e908179a4cec076366842ac5d2afd0cd4bed74dea3f30eb2"],
	"quiet_wait": ["lc06_still_306x172_v01.png", "db244d8cb483b816c25ca12a1349f46307bf4503e5a307d64a3eb5958478c70f"]
}
const PROVENANCE := {
	"book_id": "BOOK-FRM",
	"source_chapter_ids": ["CH0070", "CH0071", "CH0072", "CH0073"],
	"canonical_timepoint": "After Han's arrival at Li Chang's residence; the selected chapters do not state an exact age here.",
	"protagonist_age_stage": "Han Li is described as a teenager; no exact age is stated in CH0070–CH0073.",
	"known_to_whom": "Han recognizes the mixed poison and chooses a treatment; Li Shi decides for her unconscious husband after hearing the stated risk.",
	"asset_rights": "local_internal_unlicensed",
	"event_registration": "integrated_in_host_catalog_no_rewards"
}

@export_range(0, 48000, 100) var sound_sample_rate: int = 22000
const SUBTITLE_ANIMATION_LENGTH := 0.18
const MEDICINE_CLOSEUP_SCALE := 1.075
const MEDICINE_CLOSEUP_SECONDS := 0.36
const MEDICINE_FOCUS_POINT := Vector2(0.76, 0.72)

const BEATS: Array[Dictionary] = [
	{
		"title": "李长老的病榻",
		"subtitle": "韩立随众人进入卧室。李长老昏迷不醒，面颈与四肢布满毒斑。",
		"cue": "patient_seen"
	},
	{
		"title": "说明风险",
		"subtitle": "韩立察看脉象、舌苔与瞳孔，辨出复合毒。救治约有一半把握，也可能危及性命。",
		"cue": "risk_explained"
	},
	{
		"title": "李氏作出决定",
		"subtitle": "李氏听清风险后，主动同意韩立施救，并愿承担后果。",
		"cue": "family_consents"
	},
	{
		"title": "温水化药",
		"subtitle": "红丸用温水化开，由李氏喂下。毒斑渐淡，李长老仍未醒来。",
		"cue": "medicine_given"
	},
	{
		"title": "余毒未尽",
		"subtitle": "初步好转后，病情停滞，余毒仍在。韩立请马、钱二位以内力相助，再以金针引毒。",
		"cue": "residual_toxin_found"
	},
	{
		"title": "门外等待",
		"subtitle": "卧室只留韩立、马门主与钱长老。门外众人静候，屋内久久无声。",
		"cue": "quiet_wait"
	},
	{
		"title": "余毒排尽",
		"subtitle": "韩立告知众人余毒已清。李长老还需休息，翌日才会醒来。",
		"cue": "treatment_confirmed"
	},
	{
		"title": "家属复查",
		"subtitle": "李氏复查时，李长老安睡、面色转好，毒斑只留浅痕。韩立留下调养药方后离去。",
		"cue": "family_rechecks_patient"
	}
]

const INSPECTION_NOTES: Array[Array] = [
	[
		"卧室外的交谈带有门派人情与试探；韩立不承诺加入任何派系。",
		"厉飞雨在众人面前装作与韩立不熟，以免暴露两人的交情。",
		"李长老仍昏迷；多色毒斑、青紫唇色与面色暗沉显示病情已重。"
	],
	[
		"韩立查看脉象、舌苔和瞳孔，判断这是多种毒性混在一起的病症。",
		"他把风险和大约一半把握说清楚；没有保证一定救回病人。",
		"李氏听清风险后，主动为昏迷的丈夫作出决定并担保。"
	],
	[
		"李氏听过风险后，亲自为昏迷的丈夫作出决定。",
		"韩立交代的办法有危险，家属在听清后仍接受尝试。",
		"赵长老质疑此法，李氏仍决定让韩立施救。"
	],
	[
		"韩立拿出红色药丸；旁人以温水化开后，由李氏喂服。",
		"首次观察到毒斑变淡、缩小，但李长老还没有醒来。",
		"毒斑略有消退，李长老仍然昏迷。"
	],
	[
		"好转停在残余毒性上，李长老仍昏迷不醒。",
		"韩立请马门主和钱长老协助；之后让其他人离开卧室。",
		"马门主与钱长老以内力相助，韩立再以金针引毒。"
	],
	[
		"门内长时间安静，门外的人等候消息。",
		"房门打开后，韩立才宣布余毒已清，并交代病人要休息到次日。"
	],
	[
		"清毒完成后，李长老仍在睡眠恢复，不是当场起身行动。",
		"余毒清除后，李长老仍在安睡休养，翌日才能醒来。"
	],
	[
		"李氏看到黑色毒血留在盆中，李长老脸上暗色已消，毒斑淡到近乎看不见。",
		"韩立留下调养药方后离开，李长老仍安睡在病榻上。"
	]
]

const ACTION_COUNTS: Array[int] = [0, 0, 0, 1, 3, 3, 0, 0]
const NEEDLE_DETAILS: Array[String] = [
	"马门主与钱长老开始协助；韩立准备金针，旁人留在门外。",
	"马门主与钱长老运功相助，韩立以金针引出余毒。",
	"马门主与钱长老以内力相助，韩立以金针引毒。"
]
const WAIT_DETAILS: Array[String] = [
	"客厅里的人安静等候，没有人听到卧室内的动静。",
	"屋外仍听不到卧室里的动静，众人继续等候。",
	"门外仍在等候消息；韩立尚未出来。"
]
const BEAT_TONE_HZ: Array[float] = [220.0, 196.0, 246.94, 293.66, 174.61, 164.81, 246.94, 293.66]
const ATMOSPHERE_BLEND_SECONDS := 0.48
## Restrained stage-local color washes distinguish the uncertain, partial response,
## the unresolved wait, and the confirmed recovery without changing the authored art.
const BEAT_ATMOSPHERE: Array[Color] = [
	Color(0.79, 0.86, 0.93, 0.045),
	Color(0.78, 0.84, 0.87, 0.055),
	Color(0.97, 0.82, 0.60, 0.045),
	Color(0.96, 0.69, 0.46, 0.060),
	Color(0.57, 0.79, 0.48, 0.085),
	Color(0.57, 0.68, 0.80, 0.075),
	Color(0.99, 0.82, 0.55, 0.055),
	Color(0.95, 0.86, 0.70, 0.040)
]

var _beat := 0
var _action_steps := 0
var _inspection_index := -1
var _muted := false
var _paper_enabled := false
var _paper_high_contrast := false
var _ui_text_scale := 1.0
var _animation_time := 0.0
var _caption_motion_paused := false
var _current_caption := ""
var _detail := ""
var _feedback_base_stream: AudioStreamWAV
var _beat_tone_cache: Dictionary = {}
var _atmosphere_overlay: ColorRect
var _atmosphere_beat := -1
var _atmosphere_from := Color.TRANSPARENT
var _atmosphere_to := Color.TRANSPARENT
var _atmosphere_elapsed := ATMOSPHERE_BLEND_SECONDS
var _camera_focus_from_scale := 1.0
var _camera_focus_target_scale := 1.0
var _camera_focus_from_pivot := Vector2.ZERO
var _camera_focus_target_pivot := Vector2.ZERO
var _camera_focus_elapsed := MEDICINE_CLOSEUP_SECONDS
var _trial_copy_backdrops: Array[ColorRect] = []

var _title: Label
var _subtitle: Label
var _handbook_title: Label
var _handbook_body: Label
var _detail_label: Label
var _status_label: Label
var _fallback_label: Label
var _action_button: Button
var _inspect_button: Button
var _sound_button: Button
var _advance_button: Button
var _ambience: AudioStreamPlayer
var _feedback: AudioStreamPlayer
var _caption_motion: AnimationPlayer
@onready var _cinematic: FRMCinematicArt = $CinematicArt

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_paper_enabled = InkUi.enabled()
	_load_private_stills()
	_build_trial_copy_backdrops()
	_build_ui()
	_apply_accessible_button_scale(_ui_text_scale)
	_apply_paper_controls()
	_build_atmosphere_overlay()
	_refresh()
	queue_redraw()

func _load_private_stills() -> void:
	if OS.get_environment("FRM_NPS_LICHANG_DOT02_TRIAL") != "1":
		return
	for cue_key in PRIVATE_STILLS:
		var entry: Array = PRIVATE_STILLS[cue_key]
		var relative_path := "internal_art/nps-lichang-dot02/" + str(entry[0])
		var path := OS.get_executable_path().get_base_dir().path_join(relative_path)
		if OS.has_feature("editor"):
			path = "res://" + relative_path
		var texture: Texture2D = PRIVATE_ART_LOADER.load_png(path, str(entry[1]), Vector2i(306, 172))
		if texture != null:
			_cinematic.trial_frames[cue_key] = texture
			print("FRM_NPS_LICHANG_DOT02_ACTIVE cue=", cue_key, " scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL")
		else:
			print("FRM_NPS_LICHANG_DOT02_REJECTED cue=", cue_key, " fallback=atlas")
	if OS.get_environment("FRM_NPS_LICHANG_LC05_VIEWPORT_TRIAL") == "1":
		var viewport_path := OS.get_executable_path().get_base_dir().path_join(PRIVATE_LC05_VIEWPORT_PATH)
		if OS.has_feature("editor"):
			viewport_path = "res://" + PRIVATE_LC05_VIEWPORT_PATH
		var viewport_texture: Texture2D = PRIVATE_ART_LOADER.load_png(viewport_path, PRIVATE_LC05_VIEWPORT_SHA256, Vector2i(1024, 576))
		if viewport_texture != null:
			_cinematic.trial_frames["residual_toxin_found"] = viewport_texture
			print("FRM_NPS_LICHANG_LC05_VIEWPORT_ACTIVE scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL")
		else:
			print("FRM_NPS_LICHANG_LC05_VIEWPORT_REJECTED fallback=lc05_306_or_atlas")
	if OS.get_environment("FRM_NPS_LICHANG_LC04_LC06_VIEWPORT_TRIAL") == "1":
		for cue_key in PRIVATE_OTHER_VIEWPORT_STILLS:
			var entry: Array = PRIVATE_OTHER_VIEWPORT_STILLS[cue_key]
			var relative_path := "internal_art/nps-lichang-lc04-lc06-viewport/" + str(entry[0])
			var path := OS.get_executable_path().get_base_dir().path_join(relative_path)
			if OS.has_feature("editor"):
				path = "res://" + relative_path
			var texture: Texture2D = PRIVATE_ART_LOADER.load_png(path, str(entry[1]), Vector2i(1024, 576))
			if texture != null:
				_cinematic.trial_frames[cue_key] = texture
				print("FRM_NPS_LICHANG_VIEWPORT_ACTIVE cue=", cue_key, " scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL")
			else:
				print("FRM_NPS_LICHANG_VIEWPORT_REJECTED cue=", cue_key, " fallback=306_or_atlas")

func _build_trial_copy_backdrops() -> void:
	for rect in [Rect2(336, 56, 292, 244), Rect2(14, 248, 316, 48), Rect2(14, 8, 210, 44)]:
		var backdrop := ColorRect.new()
		backdrop.color = Color(0.055, 0.072, 0.078, 0.62)
		backdrop.position = rect.position
		backdrop.size = rect.size
		backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
		backdrop.visible = false
		add_child(backdrop)
		_trial_copy_backdrops.append(backdrop)

func prepare(context: Dictionary, media: Resource, checkpoint: Dictionary) -> void:
	token = str(context.get("token", ""))
	if str(context.get("event_id", "")) != EVENT_ID:
		stage_failed.emit("frm_event_mismatch", token)
		return
	if context.has("map_id") and str(context.get("map_id", "")) != MAP_ID:
		stage_failed.emit("frm_map_mismatch", token)
		return
	if state == "detached":
		_reset_local_progress()
	super.prepare(context, media, checkpoint)
	_refresh()
	queue_redraw()

func play_stage() -> void:
	super.play_stage()
	if state != "playing":
		return
	if _ambience.stream != null and not _ambience.playing:
		_ambience.play()
	_ambience.stream_paused = _muted
	_cinematic.set_active(true)
	_refresh()
	_play_subtitle_reveal()
	cue_reached.emit(str(BEATS[_beat]["cue"]), token)
	_play_beat_tone(_beat)

func pause_stage() -> void:
	super.pause_stage()
	if state == "paused":
		_cinematic.set_active(false)
		_ambience.stream_paused = true
		_feedback.stream_paused = true
		if _caption_motion.is_playing():
			_caption_motion.pause()
			_caption_motion_paused = true
	_refresh()

func resume_stage() -> void:
	super.resume_stage()
	if state == "playing":
		if _ambience.stream != null and not _ambience.playing:
			_ambience.play()
		_ambience.stream_paused = _muted
		_feedback.stream_paused = _muted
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
	_reset_local_progress()
	super.cleanup_stage()
	_refresh()
	_cinematic.reset_visual()
	queue_redraw()

func _process(delta: float) -> void:
	if state != "playing":
		return
	_animation_time += delta
	_advance_atmosphere(delta)
	_advance_camera_focus(delta)
	queue_redraw()

func _sync_camera_focus_target(presentation_visible: bool) -> void:
	if not is_instance_valid(_cinematic):
		return
	var focus_requested := presentation_visible and _beat == 3
	var target_scale := MEDICINE_CLOSEUP_SCALE if focus_requested else 1.0
	var target_pivot := Vector2(_cinematic.size.x * MEDICINE_FOCUS_POINT.x,
		_cinematic.size.y * MEDICINE_FOCUS_POINT.y) if focus_requested else _cinematic.size * 0.5
	if is_equal_approx(_camera_focus_target_scale, target_scale) and _camera_focus_target_pivot.is_equal_approx(target_pivot):
		return
	_camera_focus_from_scale = _cinematic.scale.x
	_camera_focus_target_scale = target_scale
	_camera_focus_from_pivot = _cinematic.pivot_offset
	_camera_focus_target_pivot = target_pivot
	_camera_focus_elapsed = 0.0

func _advance_camera_focus(delta: float) -> void:
	if not is_instance_valid(_cinematic) or _camera_focus_elapsed >= MEDICINE_CLOSEUP_SECONDS:
		return
	_camera_focus_elapsed = minf(MEDICINE_CLOSEUP_SECONDS, _camera_focus_elapsed + delta)
	var progress := _camera_focus_elapsed / MEDICINE_CLOSEUP_SECONDS
	var eased := progress * progress * (3.0 - 2.0 * progress)
	var scale_value := lerpf(_camera_focus_from_scale, _camera_focus_target_scale, eased)
	_cinematic.scale = Vector2.ONE * scale_value
	_cinematic.pivot_offset = _camera_focus_from_pivot.lerp(_camera_focus_target_pivot, eased)

func _build_atmosphere_overlay() -> void:
	if not is_instance_valid(_cinematic):
		return
	_atmosphere_overlay = ColorRect.new()
	_atmosphere_overlay.name = "TreatmentAtmosphereTint"
	_atmosphere_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_atmosphere_overlay.color = Color.TRANSPARENT
	_atmosphere_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cinematic.add_child(_atmosphere_overlay)

func _sync_atmosphere_target(presentation_visible: bool) -> void:
	var requested_beat := _beat if presentation_visible else -1
	if requested_beat == _atmosphere_beat:
		return
	_atmosphere_from = _atmosphere_overlay.color if is_instance_valid(_atmosphere_overlay) else Color.TRANSPARENT
	_atmosphere_to = BEAT_ATMOSPHERE[requested_beat] if requested_beat >= 0 and requested_beat < BEAT_ATMOSPHERE.size() else Color.TRANSPARENT
	_atmosphere_beat = requested_beat
	_atmosphere_elapsed = 0.0

func _advance_atmosphere(delta: float) -> void:
	if not is_instance_valid(_atmosphere_overlay) or _atmosphere_elapsed >= ATMOSPHERE_BLEND_SECONDS:
		return
	_atmosphere_elapsed = minf(ATMOSPHERE_BLEND_SECONDS, _atmosphere_elapsed + delta)
	var progress := _atmosphere_elapsed / ATMOSPHERE_BLEND_SECONDS
	var eased := progress * progress * (3.0 - 2.0 * progress)
	_atmosphere_overlay.color = _atmosphere_from.lerp(_atmosphere_to, eased)

func _build_ui() -> void:
	_title = _label("Title", "李长老救治", Vector2(18, 12), Vector2(604, 38), 20)
	_subtitle = _label("Story", "", Vector2(342, 62), Vector2(280, 96), 14)
	_apply_caption_accessibility(_subtitle, 14)
	_handbook_title = _label("HandbookTitle", "诊疗手札 · 可检查", Vector2(342, 167), Vector2(280, 22), 14)
	_handbook_title.add_theme_color_override("font_color", Color("e4d3a9"))
	_handbook_body = _label("HandbookBody", "", Vector2(342, 190), Vector2(280, 61), 10)
	_detail_label = _label("Detail", "", Vector2(18, 255), Vector2(310, 43), 10)
	_status_label = _label("Status", "操作只推进本地分镜，不改疗效、人物状态或世界事实。", Vector2(342, 255), Vector2(280, 18), 10)
	_status_label.add_theme_color_override("font_color", Color("d4c49c"))
	_fallback_label = _label("SoundFallback", "", Vector2(342, 276), Vector2(280, 18), 10)
	_fallback_label.add_theme_color_override("font_color", Color("ffd58a"))

	_inspect_button = _button("Inspect", "查看手札", Vector2(18, 305), Vector2(126, 38))
	_inspect_button.pressed.connect(_inspect)
	_action_button = _button("Action", "推进演出", Vector2(152, 305), Vector2(158, 38))
	_action_button.pressed.connect(_act)
	_sound_button = _button("Sound", "声景：开", Vector2(318, 305), Vector2(112, 38))
	_sound_button.pressed.connect(_toggle_sound)
	_advance_button = _button("Advance", "继续", Vector2(486, 305), Vector2(134, 38))
	_advance_button.pressed.connect(_advance)
	_advance_button.grab_focus()
	_build_subtitle_animation()

	_ambience = AudioStreamPlayer.new()
	_ambience.name = "ProceduralSound"
	_ambience.process_mode = Node.PROCESS_MODE_ALWAYS
	_ambience.bus = "Music"
	_ambience.volume_db = -23.0
	_ambience.stream = _make_ambient(sound_sample_rate)
	add_child(_ambience)

	_feedback = AudioStreamPlayer.new()
	_feedback.name = "FeedbackSound"
	_feedback.process_mode = Node.PROCESS_MODE_ALWAYS
	_feedback.bus = "SFX"
	_feedback.volume_db = -12.0
	_feedback_base_stream = _make_feedback(sound_sample_rate)
	_feedback.stream = _feedback_base_stream
	add_child(_feedback)

	if _ambience.stream == null or _feedback.stream == null:
		_fallback_label.text = "本地声景不可用；手札、字幕与分镜仍可继续。"

func _act() -> void:
	if state != "playing":
		return
	var required := ACTION_COUNTS[_beat]
	if required <= 0 or _action_steps >= required:
		return
	_action_steps += 1
	if _beat == 3:
		_detail = "红丸起效后，毒斑略有消退，李长老仍然昏迷。"
		if _action_steps == 1:
			cue_reached.emit("observe_initial_effect", token)
	elif _beat == 4:
		_detail = NEEDLE_DETAILS[_action_steps - 1]
		cue_reached.emit("needle_sequence_%d" % _action_steps, token)
	else:
		_detail = WAIT_DETAILS[_action_steps - 1]
		cue_reached.emit("quiet_wait_%d" % _action_steps, token)
	_play_feedback()
	_refresh()
	queue_redraw()

func _inspect() -> void:
	if state != "playing":
		return
	var notes: Array = INSPECTION_NOTES[_beat]
	_inspection_index = (_inspection_index + 1) % notes.size()
	_detail = "手札已展开：%d/%d 条记录。" % [_inspection_index + 1, notes.size()]
	_handbook_body.text = str(notes[_inspection_index])
	cue_reached.emit("inspect_record_%d_%d" % [_beat, _inspection_index + 1], token)
	_play_feedback()
	_refresh()

func _toggle_sound() -> void:
	if state != "playing" or _ambience.stream == null:
		return
	_muted = not _muted
	_ambience.stream_paused = _muted
	_feedback.stream_paused = _muted
	_sound_button.text = "声景：关" if _muted else "声景：开"

func _advance() -> void:
	if state != "playing" or not _can_advance():
		return
	if _beat >= BEATS.size() - 1:
		_stop_sound()
		finish_stage("completed")
		_refresh()
		return
	_beat += 1
	_action_steps = 0
	_inspection_index = -1
	_detail = ""
	_refresh()
	queue_redraw()
	cue_reached.emit(str(BEATS[_beat]["cue"]), token)
	_play_beat_tone(_beat)

func _can_advance() -> bool:
	return _action_steps >= ACTION_COUNTS[_beat]

func _refresh() -> void:
	if _title == null:
		return
	var presentation_visible := state not in ["detached", "completed", "skipped", "aborted", "failed"]
	visible = presentation_visible
	_sync_atmosphere_target(presentation_visible)
	_sync_camera_focus_target(presentation_visible)
	if not presentation_visible:
		_cinematic.reset_visual()
	else:
		_cinematic.present_cue(str(BEATS[_beat]["cue"]))
	var show_cinematic_copy_backdrop := presentation_visible and _cinematic.visible and _cinematic.atlas_available
	for index in range(_trial_copy_backdrops.size()):
		_trial_copy_backdrops[index].visible = show_cinematic_copy_backdrop and (index != 1 or not _detail.is_empty())
	_title.text = str(BEATS[_beat]["title"])
	_subtitle.visible = presentation_visible
	if presentation_visible:
		var next_caption := str(BEATS[_beat]["subtitle"])
		if next_caption != _current_caption:
			_current_caption = next_caption
			_subtitle.text = next_caption
			if state == "playing":
				_play_subtitle_reveal()
			else:
				_reset_subtitle_presentation()
	else:
		_current_caption = ""
		_subtitle.text = ""
		_subtitle.modulate = Color.WHITE
	if _inspection_index < 0:
		_handbook_body.text = "按“查看手札”查看本幕的病情与处置记录。"
	else:
		var notes: Array = INSPECTION_NOTES[_beat]
		_handbook_body.text = str(notes[_inspection_index])
	_detail_label.text = _detail
	_action_button.visible = ACTION_COUNTS[_beat] > 0
	_action_button.disabled = state != "playing" or _action_steps >= ACTION_COUNTS[_beat]
	_action_button.text = _action_copy()
	_inspect_button.disabled = state != "playing"
	_sound_button.visible = _ambience.stream != null
	_sound_button.disabled = state != "playing" or _ambience.stream == null
	var fallback_messages: Array[String] = []
	if _ambience.stream == null or _feedback.stream == null:
		fallback_messages.append("本地声景不可用；手札、字幕与分镜仍可继续。")
	if not _cinematic.atlas_available:
		fallback_messages.append("视效资源不可用；字幕与本地分镜仍可继续。")
	_fallback_label.text = " ".join(fallback_messages)
	_fallback_label.visible = not fallback_messages.is_empty()
	_advance_button.disabled = state != "playing" or not _can_advance()
	_advance_button.text = "结束救治演出" if _beat == BEATS.size() - 1 else "继续"
	_status_label.text = _status_copy()

func _status_copy() -> String:
	if state == "paused":
		return "演出已暂停。"
	if state == "ready":
		return "准备开始救治。"
	if state == "completed":
		return "救治已结束。"
	if state == "skipped":
		return "演出已跳过。"
	if state == "aborted":
		return "演出已中止。"
	if state == "failed":
		return "演出无法开始。"
	if state != "playing":
		return "演出尚未开始。"
	match _beat:
		0:
			return "李长老仍昏迷，可继续。"
		1:
			return "已说明救治风险，可继续。"
		2:
			return "李氏已作决定，可继续。"
		3:
			return "初期观察完成；李长老仍未醒来，可继续。" if _action_steps >= ACTION_COUNTS[_beat] else "观察初期药效。"
		4:
			return "针序步骤已完成，可继续。" if _action_steps >= ACTION_COUNTS[_beat] else "针序步骤 · %d/3" % _action_steps
		5:
			return "等候结束，可继续。" if _action_steps >= ACTION_COUNTS[_beat] else "门外等候 · %d/3" % _action_steps
		6:
			return "余毒已清，李长老仍需休息。"
		7:
			return "李氏已复查，可结束救治。"
		_:
			return "演出正在进行。"

func _action_copy() -> String:
	match _beat:
		3:
			return "观察初期药效"
		4:
			return "针序步骤 · %d/3" % _action_steps
		5:
			return "继续等候 · %d/3" % _action_steps
		_:
			return "推进演出"

func _reset_local_progress() -> void:
	_beat = 0
	_action_steps = 0
	_inspection_index = -1
	_muted = false
	_animation_time = 0.0
	_atmosphere_beat = -1
	_atmosphere_from = Color.TRANSPARENT
	_atmosphere_to = Color.TRANSPARENT
	_atmosphere_elapsed = ATMOSPHERE_BLEND_SECONDS
	if is_instance_valid(_atmosphere_overlay):
		_atmosphere_overlay.color = Color.TRANSPARENT
	if is_instance_valid(_cinematic):
		_cinematic.scale = Vector2.ONE
		_cinematic.pivot_offset = _cinematic.size * 0.5
	_camera_focus_from_scale = 1.0
	_camera_focus_target_scale = 1.0
	_camera_focus_from_pivot = _cinematic.size * 0.5 if is_instance_valid(_cinematic) else Vector2.ZERO
	_camera_focus_target_pivot = _camera_focus_from_pivot
	_camera_focus_elapsed = MEDICINE_CLOSEUP_SECONDS
	_caption_motion_paused = false
	_current_caption = ""
	_detail = ""
	_beat_tone_cache.clear()
	if is_instance_valid(_caption_motion):
		_caption_motion.stop()
	if is_instance_valid(_subtitle):
		_reset_subtitle_presentation()
	if is_instance_valid(_feedback):
		_feedback.stop()
		_feedback.stream = _feedback_base_stream
	if is_instance_valid(_sound_button):
		_sound_button.text = "声景：开"

func _make_ambient(sample_rate: int) -> AudioStreamWAV:
	if sample_rate < 8000 or sample_rate > 48000:
		return null
	var frame_count := sample_rate * 4
	var fade_frames := maxi(1, sample_rate / 10)
	var pcm := PackedByteArray()
	pcm.resize(frame_count * 2)
	var seed := 62071
	var low_noise := 0.0
	for frame in range(frame_count):
		seed = (seed * 1664525 + 1013904223) & 0x7fffffff
		var white := float(seed & 0xffff) / 32767.5 - 1.0
		low_noise = low_noise * 0.985 + white * 0.015
		var time := float(frame) / float(sample_rate)
		var room_tone := sin(TAU * 146.83 * time) * 0.014 + sin(TAU * 220.0 * time) * 0.008
		var sample := low_noise * 0.06 + room_tone
		var fade := minf(1.0, minf(float(frame) / float(fade_frames), float(frame_count - frame - 1) / float(fade_frames)))
		pcm.encode_s16(frame * 2, int(clamp(sample * fade, -0.8, 0.8) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frame_count
	stream.data = pcm
	return stream

func _make_feedback(sample_rate: int) -> AudioStreamWAV:
	if sample_rate < 8000 or sample_rate > 48000:
		return null
	var frame_count := maxi(1, int(sample_rate * 0.16))
	var pcm := PackedByteArray()
	pcm.resize(frame_count * 2)
	for frame in range(frame_count):
		var time := float(frame) / float(sample_rate)
		var envelope := minf(1.0, float(frame) / float(maxi(1, sample_rate / 120)))
		envelope *= maxf(0.0, 1.0 - time / 0.16)
		var tone := sin(TAU * 587.33 * time) * 0.11 + sin(TAU * 880.0 * time) * 0.025
		pcm.encode_s16(frame * 2, int(clamp(tone * envelope, -0.8, 0.8) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_DISABLED
	stream.data = pcm
	return stream

func _make_beat_tone(sample_rate: int, beat_index: int) -> AudioStreamWAV:
	if sample_rate < 8000 or sample_rate > 48000 or beat_index < 0 or beat_index >= BEAT_TONE_HZ.size():
		return null
	var duration := 0.42
	var frame_count := int(sample_rate * duration)
	var attack_frames := maxi(1, int(sample_rate * 0.035))
	var pcm := PackedByteArray()
	pcm.resize(frame_count * 2)
	var root_hz := BEAT_TONE_HZ[beat_index]
	for frame in range(frame_count):
		var time := float(frame) / float(sample_rate)
		var attack := minf(1.0, float(frame) / float(attack_frames))
		var release := pow(maxf(0.0, 1.0 - time / duration), 1.6)
		var body := sin(TAU * root_hz * time) * 0.075
		var overtone := sin(TAU * root_hz * 1.5 * time) * 0.018
		var sample := (body + overtone) * attack * release
		pcm.encode_s16(frame * 2, int(clampf(sample, -0.8, 0.8) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_DISABLED
	stream.data = pcm
	return stream

func _play_feedback() -> void:
	if not is_instance_valid(_feedback) or _feedback.stream == null or _muted or state != "playing":
		return
	_feedback.stop()
	_feedback.stream = _feedback_base_stream
	_feedback.play()

func _play_beat_tone(beat_index: int) -> void:
	if not is_instance_valid(_feedback) or _muted or state != "playing":
		return
	if not _beat_tone_cache.has(beat_index):
		_beat_tone_cache[beat_index] = _make_beat_tone(sound_sample_rate, beat_index)
	var tone := _beat_tone_cache.get(beat_index) as AudioStreamWAV
	if tone == null:
		_refresh()
		return
	_feedback.stop()
	_feedback.stream = tone
	_feedback.play()

func _stop_sound() -> void:
	if is_instance_valid(_ambience):
		_ambience.stop()
		_ambience.stream_paused = false
	if is_instance_valid(_feedback):
		_feedback.stop()
		_feedback.stream_paused = false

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
	animation.track_insert_key(position_track, 0.0, Vector2(342, 66))
	animation.track_insert_key(position_track, SUBTITLE_ANIMATION_LENGTH, Vector2(342, 62))
	var library := AnimationLibrary.new()
	var error := library.add_animation("subtitle_enter", animation)
	if error == OK:
		_caption_motion.add_animation_library("", library)

func _play_subtitle_reveal() -> void:
	if not is_instance_valid(_caption_motion) or not _caption_motion.has_animation("subtitle_enter"):
		_subtitle.modulate = Color.WHITE
		return
	_caption_motion_paused = false
	_caption_motion.stop()
	_subtitle.position = Vector2(342, 66)
	_subtitle.modulate = Color(1.0, 1.0, 1.0, 0.0)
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
	if is_instance_valid(_caption_motion):
		_caption_motion.stop()
	_caption_motion_paused = false
	if is_instance_valid(_subtitle):
		_subtitle.position = Vector2(342, 62)
		_subtitle.modulate = Color.WHITE

func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
	_ui_text_scale = clampf(text_scale, 0.9, 1.4)
	_paper_high_contrast = high_contrast
	super.apply_accessibility_preferences(text_scale, high_contrast)
	_apply_accessible_button_scale(_ui_text_scale)
	_apply_paper_controls()
	queue_redraw()

func _apply_accessible_button_scale(text_scale: float) -> void:
	var scaled_size := maxi(1, roundi(12.0 * clampf(text_scale, 0.9, 1.4)))
	for button: Button in [_action_button, _inspect_button, _sound_button, _advance_button]:
		if is_instance_valid(button):
			button.add_theme_font_size_override("font_size", scaled_size)

func _apply_paper_controls() -> void:
	if not _paper_enabled:
		return
	for button: Button in [_action_button, _inspect_button, _sound_button, _advance_button]:
		if not is_instance_valid(button):
			continue
		if not _paper_high_contrast:
			InkUi.apply_button(button, true)
		else:
			for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
				button.remove_theme_stylebox_override(style_name)
			for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
				button.remove_theme_color_override(color_name)

func _apply_caption_accessibility(label: Label, base_size: int) -> void:
	register_accessible_caption(label, base_size)

func _high_contrast_enabled() -> bool:
	return Globals.user_prefs != null and Globals.user_prefs.high_contrast_ui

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
	button.add_theme_font_size_override("font_size", 12)
	add_child(button)
	return button

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("151b20"))
	var high_contrast := _high_contrast_enabled()
	var handout := Rect2(338, 164, 288, 91)
	draw_rect(handout, Color("252d2b"))
	draw_rect(handout, Color.WHITE if high_contrast else Color("c8b68c"), false, 2.0 if high_contrast else 1.0)
	var panel := Rect2(18, 60, 306, 172)
	if not _cinematic.atlas_available:
		draw_rect(panel, Color("34413d"))
		_draw_scene_panel(panel)
		if is_instance_valid(_atmosphere_overlay) and _atmosphere_overlay.color.a > 0.0:
			draw_rect(panel, _atmosphere_overlay.color)
	draw_rect(panel, Color("d5c8aa"), false, 2.0)
	var subtitle_card := Rect2(336, 56, 292, 106)
	draw_rect(subtitle_card, Color.BLACK if high_contrast else Color("232b29"))
	draw_rect(subtitle_card, Color.WHITE if high_contrast else Color("6c776e"), false, 2.0 if high_contrast else 1.0)

func _draw_scene_panel(panel: Rect2) -> void:
	var x := panel.position.x
	var y := panel.position.y
	draw_rect(panel, Color("465047"))
	if _beat == 5:
		_draw_closed_door(panel, false)
		return
	if _beat == 6:
		_draw_closed_door(panel, true)
		return
	# Muted room, bed and screen-like figures; all art is drawn locally in code.
	draw_rect(Rect2(x + 18, y + 19, 68, 58), Color("283530"))
	draw_rect(Rect2(x + 28, y + 29, 48, 38), Color("8d9b8c"))
	draw_line(Vector2(x + 52, y + 30), Vector2(x + 52, y + 67), Color("66786f"), 1.0)
	draw_rect(Rect2(x + 0, y + 124, 306, 4), Color("766e5d"))
	draw_rect(Rect2(x + 105, y + 117, 158, 48), Color("b8af9a"))
	draw_rect(Rect2(x + 98, y + 155, 174, 9), Color("695a4d"))
	draw_rect(Rect2(x + 120, y + 122, 110, 29), Color("d3c8b1"))
	_draw_patient(Vector2(x + 188, y + 139), _beat < 5 or _beat == 7)
	if _beat == 0:
		_draw_person(Vector2(x + 80, y + 157), false, Color("715d4d"))
		_draw_person(Vector2(x + 42, y + 165), false, Color("4f5d56"))
		_draw_person(Vector2(x + 270, y + 164), false, Color("59645b"))
	elif _beat == 1:
		_draw_person(Vector2(x + 85, y + 157), false, Color("715d4d"))
		draw_arc(Vector2(x + 188, y + 139), 20.0, 0.3, 2.6, 20, Color("d7c89e", 0.78), 1.5)
	elif _beat == 2:
		_draw_person(Vector2(x + 80, y + 157), false, Color("715d4d"))
		_draw_person(Vector2(x + 42, y + 165), false, Color("635e53"))
	elif _beat == 3:
		_draw_person(Vector2(x + 72, y + 161), false, Color("715d4d"))
		draw_rect(Rect2(x + 256, y + 135, 25, 19), Color("d4e1d4", 0.76))
		draw_circle(Vector2(x + 268, y + 140), 5.0, Color("ad5554"))
		draw_arc(Vector2(x + 268, y + 145), 10.0, 0.0, TAU, 18, Color("d5c8aa"), 1.0)
	elif _beat == 4:
		_draw_person(Vector2(x + 72, y + 161), false, Color("715d4d"))
		var pulse := 13.0 + sin(_animation_time * 3.4) * 1.5
		draw_arc(Vector2(x + 188, y + 139), pulse, 0.0, TAU, 28, Color("d6c18a", 0.56), 1.4)
		for i in range(_action_steps):
			var needle_x := x + 153.0 + float(i) * 12.0
			draw_line(Vector2(needle_x, y + 124), Vector2(needle_x + 6.0, y + 132), Color("ead7a4"), 1.5)
	elif _beat == 7:
		_draw_person(Vector2(x + 67, y + 163), false, Color("625e55"))
		_draw_basin(Vector2(x + 267, y + 165))
	else:
		_draw_person(Vector2(x + 70, y + 163), false, Color("715d4d"))

func _draw_patient(at: Vector2, spots_visible: bool) -> void:
	var chest_breath := _patient_breath_offset()
	draw_circle(at + Vector2(-41, -4), 11.0, Color("c5a58d"))
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(-33, -13 + chest_breath), at + Vector2(25, -12 + chest_breath), at + Vector2(37, 10),
		at + Vector2(7, 15), at + Vector2(-39, 8)
	]), Color("59615d"))
	draw_line(at + Vector2(-18, 9 + chest_breath * 0.35), at + Vector2(23, 15 + chest_breath * 0.2), Color("4b5552"), 4.0)
	if not is_zero_approx(chest_breath):
		# A quiet rise in the blanket marks steady rest; it does not imply that Li Chang wakes.
		draw_line(at + Vector2(-8, -1 + chest_breath), at + Vector2(15, 0 + chest_breath * 0.8),
			Color(0.82, 0.85, 0.76, 0.30), 1.0)
	if spots_visible:
		var opacity := 0.74 if _beat < 2 else (0.43 if _beat == 2 else 0.36)
		for point in [Vector2(-43, -8), Vector2(-37, -1), Vector2(-31, -7), Vector2(-24, -3)]:
			draw_circle(at + point, 1.8, Color(0.63, 0.39, 0.49, opacity))

func _patient_breath_offset() -> float:
	if _beat != 7:
		return 0.0
	return sin(_animation_time * TAU * 0.31) * 1.5

func _draw_person(at: Vector2, standing: bool, robe: Color) -> void:
	if standing:
		draw_circle(at + Vector2(0, -21), 6.0, Color("c7a58a"))
		draw_colored_polygon(PackedVector2Array([
			at + Vector2(-9, -14), at + Vector2(9, -14), at + Vector2(13, 14), at + Vector2(-12, 14)
		]), robe)
		draw_line(at + Vector2(-4, 14), at + Vector2(-9, 29), Color("302f31"), 3.0)
		draw_line(at + Vector2(6, 14), at + Vector2(10, 28), Color("302f31"), 3.0)
	else:
		draw_circle(at + Vector2(-3, -22), 6.0, Color("c7a58a"))
		draw_colored_polygon(PackedVector2Array([
			at + Vector2(-11, -14), at + Vector2(5, -14), at + Vector2(12, 14), at + Vector2(-14, 14)
		]), robe)
		draw_line(at + Vector2(-5, 13), at + Vector2(-15, 22), robe.darkened(0.1), 3.0)
		draw_line(at + Vector2(6, 13), at + Vector2(15, 21), robe.darkened(0.1), 3.0)

func _draw_closed_door(panel: Rect2, opened: bool) -> void:
	var x := panel.position.x
	var y := panel.position.y
	draw_rect(Rect2(x + 76, y + 18, 156, 158), Color("26312d"))
	if opened:
		draw_rect(Rect2(x + 88, y + 28, 132, 138), Color("7d8778"))
		draw_rect(Rect2(x + 100, y + 38, 84, 126), Color("b8ae98"))
		_draw_person(Vector2(x + 212, y + 163), false, Color("6b5e50"))
		draw_line(Vector2(x + 99, y + 123), Vector2(x + 219, y + 123), Color("d7c99f", 0.75), 2.0)
	else:
		draw_rect(Rect2(x + 86, y + 28, 136, 138), Color("684f3e"))
		draw_rect(Rect2(x + 95, y + 37, 118, 120), Color("7b5f49"), false, 2.0)
		draw_circle(Vector2(x + 203, y + 101), 3.0, Color("d8c693"))
		draw_circle(Vector2(x + 152, y + 44), 5.0 + sin(_animation_time * 2.0) * 0.6, Color("e5d5a5", 0.64))
		_draw_person(Vector2(x + 51, y + 166), false, Color("59645b"))
		_draw_person(Vector2(x + 263, y + 166), false, Color("4f5d56"))

func _draw_basin(at: Vector2) -> void:
	draw_arc(at, 15.0, 0.0, PI, 20, Color("b7b9a7"), 2.0)
	draw_line(at + Vector2(-15, 0), at + Vector2(-10, 11), Color("b7b9a7"), 1.5)
	draw_line(at + Vector2(15, 0), at + Vector2(10, 11), Color("b7b9a7"), 1.5)
	draw_line(at + Vector2(-10, 11), at + Vector2(10, 11), Color("b7b9a7"), 1.5)
	draw_arc(at + Vector2(0, 1), 10.0, 0.15, PI - 0.15, 18, Color("16171a"), 4.0)
