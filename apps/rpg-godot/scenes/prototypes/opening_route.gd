extends Node2D
## PROTO_NON_CANON: spatial traversal study only; no story outcome, reward, or durable state.
## Reuses PlayerEntity and the project move_* bindings. This is not the finished module.

const PLAYER = preload("res://entities/player/player.tscn")
const START := Vector2(70, 280)
const CLIMB_BASE := Vector2(206, 300)
const CLIMB_TOP := Vector2(206, 66)
const CLIMB_HEIGHT := CLIMB_BASE.y - CLIMB_TOP.y
const LANDINGS := [CLIMB_TOP, Vector2(360, 130), Vector2(560, 85)]
const SAFE_HOLD_PROGRESS := 0.42
const LOOSE_HOLD_PROGRESS := 0.64
const CLIMB_SPEED := 72.0
const GRIP_CLIMB_DRAIN := 0.34
const GRIP_FAST_DRAIN := 0.48
const GRIP_HANG_DRAIN := 0.12
const GRIP_REST_RATE := 0.60
const SLIP_GRIP_THRESHOLD := 0.40
const FALL_SECONDS := 0.42
const FALL_TIME_COST := 2.0

var player: PlayerEntity
var landing := 0
var elapsed := 0.0
var finished := false
var status: Label
var _climb_gate: StaticBody2D
var _climb_gate_collision: CollisionShape2D
var _climbing := false
var _falling := false
var _loose_hold_cleared := false
var _fall_elapsed := 0.0
var _fall_from_y := 0.0
var _fall_to_y := 0.0
var _climb_progress := 0.0
var _last_safe_progress := 0.0
var _grip := 1.0
var _strain := 0.0
var _last_notice := ""
var _previous_save_override := ""
var _debugger_input_was_enabled := false

func _ready() -> void:
	if not OS.is_debug_build():
		get_tree().quit(1)
		return
	# The scene is a private debug prototype. Keep any accidental save call on an isolated slot.
	_previous_save_override = SaveFileManager.test_save_file_path
	SaveFileManager.test_save_file_path = "user://opening-route-prototype/save.tres"
	_debugger_input_was_enabled = Debugger.is_processing_unhandled_key_input()
	Debugger.set_process_unhandled_key_input(false)
	_wall(Rect2(0, 40, 640, 12), Color("6d7f73"))
	_wall(Rect2(0, 330, 640, 30), Color("6d7f73"))
	_wall(Rect2(0, 40, 12, 290), Color("6d7f73"))
	_wall(Rect2(628, 40, 12, 290), Color("6d7f73"))
	_wall(Rect2(140, 52, 35, 160), Color("829185"))
	_wall(Rect2(285, 180, 35, 150), Color("829185"))
	_wall(Rect2(430, 52, 35, 145), Color("829185"))
	_build_climb_face()
	player = PLAYER.instantiate()
	player.position = START
	add_child(player)
	player.remove_from_group("save")
	# This movement study has no combat health loop; keep the inherited heart strip out of its HUD.
	if player.health_controller != null and player.health_controller.hp_bar != null:
		player.health_controller.hp_bar.hide()
	# The state machine manually dispatches active child States, so clear the prototype's
	# action list instead of relying on Node.process_mode to suppress attack/jump.
	var actions := player.get_node("StateMachine/move/input_actions") as StateInputListener
	var prototype_actions: Array[InputAction] = []
	actions.input_actions = prototype_actions
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := Panel.new()
	panel.name = "PrototypeStatusPanel"
	panel.position = Vector2(340, 256)
	panel.size = Vector2(290, 96)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("253731e8")
	panel_style.border_color = Color("a8b797")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(4)
	panel.add_theme_stylebox_override("panel", panel_style)
	layer.add_child(panel)
	status = Label.new()
	status.name = "PrototypeStatus"
	status.position = Vector2(350, 262)
	status.add_theme_color_override("font_color", Color("f1eedb"))
	status.add_theme_font_size_override("font_size", 11)
	status.autowrap_mode = TextServer.AUTOWRAP_OFF
	status.size = Vector2(272, 84)
	layer.add_child(status)
	_refresh()
	queue_redraw()

func _exit_tree() -> void:
	# Restore global debug/save behavior only after leaving this private prototype.
	SaveFileManager.test_save_file_path = _previous_save_override
	if is_instance_valid(Debugger):
		Debugger.set_process_unhandled_key_input(_debugger_input_was_enabled)

