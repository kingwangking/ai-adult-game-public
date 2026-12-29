extends Node2D
## GAMEPLAY_ADAPTATION for the CH0015-21 spectator-to-stream route.
## Reuses the existing exploration discovery and treatment action; all choice UI state is scene-local.

const CLIFF_MAP_ID := "u3_frm_map_caixia_gate_cliff"
const STREAM_SHELF_DISCOVERY := "stream_shelf"
const FIND_LI_TARGET := "find_li_at_stream"
const TREAT_LI_TARGET := "treat_li_at_stream"

var _world: FRMWorldLevel
var _find_li_action: Callable
var _treat_li_action: Callable
var _find_action_installed := false
var _treat_action_installed := false
var _choice_open := false
var _choice_player: PlayerEntity
var _choice_player_input_was_enabled := false
var _choice_layer: CanvasLayer
var _choice_panel: PanelContainer
var _choice_description: Label
var _treat_now_button: Button
var _wait_button: Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_world = get_parent() as FRMWorldLevel
	_build_treatment_choice()
	set_process_input(true)
	call_deferred("_install_route_actions")

func _exit_tree() -> void:
	_close_treatment_choice()
	if _world == null or not is_instance_valid(_world):
		return
	if _find_action_installed:
		var find_target := _world._target_by_id(FIND_LI_TARGET)
		if not find_target.is_empty():
			find_target["action"] = _find_li_action
	if _treat_action_installed:
		var treat_target := _world._target_by_id(TREAT_LI_TARGET)
		if not treat_target.is_empty():
			treat_target["action"] = _treat_li_action

func _input(event: InputEvent) -> void:
	if not _choice_open or not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	var key_code := key_event.physical_keycode
	if key_code == 0:
		key_code = key_event.keycode
	match key_code:
		KEY_1, KEY_KP_1, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			_choose_treatment_now()
			get_viewport().set_input_as_handled()
		KEY_2, KEY_KP_2, KEY_ESCAPE:
			_defer_treatment()
			get_viewport().set_input_as_handled()
		_:
			# Prevent unrelated key actions while the player chooses.
			get_viewport().set_input_as_handled()

func is_treatment_choice_open() -> bool:
	return _choice_open

func _install_route_actions() -> void:
	if _world == null or not is_instance_valid(_world) or _world.map_id != CLIFF_MAP_ID:
		return
	var find_target := _world._target_by_id(FIND_LI_TARGET)
	if not find_target.is_empty():
		_find_li_action = find_target.get("action", Callable()) as Callable
		if _find_li_action.is_valid():
			find_target["action"] = Callable(self, "_handle_find_li")
			_find_action_installed = true
	var treat_target := _world._target_by_id(TREAT_LI_TARGET)
	if not treat_target.is_empty():
		_treat_li_action = treat_target.get("action", Callable()) as Callable
		if _treat_li_action.is_valid():
			treat_target["action"] = Callable(self, "_handle_treat_li")
			_treat_action_installed = true

func _handle_find_li() -> bool:
	if _world == null or not is_instance_valid(_world) or _world.campaign == null:
		return _call_find_li_action()
	if not _world.campaign.has_flag("frm_spectated_li_bout") \
		or _world.campaign.has_flag("frm_li_stream_found"):
		return _call_find_li_action()
	if not _has_stream_shelf_discovery():
		_world._show_message("先沿溪走到「溪边缓坡」并按 E 勘查，再沿岸寻找厉飞雨。")
		return false
	return _call_find_li_action()

func _handle_treat_li() -> bool:
	if not _treatment_is_available():
		return _call_treat_li_action()
	if _choice_open:
		_world._show_message("先选救治或暂缓；重复按 E 不会跳过这一步。")
		return false
	_choice_open = true
	_choice_player = Globals.get_player(1) as PlayerEntity
	_choice_player_input_was_enabled = _choice_player != null and _choice_player.input_enabled
	if _choice_player != null:
		_choice_player.stop()
		_choice_player.input_enabled = false
	_choice_panel.show()
	_treat_now_button.grab_focus()
	_world._show_message("溪边救治：按 1 依照已学针法施救，按 2 暂缓并继续观察。")
	return true

