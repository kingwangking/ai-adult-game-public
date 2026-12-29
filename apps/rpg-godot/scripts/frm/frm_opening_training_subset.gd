extends Node
class_name FRMOpeningTrainingSubset
## CH0006–CH0009 playable training moments for the existing Shenshou Valley.
## Practice trace is transient presentation feedback only. Story outcomes are
## requested through the existing NPS/Host bridge and are never written here.
## Source anchors: BOOK-FRM/02_chapters/CH0006.txt L17-L27, CH0007.txt L8-L17,
## CH0008.txt L2-L37, and CH0009.txt L3-L29.

const MAP_ID := "frm_map_shenshou_valley"
const PRACTICE_TARGET_ID := "formula_session"
const FORMULA_EVENT_ID := "frm_event_formula_assessment"
const FORMULA_STORY_FLAG := "frm.story.formula_assessment.completed"
const FIRST_LAYER_EVENT_ID := "frm_event_first_layer_recovery"
const FIRST_LAYER_STORY_FLAG := "frm.story.first_layer_recovery.completed"
const ADMISSION_EVENT_ID := "frm_event_qixuan_admission_trial"
const ADMISSION_STORY_FLAG := "frm.story.qixuan_named_disciple.placed"
const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")

enum Phase {
	CLOSED, RHYTHM, REST_CHOICE, RESULT, ZHANG_OBSERVATION,
	CH9_TIME_PASSAGE, CH9_BREATH, CH9_LEG_RECOVERY, CH9_READY, HOST_EVENT
}

var _world: Node
var _campaign: Node
var _player: PlayerEntity
var _conductor: NPSConductor
var _phase := Phase.CLOSED
var _pending_event_id := ""
var _rhythm_elapsed := 0.0
var _practice_session := FRMPracticeSession.new()
var _rhythm_beat: int:
	get: return _practice_session.beat
	set(value): _practice_session.beat = value
var _rhythm_hits: int:
	get: return _practice_session.hits
	set(value): _practice_session.hits = value
var _practice_strain := 0
var _rested := false
var _ch9_elapsed := 0.0
var _ch9_breath_steady := false
var _recovery_tween: Tween
var _prior_input_enabled := true
var _input_locked := false
var _original_target: Dictionary = {}
var _old_feedback: CanvasLayer
var _old_feedback_visible := true
var _panel: PanelContainer
var _title: Label
var _copy: Label
var _prompt: Label
var _pulse: ProgressBar
var _buttons: HBoxContainer
var _button_a: Button
var _button_b: Button
var _button_c: Button
var _binding_failed := false

func _ready() -> void:
	call_deferred("_bind_to_valley")

func _exit_tree() -> void:
	if is_instance_valid(_recovery_tween):
		_recovery_tween.kill()
	_restore_player_input()
	_restore_original_practice_target()
	if is_instance_valid(_old_feedback):
		_old_feedback.visible = _old_feedback_visible

func _bind_to_valley() -> void:
	_world = get_parent()
	if _world == null or str(_world.get("map_id")) != MAP_ID:
		queue_free()
		return
	for _frame in range(1200):
		_campaign = _world.get_node_or_null("FRMCampaignState")
		var candidate := _player_owned_by_world()
		_conductor = _world.get_node_or_null("NPSConductor") as NPSConductor
		var world_initialized := bool(_world.get("_campaign_world_initialized"))
		var current_level := Globals.get_current_level() as Node
		if _campaign != null and candidate != null and _conductor != null \
			and world_initialized and current_level == _world \
			and not SceneManager._loading_in_progress and candidate.input_enabled \
			and Globals.get_player(1) == candidate:
			_player = candidate
			break
		await get_tree().process_frame
	if _campaign == null or _player == null or _conductor == null:
		_binding_failed = true
		_install_unavailable_practice_target()
		push_warning("Opening training subset stayed noninteractive because this Valley Level could not bind its own ready Player after scene initialization.")
		return
	_build_panel()
	_replace_target_action()
	_conductor.ended.connect(_on_host_event_ended)
	_old_feedback = _world.get_node_or_null("FormulaPracticeFeedback") as CanvasLayer
	if is_instance_valid(_old_feedback):
		_old_feedback_visible = _old_feedback.visible
		_old_feedback.hide()
	call_deferred("_refresh_world_hud")


