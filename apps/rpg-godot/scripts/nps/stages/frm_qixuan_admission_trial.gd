extends NPSStage
## An original, interactive storyboard for the sourced CH0003-CH0005 entry sequence.
## The fixed story is read-only: climbing inputs animate this presentation only.

const EVENT_ID := "frm_event_qixuan_admission_trial"
const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")
const SUPERVISOR_CATCH_DURATION := 0.48
const ARRIVAL_SETTLE_DURATION := 1.65

var _beat := 0
var _arrival_elapsed := -1.0
var _placement_elapsed := -1.0
var _climb_steps := 0
var _climb_progress := 0.0
var _climb_target := 0.0
var _climb_motion_phase := 0.0
var _climb_grip_flash := 0.0
var _supervisor_catch_elapsed := -1.0
var _detail := ""
var _title: Label
var _body: Label
var _detail_label: Label
var _inspect_button: Button
var _climb_button: Button
var _skip_button: Button
var _advance_button: Button
var _paper_high_contrast := false

const BEATS: Array[Dictionary] = [
	{
		"title": "CH0003｜抵达七玄门",
		"body": "韩立随举荐人抵达彩霞山。次日清晨，众人被带到竹林斜坡，开始入门选拔。",
		"cue": "arrive_at_qixuan"
	},
	{
		"title": "CH0004｜山路与炼骨崖",
		"body": "考核路线由竹林、岩壁延至崖边。限时到顶者可入正式弟子；时限未到者仍可能以记名身份留下。",
		"cue": "begin_cliff_trial"
	},
	{
		"title": "CH0004–CH0005｜记名弟子",
		"body": "韩立未赶上崖顶时限，仍获记名弟子身份；他与张铁随后被安排到神手谷。",
		"cue": "nominal_disciple_placement"
	}
]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	queue_redraw()

func prepare(context: Dictionary, media: Resource, checkpoint: Dictionary) -> void:
	if str(context.get("event_id", "")) != EVENT_ID:
		token = str(context.get("token", ""))
		stage_failed.emit("frm_event_mismatch", token)
		return
	super.prepare(context, media, checkpoint)

func play_stage() -> void:
	super.play_stage()
	if state == "playing":
		if _beat == 0 and _arrival_elapsed < 0.0:
			_arrival_elapsed = 0.0
		cue_reached.emit(str(BEATS[_beat]["cue"]), token)

func _process(delta: float) -> void:
	if state != "playing":
		return
	if _beat == 0 and _arrival_elapsed >= 0.0 and _arrival_elapsed < ARRIVAL_SETTLE_DURATION:
		_arrival_elapsed = minf(ARRIVAL_SETTLE_DURATION, _arrival_elapsed + delta)
		queue_redraw()
	if _beat == 2 and _placement_elapsed >= 0.0 and _placement_elapsed < ARRIVAL_SETTLE_DURATION:
		_placement_elapsed = minf(ARRIVAL_SETTLE_DURATION, _placement_elapsed + delta)
		queue_redraw()
	if _climb_grip_flash > 0.0:
		_climb_grip_flash = maxf(0.0, _climb_grip_flash - delta)
		queue_redraw()
	if not is_equal_approx(_climb_progress, _climb_target):
		_climb_progress = move_toward(_climb_progress, _climb_target, delta * 0.55)
		_climb_motion_phase += delta * 17.0
		queue_redraw()
	elif _beat == 1 and _climb_steps == 3 and _supervisor_catch_elapsed >= 0.0 and _supervisor_catch_elapsed < SUPERVISOR_CATCH_DURATION:
		_supervisor_catch_elapsed = minf(SUPERVISOR_CATCH_DURATION, _supervisor_catch_elapsed + delta)
		queue_redraw()
		if is_equal_approx(_supervisor_catch_elapsed, SUPERVISOR_CATCH_DURATION):
			_advance_button.disabled = false
			_advance_button.grab_focus()
	elif _beat == 1 and _climb_steps == 3 and _supervisor_catch_elapsed < 0.0:
		_supervisor_catch_elapsed = 0.0
		queue_redraw()

