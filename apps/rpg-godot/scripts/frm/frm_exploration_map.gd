class_name FRMExplorationMap
extends Node2D
## Scene-local exploration layer for FRM maps through CH0099.
## Route widths, obstacle sizes, and survey markers are GAMEPLAY_ADAPTATION.

signal discovery_requested(map_id: String, discovery_id: String)

const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")
const INTERACTION_RADIUS := 62.0
const PLAYER_CLEARANCE := 14.0
const MAP_BOUNDS := FRMWorldGeometry.PLAYABLE_BOUNDS
const DISCOVERY_COLOR := Color("e1bd70")
const FOUND_COLOR := Color("8bb9a0")
const NAVIGATION_HINT_SIZE := Vector2(96.0, 46.0)
const NAVIGATION_HINT_LABEL_MIN_WIDTH := 78.0
const NAVIGATION_HINT_DURATION := 2.8
const NAVIGATION_HINT_MOVE_THRESHOLD := 12.0
const NAVIGATION_SAFE_SIDE := 8.0
const NAVIGATION_SAFE_TOP := 140.0
const NAVIGATION_SAFE_BOTTOM := 112.0
const NAVIGATION_PLAYER_AVOIDANCE_SIZE := Vector2(40.0, 56.0)
const DISCOVERY_PULSE_DURATION := 0.9
const DISCOVERY_NOTICE_DURATION := 2.4
const NAVIGATION_OVERLAY_GAP := 8.0
const SOFT_NAVIGATION_MAP_IDS := ["frm_map_shenshou_valley", "u3_frm_map_caixia_gate_cliff"]

const MAP_LAYOUTS := {
	"frm_map_rural_village": {
		"primary": [Vector2(48, 468), Vector2(188, 429), Vector2(342, 411), Vector2(512, 428), Vector2(676, 406), Vector2(820, 425), Vector2(976, 468)],
		"alternate": [Vector2(48, 468), Vector2(70, 326), Vector2(238, 319), Vector2(422, 340), Vector2(626, 315), Vector2(816, 335), Vector2(976, 468)],
		"discoveries": [
			{"id": "creek_stones", "label": "溪边旧石刻", "position": Vector2(519, 405), "adjacent_target_id": "third_uncle"},
			{"id": "ridge_marker", "label": "山脚路标", "position": Vector2(852, 286)}
		],
		"route_labels": [
			{"label": "A · 村中小路", "position": Vector2(320, 445)},
			{"label": "B · 林边绕路", "position": Vector2(244, 294)}
		],
		"hazards": [{"position": Vector2(746, 192), "label": "林缘湿滑"}],
		"blockers": [Rect2(821, 187, 24, 30), Rect2(661, 267, 24, 28), Rect2(463, 92, 24, 30)]
	},
	"frm_map_qingniu_town": {
		"primary": [Vector2(48, 463), Vector2(212, 415), Vector2(395, 401), Vector2(576, 418), Vector2(774, 396), Vector2(976, 452)],
		"alternate": [Vector2(48, 463), Vector2(70, 228), Vector2(260, 210), Vector2(470, 224), Vector2(684, 204), Vector2(884, 230), Vector2(976, 452)],
		"discoveries": [
			{"id": "inn_courtyard", "label": "客店后院旧井", "position": Vector2(294, 468)},
			{"id": "market_lane", "label": "城外石路记号", "position": Vector2(790, 304)}
		],
		"route_labels": [
			{"label": "A · 客店石街", "position": Vector2(430, 435)},
			{"label": "B · 城外土路", "position": Vector2(450, 190)}
		],
		"hazards": [{"position": Vector2(512, 474), "label": "车辙积水"}],
		"blockers": [Rect2(65, 169, 24, 30), Rect2(932, 260, 26, 28), Rect2(583, 161, 24, 28)]
	},
	"frm_map_caixia_intake_route": {
		"primary": [Vector2(48, 482), Vector2(194, 430), Vector2(322, 356), Vector2(468, 305), Vector2(605, 251), Vector2(766, 244), Vector2(976, 371)],
		"alternate": [Vector2(48, 482), Vector2(54, 94), Vector2(226, 80), Vector2(236, 165), Vector2(418, 148), Vector2(430, 66), Vector2(650, 70), Vector2(780, 158), Vector2(914, 164), Vector2(976, 371)],
		"discoveries": [
			{"id": "bamboo_slope", "label": "竹坡歇脚处", "position": Vector2(230, 276)},
			{"id": "rope_anchor", "label": "旧绳桩", "position": Vector2(835, 194)}
		],
		"route_labels": [
			{"label": "A · 山道上行", "position": Vector2(400, 350)},
			{"label": "B · 竹坡绕行", "position": Vector2(450, 105)}
		],
		"hazards": [{"position": Vector2(540, 198), "label": "碎石坡"}],
		"blockers": [Rect2(94, 145, 24, 30), Rect2(840, 93, 26, 28), Rect2(851, 432, 28, 26)]
	},
	"frm_map_shenshou_valley": {
		"primary": [Vector2(48, 493), Vector2(188, 458), Vector2(352, 432), Vector2(536, 448), Vector2(712, 419), Vector2(842, 432), Vector2(976, 493)],
		"alternate": [Vector2(48, 493), Vector2(64, 166), Vector2(234, 148), Vector2(414, 170), Vector2(602, 145), Vector2(795, 168), Vector2(976, 493)],
		"discoveries": [
			{"id": "spring_runoff", "label": "泉水支流", "position": Vector2(550, 500)},
			{"id": "herb_shelf", "label": "石壁药草台", "position": Vector2(936, 245)}
		],
		"hazards": [{"position": Vector2(854, 215), "label": "苔石湿滑"}],
		"route_labels": [
			{"label": "A · 谷底缓路", "position": Vector2(365, 466)},
			{"label": "B · 石脊回线", "position": Vector2(530, 130)}
		],
		"blockers": [Rect2(873, 111, 26, 30), Rect2(947, 222, 24, 26), Rect2(516, 83, 28, 24)]
	},
	"frm_map_red_water_peak": {
		"primary": [Vector2(48, 484), Vector2(220, 434), Vector2(392, 371), Vector2(548, 344), Vector2(722, 367), Vector2(884, 333), Vector2(976, 293)],
		"alternate": [Vector2(48, 484), Vector2(74, 265), Vector2(238, 243), Vector2(410, 275), Vector2(570, 232), Vector2(726, 260), Vector2(976, 293)],
		"discoveries": [
			{"id": "waterfall_shallows", "label": "瀑布浅滩", "position": Vector2(884, 500)},
			{"id": "summit_scree", "label": "峰脊石缝", "position": Vector2(682, 169)}
		],
		"hazards": [{"position": Vector2(646, 193), "label": "峰脊落石"}],
		"route_labels": [
			{"label": "A · 溪边缓坡", "position": Vector2(366, 401)},
			{"label": "B · 地图线绕行", "position": Vector2(390, 246)}
		],
		"blockers": [Rect2(624, 153, 26, 30), Rect2(936, 437, 28, 26), Rect2(421, 99, 24, 26)]
	},
	"u3_frm_map_caixia_gate_cliff": {
		"primary": [Vector2(48, 473), Vector2(214, 424), Vector2(396, 439), Vector2(585, 396), Vector2(780, 414), Vector2(976, 372)],
		"alternate": [Vector2(48, 473), Vector2(76, 250), Vector2(246, 226), Vector2(438, 252), Vector2(642, 223), Vector2(836, 250), Vector2(976, 372)],
		"discoveries": [
			{"id": "stream_shelf", "label": "溪边缓坡", "position": Vector2(558, 496)},
			{"id": "cliff_sightline", "label": "山门远望处", "position": Vector2(826, 120)}
		],
		"route_labels": [
			{"label": "A · 溪谷路", "position": Vector2(430, 450)},
			{"label": "B · 山门侧道", "position": Vector2(98, 200)}
		],
		"hazards": [{"position": Vector2(706, 300), "label": "崖边碎石"}],
		"blockers": [Rect2(234, 108, 26, 26), Rect2(506, 144, 30, 24), Rect2(742, 176, 24, 28)]
	},
	"u3_frm_map_hidden_pool": {
		"primary": [Vector2(48, 468), Vector2(194, 428), Vector2(342, 385), Vector2(502, 398), Vector2(666, 424), Vector2(828, 438), Vector2(976, 470)],
		"alternate": [Vector2(48, 468), Vector2(86, 250), Vector2(252, 214), Vector2(422, 238), Vector2(584, 212), Vector2(776, 246), Vector2(976, 470)],
		"discoveries": [
			{"id": "pool_spring", "label": "潭边泉眼", "position": Vector2(528, 480)},
			{"id": "shelter_root", "label": "树根下的干燥处", "position": Vector2(184, 346)}
		],
		"route_labels": [
			{"label": "A · 泉边近路", "position": Vector2(450, 435)},
			{"label": "B · 林下绕路", "position": Vector2(420, 207)}
		],
		"hazards": [{"position": Vector2(778, 356), "label": "湿石边缘"}],
		"blockers": [Rect2(266, 164, 24, 26), Rect2(498, 181, 26, 24), Rect2(708, 421, 28, 24)]
	},
	"u3_frm_map_hidden_ravine": {
		"primary": [Vector2(48, 469), Vector2(250, 445), Vector2(365, 475), Vector2(500, 460), Vector2(660, 440), Vector2(820, 458), Vector2(976, 469)],
		"alternate": [Vector2(48, 469), Vector2(135, 358), Vector2(250, 300), Vector2(245, 210), Vector2(360, 165), Vector2(540, 145), Vector2(680, 210), Vector2(800, 320), Vector2(900, 390), Vector2(976, 469)],
		"discoveries": [
			{"id": "ravine_cairn", "label": "沟底石堆", "position": Vector2(446, 500)},
			{"id": "thorn_gap", "label": "荆棘缺口", "position": Vector2(704, 287)}
		],
		"hazards": [{"position": Vector2(568, 307), "label": "荆棘密处"}],
		"route_labels": [
			{"label": "A · 沟底直行", "position": Vector2(375, 438)},
			{"label": "B · 上侧绕行", "position": Vector2(495, 112)}
		],
		"obstacle_limit": 6,
		"blockers": [
			Rect2(300, 355, 52, 52), Rect2(400, 260, 52, 52), Rect2(550, 260, 50, 50),
			Rect2(700, 375, 52, 52), Rect2(425, 370, 42, 42), Rect2(780, 120, 44, 44)
		]
	},
	"u3_frm_map_mo_ritual_room": {
		"primary": [Vector2(112, 444), Vector2(244, 450), Vector2(364, 414), Vector2(512, 428), Vector2(662, 414), Vector2(804, 443), Vector2(912, 445)],
		"alternate": [Vector2(112, 444), Vector2(134, 130), Vector2(286, 126), Vector2(416, 155), Vector2(612, 148), Vector2(804, 130), Vector2(912, 445)],
		"discoveries": [
			{"id": "stonework_edge", "label": "石屋墙缝", "position": Vector2(118, 300)},
			{"id": "daylight_seam", "label": "门侧光缝", "position": Vector2(920, 384)}
		],
		"route_labels": [
			{"label": "A · 石屋地面", "position": Vector2(126, 484)},
			{"label": "B · 靠墙绕行", "position": Vector2(400, 130)}
		],
		"hazards": [{"position": Vector2(512, 298), "label": "阵图石面"}],
		"blockers": [Rect2(146, 187, 24, 32), Rect2(860, 395, 24, 28), Rect2(876, 104, 24, 24)]
	},
	"u3_frm_map_li_chang_courtyard": {
		"primary": [Vector2(48, 486), Vector2(214, 447), Vector2(380, 454), Vector2(548, 417), Vector2(716, 437), Vector2(862, 408), Vector2(976, 378)],
		"alternate": [Vector2(48, 486), Vector2(72, 133), Vector2(248, 122), Vector2(424, 143), Vector2(610, 121), Vector2(798, 144), Vector2(976, 378)],
		"discoveries": [
			{"id": "courtyard_corner", "label": "庭院曲廊角落", "position": Vector2(180, 375)},
			{"id": "old_paving", "label": "旧铺石纹路", "position": Vector2(886, 250)}
		],
		"route_labels": [
			{"label": "A · 院中石道", "position": Vector2(480, 455)},
			{"label": "B · 回廊外侧", "position": Vector2(430, 95)}
		],
		"hazards": [{"position": Vector2(306, 440), "label": "檐下湿滑"}],
		"blockers": [Rect2(147, 126, 24, 28), Rect2(852, 180, 24, 24), Rect2(255, 401, 26, 22)]
	}
}

