class_name FRMTrainingDummy
extends Node2D
## Collision-ready straw target for the CH0006 basic-form practice adaptation.

const TARGET_PANEL_SIZE := Vector2(176.0, 76.0)
const TARGET_PANEL_COMPLETED_SIZE := Vector2(176.0, 40.0)
const TARGET_PANEL_OFFSET := Vector2(16.0, -96.0)
const TARGET_PANEL_SCALE := Vector2(0.70, 0.70)
const TARGET_PANEL_REVEAL_RADIUS := 180.0
const ATTACK_FEEDBACK_SECONDS := 1.8
const DISTANCE_REFRESH_SECONDS := 0.12
const HIT_FEEDBACK_SECONDS := 0.22
const FINISH_SETTLE_SECONDS := 0.62
const HIT_SQUASH_SECONDS := 0.07
const HIT_SQUASH_X_SCALE := 1.12
const HIT_SQUASH_Y_SCALE := 0.84
const HIT_REBOUND_SCALE := 0.045
const HIT_TINT := Color("fff0bd")
const INTERNAL_DOT05_SHA256 := "ba4cd2e2296a5fc1d8811f2bbccbd6588a02a1036d862b46e50a1f189138393b"
const INTERNAL_STRAW_B_SHA256 := "af206a28d1eab79432467a9781ef7414259bdfa185e61bd6916145cde075d8d2"
const INTERNAL_DOT05_IMAGE_SIZE := Vector2i(96, 96)
const INTERNAL_DOT05_PATH := "res://internal_art/dot05/straw_target_96.png"
const INTERNAL_STRAW_B_PATH := "res://internal_art/straw_ink_b/straw_target_96.png"

var _health: HealthController
var _player: PlayerEntity
var _title_label: Label
var _status_label: Label
var _health_bar: ProgressBar
var _attack_hint_label: Label
var _basic_practice_completed := false
var _practice_gear_ready := false
var _interact_binding := "E"
var _practice_encounter_active := false
var _feedback_time := 0.0
var _distance_refresh_time := 0.0
var _last_hp := 0
var _attack_serial := 0
var _attack_pending := false
var _attack_hit := false
var _hit_flash_tween: Tween
var _hit_feedback_remaining := 0.0
var _hit_feedback_elapsed := 0.0
var _finish_settle_elapsed := -1.0
var _internal_dot05_texture: Texture2D

func _ready() -> void:
	# Share the entity Y sort with Han so a player standing south of the straw
	# target remains visible in front of it during close practice.
	z_index = 0
	_load_internal_dot05_texture()
	_health = get_node_or_null("HealthController") as HealthController
	if _health != null:
		_last_hp = _health.hp
		_health.hp_changed.connect(_on_hp_changed)
	if not Globals.player_added_to_scene.is_connected(_on_player_added):
		Globals.player_added_to_scene.connect(_on_player_added)
	_create_target_panel()
	_refresh_health_display()
	call_deferred("_connect_player")
	queue_redraw()

func _exit_tree() -> void:
	if Globals.player_added_to_scene.is_connected(_on_player_added):
		Globals.player_added_to_scene.disconnect(_on_player_added)
	if _player != null and is_instance_valid(_player) \
		and _player.action_performed.is_connected(_on_player_action_performed):
		_player.action_performed.disconnect(_on_player_action_performed)

func set_basic_practice_completed(completed: bool) -> void:
	_basic_practice_completed = completed
	_refresh_health_display()
	_refresh_distance_copy()
	queue_redraw()

func set_practice_gear_ready(ready: bool, interact_binding: String = "E") -> void:
	_practice_gear_ready = ready
	_interact_binding = interact_binding if not interact_binding.is_empty() else "E"
	_refresh_health_display()
	_refresh_distance_copy()

func set_practice_encounter_active(active: bool) -> void:
	_practice_encounter_active = active
	_refresh_target_panel_visibility()

func _process(delta: float) -> void:
	if _hit_feedback_remaining > 0.0:
		_hit_feedback_remaining = maxf(0.0, _hit_feedback_remaining - delta)
		_hit_feedback_elapsed += delta
		queue_redraw()
	if _finish_settle_elapsed >= 0.0 and _finish_settle_elapsed < FINISH_SETTLE_SECONDS:
		_finish_settle_elapsed = minf(FINISH_SETTLE_SECONDS, _finish_settle_elapsed + delta)
		queue_redraw()
	if _player == null or not is_instance_valid(_player) or not _player.is_inside_tree():
		_connect_player()
	if _feedback_time > 0.0:
		_feedback_time = maxf(0.0, _feedback_time - delta)
	_distance_refresh_time -= delta
	if _distance_refresh_time <= 0.0:
		_distance_refresh_time = DISTANCE_REFRESH_SECONDS
		_refresh_target_panel_visibility()
		if _feedback_time <= 0.0:
			_refresh_distance_copy()