func _player_owned_by_world() -> PlayerEntity:
	if not is_instance_valid(_world) or not _world.is_inside_tree():
		return null
	var entities := _world.get_node_or_null("Entities")
	if entities == null:
		return null
	# SceneManager can briefly leave the outgoing Level's player in the global
	# player group while this Level's own PlayerInstantiator is still deferred.
	# Bind only to the PlayerEntity mounted under this exact Level.
	for child: Node in entities.get_children():
		if child is PlayerEntity and (child as PlayerEntity).player_id == 1 \
			and child.is_inside_tree():
			return child as PlayerEntity
	return null


func _owns_current_player() -> bool:
	return is_instance_valid(_world) and is_instance_valid(_player) \
		and _world_owns_bound_player() \
		and Globals.get_current_level() == _world \
		and Globals.get_player(1) == _player \
		and not SceneManager._loading_in_progress


func _world_owns_bound_player() -> bool:
	return is_instance_valid(_world) and is_instance_valid(_player) \
		and _world.is_ancestor_of(_player)


func _install_unavailable_practice_target() -> void:
	if not is_instance_valid(_world):
		return
	var target_values: Variant = _world.get("targets")
	if not target_values is Array:
		return
	var replacement := (target_values as Array).duplicate(true)
	for index in range(replacement.size()):
		var entry: Variant = replacement[index]
		if not entry is Dictionary or str(entry.get("id", "")) != PRACTICE_TARGET_ID:
			continue
		_original_target = entry.duplicate(true)
		var unavailable: Dictionary = entry.duplicate(true)
		unavailable["label"] = "修习暂不可用"
		unavailable["action"] = Callable()
		replacement[index] = unavailable
		_world.set("targets", replacement)
		return

func _build_panel() -> void:
	var layer := CanvasLayer.new()
	layer.name = "OpeningTrainingMoments"
	layer.layer = 72
	add_child(layer)
	_panel = PanelContainer.new()
	_panel.name = "TrainingCard"
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var panel_width := minf(420.0, maxf(300.0, viewport_size.x - 24.0))
	_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_panel.position = Vector2((viewport_size.x - panel_width) * 0.5, viewport_size.y - 172.0)
	_panel.custom_minimum_size = Vector2(panel_width, 0.0)
	_panel.visible = false
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color("17221f")
	card_style.border_color = Color("c9ad76")
	card_style.set_border_width_all(2)
	card_style.set_corner_radius_all(8)
	card_style.content_margin_left = 14
	card_style.content_margin_right = 14
	card_style.content_margin_top = 10
	card_style.content_margin_bottom = 10
	_panel.add_theme_stylebox_override("panel", card_style)
	layer.add_child(_panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 5)
	_panel.add_child(layout)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 17)
	_title.add_theme_color_override("font_color", Color("f0d8a5"))
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(_title)
	_copy = Label.new()
	_copy.add_theme_font_size_override("font_size", 13)
	_copy.add_theme_color_override("font_color", Color("f3eee1"))
	_copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_copy.max_lines_visible = -1
	layout.add_child(_copy)
	_pulse = ProgressBar.new()
	_pulse.custom_minimum_size = Vector2(0, 9)
	_pulse.min_value = 0.0
	_pulse.max_value = 1.0
	_pulse.show_percentage = false
	layout.add_child(_pulse)
	_prompt = Label.new()
	_prompt.add_theme_font_size_override("font_size", 10)
	_prompt.add_theme_color_override("font_color", Color("cbd4c6"))
	_prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_prompt.max_lines_visible = -1
	layout.add_child(_prompt)
	_buttons = HBoxContainer.new()
	_buttons.add_theme_constant_override("separation", 8)
	layout.add_child(_buttons)
	_button_a = _make_button("继续")
	_button_b = _make_button("休息")
	_button_c = _make_button("离开")
	_buttons.add_child(_button_a)
	_buttons.add_child(_button_b)
	_buttons.add_child(_button_c)
	_button_a.pressed.connect(_on_button_a)
	_button_b.pressed.connect(_on_button_b)
	_button_c.pressed.connect(_close_local_moment)
	if InkUi.enabled():
		InkUi.apply_button(_button_a)
		InkUi.apply_button(_button_b)
		InkUi.apply_button(_button_c)
	if Globals.user_prefs != null:
		apply_accessibility_preferences(Globals.user_prefs.ui_text_scale, Globals.user_prefs.high_contrast_ui)

