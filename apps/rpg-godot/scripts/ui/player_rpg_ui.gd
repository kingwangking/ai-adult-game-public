extends CanvasLayer
const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")
## Reusable player field journal for the existing RPG Host.
## Reads Host-owned state and sends actions through the existing Inventory,
## DataManager, NPS campaign bridge, and optional local Agent hooks.

signal page_opened(page_id: String)
signal page_closed
signal story_replay_requested(event_id: String)
signal agent_opt_in_changed(enabled: bool)
signal agent_request_submitted(player_text: String)

@export var player_id: int = 1
@export var refresh_interval: float = 0.25

const PANEL_MAX_SIZE := Vector2(960.0, 600.0)
const COLOR_CHARCOAL := Color("151b1e")
const COLOR_PAPER := Color("f1e8d5")
const COLOR_BRASS := Color("b89c68")
const COLOR_MOUNTAIN := Color("87a98e")
const COLOR_CINNABAR := Color("b74b40")
const COLOR_MUTED := Color("b8c0b6")
const INK_FIELD_PAPER := Color("f7f2e4")
const INK_FIELD_HOVER := Color("eae4d2")
const INK_FIELD_SELECTED := Color("d5e0d1")
const INK_FIELD_BORDER := Color("87958a")
const INK_FIELD_FOCUS := Color("2f7367")
const INK_HIGH_CONTRAST_SURFACE := Color("202a29")
const INK_HIGH_CONTRAST_FOCUS := Color("fff0a8")
const INTERACTION_PANEL_EDGE_INSET := 8.0
const INTERACTION_PANEL_PLAYER_GAP := 12.0
const INTERACTION_PANEL_MIN_COMPACT_WIDTH := 132.0
const INTERACTION_PANEL_SIDE_HYSTERESIS := 28.0
const OPENING_MODULE_SCENES := [
	"res://scenes/levels/frm_opening_home.tscn",
	"res://scenes/levels/frm_opening_town.tscn",
	"res://scenes/levels/frm_qixuan_climb_trial.tscn",
	"res://scenes/levels/frm_opening_training_level.tscn"
]
const OPENING_MODULE_EVENTS := [
	"frm_event_departure_from_home", "frm_event_qixuan_admission_trial",
	"frm_event_formula_assessment", "frm_event_first_layer_recovery"
]
const PAGE_TITLES := {
	"inventory": "行囊",
	"quests": "旅途记录",
	"story": "剧情回看",
	"growth": "人物状态",
	"help": "操作说明",
	"pause": "暂停",
	"agent": "附近角色"
}

var _screen: Control
var _status_panel: PanelContainer
var _action_bar: HBoxContainer
var _interaction_panel: PanelContainer
var _quick_actions: HBoxContainer
var _valley_menu_button: Button
var _technique_feedback_row: HFlowContainer
var _status_location: Label
var _status_health: Label
var _status_experience: Label
var _objective_status: Label
var _objective_seal: PanelContainer
var _interaction_label: Label
var _controls_hint: Label
var _technique_status_labels: Dictionary = {}
var _technique_resource_status: Label
var _technique_availability: Dictionary = {}
var _overlay: ColorRect
var _panel: PanelContainer
var _page_title: Label
var _journal_location: Label
var _page_container: Control
var _inventory_list: ItemList
var _inventory_search: LineEdit
var _inventory_filter: OptionButton
var _inventory_empty: Label
var _item_title: Label
var _item_detail: Label
var _equip_button: Button
var _quest_list: ItemList
var _quest_search: LineEdit
var _quest_filter: OptionButton
var _quest_count: Label
var _quest_empty: Label
var _quest_current_goal: Label
var _quest_title: Label
var _quest_status: Label
var _quest_detail: Label
var _quest_progress: Label
var _cultivation_stage_summary: Label
var _growth_summary: Label
var _technique_summary: Label
var _resource_meters: Dictionary = {}
var _pause_summary: Label
var _save_status_label: Label
var _help_rows: VBoxContainer
var _help_binding_labels: Dictionary = {}
var _help_row_titles: Dictionary = {}
var _story_summary: Label
var _story_detail: Label
var _message: Label
var _save_button: Button
var _pause_save_button: Button
var _settings_button: Button
var _resume_button: Button
var _pages: Dictionary = {}
var _nav_buttons: Dictionary = {}
var _story_replay_buttons: Dictionary = {}
var _story_replay_status_labels: Dictionary = {}
var _story_entry_by_id: Dictionary = {}
var _story_detail_event_id := ""
var _agent_tab_button: Button
var _agent_opt_in: CheckButton
var _agent_input: LineEdit
var _agent_submit_button: Button
var _agent_response: Label
var _agent_status: Label
var _agent_context_available := false
var _agent_opted_in := false
var _agent_pending := false
var _inventory_rows: Array[ContentItem] = []
var _selected_content: ContentItem
var _quest_rows: Array[Dictionary] = []
var _selected_quest: Dictionary = {}
var _current_page := ""
var _modal_open := false
var _owns_pause := false
var _refresh_elapsed := 0.0
var _objective_copy := ""
var _interaction_copy := ""
var _interaction_action := ""
var _interaction_panel_compact_side := 0
var _interaction_panel_height_fit_queued := false
var _interaction_panel_height_fit_signature := ""
var _ui_text_scale := 1.0
var _high_contrast_ui := false
var _previous_focus: Control
var _button_theme: Theme


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("player_rpg_ui")
	_build_interface()
	if InkUi.enabled():
		for ink_panel in [_panel, _interaction_panel]:
			ink_panel.add_theme_stylebox_override("panel", InkUi.panel(ink_panel == _interaction_panel))
			_ink_paper_text(ink_panel)
			_ink_paper_buttons(ink_panel)
	if not DataManager.game_saved.is_connected(_refresh_save_status):
		DataManager.game_saved.connect(_refresh_save_status)
	if not DataManager.game_loaded.is_connected(_refresh_save_status):
		DataManager.game_loaded.connect(_refresh_save_status)
	_refresh_save_status()
	_refresh_controls_hint()
	_sync_world_hud_visibility()
	var prefs: UserPrefs = Globals.user_prefs if is_instance_valid(Globals) else null
	if prefs != null:
		apply_accessibility_preferences(prefs.ui_text_scale, prefs.high_contrast_ui)
	elif InkUi.enabled():
		_apply_ink_paper_native_readability()
	if get_viewport() != null and not get_viewport().size_changed.is_connected(_layout_modal):
		get_viewport().size_changed.connect(_layout_modal)
	_layout_modal()
	_refresh_all()
	clear_interaction_prompt()


func _ink_paper_text(node: Node) -> void:
	if node is Label or node is RichTextLabel:
		(node as Control).add_theme_color_override("font_color", InkUi.INK)
		(node as Control).add_theme_color_override("default_color", InkUi.INK)
	for child in node.get_children():
		if child is BaseButton:
			continue
		_ink_paper_text(child)


func _ink_paper_buttons(node: Node) -> void:
	if node is Button:
		var button := node as Button
		InkUi.apply_button(button, button.custom_minimum_size.y > 0.0 and button.custom_minimum_size.y < 30.0)
	for child in node.get_children():
		_ink_paper_buttons(child)


func _ink_paper_high_contrast_buttons(node: Node) -> void:
	if node is Button:
		var button := node as Button
		button.add_theme_stylebox_override("normal", _button_style(Color("202a29"), Color("8c9a8d")))
		button.add_theme_stylebox_override("hover", _button_style(Color("34423c"), INK_HIGH_CONTRAST_FOCUS))
		button.add_theme_stylebox_override("pressed", _button_style(Color("45635a"), INK_HIGH_CONTRAST_FOCUS))
		button.add_theme_stylebox_override("disabled", _button_style(Color("202a29"), Color("8c9a8d")))
		var focus := StyleBoxFlat.new()
		focus.bg_color = Color.TRANSPARENT
		focus.draw_center = false
		focus.set_border_width_all(3)
		focus.border_color = INK_HIGH_CONTRAST_FOCUS
		button.add_theme_stylebox_override("focus", focus)
		button.add_theme_color_override("font_color", Color("fffdf3"))
		button.add_theme_color_override("font_hover_color", Color("fffdf3"))
		button.add_theme_color_override("font_hover_pressed_color", Color("fffdf3"))
		button.add_theme_color_override("font_pressed_color", Color("fffdf3"))
		button.add_theme_color_override("font_focus_color", Color("fffdf3"))
		button.add_theme_color_override("font_disabled_color", Color("d3d8d0"))
	for child in node.get_children():
		_ink_paper_high_contrast_buttons(child)


## Explicitly style the existing quest card, inventory/quest rows and filters on the trial paper.
func _apply_ink_paper_native_readability() -> void:
	if not InkUi.enabled():
		return
	var high_contrast := _high_contrast_ui
	var field_surface := INK_HIGH_CONTRAST_SURFACE if high_contrast else INK_FIELD_PAPER
	var foreground := Color("fffdf3") if high_contrast else InkUi.INK
	var muted_foreground := Color("d3d8d0") if high_contrast else Color("617168")
	var field_border := Color("8c9a8d") if high_contrast else INK_FIELD_BORDER
	var focus_border := INK_HIGH_CONTRAST_FOCUS if high_contrast else INK_FIELD_FOCUS
	var selected_surface := Color("45635a") if high_contrast else INK_FIELD_SELECTED
	var hover_surface := Color("34423c") if high_contrast else INK_FIELD_HOVER
	for ink_panel in [_panel, _interaction_panel]:
		if not is_instance_valid(ink_panel):
			continue
		if high_contrast:
			var dark_panel := _style(COLOR_CHARCOAL, focus_border)
			dark_panel.set_border_width_all(3)
			ink_panel.add_theme_stylebox_override("panel", dark_panel)
			_ink_paper_high_contrast_buttons(ink_panel)
		else:
			ink_panel.add_theme_stylebox_override("panel", InkUi.panel(ink_panel == _interaction_panel))
			_ink_paper_buttons(ink_panel)
	var current_goal_card := _screen.find_child("QuestCurrentGoalCard", true, false) as PanelContainer if is_instance_valid(_screen) else null
	if is_instance_valid(current_goal_card):
		var goal_panel: StyleBox = _style(COLOR_CHARCOAL, focus_border) if high_contrast else InkUi.panel(true)
		current_goal_card.add_theme_stylebox_override("panel", goal_panel)
	for line_edit: LineEdit in [_inventory_search, _quest_search]:
		if not is_instance_valid(line_edit):
			continue
		var normal := _style(field_surface, field_border)
		normal.set_corner_radius_all(3)
		normal.content_margin_left = 8
		normal.content_margin_right = 8
		normal.content_margin_top = 4
		normal.content_margin_bottom = 4
		line_edit.add_theme_stylebox_override("normal", normal)
		line_edit.add_theme_stylebox_override("read_only", normal.duplicate())
		var focus := StyleBoxFlat.new()
		focus.bg_color = Color.TRANSPARENT
		focus.draw_center = false
		focus.set_border_width_all(3 if high_contrast else 2)
		focus.border_color = focus_border
		line_edit.add_theme_stylebox_override("focus", focus)
		line_edit.add_theme_color_override("font_color", foreground)
		line_edit.add_theme_color_override("font_uneditable_color", muted_foreground)
		line_edit.add_theme_color_override("font_placeholder_color", muted_foreground)
		line_edit.add_theme_color_override("font_selected_color", foreground)
		line_edit.add_theme_color_override("caret_color", focus_border)
		line_edit.add_theme_color_override("selection_color", selected_surface)
		line_edit.add_theme_color_override("clear_button_color", muted_foreground)
	for item_list: ItemList in [_inventory_list, _quest_list]:
		if not is_instance_valid(item_list):
			continue
		var panel := _style(field_surface, field_border)
		panel.set_corner_radius_all(3)
		panel.content_margin_left = 6
		panel.content_margin_right = 6
		panel.content_margin_top = 4
		panel.content_margin_bottom = 4
		item_list.add_theme_stylebox_override("panel", panel)
		item_list.add_theme_color_override("font_color", foreground)
		item_list.add_theme_color_override("font_selected_color", foreground)
		item_list.add_theme_color_override("font_hovered_color", foreground)
		item_list.add_theme_color_override("font_hovered_selected_color", foreground)
		item_list.add_theme_color_override("font_disabled_color", muted_foreground)
		item_list.add_theme_color_override("font_disabled_hovered_color", muted_foreground)
		item_list.add_theme_color_override("guide_color", field_border)
		var selected := _style(selected_surface, INK_HIGH_CONTRAST_FOCUS if high_contrast else INK_FIELD_FOCUS)
		selected.set_corner_radius_all(2)
		var selected_focus := selected.duplicate()
		selected_focus.set_border_width_all(3 if high_contrast else 2)
		var hovered := _style(hover_surface, field_border)
		hovered.set_corner_radius_all(2)
		item_list.add_theme_stylebox_override("selected", selected)
		item_list.add_theme_stylebox_override("selected_focus", selected_focus)
		item_list.add_theme_stylebox_override("hovered_selected", selected)
		item_list.add_theme_stylebox_override("hovered_selected_focus", selected_focus)
		item_list.add_theme_stylebox_override("hovered", hovered)
		var focus_ring := StyleBoxFlat.new()
		focus_ring.bg_color = Color.TRANSPARENT
		focus_ring.draw_center = false
		focus_ring.set_border_width_all(3 if high_contrast else 2)
		focus_ring.border_color = focus_border
		item_list.add_theme_stylebox_override("focus", focus_ring)


func _process(delta: float) -> void:
	_refresh_elapsed += delta
	if _refresh_elapsed < maxf(refresh_interval, 0.05):
		return
	_refresh_elapsed = 0.0
	_refresh_all(false)