var map_id := ""
var _host: Node
var _layout: Dictionary = {}
var _routes: Array[PackedVector2Array] = []
var _trails: Array[Dictionary] = []
var _discoveries: Array[Dictionary] = []
var _hazards: Array[Dictionary] = []
var _obstacle_rects: Array[Rect2] = []
var _obstacle_bodies: Array[StaticBody2D] = []
var _known_discoveries: Array[String] = []
var _pending_discoveries: Array[String] = []
var _discovery_pulse_id := ""
var _discovery_pulse_remaining := 0.0
var _discovery_notice_id := ""
var _discovery_notice_remaining := 0.0
var _mounted := false
var _navigation_layer: CanvasLayer
var _navigation_panel: PanelContainer
var _navigation_caption: Label
var _navigation_direction: Label
var _navigation_target_label: Label
var _discovery_notice_panel: PanelContainer
var _discovery_notice_label: Label
var _navigation_target_id := ""
var _navigation_hint_remaining := 0.0
var _navigation_required_last_frame := false
var _navigation_last_player_position := Vector2.ZERO
var _has_navigation_player_position := false
var _last_route_badge_canvas_transform := Transform2D.IDENTITY
var _has_route_badge_canvas_transform := false
var _last_locale := ""
var _last_interaction_binding := ""
var _high_contrast_ui := false
var _ui_text_scale := 1.0

func _ready() -> void:
	z_index = -1
	add_to_group("player_rpg_ui")
	var prefs: UserPrefs = Globals.user_prefs if is_instance_valid(Globals) else null
	_high_contrast_ui = prefs.high_contrast_ui if prefs != null else false
	_build_navigation_hint()
	apply_accessibility_preferences(prefs.ui_text_scale if prefs != null else 1.0, _high_contrast_ui)
	if not get_viewport().size_changed.is_connected(_on_viewport_size_changed):
		get_viewport().size_changed.connect(_on_viewport_size_changed)
	call_deferred("_mount_from_parent")

## Presentation-only hook used by the existing SettingsMenu/player_rpg_ui callback.
func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
	_high_contrast_ui = high_contrast
	_ui_text_scale = clampf(text_scale, 0.9, 1.4)
	if not is_instance_valid(_navigation_panel):
		return
	var ink_art := InkUi.enabled()
	var panel_style: StyleBox
	var text_color := Color("f4edda")
	if ink_art:
		if high_contrast:
			panel_style = _navigation_high_contrast_style()
			text_color = Color("fffdf3")
		else:
			panel_style = InkUi.panel(true)
			text_color = InkUi.INK
	else:
		panel_style = _navigation_hint_style()
	_navigation_panel.add_theme_stylebox_override("panel", panel_style)
	_discovery_notice_panel.add_theme_stylebox_override("panel", panel_style)
	_navigation_caption.add_theme_color_override("font_color", text_color if ink_art else Color("d7bd82"))
	_navigation_direction.add_theme_color_override("font_color", text_color if ink_art else Color("f0d38f"))
	_navigation_target_label.add_theme_color_override("font_color", text_color)
	_discovery_notice_label.add_theme_color_override("font_color", text_color)
	_apply_navigation_text_geometry()
	if _mounted:
		_update_navigation_hint()

func _process(delta: float) -> void:
	if _discovery_pulse_remaining > 0.0:
		_discovery_pulse_remaining = maxf(0.0, _discovery_pulse_remaining - delta)
		if _discovery_pulse_remaining == 0.0:
			_discovery_pulse_id = ""
		queue_redraw()
	if _discovery_notice_remaining > 0.0:
		_discovery_notice_remaining = maxf(0.0, _discovery_notice_remaining - delta)
		if _discovery_notice_remaining == 0.0:
			_clear_discovery_notice()
	if _mounted:
		_navigation_hint_remaining = maxf(0.0, _navigation_hint_remaining - delta)
		var current_binding := _interaction_key_binding()
		if current_binding != _last_interaction_binding:
			_last_interaction_binding = current_binding
			queue_redraw()
		var current_locale := TranslationServer.get_locale()
		if current_locale != _last_locale:
			_last_locale = current_locale
			_refresh_localized_copy()
		if map_id == "frm_map_red_water_peak" and _route_badge_canvas_transform_changed():
			queue_redraw()
		_update_navigation_hint()

func _on_viewport_size_changed() -> void:
	_apply_navigation_text_geometry()
	if _mounted:
		_update_navigation_hint()
	queue_redraw()