func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
	if is_instance_valid(_world) and _world.has_method("_apply_accessibility_to_controls"):
		_world.call("_apply_accessibility_to_controls", _panel, text_scale, high_contrast)
	call_deferred("_layout_accessible_panel")


func _layout_accessible_panel() -> void:
	if not is_instance_valid(_panel):
		return
	_panel.reset_size()
	var viewport_size := get_viewport().get_visible_rect().size
	var width := minf(420.0, maxf(0.0, viewport_size.x - 24.0))
	_panel.size.x = width
	_panel.position = Vector2((viewport_size.x - width) * 0.5, maxf(12.0, viewport_size.y - _panel.size.y - 12.0))


func _make_button(copy: String) -> Button:
	var button := Button.new()
	button.text = copy
	button.custom_minimum_size = Vector2(96, 32)
	button.focus_mode = Control.FOCUS_ALL
	return button

func _replace_target_action() -> void:
	var target_values: Variant = _world.get("targets")
	if not target_values is Array:
		return
	var replacement := (target_values as Array).duplicate(true)
	for index in range(replacement.size()):
		var entry: Variant = replacement[index]
		if not entry is Dictionary or str(entry.get("id", "")) != PRACTICE_TARGET_ID:
			continue
		_original_target = entry.duplicate(true)
		var patched: Dictionary = entry.duplicate(true)
		patched["label"] = "静心练习 · 数月间的两段功课"
		patched["action"] = Callable(self, "_interact")
		replacement[index] = patched
		_world.set("targets", replacement)
		return

func _restore_original_practice_target() -> void:
	if not is_instance_valid(_world):
		return
	var target_values: Variant = _world.get("targets")
	if not target_values is Array:
		return
	var replacement := (target_values as Array).duplicate(true)
	for index in range(replacement.size()):
		var entry: Variant = replacement[index]
		if not entry is Dictionary or str(entry.get("id", "")) != PRACTICE_TARGET_ID:
			continue
		if not _original_target.is_empty():
			replacement[index] = _original_target.duplicate(true)
		_world.set("targets", replacement)
		return

func _interact() -> bool:
	if _binding_failed or not _owns_current_player():
		_message("韩立暂时无法开始这段修习。")
		return false
	if _phase != Phase.CLOSED or _conductor.active:
		return false
	if not _flag("frm_formula_instruction"):
		_message("先由墨大夫传授口诀。")
		return false
	if _host_event_committed(FIRST_LAYER_EVENT_ID, FIRST_LAYER_STORY_FLAG):
		_message("今日的修习告一段落，韩立在谷中暂且歇息。")
		return false
	if _host_event_committed(FORMULA_EVENT_ID, FORMULA_STORY_FLAG):
		_open_ch9_time_passage()
		return true
	if not _host_event_committed(ADMISSION_EVENT_ID, ADMISSION_STORY_FLAG):
		_message("先完成七玄门入门考核；这段口诀考校会等前一段 Host 记录确认后开放。")
		return false
	_open_first_practice_moment()
	return true