func _input(event: InputEvent) -> void:
	if not _modal_open or _external_settings_open() or _story_is_active():
		return
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if not key_event.pressed or key_event.echo:
			return
	elif event is InputEventJoypadButton:
		if not (event as InputEventJoypadButton).pressed:
			return
	else:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close_panel()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if not key_event.pressed or key_event.echo:
			return
	elif event is InputEventJoypadButton:
		if not (event as InputEventJoypadButton).pressed:
			return
	else:
		return
	if _external_settings_open():
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if _modal_open:
			_close_panel()
		else:
			_show_page("pause")
		return
	if _modal_open:
		if event.is_action_pressed("inventory"):
			_show_page("inventory")
		elif event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_J:
			_show_page("quests")
		elif event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_C:
			_show_page("growth")
		return
	if event.is_action_pressed("inventory"):
		_show_page("inventory")
	elif event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_J:
		_show_page("quests")
	elif event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_C:
		_show_page("growth")


## The current interaction component supplies a prompt; this UI never fires it.
func set_interaction_prompt(copy: String, action_copy: String = "") -> void:
	_interaction_copy = copy.strip_edges()
	_interaction_action = action_copy.strip_edges()
	_refresh_interaction_prompt()


func clear_interaction_prompt() -> void:
	set_interaction_prompt("", "")


func _refresh_interaction_prompt() -> void:
	if not is_instance_valid(_interaction_label):
		return
	if _interaction_copy.is_empty():
		_interaction_label.text = _default_interaction_hint()
		return
	var action_copy := _resolved_interaction_action()
	# Keep the field strip to one line; the Help page retains every binding.
	for action_name in ["interact", "character_talk"]:
		var all_bindings := _action_binding(action_name)
		action_copy = action_copy.replace(all_bindings, all_bindings.get_slice(" / ", 0))
	_interaction_label.text = "%s   ·   %s" % [_interaction_copy, action_copy]


func _default_interaction_hint() -> String:
	var key := "FRM_UI_DEFAULT_INTERACTION_HINT"
	var copy := TranslationServer.translate(key)
	if copy == key:
		copy = "靠近标记：%s 互动 · %s 对话"
	return copy % [
		_action_binding("interact").get_slice(" / ", 0),
		_action_binding("character_talk").get_slice(" / ", 0)
	]


func _resolved_interaction_action() -> String:
	if not _interaction_action.is_empty():
		# The world supplies fully resolved labels. A key such as E or Q is a
		# valid user binding, so treating it as a placeholder here can swap it.
		return _interaction_action
	var key := "FRM_WORLD_INTERACT_ACTION"
	var copy := TranslationServer.translate(key)
	if copy == key:
		copy = "%s 互动"
	return copy % [_action_binding("interact")]


## Optional objective copy is supplied by the current level; quest truth stays in DataGame.
func set_objective_hint(copy: String) -> void:
	_objective_copy = copy.strip_edges()
	_refresh_context_labels()


func refresh() -> void:
	_refresh_all()


## Presentation-only controls for the existing settings menu. No Host data is changed.
func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
	_ui_text_scale = clampf(text_scale, 0.9, 1.4)
	_high_contrast_ui = high_contrast
	if not is_instance_valid(_screen):
		return
	for node: Node in _screen.find_children("*", "Control", true, false):
		var control := node as Control
		if control is Label or control is BaseButton or control is LineEdit or control is ItemList:
			if not control.has_meta("accessibility_base_font_size"):
				control.set_meta("accessibility_base_font_size", maxi(1, control.get_theme_font_size("font_size")))
			var base_size := int(control.get_meta("accessibility_base_font_size"))
			var target_size := maxi(1, roundi(float(base_size) * _ui_text_scale))
			if control.get_theme_font_size("font_size") != target_size:
				control.add_theme_font_size_override("font_size", target_size)
		if control is Label or control is BaseButton or control is LineEdit or control is ItemList:
			if not control.has_meta("accessibility_base_font_color"):
				control.set_meta("accessibility_base_font_color", control.get_theme_color("font_color"))
			var base_color: Color = control.get_meta("accessibility_base_font_color")
			var target_color := Color("fffdf3") if high_contrast else base_color
			if control.get_theme_color("font_color") != target_color:
				control.add_theme_color_override("font_color", target_color)
		if control is PanelContainer:
			var panel := control as PanelContainer
			if not panel.has_meta("accessibility_base_panel_style"):
				var original := panel.get_theme_stylebox("panel")
				if original is StyleBoxFlat:
					panel.set_meta("accessibility_base_panel_style", original.duplicate())
			var base_panel: Variant = panel.get_meta("accessibility_base_panel_style") if panel.has_meta("accessibility_base_panel_style") else null
			if base_panel is StyleBoxFlat:
				var accessible_panel := (base_panel as StyleBoxFlat).duplicate()
				if high_contrast:
					accessible_panel.border_color = Color("fff0a8")
					accessible_panel.set_border_width_all(3)
				panel.add_theme_stylebox_override("panel", accessible_panel)
		if control is BaseButton:
			var button := control as BaseButton
			if not button.has_meta("accessibility_base_focus_style"):
				var original_focus := button.get_theme_stylebox("focus")
				if original_focus is StyleBoxFlat:
					button.set_meta("accessibility_base_focus_style", original_focus.duplicate())
			var base_focus: Variant = button.get_meta("accessibility_base_focus_style") if button.has_meta("accessibility_base_focus_style") else null
			if base_focus is StyleBoxFlat:
				var accessible_focus := (base_focus as StyleBoxFlat).duplicate()
				if high_contrast:
					accessible_focus.border_color = Color("fff0a8")
					accessible_focus.set_border_width_all(3)
				button.add_theme_stylebox_override("focus", accessible_focus)
	_refresh_controls_hint()
	_sync_world_hud_visibility()
	if InkUi.enabled():
		_apply_ink_paper_native_readability()


func open_page(page_id: String) -> bool:
	return _show_page(page_id)


func close_page() -> void:
	_close_panel()


func _build_interface() -> void:
	_screen = Control.new()
	_screen.name = "Screen"
	_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_screen)

	_build_status_panel()
	_build_action_bar()
	_build_interaction_bar()
	_build_modal()


func _build_status_panel() -> void:
	_status_panel = PanelContainer.new()
	_status_panel.name = "StatusPanel"
	_status_panel.position = Vector2(8, 8)
	_status_panel.custom_minimum_size = Vector2(286, 118)
	_status_panel.add_theme_stylebox_override("panel", _style(COLOR_CHARCOAL, COLOR_BRASS))
	_screen.add_child(_status_panel)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 2)
	_status_panel.add_child(rows)
	_status_location = _label("旅途中", 15, COLOR_BRASS)
	_status_location.name = "LocationStatus"
	rows.add_child(_status_location)
	_status_health = _label("生命  — / —", 13, COLOR_PAPER)
	_status_health.name = "HealthStatus"
	rows.add_child(_status_health)
	_status_experience = _label("经验  —", 12, COLOR_MOUNTAIN)
	_status_experience.name = "ExperienceStatus"
	rows.add_child(_status_experience)
	var objective_row := HBoxContainer.new()
	objective_row.name = "ObjectiveRow"
	objective_row.add_theme_constant_override("separation", 6)
	rows.add_child(objective_row)
	_objective_seal = PanelContainer.new()
	_objective_seal.name = "ObjectiveSeal"
	_objective_seal.custom_minimum_size = Vector2(20, 20)
	_objective_seal.add_theme_stylebox_override("panel", _style(COLOR_CINNABAR, COLOR_CINNABAR))
	var seal_copy := _label("目", 9, COLOR_PAPER)
	seal_copy.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	seal_copy.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_objective_seal.add_child(seal_copy)
	objective_row.add_child(_objective_seal)
	_objective_status = _label("当前目标  尚无额外提示。", 11, Color(0.83, 0.87, 0.81))
	_objective_status.name = "ObjectiveStatus"
	_objective_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_objective_status.max_lines_visible = 2
	_objective_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	objective_row.add_child(_objective_status)


func _sync_world_hud_visibility() -> void:
	if not is_instance_valid(_status_panel):
		return
	var world := get_parent()
	var frm_hud_present := world != null and world.has_node("FRMWorldHUD")
	var compact_field := frm_hud_present
	_status_panel.visible = not frm_hud_present
	# FRM already owns its chapter/objective/resource and control HUD. Keep the
	# lower strip to its contextual prompt and shortcuts instead of repeating them.
	if is_instance_valid(_action_bar):
		_action_bar.visible = not frm_hud_present
	if is_instance_valid(_controls_hint):
		_controls_hint.visible = not frm_hud_present
	if is_instance_valid(_technique_feedback_row):
		_technique_feedback_row.visible = not frm_hud_present
	if is_instance_valid(_quick_actions):
		_quick_actions.visible = false
	if is_instance_valid(_valley_menu_button):
		_valley_menu_button.visible = compact_field
	if is_instance_valid(_interaction_panel):
		_interaction_panel.visible = not _world_dialogue_is_open(world)
		if frm_hud_present and _interaction_panel.visible:
			_sync_interaction_panel_avoidance(true)
		else:
			var strip_height := maxf(104.0, _interaction_panel.get_combined_minimum_size().y + 10.0)
			var compact_strip_height := maxf(49.0, _interaction_panel.get_combined_minimum_size().y + INTERACTION_PANEL_EDGE_INSET)
			_interaction_panel.offset_top = -compact_strip_height if frm_hud_present else -strip_height
			_sync_interaction_panel_avoidance(false)


func _sync_interaction_panel_avoidance(enabled: bool) -> void:
	if not is_instance_valid(_interaction_panel):
		return
	var viewport := get_viewport()
	if not enabled or viewport == null:
		_reset_interaction_panel_horizontal_layout()
		return
	# Canvas-item coordinates use the stretched logical viewport, while Window.size
	# is the physical client size (e.g. 1024x576 for this game's 640x360 canvas).
	var viewport_size := viewport.get_visible_rect().size
	if viewport_size.x <= INTERACTION_PANEL_EDGE_INSET * 2.0:
		_reset_interaction_panel_horizontal_layout()
		return
	var prior_compact_side := _interaction_panel_compact_side
	_set_interaction_panel_horizontal_bounds(INTERACTION_PANEL_EDGE_INSET, viewport_size.x - INTERACTION_PANEL_EDGE_INSET)
	var player := _find_player()
	var player_rect := _player_visual_screen_rect(player)
	if player_rect.size.x <= 0.0 or player_rect.size.y <= 0.0:
		_interaction_panel_compact_side = 0
		_interaction_panel_height_fit_signature = ""
		_set_interaction_panel_compact_height()
		return
	var panel_rect := _interaction_panel.get_global_rect()
	if not panel_rect.intersects(player_rect):
		_interaction_panel_compact_side = 0
		_interaction_panel_height_fit_signature = ""
		_set_interaction_panel_compact_height()
		return
	_interaction_panel_compact_side = prior_compact_side
	var left_edge := INTERACTION_PANEL_EDGE_INSET
	var right_edge := viewport_size.x - INTERACTION_PANEL_EDGE_INSET
	var gap := INTERACTION_PANEL_PLAYER_GAP
	var left_candidate_end := minf(right_edge, player_rect.position.x - gap)
	var right_candidate_start := maxf(left_edge, player_rect.end.x + gap)
	var left_width := maxf(0.0, left_candidate_end - left_edge)
	var right_width := maxf(0.0, right_edge - right_candidate_start)
	var preferred_side := 1 if player_rect.get_center().x < viewport_size.x * 0.5 else -1
	var minimum_width := minf(INTERACTION_PANEL_MIN_COMPACT_WIDTH, viewport_size.x - INTERACTION_PANEL_EDGE_INSET * 2.0)
	var compact_side := _choose_interaction_panel_side(preferred_side, left_width, right_width, minimum_width, player_rect.get_center().x, viewport_size.x * 0.5)
	if compact_side == 0:
		_interaction_panel_compact_side = 0
		_interaction_panel_height_fit_signature = ""
		_set_interaction_panel_compact_height()
		return
	var available_width := left_width if compact_side < 0 else right_width
	if compact_side < 0:
		_set_interaction_panel_horizontal_bounds(left_edge, minf(right_edge, left_edge + available_width))
	else:
		_set_interaction_panel_horizontal_bounds(maxf(left_edge, right_edge - available_width), right_edge)
	_interaction_panel_compact_side = compact_side
	# A narrow prompt may wrap to another line. Re-measure its height after applying
	# the new width so the bottom strip grows upward without covering its own text.
	_set_interaction_panel_compact_height()
	var fit_signature := "%d:%d:%d:%d:%s:%.2f" % [
		compact_side,
		roundi(_interaction_panel.offset_left),
		roundi(_interaction_panel.offset_right),
		roundi(viewport_size.x),
		_interaction_label.text if is_instance_valid(_interaction_label) else "",
		_ui_text_scale,
	]
	if fit_signature != _interaction_panel_height_fit_signature:
		_interaction_panel_height_fit_signature = fit_signature
		if not _interaction_panel_height_fit_queued:
			_interaction_panel_height_fit_queued = true
			call_deferred("_fit_compact_interaction_panel_height")


func _set_interaction_panel_compact_height() -> void:
	var compact_height := maxf(49.0, _interaction_panel.get_combined_minimum_size().y + INTERACTION_PANEL_EDGE_INSET)
	if not is_equal_approx(_interaction_panel.offset_top, -compact_height):
		_interaction_panel.offset_top = -compact_height


func _fit_compact_interaction_panel_height() -> void:
	await get_tree().process_frame
	_interaction_panel_height_fit_queued = false
	if not is_instance_valid(_interaction_panel) or not _interaction_panel.visible or _interaction_panel_compact_side == 0:
		return
	var required_height := maxf(49.0, _interaction_panel.get_combined_minimum_size().y + INTERACTION_PANEL_EDGE_INSET)
	var required_top := -required_height
	if not is_equal_approx(_interaction_panel.offset_top, required_top):
		_interaction_panel.offset_top = required_top


