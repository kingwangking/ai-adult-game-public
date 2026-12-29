extends FRMWorldLevel
class_name FRMOpeningBottleReturnRoom
## The CH10 return-room endpoint. It uses only the bounded bottle Explore
## state and the existing native Save/title flow; it emits no Canon outcome.

const VALLEY_MAP_ID := "frm_map_shenshou_valley"
const ARRIVAL_MARKER := "BottleRoomFromPeak"
const ROOM_ACTION_ID := "opening_ch10_treat_foot_and_close"
const ROOM_ACTION_POSITION := Vector2(493.0, 337.0)
const BOTTLE_TITLE_SCREEN := "res://scenes/menus/start_screen.tscn"
const OBSERVATION_KEYS := ["inspect", "shake", "cap"]

var _room_visuals: Node2D
var _treatment_done := false
var _panel: PanelContainer
var _title: Label
var _copy: Label
var _treat_button: Button
var _save_button: Button
var _close_button: Button
var _panel_open := false
var _player_input_before_panel := true
var _panel_locks_player := false


func _ready() -> void:
	if not campaign_world_initialized.is_connected(_on_campaign_world_initialized):
		campaign_world_initialized.connect(_on_campaign_world_initialized, CONNECT_ONE_SHOT)
	super._ready()
	_hide_valley_presentation()
	_build_room_placeholder()
	_build_room_panel()
	_refresh_room_state()
	if _campaign_world_initialized:
		_refresh_room_state()


func _exit_tree() -> void:
	_restore_player_input()


func _on_campaign_world_initialized() -> void:
	_refresh_room_state()


func _input(event: InputEvent) -> void:
	if _panel_open:
		if event is InputEventKey and event.pressed and not event.echo \
			and event.physical_keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_close_room_panel()
		# Return without consuming the event so the modal's Controls still receive
		# keyboard and mouse input. Player movement remains locked while it is open.
		return
	super._input(event)


func _build_map() -> void:
	super._build_map()
	if map_id != VALLEY_MAP_ID:
		return
	source_chapters = "BOOK-FRM CH0010 · 回到住处"
	targets.clear()
	for child: Node in transfers.get_children():
		transfers.remove_child(child)
		child.queue_free()
	var arrival := Marker2D.new()
	arrival.name = ARRIVAL_MARKER
	arrival.position = Vector2(455.0, 412.0)
	arrival.add_to_group("destination")
	transfers.add_child(arrival)
	_register(ROOM_ACTION_ID, "处理脚趾伤处", ROOM_ACTION_POSITION,
		Color("bca77b"), Callable(self, "_open_room_panel"))
	if is_instance_valid(map_art):
		map_art.set_landmarks(_landmark_data())


func _sync_npc_presence() -> void:
	# This bounded room is not a Valley NPC encounter point.
	return


func _create_training_dummy() -> void:
	dummy = null
	dummy_health = null


func _mount_exploration_map() -> void:
	return


func _mount_formula_practice_trial() -> void:
	return


func _target_is_ready(target_id: String) -> bool:
	if map_id != VALLEY_MAP_ID or target_id != ROOM_ACTION_ID:
		return false
	return _bottle_state() in ["stowed", "closed"]


func _objective_target_id() -> String:
	return ROOM_ACTION_ID if _bottle_state() in ["stowed", "closed"] else ""


func _objective_copy() -> String:
	match _bottle_state():
		"stowed":
			return "回到住处后处理脚趾伤处；小瓶保持封口，再完成本段存档。"
		"closed":
			return "CH10 已完成并写入原生存档。"
		_:
			return "先沿山路拾起并收好封口小瓶，再回到住处。"


func _refresh_hud() -> void:
	super._refresh_hud()
	if is_instance_valid(map_title_label):
		map_title_label.text = "凡人修仙传 · 韩立　|　住处"


func _open_room_panel() -> bool:
	if _bottle_state() not in ["stowed", "closed"]:
		_show_message("小瓶尚未亲手拾取、查看并收好；还不能结束本段。")
		return false
	_panel_open = true
	_treatment_done = _treatment_done or _bottle_state() == "closed"
	_refresh_room_panel()
	_panel.show()
	_lock_player_input()
	_schedule_room_panel_layout()
	_treat_button.grab_focus() if not _treatment_done else _save_button.grab_focus()
	return true


func _treat_foot() -> void:
	if not _panel_open or _bottle_state() != "stowed":
		return
	_treatment_done = true
	_refresh_room_panel()
	_show_message("韩立用清水擦洗并包扎脚趾。小瓶仍封口完好。")
	_save_button.grab_focus()


