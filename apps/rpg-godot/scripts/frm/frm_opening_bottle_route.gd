extends FRMWorldLevel
class_name FRMOpeningBottleRoute
## Approved CH10 bottle route, isolated from the legacy CH11+ Valley bottle flow.
## The only durable values are the bounded opening Explore fields on CampaignState.

const ROUTE_MAP_ID := "frm_map_red_water_peak"
const BOTTLE_POSITION := Vector2(890.0, 405.0)
const PLAYER_ENTRY_POSITION := Vector2(106.0, 450.0)
const RETURN_ROUTE_POSITION := Vector2(164.0, 494.0)
const KICK_RADIUS := 50.0
const RETURN_ROOM_SCENE := "res://scenes/levels/frm_opening_bottle_return_room.tscn"
const RETURN_ROOM_MARKER := "BottleRoomFromPeak"
const BOTTLE_TARGET_ID := "opening_ch10_bottle"
const RETURN_TARGET_ID := "opening_ch10_return_room"
const OBSERVATION_KEYS := ["inspect", "shake", "cap"]
const DEFAULT_MAP_PROFILE: FRMMapAnchorProfile = preload("res://resources/maps/frm/frm_opening_bottle_space.tres")
const REQUIRED_MAP_ANCHORS: Array[StringName] = [&"player_entry", &"bottle", &"return_route"]

@export var map_profile: FRMMapAnchorProfile = DEFAULT_MAP_PROFILE

enum PanelMode { CLOSED, PICKUP, OBSERVATION }

var _panel_mode := PanelMode.CLOSED
var _leaves_opened := false
var _leaf_motion_active := false
var _opening_visuals: Node2D
var _leaf_polygons: Array[Polygon2D] = []
var _ground_bottle: Node2D
var _panel: PanelContainer
var _panel_title: Label
var _panel_copy: Label
var _pickup_actions: HBoxContainer
var _observation_actions: HBoxContainer
var _cap_actions: HBoxContainer
var _pickup_button: Button
var _inspect_button: Button
var _shake_button: Button
var _cap_button: Button
var _stow_button: Button
var _stow_actions: HBoxContainer
var _close_button: Button
var _observation_close_button: Button
var _player_input_before_panel := true
var _panel_locks_player := false
var _kick_feedback_timer := 0.0
var _active_map_profile: FRMMapAnchorProfile = DEFAULT_MAP_PROFILE
var _active_map_anchors: Dictionary[StringName, Vector2] = {}


func _ready() -> void:
	process_priority = 110
	if not campaign_world_initialized.is_connected(_on_campaign_world_initialized):
		campaign_world_initialized.connect(_on_campaign_world_initialized, CONNECT_ONE_SHOT)
	super._ready()
	_build_local_bottle_visuals()
	_build_interaction_panel()
	_refresh_bottle_state()
	if _campaign_world_initialized:
		_refresh_bottle_state()


func _exit_tree() -> void:
	_restore_player_input()


func _on_campaign_world_initialized() -> void:
	_refresh_bottle_state()
	_refresh_world_ui()


func _process(delta: float) -> void:
	super._process(delta)
	if map_id != ROUTE_MAP_ID or _panel_mode != PanelMode.CLOSED:
		return
	if _kick_feedback_timer > 0.0:
		_kick_feedback_timer = maxf(0.0, _kick_feedback_timer - delta)
		return
	if _bottle_state() != "none" or not _ch9_host_receipt_ready():
		return
	var player := _current_level_player()
	if player == null or not player.input_enabled:
		return
	if _bottle_trigger_contains(player.global_position):
		_on_bottle_kicked_by_walking(player)


func _input(event: InputEvent) -> void:
	if _panel_mode != PanelMode.CLOSED:
		if event is InputEventKey and event.pressed and not event.echo \
			and event.physical_keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_close_local_panel()
		# Stop this world-level handler, but let Control buttons receive their
		# own mouse/key events during GUI dispatch. Player movement is locked below.
		return
	super._input(event)