func _route_badge_canvas_transform_changed() -> bool:
	var current := get_viewport().get_canvas_transform() * global_transform
	if not _has_route_badge_canvas_transform \
		or _last_route_badge_canvas_transform.origin.distance_squared_to(current.origin) > 1.0 \
		or _last_route_badge_canvas_transform.x.distance_squared_to(current.x) > 0.0001 \
		or _last_route_badge_canvas_transform.y.distance_squared_to(current.y) > 0.0001:
		_last_route_badge_canvas_transform = current
		_has_route_badge_canvas_transform = true
		return true
	return false

func _localized_map_copy(key: String, fallback: String) -> String:
	var locale := TranslationServer.get_locale().to_lower()
	if not locale.begins_with("en") and not locale.begins_with("it"):
		return fallback
	var translated := TranslationServer.translate(key)
	return fallback if translated == key else translated

func _map_copy_key(kind: String, suffix: String) -> String:
	var map_token := map_id.trim_prefix("u3_frm_map_").trim_prefix("frm_map_").to_upper()
	return "FRM_EXPLORATION_%s_%s_%s" % [map_token, kind, suffix.to_upper()]

func _refresh_localized_copy() -> void:
	if is_instance_valid(_navigation_caption):
		_navigation_caption.text = _localized_map_copy("FRM_EXPLORATION_EDGE_GUIDE", "最近地点")
	_update_discovery_notice_text()
	_apply_known_discoveries()
	_refresh_host_landmarks()
	queue_redraw()

func _build_navigation_hint() -> void:
	_navigation_layer = CanvasLayer.new()
	_navigation_layer.name = "NavigationHintLayer"
	# The map guide sits above world art, below the shared interaction HUD.
	_navigation_layer.layer = 14
	add_child(_navigation_layer)
	var legend_panel := get_node_or_null("ExplorationLegend/Screen/LegendPanel") as Control
	if legend_panel != null:
		legend_panel.add_to_group("frm_navigation_overlay_obstacle")
	var screen := Control.new()
	screen.name = "NavigationHintScreen"
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_navigation_layer.add_child(screen)
	_navigation_panel = PanelContainer.new()
	_navigation_panel.name = "NavigationHint"
	_navigation_panel.custom_minimum_size = NAVIGATION_HINT_SIZE
	_navigation_panel.size = NAVIGATION_HINT_SIZE
	_navigation_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_navigation_panel.visible = false
	_navigation_panel.add_theme_stylebox_override("panel", _navigation_hint_style())
	screen.add_child(_navigation_panel)
	var content := VBoxContainer.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("separation", 1)
	_navigation_panel.add_child(content)
	_navigation_caption = Label.new()
	_navigation_caption.name = "NavigationCaption"
	_navigation_caption.text = _localized_map_copy("FRM_EXPLORATION_EDGE_GUIDE", "最近地点")
	_navigation_caption.add_theme_font_size_override("font_size", 9)
	_navigation_caption.add_theme_color_override("font_color", Color("d7bd82"))
	_navigation_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(_navigation_caption)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 6)
	content.add_child(row)
	_navigation_direction = Label.new()
	_navigation_direction.text = "→"
	_navigation_direction.custom_minimum_size = Vector2(22.0, 26.0)
	_navigation_direction.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_navigation_direction.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_navigation_direction.add_theme_font_size_override("font_size", 20)
	_navigation_direction.add_theme_color_override("font_color", Color("f0d38f"))
	_navigation_direction.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_navigation_direction)
	_navigation_target_label = Label.new()
	_navigation_target_label.text = ""
	_navigation_target_label.custom_minimum_size = Vector2(NAVIGATION_HINT_LABEL_MIN_WIDTH, 26.0)
	_navigation_target_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_navigation_target_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_navigation_target_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_navigation_target_label.add_theme_font_size_override("font_size", 11)
	_navigation_target_label.add_theme_color_override("font_color", Color("f4edda"))
	_navigation_target_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_navigation_target_label)
	_build_discovery_notice(screen)
	_last_locale = TranslationServer.get_locale()

func _build_discovery_notice(screen: Control) -> void:
	_discovery_notice_panel = PanelContainer.new()
	_discovery_notice_panel.name = "DiscoveryConfirmation"
	_discovery_notice_panel.custom_minimum_size = Vector2(320.0, 36.0)
	_discovery_notice_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_discovery_notice_panel.visible = false
	_discovery_notice_panel.add_to_group("frm_navigation_overlay_obstacle")
	_discovery_notice_panel.add_theme_stylebox_override("panel", _navigation_hint_style())
	_position_discovery_notice_panel()
	screen.add_child(_discovery_notice_panel)
	_discovery_notice_label = Label.new()
	_discovery_notice_label.name = "DiscoveryConfirmationLabel"
	_discovery_notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_discovery_notice_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_discovery_notice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_discovery_notice_label.add_theme_font_size_override("font_size", 15)
	_discovery_notice_label.add_theme_color_override("font_color", Color("f4edda"))
	_discovery_notice_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_discovery_notice_panel.add_child(_discovery_notice_label)

func _position_discovery_notice_panel() -> void:
	var viewport := get_viewport()
	var viewport_size := viewport.get_visible_rect().size if viewport != null else Vector2(640.0, 360.0)
	var visible_area := _navigation_visible_area(viewport_size)
	var target_width := 320.0 * _ui_text_scale
	var panel_width := minf(target_width, maxf(0.0, visible_area.size.x - NAVIGATION_SAFE_SIDE * 2.0))
	var top := visible_area.position.y + 6.0
	var bottom := visible_area.end.y
	var max_height := maxf(0.0, bottom - top)
	var panel_height := minf(36.0 * _ui_text_scale, max_height)
	_discovery_notice_panel.custom_minimum_size = Vector2(panel_width, panel_height)
	_discovery_notice_panel.size = Vector2(panel_width, panel_height)
	_discovery_notice_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_discovery_notice_panel.offset_left = -panel_width * 0.5
	_discovery_notice_panel.offset_top = top
	_discovery_notice_panel.offset_right = panel_width * 0.5
	_discovery_notice_panel.offset_bottom = top + panel_height

func _apply_navigation_text_geometry() -> void:
	if not is_instance_valid(_navigation_panel) or not is_instance_valid(_discovery_notice_label):
		return
	var scale_factor := _ui_text_scale
	_navigation_caption.add_theme_font_size_override("font_size", roundi(9.0 * scale_factor))
	_navigation_direction.add_theme_font_size_override("font_size", roundi(20.0 * scale_factor))
	_navigation_direction.custom_minimum_size = Vector2(22.0, 26.0) * scale_factor
	_navigation_target_label.add_theme_font_size_override("font_size", roundi(11.0 * scale_factor))
	_navigation_target_label.custom_minimum_size = Vector2(NAVIGATION_HINT_LABEL_MIN_WIDTH, 26.0) * scale_factor
	_discovery_notice_label.add_theme_font_size_override("font_size", roundi(15.0 * scale_factor))
	var viewport := get_viewport()
	var viewport_size := viewport.get_visible_rect().size if viewport != null else Vector2(640.0, 360.0)
	var visible_area := _navigation_visible_area(viewport_size)
	var target_size := NAVIGATION_HINT_SIZE * scale_factor
	var max_size := Vector2(maxf(0.0, visible_area.size.x - 2.0), maxf(0.0, visible_area.size.y - 2.0))
	var fitted_size := Vector2(minf(target_size.x, max_size.x), minf(target_size.y, max_size.y))
	_navigation_panel.custom_minimum_size = fitted_size
	_navigation_panel.size = fitted_size
	_fit_navigation_hint_panel()
	_position_discovery_notice_panel()

func _fit_navigation_hint_panel() -> void:
	if not is_instance_valid(_navigation_panel) or _navigation_panel.get_child_count() == 0:
		return
	var content := _navigation_panel.get_child(0) as Control
	if content == null:
		return
	var viewport := get_viewport()
	var viewport_size := viewport.get_visible_rect().size if viewport != null else Vector2(640.0, 360.0)
	var visible_area := _navigation_visible_area(viewport_size)
	var panel_style := _navigation_panel.get_theme_stylebox("panel")
	var style_minimum := panel_style.get_minimum_size() if panel_style != null else Vector2.ZERO
	var content_minimum := content.get_combined_minimum_size() + style_minimum
	var target_size := NAVIGATION_HINT_SIZE * _ui_text_scale
	target_size.x = maxf(target_size.x, content_minimum.x)
	target_size.y = maxf(target_size.y, content_minimum.y)
	var max_size := Vector2(maxf(0.0, visible_area.size.x - 2.0), maxf(0.0, visible_area.size.y - 2.0))
	target_size = Vector2(minf(target_size.x, max_size.x), minf(target_size.y, max_size.y))
	_navigation_panel.custom_minimum_size = target_size
	_navigation_panel.size = target_size