func _draw() -> void:
	var strength := clampf(_hit_feedback_remaining / HIT_FEEDBACK_SECONDS, 0.0, 1.0)
	var impact_phase := 1.0 - strength
	var recoil := sin(_hit_feedback_elapsed * TAU * 13.0) * 3.0 * strength
	var finish_progress := clampf(_finish_settle_elapsed / FINISH_SETTLE_SECONDS, 0.0, 1.0) if _finish_settle_elapsed >= 0.0 else 0.0
	var offset := Vector2(recoil, finish_progress * 8.0)
	var straw := Color("c3a16a").lerp(HIT_TINT, strength * 0.78)
	var ring_color := Color("e4bd68") if not _basic_practice_completed and (_health == null or _health.hp > 0) else Color("8b8580")
	draw_circle(Vector2(0, 17), 30.0, Color(ring_color.r, ring_color.g, ring_color.b, 0.18))
	draw_arc(Vector2(0, 17), 31.0, 0.0, TAU, 36, ring_color, 2.0, true)
	var body_scale := _hit_body_draw_scale_at(_hit_feedback_elapsed) if strength > 0.0 else Vector2.ONE
	draw_set_transform(Vector2.ZERO, 0.0, body_scale)
	if strength > 0.0:
		var head_center := offset + Vector2(0, -15)
		draw_circle(head_center, 24.0, Color(1.0, 0.63, 0.26, 0.20 * strength))
		draw_arc(head_center, 19.0 + impact_phase * 17.0, 0.0, TAU, 24, Color(1.0, 0.83, 0.48, 0.78 * strength), 2.2)
		draw_line(offset + Vector2(-24, -29), offset + Vector2(-31, -34), Color(1.0, 0.88, 0.60, 0.86 * strength), 2.0)
		draw_line(offset + Vector2(24, -29), offset + Vector2(31, -34), Color(1.0, 0.88, 0.60, 0.86 * strength), 2.0)
		for direction: Vector2 in [Vector2(-1.0, -0.45), Vector2(1.0, -0.45), Vector2(-0.8, 0.2), Vector2(0.8, 0.2)]:
			var start_point: Vector2 = head_center + direction * 8.0
			var end_point: Vector2 = start_point + direction * (5.0 + impact_phase * 12.0) + Vector2(0.0, impact_phase * 5.0)
			draw_line(start_point, end_point, Color(1.0, 0.88, 0.60, 0.86 * strength), 2.0)
	if _internal_dot05_texture != null:
		draw_texture_rect(_internal_dot05_texture, Rect2(offset + Vector2(-48, -46), Vector2(96, 96)), false, Color.WHITE.lerp(HIT_TINT, strength * 0.45))
	else:
		draw_rect(Rect2(offset + Vector2(-3, -6), Vector2(6, 48)), Color("66513a").lerp(HIT_TINT, strength * 0.45))
		draw_line(offset + Vector2(-20, -2), offset + Vector2(20, -2), Color("795a3a").lerp(HIT_TINT, strength * 0.65), 5.0)
		draw_line(offset + Vector2(-17, -5), offset + Vector2(15, 0), straw, 3.0)
		draw_line(offset + Vector2(-14, 2), offset + Vector2(18, -4), Color("a47c4d").lerp(HIT_TINT, strength * 0.65), 2.0)
		draw_line(offset + Vector2(-10, -6), offset + Vector2(18, 1), Color("c7ab76").lerp(HIT_TINT, strength * 0.6), 2.0)
		draw_circle(offset + Vector2(0, -15), 19, straw)
		draw_arc(offset + Vector2(0, -15), 19, 0.0, TAU, 22, Color("6d583d").lerp(HIT_TINT, strength * 0.72), 2.0)
		draw_line(offset + Vector2(-12, -23), offset + Vector2(12, -7), Color("8c6c43").lerp(HIT_TINT, strength * 0.82), 2.0)
		draw_line(offset + Vector2(-15, -15), offset + Vector2(12, -11), Color("ddc18a").lerp(HIT_TINT, strength * 0.6), 2.0)
	if _finish_settle_elapsed >= 0.0 and finish_progress < 1.0:
		var fiber_strength := sin(finish_progress * PI)
		for index in range(7):
			var angle := -PI * 0.86 + float(index) * PI * 0.29
			var direction := Vector2.RIGHT.rotated(angle)
			var start_point := offset + Vector2(0.0, -15.0) + direction * 12.0
			var distance := 9.0 + finish_progress * 24.0
			var drift := Vector2(0.0, finish_progress * finish_progress * 20.0)
			var end_point := start_point + direction * distance + drift
			var bend_point := start_point.lerp(end_point, 0.56) + Vector2(0.0, finish_progress * 3.0)
			var fiber_color := Color(0.91, 0.75, 0.47, fiber_strength * 0.96)
			var faded_fiber_color := fiber_color
			faded_fiber_color.a *= 0.84
			draw_line(start_point, bend_point, fiber_color, 2.4)
			draw_line(bend_point, end_point, faded_fiber_color, 1.8)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _load_internal_dot05_texture() -> void:
	if OS.get_environment("FRM_EU01_ART_TRIAL") != "1":
		return
	var straw_b_path := INTERNAL_STRAW_B_PATH
	if not FileAccess.file_exists(straw_b_path):
		straw_b_path = OS.get_executable_path().get_base_dir().path_join("internal_art/straw_ink_b/straw_target_96.png")
	if FileAccess.file_exists(straw_b_path):
		if FileAccess.get_sha256(straw_b_path).to_lower() == INTERNAL_STRAW_B_SHA256:
			var straw_b_image := Image.new()
			if straw_b_image.load(straw_b_path) == OK and straw_b_image.get_size() == INTERNAL_DOT05_IMAGE_SIZE:
				_internal_dot05_texture = ImageTexture.create_from_image(straw_b_image)
				print("FRM_STRAW_B_ART_TRIAL_ACTIVE sha256=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % INTERNAL_STRAW_B_SHA256)
				return
		print("FRM_STRAW_B_ART_TRIAL_DISABLED reason=sha_decode_or_size fallback=dot05")
	var candidate_path := INTERNAL_DOT05_PATH
	if not FileAccess.file_exists(candidate_path):
		candidate_path = OS.get_executable_path().get_base_dir().path_join("internal_art/dot05/straw_target_96.png")
	if not FileAccess.file_exists(candidate_path) or FileAccess.get_sha256(candidate_path).to_lower() != INTERNAL_DOT05_SHA256:
		print("FRM_DOT05_ART_TRIAL_DISABLED reason=missing_or_sha_mismatch fallback=drawn_dummy")
		return
	var image := Image.new()
	if image.load(candidate_path) != OK or image.get_size() != INTERNAL_DOT05_IMAGE_SIZE:
		print("FRM_DOT05_ART_TRIAL_DISABLED reason=decode_or_size fallback=drawn_dummy")
		return
	_internal_dot05_texture = ImageTexture.create_from_image(image)
	print("FRM_DOT05_ART_TRIAL_ACTIVE sha256=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % INTERNAL_DOT05_SHA256)

func _hit_body_draw_scale_at(elapsed_seconds: float) -> Vector2:
	var elapsed := clampf(elapsed_seconds, 0.0, HIT_FEEDBACK_SECONDS)
	if elapsed <= HIT_SQUASH_SECONDS:
		var squash := 1.0 - smoothstep(0.0, HIT_SQUASH_SECONDS, elapsed)
		return Vector2(
			lerpf(1.0, HIT_SQUASH_X_SCALE, squash),
			lerpf(1.0, HIT_SQUASH_Y_SCALE, squash))
	var rebound_progress := clampf(
		(elapsed - HIT_SQUASH_SECONDS) / (HIT_FEEDBACK_SECONDS - HIT_SQUASH_SECONDS), 0.0, 1.0)
	var rebound := sin(rebound_progress * PI) * HIT_REBOUND_SCALE
	return Vector2(1.0 - rebound, 1.0 + rebound)

func _create_target_panel() -> void:
	var panel := PanelContainer.new()
	panel.name = "TrainingTargetPanel"
	panel.position = TARGET_PANEL_OFFSET
	panel.scale = TARGET_PANEL_SCALE
	panel.custom_minimum_size = TARGET_PANEL_SIZE
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", _panel_style())
	panel.visible = not _practice_encounter_active
	add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 2)
	panel.add_child(content)
	_title_label = Label.new()
	_title_label.name = "TargetTitle"
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 13)
	_title_label.add_theme_color_override("font_color", Color("fff0c5"))
	content.add_child(_ignore_input(_title_label))
	_health_bar = ProgressBar.new()
	_health_bar.name = "TargetHealthBar"
	_health_bar.custom_minimum_size = Vector2(156.0, 9.0)
	_health_bar.show_percentage = false
	_health_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_health_bar.add_theme_stylebox_override("background", _bar_style(Color("423c32")))
	_health_bar.add_theme_stylebox_override("fill", _bar_style(Color("d26e50")))
	content.add_child(_health_bar)
	_status_label = Label.new()
	_status_label.name = "TargetStatus"
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_font_size_override("font_size", 11)
	_status_label.add_theme_color_override("font_color", Color("e8e0d0"))
	_status_label.add_theme_color_override("font_outline_color", Color(0.05, 0.045, 0.035, 0.95))
	_status_label.add_theme_constant_override("outline_size", 2)
	content.add_child(_ignore_input(_status_label))
	_attack_hint_label = Label.new()
	_attack_hint_label.name = "TargetAttackHint"
	_attack_hint_label.text = _practice_action_copy()
	_attack_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_attack_hint_label.add_theme_font_size_override("font_size", 11)
	_attack_hint_label.add_theme_color_override("font_color", Color("d8c69e"))
	content.add_child(_ignore_input(_attack_hint_label))