func _choose_interaction_panel_side(preferred_side: int, left_width: float, right_width: float, minimum_width: float, player_center_x: float, viewport_midpoint: float) -> int:
	var preferred_width := right_width if preferred_side > 0 else left_width
	var other_width := left_width if preferred_side > 0 else right_width
	if _interaction_panel_compact_side != 0:
		var current_width := left_width if _interaction_panel_compact_side < 0 else right_width
		var stays_on_same_half := (_interaction_panel_compact_side > 0 and player_center_x <= viewport_midpoint + INTERACTION_PANEL_SIDE_HYSTERESIS) \
			or (_interaction_panel_compact_side < 0 and player_center_x >= viewport_midpoint - INTERACTION_PANEL_SIDE_HYSTERESIS)
		if current_width >= minimum_width and stays_on_same_half:
			return _interaction_panel_compact_side
	if preferred_width >= minimum_width:
		return preferred_side
	if other_width >= minimum_width:
		return -preferred_side
	if maxf(left_width, right_width) >= 104.0:
		return -1 if left_width >= right_width else 1
	return 0


func _set_interaction_panel_horizontal_bounds(left: float, right: float) -> void:
	var viewport_width := get_viewport().get_visible_rect().size.x
	_interaction_panel.offset_left = left
	_interaction_panel.offset_right = right - viewport_width


func _reset_interaction_panel_horizontal_layout() -> void:
	_interaction_panel_compact_side = 0
	_interaction_panel_height_fit_signature = ""
	if not is_instance_valid(_interaction_panel) or get_viewport() == null:
		return
	_interaction_panel.offset_left = INTERACTION_PANEL_EDGE_INSET
	_interaction_panel.offset_right = -INTERACTION_PANEL_EDGE_INSET


func _player_visual_screen_rect(player: Node) -> Rect2:
	if player == null or not is_instance_valid(player) or not player.is_inside_tree():
		return Rect2()
	var sprite := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite == null or not sprite.is_visible_in_tree() or sprite.sprite_frames == null:
		return Rect2()
	var animation_name := sprite.animation
	if not sprite.sprite_frames.has_animation(animation_name):
		return Rect2()
	var frame_count := sprite.sprite_frames.get_frame_count(animation_name)
	if frame_count <= 0 or sprite.frame < 0 or sprite.frame >= frame_count:
		return Rect2()
	var texture := sprite.sprite_frames.get_frame_texture(animation_name, sprite.frame)
	if texture == null:
		return Rect2()
	var local_size := texture.get_size()
	if local_size.x <= 0.0 or local_size.y <= 0.0:
		return Rect2()
	var local_origin := sprite.offset - local_size * 0.5 if sprite.centered else sprite.offset
	var local_rect := Rect2(local_origin, local_size)
	var transform := sprite.get_global_transform_with_canvas()
	var top_left := transform * local_rect.position
	var top_right := transform * Vector2(local_rect.end.x, local_rect.position.y)
	var bottom_left := transform * Vector2(local_rect.position.x, local_rect.end.y)
	var bottom_right := transform * local_rect.end
	var min_x := minf(minf(top_left.x, top_right.x), minf(bottom_left.x, bottom_right.x))
	var min_y := minf(minf(top_left.y, top_right.y), minf(bottom_left.y, bottom_right.y))
	var max_x := maxf(maxf(top_left.x, top_right.x), maxf(bottom_left.x, bottom_right.x))
	var max_y := maxf(maxf(top_left.y, top_right.y), maxf(bottom_left.y, bottom_right.y))
	return Rect2(Vector2(min_x, min_y), Vector2(max_x - min_x, max_y - min_y))


func _world_dialogue_is_open(world: Node) -> bool:
	if world == null:
		return false
	if world.has_method("is_dialogue_open"):
		return bool(world.call("is_dialogue_open"))
	for property_name: StringName in [&"active_character_balloon", &"_family_dialogue_balloon"]:
		var balloon: Variant = _read_optional_property(world, property_name, null)
		if is_instance_valid(balloon) and balloon is Node and balloon.is_inside_tree():
			return true
	return false


func _build_action_bar() -> void:
	var actions := HBoxContainer.new()
	_action_bar = actions
	actions.name = "ActionBar"
	actions.anchor_left = 1.0
	actions.anchor_right = 1.0
	actions.offset_left = -330
	actions.offset_top = 10
	actions.offset_right = -8
	actions.offset_bottom = 43
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation", 4)
	_screen.add_child(actions)
	_add_action_button(actions, "行囊 I", "inventory", 62)
	_add_action_button(actions, "任务 J", "quests", 62)
	_add_action_button(actions, "状态 C", "growth", 62)
	_add_action_button(actions, "帮助", "help", 52)
	_add_action_button(actions, "暂停", "pause", 52)


func _add_action_button(parent: HBoxContainer, copy: String, page_id: String, width: float) -> void:
	var button := Button.new()
	button.text = copy
	button.custom_minimum_size = Vector2(width, 29)
	button.focus_mode = Control.FOCUS_ALL
	_style_button(button)
	button.pressed.connect(_show_page.bind(page_id))
	parent.add_child(button)


func _build_interaction_bar() -> void:
	var panel := PanelContainer.new()
	_interaction_panel = panel
	panel.name = "InteractionPanel"
	panel.anchor_left = 0.0
	panel.anchor_top = 1.0
	panel.anchor_right = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = 8
	panel.offset_top = -62
	panel.offset_right = -8
	panel.offset_bottom = -8
	var panel_style := _style(COLOR_CHARCOAL, COLOR_MOUNTAIN)
	panel_style.content_margin_top = 2
	panel_style.content_margin_bottom = 2
	panel.add_theme_stylebox_override("panel", panel_style)
	_screen.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 2)
	panel.add_child(stack)
	var prompt_row := HBoxContainer.new()
	prompt_row.add_theme_constant_override("separation", 6)
	stack.add_child(prompt_row)
	_interaction_label = _label("", 12, COLOR_PAPER)
	_interaction_label.name = "InteractionHint"
	_interaction_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_interaction_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prompt_row.add_child(_interaction_label)
	_controls_hint = _label("", 11, COLOR_MUTED)
	_controls_hint.name = "ControlsHint"
	_controls_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(_controls_hint)
	_technique_feedback_row = HFlowContainer.new()
	_technique_feedback_row.name = "TechniqueFeedback"
	_technique_feedback_row.add_theme_constant_override("h_separation", 10)
	_technique_feedback_row.add_theme_constant_override("v_separation", 2)
	stack.add_child(_technique_feedback_row)
	_add_technique_status_label(_technique_feedback_row, "wind_art", COLOR_MUTED)
	_add_technique_status_label(_technique_feedback_row, "luo_yan_step", COLOR_MUTED)
	_add_technique_status_label(_technique_feedback_row, "fireball", COLOR_MUTED)
	_technique_resource_status = _label("灵力 —/— · 体力 —/—", 10, COLOR_PAPER)
	_technique_resource_status.name = "TechniqueResourceStatus"
	_technique_resource_status.tooltip_text = "显示当前角色资源；功法能否施展还取决于当前剧情、场景和资源。"
	_technique_feedback_row.add_child(_technique_resource_status)
	_refresh_controls_hint()
	_quick_actions = HBoxContainer.new()
	_quick_actions.name = "QuickActions"
	_quick_actions.add_theme_constant_override("separation", 6)
	stack.add_child(_quick_actions)
	_add_quick_action_button("QuickInventoryButton", "行囊", "inventory")
	_add_quick_action_button("QuickQuestButton", "任务", "quests")
	_add_quick_action_button("QuickGrowthButton", "状态", "growth")
	_add_quick_action_button("QuickHelpButton", "操作说明", "help")
	_add_quick_action_button("QuickPauseButton", "暂停", "pause")
	_valley_menu_button = Button.new()
	_valley_menu_button.name = "ValleyMenuButton"
	_valley_menu_button.text = "旅途菜单"
	_valley_menu_button.tooltip_text = "行囊、任务、状态、操作说明与存档"
	_valley_menu_button.custom_minimum_size = Vector2(82, 24)
	_valley_menu_button.focus_mode = Control.FOCUS_ALL
	_valley_menu_button.visible = false
	_valley_menu_button.add_theme_font_size_override("font_size", 11)
	_style_button(_valley_menu_button)
	_valley_menu_button.pressed.connect(_show_page.bind("pause"))
	prompt_row.add_child(_valley_menu_button)


func _add_quick_action_button(node_name: String, copy: String, page_id: String) -> void:
	var button := Button.new()
	button.name = node_name
	button.text = copy
	button.custom_minimum_size.y = 26
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_ALL
	_style_button(button)
	for style_name: StringName in [&"normal", &"hover", &"pressed", &"focus", &"disabled"]:
		var button_style := button.get_theme_stylebox(style_name) as StyleBoxFlat
		if button_style != null:
			button_style.content_margin_top = 3
			button_style.content_margin_bottom = 3
	button.pressed.connect(_show_page.bind(page_id))
	_quick_actions.add_child(button)


func _add_technique_status_label(parent: HFlowContainer, technique_id: String, color: Color) -> void:
	var label := _label("%s · 章节记录未载入" % FRMWorldLevel.technique_key_label(technique_id), 10, color)
	label.name = "TechniqueStatus_" + technique_id
	label.tooltip_text = "%s：学会后方可使用；还需满足当前场景与资源条件。" % _technique_name(technique_id)
	parent.add_child(label)
	_technique_status_labels[technique_id] = label


func _build_modal() -> void:
	_overlay = ColorRect.new()
	_overlay.name = "ModalOverlay"
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.color = Color(0.008, 0.015, 0.025, 0.78)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.visible = false
	_screen.add_child(_overlay)

	_panel = PanelContainer.new()
	_panel.name = "JournalPanel"
	_panel.anchor_left = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_bottom = 0.5
	_panel.add_theme_stylebox_override("panel", _style(COLOR_CHARCOAL, COLOR_BRASS))
	_overlay.add_child(_panel)

	var layout := VBoxContainer.new()
	layout.name = "Layout"
	layout.add_theme_constant_override("separation", 9)
	_panel.add_child(layout)

	var header := HBoxContainer.new()
	header.name = "JournalHeader"
	layout.add_child(header)
	_page_title = _label("行旅手记", 21, Color(0.97, 0.86, 0.66))
	_page_title.name = "PageTitle"
	_page_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_page_title)
	_journal_location = _label("旅途中", 12, Color(0.8, 0.85, 0.82))
	_journal_location.name = "JournalLocation"
	_journal_location.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_journal_location.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_journal_location)
	var close_button := Button.new()
	close_button.name = "CloseButton"
	close_button.text = "关闭 Esc"
	_style_button(close_button)
	close_button.pressed.connect(_close_panel)
	header.add_child(close_button)

	var body := HBoxContainer.new()
	body.name = "JournalBody"
	body.add_theme_constant_override("separation", 10)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(body)
	var navigation := GridContainer.new()
	navigation.name = "Navigation"
	navigation.columns = 1
	navigation.custom_minimum_size.x = 126
	navigation.add_theme_constant_override("h_separation", 6)
	navigation.add_theme_constant_override("v_separation", 5)
	body.add_child(navigation)
	for page_id: String in ["inventory", "quests", "story", "growth", "help", "pause"]:
		_add_tab_button(navigation, str(PAGE_TITLES[page_id]), page_id)
	_agent_tab_button = _add_tab_button(navigation, str(PAGE_TITLES["agent"]), "agent")
	_agent_tab_button.disabled = true

	_page_container = Control.new()
	_page_container.name = "PageContainer"
	_page_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(_page_container)
	_build_inventory_page()
	_build_quest_page()
	_build_story_page()
	_build_growth_page()
	_build_help_page()
	_build_pause_page()
	_build_agent_page()

	var footer := HBoxContainer.new()
	footer.name = "Footer"
	layout.add_child(footer)
	_message = _label("", 11, Color(0.82, 0.9, 0.8))
	_message.name = "StatusMessage"
	_message.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.max_lines_visible = 2
	footer.add_child(_message)
	_save_button = Button.new()
	_save_button.name = "SaveButton"
	_save_button.text = "保存进度"
	_style_button(_save_button)
	_save_button.pressed.connect(_save_progress)
	footer.add_child(_save_button)
	_settings_button = Button.new()
	_settings_button.name = "SettingsButton"
	_settings_button.text = "声音 / 语言"
	_style_button(_settings_button)
	_settings_button.pressed.connect(_open_settings)
	footer.add_child(_settings_button)
	_resume_button = Button.new()
	_resume_button.name = "ResumeButton"
	_resume_button.text = "继续游戏"
	_style_button(_resume_button)
	_resume_button.pressed.connect(_close_panel)
	footer.add_child(_resume_button)


func _add_tab_button(parent: GridContainer, copy: String, page_id: String) -> Button:
	var button := Button.new()
	button.name = "Tab_" + page_id
	button.text = copy
	button.toggle_mode = true
	button.custom_minimum_size = Vector2(122, 34)
	button.focus_mode = Control.FOCUS_ALL
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_button(button)
	button.pressed.connect(_show_page.bind(page_id))
	parent.add_child(button)
	_nav_buttons[page_id] = button
	return button


func _prepare_page(page: Control, page_id: String) -> void:
	page.name = PAGE_TITLES.get(page_id, page_id)
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.visible = false
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_pages[page_id] = page
	_page_container.add_child(page)