func _navigation_hint_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.08, 0.07, 0.94)
	style.border_color = Color("9e8965")
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = 8.0
	style.content_margin_top = 5.0
	style.content_margin_right = 8.0
	style.content_margin_bottom = 5.0
	return style

func _navigation_high_contrast_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("202a29")
	style.border_color = Color("fff0a8")
	style.set_border_width_all(3)
	style.set_corner_radius_all(3)
	style.content_margin_left = 8.0
	style.content_margin_top = 5.0
	style.content_margin_right = 8.0
	style.content_margin_bottom = 5.0
	return style

func _mount_from_parent() -> void:
	if _mounted:
		return
	_host = get_parent()
	if _host == null:
		return
	map_id = str(_host.get("map_id"))
	if not MAP_LAYOUTS.has(map_id):
		return
	_layout = MAP_LAYOUTS[map_id]
	_routes.clear()
	_trails.clear()
	for key in ["primary", "alternate"]:
		var route := PackedVector2Array()
		for point: Vector2 in _layout[key]:
			route.append(point)
		_routes.append(route)
		_trails.append({"points": route, "kind": "route", "route_index": _routes.size() - 1})
	_discoveries.clear()
	for discovery: Dictionary in _layout["discoveries"]:
		_discoveries.append(discovery.duplicate(true))
	_hazards.clear()
	for hazard: Dictionary in _layout["hazards"]:
		_hazards.append(hazard.duplicate(true))
	_add_target_spurs()
	_select_obstacles()
	_create_obstacle_bodies()
	_add_discovery_targets()
	_apply_known_discoveries()
	_refresh_host_landmarks()
	_mounted = true
	_update_navigation_hint()
	queue_redraw()

func _add_target_spurs() -> void:
	var targets: Array = _read_host_targets()
	for target: Dictionary in targets:
		var point: Variant = target.get("position", null)
		if point is Vector2:
			_add_spur(point)
	for discovery: Dictionary in _discoveries:
		_add_spur(discovery["position"])

func _add_spur(point: Vector2) -> void:
	var nearest := _nearest_route_point(point)
	if point.distance_to(nearest) > 20.0:
		_trails.append({"points": PackedVector2Array([nearest, point]), "kind": "approach"})

func _nearest_route_point(point: Vector2) -> Vector2:
	var nearest := Vector2.ZERO
	var best_distance := INF
	for route: PackedVector2Array in _routes:
		for index in range(route.size() - 1):
			var candidate := _closest_point_on_segment(point, route[index], route[index + 1])
			var distance := point.distance_to(candidate)
			if distance < best_distance:
				best_distance = distance
				nearest = candidate
	return nearest

func _closest_point_on_segment(point: Vector2, start: Vector2, finish: Vector2) -> Vector2:
	var delta := finish - start
	if delta.length_squared() <= 0.001:
		return start
	var weight := clampf((point - start).dot(delta) / delta.length_squared(), 0.0, 1.0)
	return start + delta * weight

func _select_obstacles() -> void:
	_obstacle_rects.clear()
	var trail_clearance_samples := _sample_trails_for_obstacle_clearance()
	var candidates: Array = _layout["blockers"].duplicate()
	# Fill sparse areas with small terrain pieces when hand-authored candidate locations
	# fall near an existing landmark or an approach path.
	for y in range(92, 520, 54):
		for x in range(82, 960, 78):
			candidates.append(Rect2(Vector2(x, y), Vector2(22, 24)))
	for candidate: Rect2 in candidates:
		if _obstacle_rects.size() >= int(_layout.get("obstacle_limit", 3)):
			break
		if _candidate_is_clear(candidate, trail_clearance_samples):
			_obstacle_rects.append(candidate)

func _candidate_is_clear(candidate: Rect2, trail_clearance_samples: PackedVector2Array) -> bool:
	if not MAP_BOUNDS.encloses(candidate):
		return false
	var safe_rect := candidate.grow(PLAYER_CLEARANCE + 2.0)
	for sample: Vector2 in trail_clearance_samples:
		if safe_rect.has_point(sample):
			return false
	for target: Dictionary in _read_host_targets():
		var point: Variant = target.get("position", null)
		if point is Vector2 and candidate.grow(INTERACTION_RADIUS - 8.0).has_point(point):
			return false
	for discovery: Dictionary in _discoveries:
		if candidate.grow(INTERACTION_RADIUS - 8.0).has_point(discovery["position"]):
			return false
	for existing: Rect2 in _obstacle_rects:
		if existing.grow(8.0).intersects(candidate):
			return false
	return true

func _sample_trails_for_obstacle_clearance() -> PackedVector2Array:
	var samples := PackedVector2Array()
	for trail: Dictionary in _trails:
		var points: PackedVector2Array = trail["points"]
		for index in range(points.size() - 1):
			var start := points[index]
			var finish := points[index + 1]
			var steps := maxi(1, ceili(start.distance_to(finish) / 8.0))
			for step in range(steps + 1):
				samples.append(start.lerp(finish, float(step) / float(steps)))
	return samples

func _trail_clears_rect(points: PackedVector2Array, obstacle: Rect2, margin: float) -> bool:
	var safe_rect := obstacle.grow(margin)
	for index in range(points.size() - 1):
		var start := points[index]
		var finish := points[index + 1]
		var steps := maxi(1, ceili(start.distance_to(finish) / 8.0))
		for step in range(steps + 1):
			if safe_rect.has_point(start.lerp(finish, float(step) / float(steps))):
				return false
	return true

func _create_obstacle_bodies() -> void:
	for obstacle: Rect2 in _obstacle_rects:
		var body := StaticBody2D.new()
		body.name = "TrailStone_%02d" % _obstacle_bodies.size()
		body.position = obstacle.get_center()
		body.collision_layer = 1
		body.collision_mask = 0
		body.add_to_group("frm_g_a_obstacle")
		var shape_node := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = obstacle.size
		shape_node.shape = shape
		shape_node.name = "CollisionShape2D"
		body.add_child(shape_node)
		add_child(body)
		_obstacle_bodies.append(body)

func _add_discovery_targets() -> void:
	var targets: Array = _read_host_targets()
	for discovery: Dictionary in _discoveries:
		var discovery_id := str(discovery["id"])
		var target_id := _target_id(discovery_id)
		if _target_index(targets, target_id) >= 0:
			continue
		targets.append({
			"id": target_id,
			"label": _discovery_label(discovery),
			"position": discovery["position"],
			"color": FOUND_COLOR if _known_discoveries.has(discovery_id) else DISCOVERY_COLOR,
			"action": Callable(self, "_request_discovery").bind(discovery_id)
		})
	_host.set("targets", targets)

func _request_discovery(discovery_id: String) -> bool:
	if _discovery_by_id(discovery_id).is_empty() or _known_discoveries.has(discovery_id) or _pending_discoveries.has(discovery_id):
		return false
	_pending_discoveries.append(discovery_id)
	discovery_requested.emit(map_id, discovery_id)
	return true

## Host calls this after loading its authoritative discovery facts for this map.
func set_discovered_ids(discovery_ids: Array) -> void:
	_known_discoveries.clear()
	_pending_discoveries.clear()
	_discovery_pulse_id = ""
	_discovery_pulse_remaining = 0.0
	_clear_discovery_notice()
	for value in discovery_ids:
		var discovery_id := str(value)
		if not _discovery_by_id(discovery_id).is_empty() and not _known_discoveries.has(discovery_id):
			_known_discoveries.append(discovery_id)
	_apply_known_discoveries()
	_refresh_host_landmarks()
	queue_redraw()

## Host calls this when it accepts or rejects a request; acceptance only reflects Host state.
func resolve_discovery_request(request_map_id: String, discovery_id: String, accepted: bool, show_notice: bool = true) -> bool:
	if request_map_id != map_id or _discovery_by_id(discovery_id).is_empty() or not _pending_discoveries.has(discovery_id):
		return false
	_pending_discoveries.erase(discovery_id)
	if accepted and not _known_discoveries.has(discovery_id):
		_known_discoveries.append(discovery_id)
		_discovery_pulse_id = discovery_id
		_discovery_pulse_remaining = DISCOVERY_PULSE_DURATION
		if show_notice:
			_show_discovery_notice(discovery_id)
	_apply_known_discoveries()
	_refresh_host_landmarks()
	queue_redraw()
	return true

func _show_discovery_notice(discovery_id: String) -> void:
	if _discovery_by_id(discovery_id).is_empty() or not is_instance_valid(_discovery_notice_panel):
		return
	_discovery_notice_id = discovery_id
	_discovery_notice_remaining = DISCOVERY_NOTICE_DURATION
	_update_discovery_notice_text()
	_discovery_notice_panel.visible = true
	if _mounted:
		_update_navigation_hint()

