extends CanvasLayer
## A compact, optional key for the symbols drawn by FRMExplorationMap.
## This presentation component never reads or mutates Host/map state.

const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")
const PANEL_BASE_WIDTH := 156.0
const PANEL_BASE_HEIGHT := 112.0
const PANEL_PREFERRED_TOP := 136.0
const PANEL_VIEWPORT_MARGIN := 8.0
const TOGGLE_BASE_WIDTH := 116.0
const SWATCH_BASE_WIDTH := 34.0
const SWATCH_MIN_WIDTH := 18.0
const ACCESSIBLE_TEXT := Color("fffdf3")
const ACCESSIBLE_BORDER := Color("fff0a8")

@onready var _screen: Control = $Screen
@onready var _legend_panel: Control = $Screen/LegendPanel
@onready var _toggle_button: Button = $Screen/LegendToggle
@onready var _panel_content: VBoxContainer = $Screen/LegendPanel/Content
@onready var _content_scroll: ScrollContainer = $Screen/LegendPanel/Content/ContentScroll
@onready var _entries: VBoxContainer = $Screen/LegendPanel/Content/ContentScroll/Entries
@onready var _header: HBoxContainer = $Screen/LegendPanel/Content/Header
@onready var _close_button: Button = $Screen/LegendPanel/Content/Header/Close

var _panel_fit_pending := false
var _panel_layout_revision := 0
var _ui_text_scale := 1.0


func _ready() -> void:
	add_to_group("player_rpg_ui")
	_legend_panel.hide()
	var prefs: UserPrefs = Globals.user_prefs if is_instance_valid(Globals) else null
	if prefs != null:
		apply_accessibility_preferences(prefs.ui_text_scale, prefs.high_contrast_ui)
	else:
		apply_accessibility_preferences(1.0, false)
	var viewport := get_viewport()
	if viewport != null and not viewport.size_changed.is_connected(_on_viewport_size_changed):
		viewport.size_changed.connect(_on_viewport_size_changed)
	_apply_viewport_geometry(viewport.get_visible_rect().size if viewport != null else Vector2(640.0, 360.0), PANEL_BASE_HEIGHT)


## Reuses the existing SettingsMenu callback without adding game-state ownership.
func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
	var scale_factor := clampf(text_scale, 0.9, 1.4)
	_ui_text_scale = scale_factor
	var swatch_width := lerpf(SWATCH_BASE_WIDTH, SWATCH_MIN_WIDTH, clampf((scale_factor - 1.0) / 0.4, 0.0, 1.0))
	for swatch_name: String in ["PrimarySwatch", "AlternateSwatch", "ApproachSwatch", "WorldInteractionSwatch"]:
		var swatch := _screen.find_child(swatch_name, true, false) as Control
		if swatch != null:
			swatch.custom_minimum_size.x = swatch_width
	for node: Node in _screen.find_children("*", "Control", true, false):
		var control := node as Control
		if control is Label or control is BaseButton:
			if not control.has_meta("legend_base_font_size"):
				control.set_meta("legend_base_font_size", maxi(1, control.get_theme_font_size("font_size")))
			var base_size := int(control.get_meta("legend_base_font_size"))
			control.add_theme_font_size_override("font_size", maxi(1, roundi(float(base_size) * scale_factor)))
		if control is Label or control is BaseButton:
			if not control.has_meta("legend_base_font_color"):
				control.set_meta("legend_base_font_color", control.get_theme_color("font_color"))
			var base_color: Color = control.get_meta("legend_base_font_color")
			control.add_theme_color_override("font_color", ACCESSIBLE_TEXT if high_contrast else base_color)
		if control == _legend_panel:
			var panel := control as PanelContainer
			if not panel.has_meta("legend_base_panel_style"):
				var original_panel := panel.get_theme_stylebox("panel")
				if original_panel is StyleBoxFlat:
					panel.set_meta("legend_base_panel_style", original_panel.duplicate())
			var base_panel: Variant = panel.get_meta("legend_base_panel_style", null)
			if base_panel is StyleBoxFlat:
				var panel_style := (base_panel as StyleBoxFlat).duplicate()
				if high_contrast:
					panel_style.border_color = ACCESSIBLE_BORDER
					panel_style.set_border_width_all(3)
				panel.add_theme_stylebox_override("panel", panel_style)
		if control is BaseButton:
			var button := control as BaseButton
			if not button.has_meta("legend_base_focus_style"):
				var original_focus := button.get_theme_stylebox("focus")
				if original_focus is StyleBoxFlat:
					button.set_meta("legend_base_focus_style", original_focus.duplicate())
			var base_focus: Variant = button.get_meta("legend_base_focus_style", null)
			if base_focus is StyleBoxFlat:
				var focus_style := (base_focus as StyleBoxFlat).duplicate()
				if high_contrast:
					focus_style.border_color = ACCESSIBLE_BORDER
					focus_style.set_border_width_all(3)
				button.add_theme_stylebox_override("focus", focus_style)
	_apply_ink_art_styles(high_contrast)
	_queue_panel_fit()