func _build_map() -> void:
	super._build_map()
	if map_id != ROUTE_MAP_ID:
		return
	_active_map_profile = _resolved_map_profile()
	_active_map_anchors = _active_map_profile.anchors.duplicate(true)
	var player_entry := _map_anchor(&"player_entry", PLAYER_ENTRY_POSITION)
	var player_start := entities.get_node_or_null("P1") as Node2D
	if player_start != null:
		player_start.position = player_entry
	source_chapters = "BOOK-FRM CH0009–CH0010 · 赤水峰山路与拾瓶"
	# Inherited legacy bottle, night-observation, combat, and later-chapter
	# targets are deliberately not consumed by the normal CH10 route.
	targets.clear()
	_register(BOTTLE_TARGET_ID, "拨开落叶并查看", _map_anchor(&"bottle", BOTTLE_POSITION), Color("c1a77c"), Callable(self, "_interact_bottle"))
	_register(RETURN_TARGET_ID, "带瓶返回住处", _map_anchor(&"return_route", RETURN_ROUTE_POSITION), Color("d2bd8a"), Callable(self, "_return_to_room"))
	_keep_only_peak_arrival()
	var peak_arrival := transfers.get_node_or_null("PeakFromValley") as Node2D
	if peak_arrival != null:
		peak_arrival.position = player_entry
	_add_return_route(_map_anchor(&"return_route", RETURN_ROUTE_POSITION))
	if is_instance_valid(map_art):
		map_art.set_landmarks(_landmark_data())


func _resolved_map_profile() -> FRMMapAnchorProfile:
	if map_profile_error(map_profile).is_empty():
		return map_profile
	push_warning("Opening bottle map profile rejected (%s); using its valid authored default." % map_profile_error(map_profile))
	return DEFAULT_MAP_PROFILE


## Public consumer contract for content tools. Required anchors stay owned by
## this map even if an authored Resource clears its optional required_anchors.
func map_profile_error(candidate: FRMMapAnchorProfile) -> String:
	if candidate == null:
		return "profile_missing"
	if candidate.map_id != StringName(ROUTE_MAP_ID):
		return "map_id_mismatch"
	if candidate.world_bounds != FRMWorldGeometry.PLAYABLE_BOUNDS:
		return "world_bounds_mismatch"
	return candidate.validation_error(REQUIRED_MAP_ANCHORS)


func _map_profile_is_usable(profile: FRMMapAnchorProfile) -> bool:
	return map_profile_error(profile).is_empty()


func _map_anchor(anchor_id: StringName, fallback: Vector2) -> Vector2:
	var value: Variant = _active_map_anchors.get(anchor_id, fallback)
	if typeof(value) != TYPE_VECTOR2:
		return fallback
	var anchor: Vector2 = value
	return anchor if anchor.is_finite() else fallback


## The opening bottle uses a walk-distance trigger (not a new Area2D or quest
## rule); expose its authored center to the map-profile regression.
func _bottle_trigger_contains(world_position: Vector2) -> bool:
	return world_position.is_finite() \
		and world_position.distance_to(to_global(_map_anchor(&"bottle", BOTTLE_POSITION))) <= KICK_RADIUS


func _keep_only_peak_arrival() -> void:
	if not is_instance_valid(transfers):
		return
	for child: Node in transfers.get_children():
		if child.name == "PeakFromValley" and child.is_in_group("destination"):
			continue
		transfers.remove_child(child)
		child.queue_free()


func _add_return_route(position: Vector2) -> void:
	var route := Transfer.new()
	route.name = "Route_opening_ch10_return_room"
	route.position = position
	route.level_path = RETURN_ROOM_SCENE
	route.destination_name = RETURN_ROOM_MARKER
	route.add_to_group("destination")
	transfers.add_child(route)


func _landmark_data() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for target: Dictionary in targets:
		var target_id := str(target.get("id", ""))
		if not _target_is_ready(target_id):
			continue
		result.append({
			"id": target_id,
			"position": target.get("position", Vector2.ZERO),
			"label": str(target.get("label", "")),
			"color": target.get("color", Color("c1a77c")),
		})
	return result


func _target_is_ready(target_id: String) -> bool:
	if map_id != ROUTE_MAP_ID or campaign == null:
		return false
	match target_id:
		BOTTLE_TARGET_ID:
			return _bottle_state() in ["kicked", "picked", "examined"]
		RETURN_TARGET_ID:
			return _bottle_state() == "stowed"
		_:
			return false


func _target_display_label(target: Dictionary) -> String:
	if str(target.get("id", "")) == BOTTLE_TARGET_ID:
		match _bottle_state():
			"kicked": return "拿起小瓶" if _leaves_opened else "拨开落叶"
			"picked": return "继续查看小瓶"
			"examined": return "把小瓶收好"
	return super._target_display_label(target)