func _clear_discovery_notice() -> void:
	_discovery_notice_id = ""
	_discovery_notice_remaining = 0.0
	if is_instance_valid(_discovery_notice_panel):
		_discovery_notice_panel.visible = false

func _update_discovery_notice_text() -> void:
	if not is_instance_valid(_discovery_notice_label) or _discovery_notice_id.is_empty():
		return
	var discovery := _discovery_by_id(_discovery_notice_id)
	if discovery.is_empty():
		_clear_discovery_notice()
		return
	_discovery_notice_label.text = _localized_map_copy(
		"FRM_EXPLORATION_DISCOVERY_FOUND_LABEL", "发现 · %s"
	) % [_discovery_name_copy(discovery)]

func _apply_known_discoveries() -> void:
	if _host == null:
		return
	var targets: Array = _read_host_targets()
	for discovery: Dictionary in _discoveries:
		var discovery_id := str(discovery["id"])
		var index := _target_index(targets, _target_id(discovery_id))
		if index < 0:
			continue
		var target: Dictionary = targets[index]
		target["label"] = _discovery_label(discovery)
		target["color"] = FOUND_COLOR if _known_discoveries.has(discovery_id) else DISCOVERY_COLOR
		targets[index] = target
	_host.set("targets", targets)

func _refresh_host_landmarks() -> void:
	if _host == null:
		return
	var map_art: Variant = _host.get("map_art")
	if map_art == null:
		return
	var landmarks: Array[Dictionary] = []
	var visible_targets: Array = _read_host_targets()
	if _host.has_method("_landmark_data"):
		var host_landmarks: Variant = _host.call("_landmark_data")
		if host_landmarks is Array:
			visible_targets = host_landmarks
	for target: Dictionary in visible_targets:
		# Discovery markers are drawn by this component with the E-specific survey
		# treatment. Hiding them from the generic Host layer prevents two labels
		# from being stacked at the same point.
		if str(target.get("id", "")).begins_with("ga_discovery_"):
			continue
		landmarks.append({
			"id": str(target.get("id", "")),
			"position": target.get("position", Vector2.ZERO),
			"label": target.get("label", ""),
			"color": target.get("color", Color.WHITE)
		})
	map_art.call("set_landmarks", landmarks)

func _read_host_targets() -> Array:
	if _host == null:
		return []
	var value: Variant = _host.get("targets")
	return value if value is Array else []

func _find_navigation_player() -> Node2D:
	for candidate: Node in get_tree().get_nodes_in_group("player"):
		if candidate is Node2D:
			return candidate as Node2D
	return null

func _nearest_navigation_target(player_position: Vector2) -> Dictionary:
	var objective_target_id := _current_objective_target_id()
	if not objective_target_id.is_empty():
		var objective_target := _navigation_target_by_id(objective_target_id)
		if not objective_target.is_empty():
			return objective_target
	var nearest: Dictionary = {}
	var nearest_distance := INF
	for value: Variant in _read_host_targets():
		if not value is Dictionary:
			continue
		var target: Dictionary = value
		var target_id := str(target.get("id", ""))
		if target_id.is_empty() or target_id.begins_with("ga_discovery_"):
			continue
		var point_value: Variant = target.get("position", null)
		if not point_value is Vector2:
			continue
		var world_position: Vector2 = to_global(point_value)
		var distance := player_position.distance_to(world_position)
		if distance >= nearest_distance:
			continue
		nearest_distance = distance
		nearest = {
			"id": target_id,
			"label": _navigation_display_label(target),
			"position": world_position
		}
	return nearest

func _navigation_display_label(target: Dictionary) -> String:
	if _host != null and _host.has_method("_target_display_label"):
		return str(_host.call("_target_display_label", target))
	return str(target.get("label", target.get("id", "")))

func _current_objective_target_id() -> String:
	if _host == null or not _host.has_method("get_frm_ui_context"):
		return ""
	var value: Variant = _host.call("get_frm_ui_context")
	if not value is Dictionary:
		return ""
	return str(value.get("objective_target_id", "")).strip_edges()

func _navigation_target_by_id(target_id: String) -> Dictionary:
	for value: Variant in _read_host_targets():
		if not value is Dictionary:
			continue
		var target: Dictionary = value
		if str(target.get("id", "")) != target_id:
			continue
		var point_value: Variant = target.get("position", null)
		if not point_value is Vector2:
			return {}
		return {
			"id": target_id,
			"label": _navigation_display_label(target),
			"position": to_global(point_value)
		}
	return {}

func _update_navigation_hint() -> void:
	if _navigation_panel == null or not is_instance_valid(_navigation_panel):
		return
	# During an active sparring round the world objective does not change, but
	# its large edge card covers the opponents and their attack telegraphs.
	if _host != null and _host.has_method("is_optional_practice_active") \
		and bool(_host.call("is_optional_practice_active")):
		_navigation_panel.visible = false
		_navigation_hint_remaining = 0.0
		_navigation_required_last_frame = false
		_has_navigation_player_position = false
		_set_navigation_target("")
		return
	var player := _find_navigation_player()
	if player == null:
		_navigation_panel.visible = false
		_navigation_hint_remaining = 0.0
		_navigation_required_last_frame = false
		_has_navigation_player_position = false
		_set_navigation_target("")
		return
	var target := _nearest_navigation_target(player.global_position)
	if target.is_empty():
		_navigation_panel.visible = false
		_navigation_hint_remaining = 0.0
		_navigation_required_last_frame = false
		_has_navigation_player_position = false
		_set_navigation_target("")
		return
	var target_id := str(target.get("id", ""))
	var target_changed := target_id != _navigation_target_id
	_set_navigation_target(target_id)
	_navigation_target_label.text = str(target.get("label", target_id))
	_fit_navigation_hint_panel()
	var moved_since_hint := false
	var move_threshold_squared := NAVIGATION_HINT_MOVE_THRESHOLD * NAVIGATION_HINT_MOVE_THRESHOLD
	if not _has_navigation_player_position:
		_has_navigation_player_position = true
		_navigation_last_player_position = player.global_position
		moved_since_hint = true
	elif _navigation_last_player_position.distance_squared_to(player.global_position) >= move_threshold_squared:
		_navigation_last_player_position = player.global_position
		moved_since_hint = true
	var canvas_transform := get_viewport().get_canvas_transform()
	var target_screen: Vector2 = canvas_transform * target.get("position", player.global_position)
	var player_screen: Vector2 = canvas_transform * player.global_position
	var viewport_size := get_viewport().get_visible_rect().size
	var visible_area := _navigation_visible_area(viewport_size)
	var target_offscreen := not visible_area.has_point(target_screen)
	var target_obscured := _navigation_target_is_obscured(player.global_position, target.get("position", player.global_position))
	var target_overlay_obscured := _navigation_target_is_overlay_obscured(target_screen)
	var show_edge_hint := target_offscreen or target_obscured or target_overlay_obscured
	var newly_required := show_edge_hint and not _navigation_required_last_frame
	_navigation_required_last_frame = show_edge_hint
	if target_changed or moved_since_hint or newly_required:
		_navigation_hint_remaining = NAVIGATION_HINT_DURATION
	_navigation_panel.visible = show_edge_hint and (target_offscreen or target_overlay_obscured or _navigation_hint_remaining > 0.0)
	if not _navigation_panel.visible:
		return
	_navigation_direction.text = _direction_arrow(target_screen - player_screen)
	var center_bounds := _navigation_panel_center_bounds(viewport_size, _navigation_panel.size)
	var target_delta := target_screen - player_screen
	var hint_center := Vector2(
		clampf(target_screen.x, center_bounds.position.x, center_bounds.end.x),
		clampf(target_screen.y, center_bounds.position.y, center_bounds.end.y)
	)
	# Keep the cue opposite the destination so it doesn't cover the route ahead.
	if absf(target_delta.x) >= absf(target_delta.y):
		hint_center.x = center_bounds.position.x if target_delta.x >= 0.0 else center_bounds.end.x
	else:
		hint_center.y = center_bounds.position.y if target_delta.y >= 0.0 else center_bounds.end.y
	hint_center = _navigation_hint_center_avoiding_overlays(hint_center, center_bounds, player_screen)
	if hint_center.x < 0.0 or hint_center.y < 0.0:
		_navigation_panel.visible = false
		return
	_navigation_panel.position = hint_center - _navigation_panel.size * 0.5