func _open_first_practice_moment() -> void:
	if not _practice_session.begin():
		return
	_phase = Phase.RHYTHM
	_rhythm_elapsed = 0.0
	_rhythm_beat = 0
	_rhythm_hits = 0
	_practice_strain = 0
	_rested = false
	_lock_player_input()
	_panel.show()
	_set_progress_visible(true)
	_title.text = "练习口诀 · 调整气息"
	_copy.text = "跟着三次缓慢呼吸按下 Space。节奏会影响这一刻的呼吸、坐姿与后续恢复。"
	_prompt.text = "呼吸落稳时按 Space；稍早或稍晚，也能继续下一拍。"
	_pulse.value = 0.0
	_button_a.text = "继续练习"
	_button_b.text = "稍后休息"
	_button_c.text = "离开练习"
	_show_button_states(false, false, true)
	_button_c.grab_focus()
	_refresh_world_hud()

func _process(delta: float) -> void:
	match _phase:
		Phase.RHYTHM:
			_rhythm_elapsed += delta
			_pulse.value = clampf(_rhythm_elapsed / 0.9, 0.0, 1.0)
			if _rhythm_elapsed >= _practice_session.profile.beat_timeout:
				_record_breath(false)
		Phase.CH9_TIME_PASSAGE:
			_ch9_elapsed += delta
			_pulse.value = clampf(_ch9_elapsed / 2.4, 0.0, 1.0)
			if _ch9_elapsed >= 2.4:
				_open_ch9_breath()
		Phase.CH9_BREATH:
			_ch9_elapsed += delta
			_pulse.value = clampf(_ch9_elapsed / 1.0, 0.0, 1.0)
			if _ch9_elapsed >= 1.35:
				_record_ch9_breath(false)

func _input(event: InputEvent) -> void:
	if _phase == Phase.RHYTHM and event is InputEventKey:
		var key := event as InputEventKey
		var pressed_key := key.physical_keycode if key.physical_keycode != 0 else key.keycode
		if key.pressed and not key.echo and pressed_key in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			get_viewport().set_input_as_handled()
			_record_breath(_practice_session.is_on_time(_rhythm_elapsed))
	elif _phase == Phase.CH9_BREATH and event is InputEventKey:
		var key := event as InputEventKey
		var pressed_key := key.physical_keycode if key.physical_keycode != 0 else key.keycode
		if key.pressed and not key.echo and pressed_key in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			get_viewport().set_input_as_handled()
			_record_ch9_breath(absf(_ch9_elapsed - 0.72) <= 0.28)
	elif _phase in [
		Phase.REST_CHOICE, Phase.RESULT, Phase.ZHANG_OBSERVATION,
		Phase.CH9_TIME_PASSAGE, Phase.CH9_LEG_RECOVERY, Phase.CH9_READY
	] \
		and event is InputEventKey:
		var key := event as InputEventKey
		if key.pressed and not key.echo and key.physical_keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_close_local_moment()

func _record_breath(on_time: bool) -> void:
	if _phase != Phase.RHYTHM:
		return
	if not _practice_session.record_breath(on_time):
		return
	_rhythm_elapsed = 0.0
	_pulse.value = 0.0
	_prompt.text = "第 %d / 3 次：%s" % [_rhythm_beat, "气息合拍" if on_time else "稍快或稍慢"]
	if _rhythm_beat >= _practice_session.profile.breath_count:
		_show_rest_choice()

func _show_rest_choice() -> void:
	_phase = Phase.REST_CHOICE
	_set_progress_visible(false)
	_practice_strain = 3 - _rhythm_hits
	_title.text = "数月后 · 练习节奏"
	_copy.text = "三个月的练习带来一丝微弱凉意。上一段气息%s；这次可以继续运气，也可以停下调息。两种选择只改变眼前的体感。" % ["较平稳" if _rhythm_hits >= 2 else "仍显急促"]
	_prompt.text = "呼吸较匀 %d / 3。接下来可以继续练一轮，或停下调息。" % _rhythm_hits
	_pulse.value = float(_rhythm_hits) / 3.0
	_button_a.text = "继续一轮"
	_button_b.text = "停下休息"
	_button_c.text = "看张铁练习"
	_show_button_states(true, true, true)
	_button_a.grab_focus()
	_refresh_world_hud()