func _route_is_open(gate: String) -> bool:
	if map_id == ROUTE_MAP_ID and gate == "return_to_valley":
		return _bottle_state() == "stowed"
	return super._route_is_open(gate)


func _objective_target_id() -> String:
	match _bottle_state():
		"none":
			return ""
		"kicked":
			return BOTTLE_TARGET_ID
		"picked", "examined":
			return BOTTLE_TARGET_ID
		"stowed":
			return RETURN_TARGET_ID
		_:
			return ""


func _objective_copy() -> String:
	match _bottle_state():
		"none": return "沿山路前行；留意脚下与落叶。"
		"kicked": return "脚趾一痛；检查路边被碰开的落叶。"
		"picked", "examined": return "查看、摇晃并尝试旋开瓶盖，再把小瓶收好。"
		"stowed": return "带着仍未打开的小瓶返回住处。"
		_: return "本段路线暂不可用。"


func _mount_exploration_map() -> void:
	# Keep the opening route bounded to its authored mountain map targets.
	return


func _on_bottle_kicked_by_walking(player: PlayerEntity) -> void:
	if player == null or _bottle_state() != "none" or not _ch9_host_receipt_ready():
		return
	if not _set_bottle_state("kicked"):
		_show_message("路边的落叶暂时无法检查；剧情进度没有改变。")
		return
	_kick_feedback_timer = 0.35
	player.stop()
	player.facing = player.global_position.direction_to(to_global(_map_anchor(&"bottle", BOTTLE_POSITION)))
	_show_message("一脚碰上了落叶下的硬物。韩立脚趾一痛；落叶轻轻翻动。")
	_refresh_bottle_state()


func _interact_bottle() -> bool:
	if not _ch9_host_receipt_ready():
		_show_message("前一段恢复尚未得到 Host 确认；拾瓶路线仍未开放。")
		return false
	match _bottle_state():
		"kicked":
			if not _leaves_opened:
				_open_leaves()
			else:
				_open_pickup_panel()
			return true
		"picked", "examined":
			_open_observation_panel()
			return true
		_:
			return false


func _open_leaves() -> void:
	if _leaves_opened or _leaf_motion_active or _bottle_state() != "kicked":
		return
	_leaves_opened = true
	_leaf_motion_active = true
	if _leaf_polygons.is_empty():
		_leaf_motion_active = false
		_refresh_bottle_state()
		_show_message("拨开落叶，里面露出一只沉甸甸、封口完好的小瓶。")
		return
	var tween := create_tween()
	for index in range(_leaf_polygons.size()):
		var leaf := _leaf_polygons[index]
		var offset := Vector2(-1.0 if index % 2 == 0 else 1.0, -1.0) * (20.0 + float(index) * 4.0)
		tween.parallel().tween_property(leaf, "position", leaf.position + offset, 0.34)
	tween.finished.connect(func() -> void:
		_leaf_motion_active = false
		_refresh_bottle_state()
		_show_message("落叶拨开了。小瓶沉甸甸的，封口仍完好。")
	)


func _open_pickup_panel() -> void:
	if _bottle_state() != "kicked" or not _leaves_opened:
		return
	_panel_mode = PanelMode.PICKUP
	_panel_title.text = "落叶下的小瓶"
	_panel_copy.text = "小瓶沉甸甸，封口完好。是否亲手拿起来查看？"
	_pickup_button.show()
	_inspect_button.hide()
	_shake_button.hide()
	_cap_button.hide()
	_stow_button.hide()
	_stow_actions.hide()
	_close_button.show()
	_pickup_actions.show()
	_observation_actions.hide()
	_cap_actions.hide()
	_pickup_button.disabled = false
	_show_local_panel()
	_pickup_button.grab_focus()


func _take_bottle() -> void:
	if _panel_mode != PanelMode.PICKUP or _bottle_state() != "kicked" or not _leaves_opened:
		return
	if not _set_bottle_state("picked"):
		_panel_copy.text = "拾取状态未能记录；瓶子仍在落叶旁。可以稍后重试。"
		return
	_panel_mode = PanelMode.OBSERVATION
	_refresh_observation_panel()
	_refresh_bottle_state()
	_show_message("韩立亲手拾起小瓶。现在还不知道它的来历。")


func _open_observation_panel() -> void:
	if _bottle_state() not in ["picked", "examined"]:
		return
	_panel_mode = PanelMode.OBSERVATION
	_refresh_observation_panel()
	_show_local_panel()
	_inspect_button.grab_focus()