func _save_and_close_module() -> void:
	if not _panel_open or not _treatment_done or _bottle_state() not in ["stowed", "closed"] \
		or not _observations_complete():
		return
	var owner := DataManager.get_file_data() as SaveFileManager
	if owner == null or campaign == null:
		_copy.text = "存档服务暂不可用；收纳状态未改变，可以稍后重试。"
		return
	var campaign_state_before := campaign.opening_ch10_bottle_state
	var campaign_revision_before := campaign.revision
	var manager_snapshot := owner.duplicate(true) as SaveFileManager
	if manager_snapshot == null:
		_copy.text = "存档快照暂不可用；收纳状态未改变，可以稍后重试。"
		return
	if _bottle_state() == "stowed" and not _set_bottle_state("closed"):
		_copy.text = "本段完成状态没有写入；请重试。当前仍留在住处。"
		return
	var save_result: Error = DataManager.save_game()
	if save_result != OK:
		# Save preparation mutates CampaignState and DataManager's in-memory
		# SaveFileManager snapshot before the disk write. Roll those changes back
		# together so a failed write cannot claim closure or change revision.
		campaign.opening_ch10_bottle_state = campaign_state_before
		campaign.revision = campaign_revision_before
		owner.game_data = manager_snapshot.game_data
		owner.nodes_data = manager_snapshot.nodes_data.duplicate(true)
		owner.player_data = manager_snapshot.player_data.duplicate(true)
		owner.nps_activations = manager_snapshot.nps_activations.duplicate(true)
		owner.nps_presentations = manager_snapshot.nps_presentations.duplicate(true)
		_refresh_room_panel()
		_copy.text = "存档失败（%s）；小瓶仍已收好，完成状态未写入。可以重试。" % error_string(save_result)
		_show_message("保存失败；仍留在当前地图。")
		return
	_copy.text = "CH10 已完成，原生存档写入成功。"
	_show_message("开篇 CH10 已写入原生存档。")
	SceneManager.swap_scenes(BOTTLE_TITLE_SCREEN, get_tree().root, self, Const.TRANSITION.FADE_TO_BLACK)


func _close_room_panel() -> void:
	if not _panel_open:
		return
	_panel_open = false
	_panel.hide()
	_restore_player_input()
	_refresh_hud()


func _refresh_room_state() -> void:
	_treatment_done = _treatment_done or _bottle_state() == "closed"
	if is_instance_valid(map_art):
		map_art.set_landmarks(_landmark_data())
	_refresh_hud()


func _refresh_room_panel() -> void:
	if not is_instance_valid(_panel):
		return
	if _treatment_done:
		_title.text = "回到住处 · 收束本段"
		_copy.text = "脚趾伤处已处理。封口小瓶仍未打开。写入原生存档后返回标题；之后可从 Continue 继续。"
	else:
		_title.text = "回到住处 · 处理伤处"
		_copy.text = "先用清水擦洗并包扎脚趾。封口小瓶保持收好，处理完成后才能写入本段存档。"
	_treat_button.visible = not _treatment_done
	_save_button.visible = _treatment_done
	_save_button.disabled = not _treatment_done
	_schedule_room_panel_layout()


func _hide_valley_presentation() -> void:
	if is_instance_valid(map_art):
		map_art.hide()
	var scenery := get_node_or_null("Layers/FRMShenshouValleyScenery") as CanvasItem
	if scenery != null:
		scenery.hide()
	for layer_name in ["terrain", "water", "terrain2", "walls", "top"]:
		var layer := get_node_or_null("Layers/%s" % layer_name) as CanvasItem
		if layer != null:
			layer.hide()


func _build_room_placeholder() -> void:
	_room_visuals = Node2D.new()
	_room_visuals.name = "OpeningBottleReturnRoomPlaceholder"
	_room_visuals.z_index = -2
	add_child(_room_visuals)
	_add_room_polygon("RoomFloor", [Vector2(78, 96), Vector2(878, 96), Vector2(878, 497), Vector2(78, 497)], Color("76684f"))
	_add_room_polygon("BackWall", [Vector2(42, 58), Vector2(918, 58), Vector2(878, 118), Vector2(78, 118)], Color("594a3b"))
	_add_room_polygon("LeftWall", [Vector2(42, 58), Vector2(78, 118), Vector2(78, 497), Vector2(42, 462)], Color("514438"))
	_add_room_polygon("RightWall", [Vector2(918, 58), Vector2(878, 118), Vector2(878, 497), Vector2(918, 462)], Color("493f35"))
	_add_room_polygon("BedFrame", [Vector2(640, 165), Vector2(814, 165), Vector2(814, 304), Vector2(640, 304)], Color("43382f"))
	_add_room_polygon("BedMat", [Vector2(651, 171), Vector2(803, 171), Vector2(803, 291), Vector2(651, 291)], Color("bba986"))
	_add_room_polygon("LowTable", [Vector2(156, 299), Vector2(331, 299), Vector2(319, 355), Vector2(167, 355)], Color("4a382d"))
	_add_room_polygon("TableTop", [Vector2(149, 286), Vector2(338, 286), Vector2(331, 307), Vector2(156, 307)], Color("896649"))
	_add_room_polygon("Window", [Vector2(365, 72), Vector2(557, 72), Vector2(557, 113), Vector2(365, 113)], Color("7a8981"))
	_add_room_polygon("WindowLattice", [Vector2(458, 72), Vector2(464, 72), Vector2(464, 113), Vector2(458, 113)], Color("493f35"))
	_add_room_polygon("WindowRail", [Vector2(365, 89), Vector2(557, 89), Vector2(557, 95), Vector2(365, 95)], Color("493f35"))