func _on_button_a() -> void:
	match _phase:
		Phase.REST_CHOICE:
			_rested = false
			_finish_practice_moments()
		Phase.RESULT:
			_request_host_event(FORMULA_EVENT_ID)
		Phase.ZHANG_OBSERVATION:
			_finish_practice_moments()
		Phase.CH9_TIME_PASSAGE:
			_open_ch9_breath()
		Phase.CH9_BREATH:
			_record_ch9_breath(absf(_ch9_elapsed - 0.72) <= 0.28)
		Phase.CH9_LEG_RECOVERY:
			_record_leg_rub()
		Phase.CH9_READY:
			_request_host_event(FIRST_LAYER_EVENT_ID)
		_:
			pass

func _on_button_b() -> void:
	if _phase == Phase.REST_CHOICE:
		_rested = true
		_finish_practice_moments()
	elif _phase == Phase.RESULT:
		_show_zhang_observation()
	elif _phase == Phase.CH9_BREATH:
		_ch9_elapsed = 0.0
		_pulse.value = 0.0
		_prompt.text = "肩背放松后，再等气息落稳。"

func _finish_practice_moments() -> void:
	_phase = Phase.RESULT
	_set_progress_visible(false)
	_title.text = "约半年后 · 考校前"
	var recovery_copy := "休息后呼吸放缓，坐姿重新安定。" if _rested else "继续一轮后肩背仍紧，下一段先从较急的呼吸开始。"
	var trace_copy := "这次节奏顺些，姿态较稳。" if _rhythm_hits >= 2 else "刚才几拍不齐，动作仍显拘谨。"
	_copy.text = "%s %s 数月修习在晨昏交替中向前。墨大夫随后要看两人对口诀的领会。" % [recovery_copy, trace_copy]
	_prompt.text = "可选：看张铁仍在认真练习；之后进入一次口诀考校。"
	_button_a.text = "进入考校"
	_button_b.text = "看张铁练习"
	_button_c.text = "离开练习"
	_show_button_states(true, true, true)
	_button_a.grab_focus()
	_refresh_world_hud()

func _show_zhang_observation() -> void:
	_phase = Phase.ZHANG_OBSERVATION
	_set_progress_visible(false)
	_title.text = "一旁的练习"
	_copy.text = "张铁也认真练了许久；他仍没有察觉韩立所感到的那一丝变化。墨大夫尚未作出考校结论。"
	_prompt.text = "这是一次可选观察，不会改变张铁或韩立的后续结果。"
	_button_a.text = "回到考校准备"
	_button_b.text = ""
	_button_c.text = "离开练习"
	_show_button_states(true, false, true)
	_button_a.grab_focus()
	_refresh_world_hud()


func _open_ch9_time_passage() -> void:
	_phase = Phase.CH9_TIME_PASSAGE
	_ch9_elapsed = 0.0
	_ch9_breath_steady = false
	_lock_player_input()
	_panel.show()
	_set_progress_visible(true)
	_title.text = "此后仍在修习"
	_copy.text = "考校之后，韩立继续依口诀静坐。晨昏往复，修习又经过一段时日；眼前的光影渐渐推移。"
	_prompt.text = "画面结束后，进入一次短静坐与身体恢复。可按“进入静坐”直接继续。"
	_pulse.value = 0.0
	_button_a.text = "进入静坐"
	_button_b.text = ""
	_button_c.text = "稍后再练"
	_show_button_states(true, false, true)
	_button_a.grab_focus()
	_refresh_world_hud()