func _navigation_target_is_obscured(start_world: Vector2, target_world: Vector2) -> bool:
	var start := to_local(start_world)
	var finish := to_local(target_world)
	var distance := start.distance_to(finish)
	if distance <= 0.001:
		return false
	var steps := maxi(1, ceili(distance / 4.0))
	for obstacle: Rect2 in _obstacle_rects:
		for step in range(1, steps):
			if obstacle.has_point(start.lerp(finish, float(step) / float(steps))):
				return true
	return false

func _navigation_target_is_overlay_obscured(target_screen: Vector2) -> bool:
	for overlay in get_tree().get_nodes_in_group("frm_navigation_overlay_obstacle"):
		if overlay is Control:
			var overlay_control := overlay as Control
			if overlay_control.is_visible_in_tree() and overlay_control.get_global_rect().has_point(target_screen):
				return true
	return false

func _set_navigation_target(target_id: String) -> void:
	if _navigation_target_id == target_id:
		return
	_navigation_target_id = target_id
	if _host == null:
		return
	var map_art: Variant = _host.get("map_art")
	if map_art != null and map_art.has_method("set_navigation_target"):
		map_art.call("set_navigation_target", target_id)

func _navigation_visible_area(viewport_size: Vector2) -> Rect2:
	var top_reserve := minf(NAVIGATION_SAFE_TOP, viewport_size.y * 0.4)
	var bottom_reserve := minf(NAVIGATION_SAFE_BOTTOM, viewport_size.y * 0.32)
	var minimum_content_height := minf(76.0, viewport_size.y)
	var maximum_reserved_height := maxf(0.0, viewport_size.y - minimum_content_height)
	if top_reserve + bottom_reserve > maximum_reserved_height:
		var reserve_scale := maximum_reserved_height / (top_reserve + bottom_reserve) if top_reserve + bottom_reserve > 0.0 else 0.0
		top_reserve *= reserve_scale
		bottom_reserve *= reserve_scale
	var left := minf(NAVIGATION_SAFE_SIDE, viewport_size.x * 0.1)
	var width := maxf(0.0, viewport_size.x - left * 2.0)
	var height := maxf(0.0, viewport_size.y - top_reserve - bottom_reserve)
	return Rect2(Vector2(left, top_reserve), Vector2(width, height))

func _navigation_panel_center_bounds(viewport_size: Vector2, panel_size: Vector2) -> Rect2:
	var visible_area := _navigation_visible_area(viewport_size)
	var half_size := panel_size * 0.5
	var edge_padding := Vector2.ONE
	var minimum := visible_area.position + half_size + edge_padding
	var maximum := visible_area.end - half_size - edge_padding
	if maximum.x < minimum.x:
		minimum.x = visible_area.get_center().x
		maximum.x = minimum.x
	if maximum.y < minimum.y:
		minimum.y = visible_area.get_center().y
		maximum.y = minimum.y
	return Rect2(minimum, maximum - minimum)

func _navigation_hint_center_avoiding_overlays(
	hint_center: Vector2,
	center_bounds: Rect2,
	player_screen: Vector2 = Vector2(-1.0, -1.0)
) -> Vector2:
	var blocked_rects: Array[Rect2] = []
	if player_screen.x >= 0.0 and player_screen.y >= 0.0:
		blocked_rects.append(Rect2(
			player_screen - NAVIGATION_PLAYER_AVOIDANCE_SIZE * 0.5,
			NAVIGATION_PLAYER_AVOIDANCE_SIZE
		))
	for obstacle in get_tree().get_nodes_in_group("frm_navigation_overlay_obstacle"):
		if obstacle is Control and obstacle.is_visible_in_tree():
			blocked_rects.append((obstacle as Control).get_global_rect())
	if blocked_rects.is_empty():
		return hint_center
	var panel_half_size := _navigation_panel.size * 0.5
	var hint_rect := Rect2(hint_center - panel_half_size, _navigation_panel.size)
	var overlaps_overlay := false
	for blocked_rect: Rect2 in blocked_rects:
		if hint_rect.intersects(blocked_rect):
			overlaps_overlay = true
			break
	if not overlaps_overlay:
		return hint_center

	var candidates: Array[Vector2] = []
	for blocked_rect: Rect2 in blocked_rects:
		candidates.append_array([
			Vector2(blocked_rect.end.x + NAVIGATION_OVERLAY_GAP + panel_half_size.x, hint_center.y),
			Vector2(blocked_rect.position.x - NAVIGATION_OVERLAY_GAP - panel_half_size.x, hint_center.y),
			Vector2(hint_center.x, blocked_rect.end.y + NAVIGATION_OVERLAY_GAP + panel_half_size.y),
			Vector2(hint_center.x, blocked_rect.position.y - NAVIGATION_OVERLAY_GAP - panel_half_size.y)
		])
	var best_center := Vector2(-1.0, -1.0)
	var best_distance := INF
	for candidate: Vector2 in candidates:
		var resolved := Vector2(
			clampf(candidate.x, center_bounds.position.x, center_bounds.end.x),
			clampf(candidate.y, center_bounds.position.y, center_bounds.end.y)
		)
		var candidate_rect := Rect2(resolved - panel_half_size, _navigation_panel.size)
		var candidate_overlaps_overlay := false
		for blocked_rect: Rect2 in blocked_rects:
			if candidate_rect.intersects(blocked_rect):
				candidate_overlaps_overlay = true
				break
		if candidate_overlaps_overlay:
			continue
		var distance := resolved.distance_squared_to(hint_center)
		if distance < best_distance:
			best_distance = distance
			best_center = resolved
	return best_center

func _direction_arrow(direction: Vector2) -> String:
	if direction.length_squared() < 0.001:
		return "•"
	var angle := rad_to_deg(atan2(direction.y, direction.x))
	if angle >= -22.5 and angle < 22.5:
		return "→"
	if angle >= 22.5 and angle < 67.5:
		return "↘"
	if angle >= 67.5 and angle < 112.5:
		return "↓"
	if angle >= 112.5 and angle < 157.5:
		return "↙"
	if angle >= 157.5 or angle < -157.5:
		return "←"
	if angle >= -157.5 and angle < -112.5:
		return "↖"
	if angle >= -112.5 and angle < -67.5:
		return "↑"
	return "↗"

func _target_index(targets: Array, target_id: String) -> int:
	for index in range(targets.size()):
		if str(targets[index].get("id", "")) == target_id:
			return index
	return -1

func _target_id(discovery_id: String) -> String:
	return "ga_discovery_%s_%s" % [map_id.trim_prefix("frm_map_").trim_prefix("u3_frm_map_"), discovery_id]

func _discovery_by_id(discovery_id: String) -> Dictionary:
	for discovery: Dictionary in _discoveries:
		if str(discovery["id"]) == discovery_id:
			return discovery
	return {}

func _discovery_label(discovery: Dictionary) -> String:
	var discovery_id := str(discovery["id"])
	var found := _known_discoveries.has(discovery_id)
	var template_key := "FRM_EXPLORATION_DISCOVERY_FOUND_TARGET" if found else "FRM_EXPLORATION_DISCOVERY_SEARCH_TARGET"
	var fallback := "已记：%s" if found else "探寻：%s"
	return _localized_map_copy(template_key, fallback) % [_discovery_name_copy(discovery)]

func _discovery_name_copy(discovery: Dictionary) -> String:
	return _localized_map_copy(
		_map_copy_key("DISCOVERY", str(discovery.get("id", ""))),
		str(discovery.get("label", ""))
	)

func get_discovery_label(discovery_id: String) -> String:
	var discovery := _discovery_by_id(discovery_id)
	return _discovery_label(discovery) if not discovery.is_empty() else ""

func get_discovery_name(discovery_id: String) -> String:
	var discovery := _discovery_by_id(discovery_id)
	return _discovery_name_copy(discovery) if not discovery.is_empty() else ""

func _discovery_art_label(discovery: Dictionary, found: bool) -> String:
	var name_copy := _discovery_name_copy(discovery)
	if found:
		return _localized_map_copy("FRM_EXPLORATION_DISCOVERY_FOUND_LABEL", "已记 · %s") % [name_copy]
	var binding := _interaction_key_binding()
	if binding.is_empty():
		return _localized_map_copy("FRM_EXPLORATION_DISCOVERY_SEARCH_TARGET", "探寻：%s") % [name_copy]
	return _localized_map_copy("FRM_EXPLORATION_DISCOVERY_SEARCH_LABEL", "%s · 探寻：%s") % [binding, name_copy]

func _interaction_key_binding() -> String:
	if not InputMap.has_action("interact"):
		return ""
	for event: InputEvent in InputMap.action_get_events("interact"):
		if not event is InputEventKey:
			continue
		var key_event := event as InputEventKey
		var keycode := key_event.physical_keycode if key_event.physical_keycode != 0 else key_event.keycode
		if keycode != 0:
			return OS.get_keycode_string(keycode)
	return ""