func _refresh_observation_panel() -> void:
	_panel_title.text = "小瓶 · 尚未打开"
	_panel_copy.text = "查看封口与瓶身；轻摇听一听；再试着旋开瓶盖。瓶内仍不可见。"
	_pickup_button.hide()
	_pickup_actions.hide()
	_inspect_button.show()
	_shake_button.show()
	_cap_button.show()
	_observation_actions.show()
	_cap_actions.show()
	_observation_close_button.show()
	var observations := _observations()
	_inspect_button.text = "查看瓶身%s" % _observation_suffix(observations, "inspect")
	_shake_button.text = "轻轻摇晃%s" % _observation_suffix(observations, "shake")
	_cap_button.text = "尝试旋盖%s" % _observation_suffix(observations, "cap")
	var all_observed := _all_observations_complete(observations)
	_stow_button.visible = all_observed
	_stow_button.disabled = not all_observed
	_stow_actions.visible = all_observed
	if all_observed and _bottle_state() == "picked":
		if _set_bottle_state("examined"):
			_panel_copy.text = "瓶身与瓶盖看不出用途。轻摇没有声响，瓶盖打不开。"
	_stow_button.text = "把小瓶收进随身小袋"
	_schedule_panel_layout()


func _record_observation(observation_id: String) -> void:
	if _panel_mode != PanelMode.OBSERVATION or observation_id not in OBSERVATION_KEYS:
		return
	var next := _observations()
	next[observation_id] = true
	if not _set_observations(next):
		_panel_copy.text = "这次观察没有写入进度；可以重新操作。"
		return
	match observation_id:
		"inspect": _panel_copy.text = "瓶身与封口暂看不出用途。"
		"shake": _panel_copy.text = "小瓶很沉，轻轻摇晃后没有听见声响。"
		"cap": _panel_copy.text = "韩立试着旋动瓶盖，瓶盖没有松动。"
	_refresh_observation_panel()
	_refresh_bottle_state()


func _stow_bottle() -> void:
	if _panel_mode != PanelMode.OBSERVATION or not _all_observations_complete(_observations()):
		return
	if _bottle_state() != "examined" and not _set_bottle_state("examined"):
		return
	if not _set_bottle_state("stowed"):
		_panel_copy.text = "小瓶暂时没有收好；可以重试，或稍后继续检查。"
		return
	_panel_mode = PanelMode.CLOSED
	_panel.hide()
	_restore_player_input()
	_refresh_bottle_state()
	_show_message("小瓶已收进随身小袋，仍未打开。沿原路回住处。")


func _return_to_room() -> bool:
	if _bottle_state() != "stowed":
		_show_message("先亲手拾起小瓶、完成必要查看并收好，才能返回住处。")
		return false
	return bool(_request_route("opening_ch10_return_room", "return_to_valley"))


func _show_local_panel() -> void:
	_panel.show()
	_lock_player_input()
	_schedule_panel_layout()


func _schedule_panel_layout() -> void:
	# Let the visible, width-constrained Controls finish their first container
	# sort before measuring their wrapped text. Measuring while hidden reports
	# a zero-width Label minimum and can make the modal taller than the viewport.
	call_deferred("_layout_panel_after_child_sort")


func _layout_panel_after_child_sort() -> void:
	await get_tree().process_frame
	_layout_panel()


func _close_local_panel() -> void:
	if _panel_mode == PanelMode.CLOSED:
		return
	_panel_mode = PanelMode.CLOSED
	_panel.hide()
	_restore_player_input()
	_refresh_world_ui()


func _lock_player_input() -> void:
	var player := _current_level_player()
	if player == null or _panel_locks_player:
		return
	_player_input_before_panel = player.input_enabled
	_panel_locks_player = true
	player.stop()
	player.input_enabled = false


func _restore_player_input() -> void:
	var player := _current_level_player()
	if player != null and _panel_locks_player:
		player.input_enabled = _player_input_before_panel
	_panel_locks_player = false