func _build_inventory_page() -> void:
	var page := HBoxContainer.new()
	page.add_theme_constant_override("separation", 16)
	_prepare_page(page, "inventory")

	var list_column := VBoxContainer.new()
	list_column.name = "InventoryListColumn"
	list_column.custom_minimum_size.x = 310
	list_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_child(list_column)
	list_column.add_child(_label("随身物品", 14, Color(0.89, 0.88, 0.81)))
	var filter_row := VBoxContainer.new()
	filter_row.add_theme_constant_override("separation", 6)
	list_column.add_child(filter_row)
	_inventory_filter = OptionButton.new()
	_inventory_filter.name = "InventoryCategory"
	_inventory_filter.custom_minimum_size.x = 76
	_inventory_filter.add_item("全部", 0)
	_inventory_filter.add_item("武器", 1)
	_inventory_filter.add_item("其他", 2)
	_inventory_filter.item_selected.connect(_on_inventory_filter_changed)
	filter_row.add_child(_inventory_filter)
	_inventory_search = LineEdit.new()
	_inventory_search.name = "InventorySearch"
	_inventory_search.placeholder_text = "搜索名称或说明"
	_inventory_search.clear_button_enabled = true
	_inventory_search.custom_minimum_size.x = 80
	_inventory_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inventory_search.text_changed.connect(_on_inventory_search_changed)
	filter_row.add_child(_inventory_search)
	_inventory_list = ItemList.new()
	_inventory_list.name = "InventoryList"
	_inventory_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_inventory_list.select_mode = ItemList.SELECT_SINGLE
	_inventory_list.item_selected.connect(_on_inventory_item_selected)
	list_column.add_child(_inventory_list)
	_inventory_empty = _label("背包为空。获得的物品会记录在这里。", 12, Color(0.76, 0.82, 0.8))
	_inventory_empty.name = "InventoryEmpty"
	_inventory_empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_inventory_empty.visible = false
	list_column.add_child(_inventory_empty)

	var details := VBoxContainer.new()
	details.name = "ItemDetailsPanel"
	details.custom_minimum_size.x = 250
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_child(details)
	_item_title = _label("选择一件物品", 18, Color(0.97, 0.86, 0.66))
	_item_title.name = "ItemTitle"
	_item_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.add_child(_item_title)
	_item_detail = _label("物品数量与装备效果取自当前背包。", 12, Color(0.82, 0.86, 0.83))
	_item_detail.name = "ItemDetail"
	_item_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_item_detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_item_detail.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	details.add_child(_item_detail)
	_equip_button = Button.new()
	_equip_button.name = "EquipButton"
	_equip_button.text = "装备武器"
	_equip_button.disabled = true
	_style_button(_equip_button)
	_equip_button.pressed.connect(_equip_selected)
	details.add_child(_equip_button)


func _build_quest_page() -> void:
	var page := HBoxContainer.new()
	page.add_theme_constant_override("separation", 16)
	_prepare_page(page, "quests")

	var list_column := VBoxContainer.new()
	list_column.name = "QuestListColumn"
	list_column.custom_minimum_size.x = 320
	list_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_child(list_column)
	var title_row := HBoxContainer.new()
	list_column.add_child(title_row)
	var quest_heading := _label("旅途记录", 14, Color(0.89, 0.88, 0.81))
	# Keep the old read-only heading name used by the FRM integration probe;
	# selectable Host rows live in QuestRows below.
	quest_heading.name = "QuestList"
	title_row.add_child(quest_heading)
	_quest_count = _label("0 条", 11, Color(0.76, 0.82, 0.8))
	_quest_count.name = "QuestCount"
	_quest_count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_quest_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	title_row.add_child(_quest_count)
	var filter_row := VBoxContainer.new()
	filter_row.add_theme_constant_override("separation", 6)
	list_column.add_child(filter_row)
	_quest_filter = OptionButton.new()
	_quest_filter.name = "QuestStatusFilter"
	_quest_filter.custom_minimum_size.x = 88
	_quest_filter.add_item("全部记录", 0)
	_quest_filter.add_item("进行中", 1)
	_quest_filter.add_item("已完成", 2)
	_quest_filter.add_item("未完成", 3)
	_quest_filter.add_item("未开启", 4)
	_quest_filter.item_selected.connect(_on_quest_filter_changed)
	filter_row.add_child(_quest_filter)
	_quest_search = LineEdit.new()
	_quest_search.name = "QuestSearch"
	_quest_search.placeholder_text = "搜索任务"
	_quest_search.clear_button_enabled = true
	_quest_search.custom_minimum_size.x = 80
	_quest_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_quest_search.text_changed.connect(_on_quest_search_changed)
	filter_row.add_child(_quest_search)
	_quest_list = ItemList.new()
	_quest_list.name = "QuestRows"
	_quest_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_quest_list.select_mode = ItemList.SELECT_SINGLE
	_quest_list.item_selected.connect(_on_quest_item_selected)
	list_column.add_child(_quest_list)
	_quest_empty = _label("尚无已记录任务。", 12, Color(0.76, 0.82, 0.8))
	_quest_empty.name = "QuestEmpty"
	_quest_empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_empty.visible = false
	list_column.add_child(_quest_empty)

	var details := VBoxContainer.new()
	details.name = "QuestDetailsPanel"
	details.custom_minimum_size.x = 240
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_child(details)
	var current_goal_card := PanelContainer.new()
	current_goal_card.name = "QuestCurrentGoalCard"
	current_goal_card.add_theme_stylebox_override("panel", _style(Color("202a29"), COLOR_BRASS))
	details.add_child(current_goal_card)
	var current_goal_content := VBoxContainer.new()
	current_goal_content.add_theme_constant_override("separation", 4)
	current_goal_card.add_child(current_goal_content)
	var current_goal_heading := _label("当前可做目标 · 下一步", 12, COLOR_BRASS)
	current_goal_heading.name = "QuestCurrentGoalHeading"
	current_goal_content.add_child(current_goal_heading)
	_quest_current_goal = _label("当前地图尚未提供下一步。", 12, Color("e3e6dc"))
	_quest_current_goal.name = "QuestCurrentGoal"
	_quest_current_goal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_current_goal.custom_minimum_size.y = 44
	current_goal_content.add_child(_quest_current_goal)
	_quest_title = _label("选择一条记录", 18, Color(0.97, 0.86, 0.66))
	_quest_title.name = "QuestTitle"
	_quest_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.add_child(_quest_title)
	_quest_status = _label("状态 —", 12, Color(0.79, 0.88, 0.78))
	_quest_status.name = "QuestStatus"
	details.add_child(_quest_status)
	_quest_detail = _label("任务说明会显示在这里。", 12, Color(0.9, 0.91, 0.87))
	_quest_detail.name = "QuestDetail"
	_quest_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_quest_detail.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	details.add_child(_quest_detail)
	_quest_progress = _label("", 12, Color(0.83, 0.87, 0.81))
	_quest_progress.name = "QuestProgress"
	_quest_progress.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.add_child(_quest_progress)


func _build_story_page() -> void:
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 9)
	_prepare_page(page, "story")
	_story_summary = _label("已完成的篇章会出现在这里。重播不重复写入进度或奖励。", 12, Color(0.9, 0.91, 0.87))
	_story_summary.name = "StorySummary"
	_story_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(_story_summary)
	var replay_scroll := ScrollContainer.new()
	replay_scroll.name = "StoryReplayScroll"
	replay_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	replay_scroll.follow_focus = true
	replay_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	replay_scroll.custom_minimum_size.y = 72
	page.add_child(replay_scroll)
	var parent_world := get_parent()
	var opening_module := parent_world != null and parent_world.scene_file_path in OPENING_MODULE_SCENES
	var map_replay_event_ids: Array[String] = []
	var has_map_replay_filter := false
	if not opening_module and parent_world != null and parent_world.has_method("get_story_replay_event_ids"):
		var declared_event_ids: Variant = parent_world.call("get_story_replay_event_ids")
		if declared_event_ids is Array:
			has_map_replay_filter = true
			for declared_event_id: Variant in declared_event_ids:
				map_replay_event_ids.append(str(declared_event_id))
	var route_registry := load("res://resources/performances/presentation-routes.tres") as NPSPresentationRouteRegistry
	var story_entries: Array[Dictionary] = route_registry.journal_entries() if route_registry != null else []
	var replay_rows := VBoxContainer.new()
	replay_rows.name = "StoryReplayRows"
	replay_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	replay_rows.add_theme_constant_override("separation", 4)
	replay_scroll.add_child(replay_rows)
	for entry: Dictionary in story_entries:
		var event_id := str(entry["event_id"])
		# The bounded opening journey must not advertise the legacy later story.
		if opening_module and event_id not in OPENING_MODULE_EVENTS:
			continue
		if has_map_replay_filter and event_id not in map_replay_event_ids:
			continue
		var row := HBoxContainer.new()
		row.name = "StoryReplayRow_" + event_id.trim_prefix("frm_event_")
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 8)
		replay_rows.add_child(row)
		var button := Button.new()
		button.name = str(entry.get("button_name", "Replay_%sButton" % event_id.trim_prefix("frm_event_")))
		button.text = str(entry["title"])
		button.tooltip_text = ""
		button.custom_minimum_size.y = 44
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		button.focus_mode = Control.FOCUS_ALL
		_style_button(button)
		button.pressed.connect(_request_story_replay.bind(event_id))
		button.mouse_entered.connect(_show_story_source.bind(event_id))
		button.focus_entered.connect(_show_story_source.bind(event_id))
		row.add_child(button)
		var status_label := _label("尚未完成", 10, Color(0.79, 0.88, 0.78))
		status_label.name = "ReplayStatus_" + event_id.trim_prefix("frm_event_")
		status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(status_label)
		_story_replay_buttons[event_id] = button
		_story_replay_status_labels[event_id] = status_label
		_story_entry_by_id[event_id] = entry
	_story_detail = _label("悬停或聚焦篇章，以查看章节范围。", 11, Color(0.79, 0.88, 0.78))
	_story_detail.name = "StoryDetail"
	_story_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_story_detail.size_flags_vertical = Control.SIZE_SHRINK_END
	_story_detail.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	page.add_child(_story_detail)


func _request_story_replay(event_id: String) -> void:
	if not _story_replay_buttons.has(event_id):
		return
	var button := _story_replay_buttons[event_id] as Button
	if button.disabled or _story_is_active():
		return
	story_replay_requested.emit(event_id)


func _show_story_source(event_id: String) -> void:
	var entry: Dictionary = _story_entry_by_id.get(event_id, {})
	if entry.is_empty() or not is_instance_valid(_story_detail):
		return
	_story_detail_event_id = event_id
	_story_detail.text = "条目：%s\n章节范围：%s" % [str(entry.get("title", "篇章")), str(entry.get("source", "范围未记录"))]
	var button := _story_replay_buttons.get(event_id) as Button
	if button != null and button.has_focus():
		var replay_scroll := find_child("StoryReplayScroll", true, false) as ScrollContainer
		if replay_scroll != null:
			replay_scroll.ensure_control_visible(button)


func _build_growth_page() -> void:
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 8)
	_prepare_page(page, "growth")
	page.add_child(_label("人物状态", 14, Color(0.89, 0.88, 0.81)))
	var growth_scroll := ScrollContainer.new()
	growth_scroll.name = "GrowthScroll"
	growth_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	growth_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	growth_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page.add_child(growth_scroll)
	var growth_content := VBoxContainer.new()
	growth_content.name = "GrowthContent"
	growth_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	growth_content.add_theme_constant_override("separation", 8)
	growth_scroll.add_child(growth_content)
	_cultivation_stage_summary = _label("修炼进度暂不可读。", 12, Color(0.97, 0.86, 0.66))
	_cultivation_stage_summary.name = "CultivationStageSummary"
	_cultivation_stage_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_cultivation_stage_summary.tooltip_text = "篇章、年龄与功法层数取自当前游戏进度。"
	growth_content.add_child(_cultivation_stage_summary)
	var resource_rows := VBoxContainer.new()
	resource_rows.name = "ResourceMeters"
	resource_rows.add_theme_constant_override("separation", 5)
	growth_content.add_child(resource_rows)
	_add_resource_meter(resource_rows, "health", "生命", Color("c45b58"))
	_add_resource_meter(resource_rows, "mana", "灵力", Color("72aac1"))
	_add_resource_meter(resource_rows, "stamina", "体力", Color("8bbd7b"))
	_growth_summary = _label("尚无可读取的人物状态。", 13, Color(0.9, 0.91, 0.87))
	_growth_summary.name = "GrowthSummary"
	_growth_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_growth_summary.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	growth_content.add_child(_growth_summary)
	_technique_summary = _label("功法状态会在本地章节数据可用时显示。", 12, Color(0.82, 0.86, 0.83))
	_technique_summary.name = "TechniqueSummary"
	_technique_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	growth_content.add_child(_technique_summary)


func _add_resource_meter(parent: VBoxContainer, resource_id: String, copy: String, color: Color) -> void:
	var row := HBoxContainer.new()
	row.name = resource_id.capitalize() + "MeterRow"
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)
	var title := _label(copy, 12, Color(0.9, 0.91, 0.87))
	title.custom_minimum_size.x = 56
	row.add_child(title)
	var meter := ProgressBar.new()
	meter.name = resource_id.capitalize() + "Meter"
	meter.min_value = 0.0
	meter.max_value = 100.0
	meter.value = 0.0
	meter.show_percentage = false
	meter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meter.custom_minimum_size.y = 16
	meter.add_theme_stylebox_override("fill", _style(color, color))
	row.add_child(meter)
	var value_copy := _label("— / —", 11, Color(0.97, 0.86, 0.66))
	value_copy.name = resource_id.capitalize() + "Value"
	value_copy.custom_minimum_size.x = 76
	value_copy.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value_copy)
	_resource_meters[resource_id] = {"meter": meter, "copy": value_copy}