func get_discovery_target_ids() -> Array[String]:
	var result: Array[String] = []
	for discovery: Dictionary in _discoveries:
		result.append(_target_id(str(discovery["id"])))
	return result


func is_discovery_pending(discovery_id: String) -> bool:
	return _pending_discoveries.has(discovery_id) and not _discovery_by_id(discovery_id).is_empty()


func get_discovery_position(discovery_id: String) -> Vector2:
	var discovery := _discovery_by_id(discovery_id)
	return discovery.get("position", Vector2.ZERO)

func get_discovery_ids() -> Array[String]:
	var result: Array[String] = []
	for discovery: Dictionary in _discoveries:
		result.append(str(discovery["id"]))
	return result

func get_hazard_cues() -> Array[Dictionary]:
	var cues: Array[Dictionary] = []
	for index in range(_hazards.size()):
		var cue: Dictionary = _hazards[index].duplicate(true)
		cue["label"] = _localized_map_copy(
			_map_copy_key("HAZARD", str(index + 1)), str(cue.get("label", ""))
		)
		cues.append(cue)
	return cues


## Route captions are local presentation hints, not world or quest facts.
func get_route_labels() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var routes: Array = _layout.get("route_labels", [])
	for index in range(routes.size()):
		var cue: Dictionary = routes[index].duplicate(true)
		var route_name := "A" if index == 0 else "B"
		cue["label"] = _localized_map_copy(
			_map_copy_key("ROUTE", route_name), str(cue.get("label", ""))
		)
		result.append(cue)
	return result

func get_collision_rects() -> Array[Rect2]:
	return _obstacle_rects.duplicate()

func get_obstacle_bodies() -> Array[StaticBody2D]:
	return _obstacle_bodies.duplicate()

## Deterministic map-local coverage report used by the focused Godot runner.
func navigation_audit(target_positions: Array[Vector2]) -> Dictionary:
	var connected := _routes.size() == 2 and _routes[0].size() >= 2 and _routes[1].size() >= 2
	if connected:
		connected = _routes[0][0].distance_to(_routes[1][0]) <= 0.1 and _routes[0][-1].distance_to(_routes[1][-1]) <= 0.1
	var routes_clear := connected
	var route_points_in_bounds := connected
	for route: PackedVector2Array in _routes:
		for point: Vector2 in route:
			route_points_in_bounds = route_points_in_bounds and MAP_BOUNDS.grow(-PLAYER_CLEARANCE).has_point(point)
		for obstacle: Rect2 in _obstacle_rects:
			routes_clear = routes_clear and _trail_clears_rect(route, obstacle, PLAYER_CLEARANCE + 2.0)
	var unreachable := 0
	for point: Vector2 in target_positions:
		if _distance_to_network(point) > INTERACTION_RADIUS:
			unreachable += 1
	for discovery: Dictionary in _discoveries:
		if _distance_to_network(discovery["position"]) > INTERACTION_RADIUS:
			unreachable += 1
	var overlapping_discoveries := 0
	for discovery: Dictionary in _discoveries:
		for target: Dictionary in _read_host_targets():
			if str(target.get("id", "")).begins_with("ga_discovery_"):
				continue
			if str(discovery.get("adjacent_target_id", "")) == str(target.get("id", "")):
				continue
			if discovery["position"].distance_to(target.get("position", Vector2.ZERO)) < INTERACTION_RADIUS:
				overlapping_discoveries += 1
	var all_trails_clear := true
	for trail: Dictionary in _trails:
		for obstacle: Rect2 in _obstacle_rects:
			all_trails_clear = all_trails_clear and _trail_clears_rect(trail["points"], obstacle, PLAYER_CLEARANCE + 2.0)
	return {
		"routes_connected": connected,
		"routes_clear": routes_clear,
		"route_points_in_bounds": route_points_in_bounds,
		"route_divergence": _route_divergence_distance() if connected else 0.0,
		"route_labels_complete": not _layout.has("route_labels") or get_route_labels().size() == 2,
		"route_labels_in_bounds": not _layout.has("route_labels") or _route_labels_in_bounds(),
		"all_approaches_clear": all_trails_clear,
		"targets_reachable": unreachable == 0,
		"unreachable_count": unreachable,
		"overlapping_discoveries": overlapping_discoveries,
		"route_length_delta": absf(_path_length(_routes[0]) - _path_length(_routes[1])) if _routes.size() == 2 else 0.0,
		"obstacle_count": _obstacle_rects.size()
	}

func _distance_to_network(point: Vector2) -> float:
	var best := INF
	for trail: Dictionary in _trails:
		var points: PackedVector2Array = trail["points"]
		for index in range(points.size() - 1):
			best = minf(best, point.distance_to(_closest_point_on_segment(point, points[index], points[index + 1])))
	return best

func _route_divergence_distance() -> float:
	if _routes.size() != 2:
		return 0.0
	return maxf(_max_distance_from_route(_routes[0], _routes[1]), _max_distance_from_route(_routes[1], _routes[0]))

func _route_labels_in_bounds() -> bool:
	var labels := get_route_labels()
	if labels.is_empty():
		return not _layout.has("route_labels")
	if labels.size() != 2:
		return false
	for cue: Dictionary in labels:
		var point: Vector2 = cue.get("position", Vector2.ZERO)
		var label := str(cue.get("label", ""))
		var text_width := ThemeDB.fallback_font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		if not MAP_BOUNDS.grow(-8.0).has_point(point) or label.is_empty() or point.x + text_width + 18.0 > MAP_BOUNDS.end.x - 8.0 or point.y + 22.0 > MAP_BOUNDS.end.y - 8.0:
			return false
	return true

func _max_distance_from_route(source: PackedVector2Array, other: PackedVector2Array) -> float:
	var maximum := 0.0
	for index in range(source.size() - 1):
		var start := source[index]
		var finish := source[index + 1]
		var steps := maxi(1, ceili(start.distance_to(finish) / 24.0))
		for step in range(steps + 1):
			var point := start.lerp(finish, float(step) / float(steps))
			maximum = maxf(maximum, _distance_to_route(point, other))
	return maximum

func _distance_to_route(point: Vector2, route: PackedVector2Array) -> float:
	var best := INF
	for index in range(route.size() - 1):
		best = minf(best, point.distance_to(_closest_point_on_segment(point, route[index], route[index + 1])))
	return best

func _path_length(points: PackedVector2Array) -> float:
	var distance := 0.0
	for index in range(points.size() - 1):
		distance += points[index].distance_to(points[index + 1])
	return distance

func get_route_paths() -> Array[PackedVector2Array]:
	var result: Array[PackedVector2Array] = []
	for route: PackedVector2Array in _routes:
		result.append(route.duplicate())
	return result

func _draw() -> void:
	var painted_navigation_active := false
	if _host != null:
		var map_art := _host.get_node_or_null("Layers/FRMMapArt") as FRMMapArt
		painted_navigation_active = map_art != null and map_art.has_internal_painted_navigation()
	if not painted_navigation_active:
		for trail: Dictionary in _trails:
			var points: PackedVector2Array = trail["points"]
			if str(trail["kind"]) == "approach":
				_draw_approach(points)
			else:
				_draw_route(points, int(trail.get("route_index", 0)))
	for obstacle: Rect2 in _obstacle_rects:
		if painted_navigation_active:
			continue
		if map_id == "u3_frm_map_hidden_ravine":
			_draw_thorn_obstacle(obstacle)
		else:
			draw_rect(obstacle, Color("303a32"))
			draw_rect(Rect2(obstacle.position + Vector2(3, 3), obstacle.size - Vector2(6, 7)), Color("59624e"))
			draw_line(obstacle.position + Vector2(4, 5), obstacle.position + Vector2(obstacle.size.x - 5, 5), Color("8b8d70", 0.72), 1.5)
	for hazard_index in range(_hazards.size()):
		var hazard: Dictionary = _hazards[hazard_index]
		var point: Vector2 = hazard["position"]
		draw_colored_polygon(PackedVector2Array([point + Vector2(0, -11), point + Vector2(10, 8), point + Vector2(-10, 8)]), Color("d2a25e"))
		var caution_copy := _localized_map_copy("FRM_EXPLORATION_CAUTION", "慎")
		var hazard_name := _localized_map_copy(
			_map_copy_key("HAZARD", str(hazard_index + 1)), str(hazard.get("label", ""))
		)
		_draw_readable_map_label(point + Vector2(13, 5), "%s · %s" % [caution_copy, hazard_name], 150.0, 10, Color("f2d6a2"))
	for discovery: Dictionary in _discoveries:
		var point: Vector2 = discovery["position"]
		var discovery_id := str(discovery["id"])
		var found := _known_discoveries.has(discovery_id)
		var color := FOUND_COLOR if found else DISCOVERY_COLOR
		if discovery_id == _discovery_pulse_id and _discovery_pulse_remaining > 0.0:
			var progress := 1.0 - _discovery_pulse_remaining / DISCOVERY_PULSE_DURATION
			var pulse_color := Color(color.r, color.g, color.b, 1.0 - progress)
			draw_arc(point, lerpf(14.0, 34.0, progress), 0.0, TAU, 32, pulse_color, 3.0 * (1.0 - progress) + 0.5, true)
		draw_circle(point, 12.0, Color(0.06, 0.09, 0.07, 0.82))
		draw_arc(point, 9.0, 0.0, TAU, 24, color, 2.0, true)
		draw_line(point + Vector2(-5, 0), point + Vector2(5, 0), color, 1.5, true)
		draw_line(point + Vector2(0, -5), point + Vector2(0, 5), color, 1.5, true)
		draw_circle(point, 2.5, color)
		_draw_readable_map_label(point + Vector2(13, -9), _discovery_art_label(discovery, found), 160.0, 10, Color("f4edda"))
	for cue: Dictionary in get_route_labels():
		if map_id != "frm_map_red_water_peak" or _route_badge_is_camera_safe(cue):
			_draw_route_badge(cue)

