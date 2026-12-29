extends Node2D
## GAMEPLAY_ADAPTATION for the normal CH0011-14 bottle route.
## It reads existing Host flags/counter, adds no saved state, and invokes the existing Host action only after the player tracks a light point.

const BOTTLE_NIGHT_TARGET := "bottle_night"
const OTHER_SPELLS_TARGET := "attempt_other_spells"
const BOTTLE_EVENT := "frm_event_mysterious_bottle_sealed"
const BOTTLE_STORY_FLAG := "frm.story.mysterious_bottle.sealed_observed"
const GREEN_DROP_FLAG := "frm_bottle_green_drop_seen"
const FOUR_YEARS_FLAG := "frm_four_years_later"
const OTHER_SPELLS_SAFE_POSITION := Vector2(520, 165)
const OTHER_SPELLS_OPTIONAL_COPY := "可选：尝试其余入门法术（仍未掌握）"
const NIGHT_DIRECTIONS: Array[Vector2] = [
	Vector2.UP, Vector2(1, -1), Vector2.RIGHT, Vector2(1, 1),
	Vector2.DOWN, Vector2(-1, 1), Vector2.LEFT, Vector2(-1, -1),
]
const NIGHT_DIRECTION_COPY: Array[String] = ["北侧", "东北侧", "东侧", "东南侧", "南侧", "西南侧", "西侧", "西北侧"]
const LIGHT_OFFSET := 50.0
const LIGHT_TOLERANCE := 17.0
const REQUIRED_OBSERVE_SECONDS := 0.72
const BETWEEN_NIGHTS_SECONDS := 0.85
const OBSERVATION_TIMEOUT_SECONDS := 20.0
const SYNC_INTERVAL := 0.12
const AUTO_CONTINUE_RADIUS := LIGHT_OFFSET - 8.0
const NIGHT_AMBIENCE_COLOR := Color(0.80, 0.86, 1.0, 1.0)
const NIGHT_AMBIENCE_FADE_SECONDS := 0.30

var _world: FRMWorldLevel
var _night_target: Dictionary = {}
var _original_night_action: Callable
var _night_action_installed := false
var _spells_target_repositioned := false
var _observation_active := false
var _night_sequence_started := false
var _active_night_index := -1
var _correct_position_seconds := 0.0
var _observation_elapsed := 0.0
var _between_nights_seconds := 0.0
var _pulse_time := 0.0
var _sync_elapsed := 0.0
var _status_layer: CanvasLayer
var _status_panel: PanelContainer
var _status_label: Label
var _night_ambience_modulate: CanvasModulate
var _night_light: PointLight2D
var _night_ambience_original_color := Color.WHITE
var _night_ambience_weight := 0.0
var _night_ambience_target_weight := 0.0

func _ready() -> void:
	# Observation time must stop with the game's pause menu.
	process_mode = Node.PROCESS_MODE_PAUSABLE
	z_index = 14
	_world = get_parent() as FRMWorldLevel
	_build_status_indicator()
	set_process(true)
	call_deferred("_sync_route_components")

func _process(delta: float) -> void:
	if _world == null or not is_instance_valid(_world):
		return
	if _world.map_id != "frm_map_shenshou_valley":
		_set_night_ambience_target(false)
		_advance_night_ambience(delta)
		if is_instance_valid(_night_light):
			_night_light.enabled = false
		return
	_set_night_ambience_target(_observation_active)
	_advance_night_ambience(delta)
	_update_night_light()
	_sync_elapsed += delta
	if _sync_elapsed >= SYNC_INTERVAL:
		_sync_elapsed = 0.0
		_sync_route_components()
	if _between_nights_seconds > 0.0:
		_between_nights_seconds = maxf(0.0, _between_nights_seconds - delta)
	if not _observation_active:
		_try_auto_start_next_night()
		if not _observation_active:
			_update_idle_status()
			return
	_pulse_time += delta
	_observation_elapsed += delta
	var player := Globals.get_player(1) as PlayerEntity
	if player == null or not is_instance_valid(player) or _world.campaign == null:
		_cancel_observation("观察中断；夜间记录没有前进。靠近小瓶后可重新开始。")
		return
	if int(_world.campaign.get("bottle_nights_observed")) != _active_night_index:
		_cancel_observation("夜间记录已变化；本次观察结束。")
		return
	if _player_is_within_active_light(player):
		_correct_position_seconds += delta
	else:
		_correct_position_seconds = 0.0
	if _observation_elapsed >= OBSERVATION_TIMEOUT_SECONDS:
		_cancel_observation("光点散开了；本夜未记录。重新按 E 可再观察。")
		return
	_update_active_status()
	queue_redraw()
	if _correct_position_seconds >= REQUIRED_OBSERVE_SECONDS:
		_complete_observation()