func _build_ui() -> void:
	_title = _label("Title", "七玄门入门考核", Vector2(20, 17), Vector2(600, 48), 21)
	_body = _label("Story", "", Vector2(377, 82), Vector2(237, 126), 14)
	register_accessible_caption(_body, 14)
	_detail_label = _label("Detail", "", Vector2(377, 210), Vector2(237, 80), 13)
	_inspect_button = _button("Inspect", "查看考核线索", Vector2(20, 305), Vector2(139, 43))
	_inspect_button.pressed.connect(_inspect)
	_climb_button = _button("Climb", "向上攀行", Vector2(167, 305), Vector2(139, 43))
	_climb_button.pressed.connect(_climb)
	_skip_button = _button("Skip", "跳过", Vector2(318, 305), Vector2(138, 43))
	_skip_button.pressed.connect(skip_stage)
	_advance_button = _button("Advance", "继续", Vector2(464, 305), Vector2(156, 43))
	_advance_button.pressed.connect(_advance)
	_advance_button.grab_focus()
	register_accessible_caption(_body, 14, InkUi.INK if InkUi.enabled() else Color("f4ead4"))
	register_accessible_caption(_detail_label, 13, InkUi.INK if InkUi.enabled() else Color("f4ead4"))
	_apply_paper_controls()
	_refresh()

func _inspect() -> void:
	if state != "playing":
		return
	_detail = [
		"山门位于彩霞山。随行孩童来自各地，队伍由门中护法带领。",
		"判定节点是限时抵达崖顶；韩立在崖边攀爬时已接近力竭。",
		"两人同为墨大夫门下的记名弟子。"
	][_beat]
	_detail_label.text = _detail
	cue_reached.emit("qixuan_detail_%d" % _beat, token)

func _climb() -> void:
	if state != "playing" or _beat != 1 or _climb_steps >= 3:
		return
	_climb_steps += 1
	# Three short inputs move the authored silhouette only partway up the rope.
	# The fixed result remains the named-disciple route, not a player-selected Canon branch.
	_climb_target = float(_climb_steps) * 0.14
	_climb_motion_phase += PI * 0.6
	_climb_grip_flash = 0.34
	_detail = "韩立沿崖边绳段继续攀爬；此处的按键只控制分镜动作。"
	if _climb_steps == 3:
		_supervisor_catch_elapsed = -1.0
		_detail = "韩立攀至崖侧时已力竭，值守师兄及时伸手扶住他；他仍未登顶。"
	_detail_label.text = _detail
	_advance_button.disabled = true
	if _climb_steps == 3:
		_climb_button.disabled = true
	queue_redraw()
	cue_reached.emit("climb_storyboard_step_%d" % _climb_steps, token)

func _advance() -> void:
	if state != "playing":
		return
	if _beat == 1 and (_climb_steps < 3 or not is_equal_approx(_climb_progress, _climb_target)):
		return
	if _beat == 1 and (_supervisor_catch_elapsed < SUPERVISOR_CATCH_DURATION):
		return
	if _beat >= BEATS.size() - 1:
		finish_stage("completed")
		return
	_beat += 1
	if _beat == 2 and _placement_elapsed < 0.0:
		_placement_elapsed = 0.0
	_detail = ""
	_refresh()
	cue_reached.emit(str(BEATS[_beat]["cue"]), token)

func _refresh() -> void:
	if _title == null:
		return
	_title.text = "七玄门入门考核"
	_body.text = str(BEATS[_beat]["body"])
	_detail_label.text = _detail
	_climb_button.visible = _beat == 1
	_inspect_button.disabled = state != "playing"
	_climb_button.disabled = state != "playing" or _climb_steps >= 3
	_skip_button.disabled = state != "playing"
	_advance_button.text = "查看考核结果" if _beat == 1 else ("结束分镜" if _beat == BEATS.size() - 1 else "下一幕")
	_advance_button.disabled = state != "playing" or (_beat == 1 and (
		_climb_steps < 3 or not is_equal_approx(_climb_progress, _climb_target)
		or _supervisor_catch_elapsed < SUPERVISOR_CATCH_DURATION))
	if state == "playing" and _beat == 1 and _climb_steps == 0:
		_climb_button.grab_focus()
	elif state == "playing":
		_advance_button.grab_focus()
	queue_redraw()

func pause_stage() -> void:
	super.pause_stage()
	_refresh()

func resume_stage() -> void:
	super.resume_stage()
	_refresh()

func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
	_paper_high_contrast = high_contrast
	super.apply_accessibility_preferences(text_scale, high_contrast)
	_apply_paper_controls()
	queue_redraw()