func _add_room_polygon(node_name: String, points: Array[Vector2], tint: Color) -> void:
	var polygon := Polygon2D.new()
	polygon.name = node_name
	polygon.polygon = PackedVector2Array(points)
	polygon.color = tint
	polygon.z_index = -1
	_room_visuals.add_child(polygon)


func _build_room_panel() -> void:
	var layer := CanvasLayer.new()
	layer.name = "OpeningBottleReturnRoomPanel"
	layer.layer = 74
	add_child(layer)
	_panel = PanelContainer.new()
	_panel.name = "ReturnRoomPanel"
	_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_panel.offset_top = -154.0
	_panel.offset_bottom = -10.0
	_panel.offset_left = 10.0
	_panel.offset_right = -10.0
	_panel.custom_minimum_size = Vector2(0.0, 138.0)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.add_theme_stylebox_override("panel", _room_panel_style())
	_panel.hide()
	layer.add_child(_panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 6)
	_panel.add_child(layout)
	_title = _room_label("", 16, Color("f0d8a5"))
	layout.add_child(_title)
	_copy = _room_label("", 13, Color("f3eee1"))
	_copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(_copy)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	layout.add_child(actions)
	_treat_button = _room_button("擦洗并包扎脚趾")
	_treat_button.pressed.connect(_treat_foot)
	actions.add_child(_treat_button)
	_save_button = _room_button("写入存档并结束 CH10")
	_save_button.pressed.connect(_save_and_close_module)
	actions.add_child(_save_button)
	_close_button = _room_button("稍后继续")
	_close_button.pressed.connect(_close_room_panel)
	actions.add_child(_close_button)
	if Globals.user_prefs != null:
		apply_accessibility_preferences(Globals.user_prefs.ui_text_scale, Globals.user_prefs.high_contrast_ui)


func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
	if is_instance_valid(_panel) and has_method("_apply_accessibility_to_controls"):
		call("_apply_accessibility_to_controls", _panel, text_scale, high_contrast)
	_schedule_room_panel_layout()


func _layout_room_panel() -> void:
	if not is_instance_valid(_panel):
		return
	_panel.offset_left = 10.0
	_panel.offset_right = -10.0
	_panel.offset_bottom = -10.0
	if not _panel.is_visible_in_tree():
		_panel.offset_top = -154.0
		return
	var available_height := maxf(120.0, get_viewport_rect().size.y - 20.0)
	var content_height := maxf(_panel.custom_minimum_size.y, _panel.get_combined_minimum_size().y)
	var panel_height := minf(content_height, available_height * 0.78)
	_panel.offset_top = -panel_height - 10.0


func _schedule_room_panel_layout() -> void:
	# Visible width lets wrapped copy settle before its minimum height is read.
	call_deferred("_layout_room_panel_after_child_sort")


func _layout_room_panel_after_child_sort() -> void:
	await get_tree().process_frame
	_layout_room_panel()


func _room_label(copy: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = copy
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _room_button(copy: String) -> Button:
	var button := Button.new()
	button.text = copy
	button.custom_minimum_size = Vector2(120.0, 34.0)
	button.focus_mode = Control.FOCUS_ALL
	return button


func _room_panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.075, 0.07, 0.97)
	style.border_color = Color("c9ad76")
	style.set_border_width_all(2)
	style.set_corner_radius_all(7)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	return style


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


func _current_level_player() -> PlayerEntity:
	if not is_inside_tree() or Globals.get_current_level() != self:
		return null
	var player := Globals.get_player(1) as PlayerEntity
	if player == null or not is_instance_valid(player) or not is_ancestor_of(player):
		return null
	return player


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


func _observations_complete() -> bool:
	var values := _observations()
	for key: String in OBSERVATION_KEYS:
		if not bool(values.get(key, false)):
			return false
	return true


func _set_bottle_state(value: String) -> bool:
	if campaign == null or not campaign.has_method("set_opening_ch10_bottle_state"):
		return false
	return bool(campaign.call("set_opening_ch10_bottle_state", value))