func _wall(rect: Rect2, color: Color) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = rect.get_center()
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	body.add_child(collision)
	var fill := Polygon2D.new()
	var h := rect.size / 2.0
	fill.polygon = PackedVector2Array([Vector2(-h.x, -h.y), Vector2(h.x, -h.y), h, Vector2(-h.x, h.y)])
	fill.color = color
	body.add_child(fill)
	add_child(body)
	return body

func _build_climb_face() -> void:
	# The narrow solid wall blocks walking around the obstacle. The player climbs its
	# near face; only a successful traversal opens the exit at the upper lip.
	_climb_gate = _wall(Rect2(220, 52, 20, 266), Color("455d58"))
	_climb_gate.name = "ClimbableRockFace"
	_climb_gate_collision = _climb_gate.get_child(0) as CollisionShape2D
	var face_marks := Polygon2D.new()
	face_marks.name = "HandholdMarks"
	face_marks.polygon = PackedVector2Array([
		Vector2(-7, -112), Vector2(2, -108), Vector2(-1, -103), Vector2(-10, -107),
		Vector2(5, -45), Vector2(13, -41), Vector2(11, -36), Vector2(3, -40),
		Vector2(-8, 20), Vector2(1, 24), Vector2(-1, 29), Vector2(-10, 25),
	])
	face_marks.color = Color("b9c4aa")
	_climb_gate.add_child(face_marks)

func _physics_process(delta: float) -> void:
	if player == null or not is_instance_valid(player) or finished:
		return
	elapsed += delta
	if _falling:
		_process_fall(delta)
		_refresh()
		queue_redraw()
		return
	if _climbing:
		_process_climb(delta)
		_refresh()
		queue_redraw()
		return
	if landing == 0 and player.global_position.distance_to(CLIMB_BASE) < 24.0:
		_start_climb()
	elif landing > 0 and player.global_position.distance_to(LANDINGS[landing]) < 20.0:
		landing += 1
		finished = landing == LANDINGS.size()
		queue_redraw()
	_refresh()

func _start_climb() -> void:
	_climbing = true
	_loose_hold_cleared = false
	_climb_progress = 0.0
	_last_safe_progress = 0.0
	_grip = 1.0
	_strain = 0.0
	player.global_position = CLIMB_BASE
	player.velocity = Vector2.ZERO
	player.input_enabled = false
	_last_notice = "接触岩面：按住 ↑ 攀行；到浅台松开方向键恢复握力。"

func _process_climb(delta: float) -> void:
	var direction := 0.0
	if Input.is_action_pressed("move_up"):
		direction = -1.0
	elif Input.is_action_pressed("move_down"):
		direction = 1.0
	var fast := Input.is_action_pressed("run")
	var at_safe_hold := absf(_climb_progress - SAFE_HOLD_PROGRESS) <= 0.025 or _climb_progress <= 0.015
	if direction < 0.0:
		var speed := CLIMB_SPEED * (1.35 if fast else 1.0)
		player.velocity = Vector2(0, -speed)
		_grip = maxf(0.0, _grip - (GRIP_FAST_DRAIN if fast else GRIP_CLIMB_DRAIN) * delta)
	elif direction > 0.0:
		player.velocity = Vector2(0, CLIMB_SPEED * 0.8)
		_grip = maxf(0.0, _grip - GRIP_CLIMB_DRAIN * delta)
	else:
		player.velocity = Vector2.ZERO
		if at_safe_hold:
			_grip = minf(1.0, _grip + GRIP_REST_RATE * delta)
			_strain = maxf(0.0, _strain - 0.12 * delta)
		else:
			_grip = maxf(0.0, _grip - GRIP_HANG_DRAIN * delta)
	_climb_progress = clampf((CLIMB_BASE.y - player.global_position.y) / CLIMB_HEIGHT, 0.0, 1.0)
	if _climb_progress >= SAFE_HOLD_PROGRESS - 0.025:
		_last_safe_progress = SAFE_HOLD_PROGRESS
	if not _loose_hold_cleared and _climb_progress >= LOOSE_HOLD_PROGRESS:
		if _grip < SLIP_GRIP_THRESHOLD:
			_begin_fall("握力不足，松动处失手。")
		else:
			_loose_hold_cleared = true
			_last_notice = "稳住松动处，继续攀行。"
	if _falling:
		return
	if _grip <= 0.0:
		_begin_fall("握力耗尽，回到最近安全落脚点。")
	elif _climb_progress >= 0.999:
		_finish_climb()

