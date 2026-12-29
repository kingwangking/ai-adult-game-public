class_name SettingsMenu extends CanvasLayer

const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")

@onready var music_slider: HSlider = %MusicSlider
@onready var sfx_slider: HSlider = %SFXSlider
@onready var language_dropdown: OptionButton = %LanguageDropdown
@onready var text_scale_slider: HSlider = %TextScaleSlider
@onready var text_scale_value: Label = %TextScaleValue
@onready var high_contrast_toggle: CheckButton = %HighContrastToggle
@onready var reduced_motion_toggle: CheckButton = %ReducedMotionToggle
@onready var close_button: Button = %CloseButton
@onready var MUSIC_BUS_ID: int = AudioServer.get_bus_index("Music")
@onready var SFX_BUS_ID: int = AudioServer.get_bus_index("SFX")

var user_prefs: UserPrefs
var _previous_focus: Control
var _layout_defaults: Dictionary = {}
var _b01_default_hint_copy := ""
var _b01_default_high_contrast_copy := ""
var _b01_default_text_scale_label := ""
var _b01_default_high_contrast_label := ""

signal language_changed(language: String)


func _ready() -> void:
	_populate_language_dropdown()
	user_prefs = Globals.user_prefs if Globals.user_prefs != null else UserPrefs.load_or_create()
	if music_slider != null:
		music_slider.value = user_prefs.music_volume
	if sfx_slider != null:
		sfx_slider.value = user_prefs.sfx_volume
	if language_dropdown != null:
		var lang := Globals.get_selected_language()
		var lang_index := Const.LANGUAGES.find(lang)
		language_dropdown.select(maxi(0, lang_index))
		TranslationServer.set_locale(lang)
	if text_scale_slider != null:
		text_scale_slider.value = clampf(user_prefs.ui_text_scale, 0.9, 1.4)
	if high_contrast_toggle != null:
		high_contrast_toggle.set_pressed_no_signal(user_prefs.high_contrast_ui)
	if reduced_motion_toggle != null:
		reduced_motion_toggle.set_pressed_no_signal(user_prefs.reduced_motion)
	_apply_accessibility_preferences()
	_capture_layout_defaults()
	_fit_compact_viewport()
	get_viewport().size_changed.connect(_fit_compact_viewport)
	if music_slider != null:
		music_slider.grab_focus()


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		close_settings()


func close_settings() -> void:
	queue_free()


func _populate_language_dropdown() -> void:
	if language_dropdown == null:
		return
	for lang: String in Const.LANGUAGES:
		language_dropdown.add_item(str(Const.LANGUAGE_DISPLAY_NAMES.get(lang, lang)))


func _on_close_button_pressed() -> void:
	close_settings()


func _on_music_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(MUSIC_BUS_ID, value)
	AudioServer.set_bus_mute(MUSIC_BUS_ID, value < 0.05)
	user_prefs.music_volume = value


func _on_sfx_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(SFX_BUS_ID, value)
	AudioServer.set_bus_mute(SFX_BUS_ID, value < 0.05)
	user_prefs.sfx_volume = value


func _on_language_dropdown_item_selected(index: int) -> void:
	if index < 0 or index >= Const.LANGUAGES.size():
		return
	var lang: String = Const.LANGUAGES[index]
	user_prefs.language = lang
	language_changed.emit(lang)
	TranslationServer.set_locale(lang)
	if OS.get_environment("FRM_B01_TITLE_V03R2_TRIAL") == "1":
		_apply_b01_trial_copy()


func _on_text_scale_value_changed(value: float) -> void:
	user_prefs.ui_text_scale = clampf(value, 0.9, 1.4)
	_update_text_scale_copy()
	_apply_accessibility_preferences()


func _on_high_contrast_toggled(enabled: bool) -> void:
	user_prefs.high_contrast_ui = enabled
	_apply_accessibility_preferences()

func _on_reduced_motion_toggled(enabled: bool) -> void:
	user_prefs.reduced_motion = enabled
	for stage: Node in get_tree().get_nodes_in_group("nps_accessibility_stage"):
		if stage.has_method("apply_presentation_preferences"):
			stage.call("apply_presentation_preferences", enabled)