func _apply_paper_controls() -> void:
	if not InkUi.enabled():
		return
	for button: Button in [_inspect_button, _climb_button, _skip_button, _advance_button]:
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
	draw_rect(Rect2(Vector2.ZERO, size), Color("151a21"))
	var panel := Rect2(20, 86, 342, 207)
	draw_rect(panel, Color("293540"))
	var copy_panel := Rect2(366, 74, 258, 220)
	var rescue_camera_scale := _rescue_camera_scale(_supervisor_catch_progress())
	var camera_center := panel.get_center()
	draw_set_transform(camera_center * (1.0 - rescue_camera_scale), 0.0, Vector2.ONE * rescue_camera_scale)
	var x := panel.position.x
	var y := panel.position.y
	match _beat:
		0:
			draw_rect(Rect2(x, y, panel.size.x, panel.size.y), Color("a77e62"))
			draw_circle(Vector2(x + 273, y + 41), 20, Color("f3d39a"))
			_draw_mountain(Vector2(x + 10, y + 178), Color("718170"))
			_draw_mountain(Vector2(x + 146, y + 175), Color("52665e"))
			var arrival_progress := _arrival_progress()
			for i in range(5):
				var gait := sin(maxf(_arrival_elapsed, 0.0) * 9.0 + float(i) * 0.8) * (1.0 - arrival_progress)
				var step_offset := arrival_progress * 34.0
				_draw_arriving_child(Vector2(x + 50 + i * 26 + step_offset, y + 181), Color("5a4b49"), gait)
		1:
			draw_rect(Rect2(x, y, panel.size.x, panel.size.y), Color("789181"))
			_draw_mountain(Vector2(x + 6, y + 187), Color("526e5b"))
			# Bamboo slope on the left, rock face and rope on the right.
			for i in range(7):
				var bx := x + 20 + i * 18
				draw_line(Vector2(bx, y + 176), Vector2(bx + 12, y + 65), Color("486550"), 4.0)
				draw_line(Vector2(bx + 3, y + 136), Vector2(bx - 10, y + 122), Color("a7bd8d"), 2.0)
			draw_colored_polygon(PackedVector2Array([Vector2(x + 184, y + 200), Vector2(x + 237, y + 42), Vector2(x + 341, y + 34), Vector2(x + 341, y + 207)]), Color("77746c"))
			var climbing := not is_equal_approx(_climb_progress, _climb_target)
			var rope_sway := sin(_climb_motion_phase) * 1.7 if climbing else 0.0
			var rope_x := x + 293 + rope_sway
			draw_line(Vector2(rope_x, y + 42), Vector2(rope_x, y + 190), Color("d2b78e"), 3.0)
			for i in range(5):
				draw_line(Vector2(rope_x - 5, y + 75 + i * 20), Vector2(rope_x + 5, y + 75 + i * 20), Color("c7a67e"), 2.0)
			var climber_at := Vector2(rope_x - 12, y + 183 - _climb_progress * 112.0)
			var catch_progress := _supervisor_catch_progress()
			if catch_progress > 0.0:
				climber_at.x += sin(catch_progress * PI) * 3.5
			_draw_climbing_disciple(climber_at, _climb_motion_phase, _climb_grip_flash, catch_progress)
			if catch_progress > 0.0:
				_draw_supervisor_support(Vector2(x, y), climber_at, catch_progress)
		2:
			draw_rect(Rect2(x, y, panel.size.x, panel.size.y), Color("788c6d"))
			_draw_mountain(Vector2(x, y + 174), Color("526b5a"))
			_draw_mountain(Vector2(x + 18, y + 174), Color("435c50"))
			for i in range(8):
				draw_line(Vector2(x + 22 + i * 16, y + 195), Vector2(x + 26 + i * 16, y + 161), Color("7da26b"), 3.0)
			# A clear footpath links the trial route to the valley hut; it is staging art only.
			var path_points := PackedVector2Array([
				Vector2(x + 9, y + 201), Vector2(x + 58, y + 188),
				Vector2(x + 105, y + 194), Vector2(x + 151, y + 180),
				Vector2(x + 208, y + 174), Vector2(x + 250, y + 179)
			])
			draw_polyline(path_points, Color("3b5145", 0.5), 24.0, true)
			draw_polyline(path_points, Color("b39c72"), 18.0, true)
			draw_polyline(path_points, Color("d0bb8e", 0.55), 2.0, true)
			draw_rect(Rect2(x + 204, y + 115, 95, 68), Color("b29a71"))
			draw_rect(Rect2(x + 242, y + 139, 18, 44), Color("695b48"))
			draw_colored_polygon(PackedVector2Array([Vector2(x + 192, y + 118), Vector2(x + 250, y + 81), Vector2(x + 313, y + 118)]), Color("5a4d43"))
			_draw_valley_arrivals(Vector2(x, y), _placement_progress())
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Keep all authored vector art inside its illustration panel, including the
	# wide mountain silhouettes and the rescue camera's small zoom overscan.
	var clear_color := Color("151a21")
	draw_rect(Rect2(0.0, 0.0, size.x, panel.position.y), clear_color)
	draw_rect(Rect2(0.0, panel.end.y, size.x, size.y - panel.end.y), clear_color)
	draw_rect(Rect2(0.0, panel.position.y, panel.position.x, panel.size.y), clear_color)
	draw_rect(Rect2(panel.end.x, panel.position.y, size.x - panel.end.x, panel.size.y), clear_color)
	if InkUi.enabled() and not _paper_high_contrast:
		draw_style_box(InkUi.panel(), copy_panel)
	draw_rect(panel, Color("d7c9a9"), false, 2.0)

