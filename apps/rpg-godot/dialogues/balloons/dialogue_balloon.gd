extends DialogueManagerExampleBalloon
const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")
## An extension of the basic dialogue balloon for use with Dialogue Manager.

## The container for the name label.
@onready var name_container: Panel = $Balloon/NameContainer
@onready var dialogue_panel: Panel = $Balloon/Panel
@onready var dialogue_content: MarginContainer = $Balloon/Panel/Dialogue
@onready var responses_scroll: ScrollContainer = $Balloon/Responses
@onready var choice_menu: DialogueResponsesMenu = $Balloon/Responses/ResponsesMenu

const RESPONSE_TOP_SAFE_MARGIN := 132.0
const RESPONSE_BOTTOM_GAP := 12.0
const RESPONSE_SMALL_VIEWPORT_TOP_SAFE_MARGIN := 72.0
const RESPONSE_SMALL_VIEWPORT_BOTTOM_GAP := 32.0
const RESPONSE_MAX_HEIGHT := 190.0
const RESPONSE_MAX_VIEWPORT_HEIGHT_RATIO := 0.34
const RESPONSE_MIN_WIDTH := 300.0
const RESPONSE_MAX_WIDTH := 440.0
const RESPONSE_MAX_VIEWPORT_WIDTH_RATIO := 0.45
const RESPONSE_HORIZONTAL_MARGIN := 8.0
const SMALL_VIEWPORT_MAX_WIDTH := 360.0
const SMALL_VIEWPORT_MAX_HEIGHT := 280.0
const SMALL_DIALOGUE_PANEL_TOP_OFFSET := -84.0
const DEFAULT_DIALOGUE_PANEL_TOP_OFFSET := -120.0
const SMALL_DIALOGUE_FONT_SIZE := 14
const DEFAULT_DIALOGUE_FONT_SIZE := 16
const DEFAULT_NAME_CONTAINER_TOP := 225.0
const DEFAULT_NAME_CONTAINER_BOTTOM := 255.0
const DIALOGUE_ACCEPT_ACTION := &"frm_dialogue_accept"

var _initial_accept_blocked := false


func _ready() -> void:
	_configure_dialogue_accept_action()
	_initial_accept_blocked = _is_accept_input_down()
	super._ready()
	if InkUi.enabled():
		dialogue_panel.add_theme_stylebox_override("panel", InkUi.panel())
		name_container.add_theme_stylebox_override("panel", InkUi.panel(true))
		var response_template := choice_menu.response_template as Button
		if response_template != null:
			InkUi.apply_button(response_template)
		# Dialogue Manager clones the response template. Keep live text and input.
		for label in [get_node_or_null("Balloon/NameContainer/MarginContainer/CharacterLabel"), get_node_or_null("Balloon/Panel/Dialogue/VBoxContainer/DialogueLabel")]:
			if label is Control:
				(label as Control).add_theme_color_override("default_color", InkUi.INK)
				(label as Control).add_theme_color_override("font_color", InkUi.INK)
	# Godot's exported window on Windows can report its logical size while the
	# OS gives it fewer physical pixels at display scaling above 100%. Keep the
	# authored 640x360 balloon inside the visible client area in that case.
	if OS.get_name() == "Windows":
		var dpi := float(DisplayServer.screen_get_dpi())
		if dpi > 96.0:
			$Balloon.scale = Vector2.ONE * (96.0 / dpi)
	_configure_viewport_presentation(get_viewport().get_visible_rect().size)
	get_viewport().size_changed.connect(_layout_responses)
	call_deferred("_layout_responses")


func _process(delta: float) -> void:
	super._process(delta)
	if _initial_accept_blocked and not _is_accept_input_down():
		_initial_accept_blocked = false


func _configure_dialogue_accept_action() -> void:
	if not InputMap.has_action(DIALOGUE_ACCEPT_ACTION):
		InputMap.add_action(DIALOGUE_ACCEPT_ACTION)
		for source_action: StringName in [&"ui_accept", &"interact"]:
			if not InputMap.has_action(source_action):
				continue
			for event: InputEvent in InputMap.action_get_events(source_action):
				InputMap.action_add_event(DIALOGUE_ACCEPT_ACTION, event.duplicate())
	next_action = DIALOGUE_ACCEPT_ACTION
	choice_menu.next_action = DIALOGUE_ACCEPT_ACTION


func _is_accept_input_down() -> bool:
	return Input.is_action_pressed(&"ui_accept") or Input.is_action_pressed(&"interact")


func _on_balloon_gui_input(event: InputEvent) -> void:
	if _initial_accept_blocked and event.is_action_pressed(DIALOGUE_ACCEPT_ACTION):
		get_viewport().set_input_as_handled()
		return
	super._on_balloon_gui_input(event)


func _on_responses_menu_response_selected(response: DialogueResponse) -> void:
	if _initial_accept_blocked and _is_accept_input_down() and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		return
	super._on_responses_menu_response_selected(response)


func _configure_response_template(font_size: int = DEFAULT_DIALOGUE_FONT_SIZE) -> void:
	if not is_instance_valid(choice_menu):
		return
	var template := choice_menu.response_template as Button
	if template == null:
		return
	template.alignment = HORIZONTAL_ALIGNMENT_LEFT
	template.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	template.add_theme_font_size_override("font_size", font_size)