func _exit_tree() -> void:
	_observation_active = false
	_night_ambience_target_weight = 0.0
	_night_ambience_weight = 0.0
	if is_instance_valid(_night_ambience_modulate):
		_night_ambience_modulate.color = _night_ambience_original_color
	if is_instance_valid(_night_light):
		_night_light.queue_free()
	if _night_action_installed and is_instance_valid(_world):
		var target := _world._target_by_id(BOTTLE_NIGHT_TARGET)
		if not target.is_empty():
			target["action"] = _original_night_action

func get_observation_point_position() -> Vector2:
	if not _observation_active or _active_night_index < 0 or _active_night_index >= NIGHT_DIRECTIONS.size():
		return Vector2.ZERO
	var target := _world._target_by_id(BOTTLE_NIGHT_TARGET) if is_instance_valid(_world) else {}
	if target.is_empty():
		return Vector2.ZERO
	return target.position + NIGHT_DIRECTIONS[_active_night_index].normalized() * LIGHT_OFFSET

func get_observation_direction_copy() -> String:
	if _active_night_index < 0 or _active_night_index >= NIGHT_DIRECTION_COPY.size():
		return ""
	return NIGHT_DIRECTION_COPY[_active_night_index]

func _set_night_ambience_target(active: bool) -> void:
	if active and not is_instance_valid(_night_ambience_modulate):
		_night_ambience_modulate = _world.get_node_or_null("BottleNightAmbient") as CanvasModulate
		if not is_instance_valid(_night_ambience_modulate):
			_night_ambience_modulate = CanvasModulate.new()
			_night_ambience_modulate.name = "BottleNightAmbient"
			_night_ambience_modulate.color = Color.WHITE
			_world.add_child(_night_ambience_modulate)
		_night_ambience_original_color = _night_ambience_modulate.color
	_night_ambience_target_weight = 1.0 if active else 0.0

func _advance_night_ambience(delta: float) -> void:
	if not is_instance_valid(_night_ambience_modulate):
		return
	var blend_step := maxf(delta, 0.0) / NIGHT_AMBIENCE_FADE_SECONDS
	_night_ambience_weight = move_toward(
		_night_ambience_weight, _night_ambience_target_weight, blend_step)
	_night_ambience_modulate.color = _night_ambience_original_color.lerp(
		NIGHT_AMBIENCE_COLOR, _night_ambience_weight)

func _update_night_light() -> void:
	if not _observation_active:
		if is_instance_valid(_night_light):
			_night_light.enabled = false
		return
	if not is_instance_valid(_night_light):
		var gradient := Gradient.new()
		gradient.set_color(0, Color(0.72, 0.85, 1.0, 0.45))
		gradient.set_color(1, Color(0.72, 0.85, 1.0, 0.0))
		var texture := GradientTexture2D.new()
		texture.gradient = gradient
		texture.width = 128
		texture.height = 128
		texture.fill = GradientTexture2D.FILL_RADIAL
		texture.fill_from = Vector2(0.5, 0.5)
		texture.fill_to = Vector2(1.0, 0.5)
		_night_light = PointLight2D.new()
		_night_light.name = "BottleObservationLight"
		_night_light.texture = texture
		_night_light.texture_scale = 1.25
		_night_light.energy = 0.65
		add_child(_night_light)
	_night_light.position = get_observation_point_position()
	_night_light.energy = 0.55 + 0.10 * (0.5 + 0.5 * sin(_pulse_time * TAU * 1.5))
	_night_light.enabled = true

func is_observation_active() -> bool:
	return _observation_active

func _player_is_within_active_light(player: PlayerEntity) -> bool:
	if player == null or not is_instance_valid(player) or _world == null \
		or not is_instance_valid(_world) or not _observation_active:
		return false
	return player.global_position.distance_to(_world.to_global(get_observation_point_position())) <= LIGHT_TOLERANCE

func _sync_route_components() -> void:
	if _world == null or not is_instance_valid(_world) or _world.campaign == null:
		return
	if not _night_action_installed:
		_install_night_action()
	if not _spells_target_repositioned and _world.campaign.has_flag("frm_green_bottle_found") \
		and not _world.campaign.has_flag(FOUR_YEARS_FLAG):
		_reposition_other_spells_target()
	_update_idle_status()

