extends Node
## GAMEPLAY_ADAPTATION: the CH0010 foot injury slows traversal until the existing CH0011-12 treatment.
## Reads Host-owned flags only. Movement is transient and is restored when this map leaves.

const INJURY_FLAG := "frm_peak_foot_injury"
const TREATMENT_FLAG := "frm_bottle_sealed_examined"
const INJURED_SPEED_FACTOR := 0.8
const SYNC_INTERVAL := 0.12

var _world: FRMWorldLevel
var _player: PlayerEntity
var _status_panel: PanelContainer
var _status_label: Label
var _base_max_speed := -1.0
var _injury_active := false
var _sync_elapsed := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_world = get_parent() as FRMWorldLevel
	_build_status_indicator()
	set_process(true)
	_sync_injury_state()

func _process(delta: float) -> void:
	_sync_elapsed += delta
	if _sync_elapsed < SYNC_INTERVAL:
		return
	_sync_elapsed = 0.0
	_sync_injury_state()

func _exit_tree() -> void:
	_restore_player_speed()

func is_injury_active() -> bool:
	return _injury_active

func is_status_visible() -> bool:
	return _status_panel != null and _status_panel.visible

func get_status_copy() -> String:
	return _status_label.text if _status_label != null else ""

func _build_status_indicator() -> void:
	var layer := CanvasLayer.new()
	layer.name = "PeakFootInjuryHUD"
	layer.layer = 16
	add_child(layer)
	var screen := Control.new()
	screen.name = "Screen"
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(screen)
	_status_panel = PanelContainer.new()
	_status_panel.name = "InjuryStatus"
	# Compact status under the resource card; leave legend and discovery toast clear.
	_status_panel.position = Vector2(456, 78)
	_status_panel.custom_minimum_size = Vector2(176, 36)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.10, 0.075, 0.07, 0.94)
	panel_style.border_color = Color("c98270")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(4)
	panel_style.set_content_margin_all(7)
	_status_panel.add_theme_stylebox_override("panel", panel_style)
	screen.add_child(_status_panel)
	_status_label = Label.new()
	_status_label.text = "右脚趾伤 · 移速 80%\n神手谷查瓶后治疗"
	_status_label.add_theme_font_size_override("font_size", 10)
	_status_label.add_theme_color_override("font_color", Color("f0d5c9"))
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_panel.add_child(_status_label)
	_status_panel.hide()

func _sync_injury_state() -> void:
	var current_player := Globals.get_player(1) as PlayerEntity
	if current_player != _player:
		_restore_player_speed()
		_status_panel.hide()
		_player = current_player
		_base_max_speed = _player.max_speed if _player != null else -1.0

	if _world == null or not is_instance_valid(_world) or _player == null:
		return
	var campaign := _world.campaign
	if campaign == null or not is_instance_valid(campaign):
		return
	var should_be_injured := campaign.has_flag(INJURY_FLAG) and not campaign.has_flag(TREATMENT_FLAG)
	if should_be_injured == _injury_active:
		return
	if should_be_injured:
		if _base_max_speed <= 0.0:
			_base_max_speed = _player.max_speed
		_player.max_speed = _base_max_speed * INJURED_SPEED_FACTOR
		_injury_active = true
		_status_panel.show()
		_world._show_message("赤水峰碎石擦伤了右脚趾：行走速度降低。回神手谷检查并收起小瓶（E）时，韩立会按已述过程用外伤药处理。")
		return
	_restore_player_speed()
	_injury_active = false
	_status_panel.hide()
	_world._show_message("右脚趾已用外伤药处理，行走恢复正常。")

func _restore_player_speed() -> void:
	if _player != null and is_instance_valid(_player) and _base_max_speed > 0.0:
		_player.max_speed = _base_max_speed
	_base_max_speed = -1.0
	_injury_active = false