func _ignore_input(control: Control) -> Control:
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	control.focus_mode = Control.FOCUS_NONE
	return control

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.075, 0.07, 0.94)
	style.border_color = Color("d3ab5c")
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	style.content_margin_left = 8.0
	style.content_margin_top = 4.0
	style.content_margin_right = 8.0
	style.content_margin_bottom = 4.0
	return style

func _bar_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(3)
	return style

func _on_player_added(player: PlayerEntity) -> void:
	if player != null and player.player_id == 1:
		call_deferred("_connect_player_after_add")

func _connect_player_after_add() -> void:
	await get_tree().process_frame
	_connect_player()

func _connect_player() -> void:
	var candidate := Globals.get_player(1) as PlayerEntity
	if candidate == null or not is_instance_valid(candidate):
		return
	if _player == candidate:
		_refresh_distance_copy()
		return
	if _player != null and is_instance_valid(_player) and _player != candidate \
		and _player.action_performed.is_connected(_on_player_action_performed):
		_player.action_performed.disconnect(_on_player_action_performed)
	_player = candidate
	if not _player.action_performed.is_connected(_on_player_action_performed):
		_player.action_performed.connect(_on_player_action_performed)
	_refresh_distance_copy()

func _refresh_health_display() -> void:
	if not is_instance_valid(_title_label) or _health == null:
		_apply_target_panel_density()
		return
	if _basic_practice_completed:
		_title_label.text = "草人练习已完成 · 可修习口诀"
		_title_label.add_theme_font_size_override("font_size", 11)
		_health_bar.hide()
		_status_label.hide()
		if is_instance_valid(_attack_hint_label):
			_attack_hint_label.text = "基础动作已记录"
		_apply_target_panel_density()
		return
	_title_label.text = "练习草人 · HP %d/%d" % [_health.hp, _health.max_hp]
	_title_label.add_theme_font_size_override("font_size", 13)
	_health_bar.max_value = maxi(1, _health.max_hp)
	_health_bar.value = _health.hp
	_health_bar.show()
	_status_label.show()
	if is_instance_valid(_attack_hint_label):
		_attack_hint_label.text = _practice_action_copy()
	_apply_target_panel_density()