func _install_night_action() -> void:
	_night_target = _world._target_by_id(BOTTLE_NIGHT_TARGET)
	if _night_target.is_empty():
		return
	_original_night_action = _night_target.get("action", Callable()) as Callable
	if not _original_night_action.is_valid():
		return
	_night_target["action"] = Callable(self, "_handle_night_interaction")
	_night_action_installed = true

func _reposition_other_spells_target() -> void:
	var target := _world._target_by_id(OTHER_SPELLS_TARGET)
	if target.is_empty():
		return
	var objective := _world._target_by_id("four_year_passage")
	if objective.is_empty() or target.position.distance_to(objective.position) >= 2.0 * FRMWorldLevel.INTERACT_RANGE:
		_spells_target_repositioned = true
		return
	target["position"] = OTHER_SPELLS_SAFE_POSITION
	target["label"] = OTHER_SPELLS_OPTIONAL_COPY
	_spells_target_repositioned = true
	if is_instance_valid(_world.exploration_map):
		_world.exploration_map._refresh_host_landmarks()
	elif is_instance_valid(_world.map_art):
		_world.map_art.set_landmarks(_world._landmark_data())
	_world._refresh_hud()

func _handle_night_interaction() -> bool:
	if not _night_action_is_ready():
		return bool(_original_night_action.call()) if _original_night_action.is_valid() else false
	if _observation_active:
		_world._show_message("本夜观察仍在进行；跟随地图光圈移动到新光点并停留。重复按 E 不会跳过夜晚。")
		return false
	if _between_nights_seconds > 0.0:
		_world._show_message("白色光点尚未散去；稍后靠近小瓶会自动开始下一夜。")
		return false
	if _night_sequence_started:
		_world._show_message("本轮夜观已开始；留在小瓶附近会自动继续，离开后回来即可，不必重复按 E。")
		return false
	var night_index := int(_world.campaign.get("bottle_nights_observed"))
	if night_index < 0 or night_index >= NIGHT_DIRECTIONS.size():
		return bool(_original_night_action.call()) if _original_night_action.is_valid() else false
	_start_night_observation(night_index, false)
	return true

func _start_night_observation(night_index: int, automatic: bool) -> void:
	_active_night_index = night_index
	_observation_active = true
	_night_sequence_started = true
	_correct_position_seconds = 0.0
	_observation_elapsed = 0.0
	_pulse_time = 0.0
	_set_night_ambience_target(true)
	_update_active_status()
	queue_redraw()
	var start_copy := "夜观自动继续" if automatic else "夜间观察开始"
	_world._show_message("第 %d 夜：%s，白色光点聚在小瓶的%s。跟随地图光圈移动到新光点旁并停留 0.72 秒，记录本夜观察。" % [
		night_index + 1, start_copy, get_observation_direction_copy(),
	])

func _try_auto_start_next_night() -> void:
	if not _night_sequence_started or _between_nights_seconds > 0.0 \
		or not _night_action_is_ready():
		return
	var player := Globals.get_player(1) as PlayerEntity
	var target := _world._target_by_id(BOTTLE_NIGHT_TARGET)
	if player == null or target.is_empty():
		return
	if player.global_position.distance_to(_world.to_global(target.position)) > AUTO_CONTINUE_RADIUS:
		return
	_start_night_observation(int(_world.campaign.get("bottle_nights_observed")), true)

func _night_action_is_ready() -> bool:
	if _world == null or not is_instance_valid(_world) or _world.campaign == null:
		return false
	return _world.campaign.has_flag("frm_bottle_sealed_examined") \
		and not _world.campaign.has_flag(GREEN_DROP_FLAG) \
		and int(_world.campaign.get("bottle_nights_observed")) < NIGHT_DIRECTIONS.size() \
		and _world._host_story_event_committed(BOTTLE_EVENT, BOTTLE_STORY_FLAG) \
		and not _world._story_presentation_active(BOTTLE_EVENT)

func _complete_observation() -> void:
	var expected_night := _active_night_index
	_observation_active = false
	_active_night_index = -1
	_correct_position_seconds = 0.0
	queue_redraw()
	var accepted := bool(_world._observe_bottle_night())
	if not accepted or int(_world.campaign.get("bottle_nights_observed")) != expected_night + 1:
		_night_sequence_started = false
		_set_night_ambience_target(false)
		_world._show_message("Host 未记录本夜；观察次数保持不变。稍后重新按 E。")
		_update_idle_status()
		return
	_between_nights_seconds = BETWEEN_NIGHTS_SECONDS
	_set_night_ambience_target(false)
	_update_idle_status()