func _build_help_page() -> void:
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 7)
	_prepare_page(page, "help")
	page.add_child(_label("操作说明", 14, Color(0.89, 0.88, 0.81)))
	var intro := _label("按键来自当前游戏输入映射；暂停页可保存进度或打开声音与语言设置。", 12, Color(0.82, 0.86, 0.83))
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var help_scroll := ScrollContainer.new()
	help_scroll.name = "HelpScroll"
	help_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	help_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	help_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page.add_child(help_scroll)
	_help_rows = VBoxContainer.new()
	_help_rows.name = "HelpRows"
	_help_rows.add_theme_constant_override("separation", 4)
	_help_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	help_scroll.add_child(_help_rows)
	_help_rows.add_child(intro)
	var help_pager := HBoxContainer.new()
	help_pager.add_theme_constant_override("separation", 6)
	page.add_child(help_pager)
	var help_up := Button.new()
	help_up.name = "HelpPageUpButton"
	help_up.text = "上翻"
	help_up.focus_mode = Control.FOCUS_ALL
	help_up.custom_minimum_size.y = 24
	_style_button(help_up)
	help_up.pressed.connect(func(): help_scroll.scroll_vertical -= maxi(48, roundi(help_scroll.size.y * 0.75)))
	help_pager.add_child(help_up)
	var help_down := Button.new()
	help_down.name = "HelpPageDownButton"
	help_down.text = "下翻"
	help_down.focus_mode = Control.FOCUS_ALL
	help_down.custom_minimum_size.y = 24
	_style_button(help_down)
	help_down.pressed.connect(func(): help_scroll.scroll_vertical += maxi(48, roundi(help_scroll.size.y * 0.75)))
	help_pager.add_child(help_down)
	var help_tab := _nav_buttons.get("help") as Button
	if help_tab != null:
		help_tab.focus_neighbor_right = help_down.get_path()
		help_down.focus_neighbor_left = help_up.get_path()
		help_up.focus_neighbor_left = help_tab.get_path()
		help_up.focus_neighbor_right = help_down.get_path()
	var note := _label("W/R/F 功法需先学会，且满足当前场景与资源条件。鼠标可点击控件；Tab/方向键/手柄方向输入移动焦点，Enter/空格/手柄下方键确认，Esc 关闭并返回游戏。", 11, COLOR_MUTED)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_add_help_row("移动", "", "move")
	_add_help_row("快行", "", "run")
	_add_help_row("攻击", "", "attack")
	_add_help_row("功法状态", "", "techniques")
	_add_help_row("互动", "", "interact")
	_add_help_row("角色对话", "", "talk")
	_add_help_row("行囊", "", "inventory")
	_add_help_row("任务", "", "quests")
	_add_help_row("状态", "", "growth")
	_add_help_row("视角缩放", "", "zoom")
	_add_help_row("暂停 / 返回", "", "pause")
	_add_help_row("基础对练", "", "practice_basic")
	_add_help_row("进阶反击", "", "practice_advanced")
	_help_rows.add_child(note)


func _build_pause_page() -> void:
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 8)
	_prepare_page(page, "pause")
	page.add_child(_label("游戏已暂停", 16, Color(0.94, 0.91, 0.83)))
	# Keep the save action inside the visible pause page at the game's small
	# base viewport. The shared footer can fall below the window when a page's
	# content requests more height than the journal panel has available.
	_pause_save_button = Button.new()
	_pause_save_button.name = "PausePageSaveButton"
	_pause_save_button.text = "保存进度"
	_pause_save_button.custom_minimum_size = Vector2(112, 28)
	_style_button(_pause_save_button)
	_pause_save_button.pressed.connect(_save_progress)
	page.add_child(_pause_save_button)
	# Keep the full control reference reachable with paper margins and larger text,
	# without pushing the save action or footer outside the small game window.
	var summary_scroll := ScrollContainer.new()
	summary_scroll.name = "PauseSummaryScroll"
	summary_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	summary_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	summary_scroll.focus_mode = Control.FOCUS_ALL
	page.add_child(summary_scroll)
	_pause_summary = _label("当前目标  尚无额外提示。", 12, Color(0.83, 0.88, 0.84))
	_pause_summary.name = "PauseSummary"
	_pause_summary.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	_pause_summary.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pause_summary.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	summary_scroll.add_child(_pause_summary)
	_save_status_label = _label("", 11, Color(0.76, 0.82, 0.8))
	_save_status_label.name = "SaveSlotStatus"
	_save_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(_save_status_label)
	var actions := HBoxContainer.new()
	page.add_child(actions)
	var save_copy := _label("保存结果会显示在窗口底部。", 11, Color(0.76, 0.82, 0.8))
	save_copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	save_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(save_copy)


func _build_agent_page() -> void:
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 7)
	_prepare_page(page, "agent")
	page.add_child(_label("此页只在当前有对应角色与对话上下文时开放。", 12, Color(0.9, 0.91, 0.87)))
	_agent_status = _label("请靠近当前可交谈的角色。", 11, Color(0.79, 0.88, 0.78))
	_agent_status.name = "LocalAgentStatus"
	page.add_child(_agent_status)
	_agent_opt_in = CheckButton.new()
	_agent_opt_in.name = "LocalAgentOptIn"
	_agent_opt_in.text = "启用本地模拟回答（默认关闭）"
	_agent_opt_in.toggled.connect(_on_agent_opt_in_toggled)
	page.add_child(_agent_opt_in)
	var request_row := HBoxContainer.new()
	page.add_child(request_row)
	_agent_input = LineEdit.new()
	_agent_input.name = "LocalAgentInput"
	_agent_input.placeholder_text = "输入要问眼前角色的问题"
	_agent_input.max_length = FRMScopedAgentAdapter.MAX_INPUT_CHARACTERS
	_agent_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_agent_input.text_changed.connect(_on_agent_input_changed)
	_agent_input.text_submitted.connect(_on_agent_text_submitted)
	request_row.add_child(_agent_input)
	_agent_submit_button = Button.new()
	_agent_submit_button.name = "LocalAgentSubmit"
	_agent_submit_button.text = "询问"
	_agent_submit_button.disabled = true
	_style_button(_agent_submit_button)
	_agent_submit_button.pressed.connect(_submit_agent_request)
	request_row.add_child(_agent_submit_button)
	_agent_response = _label("回答只显示经过类型与章节范围校验的本地模拟文本。", 12, Color(0.97, 0.86, 0.66))
	_agent_response.name = "LocalAgentResponse"
	_agent_response.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_agent_response.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_agent_response.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	page.add_child(_agent_response)
	_update_agent_controls()


func _layout_modal() -> void:
	if not is_instance_valid(_panel) or get_viewport() == null:
		return
	var viewport_size := get_viewport().get_visible_rect().size
	var panel_size := _panel_size_for(viewport_size)
	var compact_height := viewport_size.y <= 420.0
	var compact_width := viewport_size.x < 900.0
	var panel_style := _panel.get_theme_stylebox("panel") as StyleBoxFlat
	if panel_style != null:
		panel_style.content_margin_top = 4 if compact_height else 6
		panel_style.content_margin_bottom = 4 if compact_height else 6
	var layout := _panel.get_node_or_null("Layout") as VBoxContainer
	if layout != null:
		layout.add_theme_constant_override("separation", 5 if compact_height else 9)
	var navigation := _nav_buttons.values()[0].get_parent() as GridContainer if not _nav_buttons.is_empty() else null
	if navigation != null:
		navigation.columns = 2 if compact_height else 1
		navigation.custom_minimum_size.x = 176 if compact_height else 126
		navigation.add_theme_constant_override("h_separation", 6 if compact_width else 10)
		navigation.add_theme_constant_override("v_separation", 3 if compact_height else 5)
	for button: Button in _nav_buttons.values():
		button.custom_minimum_size.x = 80 if compact_height else 122
		button.custom_minimum_size.y = maxf(26.0 if compact_height else 34.0, float(button.get_theme_font_size("font_size") + 12))
	var help_page := _pages.get("help") as VBoxContainer
	if help_page != null:
		help_page.add_theme_constant_override("separation", 4 if compact_height else 7)
		if _help_rows != null:
			_help_rows.add_theme_constant_override("separation", 1 if compact_height else 4)
			for row: Node in _help_rows.get_children():
				for cell: Node in row.get_children():
					if cell is Label and cell.has_meta("accessibility_base_font_size"):
						var base_size := int(cell.get_meta("accessibility_base_font_size"))
						var compact_scale := 0.92 if compact_height else 1.0
						cell.add_theme_font_size_override("font_size", maxi(10, roundi(float(base_size) * _ui_text_scale * compact_scale)))
	var navigation_width := 250.0 if compact_height else 126.0
	var content_width := maxf(272.0, panel_size.x - 48.0 - navigation_width - 10.0)
	var column_gap := 8.0 if compact_width else 16.0
	var column_min := maxf(128.0, minf(310.0, (content_width - column_gap) * 0.5))
	for page_id: String in ["inventory", "quests"]:
		var page := _pages.get(page_id) as HBoxContainer
		if page == null:
			continue
		page.add_theme_constant_override("separation", int(column_gap))
		var list_column_name := "InventoryListColumn" if page_id == "inventory" else "QuestListColumn"
		var list_column := page.find_child(list_column_name, true, false) as Control
		var details := page.find_child("ItemDetailsPanel" if page_id == "inventory" else "QuestDetailsPanel", true, false) as Control
		if list_column != null:
			list_column.custom_minimum_size.x = column_min
		if details != null:
			details.custom_minimum_size.x = maxf(128.0, content_width - column_min - column_gap)
	_panel.offset_left = -panel_size.x * 0.5
	_panel.offset_top = -panel_size.y * 0.5
	_panel.offset_right = panel_size.x * 0.5
	_panel.offset_bottom = panel_size.y * 0.5
	_refresh_controls_hint()
	_sync_world_hud_visibility()


func _panel_size_for(viewport_size: Vector2) -> Vector2:
	var available := Vector2(maxf(240.0, viewport_size.x - 24.0), maxf(180.0, viewport_size.y - 24.0))
	return Vector2(minf(PANEL_MAX_SIZE.x, available.x), minf(PANEL_MAX_SIZE.y, available.y))


func _refresh_context_labels() -> void:
	var context := _current_world_context()
	var location := _location_title_from_context(context)
	if is_instance_valid(_status_location):
		_status_location.text = location
	if is_instance_valid(_journal_location):
		_journal_location.text = location
	var objective := str(context.get("objective", "")).strip_edges() if context.has("objective") else _objective_copy
	if is_instance_valid(_objective_status):
		_objective_status.text = objective if not objective.is_empty() else "尚无额外提示。"
	if is_instance_valid(_objective_seal):
		_objective_seal.visible = not objective.is_empty()
	if is_instance_valid(_pause_summary):
		_pause_summary.text = "当前目标  %s\n\n%s" % [
			objective if not objective.is_empty() else "尚无额外提示。",
			_controls_summary_copy(true, false, true)
		]


func _current_level() -> Node:
	if not is_inside_tree():
		return null
	var grouped_level := get_tree().get_first_node_in_group(Const.GROUP.LEVEL)
	if grouped_level != null:
		return grouped_level
	if is_instance_valid(Globals) and Globals.has_method("get_current_level"):
		var current: Node = Globals.get_current_level()
		if current != null:
			return current
	return null


func _current_world_context() -> Dictionary:
	var level := _current_level()
	if level == null or not level.has_method("get_frm_ui_context"):
		return {}
	var context: Variant = level.call("get_frm_ui_context")
	return context if context is Dictionary else {}


func _current_location_title() -> String:
	return _location_title_from_context(_current_world_context())


func _location_title_from_context(context: Dictionary) -> String:
	var map_id := str(context.get("map_id", ""))
	if map_id.is_empty():
		var level := _current_level()
		map_id = str(_read_optional_property(level, "map_id", "")) if level != null else ""
	if map_id.is_empty():
		return "旅途中"
	return str(FRMWorldLevel.MAP_TITLES.get(map_id, "旅途中"))


func _current_objective() -> String:
	var context := _current_world_context()
	if context.has("objective"):
		return str(context.get("objective", "")).strip_edges()
	return _objective_copy


func _on_inventory_filter_changed(_index: int) -> void:
	_refresh_inventory(_find_player(), _player_data())


func _on_inventory_search_changed(_text: String) -> void:
	_refresh_inventory(_find_player(), _player_data())


func _on_quest_filter_changed(_index: int) -> void:
	_refresh_quests()


func _on_quest_search_changed(_text: String) -> void:
	_refresh_quests()


func _on_agent_text_submitted(_text: String) -> void:
	_submit_agent_request()


## Host proximity changes revoke consent and discard unsent input.
func set_agent_context_available(available: bool, _source_chapter_number: int = 0) -> void:
	_agent_context_available = available
	if not available and _agent_opted_in:
		_agent_opted_in = false
		if is_instance_valid(_agent_opt_in):
			_agent_opt_in.set_pressed_no_signal(false)
		agent_opt_in_changed.emit(false)
	if not available and is_instance_valid(_agent_input):
		_agent_input.clear()
	if is_instance_valid(_agent_status):
		_agent_status.text = "可与眼前角色交谈；是否启用由你决定。" if available else "请靠近当前可交谈的角色。"
	if not available and _current_page == "agent":
		_close_panel()
	_update_agent_controls()


func set_agent_response(response_text: String, status_copy: String = "本地模拟回答") -> void:
	if is_instance_valid(_agent_response):
		_agent_response.text = response_text
	if is_instance_valid(_agent_status):
		_agent_status.text = status_copy


func _on_agent_opt_in_toggled(enabled: bool) -> void:
	_agent_opted_in = enabled and _agent_context_available
	if is_instance_valid(_agent_opt_in) and _agent_opt_in.button_pressed != _agent_opted_in:
		_agent_opt_in.set_pressed_no_signal(_agent_opted_in)
	agent_opt_in_changed.emit(_agent_opted_in)
	_update_agent_controls()


func _on_agent_input_changed(_text: String) -> void:
	_update_agent_controls()


func _update_agent_controls() -> void:
	if is_instance_valid(_agent_tab_button):
		_agent_tab_button.disabled = not _agent_context_available
	if is_instance_valid(_agent_opt_in):
		_agent_opt_in.disabled = not _agent_context_available
	if is_instance_valid(_agent_input):
		_agent_input.editable = _agent_context_available and _agent_opted_in and not _agent_pending
	if is_instance_valid(_agent_submit_button):
		_agent_submit_button.disabled = _agent_pending or not _agent_context_available or not _agent_opted_in or _agent_input.text.strip_edges().is_empty()


func _submit_agent_request() -> void:
	if _agent_pending or not _agent_context_available or not _agent_opted_in or _agent_input.text.strip_edges().is_empty():
		return
	var player_text := _agent_input.text.strip_edges()
	_agent_input.clear()
	_update_agent_controls()
	agent_request_submitted.emit(player_text)

func set_agent_provider_mode(local_endpoint: bool, configured: bool = true) -> void:
	if is_instance_valid(_agent_opt_in):
		_agent_opt_in.text = "启用已配置的本机服务（默认关闭）" if local_endpoint else "启用本地模拟回答（默认关闭）"
		if local_endpoint and not configured:
			_agent_opt_in.text = "本机服务配置无效（仅离线回退）"
	if local_endpoint and is_instance_valid(_agent_response):
		_agent_response.text = "启用并询问时仅向已配置本机端点发送当前交谈范围；模型来源尚未验证。"