func _open_ch9_breath() -> void:
	_phase = Phase.CH9_BREATH
	_ch9_elapsed = 0.0
	_panel.show()
	_set_progress_visible(true)
	_title.text = "石室静坐"
	var prior_copy := "前一段练习后，呼吸已较匀。" if _rhythm_hits >= 2 and _rested else \
		"前一段练习仍显急促；这次先放松肩背。" if _rhythm_hits < 2 else \
		"休息后肩背松了些；这次慢慢呼吸。" if _rested else "前一段练习后，肩背还略紧。"
	_copy.text = "%s 长久静坐后，双腿开始发麻。先留意一口呼吸，再把注意力移回身体。" % prior_copy
	_prompt.text = "气息落稳时按 Space，或点“记下呼吸”；稍早、稍晚都可以继续。"
	_pulse.value = 0.0
	_button_a.text = "记下呼吸"
	_button_b.text = "再等一口气"
	_button_c.text = "稍后再练"
	_show_button_states(true, true, true)
	_button_a.grab_focus()
	_refresh_world_hud()


func _record_ch9_breath(steady: bool) -> void:
	if _phase != Phase.CH9_BREATH:
		return
	_ch9_breath_steady = steady
	_phase = Phase.CH9_LEG_RECOVERY
	_set_progress_visible(true)
	_pulse.value = 0.0
	_title.text = "双腿发麻"
	var breath_copy := "呼吸渐匀，心神定了些。" if steady else "呼吸仍有些急；停下来后，肩背逐渐放松。"
	_copy.text = "%s久坐后双腿发麻。韩立松开腿，揉按小腿，扶膝缓缓起身。" % breath_copy
	_prompt.text = "一次揉按后稍候片刻，待站稳便继续修习。"
	_button_a.text = "揉按小腿并起身"
	_button_b.text = ""
	_button_c.text = "稍后再练"
	_show_button_states(true, false, true)
	_button_a.disabled = false
	_button_a.grab_focus()
	_refresh_world_hud()


func _record_leg_rub() -> void:
	if _phase != Phase.CH9_LEG_RECOVERY or is_instance_valid(_recovery_tween):
		return
	_button_a.disabled = true
	_show_button_states(true, false, false)
	_title.text = "扶膝起身"
	_copy.text = "韩立揉按小腿，等麻意渐退；他扶着膝头慢慢站起。"
	_prompt.text = "腿脚逐渐恢复知觉……"
	_pulse.value = 0.0
	_recovery_tween = create_tween()
	_recovery_tween.tween_method(_set_recovery_progress, 0.0, 1.0, 0.9)
	_recovery_tween.finished.connect(_finish_leg_recovery)


func _set_recovery_progress(value: float) -> void:
	if _phase != Phase.CH9_LEG_RECOVERY:
		return
	_pulse.value = clampf(value, 0.0, 1.0)
	if value >= 0.65:
		_prompt.text = "韩立扶膝站起，呼吸渐渐平复。"


func _finish_leg_recovery() -> void:
	_recovery_tween = null
	if _phase != Phase.CH9_LEG_RECOVERY:
		return
	_phase = Phase.CH9_READY
	_set_progress_visible(false)
	_title.text = "站稳了"
	_copy.text = "麻意渐退，韩立扶膝站起，呼吸恢复平稳。"
	_prompt.text = "继续修习。"
	_button_a.text = "继续修习"
	_button_a.disabled = false
	_button_b.text = ""
	_button_c.text = ""
	_show_button_states(true, false, false)
	_button_a.grab_focus()

func _request_host_event(event_id: String) -> void:
	if _phase == Phase.HOST_EVENT or _conductor.active:
		return
	if event_id == FORMULA_EVENT_ID and not _host_event_committed(ADMISSION_EVENT_ID, ADMISSION_STORY_FLAG):
		_message("入门考核的 Host 记录尚未确认；本段结果不会提前展示。")
		return
	if event_id == FIRST_LAYER_EVENT_ID and not _host_event_committed(FORMULA_EVENT_ID, FORMULA_STORY_FLAG):
		_message("先完成口诀考校并确认其 Host 记录。")
		return
	if not _practice_session.request(event_id, _host_event_committed, _conductor.active):
		return
	_pending_event_id = event_id
	_phase = Phase.HOST_EVENT
	_panel.hide()
	_set_progress_visible(false)
	_lock_player_input()
	_refresh_world_hud()
	_world.emit_signal("story_beat_requested", event_id, MAP_ID)
	call_deferred("_confirm_host_event_started")