func _apply_ink_art_styles(high_contrast: bool) -> void:
	if not InkUi.enabled():
		return
	if high_contrast:
		var dark_panel := StyleBoxFlat.new()
		dark_panel.bg_color = Color("202a29")
		dark_panel.border_color = ACCESSIBLE_BORDER
		dark_panel.set_border_width_all(3)
		dark_panel.set_corner_radius_all(3)
		dark_panel.content_margin_left = 7.0
		dark_panel.content_margin_top = 4.0
		dark_panel.content_margin_right = 7.0
		dark_panel.content_margin_bottom = 4.0
		_legend_panel.add_theme_stylebox_override("panel", dark_panel)
	else:
		_legend_panel.add_theme_stylebox_override("panel", InkUi.panel(true))
	for node: Node in _screen.find_children("*", "Control", true, false):
		var control := node as Control
		if control is Label:
			control.add_theme_color_override("font_color", Color("fffdf3") if high_contrast else InkUi.INK)
		elif control is Button:
			var button := control as Button
			if high_contrast:
				_apply_ink_high_contrast_button(button)
			else:
				InkUi.apply_button(button, true)


func _apply_ink_high_contrast_button(button: Button) -> void:
	button.add_theme_stylebox_override("normal", _ink_button_style(Color("202a29"), Color("8c9a8d")))
	button.add_theme_stylebox_override("hover", _ink_button_style(Color("34423c"), ACCESSIBLE_BORDER))
	button.add_theme_stylebox_override("pressed", _ink_button_style(Color("45635a"), ACCESSIBLE_BORDER))
	button.add_theme_stylebox_override("disabled", _ink_button_style(Color("202a29"), Color("8c9a8d")))
	var focus := StyleBoxFlat.new()
	focus.bg_color = Color.TRANSPARENT
	focus.draw_center = false
	focus.set_border_width_all(3)
	focus.border_color = ACCESSIBLE_BORDER
	button.add_theme_stylebox_override("focus", focus)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, Color("fffdf3"))
	button.add_theme_color_override("font_disabled_color", Color("d3d8d0"))


func _ink_button_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	return style


func _on_viewport_size_changed() -> void:
	var viewport := get_viewport()
	if viewport == null:
		return
	_update_toggle_bounds(viewport.get_visible_rect().size)
	_queue_panel_fit()


func _update_toggle_bounds(viewport_size: Vector2) -> void:
	var max_width := maxf(0.0, minf(TOGGLE_BASE_WIDTH, viewport_size.x - PANEL_VIEWPORT_MARGIN * 2.0))
	_toggle_button.custom_maximum_size.x = max_width
	_toggle_button.size.x = max_width
	_toggle_button.position = Vector2(
		PANEL_VIEWPORT_MARGIN,
		minf(104.0, maxf(PANEL_VIEWPORT_MARGIN, viewport_size.y - _toggle_button.size.y - PANEL_VIEWPORT_MARGIN)))


func _queue_panel_fit() -> void:
	if not is_instance_valid(_legend_panel) or not _legend_panel.visible:
		return
	_panel_layout_revision += 1
	if _panel_fit_pending:
		return
	_panel_fit_pending = true
	call_deferred("_fit_panel_to_content")


func _fit_panel_to_content() -> void:
	while is_instance_valid(_legend_panel) and _legend_panel.visible and get_viewport() != null:
		var request_revision := _panel_layout_revision
		var viewport_size := get_viewport().get_visible_rect().size
		var max_width := maxf(0.0, minf(PANEL_BASE_WIDTH, viewport_size.x - PANEL_VIEWPORT_MARGIN * 2.0))
		var safe_bottom := _panel_safe_bottom_y(viewport_size)
		var preferred_top := _panel_preferred_top(safe_bottom)
		var max_height := maxf(0.0, safe_bottom - preferred_top)
		_legend_panel.custom_minimum_size = Vector2(max_width, 0.0)
		_legend_panel.custom_maximum_size = Vector2(max_width, max_height)
		_legend_panel.size.x = max_width
		_content_scroll.custom_maximum_size = Vector2(max_width, max_height)
		await get_tree().process_frame
		if not is_instance_valid(_legend_panel) or not _legend_panel.visible:
			break
		for node: Node in _entries.find_children("*", "Label", true, false):
			(node as Label).autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		await get_tree().process_frame
		if not is_instance_valid(_legend_panel) or not _legend_panel.visible:
			break
		if request_revision != _panel_layout_revision:
			continue
		var panel_style := _legend_panel.get_theme_stylebox("panel")
		var panel_style_height := panel_style.get_minimum_size().y if panel_style != null else 0.0
		var header_height := _header.get_combined_minimum_size().y
		var content_separation := float(_panel_content.get_theme_constant("separation"))
		var natural_panel_height := maxf(PANEL_BASE_HEIGHT,
			panel_style_height + header_height + content_separation + _entries.get_combined_minimum_size().y)
		_apply_viewport_geometry(viewport_size, natural_panel_height)
		_panel_fit_pending = false
		return
	_panel_fit_pending = false