func _apply_target_panel_density() -> void:
	var panel := get_node_or_null("TrainingTargetPanel") as Control
	if panel == null:
		return
	var panel_size := TARGET_PANEL_COMPLETED_SIZE if _basic_practice_completed else TARGET_PANEL_SIZE
	panel.custom_minimum_size = panel_size
	panel.size = panel_size
	_refresh_target_panel_visibility()
	if is_instance_valid(_attack_hint_label):
		_attack_hint_label.visible = not _basic_practice_completed
	if is_instance_valid(_status_label):
		_status_label.visible = not _basic_practice_completed


func _refresh_target_panel_visibility() -> void:
	var panel := get_node_or_null("TrainingTargetPanel") as Control
	if panel == null:
		return
	var player_nearby := not is_instance_valid(_player) \
		or _player.global_position.distance_to(global_position) <= TARGET_PANEL_REVEAL_RADIUS
	panel.visible = player_nearby and not _practice_encounter_active \
		and not _completed_guidance_is_superseded()


func _completed_guidance_is_superseded() -> bool:
	if not _basic_practice_completed:
		return false
	var entities := get_parent()
	var level := entities.get_parent() if entities != null else null
	if level == null:
		return false
	var campaign: Variant = level.get("campaign")
	if campaign == null or not campaign.has_method("has_flag"):
		return false
	# Finding the bottle advances the player's current objective beyond basic practice,
	# even while the story HUD still reports the wider first chapter.
	return bool(campaign.call("has_flag", "frm_green_bottle_found"))