func _has_stream_shelf_discovery() -> bool:
	if _world == null or not is_instance_valid(_world):
		return false
	var discoveries: Array = _world._known_discoveries_for_map(CLIFF_MAP_ID)
	return discoveries.has(STREAM_SHELF_DISCOVERY)

func _treatment_is_available() -> bool:
	if _world == null or not is_instance_valid(_world) or _world.campaign == null:
		return false
	return _world.campaign.has_flag("frm_li_stream_found") \
		and not _world.campaign.has_flag("frm_li_medical_aid")

func _choose_treatment_now() -> void:
	if not _choice_open:
		return
	_close_treatment_choice()
	var accepted := _call_treat_li_action()
	if not accepted and is_instance_valid(_world):
		_world._show_message("Host 未接受救治步骤；章节状态未前进，可重新选择。")

func _defer_treatment() -> void:
	if not _choice_open:
		return
	_close_treatment_choice()
	if is_instance_valid(_world):
		_world._show_message("韩立暂缓施针，继续观察；厉飞雨仍在溪边，随时可以回来选择救治。")

func _close_treatment_choice() -> void:
	_choice_open = false
	if is_instance_valid(_choice_player) and _choice_player_input_was_enabled \
		and _choice_player.health_controller != null \
		and _choice_player.health_controller.hp > 0:
		_choice_player.input_enabled = true
	_choice_player = null
	_choice_player_input_was_enabled = false
	if is_instance_valid(_choice_panel):
		_choice_panel.hide()

func _call_find_li_action() -> bool:
	return bool(_find_li_action.call()) if _find_li_action.is_valid() else false

func _call_treat_li_action() -> bool:
	return bool(_treat_li_action.call()) if _treat_li_action.is_valid() else false

func _build_treatment_choice() -> void:
	_choice_layer = CanvasLayer.new()
	_choice_layer.name = "GateCliffAidChoiceHUD"
	_choice_layer.layer = 21
	add_child(_choice_layer)
	var screen := Control.new()
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_choice_layer.add_child(screen)
	_choice_panel = PanelContainer.new()
	_choice_panel.name = "GateCliffAidChoice"
	_choice_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_choice_panel.offset_left = -190.0
	_choice_panel.offset_top = 118.0
	_choice_panel.offset_right = 190.0
	_choice_panel.offset_bottom = 286.0
	_choice_panel.custom_minimum_size = Vector2(380.0, 168.0)
	_choice_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.045, 0.075, 0.075, 0.96)
	panel_style.border_color = Color("9ec4b8")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(5)
	panel_style.set_content_margin_all(10)
	_choice_panel.add_theme_stylebox_override("panel", panel_style)
	screen.add_child(_choice_panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 5)
	_choice_panel.add_child(layout)
	var title := Label.new()
	title.text = "溪边救治 · 选择下一步"
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", Color("e8f0df"))
	layout.add_child(title)
	_choice_description = Label.new()
	_choice_description.text = "1 / Enter：施救；2 / Esc：暂缓。救醒结果固定，暂缓不改章节。"
	_choice_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_choice_description.add_theme_font_size_override("font_size", 11)
	_choice_description.add_theme_color_override("font_color", Color("c8d8ce"))
	layout.add_child(_choice_description)
	_treat_now_button = Button.new()
	_treat_now_button.name = "TreatLiNow"
	_treat_now_button.text = "1 · 依照已学针法施救"
	_treat_now_button.custom_minimum_size = Vector2(340.0, 34.0)
	_treat_now_button.pressed.connect(_choose_treatment_now)
	layout.add_child(_treat_now_button)
	_wait_button = Button.new()
	_wait_button.name = "ObserveLiLonger"
	_wait_button.text = "2 · 暂缓施针，继续观察"
	_wait_button.custom_minimum_size = Vector2(340.0, 34.0)
	_wait_button.pressed.connect(_defer_treatment)
	layout.add_child(_wait_button)
	_choice_panel.hide()