func _build_interaction_panel() -> void:
	var layer := CanvasLayer.new()
	layer.name = "OpeningBottleInteraction"
	layer.layer = 74
	add_child(layer)
	_panel = PanelContainer.new()
	_panel.name = "BottleInteractionPanel"
	_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_panel.offset_top = -166.0
	_panel.offset_bottom = -10.0
	_panel.offset_left = 10.0
	_panel.offset_right = -10.0
	_panel.custom_minimum_size = Vector2(0.0, 150.0)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.hide()
	_panel.add_theme_stylebox_override("panel", _bottle_panel_style())
	layer.add_child(_panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 6)
	_panel.add_child(layout)
	_panel_title = _make_label("", 16, Color("f0d8a5"))
	layout.add_child(_panel_title)
	_panel_copy = _make_label("", 13, Color("f3eee1"))
	_panel_copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_panel_copy.max_lines_visible = -1
	layout.add_child(_panel_copy)
	var action_rows := VBoxContainer.new()
	action_rows.add_theme_constant_override("separation", 6)
	layout.add_child(action_rows)
	_pickup_actions = HBoxContainer.new()
	_pickup_actions.add_theme_constant_override("separation", 6)
	action_rows.add_child(_pickup_actions)
	_pickup_button = _make_button("拿起小瓶")
	_pickup_button.pressed.connect(_take_bottle)
	_pickup_actions.add_child(_pickup_button)
	_close_button = _make_button("稍后继续")
	_close_button.pressed.connect(_close_local_panel)
	_pickup_actions.add_child(_close_button)
	_observation_actions = HBoxContainer.new()
	_observation_actions.add_theme_constant_override("separation", 6)
	action_rows.add_child(_observation_actions)
	_inspect_button = _make_button("查看瓶身")
	_inspect_button.pressed.connect(_record_observation.bind("inspect"))
	_observation_actions.add_child(_inspect_button)
	_shake_button = _make_button("轻轻摇晃")
	_shake_button.pressed.connect(_record_observation.bind("shake"))
	_observation_actions.add_child(_shake_button)
	_cap_actions = HBoxContainer.new()
	_cap_actions.add_theme_constant_override("separation", 6)
	action_rows.add_child(_cap_actions)
	_cap_button = _make_button("尝试旋盖")
	_cap_button.pressed.connect(_record_observation.bind("cap"))
	_cap_actions.add_child(_cap_button)
	_observation_close_button = _make_button("稍后继续")
	_observation_close_button.pressed.connect(_close_local_panel)
	_cap_actions.add_child(_observation_close_button)
	_stow_actions = HBoxContainer.new()
	_stow_actions.add_theme_constant_override("separation", 6)
	action_rows.add_child(_stow_actions)
	_stow_button = _make_button("把小瓶收进随身小袋")
	_stow_button.pressed.connect(_stow_bottle)
	_stow_actions.add_child(_stow_button)
	if Globals.user_prefs != null:
		apply_accessibility_preferences(Globals.user_prefs.ui_text_scale, Globals.user_prefs.high_contrast_ui)


func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
	if is_instance_valid(_panel) and has_method("_apply_accessibility_to_controls"):
		call("_apply_accessibility_to_controls", _panel, text_scale, high_contrast)
	_schedule_panel_layout()


func _layout_panel() -> void:
	if not is_instance_valid(_panel):
		return
	_panel.offset_left = 10.0
	_panel.offset_right = -10.0
	_panel.offset_bottom = -10.0
	if not _panel.is_visible_in_tree():
		_panel.offset_top = -166.0
		return
	var available_height := maxf(120.0, get_viewport_rect().size.y - 20.0)
	var content_height := maxf(_panel.custom_minimum_size.y, _panel.get_combined_minimum_size().y)
	var panel_height := minf(content_height, available_height * 0.78)
	_panel.offset_top = -panel_height - 10.0


func _make_label(copy: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = copy
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _make_button(copy: String) -> Button:
	var button := Button.new()
	button.text = copy
	button.custom_minimum_size = Vector2(100.0, 34.0)
	button.focus_mode = Control.FOCUS_ALL
	return button


func _bottle_panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.075, 0.07, 0.96)
	style.border_color = Color("c9ad76")
	style.set_border_width_all(2)
	style.set_corner_radius_all(7)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	return style