func _draw_route(points: PackedVector2Array, route_index: int) -> void:
	if map_id in SOFT_NAVIGATION_MAP_IDS:
		# The physical paths belong to each map's ground art. Keep a quiet trace
		# for wayfinding without drawing the old black engineering route.
		for index in range(points.size() - 1):
			var start := points[index]
			var finish := points[index + 1]
			draw_line(start, finish, Color(0.42, 0.37, 0.27, 0.22), 12.0, true)
			draw_line(start, finish, Color(0.73, 0.65, 0.48, 0.18), 5.0, true)
		return
	var accent := Color("d7bd82") if route_index == 0 else Color("a5c1ac")
	for index in range(points.size() - 1):
		var start := points[index]
		var finish := points[index + 1]
		draw_line(start, finish, Color(0.08, 0.12, 0.10, 0.88), 25.0, true)
		draw_line(start, finish, Color("9e8965") if route_index == 0 else Color("798b79"), 18.0, true)
		draw_line(start, finish, accent, 2.0 if route_index == 0 else 1.5, true)
		if route_index == 1:
			draw_dashed_line(start, finish, Color("e5e5c8", 0.74), 1.0, 9.0)
	for index in range(1, points.size() - 1):
		draw_circle(points[index], 3.0, Color(0.08, 0.12, 0.10, 0.9))
		draw_circle(points[index], 1.7, accent)
	if map_id == "frm_map_caixia_intake_route" and route_index == 0:
		_draw_qixuan_trial_wayfinding(points)

func _draw_qixuan_trial_wayfinding(points: PackedVector2Array) -> void:
	# The numbered landmarks already name each trial stage. These quiet, carved
	# chevrons make the primary trail's direction readable between those markers.
	# Skip the rock-face span: its active landmark plaque sits directly over the
	# trail there, so another cue would crowd the checkpoint.
	for index in range(points.size() - 1):
		if index == 3:
			continue
		var start := points[index]
		var delta := points[index + 1] - start
		if delta.length_squared() < 1.0:
			continue
		var direction := delta.normalized()
		var center := start.lerp(points[index + 1], 0.5)
		_draw_qixuan_chevron(center, direction)

func _draw_qixuan_chevron(center: Vector2, direction: Vector2) -> void:
	var side := Vector2(-direction.y, direction.x)
	var tip := center + direction * 8.0
	var left := center - direction * 7.0 + side * 6.0
	var right := center - direction * 7.0 - side * 6.0
	var shadow := Color("26342c", 0.94)
	var stone_glint := Color("ecd9a9", 0.96)
	draw_line(left, tip, shadow, 4.6, true)
	draw_line(right, tip, shadow, 4.6, true)
	draw_line(left, tip, stone_glint, 1.8, true)
	draw_line(right, tip, stone_glint, 1.8, true)

func _draw_approach(points: PackedVector2Array) -> void:
	if map_id in SOFT_NAVIGATION_MAP_IDS:
		for index in range(points.size() - 1):
			draw_line(points[index], points[index + 1], Color(0.68, 0.60, 0.44, 0.20), 7.0, true)
		return
	for index in range(points.size() - 1):
		draw_line(points[index], points[index + 1], Color(0.11, 0.16, 0.13, 0.78), 12.0, true)
		draw_dashed_line(points[index], points[index + 1], Color("c4b58e", 0.82), 7.0, 7.0)

func _draw_readable_map_label(position: Vector2, text: String, width: float, font_size: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	draw_string_outline(font, position, text, HORIZONTAL_ALIGNMENT_LEFT, width, font_size, 2, Color(0.035, 0.05, 0.04, 0.96))
	draw_string(font, position, text, HORIZONTAL_ALIGNMENT_LEFT, width, font_size, color)

func _draw_route_badge(cue: Dictionary) -> void:
	var point: Vector2 = cue.get("position", Vector2.ZERO)
	var label := str(cue.get("label", ""))
	if label.is_empty():
		return
	var is_primary := label.begins_with("A")
	var accent := Color("d7bd82") if is_primary else Color("a5c1ac")
	var size := ThemeDB.fallback_font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10)
	var badge := _route_badge_local_rect(cue)
	draw_rect(badge, Color(0.04, 0.07, 0.06, 0.86))
	draw_rect(badge, accent, false, 1.2)
	draw_circle(point + Vector2(9, 11), 3.0, accent)
	draw_string(ThemeDB.fallback_font, point + Vector2(16, 15), label, HORIZONTAL_ALIGNMENT_LEFT, size.x + 2.0, 10, Color("f4edda"))

func _route_badge_local_rect(cue: Dictionary) -> Rect2:
	var label := str(cue.get("label", ""))
	var point: Vector2 = cue.get("position", Vector2.ZERO)
	var text_size := ThemeDB.fallback_font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10)
	return Rect2(point, Vector2(text_size.x + 18.0, 22.0))

func _route_badge_is_camera_safe(cue: Dictionary) -> bool:
	var local_rect := _route_badge_local_rect(cue)
	var canvas_transform := get_viewport().get_canvas_transform() * global_transform
	var corners := PackedVector2Array([
		canvas_transform * local_rect.position,
		canvas_transform * (local_rect.position + Vector2(local_rect.size.x, 0.0)),
		canvas_transform * (local_rect.position + local_rect.size),
		canvas_transform * (local_rect.position + Vector2(0.0, local_rect.size.y)),
	])
	var minimum := corners[0]
	var maximum := corners[0]
	for corner in corners:
		minimum.x = minf(minimum.x, corner.x)
		minimum.y = minf(minimum.y, corner.y)
		maximum.x = maxf(maximum.x, corner.x)
		maximum.y = maxf(maximum.y, corner.y)
	var screen_rect := Rect2(minimum, maximum - minimum)
	return _route_badge_rect_fits_safe_area(screen_rect, get_viewport().get_visible_rect().size)

func _route_badge_rect_fits_safe_area(screen_rect: Rect2, viewport_size: Vector2) -> bool:
	return _navigation_visible_area(viewport_size).encloses(screen_rect)

func _draw_thorn_obstacle(obstacle: Rect2) -> void:
	_draw_obstacle_ellipse(obstacle.get_center() + Vector2(0, 5), obstacle.size * Vector2(0.48, 0.31), Color(0.12, 0.18, 0.12, 0.86))
	for index in range(5):
		var x := obstacle.position.x + 7.0 + float(index) * (obstacle.size.x - 14.0) / 4.0
		var base := Vector2(x, obstacle.position.y + obstacle.size.y - 6.0)
		var tip := Vector2(x + float(index % 2) * 3.0, obstacle.position.y + 7.0 + float(index % 3) * 4.0)
		draw_line(base, tip, Color("859365"), 3.0)
		draw_line(base.lerp(tip, 0.56), base.lerp(tip, 0.56) + Vector2(-8, -5), Color("a2a076"), 2.0)
		draw_line(base.lerp(tip, 0.38), base.lerp(tip, 0.38) + Vector2(8, -5), Color("a2a076"), 2.0)
	draw_rect(obstacle, Color("c7bd84", 0.15), false, 1.0)

func _draw_obstacle_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for index in range(25):
		var angle := TAU * float(index) / 24.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)
