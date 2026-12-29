class_name StartScreen extends Control

const ProgramVerificationEntry = preload("res://scripts/verification/gv001_package_entry.gd")
static var _program_verification_request_consumed := false

const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")
const TITLE_BACKDROP_TRIAL_PATH := "local/art_trials/title02_b_dusk_640x360_v01.png"
const LEGACY_TITLE_BACKDROP_TRIAL_PATH := "internal_art/ui-title-backdrop-dot01/title02_b_dusk_640x360_v01.png"
const TITLE_BACKDROP_TRIAL_SHA256 := "18ce85d5693ecbb53239882927936f3aa4beec8fb18dcaa33ada1230e1a12c97"

@export_file("*.tscn") var start_level = "" ## The level from which the game starts when starting a new game.
## Optional authored entry dependency. Existing string-based consumers remain valid.
@export var start_scene: PackedScene
@export_multiline var new_game_teaser: String = ""

const TITLE_HEADER_DEFAULT_RECT := Rect2(24.0, 20.0, 294.0, 98.0)
const TITLE_MENU_DEFAULT_RECT := Rect2(371.0, 118.0, 250.0, 218.0)
const B01_LAYOUT_VIEWPORT := Vector2(640.0, 360.0)
const B01_TITLE_HEADER_RECT_100 := Rect2(21.25, 16.25, 290.625, 79.375)
const B01_TITLE_HEADER_RECT_140 := Rect2(21.25, 16.25, 290.625, 87.5)
const B01_TITLE_MENU_RECT := Rect2(390.625, 143.0, 220.0, 187.0)
const B01_TITLE_MENU_EMPTY_RECT := Rect2(390.625, 143.0, 220.0, 160.0)
const B01_STATUS_RECT := Rect2(398.75, 155.0, 203.75, 38.75)
const B01_EMPTY_STATUS_RECT := Rect2(398.75, 158.125, 203.75, 42.5)
const B01_STATUS_LINE_RECT := Rect2(398.75, 155.0, 203.75, 18.125)
const B01_LOCATION_LINE_RECT := Rect2(398.75, 173.125, 203.75, 18.125)
const B01_CONTINUE_RECT := Rect2(396.875, 197.5, 207.5, 36.25)
const B01_NEW_GAME_RECT_VALID := Rect2(396.875, 238.75, 207.5, 31.875)
const B01_CONTINUE_RECT_INVALID := Rect2(396.875, 197.5, 207.5, 33.125)
const B01_NEW_GAME_RECT_INVALID := Rect2(396.875, 236.25, 207.5, 34.375)
const B01_NEW_GAME_RECT_EMPTY := Rect2(396.875, 202.5, 207.5, 35.625)
const B01_SETTINGS_RECT := Rect2(396.875, 281.25, 98.75, 30.625)
const B01_QUIT_RECT := Rect2(505.625, 281.25, 98.75, 30.625)
const B01_SETTINGS_RECT_EMPTY := Rect2(396.875, 250.0, 98.75, 30.625)
const B01_QUIT_RECT_EMPTY := Rect2(505.625, 250.0, 98.75, 30.625)

const SAVED_ROUTE_NAME_KEYS_BY_LEVEL := {
	"res://scenes/levels/frm_opening_town.tscn": "route_qingniu_town",
	"res://scenes/levels/frm_qixuan_climb_trial.tscn": "route_caixia_intake_route",
	"res://scenes/levels/frm_opening_training_level.tscn": "route_shenshou_valley",
	"res://scenes/levels/frm_opening_bottle_route.tscn": "route_red_water_peak",
	"res://scenes/levels/frm_opening_bottle_return_room.tscn": "route_opening_room",
	"res://scenes/levels/frm_opening_home.tscn": "route_han_village",
	"res://scenes/levels/frm_han_village.tscn": "route_han_village",
	"res://scenes/levels/frm_qingniu_town.tscn": "route_qingniu_town",
	"res://scenes/levels/frm_caixia_intake_route.tscn": "route_caixia_intake_route",
	"res://scenes/levels/frm_shenshou_valley.tscn": "route_shenshou_valley",
	"res://scenes/levels/frm_red_water_peak.tscn": "route_red_water_peak",
	"res://scenes/levels/frm_caixia_gate_cliff.tscn": "route_caixia_gate_cliff",
	"res://scenes/levels/frm_hidden_pool.tscn": "route_hidden_pool",
	"res://scenes/levels/frm_hidden_ravine.tscn": "route_hidden_ravine",
	"res://scenes/levels/frm_mo_ritual_room.tscn": "route_mo_ritual_room",
	"res://scenes/levels/frm_li_chang_courtyard.tscn": "route_li_chang_courtyard"
}

var user_prefs: UserPrefs

@onready var newgame_button: Button = %NewGame
@onready var continue_button: Button = %Continue
@onready var quit_button: Button = %Quit
@onready var settings_button: Button = %Settings
@onready var title_header_panel: Panel = $TitleHeaderPanel
@onready var title_utility_row: HBoxContainer = $VBoxContainer/TitleUtilityRow
@onready var version_num: Label = %VersionNum
@onready var continue_status: Label = %ContinueStatus
@onready var route_caption: Label = $VillageCaption
@onready var route_teaser: Label = $OpeningObjective

var new_game_confirmation: ConfirmationDialog
var _new_game_confirmation_theme: Theme
var _new_game_confirmation_default_panel_style: StyleBox
var _continue_status_key := ""
var _continue_status_args: Array = []
var _preview_level_path := ""
var _ui_text_scale := 1.0
var _high_contrast_ui := false
var _title_layout_snapshots: Array[Dictionary] = []
var _title_grid_columns := 2
var _title_grid_horizontal_separation := 0
var _title_grid_vertical_separation := 6
var _primary_title_action: Button
var _title_scene_style_defaults: Dictionary = {}
var _title_scene_color_defaults: Dictionary = {}
var _title_accessibility_style_mode := "scene"
var _b01_title_trial := false
var _b01_last_location_label: Label
var _b01_journey_divider: ColorRect

func _ready() -> void:
	if _route_program_verification():
		return
	_b01_title_trial = OS.get_environment("FRM_B01_TITLE_V03R2_TRIAL") == "1" \
		or (OS.is_debug_build() and OS.get_environment("OPENING_ART_TRIAL") == "1")
	_capture_title_layout_defaults()
	_capture_title_visual_defaults()
	if _b01_title_trial:
		_promote_b01_title_controls()
	_install_title_backdrop_trial()
	var version = ProjectSettings.get_setting("application/config/version")
	version_num.text = "v%s" % version
	user_prefs = Globals.user_prefs if Globals.user_prefs != null else UserPrefs.load_or_create()
	TranslationServer.set_locale(Globals.get_selected_language())
	_build_new_game_confirmation()
	_check_continue()
	_refresh_b01_settings_copy()
	quit_button.visible = OS.get_name() != "Web"
	add_to_group("player_rpg_ui")
	apply_accessibility_preferences(user_prefs.ui_text_scale, user_prefs.high_contrast_ui)
	if not get_viewport().size_changed.is_connected(_on_title_viewport_size_changed):
		get_viewport().size_changed.connect(_on_title_viewport_size_changed)