func _update_text_scale_copy() -> void:
	if is_instance_valid(text_scale_value):
		text_scale_value.text = "%d%%" % roundi(user_prefs.ui_text_scale * 100.0)


func _apply_accessibility_preferences() -> void:
	if user_prefs == null:
		return
	var scale_factor := clampf(user_prefs.ui_text_scale, 0.9, 1.4)
	var high_contrast := user_prefs.high_contrast_ui
	for node: Node in find_children("*", "Control", true, false):
		var control := node as Control
		if control is Label or control is BaseButton or control is LineEdit:
			if not control.has_meta("settings_base_font_size"):
				control.set_meta("settings_base_font_size", maxi(1, control.get_theme_font_size("font_size")))
			var base_size := int(control.get_meta("settings_base_font_size"))
			control.add_theme_font_size_override("font_size", maxi(1, roundi(float(base_size) * scale_factor)))
		if control is Label or control is BaseButton or control is LineEdit:
			if not control.has_meta("settings_base_font_color"):
				control.set_meta("settings_base_font_color", control.get_theme_color("font_color"))
			var base_color: Color = control.get_meta("settings_base_font_color")
			control.add_theme_color_override("font_color", Color("fffdf3") if high_contrast else base_color)
		if control.focus_mode != Control.FOCUS_NONE:
			if not control.has_meta("settings_base_focus_style"):
				var original_focus := control.get_theme_stylebox("focus")
				if original_focus is StyleBoxFlat:
					control.set_meta("settings_base_focus_style", original_focus.duplicate())
			var base_focus: Variant = control.get_meta("settings_base_focus_style", null)
			if base_focus is StyleBoxFlat:
				var focus_style := (base_focus as StyleBoxFlat).duplicate()
				if high_contrast:
					focus_style.bg_color = Color("20292a")
					focus_style.border_color = Color("fff0a8")
					focus_style.set_border_width_all(3)
				control.add_theme_stylebox_override("focus", focus_style)
	for node: Node in get_tree().get_nodes_in_group("nps_accessibility_stage"):
		if node.has_method("apply_accessibility_preferences"):
			node.call("apply_accessibility_preferences", scale_factor, high_contrast)
		if node.has_method("apply_presentation_preferences"):
			node.call("apply_presentation_preferences", user_prefs.reduced_motion)
	for node: Node in get_tree().get_nodes_in_group("player_rpg_ui"):
		if node.has_method("apply_accessibility_preferences"):
			node.call("apply_accessibility_preferences", scale_factor, high_contrast)
	_apply_ink_art_styles(high_contrast)
	_update_text_scale_copy()
	_fit_compact_viewport()


func _apply_ink_art_styles(high_contrast: bool) -> void:
	if OS.get_environment("FRM_B01_TITLE_V03R2_TRIAL") != "1":
		if not InkUi.enabled():
			return
		var legacy_background := get_node_or_null("Panel/BackgroundPanel") as Panel
		if legacy_background != null:
			legacy_background.add_theme_stylebox_override("panel", _ink_high_contrast_panel() if high_contrast else InkUi.panel())
		for node: Node in find_children("*", "Control", true, false):
			var control := node as Control
			if control is Label:
				control.add_theme_color_override("font_color", Color("fffdf3") if high_contrast else InkUi.INK)
			elif control is Button:
				if high_contrast:
					_apply_ink_high_contrast_button(control as Button)
				else:
					InkUi.apply_button(control as Button, _compact_fit_active())
		return
	var ink_art_enabled := InkUi.enabled()
	var background := get_node_or_null("Panel/BackgroundPanel") as Panel
	if background != null:
		background.set_anchors_preset(Control.PRESET_CENTER)
		background.offset_left = -223.125
		background.offset_top = -144.375
		background.offset_right = 224.375
		background.offset_bottom = 144.375
		background.grow_horizontal = Control.GROW_DIRECTION_BOTH
		background.grow_vertical = Control.GROW_DIRECTION_BOTH
		_apply_b01_settings_layout()
		_apply_b01_trial_copy()
		if high_contrast:
			background.add_theme_stylebox_override("panel", _ink_high_contrast_panel())
		elif ink_art_enabled:
			background.add_theme_stylebox_override("panel", InkUi.panel())
		else:
			background.add_theme_stylebox_override("panel", _native_paper_panel())
	for node: Node in find_children("*", "Control", true, false):
		var control := node as Control
		if control is Label:
			control.add_theme_color_override("font_color", Color("fffdf3") if high_contrast else InkUi.INK)
		elif control is BaseButton:
			var base_button := control as BaseButton
			if not high_contrast and not ink_art_enabled:
				_apply_native_paper_button(base_button)
			elif not high_contrast and ink_art_enabled and control is Button:
				InkUi.apply_button(control as Button, _compact_fit_active())
			elif high_contrast and control is Button:
				_apply_ink_high_contrast_button(control as Button)
			else:
				var foreground := Color("fffdf3") if high_contrast else InkUi.INK
				for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
					base_button.add_theme_color_override(state, foreground)
				base_button.add_theme_color_override("font_disabled_color", Color("d3d8d0") if high_contrast else Color("6b756d"))