## Apply any changes to the balloon given a new [DialogueLine].
func apply_dialogue_line() -> void:
	super.apply_dialogue_line()
	name_container.visible = not dialogue_line.character.is_empty()
	responses_scroll.scroll_vertical = 0


func _player_screen_x() -> float:
	var players := get_tree().get_nodes_in_group(Const.GROUP.PLAYER)
	for player in players:
		if player is CanvasItem:
			return (player as CanvasItem).get_global_transform_with_canvas().origin.x
	return -1.0


func _is_small_viewport(viewport_size: Vector2) -> bool:
	return viewport_size.x <= SMALL_VIEWPORT_MAX_WIDTH or viewport_size.y <= SMALL_VIEWPORT_MAX_HEIGHT


func _dialogue_panel_top_for_viewport(viewport_size: Vector2) -> float:
	var top_offset := SMALL_DIALOGUE_PANEL_TOP_OFFSET if _is_small_viewport(viewport_size) else DEFAULT_DIALOGUE_PANEL_TOP_OFFSET
	return maxf(0.0, viewport_size.y + top_offset)


func _response_rect_for_viewport(viewport_size: Vector2, player_screen_x: float = -1.0) -> Rect2:
	var small_viewport := _is_small_viewport(viewport_size)
	var panel_top := _dialogue_panel_top_for_viewport(viewport_size)
	var bottom_gap := RESPONSE_SMALL_VIEWPORT_BOTTOM_GAP if small_viewport else RESPONSE_BOTTOM_GAP
	var bottom := maxf(0.0, panel_top - bottom_gap)
	var preferred_top := minf(RESPONSE_SMALL_VIEWPORT_TOP_SAFE_MARGIN, viewport_size.y * 0.3) if small_viewport else minf(RESPONSE_TOP_SAFE_MARGIN, viewport_size.y * 0.4)
	var top_margin := minf(preferred_top, maxf(0.0, bottom - 8.0))
	var available_height := maxf(0.0, bottom - top_margin)
	var height := minf(RESPONSE_MAX_HEIGHT, minf(viewport_size.y * RESPONSE_MAX_VIEWPORT_HEIGHT_RATIO, available_height))
	var width := minf(RESPONSE_MAX_WIDTH, maxf(RESPONSE_MIN_WIDTH, viewport_size.x * RESPONSE_MAX_VIEWPORT_WIDTH_RATIO))
	width = minf(width, maxf(0.0, viewport_size.x - RESPONSE_HORIZONTAL_MARGIN * 2.0))
	var left_edge := RESPONSE_HORIZONTAL_MARGIN
	var right_edge := maxf(left_edge, viewport_size.x - RESPONSE_HORIZONTAL_MARGIN - width)
	var x := (viewport_size.x - width) * 0.5
	if player_screen_x >= 0.0:
		var left_available := maxf(0.0, player_screen_x - left_edge)
		var right_available := maxf(0.0, viewport_size.x - RESPONSE_HORIZONTAL_MARGIN - player_screen_x)
		if left_available >= width and right_available >= width:
			x = left_edge if left_available >= right_available else right_edge
		elif left_available >= width:
			x = left_edge
		elif right_available >= width:
			x = right_edge
		else:
			x = left_edge if left_available >= right_available else right_edge
	return Rect2(Vector2(clampf(x, left_edge, right_edge), top_margin), Vector2(width, height))


func _layout_responses() -> void:
	if not is_instance_valid(responses_scroll):
		return
	var viewport_size := get_viewport().get_visible_rect().size
	_configure_viewport_presentation(viewport_size)
	var layout := _response_rect_for_viewport(viewport_size, _player_screen_x())
	responses_scroll.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	responses_scroll.position = layout.position
	responses_scroll.size = layout.size


func _configure_viewport_presentation(viewport_size: Vector2) -> void:
	var small_viewport := _is_small_viewport(viewport_size)
	dialogue_panel.offset_top = SMALL_DIALOGUE_PANEL_TOP_OFFSET if small_viewport else DEFAULT_DIALOGUE_PANEL_TOP_OFFSET
	if small_viewport:
		name_container.offset_top = _dialogue_panel_top_for_viewport(viewport_size) - 30.0
		name_container.offset_bottom = _dialogue_panel_top_for_viewport(viewport_size)
		for margin_name in ["margin_left", "margin_right"]:
			dialogue_content.add_theme_constant_override(margin_name, 12)
		for margin_name in ["margin_top", "margin_bottom"]:
			dialogue_content.add_theme_constant_override(margin_name, 6)
	else:
		name_container.offset_top = DEFAULT_NAME_CONTAINER_TOP
		name_container.offset_bottom = DEFAULT_NAME_CONTAINER_BOTTOM
		for margin_name in ["margin_left", "margin_right"]:
			dialogue_content.add_theme_constant_override(margin_name, 30)
		for margin_name in ["margin_top", "margin_bottom"]:
			dialogue_content.add_theme_constant_override(margin_name, 15)
	_configure_response_template(SMALL_DIALOGUE_FONT_SIZE if small_viewport else DEFAULT_DIALOGUE_FONT_SIZE)


func _on_response_focused(response: Control) -> void:
	call_deferred("_ensure_focused_response_visible", response)


func _ensure_focused_response_visible(response: Control) -> void:
	if not is_instance_valid(responses_scroll) or not is_instance_valid(response):
		return
	if not response.is_inside_tree() or not responses_scroll.is_ancestor_of(response):
		return
	responses_scroll.ensure_control_visible(response)