func _build_local_bottle_visuals() -> void:
	if map_id != ROUTE_MAP_ID:
		return
	var props := get_node_or_null("Props") as Node2D
	if props == null:
		return
	_opening_visuals = Node2D.new()
	_opening_visuals.name = "OpeningBottleGroundPlaceholder"
	_opening_visuals.z_index = 8
	props.add_child(_opening_visuals)
	_ground_bottle = Node2D.new()
	_ground_bottle.name = "SealedOpaqueBottlePlaceholder"
	_ground_bottle.position = _map_anchor(&"bottle", BOTTLE_POSITION) + Vector2(0.0, -3.0)
	_opening_visuals.add_child(_ground_bottle)
	_add_polygon(_ground_bottle, "BottleBody", Vector2.ZERO,
		[Vector2(-9, -1), Vector2(-7, -13), Vector2(-4, -17), Vector2(4, -17), Vector2(7, -13), Vector2(9, -1), Vector2(7, 9), Vector2(-7, 9)], Color("615646"))
	_add_polygon(_ground_bottle, "SealedNeck", Vector2.ZERO,
		[Vector2(-4, -17), Vector2(-3, -23), Vector2(3, -23), Vector2(4, -17)], Color("786a54"))
	_add_polygon(_ground_bottle, "OpaqueStopper", Vector2.ZERO,
		[Vector2(-4, -24), Vector2(4, -24), Vector2(4, -21), Vector2(-4, -21)], Color("b29a6b"))
	for index in range(5):
		var leaf := Polygon2D.new()
		leaf.name = "AutumnLeaf%d" % index
		leaf.position = _map_anchor(&"bottle", BOTTLE_POSITION) + Vector2(float(index - 2) * 9.0, float(index % 2) * 5.0)
		leaf.polygon = PackedVector2Array([
			Vector2(-11, 2), Vector2(-4, -5), Vector2(0, -1), Vector2(7, -7),
			Vector2(12, 1), Vector2(3, 4), Vector2(-5, 8),
		])
		leaf.color = [Color("a77742"), Color("b58d53"), Color("8d6c3f"), Color("bd9658"), Color("967145")][index]
		leaf.z_index = 1
		_opening_visuals.add_child(leaf)
		_leaf_polygons.append(leaf)
	_refresh_bottle_state()


func _add_polygon(parent: Node2D, node_name: String, at: Vector2,
		points: Array[Vector2], tint: Color) -> void:
	var polygon := Polygon2D.new()
	polygon.name = node_name
	polygon.position = at
	polygon.polygon = PackedVector2Array(points)
	polygon.color = tint
	parent.add_child(polygon)


func _refresh_bottle_state() -> void:
	if not is_instance_valid(_ground_bottle):
		return
	var state := _bottle_state()
	_ground_bottle.visible = state == "kicked" and _leaves_opened and not _leaf_motion_active
	for leaf: Polygon2D in _leaf_polygons:
		leaf.visible = not _leaves_opened and state in ["none", "kicked"]
	if map_id == ROUTE_MAP_ID and is_instance_valid(map_art):
		map_art.set_landmarks(_landmark_data())
	_refresh_world_ui()


func _refresh_world_ui() -> void:
	if has_method("_refresh_hud"):
		call_deferred("_refresh_hud")


func _ch9_host_receipt_ready() -> bool:
	return campaign != null and _host_story_event_committed(
		"frm_event_first_layer_recovery", "frm.story.first_layer_recovery.completed"
	)


func _bottle_state() -> String:
	if campaign == null or not is_instance_valid(campaign):
		return "none"
	var value: Variant = campaign.get("opening_ch10_bottle_state")
	return str(value) if value is String else "none"


func _observations() -> Dictionary:
	if campaign == null or not is_instance_valid(campaign):
		return {}
	var value: Variant = campaign.get("opening_ch10_observations")
	return value.duplicate(true) if value is Dictionary else {}


func _all_observations_complete(values: Dictionary) -> bool:
	for key: String in OBSERVATION_KEYS:
		if not bool(values.get(key, false)):
			return false
	return true


func _observation_suffix(values: Dictionary, key: String) -> String:
	return " · 已完成" if bool(values.get(key, false)) else ""


func _set_bottle_state(value: String) -> bool:
	if campaign == null or not campaign.has_method("set_opening_ch10_bottle_state"):
		return false
	return bool(campaign.call("set_opening_ch10_bottle_state", value))


func _set_observations(value: Dictionary) -> bool:
	if campaign == null or not campaign.has_method("set_opening_ch10_observations"):
		return false
	return bool(campaign.call("set_opening_ch10_observations", value))


func _current_level_player() -> PlayerEntity:
	if not is_inside_tree() or Globals.get_current_level() != self:
		return null
	var player := Globals.get_player(1) as PlayerEntity
	if player == null or not is_instance_valid(player) or not is_ancestor_of(player):
		return null
	return player