func _apply_b01_settings_layout() -> void:
	var scale_factor := clampf(user_prefs.ui_text_scale, 0.9, 1.4) if user_prefs != null else 1.0
	var enlarged_scale := maxf(0.0, scale_factor - 1.0)
	var label_min_width := maxf(116.0, 175.0 - 147.5 * enlarged_scale)
	var settings_margin := get_node_or_null("Panel/BackgroundPanel/MarginContainer") as MarginContainer
	if settings_margin != null:
		settings_margin.add_theme_constant_override("margin_left", 18)
		settings_margin.add_theme_constant_override("margin_right", 18)
	var heading := get_node_or_null("Panel/BackgroundPanel/MarginContainer/VBoxContainer/Heading") as Label
	if heading != null:
		heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var grid := get_node_or_null("Panel/BackgroundPanel/MarginContainer/VBoxContainer/MarginContainer/GridContainer") as GridContainer
	if grid != null:
		for label_name in ["MusicVol", "SFXVol", "Language", "TextScaleLabel", "HighContrastLabel"]:
			var label := grid.get_node_or_null(label_name) as Label
			if label == null:
				continue
			var minimum := label.custom_minimum_size
			minimum.x = label_min_width
			label.custom_minimum_size = minimum
	var text_scale_control := get_node_or_null("Panel/BackgroundPanel/MarginContainer/VBoxContainer/MarginContainer/GridContainer/TextScaleControl") as HBoxContainer
	if text_scale_control != null:
		text_scale_control.add_theme_constant_override("separation", roundi(4.0 + 10.0 * enlarged_scale))
	var value_label := get_node_or_null("Panel/BackgroundPanel/MarginContainer/VBoxContainer/MarginContainer/GridContainer/TextScaleControl/TextScaleValue") as Label
	if value_label != null:
		value_label.custom_minimum_size.x = 48.0 + 30.0 * enlarged_scale
	var hint := get_node_or_null("Panel/BackgroundPanel/MarginContainer/VBoxContainer/AccessibilityHint") as Label
	if hint != null:
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _apply_b01_trial_copy() -> void:
	if OS.get_environment("FRM_B01_TITLE_V03R2_TRIAL") != "1":
		return
	var locale := TranslationServer.get_locale().to_lower()
	var hint := get_node_or_null("Panel/BackgroundPanel/MarginContainer/VBoxContainer/AccessibilityHint") as Label
	var grid := get_node_or_null("Panel/BackgroundPanel/MarginContainer/VBoxContainer/MarginContainer/GridContainer") as GridContainer
	var scale_label := grid.get_node_or_null("TextScaleLabel") as Label if grid != null else null
	var contrast_label := grid.get_node_or_null("HighContrastLabel") as Label if grid != null else null
	if scale_label != null and _b01_default_text_scale_label.is_empty():
		_b01_default_text_scale_label = scale_label.text
	if contrast_label != null and _b01_default_high_contrast_label.is_empty():
		_b01_default_high_contrast_label = contrast_label.text
	if hint != null and _b01_default_hint_copy.is_empty():
		_b01_default_hint_copy = hint.text
	if high_contrast_toggle != null and _b01_default_high_contrast_copy.is_empty():
		_b01_default_high_contrast_copy = high_contrast_toggle.text
	if locale.begins_with("en") or locale.begins_with("it"):
		var italian := locale.begins_with("it")
		if scale_label != null:
			scale_label.text = "Dimensione testo" if italian else "Text size"
		if contrast_label != null:
			contrast_label.text = "Alto contrasto" if italian else "High contrast"
		if hint != null:
			hint.text = "Solo interfaccia; progressi invariati." if italian else "Display only; progress unchanged."
		if high_contrast_toggle != null:
			var enabled := user_prefs != null and user_prefs.high_contrast_ui
			high_contrast_toggle.text = ("Attivo" if enabled else "Disattivo") if italian else ("On" if enabled else "Off")
		if close_button != null:
			close_button.text = "Torna · Esc" if italian else "Back · Esc"
		return
	if scale_label != null:
		scale_label.text = _b01_default_text_scale_label
	if contrast_label != null:
		contrast_label.text = _b01_default_high_contrast_label
	if not locale.begins_with("zh"):
		if hint != null:
			hint.text = _b01_default_hint_copy
		if high_contrast_toggle != null:
			high_contrast_toggle.text = _b01_default_high_contrast_copy
		if close_button != null:
			close_button.text = tr("settings_close")
		return
	if hint != null:
		hint.text = "设置只影响本机界面，不改变角色进度。"
	var toggle := high_contrast_toggle
	if toggle != null:
		toggle.text = "开启" if user_prefs != null and user_prefs.high_contrast_ui else "关闭"
	if close_button != null:
		close_button.text = "返回标题 · Esc"