func _begin_fall(reason: String) -> void:
	_falling = true
	_fall_elapsed = 0.0
	_fall_from_y = player.global_position.y
	_fall_to_y = CLIMB_BASE.y - CLIMB_HEIGHT * _last_safe_progress
	player.velocity = Vector2.ZERO
	_strain = minf(1.0, _strain + 0.35)
	_grip = 0.25
	elapsed += FALL_TIME_COST
	_last_notice = "%s 回落后需重新攀过恢复段；临时负荷增加。" % reason

func _process_fall(delta: float) -> void:
	_fall_elapsed = minf(FALL_SECONDS, _fall_elapsed + delta)
	var t := _fall_elapsed / FALL_SECONDS
	# Ease into the previous secure hold so the failed attempt is visible, not a teleport.
	player.global_position.y = lerpf(_fall_from_y, _fall_to_y, t * t * (3.0 - 2.0 * t))
	player.velocity = Vector2.ZERO
	if _fall_elapsed >= FALL_SECONDS:
		_climb_progress = _last_safe_progress
		_falling = false
		_loose_hold_cleared = false
		_last_notice = "已回到安全落脚点 %.0f%%；松开方向键休整，再按住 ↑ 重走恢复段。" % (_last_safe_progress * 100.0)

func _finish_climb() -> void:
	_climbing = false
	player.velocity = Vector2.ZERO
	player.input_enabled = true
	_climb_gate.visible = false
	_climb_gate_collision.set_deferred("disabled", true)
	landing = 1
	_last_notice = "抵达上方安全落脚点；路线继续。"

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		player.global_position = START
		player.velocity = Vector2.ZERO
		player.input_enabled = true
		_climb_gate.visible = true
		_climb_gate_collision.set_deferred("disabled", false)
		landing = 0
		elapsed = 0.0
		finished = false
		_climbing = false
		_falling = false
		_loose_hold_cleared = false
		_climb_progress = 0.0
		_last_safe_progress = 0.0
		_grip = 1.0
		_strain = 0.0
		_last_notice = "路线已重置。"
		_refresh()
		queue_redraw()

func _refresh() -> void:
	if status == null:
		return
	if _falling:
		status.text = "NON_CANON · 回落中\n握力暂不可恢复 · R 重试\n握力 %.0f%% · 负荷 %.0f%% · 路线 %.0f%%\n安全点 %.0f%% · %.1fs" % [
			_grip * 100.0, _strain * 100.0, _climb_progress * 100.0, _last_safe_progress * 100.0, elapsed
		]
	elif _climbing:
		var hold_text := "浅台可休整" if absf(_climb_progress - SAFE_HOLD_PROGRESS) <= 0.025 else "安全点 %.0f%%" % (_last_safe_progress * 100.0)
		status.text = "NON_CANON · 攀行原型\n↑攀登 / ↓退回 · Shift 加速 · R 重试\n握力 %.0f%% · 负荷 %.0f%% · 路线 %.0f%%\n%s · %.1fs" % [
			_grip * 100.0, _strain * 100.0, _climb_progress * 100.0, hold_text, elapsed
		]
	else:
		var next_step := "靠近岩面进入接触区" if landing == 0 else "继续前往落脚点 %d/3" % (landing + 1)
		status.text = "NON_CANON · 开篇攀行原型\n方向键移动 · 岩面 ↑攀登 · 松开休整\n%s · 落脚点 %d/3 · %.1fs\n%s" % [
			next_step, landing, elapsed,
			"路线抵达（无剧情/奖励/存档）" if finished else (_last_notice if _last_notice != "" else "R 重试路线")
		]

func _draw() -> void:
	# Route texture is intentionally geometric. The design card's actual artwork remains unapproved.
	# Draw the prototype backdrop locally instead of changing the game's global clear color.
	draw_rect(Rect2(0, 0, 640, 360), Color("e6e7df"))
	draw_line(CLIMB_BASE, CLIMB_TOP, Color("d0c4a0"), 3.0, true)
	var safe_hold := Vector2(CLIMB_BASE.x, CLIMB_BASE.y - CLIMB_HEIGHT * SAFE_HOLD_PROGRESS)
	draw_circle(safe_hold, 8.0, Color("d8bd78"))
	draw_circle(safe_hold, 12.0, Color("566b5e"), false, 2.0)
	if _climbing or _falling:
		var actor_mark := Vector2(CLIMB_BASE.x, player.global_position.y)
		draw_circle(actor_mark, 5.0, Color("e59b50"))
	for i in range(LANDINGS.size()):
		var point: Vector2 = LANDINGS[i]
		var color := Color("306a89") if i == landing else (Color("75937c") if i < landing else Color("aabcb1"))
		draw_circle(point, 13.0, color)
		draw_circle(point, 18.0, Color("306a89"), false, 2.0)
