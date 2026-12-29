extends CanvasLayer
## Read-only Valley HUD feedback for the four formula practice intervals and exam.

const STEP_COUNT := 4
const PANEL_POSITION := Vector2(352, 8)
const PANEL_SIZE := Vector2(96, 68)

var _campaign: Node
var _panel: PanelContainer
var _status_label: Label
var _step_panels: Array[PanelContainer] = []
var _step_labels: Array[Label] = []
var _last_sessions := -1
var _last_instruction := false
var _last_exam_passed := false
var _last_chapter_id := ""
var _last_four_years_later := false


func _ready() -> void:
	layer = 16
	call_deferred("_bind_to_world")


func _bind_to_world() -> void:
	var world := get_parent()
	if world == null:
		return
	_campaign = world.get_node_or_null("FRMCampaignState")
	if _campaign == null:
		return
	_build_panel(world)
	if world.has_signal("objective_changed"):
		world.connect("objective_changed", _on_objective_changed)
	_refresh_feedback()


func _build_panel(world: Node) -> void:
	_panel = PanelContainer.new()
	_panel.name = "FormulaPracticeProgressPanel"
	_panel.position = PANEL_POSITION
	_panel.custom_minimum_size = PANEL_SIZE
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var existing_controls := world.find_child("FRMWorldControlsPanel", true, false) as PanelContainer
	if existing_controls != null:
		var existing_style := existing_controls.get_theme_stylebox("panel") as StyleBoxFlat
		if existing_style != null:
			var local_style := existing_style.duplicate() as StyleBoxFlat
			var background := local_style.bg_color
			background.a = 1.0
			local_style.bg_color = background
			_panel.add_theme_stylebox_override("panel", local_style)
	add_child(_panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 2)
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(layout)

	var title := Label.new()
	title.text = "未名口诀"
	title.add_theme_font_size_override("font_size", 9)
	title.add_theme_color_override("font_color", Color("f1dda8"))
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(title)

	var step_row := HBoxContainer.new()
	step_row.add_theme_constant_override("separation", 2)
	step_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(step_row)
	for step_index in range(STEP_COUNT):
		var step_panel := PanelContainer.new()
		step_panel.custom_minimum_size = Vector2(16, 15)
		step_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var step_label := Label.new()
		step_label.text = str(step_index + 1)
		step_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		step_label.add_theme_font_size_override("font_size", 9)
		step_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		step_panel.add_child(step_label)
		step_row.add_child(step_panel)
		_step_panels.append(step_panel)
		_step_labels.append(step_label)

	_status_label = Label.new()
	_status_label.add_theme_font_size_override("font_size", 8)
	_status_label.add_theme_color_override("font_color", Color("d6d9c9"))
	_status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(_status_label)


func _on_objective_changed(_copy: String) -> void:
	_refresh_feedback()


func _refresh_feedback() -> void:
	if _campaign == null or not is_instance_valid(_campaign) or _panel == null:
		return
	var has_instruction := bool(_campaign.call("has_flag", "frm_formula_instruction"))
	var sessions := clampi(int(_campaign.get("formula_sessions")), 0, STEP_COUNT)
	var exam_passed := bool(_campaign.call("has_flag", "frm_formula_exam_passed"))
	var chapter_id := str(_campaign.get("chapter_id"))
	var four_years_later := bool(_campaign.call("has_flag", "frm_four_years_later"))
	var early_formula_chapter := chapter_id in ["frm_opening", "frm_seven_mystic_gate"] and not four_years_later
	_panel.visible = has_instruction and early_formula_chapter
	if has_instruction == _last_instruction and sessions == _last_sessions and exam_passed == _last_exam_passed \
		and chapter_id == _last_chapter_id and four_years_later == _last_four_years_later:
		return
	_last_instruction = has_instruction
	_last_sessions = sessions
	_last_exam_passed = exam_passed
	_last_chapter_id = chapter_id
	_last_four_years_later = four_years_later
	var completed_fill := Color("f1dda8") if exam_passed else Color("d5b46a")
	var completed_border := Color("fff4cf") if exam_passed else Color("f1dda8")
	for step_index in range(STEP_COUNT):
		var completed := step_index < sessions
		var step_panel := _step_panels[step_index]
		var style := StyleBoxFlat.new()
		style.bg_color = completed_fill if completed else Color("19231f")
		style.border_color = completed_border if completed else Color("68766a")
		style.border_width_left = 1
		style.border_width_top = 1
		style.border_width_right = 1
		style.border_width_bottom = 1
		style.corner_radius_top_left = 3
		style.corner_radius_top_right = 3
		style.corner_radius_bottom_left = 3
		style.corner_radius_bottom_right = 3
		step_panel.add_theme_stylebox_override("panel", style)
		_step_labels[step_index].add_theme_color_override(
			"font_color", Color("263126") if completed else Color("c9cfbf"))
	if exam_passed:
		_status_label.text = "考校通过"
		_status_label.add_theme_color_override("font_color", Color("f1dda8"))
	elif sessions >= STEP_COUNT:
		_status_label.text = "可参加考校"
		_status_label.add_theme_color_override("font_color", Color("f1dda8"))
	else:
		_status_label.text = "练习 %d / %d" % [sessions, STEP_COUNT]
		_status_label.add_theme_color_override("font_color", Color("d6d9c9"))