func _native_paper_panel() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("f0ebdc")
	style.border_color = Color("58665d")
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	return style


func _apply_native_paper_button(button: BaseButton) -> void:
	var normal := _native_button_style(Color("315c50"), Color("23483e"))
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", _native_button_style(Color("3d7061"), Color("315c50")))
	button.add_theme_stylebox_override("pressed", _native_button_style(Color("24483f"), Color("19392f")))
	button.add_theme_stylebox_override("disabled", _native_button_style(Color("b9b6a9"), Color("888b7f")))
	var focus := StyleBoxFlat.new()
	focus.bg_color = Color.TRANSPARENT
	focus.draw_center = false
	focus.set_border_width_all(3)
	focus.border_color = Color("2f7367")
	button.add_theme_stylebox_override("focus", focus)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, Color("fffdf3"))
	button.add_theme_color_override("font_disabled_color", Color("4e5b54"))


func _native_button_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	return style


func _ink_high_contrast_panel() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("202a29")
	style.border_color = Color("fff0a8")
	style.set_border_width_all(3)
	style.set_corner_radius_all(3)
	return style


func _apply_ink_high_contrast_button(button: Button) -> void:
	button.add_theme_stylebox_override("normal", _ink_button_style(Color("202a29"), Color("8c9a8d")))
	button.add_theme_stylebox_override("hover", _ink_button_style(Color("34423c"), Color("fff0a8")))
	button.add_theme_stylebox_override("pressed", _ink_button_style(Color("45635a"), Color("fff0a8")))
	button.add_theme_stylebox_override("disabled", _ink_button_style(Color("202a29"), Color("8c9a8d")))
	var focus := StyleBoxFlat.new()
	focus.bg_color = Color.TRANSPARENT
	focus.draw_center = false
	focus.set_border_width_all(3)
	focus.border_color = Color("fff0a8")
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