func set_agent_pending(pending: bool) -> void:
	var was_pending := _agent_pending
	_agent_pending = pending
	if pending and is_instance_valid(_agent_status):
		_agent_status.text = "等待本机回答…关闭选项或离开交谈范围可取消。"
	elif was_pending and is_instance_valid(_agent_status):
		_agent_status.text = "请求已结束或取消，可继续游戏。"
	_update_agent_controls()


func _show_page(page_id: String) -> bool:
	if not _pages.has(page_id):
		return false
	if page_id == "agent" and not _agent_context_available:
		return false
	if not _modal_open:
		if get_tree().paused or _story_is_active():
			return false
		var focus_owner := get_viewport().gui_get_focus_owner()
		_previous_focus = focus_owner if focus_owner is Control else null
		_modal_open = true
		_owns_pause = true
		get_tree().paused = true
	_overlay.visible = true
	_current_page = page_id
	_page_title.text = str(PAGE_TITLES.get(page_id, "行旅手记"))
	# The pause page already has a reachable save action inside the viewport.
	# Keep the shared footer save for the other journal pages only.
	_save_button.visible = page_id != "pause"
	for id: String in _pages:
		(_pages[id] as Control).visible = id == page_id
	for id: String in _nav_buttons:
		var tab := _nav_buttons[id] as Button
		tab.set_pressed_no_signal(id == page_id)
	_message.text = ""
	_refresh_all()
	if page_id == "help":
		_refresh_help_rows()
	page_opened.emit(page_id)
	var focus_target := _focused_control(page_id)
	if focus_target != null:
		focus_target.grab_focus()
	return true


func _focused_control(page_id: String) -> Control:
	match page_id:
		"inventory":
			return _inventory_search if _inventory_search != null else _inventory_list
		"quests":
			return _quest_search if _quest_search != null else _quest_list
		"agent":
			return _agent_input if _agent_context_available and _agent_opted_in else _agent_opt_in
		"story":
			for event_id: String in _story_replay_buttons:
				var replay_button: Button = _story_replay_buttons[event_id]
				if not replay_button.disabled:
					return replay_button
		"pause":
			return _pause_save_button
	var tab := _nav_buttons.get(page_id) as Control
	return tab if tab != null and tab.focus_mode != Control.FOCUS_NONE else null


func _close_panel() -> void:
	if not _modal_open:
		return
	_modal_open = false
	_current_page = ""
	_overlay.visible = false
	if _owns_pause:
		get_tree().paused = false
	_owns_pause = false
	page_closed.emit()
	if is_instance_valid(_previous_focus) and _previous_focus.is_inside_tree() and _previous_focus.is_visible_in_tree() and _previous_focus.focus_mode != Control.FOCUS_NONE:
		_previous_focus.grab_focus()
	else:
		get_viewport().gui_release_focus()
	_previous_focus = null


func _page_title_for(page_id: String) -> String:
	return str(PAGE_TITLES.get(page_id, "行旅手记"))


func _save_progress() -> void:
	if not _modal_open or _external_settings_open():
		return
	var result: Error = DataManager.save_game()
	_set_save_status_message(result)
	_refresh_all()


func _set_save_status_message(result: Error) -> void:
	if is_instance_valid(_message):
		_message.text = "进度已保存。" if result == OK else "保存失败：%s。游戏仍保持暂停；可检查存档目录后重试。" % error_string(result)
		var success_color: Color
		var failure_color: Color
		if _high_contrast_ui:
			success_color = Color("fffdf3")
			failure_color = Color("ffb8ab")
		elif InkUi.enabled():
			success_color = InkUi.INK
			failure_color = Color("8f3029")
		else:
			success_color = Color(0.82, 0.9, 0.8)
			failure_color = Color(1.0, 0.56, 0.48)
		_message.add_theme_color_override("font_color", success_color if result == OK else failure_color)


func _open_settings() -> void:
	if not _modal_open or _external_settings_open():
		return
	# Let SettingsMenu capture the invoking button before hiding this pause panel.
	Globals.open_settings_menu()
	_overlay.visible = false
	_modal_open = false
	_current_page = ""
	_owns_pause = false
	_previous_focus = null


func _external_settings_open() -> bool:
	if not is_inside_tree():
		return false
	return get_tree().root.find_child("SettingsMenu", true, false) != null


func _story_is_active() -> bool:
	if not is_inside_tree():
		return false
	var conductor := get_tree().root.find_child("NPSConductor", true, false)
	return conductor != null and bool(conductor.get("active"))


func _refresh_all(refresh_hidden_pages: bool = true) -> void:
	if not is_instance_valid(_status_health):
		return
	_sync_world_hud_visibility()
	_refresh_context_labels()
	var player := _find_player()
	var data := _player_data()
	var hp := -1
	var max_hp := -1
	if player != null:
		var health: Object = player.get("health_controller")
		if health != null:
			hp = int(health.get("hp"))
			max_hp = int(health.get("max_hp"))
	if data != null and hp < 0:
		hp = data.hp
		max_hp = data.max_hp
	_status_health.text = "生命  %d / %d" % [hp, max_hp] if hp >= 0 and max_hp >= 0 else "生命  暂不可用"
	_status_experience.text = "经验  %d" % data.experience if data != null else "经验  暂不可用"
	# Explicit refresh and page opening still hydrate all controls immediately.
	# Periodic field HUD updates avoid rebuilding lists the player cannot see.
	if refresh_hidden_pages or (_modal_open and _current_page == "inventory"):
		_refresh_inventory(player, data)
	if refresh_hidden_pages or (_modal_open and _current_page == "quests"):
		_refresh_quests()
	if refresh_hidden_pages or (_modal_open and _current_page == "story"):
		_refresh_story_replay()
	_refresh_technique_feedback(player, data)
	if refresh_hidden_pages or (_modal_open and _current_page == "growth"):
		_refresh_growth(player, data, hp, max_hp)
	_refresh_controls_hint()
	_refresh_interaction_prompt()
	_refresh_save_status()
	if _current_page == "help":
		_refresh_help_rows()


func _refresh_save_status() -> void:
	if is_instance_valid(_save_status_label):
		_save_status_label.text = SaveFileManager.get_save_slot_status_copy()


func _refresh_story_replay() -> void:
	if _story_replay_buttons.is_empty() or not is_inside_tree():
		return
	var owner: SaveFileManager = DataManager.get_file_data()
	if owner == null:
		_story_summary.text = "存档未加载，暂时无法读取剧情记录。"
		if _story_detail_event_id.is_empty():
			_story_detail.text = "存档未加载；悬停或聚焦篇章可查看章节范围。"
		for event_id: String in _story_replay_buttons:
			var button := _story_replay_buttons[event_id] as Button
			button.disabled = true
			var status_label := _story_replay_status_labels.get(event_id) as Label
			if status_label != null:
				status_label.text = "存档未载入"
		return
	var ledger := NPSOutcomeLedger.new(owner)
	var any_available := false
	for event_id: String in _story_replay_buttons:
		var button: Button = _story_replay_buttons[event_id]
		var entry: Dictionary = _story_entry_by_id[event_id]
		var count := ledger.committed_event_count(event_id)
		var is_committed := count == 1
		var replay_locked := _story_is_active()
		button.text = str(entry["title"])
		button.disabled = not is_committed or replay_locked
		var status_label := _story_replay_status_labels.get(event_id) as Label
		if status_label != null:
			status_label.text = "已记录" if is_committed else ("记录需检查" if count > 1 else "尚未完成")
		any_available = any_available or is_committed
	if not any_available:
		_story_summary.text = "已完成的篇章会出现在这里。当前还没有可重播记录。"
	else:
		_story_summary.text = "只读重播已完成篇章；不会再次写入进度、任务或奖励。"


func _find_player() -> Node:
	if not is_inside_tree() or not is_instance_valid(Globals):
		return null
	return Globals.get_player(player_id)


func _player_data() -> DataPlayer:
	if not is_inside_tree():
		return null
	return DataManager.get_player_data(player_id) as DataPlayer


func _inventory_contents(player: Node, data: DataPlayer) -> Array:
	if player != null:
		var inventory: Object = player.get("inventory")
		if inventory != null:
			var live_items: Variant = inventory.get("items")
			if live_items is Array:
				return live_items
	if data != null:
		return data.inventory
	return []


func _refresh_inventory(player: Node, data: DataPlayer) -> void:
	if not is_instance_valid(_inventory_list):
		return
	var prior_selected := _selected_content
	_selected_content = null
	_inventory_rows.clear()
	_inventory_list.clear()
	var all_visible_count := 0
	var query := _inventory_search.text.strip_edges().to_lower() if is_instance_valid(_inventory_search) else ""
	var category := _inventory_filter.selected if is_instance_valid(_inventory_filter) else 0
	for value: Variant in _inventory_contents(player, data):
		if not value is ContentItem or value.item == null or value.quantity <= 0:
			continue
		if value.item.hide_from_inventory:
			continue
		all_visible_count += 1
		var is_weapon := value.item is DataWeapon
		if category == 1 and not is_weapon:
			continue
		if category == 2 and is_weapon:
			continue
		var item_name := _item_name(value.item)
		var description := str(_read_optional_property(value.item, "description", ""))
		if not query.is_empty() and not (item_name + " " + description).to_lower().contains(query):
			continue
		_inventory_rows.append(value)
		_inventory_list.add_item("%s  ×%d" % [item_name, value.quantity])
		if value == prior_selected:
			_selected_content = value
			_inventory_list.select(_inventory_rows.size() - 1)
	if _inventory_rows.is_empty():
		_selected_content = null
		_inventory_empty.visible = true
		_inventory_empty.text = "背包为空。获得的物品会记录在这里。" if all_visible_count == 0 else "没有符合当前筛选的物品。可切换类别或清除搜索。"
		_item_title.text = "没有可选物品" if all_visible_count == 0 else "没有符合筛选的物品"
		_item_detail.text = "选择“全部”并清除搜索以重新查看背包。" if all_visible_count > 0 else "当前角色还没有可显示物品。"
		_equip_button.disabled = true
		_equip_button.text = "装备武器"
	else:
		_inventory_empty.visible = false
		if _selected_content != null:
			_render_selected_item()
		else:
			_item_title.text = "选择一件物品"
			_item_detail.text = "物品数量与装备效果取自当前背包。"
			_equip_button.disabled = true
			_equip_button.text = "装备武器"


func _on_inventory_item_selected(index: int) -> void:
	if index < 0 or index >= _inventory_rows.size():
		return
	_selected_content = _inventory_rows[index]
	_render_selected_item()


func _render_selected_item() -> void:
	if _selected_content == null or _selected_content.item == null:
		return
	var item := _selected_content.item
	_item_title.text = _item_name(item)
	var detail: Array[String] = ["类型：%s" % ("武器" if item is DataWeapon else "物品"), "数量：%d" % _selected_content.quantity]
	var description: Variant = _read_optional_property(item, "description", "")
	if description is String and not description.strip_edges().is_empty():
		detail.append(description.strip_edges())
	if item is DataWeapon:
		detail.append("攻击力：%d" % item.power)
		var player := _find_player()
		var current_weapon: Variant = player.get("weapon") if player != null else null
		if current_weapon == item or (current_weapon is DataWeapon and not item.resource_path.is_empty() and current_weapon.resource_path == item.resource_path):
			detail.append("当前已装备；装备状态不会重复变化。")
			_equip_button.text = "已装备"
			_equip_button.disabled = true
		elif player == null:
			detail.append("当前没有可装备的角色；武器状态未更改。")
			_equip_button.text = "角色不可用"
			_equip_button.disabled = true
		else:
			var inventory: Object = player.get("inventory") if player != null else null
			if current_weapon is DataWeapon:
				var delta: int = int(item.power) - int(current_weapon.power)
				var delta_copy := "攻击力不变" if delta == 0 else ("攻击力 +%d" % delta if delta > 0 else "攻击力 %d" % delta)
				detail.append("当前武器：%s（攻击力 %d）" % [_item_name(current_weapon), current_weapon.power])
				detail.append("装备后攻击力：%d（%s）" % [item.power, delta_copy])
			else:
				detail.append("当前未装备武器。")
				detail.append("装备后攻击力：%d" % item.power)
			if not _inventory_can_equip(inventory):
				detail.append("当前角色的装备接口暂不可用；武器状态未更改。")
				_equip_button.text = "暂不可装备"
				_equip_button.disabled = true
			else:
				_equip_button.text = "装备武器"
				_equip_button.disabled = false
	elif item is DataItem and item.health_restore > 0:
		detail.append("恢复生命：%d" % item.health_restore)
		var player := _find_player()
		var health: HealthController = player.get("health_controller") as HealthController if player != null else null
		if player == null or health == null:
			detail.append("当前角色不可用；物品未消耗。")
			_equip_button.text = "角色不可用"
			_equip_button.disabled = true
		elif health.hp >= health.max_hp:
			detail.append("生命已满；物品未消耗。")
			_equip_button.text = "生命已满"
			_equip_button.disabled = true
		elif not _inventory_can_use_item(player.get("inventory")):
			detail.append("当前旅途未接收使用请求；物品未消耗。")
			_equip_button.text = "暂不可使用"
			_equip_button.disabled = true
		else:
			_equip_button.text = "食用"
			_equip_button.disabled = false
	else:
		if description is String and description.strip_edges().is_empty():
			detail.append("当前没有可用的直接使用方式。")
		_equip_button.text = "暂无使用动作"
		_equip_button.disabled = true
	_item_detail.text = "\n".join(detail)


func _equip_selected() -> void:
	if _selected_content == null or _selected_content.item == null:
		return
	if _selected_content.item is DataWeapon:
		_equip_selected_weapon()
	elif _selected_content.item is DataItem and _selected_content.item.health_restore > 0:
		_use_selected_item()