func _draw_mountain(base: Vector2, fill: Color) -> void:
	draw_colored_polygon(PackedVector2Array([base, base + Vector2(39, -89), base + Vector2(106, -20), base + Vector2(159, -123), base + Vector2(232, -15), base + Vector2(328, -78), base + Vector2(342, 0)]), fill)

func _draw_child(at: Vector2, clothing: Color) -> void:
	draw_circle(at + Vector2(0, -14), 6, Color("d3ac8b"))
	draw_rect(Rect2(at.x - 6, at.y - 7, 12, 20), clothing)
	draw_line(at + Vector2(-4, 12), at + Vector2(-6, 22), Color("2c2d31"), 3.0)
	draw_line(at + Vector2(4, 12), at + Vector2(6, 22), Color("2c2d31"), 3.0)

func _draw_arriving_child(at: Vector2, clothing: Color, gait: float) -> void:
	var body_bob := absf(gait) * 1.8
	draw_circle(at + Vector2(0, -14 - body_bob), 6.0, Color("d3ac8b"))
	draw_rect(Rect2(at.x - 6.0, at.y - 7.0 - body_bob, 12.0, 20.0), clothing)
	var leg_swing := gait * 5.5
	draw_line(at + Vector2(-3.0, 12.0), at + Vector2(-6.0 - leg_swing, 22.0), Color("2c2d31"), 3.0)
	draw_line(at + Vector2(3.0, 12.0), at + Vector2(6.0 + leg_swing, 22.0), Color("2c2d31"), 3.0)
	draw_line(at + Vector2(-5.0, -2.0 - body_bob), at + Vector2(-8.0 - gait * 4.0, 7.0 - body_bob), clothing.darkened(0.12), 2.5)
	draw_line(at + Vector2(5.0, -2.0 - body_bob), at + Vector2(8.0 + gait * 4.0, 7.0 - body_bob), clothing.darkened(0.12), 2.5)

func _arrival_progress() -> float:
	if _arrival_elapsed < 0.0:
		return 0.0
	return clampf(_arrival_elapsed / ARRIVAL_SETTLE_DURATION, 0.0, 1.0)

func _placement_progress() -> float:
	if _placement_elapsed < 0.0:
		return 0.0
	return clampf(_placement_elapsed / ARRIVAL_SETTLE_DURATION, 0.0, 1.0)

func _draw_valley_arrivals(panel_origin: Vector2, progress: float) -> void:
	for index in range(2):
		var lag := float(index) * 0.17
		var local_progress := clampf((progress * ARRIVAL_SETTLE_DURATION - lag) / (ARRIVAL_SETTLE_DURATION - lag), 0.0, 1.0)
		var eased := 1.0 - pow(1.0 - local_progress, 2.0)
		var start := panel_origin + Vector2(104.0 - index * 18.0, 193.0)
		var finish := panel_origin + Vector2(181.0 - index * 18.0, 177.0)
		var gait := sin(_placement_elapsed * 9.0 + float(index) * 0.85) * (1.0 - local_progress)
		var at := start.lerp(finish, eased)
		_draw_valley_arrival_figure(at, Color("634d43") if index == 0 else Color("53624f"), gait)