func _route_program_verification() -> bool:
	# A runner can instantiate StartScreen itself (normal Save/Continue checks).
	# Consume the process-level request once so those real title flows stay normal.
	if _program_verification_request_consumed:
		return false
	var request := ProgramVerificationEntry.resolve_request(OS.get_cmdline_user_args(), OS.is_debug_build())
	if not bool(request.get("requested", false)):
		return false
	_program_verification_request_consumed = true
	if request.has("error"):
		push_error("GV001_PACKAGE_ENTRY_REJECTED reason=%s" % request["error"])
		get_tree().quit(2)
		return true
	print("GV001_PACKAGE_ENTRY case=%s scope=debug-technical-verification" % request["case_id"])
	_open_program_verification_case.call_deferred(str(request["scene_path"]))
	return true


func _open_program_verification_case(scene_path: String) -> void:
	var tree := get_tree()
	var result := tree.change_scene_to_file(scene_path)
	if result != OK:
		push_error("GV001_PACKAGE_ENTRY_FAILED error=%s" % error_string(result))
		tree.quit(2)


func _install_title_backdrop_trial() -> void:
	if not OS.is_debug_build():
		return
	if OS.get_environment("FRM_UI_INK_ART_TRIAL") != "1" and OS.get_environment("OPENING_ART_TRIAL") != "1":
		return
	var resource_path := "res://" + TITLE_BACKDROP_TRIAL_PATH
	var path := resource_path if OS.has_feature("editor") else OS.get_executable_path().get_base_dir().path_join(TITLE_BACKDROP_TRIAL_PATH)
	if not FileAccess.file_exists(path):
		var legacy_resource_path := "res://" + LEGACY_TITLE_BACKDROP_TRIAL_PATH
		var legacy_path := legacy_resource_path if OS.has_feature("editor") else OS.get_executable_path().get_base_dir().path_join(LEGACY_TITLE_BACKDROP_TRIAL_PATH)
		if FileAccess.file_exists(legacy_path):
			resource_path = legacy_resource_path
			path = legacy_path
		elif not OS.has_feature("editor"):
			# Exported projects contain imported resources, not necessarily the raw PNG sidecar.
			# The project path is fixed here; validate the import and dimensions below.
			path = ""
		else:
			print("FRM_TITLE_BACKDROP_TRIAL_REJECTED reason=missing_source fallback=procedural_village")
			return
	var source_sha_verified := false
	if not path.is_empty():
		if FileAccess.get_sha256(path).to_lower() != TITLE_BACKDROP_TRIAL_SHA256:
			print("FRM_TITLE_BACKDROP_TRIAL_REJECTED reason=sha fallback=procedural_village")
			return
		source_sha_verified = true
	var texture := _load_title_backdrop_texture(resource_path, path)
	if texture == null or Vector2i(texture.get_width(), texture.get_height()) != Vector2i(640, 360):
		print("FRM_TITLE_BACKDROP_TRIAL_REJECTED reason=decode_or_size fallback=procedural_village")
		return
	var backdrop := TextureRect.new()
	backdrop.name = "TitleBackdropProvisionalTrial"
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_SCALE
	backdrop.texture = texture
	add_child(backdrop)
	move_child(backdrop, $VillageBackdrop.get_index() + 1)
	$VillageBackdrop.hide()
	print("FRM_TITLE_BACKDROP_TRIAL_ACTIVE integrity=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % ("source_sha256" if source_sha_verified else "imported_resource_path"))


func _load_title_backdrop_texture(resource_path: String, source_path: String) -> Texture2D:
	if source_path.is_empty() or source_path.begins_with("res://"):
		# PNGs under res:// are imported assets; ResourceLoader keeps this usable in PCK exports.
		return ResourceLoader.load(resource_path) as Texture2D
	# A private external sidecar is raw bytes, so load it directly after SHA validation.
	var art := Image.new()
	if art.load(source_path) != OK:
		return null
	return ImageTexture.create_from_image(art)


func _build_new_game_confirmation() -> void:
	new_game_confirmation = ConfirmationDialog.new()
	new_game_confirmation.name = "NewGameOverwriteConfirmation"
	new_game_confirmation.confirmed.connect(_start_new_game)
	if _b01_title_trial:
		new_game_confirmation.canceled.connect(_restore_b01_new_game_focus)
	add_child(new_game_confirmation)
	var theme_source: Theme = new_game_confirmation.theme
	if theme_source == null:
		theme_source = ThemeDB.get_default_theme()
	_new_game_confirmation_theme = theme_source.duplicate(true) as Theme
	new_game_confirmation.theme = _new_game_confirmation_theme
	_new_game_confirmation_default_panel_style = _new_game_confirmation_theme.get_stylebox("panel", "AcceptDialog")
	_update_new_game_confirmation_copy()
	new_game_confirmation.dialog_autowrap = true
	_capture_new_game_confirmation_visual_defaults()

func _update_new_game_confirmation_copy() -> void:
	if new_game_confirmation == null:
		return
	if _b01_title_trial:
		var locale := TranslationServer.get_locale().to_lower()
		if locale.begins_with("en"):
			new_game_confirmation.title = "Replace existing save?"
			new_game_confirmation.dialog_text = "Start from the beginning.\nFirst save replaces this file.\nCancel keeps the old save."
			new_game_confirmation.cancel_button_text = "Cancel"
			new_game_confirmation.ok_button_text = "Start New Game"
			return
		if locale.begins_with("it"):
			new_game_confirmation.title = "Sovrascrivere il salvataggio esistente?"
			new_game_confirmation.dialog_text = "Ricomincia dall'inizio.\nPrimo salvataggio: file sostituito.\nAnnulla conserva il vecchio file."
			new_game_confirmation.cancel_button_text = "Annulla"
			new_game_confirmation.ok_button_text = "Nuova partita"
			return
		if locale == "zh_cn":
			new_game_confirmation.title = "开始新的旅途？"
			new_game_confirmation.dialog_text = "新旅程从开篇开始。\n首次保存将替换当前存档。\n取消将保留已有存档。"
			new_game_confirmation.cancel_button_text = "取消"
			new_game_confirmation.ok_button_text = "确认新游戏"
			return
	new_game_confirmation.title = tr("NEW_GAME_OVERWRITE_TITLE")
	new_game_confirmation.dialog_text = tr("NEW_GAME_OVERWRITE_BODY")
	new_game_confirmation.ok_button_text = tr("NEW_GAME_OVERWRITE_CONFIRM")
	new_game_confirmation.cancel_button_text = tr("NEW_GAME_OVERWRITE_CANCEL")

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		_update_new_game_confirmation_copy()
		_refresh_continue_status_copy()
		if is_node_ready():
			_refresh_b01_settings_copy()
			if _preview_level_path.is_empty():
				_show_new_game_preview()
			else:
				_show_saved_route_preview(_preview_level_path)
			_apply_title_layout()


func _refresh_b01_settings_copy() -> void:
	if _b01_title_trial and settings_button != null:
		settings_button.text = "Opzioni" if TranslationServer.get_locale().to_lower().begins_with("it") else tr("settings")


func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
	_ui_text_scale = clampf(text_scale, 0.9, 1.4)
	_high_contrast_ui = high_contrast
	var scaled_controls: Array[Control] = [
		$GameTitle, route_caption, route_teaser, continue_status, version_num,
		newgame_button, continue_button, settings_button, quit_button
	]
	if new_game_confirmation != null:
		scaled_controls.append(new_game_confirmation.get_label())
		scaled_controls.append(new_game_confirmation.get_ok_button())
		scaled_controls.append(new_game_confirmation.get_cancel_button())
	if _b01_last_location_label != null:
		scaled_controls.append(_b01_last_location_label)
	for control: Control in scaled_controls:
		if control == null:
			continue
		if not control.has_meta("start_screen_base_font_size"):
			control.set_meta("start_screen_base_font_size", maxi(1, control.get_theme_font_size("font_size")))
		var base_size := int(control.get_meta("start_screen_base_font_size"))
		control.add_theme_font_size_override("font_size", maxi(1, roundi(float(base_size) * _ui_text_scale)))
	if _b01_title_trial:
		_apply_title_accessibility_styles()
		# Applying text and style overrides can change a Button's minimum size.
		# Restore the signed B01 rectangles after those overrides have settled.
		_apply_title_layout()
	else:
		_apply_title_layout()
		_apply_title_accessibility_styles()


func _capture_title_layout_defaults() -> void:
	var grid := $VBoxContainer/HBoxContainer/GridContainer as GridContainer
	_title_grid_columns = grid.columns
	_title_grid_horizontal_separation = grid.get_theme_constant("h_separation")
	_title_grid_vertical_separation = grid.get_theme_constant("v_separation")
	for control: Control in [
		title_header_panel, $MenuPanel, $GameTitle, route_caption, route_teaser,
		$VBoxContainer, $VBoxContainer/HBoxContainer, grid, continue_status, title_utility_row,
		$MarginContainer, newgame_button, continue_button, settings_button, quit_button
	]:
		_title_layout_snapshots.append({
			"control": control,
			"offset_left": control.offset_left,
			"offset_top": control.offset_top,
			"offset_right": control.offset_right,
			"offset_bottom": control.offset_bottom,
			"size_flags_horizontal": control.size_flags_horizontal,
			"custom_minimum_size": control.custom_minimum_size,
			"autowrap_mode": control.autowrap_mode if control is Label else TextServer.AUTOWRAP_OFF
		})


func _capture_title_visual_defaults() -> void:
	var panel := $MenuPanel as Control
	var header_panel := title_header_panel as Control
	var labels: Array[Control] = [$GameTitle, route_caption, route_teaser, continue_status, version_num]
	var buttons: Array[Control] = [newgame_button, continue_button, settings_button, quit_button]
	var panel_styles: Dictionary = {"panel": panel.get_theme_stylebox("panel").duplicate()}
	_title_scene_style_defaults[panel.get_instance_id()] = panel_styles
	_title_scene_style_defaults[header_panel.get_instance_id()] = {
		"panel": header_panel.get_theme_stylebox("panel").duplicate()
	}
	for button: Control in buttons:
		var styles: Dictionary = {}
		for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
			styles[style_name] = button.get_theme_stylebox(style_name).duplicate()
		_title_scene_style_defaults[button.get_instance_id()] = styles
	for control: Control in labels + buttons:
		var colors: Dictionary = {"font_color": control.get_theme_color("font_color")}
		if control is BaseButton:
			for color_name in ["font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
				colors[color_name] = control.get_theme_color(color_name)
		_title_scene_color_defaults[control.get_instance_id()] = colors


func _capture_new_game_confirmation_visual_defaults() -> void:
	var body_label := new_game_confirmation.get_label()
	var buttons: Array[Button] = [new_game_confirmation.get_ok_button(), new_game_confirmation.get_cancel_button()]
	if body_label != null:
		_title_scene_color_defaults[body_label.get_instance_id()] = {
			"font_color": body_label.get_theme_color("font_color")
		}
	for button: Button in buttons:
		if button == null:
			continue
		var styles: Dictionary = {}
		for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
			styles[style_name] = button.get_theme_stylebox(style_name).duplicate()
		_title_scene_style_defaults[button.get_instance_id()] = styles
		var colors: Dictionary = {"font_color": button.get_theme_color("font_color")}
		for color_name in ["font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
			colors[color_name] = button.get_theme_color(color_name)
		_title_scene_color_defaults[button.get_instance_id()] = colors


func _apply_title_layout() -> void:
	if _b01_title_trial:
		_apply_b01_title_layout()
		return
	if _title_layout_snapshots.is_empty() or get_viewport() == null:
		return
	var grid := $VBoxContainer/HBoxContainer/GridContainer as GridContainer
	if _ui_text_scale <= 1.0:
		for snapshot: Dictionary in _title_layout_snapshots:
			var control := snapshot["control"] as Control
			if not is_instance_valid(control):
				continue
			control.offset_left = float(snapshot["offset_left"])
			control.offset_top = float(snapshot["offset_top"])
			control.offset_right = float(snapshot["offset_right"])
			control.offset_bottom = float(snapshot["offset_bottom"])
			control.size_flags_horizontal = int(snapshot["size_flags_horizontal"])
			control.custom_minimum_size = snapshot["custom_minimum_size"]
			if control is Label:
				(control as Label).autowrap_mode = int(snapshot["autowrap_mode"])
		grid.columns = _title_grid_columns
		grid.add_theme_constant_override("h_separation", _title_grid_horizontal_separation)
		grid.add_theme_constant_override("v_separation", _title_grid_vertical_separation)
		return

	var viewport_size := get_viewport_rect().size
	var compact_viewport := viewport_size.x < 560.0
	var header_rect := TITLE_HEADER_DEFAULT_RECT
	var menu_rect := TITLE_MENU_DEFAULT_RECT
	if compact_viewport:
		header_rect = Rect2(16.0, 8.0, maxf(1.0, viewport_size.x - 32.0), 104.0)
		var compact_menu_height := minf(218.0, maxf(164.0, viewport_size.y - 124.0))
		menu_rect = Rect2(16.0, viewport_size.y - compact_menu_height - 10.0,
			maxf(1.0, viewport_size.x - 32.0), compact_menu_height)
	else:
		var menu_width := minf(TITLE_MENU_DEFAULT_RECT.size.x, viewport_size.x - 36.0)
		var menu_left := viewport_size.x - menu_width - 19.0
		menu_rect = Rect2(menu_left, viewport_size.y - TITLE_MENU_DEFAULT_RECT.size.y - 24.0,
			menu_width, minf(TITLE_MENU_DEFAULT_RECT.size.y, viewport_size.y - 32.0))
		header_rect = Rect2(24.0, 18.0,
			minf(TITLE_HEADER_DEFAULT_RECT.size.x, maxf(180.0, menu_rect.position.x - 48.0)), 108.0)
	if _ui_text_scale > 1.0 and continue_button.visible and continue_button.disabled:
		menu_rect.size.y = minf(maxf(menu_rect.size.y, 278.0), maxf(1.0, viewport_size.y - 32.0))
		menu_rect.position.y = viewport_size.y - menu_rect.size.y - 24.0
		if compact_viewport:
			header_rect.size.y = minf(header_rect.size.y, maxf(48.0, menu_rect.position.y - 12.0))
	title_header_panel.position = header_rect.position
	title_header_panel.size = header_rect.size
	var title_inset := 10.0
	var title_content_width := maxf(1.0, header_rect.size.x - title_inset * 2.0)
	$GameTitle.position = header_rect.position + Vector2(title_inset, 4.0)
	$GameTitle.size = Vector2(title_content_width, 38.0)
	route_caption.position = header_rect.position + Vector2(title_inset, 42.0)
	route_caption.size = Vector2(title_content_width, 20.0)
	route_caption.autowrap_mode = TextServer.AUTOWRAP_OFF
	route_teaser.position = header_rect.position + Vector2(title_inset, 62.0)
	route_teaser.size = Vector2(title_content_width, maxf(28.0, header_rect.size.y - 66.0))
	route_teaser.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var menu := $MenuPanel as Control
	menu.position = menu_rect.position
	menu.size = menu_rect.size
	var panel_left := menu_rect.position.x
	var panel_right := menu_rect.end.x
	var panel_top := menu_rect.position.y
	var panel_bottom := menu_rect.end.y
	var content_left := panel_left + 12.0
	var content_right := panel_right - 12.0
	var content_width := content_right - content_left
	continue_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	continue_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	continue_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var menu_stack := $VBoxContainer as Control
	menu_stack.offset_left = content_left - viewport_size.x
	menu_stack.offset_right = content_right - viewport_size.x
	menu_stack.offset_top = panel_top + 10.0
	menu_stack.offset_bottom = panel_bottom - viewport_size.y - 10.0
	var button_row := $VBoxContainer/HBoxContainer as Control
	button_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.columns = 1
	grid.add_theme_constant_override("v_separation", 6 if not compact_viewport else 4)
	for button: Button in [newgame_button, continue_button]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var button_height := 34.0 if compact_viewport else (38.0 if button == newgame_button else 44.0)
		button.custom_minimum_size = Vector2(content_width, button_height)
	title_utility_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_utility_row.alignment = BoxContainer.ALIGNMENT_CENTER
	var utility_gap := float(title_utility_row.get_theme_constant("separation"))
	var utility_width := maxf(72.0, (content_width - utility_gap) * 0.5)
	for button: Button in [settings_button, quit_button]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size = Vector2(utility_width, 36.0 if compact_viewport else 40.0)
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var version_margin := $MarginContainer as Control
	version_margin.offset_right = maxf(float(_layout_snapshot("MarginContainer", "offset_right", 36.0)), 84.0)


func _promote_b01_title_controls() -> void:
	for control: Control in [continue_status, continue_button, newgame_button, settings_button, quit_button]:
		if control.get_parent() != self:
			control.reparent(self, false)
		control.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_b01_last_location_label = Label.new()
	_b01_last_location_label.name = "B01LastLocation"
	_b01_last_location_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_b01_last_location_label.add_theme_font_override("font", continue_status.get_theme_font("font"))
	_b01_last_location_label.add_theme_font_size_override("font_size", continue_status.get_theme_font_size("font_size"))
	_b01_last_location_label.add_theme_color_override("font_color", continue_status.get_theme_color("font_color"))
	_b01_last_location_label.set_meta("start_screen_base_font_size", continue_status.get_theme_font_size("font_size"))
	_b01_last_location_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_b01_last_location_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_b01_last_location_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_b01_last_location_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_b01_last_location_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_b01_last_location_label.visible = false
	add_child(_b01_last_location_label)
	_title_scene_color_defaults[_b01_last_location_label.get_instance_id()] = {
		"font_color": continue_status.get_theme_color("font_color")
	}
	_b01_journey_divider = ColorRect.new()
	_b01_journey_divider.name = "B01JourneyDivider"
	_b01_journey_divider.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_b01_journey_divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_b01_journey_divider.visible = false
	add_child(_b01_journey_divider)


func _apply_b01_title_layout() -> void:
	if get_viewport() == null:
		return
	var viewport_size := get_viewport_rect().size
	var scale := Vector2(viewport_size.x / B01_LAYOUT_VIEWPORT.x, viewport_size.y / B01_LAYOUT_VIEWPORT.y)
	var large_text: bool = _ui_text_scale > 1.0
	var button_y_offset := 7.5 if large_text else 0.0
	var header_rect := _scaled_b01_rect(B01_TITLE_HEADER_RECT_140 if large_text else B01_TITLE_HEADER_RECT_100, scale)
	var empty_save: bool = not continue_button.visible
	var invalid_save: bool = continue_button.visible and continue_button.disabled
	var valid_save: bool = continue_button.visible and not continue_button.disabled
	var menu_rect := _scaled_b01_rect(B01_TITLE_MENU_EMPTY_RECT if empty_save else B01_TITLE_MENU_RECT, scale)
	title_header_panel.position = header_rect.position
	title_header_panel.size = header_rect.size
	var menu := $MenuPanel as Control
	menu.position = menu_rect.position
	menu.size = menu_rect.size
	var inset := Vector2(10.0, 0.0) * scale
	$GameTitle.position = header_rect.position + inset + Vector2(0.0, 4.0) * scale
	$GameTitle.size = Vector2(header_rect.size.x - 20.0 * scale.x, 38.0 * scale.y)
	route_caption.position = header_rect.position + inset + Vector2(0.0, 42.0) * scale
	route_caption.size = Vector2(header_rect.size.x - 20.0 * scale.x, 20.0 * scale.y)
	route_caption.autowrap_mode = TextServer.AUTOWRAP_OFF
	route_caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	route_teaser.position = header_rect.position + inset + Vector2(0.0, 62.0) * scale
	route_teaser.size = Vector2(header_rect.size.x - 20.0 * scale.x, maxf(16.0 * scale.y, header_rect.size.y - 66.0 * scale.y))
	route_teaser.autowrap_mode = TextServer.AUTOWRAP_OFF
	route_teaser.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var status_rect := _scaled_b01_rect(B01_EMPTY_STATUS_RECT if empty_save else B01_STATUS_RECT, scale)
	if valid_save:
		status_rect = _scaled_b01_rect(B01_STATUS_LINE_RECT, scale)
	continue_status.position = status_rect.position
	continue_status.size = status_rect.size
	continue_status.autowrap_mode = TextServer.AUTOWRAP_OFF if valid_save else TextServer.AUTOWRAP_WORD_SMART
	continue_status.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS if valid_save else TextServer.OVERRUN_NO_TRIMMING
	continue_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	if _b01_last_location_label != null:
		_b01_last_location_label.visible = valid_save
		if valid_save:
			var location_rect := _scaled_b01_rect(B01_LOCATION_LINE_RECT, scale)
			_b01_last_location_label.position = location_rect.position
			_b01_last_location_label.size = location_rect.size
	if _b01_journey_divider != null:
		var primary_bottom := (B01_NEW_GAME_RECT_EMPTY.end.y if empty_save else (
			B01_NEW_GAME_RECT_INVALID.end.y if invalid_save else B01_NEW_GAME_RECT_VALID.end.y)) + button_y_offset
		var utility_rect := B01_SETTINGS_RECT_EMPTY if empty_save else B01_SETTINGS_RECT
		var utility_top := utility_rect.position.y + button_y_offset
		var divider_y := (primary_bottom + utility_top - 1.0) * 0.5
		var divider_rect := Rect2(B01_STATUS_RECT.position.x, divider_y,
			B01_STATUS_RECT.size.x, 1.0)
		var scaled_divider := _scaled_b01_rect(divider_rect, scale)
		_b01_journey_divider.position = scaled_divider.position
		_b01_journey_divider.size = scaled_divider.size
		_b01_journey_divider.visible = true
	var status_base_size := 11
	if continue_status.has_meta("start_screen_base_font_size"):
		status_base_size = int(continue_status.get_meta("start_screen_base_font_size"))
	var status_scale := 10.0 / 11.0 if invalid_save else 1.0
	continue_status.add_theme_font_size_override("font_size",
		maxi(1, roundi(float(status_base_size) * _ui_text_scale * status_scale)))
	if empty_save:
		_set_b01_control_rect(newgame_button, Rect2(B01_NEW_GAME_RECT_EMPTY.position.x,
			B01_NEW_GAME_RECT_EMPTY.position.y + button_y_offset, B01_NEW_GAME_RECT_EMPTY.size.x,
			B01_NEW_GAME_RECT_EMPTY.size.y), scale)
	elif invalid_save:
		_set_b01_control_rect(continue_button, Rect2(B01_CONTINUE_RECT_INVALID.position.x,
			B01_CONTINUE_RECT_INVALID.position.y + button_y_offset, B01_CONTINUE_RECT_INVALID.size.x,
			B01_CONTINUE_RECT_INVALID.size.y), scale)
		_set_b01_control_rect(newgame_button, Rect2(B01_NEW_GAME_RECT_INVALID.position.x,
			B01_NEW_GAME_RECT_INVALID.position.y + button_y_offset, B01_NEW_GAME_RECT_INVALID.size.x,
			B01_NEW_GAME_RECT_INVALID.size.y), scale)
	else:
		_set_b01_control_rect(continue_button, Rect2(B01_CONTINUE_RECT.position.x,
			B01_CONTINUE_RECT.position.y + button_y_offset, B01_CONTINUE_RECT.size.x,
			B01_CONTINUE_RECT.size.y), scale)
		_set_b01_control_rect(newgame_button, Rect2(B01_NEW_GAME_RECT_VALID.position.x,
			B01_NEW_GAME_RECT_VALID.position.y + button_y_offset, B01_NEW_GAME_RECT_VALID.size.x,
			B01_NEW_GAME_RECT_VALID.size.y), scale)
	var settings_rect := B01_SETTINGS_RECT_EMPTY if empty_save else B01_SETTINGS_RECT
	var quit_rect := B01_QUIT_RECT_EMPTY if empty_save else B01_QUIT_RECT
	_set_b01_control_rect(settings_button, Rect2(settings_rect.position.x,
		settings_rect.position.y + button_y_offset, settings_rect.size.x,
		settings_rect.size.y), scale)
	_set_b01_control_rect(quit_button, Rect2(quit_rect.position.x,
		quit_rect.position.y + button_y_offset, quit_rect.size.x,
		quit_rect.size.y), scale)


func _scaled_b01_rect(rect: Rect2, scale: Vector2) -> Rect2:
	return Rect2(rect.position * scale, rect.size * scale)


func _set_b01_control_rect(control: Control, rect: Rect2, scale: Vector2) -> void:
	var scaled_rect := _scaled_b01_rect(rect, scale)
	control.position = scaled_rect.position
	control.custom_minimum_size = scaled_rect.size
	control.size = scaled_rect.size


func _restore_b01_new_game_focus() -> void:
	newgame_button.call_deferred("grab_focus")
func _layout_snapshot(node_name: String, key: String, fallback: float) -> float:
	for snapshot: Dictionary in _title_layout_snapshots:
		var control := snapshot.get("control") as Control
		if control != null and control.name == node_name:
			return float(snapshot.get(key, fallback))
	return fallback


func _on_title_viewport_size_changed() -> void:
	_apply_title_layout()


func _apply_title_accessibility_styles() -> void:
	var menu := $MenuPanel as Panel
	var header := title_header_panel as Panel
	if _b01_journey_divider != null:
		var divider_color := Color("fff0a8") if _high_contrast_ui else InkUi.INK
		divider_color.a = 1.0 if _high_contrast_ui else 0.45
		_b01_journey_divider.color = divider_color
	var labels: Array[Label] = [$GameTitle, route_caption, route_teaser, continue_status]
	if _b01_last_location_label != null:
		labels.append(_b01_last_location_label)
	var buttons: Array[Button] = [newgame_button, continue_button, settings_button, quit_button]
	var confirmation_label := new_game_confirmation.get_label() if new_game_confirmation != null else null
	var confirmation_buttons: Array[Button] = []
	if new_game_confirmation != null:
		confirmation_buttons = [new_game_confirmation.get_ok_button(), new_game_confirmation.get_cancel_button()]
	if _high_contrast_ui:
		menu.add_theme_stylebox_override("panel", _title_high_contrast_panel())
		header.add_theme_stylebox_override("panel", _title_high_contrast_panel())
		for label: Label in labels + [version_num]:
			label.add_theme_color_override("font_color", _title_high_contrast_foreground())
		for button: Button in buttons:
			_apply_title_high_contrast_button(button)
		if _new_game_confirmation_theme != null:
			_new_game_confirmation_theme.set_stylebox("panel", "AcceptDialog", _title_high_contrast_panel())
		if confirmation_label != null:
			confirmation_label.add_theme_color_override("font_color", _title_high_contrast_foreground())
		for button: Button in confirmation_buttons:
			if button != null:
				_apply_title_high_contrast_button(button)
		_title_accessibility_style_mode = "high_contrast"
		_apply_b01_menu_surface()
		_apply_title_action_emphasis()
		return
	if InkUi.enabled():
		menu.add_theme_stylebox_override("panel", InkUi.panel())
		header.add_theme_stylebox_override("panel", InkUi.panel(true))
		for label: Label in labels:
			label.add_theme_color_override("font_color", InkUi.INK)
		_restore_title_scene_color(version_num, "font_color")
		for button: Button in buttons:
			InkUi.apply_button(button, _ui_text_scale > 1.0)
		if _new_game_confirmation_theme != null:
			_new_game_confirmation_theme.set_stylebox("panel", "AcceptDialog", InkUi.panel())
		if confirmation_label != null:
			confirmation_label.add_theme_color_override("font_color", InkUi.INK)
		for button: Button in confirmation_buttons:
			if button != null:
				InkUi.apply_button(button, _ui_text_scale > 1.0)
		_title_accessibility_style_mode = "paper"
		_apply_b01_menu_surface()
		_apply_title_action_emphasis()
		return
	_restore_title_scene_styles(menu, header, labels, buttons, confirmation_label, confirmation_buttons)
	_restore_new_game_confirmation_theme_style()
	_title_accessibility_style_mode = "scene"
	_apply_b01_menu_surface()
	_apply_title_action_emphasis()


func _apply_b01_menu_surface() -> void:
	if not _b01_title_trial:
		return
	var menu := $MenuPanel as Panel
	menu.self_modulate = Color.WHITE if _high_contrast_ui else Color(1.0, 1.0, 1.0, 0.88)


func _restore_title_scene_styles(menu: Panel, header: Panel, labels: Array[Label], buttons: Array[Button],
		confirmation_label: Label, confirmation_buttons: Array[Button]) -> void:
	_restore_title_scene_stylebox(menu, "panel")
	_restore_title_scene_stylebox(header, "panel")
	for label: Label in labels + [version_num]:
		_restore_title_scene_color(label, "font_color")
	for button: Button in buttons:
		for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
			_restore_title_scene_stylebox(button, style_name)
		for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
			_restore_title_scene_color(button, color_name)
	if confirmation_label != null:
		_restore_title_scene_color(confirmation_label, "font_color")
	for button: Button in confirmation_buttons:
		if button == null:
			continue
		for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
			_restore_title_scene_stylebox(button, style_name)
		for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
			_restore_title_scene_color(button, color_name)


func _apply_title_action_emphasis() -> void:
	var primary := continue_button if continue_button.visible and not continue_button.disabled else newgame_button
	_primary_title_action = primary
	if _title_accessibility_style_mode == "paper":
		var compact := _ui_text_scale > 1.0
		primary.add_theme_stylebox_override("normal", InkUi.button_style("hover", compact))
		primary.add_theme_stylebox_override("hover", InkUi.button_style("hover", compact))
		primary.add_theme_stylebox_override("pressed", InkUi.button_style("pressed", compact))
		return
	var normal := StyleBoxFlat.new()
	var hover := StyleBoxFlat.new()
	var pressed := StyleBoxFlat.new()
	if _title_accessibility_style_mode == "high_contrast":
		normal.bg_color = Color("45635a")
		normal.border_color = Color("fff0a8")
		hover.bg_color = Color("566f62")
		hover.border_color = Color("fff0a8")
		pressed.bg_color = Color("344b43")
		pressed.border_color = Color("fff0a8")
		for style: StyleBoxFlat in [normal, hover, pressed]:
			style.set_border_width_all(2)
	else:
		normal.bg_color = Color("43533d")
		normal.border_color = Color("c5b77d")
		hover.bg_color = Color("596849")
		hover.border_color = Color("e1d3a0")
		pressed.bg_color = Color("354336")
		pressed.border_color = Color("c5b77d")
		for style: StyleBoxFlat in [normal, hover, pressed]:
			style.set_border_width_all(2)
	for style: StyleBoxFlat in [normal, hover, pressed]:
		style.set_corner_radius_all(3)
		style.content_margin_left = 10.0
		style.content_margin_right = 10.0
		var vertical_padding := 0.0 if _b01_title_trial else 4.0
		style.content_margin_top = vertical_padding
		style.content_margin_bottom = vertical_padding
	primary.add_theme_stylebox_override("normal", normal)
	primary.add_theme_stylebox_override("hover", hover)
	primary.add_theme_stylebox_override("pressed", pressed)


func _restore_new_game_confirmation_theme_style() -> void:
	if _new_game_confirmation_theme == null:
		return
	if _new_game_confirmation_default_panel_style == null:
		_new_game_confirmation_theme.clear_stylebox("panel", "AcceptDialog")
	else:
		_new_game_confirmation_theme.set_stylebox("panel", "AcceptDialog", _new_game_confirmation_default_panel_style.duplicate())


func _restore_title_scene_stylebox(control: Control, style_name: String) -> void:
	var defaults: Dictionary = _title_scene_style_defaults.get(control.get_instance_id(), {})
	var style: Variant = defaults.get(style_name, null)
	if style is StyleBox:
		control.add_theme_stylebox_override(style_name, (style as StyleBox).duplicate())


func _restore_title_scene_color(control: Control, color_name: String) -> void:
	var defaults: Dictionary = _title_scene_color_defaults.get(control.get_instance_id(), {})
	if defaults.has(color_name):
		control.add_theme_color_override(color_name, defaults[color_name])


func _title_high_contrast_panel() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = _title_high_contrast_background()
	style.border_color = Color("fff0a8")
	style.set_border_width_all(3)
	style.set_corner_radius_all(3)
	return style


func _apply_title_high_contrast_button(button: Button) -> void:
	button.add_theme_stylebox_override("normal", _title_high_contrast_button_style(_title_high_contrast_background(), Color("8c9a8d")))
	button.add_theme_stylebox_override("hover", _title_high_contrast_button_style(Color("34423c"), Color("fff0a8")))
	button.add_theme_stylebox_override("pressed", _title_high_contrast_button_style(Color("45635a"), Color("fff0a8")))
	button.add_theme_stylebox_override("disabled", _title_high_contrast_button_style(Color("202a29"), Color("8c9a8d")))
	var focus := StyleBoxFlat.new()
	focus.bg_color = Color.TRANSPARENT
	focus.draw_center = false
	focus.set_border_width_all(3)
	focus.border_color = Color("fff0a8")
	button.add_theme_stylebox_override("focus", focus)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, _title_high_contrast_foreground())
	button.add_theme_color_override("font_disabled_color", Color("d3d8d0"))


func _title_high_contrast_background() -> Color:
	return Color("182724") if _b01_title_trial else Color("202a29")


func _title_high_contrast_foreground() -> Color:
	return Color("fff9ec") if _b01_title_trial else Color("fffdf3")


func _title_high_contrast_button_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	var vertical_padding := 0.0 if _b01_title_trial else 3.0
	style.content_margin_top = vertical_padding
	style.content_margin_bottom = vertical_padding
	return style

func _check_continue():
	var save_exists := SaveFileManager.save_file_exists()
	continue_button.visible = save_exists
	continue_button.disabled = false
	continue_status.visible = false
	continue_status.text = ""
	_continue_status_key = ""
	_continue_status_args.clear()
	if not save_exists:
		_show_new_game_preview()
		_set_continue_status("CONTINUE_STATUS_EMPTY_GUIDANCE", [SaveFileManager.get_save_slot_status_copy()])
		newgame_button.grab_focus()
		_apply_title_layout()
		_apply_title_accessibility_styles()
		return
	var candidate := SaveFileManager.load_save_file()
	var reason := _continue_block_reason(candidate)
	if not reason.is_empty():
		_show_new_game_preview()
		continue_button.disabled = true
		_set_continue_status(reason)
		newgame_button.grab_focus()
		_apply_title_layout()
		_apply_title_accessibility_styles()
		return
	var saved_game := candidate as SaveFileManager
	if saved_game != null and saved_game.game_data != null:
		_show_saved_route_preview(str(saved_game.game_data.level))
	_set_continue_status("CONTINUE_STATUS_READY", [SaveFileManager.get_save_slot_status_copy()])
	continue_button.grab_focus()
	_apply_title_layout()
	_apply_title_accessibility_styles()


func _show_new_game_preview() -> void:
	_preview_level_path = ""
	if _b01_title_trial:
		route_caption.show()
		route_teaser.show()
	route_caption.text = tr("new_game_village_preview")
	route_teaser.text = _new_journey_teaser()


func _new_journey_teaser() -> String:
	if not new_game_teaser.is_empty():
		return tr(new_game_teaser)
	if OS.is_debug_build() and OS.get_environment("OPENING_ART_TRIAL") == "1" \
		and str(start_level) == "res://scenes/levels/frm_han_village.tscn":
		return "回家见三叔，听他带来的消息。"
	return tr("opening_objective")


func _show_saved_route_preview(level_path: String) -> void:
	_preview_level_path = level_path
	if _b01_title_trial:
		# Keep the opening subtitle/objective as the title's left-side preview;
		# the current saved location is shown in the right-side journey status.
		route_caption.text = tr("new_game_village_preview")
		route_teaser.text = _new_journey_teaser()
		route_caption.show()
		route_teaser.show()
		return
	var route_name := _saved_route_display_name(level_path)
	if route_name.is_empty():
		route_caption.text = tr("saved_journey_preview")
		route_teaser.text = tr("saved_journey_continue")
		return
	route_caption.text = tr("saved_route_preview") % route_name
	route_teaser.text = tr("saved_route_continue") % route_name


func _saved_route_display_name(level_path: String) -> String:
	var legacy_key := str(SAVED_ROUTE_NAME_KEYS_BY_LEVEL.get(level_path, ""))
	if not legacy_key.is_empty():
		return tr(legacy_key)
	# Read authored metadata and inherited legacy identities without instantiating
	# gameplay. Scene variants must not require another title-screen path switch.
	if not level_path.begins_with("res://") or not ResourceLoader.exists(level_path):
		return ""
	var packed := load(level_path) as PackedScene
	if packed == null:
		return ""
	var profile: Variant = SceneContractRead.root_property(packed, &"map_profile")
	if profile is FRMContentMapProfile and profile.validation_error().is_empty():
		return profile.map_title
	var scene_state := packed.get_state().get_base_scene_state()
	while scene_state != null:
		var inherited_key := str(SAVED_ROUTE_NAME_KEYS_BY_LEVEL.get(scene_state.get_path(), ""))
		if not inherited_key.is_empty():
			return tr(inherited_key)
		scene_state = scene_state.get_base_scene_state()
	return ""


func _set_continue_status(key: String, arguments: Array = []) -> void:
	_continue_status_key = key
	_continue_status_args = arguments.duplicate()
	continue_status.visible = true
	_refresh_continue_status_copy()


func _refresh_continue_status_copy() -> void:
	if continue_status == null or _continue_status_key.is_empty():
		return
	if _continue_status_key in ["CONTINUE_STATUS_EMPTY_GUIDANCE", "CONTINUE_STATUS_READY"]:
		_continue_status_args = [SaveFileManager.get_save_slot_status_copy()]
	var copy := tr(_continue_status_key)
	if not _continue_status_args.is_empty():
		copy = copy % _continue_status_args
	if _b01_title_trial and _continue_status_key == "CONTINUE_STATUS_EMPTY_GUIDANCE":
		var locale := TranslationServer.get_locale().to_lower()
		if locale.begins_with("en"):
			copy = "No save yet.\nSave later from Pause."
		elif locale.begins_with("it"):
			copy = "Nessun salvataggio\nSalva dal menu Pausa."
		else:
			copy = "存档：尚未创建\n开始后可在暂停菜单保存。"
	if _b01_title_trial and _continue_status_key == "CONTINUE_STATUS_READY":
		var locale := TranslationServer.get_locale().to_lower()
		if locale.begins_with("en"):
			copy = "Journey saved"
		elif locale.begins_with("it"):
			copy = "Viaggio salvato"
	# Keep multiline CSV translations on one row so Godot imports every key;
	# render their escaped line separator as a real second line in the label.
	continue_status.text = copy.replace("\\n", "\n").replace("\r\n", "\n").replace("\r", "\n")
	if _b01_last_location_label != null:
		var has_location: bool = _continue_status_key == "CONTINUE_STATUS_READY" and continue_button.visible and not continue_button.disabled
		_b01_last_location_label.text = _b01_last_location_copy() if has_location else ""


func _b01_last_location_copy() -> String:
	var locale := TranslationServer.get_locale().to_lower()
	var prefix := "Last location · "
	if locale.begins_with("zh"):
		prefix = "上次地点 · "
	elif locale.begins_with("it"):
		prefix = "Ultimo luogo · "
	var route_name := _saved_route_display_name(_preview_level_path)
	if route_name.is_empty():
		route_name = "…"
	return prefix + route_name


func _continue_block_reason(candidate: Resource) -> String:
	var saved_game := candidate as SaveFileManager
	if saved_game == null:
		return "CONTINUE_ERROR_UNREADABLE"
	if saved_game.game_data == null:
		return "CONTINUE_ERROR_MISSING_JOURNEY"
	var level_path := str(saved_game.game_data.level).strip_edges()
	if level_path.is_empty() or not level_path.begins_with("res://") or not ResourceLoader.exists(level_path):
		return "CONTINUE_ERROR_MAP_UNAVAILABLE"
	if ResourceLoader.load(level_path) is not PackedScene:
		return "CONTINUE_ERROR_MAP_UNSTARTABLE"
	var player: DataPlayer = saved_game.player_data.get(1)
	if player == null or player.max_hp <= 0 or player.hp < 0 or player.hp > player.max_hp:
		return "CONTINUE_ERROR_PLAYER_INVALID"
	return ""

func _on_new_game_button_up() -> void:
	if SaveFileManager.save_file_exists():
		if _b01_title_trial:
			_popup_b01_overwrite_confirmation()
			return
		var viewport_size := get_viewport_rect().size
		var root_window_size := Vector2(get_tree().root.size)
		# Native dialog Windows use the OS window size while this project may render
		# into a smaller logical viewport. Convert the safe logical bounds to the
		# Window clamp ratio and give the wrapped body enough width to fit vertically.
		var logical_to_window := minf(viewport_size.x / maxf(root_window_size.x, 1.0),
			viewport_size.y / maxf(root_window_size.y, 1.0))
		var fallback_ratio := clampf(logical_to_window * 0.95, 0.1, 0.75)
		var min_dialog_width := mini(560, maxi(1, floori(viewport_size.x - 32.0)))
		new_game_confirmation.wrap_controls = true
		new_game_confirmation.min_size = Vector2i(min_dialog_width, 0)
		# AcceptDialog can retain the taller size it measured before the body wrapped.
		# Recompute from the wrapped contents before applying the viewport clamp.
		new_game_confirmation.reset_size()
		new_game_confirmation.popup_centered_clamped(Vector2i.ZERO, fallback_ratio)
		new_game_confirmation.get_cancel_button().grab_focus()
		return
	_start_new_game()


func _popup_b01_overwrite_confirmation() -> void:
	var root_window := get_tree().root as Window
	var viewport_size := get_viewport_rect().size
	var target_physical_size := Vector2(588.0, 310.0 if _ui_text_scale > 1.0 else 278.0)
	# The signed dimensions are physical pixels at a 1024x576 output. Window
	# children use the stretched viewport's logical coordinates (640x360 here),
	# so derive the target from viewport size rather than Window.size.
	var viewport_scale := Vector2(viewport_size.x / 640.0, viewport_size.y / 360.0)
	var target_logical_size := Vector2(
		target_physical_size.x * (640.0 / 1024.0) * viewport_scale.x,
		target_physical_size.y * (360.0 / 576.0) * viewport_scale.y)
	var target_size := Vector2i(roundi(target_logical_size.x), roundi(target_logical_size.y))
	var safe_size := Vector2i(maxi(1, mini(target_size.x, floori(viewport_size.x) - 32)),
		maxi(1, mini(target_size.y, floori(viewport_size.y) - 32)))
	var body_label := new_game_confirmation.get_label()
	var panel_style := _new_game_confirmation_theme.get_stylebox("panel", "AcceptDialog")
	var panel_minimum := panel_style.get_minimum_size() if panel_style != null else Vector2.ZERO
	var body_width := maxf(1.0, float(safe_size.x) - panel_minimum.x)
	# AcceptDialog's autowrapped label has no measured width before its first
	# popup. Window.wrap_controls then treats that unwrapped minimum as mandatory
	# and grows to popup_centered_clamped's fallback maximum. Seed the label with
	# the signed content width before asking the native dialog to size itself.
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_label.custom_minimum_size = Vector2(body_width, 0.0)
	body_label.size = Vector2(body_width, maxf(body_label.size.y, 1.0))
	body_label.update_minimum_size()
	var ok_button := new_game_confirmation.get_ok_button()
	var cancel_button := new_game_confirmation.get_cancel_button()
	var button_row := ok_button.get_parent() as Container
	if button_row != null:
		button_row.move_child(cancel_button, 0)
		button_row.move_child(ok_button, button_row.get_child_count() - 1)
	new_game_confirmation.wrap_controls = true
	new_game_confirmation.min_size = safe_size
	new_game_confirmation.max_size = safe_size
	new_game_confirmation.child_controls_changed()
	new_game_confirmation.reset_size()
	new_game_confirmation.size = safe_size
	new_game_confirmation.popup_centered_clamped(safe_size, 0.95)
	cancel_button.grab_focus()

func _start_new_game() -> void:
	DataManager.reset_file_data()
	var opening_level: String = str(start_level)
	# Content routing and provisional art are independent. Old saves keep their
	# recorded scene; legacy technical suites can explicitly select the old route.
	if start_level == "res://scenes/levels/frm_han_village.tscn" \
			and (not OS.is_debug_build() or OS.get_environment("GV001_OPENING_FLOW") != "legacy"):
		opening_level = "res://scenes/levels/frm_opening_home.tscn"
	if start_scene != null:
		opening_level = start_scene.resource_path
	SceneManager.swap_scenes(opening_level, get_tree().root, self, Const.TRANSITION.FADE_TO_WHITE)

func _on_continue_button_up() -> void:
	if not SaveFileManager.save_file_exists():
		_check_continue()
		return
	var reason := _continue_block_reason(SaveFileManager.load_save_file())
	if not reason.is_empty():
		continue_button.disabled = true
		_set_continue_status(reason)
		return
	DataManager.load_file_data()
	var save_owner: SaveFileManager = DataManager.get_file_data() as SaveFileManager
	var loaded_reason := _continue_block_reason(save_owner)
	if not loaded_reason.is_empty():
		continue_button.disabled = true
		_set_continue_status(loaded_reason)
		return
	var level_to_load: String = str(save_owner.game_data.level)
	SceneManager.swap_scenes(level_to_load, get_tree().root, self, Const.TRANSITION.FADE_TO_WHITE)

func _on_settings_button_up() -> void:
	Globals.open_settings_menu()

func _on_quit_button_up() -> void:
	get_tree().quit()