func _apply_viewport_geometry(viewport_size: Vector2, natural_panel_height: float) -> void:
	_update_toggle_bounds(viewport_size)
	var max_width := maxf(0.0, minf(PANEL_BASE_WIDTH, viewport_size.x - PANEL_VIEWPORT_MARGIN * 2.0))
	var safe_bottom := _panel_safe_bottom_y(viewport_size)
	var preferred_top := _panel_preferred_top(safe_bottom)
	var max_height := maxf(0.0, safe_bottom - preferred_top)
	var target_height := maxf(PANEL_BASE_HEIGHT, natural_panel_height) if _ui_text_scale > 1.0 else PANEL_BASE_HEIGHT
	var panel_height := minf(target_height, max_height)
	var panel_y := clampf(preferred_top, PANEL_VIEWPORT_MARGIN, safe_bottom - panel_height)
	var panel_style := _legend_panel.get_theme_stylebox("panel")
	var panel_style_height := panel_style.get_minimum_size().y if panel_style != null else 0.0
	var header_height := _header.get_combined_minimum_size().y
	var content_separation := float(_panel_content.get_theme_constant("separation"))
	var scroll_height := maxf(0.0, panel_height - panel_style_height - header_height - content_separation)
	_legend_panel.custom_minimum_size = Vector2(max_width, 0.0)
	_legend_panel.custom_maximum_size = Vector2(max_width, panel_height)
	_legend_panel.position = Vector2(PANEL_VIEWPORT_MARGIN, panel_y)
	_legend_panel.size = Vector2(max_width, panel_height)
	_content_scroll.custom_maximum_size = Vector2(max_width, scroll_height)


func _panel_safe_bottom_y(viewport_size: Vector2) -> float:
	var safe_bottom := viewport_size.y - PANEL_VIEWPORT_MARGIN
	var interaction_panel := get_tree().root.find_child("InteractionPanel", true, false) as Control
	if interaction_panel != null and interaction_panel.is_visible_in_tree():
		var strip_rect := interaction_panel.get_global_rect()
		if strip_rect.size.y > 0.0:
			safe_bottom = minf(safe_bottom, strip_rect.position.y - PANEL_VIEWPORT_MARGIN)
	return maxf(PANEL_VIEWPORT_MARGIN, safe_bottom)


func _panel_preferred_top(safe_bottom: float) -> float:
	return minf(PANEL_PREFERRED_TOP, maxf(PANEL_VIEWPORT_MARGIN, safe_bottom - PANEL_BASE_HEIGHT))


func _input(event: InputEvent) -> void:
	if _legend_panel == null or not _legend_panel.visible:
		return
	var focus_owner := get_viewport().gui_get_focus_owner()
	if focus_owner != null and not is_ancestor_of(focus_owner):
		return
	if event is InputEventKey and (not event.pressed or event.echo):
		return
	if not event.is_action_pressed("ui_cancel"):
		return
	get_viewport().set_input_as_handled()
	_close_legend(false)


func _on_legend_toggle_pressed() -> void:
	if _legend_panel.visible:
		_close_legend()
		return
	_legend_panel.show()
	_queue_panel_fit()
	_close_button.grab_focus()


func _on_close_pressed() -> void:
	_close_legend()


func _close_legend(restore_toggle_focus: bool = true) -> void:
	_legend_panel.hide()
	if restore_toggle_focus:
		_toggle_button.grab_focus()
	else:
		# Return Escape to world input on the next press, without a focused
		# map button consuming it before the journal's unhandled-input route.
		var focus_owner := get_viewport().gui_get_focus_owner()
		if focus_owner != null and is_ancestor_of(focus_owner):
			focus_owner.release_focus()