func _draw_valley_arrival_figure(at: Vector2, clothing: Color, gait: float) -> void:
	var bob := absf(gait) * 1.2
	draw_circle(at + Vector2(0.0, -15.0 - bob), 6.0, Color("d3ac8b"))
	draw_rect(Rect2(at.x - 6.0, at.y - 9.0 - bob, 12.0, 18.0), clothing)
	var leg_swing := gait * 4.0
	draw_line(at + Vector2(-3.0, 8.0), at + Vector2(-5.0 - leg_swing, 18.0), Color("2c2d31"), 2.5)
	draw_line(at + Vector2(3.0, 8.0), at + Vector2(5.0 + leg_swing, 18.0), Color("2c2d31"), 2.5)

func _supervisor_catch_progress() -> float:
	if _beat != 1 or _climb_steps < 3 or _supervisor_catch_elapsed < 0.0:
		return 0.0
	return clampf(_supervisor_catch_elapsed / SUPERVISOR_CATCH_DURATION, 0.0, 1.0)

func _rescue_camera_scale(progress: float) -> float:
	return 1.0 + 0.045 * sin(clampf(progress, 0.0, 1.0) * PI)

func _draw_supervisor_support(panel_origin: Vector2, climber_at: Vector2, progress: float) -> void:
	var ease := 1.0 - pow(1.0 - progress, 2.0)
	var shoulder := panel_origin + Vector2(326, 78)
	var elbow := (panel_origin + Vector2(315, 100)).lerp(panel_origin + Vector2(305, 111), ease)
	var wrist_target := climber_at + Vector2(7, -13) * 1.35
	var wrist := (panel_origin + Vector2(327, 91)).lerp(wrist_target, ease)
	# The supervising disciple's sleeve reaches from the safe ledge and steadies Han's wrist.
	draw_line(shoulder, elbow, Color("51483f"), 8.0, true)
	draw_line(elbow, wrist, Color("51483f"), 7.0, true)
	draw_line(shoulder + Vector2(-1, 2), elbow + Vector2(-1, 2), Color("b9a27d"), 1.4, true)
	draw_circle(wrist, 4.0, Color("d3ac8b"))
	if progress > 0.72:
		draw_arc(wrist, 7.0, -0.8, 0.8, 12, Color("f3d39a", (progress - 0.72) * 0.55), 1.5, true)

func _draw_climbing_disciple(at: Vector2, phase: float, grip_flash: float, catch_progress: float) -> void:
	var figure_scale := 1.35
	var alternating_reach := sin(phase) * (1.0 - catch_progress * 0.75)
	var leg_swing := sin(phase * 0.8) * 4.0
	if grip_flash > 0.0:
		draw_circle(at + Vector2(2, -7) * figure_scale, 18.0, Color("f3d39a", 0.1 + grip_flash * 0.24))
	draw_circle(at + Vector2(-1, -14) * figure_scale, 7.0, Color("d3ac8b"))
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(-7, -8) * figure_scale, at + Vector2(5, -9) * figure_scale,
		at + Vector2(8, 5) * figure_scale, at + Vector2(-5, 6) * figure_scale
	]), Color("745542"))
	# The forward hand catches the rope while the rear arm and legs alternate through the climb.
	var forward_hand := at + Vector2(11.0, -13.0 - alternating_reach * 4.0) * figure_scale
	draw_line(at + Vector2(4, -6) * figure_scale, forward_hand, Color("d3ac8b"), 2.5 * figure_scale)
	draw_circle(forward_hand, 2.2, Color("f0d5ad"))
	draw_line(at + Vector2(-4, -6) * figure_scale,
		at + Vector2(-11.0, -13.0 + alternating_reach * 4.0) * figure_scale, Color("d3ac8b"), 2.5 * figure_scale)
	draw_line(at + Vector2(-3, 5) * figure_scale,
		at + Vector2(-8.0 - leg_swing, 16) * figure_scale, Color("2c2d31"), 3.0 * figure_scale)
	draw_line(at + Vector2(4, 5) * figure_scale,
		at + Vector2(9.0 + leg_swing, 13) * figure_scale, Color("2c2d31"), 3.0 * figure_scale)