func _refresh_distance_copy() -> void:
	if not is_instance_valid(_status_label) or _health == null:
		return
	_refresh_target_panel_visibility()
	if _basic_practice_completed:
		_status_label.text = "进度已保存 · 可继续口诀修习"
		return
	if _health.hp <= 0:
		_status_label.text = "练习完成 · 基础动作已完成"
		return
	if not _practice_gear_ready:
		if _player != null and is_instance_valid(_player):
			var distance := _player.global_position.distance_to(global_position)
			_status_label.text = "距你 %d px · 靠近后按 %s" % [
				roundi(distance), _interact_binding]
		else:
			_status_label.text = "靠近后按 %s" % _interact_binding
		return
	if _player == null or not is_instance_valid(_player):
		_status_label.text = "靠近草人后，面向它按 A"
		return
	var distance := _player.global_position.distance_to(global_position)
	var distance_copy := "%d px" % roundi(distance)
	var approach_copy := "走近后面向它按 A" if distance > 42.0 else "面向草人按 A"
	_status_label.text = "距你 %s · %s" % [distance_copy, approach_copy]

func _practice_action_copy() -> String:
	return "面向草人按 A" if _practice_gear_ready else "先靠近按 %s 领取练习木条" % _interact_binding

func _on_player_action_performed(action: String) -> void:
	if _health == null or _health.hp <= 0:
		return
	if action == "attack":
		_attack_serial += 1
		_attack_pending = true
		_attack_hit = false
		_set_feedback("挥击中 · 正在判断命中", 0.7)
	elif action.is_empty() and _attack_pending and _player != null and not _player.is_attacking:
		call_deferred("_resolve_player_attack", _attack_serial)

func _resolve_player_attack(serial: int) -> void:
	if serial != _attack_serial or not _attack_pending:
		return
	_attack_pending = false
	if _attack_hit or _health == null or _health.hp <= 0:
		return
	_set_feedback("挥空 · 走近并面向草人再按 A", ATTACK_FEEDBACK_SECONDS)

func _on_hp_changed(value: int) -> void:
	var damage := maxi(0, _last_hp - value)
	_last_hp = value
	if damage > 0 and value <= 0:
		_finish_settle_elapsed = 0.0
	if _basic_practice_completed:
		_refresh_health_display()
		_refresh_distance_copy()
		if damage > 0:
			_play_hit_flash()
		queue_redraw()
		return
	_refresh_health_display()
	if damage > 0:
		_attack_hit = _attack_pending
		if value <= 0:
			_set_feedback("命中 · 练习完成", ATTACK_FEEDBACK_SECONDS)
		else:
			_set_feedback("命中 −%d · 草人剩余 HP %d/%d" % [damage, value, _health.max_hp], ATTACK_FEEDBACK_SECONDS)
		_play_hit_flash()
	else:
		_refresh_distance_copy()
	queue_redraw()

func _set_feedback(copy: String, seconds: float) -> void:
	if not is_instance_valid(_status_label):
		return
	_status_label.text = copy
	_feedback_time = seconds

func _play_hit_flash() -> void:
	_hit_feedback_remaining = HIT_FEEDBACK_SECONDS
	_hit_feedback_elapsed = 0.0
	queue_redraw()
	if is_instance_valid(_hit_flash_tween) and _hit_flash_tween.is_running():
		_hit_flash_tween.kill()
	modulate = Color(1.0, 0.68, 0.5, 1.0)
	_hit_flash_tween = create_tween()
	_hit_flash_tween.tween_property(self, "modulate", Color.WHITE, 0.24)