func _fit_compact_viewport() -> void:
	var viewport := get_viewport()
	if viewport == null:
		return
	if _layout_defaults.is_empty():
		_capture_layout_defaults()
	var scale_factor := clampf(user_prefs.ui_text_scale, 0.9, 1.4) if user_prefs != null else 1.0
	var compact := viewport.get_visible_rect().size.y <= 420.0 * scale_factor
	for path: String in _layout_defaults:
		var node := get_node_or_null(path) as Control
		if node == null:
			continue
		var defaults: Dictionary = _layout_defaults[path]
		for constant: String in defaults.get("constants", {}):
			var entry: Dictionary = defaults["constants"][constant]
			if compact and entry.has("compact"):
				node.add_theme_constant_override(constant, int(entry["compact"]))
			elif bool(entry["has_override"]):
				node.add_theme_constant_override(constant, int(entry["value"]))
			else:
				node.remove_theme_constant_override(constant)
		if defaults.has("custom_minimum_size"):
			var size: Vector2 = defaults["custom_minimum_size"]
			if compact:
				size.y = 0.0
			node.custom_minimum_size = size
	var heading := get_node_or_null("Panel/BackgroundPanel/MarginContainer/VBoxContainer/Heading") as Label
	if heading != null and heading.has_meta("settings_base_font_size"):
		# Keep the title at its base size on the tightest layout; control copy still follows the selected scale.
		var heading_scale := minf(scale_factor, 1.0) if compact else scale_factor
		heading.add_theme_font_size_override("font_size",
			maxi(1, roundi(float(heading.get_meta("settings_base_font_size")) * heading_scale)))


func _compact_fit_active() -> bool:
	var viewport := get_viewport()
	if viewport == null:
		return false
	var scale_factor := clampf(user_prefs.ui_text_scale, 0.9, 1.4) if user_prefs != null else 1.0
	return viewport.get_visible_rect().size.y <= 420.0 * scale_factor


func _capture_layout_defaults() -> void:
	if not _layout_defaults.is_empty():
		return
	var settings := "Panel/BackgroundPanel/MarginContainer"
	var grid_margin := settings + "/VBoxContainer/MarginContainer"
	var layout_entries: Array[Dictionary] = [
		{"path": settings + "/VBoxContainer", "constants": {"separation": 0}},
		{"path": settings + "/VBoxContainer/MarginContainer/GridContainer", "constants": {"v_separation": 0}},
		{"path": settings, "constants": {"margin_top": 9, "margin_bottom": 9}},
		{"path": grid_margin, "constants": {"margin_top": 0, "margin_bottom": 0}},
		{"path": settings + "/VBoxContainer/Panel", "custom_minimum_size": true},
	]
	for entry: Dictionary in layout_entries:
		var path: String = entry["path"]
		var node := get_node_or_null(path) as Control
		if node == null:
			continue
		var defaults: Dictionary = {"constants": {}}
		for constant: String in entry.get("constants", {}):
			defaults["constants"][constant] = {
				"has_override": node.has_theme_constant_override(constant),
				"value": node.get_theme_constant(constant),
				"compact": entry["constants"][constant],
			}
		if entry.get("custom_minimum_size", false):
			defaults["custom_minimum_size"] = node.custom_minimum_size
		_layout_defaults[path] = defaults


func _notification(what: int) -> void:
	var pause := process_mode == PROCESS_MODE_WHEN_PAUSED
	match what:
		NOTIFICATION_ENTER_TREE:
			var focus_owner := get_viewport().gui_get_focus_owner()
			_previous_focus = focus_owner if focus_owner is Control else null
			get_tree().paused = pause
		NOTIFICATION_EXIT_TREE:
			if user_prefs != null:
				user_prefs.save()
				if Globals.user_prefs != null:
					Globals.user_prefs = user_prefs
			get_tree().paused = false
			_restore_invoking_focus()


func _restore_invoking_focus() -> void:
	if is_instance_valid(_previous_focus) and _previous_focus.is_inside_tree() \
		and _previous_focus.is_visible_in_tree() and _previous_focus.focus_mode != Control.FOCUS_NONE:
		_previous_focus.grab_focus()
		_previous_focus = null
		return
	var focus_owner := get_viewport().gui_get_focus_owner()
	if focus_owner is Control and (focus_owner == self or is_ancestor_of(focus_owner)):
		get_viewport().gui_release_focus()
	_previous_focus = null