func _equip_selected_weapon() -> void:
	var player := _find_player()
	if player == null:
		_message.text = "当前没有可装备的角色；物品状态未更改。"
		return
	var inventory: Object = player.get("inventory")
	if not _inventory_can_equip(inventory):
		_message.text = "装备接口暂不可用；物品状态未更改。"
		_render_selected_item()
		return
	inventory.emit_signal("equip_weapon", _selected_content.item)
	if not _same_weapon_resource(player.get("weapon"), _selected_content.item):
		_message.text = "角色未确认装备请求；武器状态未更改。"
		_render_selected_item()
		_refresh_growth(player, _player_data(), -1, -1)
		return
	_message.text = "已装备：%s" % _item_name(_selected_content.item)
	_render_selected_item()
	_refresh_growth(player, _player_data(), -1, -1)


func _use_selected_item() -> void:
	var item: DataItem = _selected_content.item as DataItem if _selected_content != null else null
	if item == null or item.health_restore <= 0:
		return
	var player := _find_player()
	if player == null:
		_message.text = "当前角色不可用；物品未消耗。"
		return
	var health := player.get("health_controller") as HealthController
	if health == null:
		_message.text = "生命状态暂不可用；物品未消耗。"
		return
	if health.hp >= health.max_hp:
		_message.text = "生命已满；物品未消耗。"
		_render_selected_item()
		return
	var inventory: Object = player.get("inventory")
	if not _inventory_can_use_item(inventory):
		_message.text = "当前旅途未接收使用请求；物品未消耗。"
		_render_selected_item()
		return
	var count_before := _inventory_item_count(inventory, item.resource_name)
	var hp_before := health.hp
	inventory.emit_signal("use_item_requested", item)
	var restored := health.hp - hp_before
	var count_after := _inventory_item_count(inventory, item.resource_name)
	if restored <= 0 or count_after != count_before - 1:
		_message.text = "旅途未确认蒸饼生效；请检查生命和背包状态。"
	else:
		_message.text = "食用蒸饼，恢复 %d 点生命。" % restored
	_refresh_inventory(player, _player_data())
	_refresh_growth(player, _player_data(), -1, -1)


func _inventory_can_equip(inventory: Object) -> bool:
	return inventory != null and inventory.has_signal("equip_weapon") \
		and not inventory.get_signal_connection_list(&"equip_weapon").is_empty()


func _inventory_can_use_item(inventory: Object) -> bool:
	return inventory != null and inventory.has_signal("use_item_requested") \
		and not inventory.get_signal_connection_list(&"use_item_requested").is_empty()


func _inventory_item_count(inventory: Object, item_name: String) -> int:
	if inventory == null:
		return 0
	var raw_items: Variant = inventory.get("items")
	if not raw_items is Array:
		return 0
	for value: Variant in raw_items:
		if value is ContentItem and value.item != null and value.item.resource_name == item_name:
			return int(value.quantity)
	return 0


func _same_weapon_resource(current: Variant, requested: DataWeapon) -> bool:
	if current == requested:
		return true
	return current is DataWeapon and not current.resource_path.is_empty() \
		and current.resource_path == requested.resource_path


func _quest_state() -> Dictionary:
	var file: SaveFileManager = DataManager.get_file_data() if is_inside_tree() else null
	return file.game_data.quest_state if file != null and file.game_data != null else {}


func _refresh_quests() -> void:
	if not is_instance_valid(_quest_list):
		return
	if is_instance_valid(_quest_current_goal):
		var current_goal := _current_objective()
		_quest_current_goal.text = current_goal if not current_goal.is_empty() else "当前地图没有可执行的主线下一步。"
	var prior_id := str(_selected_quest.get("ui_id", ""))
	_quest_rows.clear()
	_quest_list.clear()
	var keys: Array = _quest_state().keys()
	keys.sort()
	for raw_id: Variant in keys:
		var quest_id := str(raw_id)
		if _is_story_receipt(quest_id):
			continue
		var raw_record: Variant = _quest_state().get(raw_id, {})
		if not raw_record is Dictionary:
			continue
		var record: Dictionary = raw_record.duplicate(true)
		var title := str(record.get("title", "")).strip_edges()
		if title.is_empty():
			title = _untitled_quest_title(quest_id)
		if title.is_empty():
			title = "任务记录"
		record["ui_id"] = quest_id
		record["ui_title"] = title
		record["ui_status_copy"] = _quest_status_copy(str(record.get("status", "unknown")))
		_quest_rows.append(record)

	var visible_rows: Array[Dictionary] = []
	var query := _quest_search.text.strip_edges().to_lower() if is_instance_valid(_quest_search) else ""
	var filter_index := _quest_filter.selected if is_instance_valid(_quest_filter) else 0
	for record: Dictionary in _quest_rows:
		if not _quest_matches_filter(str(record.get("status", "unknown")), filter_index):
			continue
		var searchable := "%s %s %s" % [record["ui_title"], record["ui_id"], str(record.get("summary", record.get("description", "")))]
		if not query.is_empty() and not searchable.to_lower().contains(query):
			continue
		visible_rows.append(record)
		_quest_list.add_item("%s  ·  %s" % [str(record["ui_title"]), str(record["ui_status_copy"])])
		if str(record["ui_id"]) == prior_id:
			_selected_quest = record
			_quest_list.select(visible_rows.size() - 1)
	if is_instance_valid(_quest_count):
		_quest_count.text = "委托 %d/%d" % [visible_rows.size(), _quest_rows.size()]
	if visible_rows.is_empty():
		_selected_quest = {}
		_quest_empty.visible = true
		var no_recorded_quests := _quest_rows.is_empty()
		if no_recorded_quests:
			_quest_empty.text = "尚无已记录任务。主线目标在右侧；已完成篇章可在剧情回看查看。"
		else:
			_quest_empty.text = "没有符合当前筛选的记录。可切换状态或清除搜索。"
		_quest_title.text = "尚无可选记录"
		_quest_status.text = "状态 —"
		_quest_detail.text = ("这里记录独立委托；主线目标在右侧，已完成篇章可在剧情回看查看。"
			if no_recorded_quests else "切换状态筛选或清除搜索，即可重新查看已记录任务。")
		_quest_progress.text = ""
	else:
		_quest_empty.visible = false
		if _selected_quest.is_empty():
			_quest_title.text = "选择一条记录"
			_quest_status.text = "状态 —"
			_quest_detail.text = "任务说明会显示在这里。"
			_quest_progress.text = ""
		else:
			_render_selected_quest()


func _quest_matches_filter(status: String, filter_index: int) -> bool:
	match filter_index:
		1: return status in ["accepted", "in_progress", "active"]
		2: return status == "completed"
		3: return status == "failed"
		4: return status == "locked"
	return true


func _on_quest_item_selected(index: int) -> void:
	if index < 0 or index >= _quest_list.item_count:
		return
	var visible_rows := _visible_quest_rows()
	if index >= visible_rows.size():
		return
	_selected_quest = visible_rows[index]
	_render_selected_quest()


func _visible_quest_rows() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var query := _quest_search.text.strip_edges().to_lower() if is_instance_valid(_quest_search) else ""
	var filter_index := _quest_filter.selected if is_instance_valid(_quest_filter) else 0
	for record: Dictionary in _quest_rows:
		if not _quest_matches_filter(str(record.get("status", "unknown")), filter_index):
			continue
		var searchable := "%s %s %s" % [record.get("ui_title", ""), record.get("ui_id", ""), str(record.get("summary", record.get("description", "")))]
		if not query.is_empty() and not searchable.to_lower().contains(query):
			continue
		result.append(record)
	return result


func _render_selected_quest() -> void:
	if _selected_quest.is_empty():
		return
	_quest_title.text = str(_selected_quest.get("ui_title", "任务记录"))
	_quest_status.text = "状态  %s" % str(_selected_quest.get("ui_status_copy", "状态待同步"))
	var summary := str(_selected_quest.get("summary", _selected_quest.get("description", ""))).strip_edges()
	_quest_detail.text = summary if not summary.is_empty() else "这条记录没有补充说明。请以当前任务进度为准。"
	_quest_progress.text = ""
	var progress: Variant = _selected_quest.get("progress", null)
	if progress is Dictionary and progress.has("current") and progress.has("target"):
		_quest_progress.text = "记录进度  %s / %s" % [str(progress.current), str(progress.target)]


func _refresh_help_rows() -> void:
	if not is_instance_valid(_help_rows):
		return
	_set_help_binding("move", _combine_bindings(["move_up", "move_down", "move_left", "move_right"]))
	_set_help_binding("run", _action_binding("run"))
	_set_help_binding("attack", _action_binding("attack"))
	var technique_keys := ["wind_art", "luo_yan_step", "fireball"]
	var all_unlocked := true
	var technique_copies: Array[String] = []
	for technique_id: String in technique_keys:
		var availability: Dictionary = _technique_availability.get(technique_id, {})
		var status_copy := str(availability.get("copy", "章节记录未载入"))
		all_unlocked = all_unlocked and bool(availability.get("unlocked", false))
		var usage_copy := "持续耗灵力" if technique_id == "wind_art" else ("耗体力" if technique_id == "luo_yan_step" else "近身命中 · 耗灵力")
		technique_copies.append("%s %s（%s · %s）" % [
			FRMWorldLevel.technique_key_label(technique_id),
			_technique_name(technique_id),
			status_copy,
			usage_copy
		])
	_set_help_row_title("techniques", "已解锁功法" if all_unlocked else "功法状态")
	_set_help_binding("techniques", "  ·  ".join(technique_copies))
	_set_help_binding("interact", _action_binding("interact"))
	_set_help_binding("talk", _action_binding("character_talk"))
	_set_help_binding("inventory", _action_binding("inventory"))
	_set_help_binding("quests", "J")
	_set_help_binding("growth", "C")
	_set_help_binding("zoom", "%s / %s" % [_action_binding("map_zoom_out"), _action_binding("map_zoom_in")])
	_set_help_binding("pause", _action_binding("ui_cancel"))
	var practice_level := _current_level() as FRMWorldLevel
	var practice_context_ready := practice_level != null and practice_level.campaign != null
	var basic_practice_available := practice_context_ready and practice_level.map_id == "frm_map_shenshou_valley" \
		and practice_level.campaign.has_flag("frm_basic_dummy_practice")
	var advanced_practice_available := practice_context_ready and practice_level._practice_loadout_gate_open()
	(_help_binding_labels["practice_basic"] as Label).get_parent().visible = basic_practice_available or advanced_practice_available
	(_help_binding_labels["practice_advanced"] as Label).get_parent().visible = advanced_practice_available
	_set_help_binding("practice_basic", "面向近处目标按 %s 攻击，双人先后任选。结束恢复进场资源，无主线奖励。" % _keyboard_action_binding("attack"))
	_set_help_binding("practice_advanced", "先近战、后远程：方向键 + R 闪出红色预警，金色窗口内按 %s 反击；F 火弹反击为选练。" % _keyboard_action_binding("attack"))


func _refresh_controls_hint() -> void:
	if not is_instance_valid(_controls_hint):
		return
	if get_viewport().get_visible_rect().size.y <= 420.0:
		_controls_hint.text = _controls_summary_copy(false, true)
		return
	_controls_hint.text = _controls_summary_copy(true)


func _controls_summary_copy(include_navigation: bool, compact: bool = false, paused_context: bool = false) -> String:
	var movement_actions: Array[String] = ["move_up", "move_down", "move_left", "move_right"]
	var movement_copy := _combine_compact_keyboard_bindings(movement_actions) if compact else _combine_keyboard_bindings(movement_actions)
	var technique_copy := "W/R/F 需学会并满足场景/资源" if compact else "W/R/F 需先学会，且满足场景与资源条件"
	var separator := "" if compact else " "
	var summary := "%s%s移动  ·  %s%s攻击  ·  %s%s互动  ·  %s%s角色对话  ·  %s" % [
		movement_copy,
		separator,
		_keyboard_action_binding("attack"),
		separator,
		_keyboard_action_binding("interact"),
		separator,
		_keyboard_action_binding("character_talk"),
		separator,
		technique_copy
	]
	if include_navigation:
		var cancel_copy := "%s 返回游戏" % _keyboard_action_binding("ui_cancel") if paused_context else "%s 暂停" % _keyboard_action_binding("ui_cancel")
		summary += "  ·  %s 行囊  ·  J 任务  ·  C 状态  ·  %s" % [
			_keyboard_action_binding("inventory"), cancel_copy
		]
	if not compact:
		summary += "\n手柄：方向键/左摇杆移动；下方键攻击、左侧键互动、上方键对话、右肩键行囊"
	return summary


func _refresh_technique_feedback(player: Node, data: DataPlayer) -> void:
	var level := _current_level()
	var campaign: Node = level.get_node_or_null("FRMCampaignState") if level != null else null
	var definitions := {
		"wind_art": {"flag": "frm_wind_art_unlocked"},
		"luo_yan_step": {"flag": "frm_luo_yan_step_unlocked"},
		"fireball": {"flag": "frm_fireball_unlocked"}
	}
	var can_read_chapter := campaign != null and campaign.has_method("has_flag")
	for technique_id: String in definitions:
		var definition: Dictionary = definitions[technique_id]
		var unlocked := can_read_chapter and bool(campaign.call("has_flag", str(definition["flag"])))
		var status_copy := "已学会" if unlocked else ("未解锁" if can_read_chapter else "章节记录未载入")
		_technique_availability[technique_id] = {"known": can_read_chapter, "unlocked": unlocked, "copy": status_copy}
		var label := _technique_status_labels.get(technique_id) as Label
		if label != null:
			label.text = "%s · %s" % [FRMWorldLevel.technique_key_label(technique_id), status_copy]
			label.add_theme_color_override("font_color", COLOR_PAPER if _high_contrast_ui else (COLOR_MOUNTAIN if unlocked else COLOR_MUTED))
			label.tooltip_text = "功法%s。实际施展还需满足当前场景与资源条件。" % ("已学会" if unlocked else "尚未学会" if can_read_chapter else "状态暂不可读")
	if is_instance_valid(_technique_resource_status):
		var mana := _read_player_resource(player, data, &"mana")
		var max_mana := _read_player_resource(player, data, &"max_mana")
		var stamina := _read_player_resource(player, data, &"stamina")
		var max_stamina := _read_player_resource(player, data, &"max_stamina")
		_technique_resource_status.text = "灵力 %s · 体力 %s" % [
			_resource_value_copy(mana, max_mana),
			_resource_value_copy(stamina, max_stamina)
		]