func _confirm_host_event_started() -> void:
	await get_tree().process_frame
	if _phase != Phase.HOST_EVENT or not is_instance_valid(_conductor):
		return
	if not _conductor.active:
		_practice_session.release_request()
		_pending_event_id = ""
		_phase = Phase.CLOSED
		_restore_player_input()
		_message("演出尚未启动；角色状态与考校进度均未改变，可稍后再试。")
		_refresh_world_hud()

func _on_host_event_ended(event_id: String, _outcome: String) -> void:
	if event_id != _pending_event_id:
		return
	_practice_session.release_request()
	var story_flag := FORMULA_STORY_FLAG if event_id == FORMULA_EVENT_ID else FIRST_LAYER_STORY_FLAG
	var committed := _host_event_committed(event_id, story_flag)
	_pending_event_id = ""
	_phase = Phase.CLOSED
	_restore_player_input()
	if committed and event_id == FORMULA_EVENT_ID:
		_message("口诀考校有了结果。修习仍在继续，练习处还留着下一段功课。")
	elif committed:
		_message("练气日久，第一层渐有小成。墨大夫替韩立调息疗伤，身体也慢慢恢复。")
	else:
		_message("Host 尚未确认本段结果；再次互动可从当前考校节点重试。")
	_refresh_world_hud()

func _host_event_committed(event_id: String, story_flag: String) -> bool:
	return is_instance_valid(_world) and _world.has_method("_host_story_event_committed") \
		and bool(_world.call("_host_story_event_committed", event_id, story_flag))

func _flag(flag_id: String) -> bool:
	return is_instance_valid(_campaign) and _campaign.has_method("has_flag") \
		and bool(_campaign.call("has_flag", flag_id))

func _lock_player_input() -> void:
	if not _owns_current_player() or _input_locked:
		return
	_prior_input_enabled = _player.input_enabled
	_input_locked = true
	_player.stop()
	_player.input_enabled = false

func _restore_player_input() -> void:
	if _world_owns_bound_player() and _input_locked:
		_player.input_enabled = _prior_input_enabled
		_input_locked = false

func _close_local_moment() -> void:
	if _phase in [Phase.CLOSED, Phase.HOST_EVENT]:
		return
	_phase = Phase.CLOSED
	_practice_session.cancel()
	_practice_strain = 0
	_rhythm_hits = 0
	_rhythm_beat = 0
	_ch9_elapsed = 0.0
	_ch9_breath_steady = false
	if is_instance_valid(_recovery_tween):
		_recovery_tween.kill()
		_recovery_tween = null
	_button_a.disabled = false
	_panel.hide()
	_set_progress_visible(false)
	_restore_player_input()
	_refresh_world_hud()

func _show_button_states(first: bool, second: bool, third: bool) -> void:
	_button_a.visible = first
	_button_b.visible = second
	_button_c.visible = third
	_buttons.visible = first or second or third
	call_deferred("_layout_accessible_panel")


func _set_progress_visible(visible: bool) -> void:
	if not is_instance_valid(_pulse):
		return
	_pulse.visible = visible
	if not visible:
		_pulse.value = 0.0

func _refresh_world_hud() -> void:
	call_deferred("_layout_accessible_panel")
	if is_instance_valid(_world) and _world.has_method("_refresh_hud"):
		_world.call_deferred("_refresh_hud")

func _message(copy: String) -> void:
	if is_instance_valid(_world) and _world.has_method("_show_message"):
		_world.call("_show_message", copy)