func _cancel_observation(copy: String) -> void:
	_observation_active = false
	_night_sequence_started = false
	_active_night_index = -1
	_correct_position_seconds = 0.0
	_observation_elapsed = 0.0
	_set_night_ambience_target(false)
	queue_redraw()
	_world._show_message(copy)
	_update_idle_status()

func _update_idle_status() -> void:
	if _status_panel == null or _world == null or not is_instance_valid(_world) or _world.campaign == null:
		return
	if not _night_action_is_ready():
		_status_panel.hide()
		return
	var completed := int(_world.campaign.get("bottle_nights_observed"))
	_status_panel.show()
	if _observation_active:
		_update_active_status()
	elif completed >= NIGHT_DIRECTIONS.size():
		_status_panel.hide()
	elif _between_nights_seconds > 0.0:
		_status_label.text = "夜观 %d/8 已记录\n白光散去后继续" % completed
	elif _night_sequence_started:
		_status_label.text = "夜观 %d/8 已记录\n靠近小瓶自动续观" % completed
	else:
		_status_label.text = "夜观 %d/8 · 按 E 开始\n跟随光圈并停留" % completed

func _update_active_status() -> void:
	if _status_label == null or not _observation_active:
		return
	var player := Globals.get_player(1) as PlayerEntity
	var progress_copy := "靠近白色亮圈并停留 0.72 秒"
	if _player_is_within_active_light(player):
		var held := minf(_correct_position_seconds, REQUIRED_OBSERVE_SECONDS)
		progress_copy = "亮圈内 %.1f/%.2f 秒" % [held, REQUIRED_OBSERVE_SECONDS]
	var seconds_remaining := maxi(0, ceili(OBSERVATION_TIMEOUT_SECONDS - _observation_elapsed))
	_status_label.text = "第 %d/8 夜 · %s光点\n%s\n窗口剩余 %d 秒" % [
		_active_night_index + 1,
		get_observation_direction_copy(),
		progress_copy,
		seconds_remaining,
	]

func _build_status_indicator() -> void:
	_status_layer = CanvasLayer.new()
	_status_layer.name = "BottleNightHUD"
	_status_layer.layer = 17
	add_child(_status_layer)
	var screen := Control.new()
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_layer.add_child(screen)
	_status_panel = PanelContainer.new()
	_status_panel.name = "ObservationStatus"
	# Keep the night status in the upper-center gap, clear of the eastern route label.
	_status_panel.position = Vector2(300, 78)
	_status_panel.custom_minimum_size = Vector2(176, 60)
	_status_panel.add_to_group("frm_navigation_overlay_obstacle")
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.055, 0.08, 0.10, 0.94)
	panel_style.border_color = Color("9aaed0")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(4)
	panel_style.set_content_margin_all(7)
	_status_panel.add_theme_stylebox_override("panel", panel_style)
	screen.add_child(_status_panel)
	_status_label = Label.new()
	_status_label.add_theme_font_size_override("font_size", 10)
	_status_label.add_theme_color_override("font_color", Color("dce9f3"))
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_panel.add_child(_status_label)
	_status_panel.hide()

func _draw() -> void:
	if not _observation_active:
		return
	var target := _world._target_by_id(BOTTLE_NIGHT_TARGET) if is_instance_valid(_world) else {}
	if target.is_empty():
		return
	var center: Vector2 = target.position
	var light_point := get_observation_point_position()
	var pulse := 0.72 + 0.28 * (0.5 + 0.5 * sin(_pulse_time * TAU * 1.5))
	draw_circle(center, 13.0, Color(0.75, 0.87, 1.0, 0.32))
	draw_circle(center, 5.5, Color("f0f7ff"))
	draw_line(center, light_point, Color(0.035, 0.055, 0.085, 0.92), 5.0, true)
	draw_line(center, light_point, Color(0.82, 0.91, 1.0, 0.96), 2.2, true)
	draw_circle(light_point, 30.0 * pulse, Color(0.72, 0.84, 1.0, 0.24))
	draw_circle(light_point, 16.0 * pulse, Color(0.80, 0.90, 1.0, 0.48))
	draw_circle(light_point, 6.5 * pulse, Color("f5f9ff"))
	draw_arc(light_point, 23.0 * pulse, 0.0, TAU, 40, Color("fff0b3"), 2.5, true)
	draw_arc(light_point, 12.0 * pulse, 0.0, TAU, 32, Color("e0efff"), 1.8, true)