func _resource_value_copy(current: float, maximum: float) -> String:
	if current < 0.0 or maximum <= 0.0:
		return "—/—"
	return "%.0f/%.0f" % [current, maximum]


func _technique_name(technique_id: String) -> String:
	match technique_id:
		"wind_art": return "御风诀"
		"luo_yan_step": return "罗烟步"
		"fireball": return "火弹"
	return "未知功法"


func _technique_help_status(technique_id: String) -> String:
	var availability: Dictionary = _technique_availability.get(technique_id, {})
	return str(availability.get("copy", "章节记录未载入"))


func _add_help_row(label_copy: String, binding_copy: String, row_id: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var label := _label(label_copy, 12, Color(0.9, 0.91, 0.87))
	label.custom_minimum_size.x = 104
	row.add_child(label)
	var binding := _label(binding_copy, 12, Color(0.97, 0.86, 0.66))
	binding.name = "HelpBinding_" + row_id
	binding.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	binding.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(binding)
	_help_rows.add_child(row)
	_help_binding_labels[row_id] = binding
	_help_row_titles[row_id] = label


func _set_help_binding(row_id: String, copy: String) -> void:
	var binding := _help_binding_labels.get(row_id) as Label
	if binding != null:
		binding.text = copy


func _set_help_row_title(row_id: String, copy: String) -> void:
	var title := _help_row_titles.get(row_id) as Label
	if title != null:
		title.text = copy


func _combine_bindings(actions: Array[String]) -> String:
	var labels: Array[String] = []
	for action_name: String in actions:
		var binding := _action_binding(action_name)
		if binding != "未绑定":
			labels.append(binding)
	return "  /  ".join(labels) if not labels.is_empty() else "未绑定"


func _combine_compact_bindings(actions: Array[String]) -> String:
	var labels: Array[String] = []
	for action_name: String in actions:
		var binding := _action_binding(action_name)
		if binding != "未绑定":
			labels.append(binding)
	return "/".join(labels) if not labels.is_empty() else "未绑定"


func _combine_keyboard_bindings(actions: Array[String]) -> String:
	var labels: Array[String] = []
	for action_name: String in actions:
		var binding := _keyboard_action_binding(action_name)
		if binding != "未绑定":
			labels.append(binding)
	return "  /  ".join(labels) if not labels.is_empty() else "未绑定"


func _combine_compact_keyboard_bindings(actions: Array[String]) -> String:
	var labels: Array[String] = []
	for action_name: String in actions:
		var binding := _keyboard_action_binding(action_name)
		if binding != "未绑定":
			labels.append(binding)
	return "/".join(labels) if not labels.is_empty() else "未绑定"


func _keyboard_action_binding(action_name: String) -> String:
	if not InputMap.has_action(action_name):
		return "未绑定"
	var labels: Array[String] = []
	for event: InputEvent in InputMap.action_get_events(action_name):
		if not event is InputEventKey:
			continue
		var label := _event_binding(event)
		if not label.is_empty() and not labels.has(label):
			labels.append(label)
	return " / ".join(labels) if not labels.is_empty() else "未绑定"


func _action_binding(action_name: String) -> String:
	if not InputMap.has_action(action_name):
		return "未绑定"
	var labels: Array[String] = []
	for event: InputEvent in InputMap.action_get_events(action_name):
		var label := _event_binding(event)
		if not label.is_empty() and not labels.has(label):
			labels.append(label)
	return " / ".join(labels) if not labels.is_empty() else "未绑定"


func _event_binding(event: InputEvent) -> String:
	if event is InputEventMouseButton:
		return event.as_text()
	if event is InputEventKey:
		var key_event := event as InputEventKey
		var keycode := key_event.physical_keycode if key_event.physical_keycode != 0 else key_event.keycode
		if keycode == 0:
			return ""
		var key_copy := OS.get_keycode_string(keycode)
		match key_copy:
			"Escape": return "Esc"
			"BracketLeft": return "["
			"BracketRight": return "]"
			"Up": return "↑"
			"Down": return "↓"
			"Left": return "←"
			"Right": return "→"
		return key_copy
	if event is InputEventJoypadButton:
		var button := event as InputEventJoypadButton
		match button.button_index:
			JOY_BUTTON_DPAD_UP: return "方向键↑"
			JOY_BUTTON_DPAD_DOWN: return "方向键↓"
			JOY_BUTTON_DPAD_LEFT: return "方向键←"
			JOY_BUTTON_DPAD_RIGHT: return "方向键→"
			JOY_BUTTON_A: return "手柄下方键"
			JOY_BUTTON_B: return "手柄右侧键"
			JOY_BUTTON_X: return "手柄左侧键"
			JOY_BUTTON_Y: return "手柄上方键"
			JOY_BUTTON_RIGHT_SHOULDER: return "手柄右肩键"
		return event.as_text()
	if event is InputEventJoypadMotion:
		var motion := event as InputEventJoypadMotion
		match motion.axis:
			JOY_AXIS_LEFT_X: return "左摇杆 ←" if motion.axis_value < 0.0 else "左摇杆 →"
			JOY_AXIS_LEFT_Y: return "左摇杆 ↑" if motion.axis_value < 0.0 else "左摇杆 ↓"
		return event.as_text()
	return ""


func _is_story_receipt(quest_id: String) -> bool:
	return quest_id.begins_with("frm.story.")


func _untitled_quest_title(quest_id: String) -> String:
	match quest_id:
		"mist_ferry_intro": return "雾津初遇"
	return ""


func _quest_status_copy(status: String) -> String:
	match status:
		"completed": return "已完成"
		"accepted", "in_progress", "active": return "进行中"
		"failed": return "未完成"
		"locked": return "未开启"
	return "状态待同步"


func _refresh_growth(player: Node, data: DataPlayer, hp: int, max_hp: int) -> void:
	if not is_instance_valid(_growth_summary):
		return
	var mana := _read_player_resource(player, data, &"mana")
	var max_mana := _read_player_resource(player, data, &"max_mana")
	var stamina := _read_player_resource(player, data, &"stamina")
	var max_stamina := _read_player_resource(player, data, &"max_stamina")
	_set_resource_meter("health", float(hp), float(max_hp))
	_set_resource_meter("mana", mana, max_mana)
	_set_resource_meter("stamina", stamina, max_stamina)
	_refresh_technique_summary()
	_refresh_cultivation_stage_summary()
	if data == null:
		_growth_summary.text = "人物记录尚未载入。\n\n累计经验和装备会在角色进度可用后显示。"
		return
	if hp < 0:
		var health: Object = player.get("health_controller") if player != null else null
		if health != null:
			hp = int(health.get("hp"))
			max_hp = int(health.get("max_hp"))
	if hp < 0:
		hp = data.hp
		max_hp = data.max_hp
	var weapon_name := "未装备武器"
	var power_copy := ""
	var weapon: Variant = player.get("weapon") if player != null else data.equipped_weapon
	if weapon is DataWeapon:
		weapon_name = _item_name(weapon)
		power_copy = "\n攻击力：%d" % weapon.power
	_growth_summary.text = "累计经验\n%d\n\n当前武器\n%s%s" % [data.experience, weapon_name, power_copy]


func _refresh_cultivation_stage_summary() -> void:
	if not is_instance_valid(_cultivation_stage_summary):
		return
	var level := _current_level()
	var campaign: Node = level.get_node_or_null("FRMCampaignState") if level != null else null
	if campaign == null:
		_cultivation_stage_summary.text = "当前场景没有可读取的修炼进度。"
		return
	var chapter_id := str(_read_optional_property(campaign, "chapter_id", ""))
	var chapter_copy := "篇章未记录"
	if chapter_id == "frm_opening":
		chapter_copy = "开篇"
	elif chapter_id == "frm_seven_mystic_gate" or chapter_id.begins_with("u4_frm_gc_"):
		chapter_copy = "七玄门篇"
	elif chapter_id.begins_with("u3_frm_gc_"):
		chapter_copy = "凡人故事续篇"
	var age_min := int(_read_optional_property(campaign, "protagonist_age_min", 0))
	var age_max := int(_read_optional_property(campaign, "protagonist_age_max", 0))
	var age_copy := "年龄未记录" if age_min <= 0 else ("年龄 %d" % age_min if age_min == age_max else "年龄 %d–%d" % [age_min, age_max])
	var layer := int(_read_optional_property(campaign, "changchun_gong_layer", 0))
	var cultivation_name := "长春功" if campaign.has_method("has_flag") and bool(campaign.call("has_flag", "frm_mo_confession_heard")) else "未命名口诀"
	var layer_copy := "%s第%d层" % [cultivation_name, layer] if layer > 0 else "口诀层数未确认"
	_cultivation_stage_summary.text = "修炼进度 · %s · %s · %s" % [chapter_copy, age_copy, layer_copy]


func _set_resource_meter(resource_id: String, current: float, maximum: float) -> void:
	if not _resource_meters.has(resource_id):
		return
	var row: Dictionary = _resource_meters[resource_id]
	var meter := row.get("meter") as ProgressBar
	var value_copy := row.get("copy") as Label
	if meter == null or value_copy == null:
		return
	if current < 0.0 or maximum <= 0.0:
		meter.value = 0.0
		value_copy.text = "— / —"
		value_copy.tooltip_text = "当前角色资源暂不可用。"
		return
	meter.max_value = maximum
	meter.value = clampf(current, 0.0, maximum)
	value_copy.text = "%.0f / %.0f" % [current, maximum]
	value_copy.tooltip_text = "当前值 / 最大值"


func _refresh_technique_summary() -> void:
	if not is_instance_valid(_technique_summary):
		return
	var level := _current_level()
	var campaign: Node = level.get_node_or_null("FRMCampaignState") if level != null else null
	if campaign == null or not campaign.has_method("has_flag"):
		_technique_summary.text = "当前场景没有可读取的功法记录，功法状态暂不可读。"
		return
	var copies: Array[String] = []
	for technique_id: String in ["wind_art", "luo_yan_step", "fireball"]:
		copies.append("%s：%s" % [_technique_name(technique_id), _technique_help_status(technique_id)])
	var effect_copy := [
		"%s 御风诀：%s · 开启后提速并持续耗灵。" % [FRMWorldLevel.technique_key_label("wind_art"), _technique_help_status("wind_art")],
		"%s 罗烟步：%s · 碰撞安全短跃，消耗体力。" % [FRMWorldLevel.technique_key_label("luo_yan_step"), _technique_help_status("luo_yan_step")],
		"%s 火弹：%s · 近身施放并命中目标，消耗灵力。" % [FRMWorldLevel.technique_key_label("fireball"), _technique_help_status("fireball")],
	]
	_technique_summary.text = "功法状态 · %s\n%s\n当前场景与灵力、体力仍会影响动作能否施展。" % [
		"  ·  ".join(copies), "\n".join(effect_copy)
	]


func _item_name(item: DataItem) -> String:
	if item == null:
		return "未知物品"
	if not item.resource_name.strip_edges().is_empty():
		return item.resource_name
	if not item.resource_path.is_empty():
		return item.resource_path.get_file().get_basename()
	return "未命名物品"


func _read_optional_property(object: Object, property_name: StringName, fallback: Variant) -> Variant:
	if object == null:
		return fallback
	for property: Dictionary in object.get_property_list():
		if property.get("name") == property_name:
			return object.get(property_name)
	return fallback


## The player HUD reads these values every refresh tick. Use declared fields
## directly for the production PlayerEntity/DataPlayer pair; retain reflective
## fallback for lightweight adapters and test doubles.
func _read_player_resource(player: Node, data: DataPlayer, property_name: StringName) -> float:
	if player is PlayerEntity:
		var live_player := player as PlayerEntity
		match property_name:
			&"mana": return live_player.mana
			&"max_mana": return live_player.max_mana
			&"stamina": return live_player.stamina
			&"max_stamina": return live_player.max_stamina
	if player == null and data != null:
		match property_name:
			&"mana": return data.mana
			&"max_mana": return data.max_mana
			&"stamina": return data.stamina
			&"max_stamina": return data.max_stamina
	var saved_value: Variant = _read_optional_property(data, property_name, -1.0)
	return float(_read_optional_property(player, property_name, saved_value))


func _label(copy: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = copy
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


func _style_button(button: Button) -> void:
	button.focus_mode = Control.FOCUS_ALL
	if _button_theme == null:
		_button_theme = Theme.new()
		_button_theme.set_stylebox("normal", "Button", _button_style(Color(0.085, 0.105, 0.116, 0.96), Color(0.34, 0.42, 0.4, 0.85)))
		_button_theme.set_stylebox("hover", "Button", _button_style(Color(0.13, 0.16, 0.16, 0.98), COLOR_MOUNTAIN))
		_button_theme.set_stylebox("pressed", "Button", _button_style(Color(0.24, 0.22, 0.16, 1.0), COLOR_BRASS))
		var focus_style := _button_style(Color(0.11, 0.15, 0.15, 1.0), COLOR_BRASS)
		focus_style.set_border_width_all(2)
		_button_theme.set_stylebox("focus", "Button", focus_style)
		_button_theme.set_stylebox("disabled", "Button", _button_style(Color(0.06, 0.075, 0.082, 0.88), Color(0.25, 0.29, 0.29, 0.8)))
		_button_theme.set_color("font_color", "Button", COLOR_PAPER)
		_button_theme.set_color("font_hover_color", "Button", Color("fff5dd"))
		_button_theme.set_color("font_pressed_color", "Button", Color("ffe2a0"))
		_button_theme.set_color("font_focus_color", "Button", Color("fff5dd"))
		_button_theme.set_color("font_disabled_color", "Button", Color("7f8982"))
	button.theme = _button_theme

func _button_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := _style(background, border)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	return style


func _style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style
