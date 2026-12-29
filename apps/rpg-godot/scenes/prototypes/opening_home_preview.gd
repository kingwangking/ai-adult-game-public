extends Node2D
## PROTO_NON_CANON: spatial B1 home-entry and departure handoff study.
## Reuses PlayerEntity and the existing NPSStage preview; no Host/Canon/Save outcome.

signal departure_requested

const PLAYER_SCENE := preload("res://entities/player/player.tscn")
const DEPARTURE_STAGE_SCENE := preload("res://scenes/prototypes/opening_departure_preview.tscn")
const PRIVATE_ART_TRIAL_LOADER := preload("res://scripts/frm/reuse/frm_private_art_trial_loader.gd")
const ISOLATED_SAVE_PATH := "user://opening-home-preview/save.tres"
const YARD_ART_FILE := "GCH-OPEN-01-B1-yard-house-candidate-a-ART-PROVISIONAL.png"
const YARD_ART_SHA256 := "a46811a057884c8b01035f9672a98e4d36537104dc9162506a1be2e7c27e53fe"
const YARD_ART_SIZE := Vector2i(1672, 941)
const PLAYER_ART_FILE := "GCH-OPEN-01-B1-01-HANLI-AGE10-rear-idle-candidate-a-ART-PROVISIONAL.png"
const PLAYER_ART_SHA256 := "ce656ca3e9f3182170b832f363a58ac89d7c2702909acf90ec21b553ada662b6"
const PLAYER_ART_SIZE := Vector2i(1024, 1536)
const PLAYER_ART_ALPHA_BOUNDS := Rect2i(233, 149, 567, 1110)
const PLAYER_ART_FOOT_PIVOT := Vector2(516, 1257)
const PLAYER_ART_VISIBLE_HEIGHT := 30.0
const LOGICAL_VIEWPORT_SIZE := Vector2(640, 360)

const PLAYER_START := Vector2(196, 270)
const WOODPILE_CENTER := Vector2(220, 61)
const FRONT_DOOR_CENTER := Vector2(362, 144)
const FRONT_DOOR_OUTSIDE := Vector2(362, 169)
const HOUSE_LEFT := 258.0
const HOUSE_RIGHT := 472.0
const HOUSE_TOP := 8.0
const HOUSE_FRONT := 153.0
const DOOR_LEFT := 340.0
const DOOR_RIGHT := 384.0

var player: PlayerEntity
var _status: Label
var _objective: Label
var _author_overlay: Label
var _presentation_layer: CanvasLayer
var _departure_stage: NPSStage
var _heading: Label
var _near_woodpile := false
var _near_departure_door := false
var _wood_stacked := false
var _story_started := false
var _story_completed := false
var _departed := false
var _preview_ready := false
var _prior_save_path := ""
var _prior_debug_keys := false
var _yard_art_active := false
var _player_art_active := false


func _ready() -> void:
	if not OS.is_debug_build():
		push_warning("OpeningHomePreview is restricted to a Godot Debug build.")
		queue_free()
		return
	_prior_save_path = SaveFileManager.test_save_file_path
	_prior_debug_keys = Debugger.is_processing_unhandled_key_input()
	SaveFileManager.test_save_file_path = ISOLATED_SAVE_PATH
	Debugger.set_process_unhandled_key_input(false)
	_preview_ready = true
	y_sort_enabled = true
	_build_environment()
	_build_collision()
	_build_interactions()
	_spawn_player()
	_build_hud()
	_refresh_hud()


func _exit_tree() -> void:
	if not _preview_ready:
		return
	# Match the proven private-prototype pattern: restore the exact prior debug
	# save override and global F1 handler state when leaving this scene.
	SaveFileManager.test_save_file_path = _prior_save_path
	if is_instance_valid(Debugger):
		Debugger.set_process_unhandled_key_input(_prior_debug_keys)


func _unhandled_input(event: InputEvent) -> void:
	if player == null or not is_instance_valid(player) or not player.input_enabled:
		return
	if not event.is_action_pressed("interact", false):
		return
	if _near_woodpile and not _wood_stacked and not _story_started:
		get_viewport().set_input_as_handled()
		_wood_stacked = true
		_refresh_hud()
	elif _near_departure_door and _story_completed and not _departed:
		get_viewport().set_input_as_handled()
		_depart()


func _spawn_player() -> void:
	player = PLAYER_SCENE.instantiate() as PlayerEntity
	if player == null:
		push_error("OpeningHomePreview could not instantiate the existing PlayerEntity scene.")
		return
	player.name = "PreviewPlayer"
	player.position = PLAYER_START
	# The prototype is not a Save consumer. In addition to isolating the debug
	# save path, remove it from the normal save group as the adjacent route study does.
	player.remove_from_group("save")
	add_child(player)
	# PlayerEntity.receive_data() runs from its existing _ready(); force the
	# prototype start marker afterward without changing the DataManager object.
	player.global_position = PLAYER_START
	_hide_legacy_sprite_and_add_generic_placeholder()
	if player.health_controller != null and player.health_controller.hp_bar != null:
		player.health_controller.hp_bar.hide()
	# Movement is handled by the existing StateInputMove physics state. Clear the
	# inherited action-listener hooks so this traversal cannot trigger combat actions.
	var action_listener := player.get_node_or_null("StateMachine/move/input_actions") as StateInputListener
	if action_listener != null:
		var no_prototype_actions: Array[InputAction] = []
		action_listener.input_actions = no_prototype_actions


func _hide_legacy_sprite_and_add_generic_placeholder() -> void:
	var legacy_sprite := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if legacy_sprite != null:
		legacy_sprite.hide()
	var placeholder := Node2D.new()
	placeholder.name = "Age10RearIdleArtTrial" if _player_art_active else "UnidentifiedDebugPlaceholder"
	placeholder.position = Vector2(0, -5)
	placeholder.z_index = 2
	player.add_child(placeholder)
	var shadow := Polygon2D.new()
	shadow.name = "DebugGroundShadow"
	shadow.polygon = PackedVector2Array([
		Vector2(-8, 3), Vector2(-5, 0), Vector2(5, 0), Vector2(8, 3), Vector2(5, 6), Vector2(-5, 6)
	])
	shadow.color = Color("35453f", 0.45)
	shadow.z_index = -1
	placeholder.add_child(shadow)
	var player_texture: Texture2D = PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
		"OPENING_ART_TRIAL",
		PLAYER_ART_FILE,
		PLAYER_ART_SHA256,
		PLAYER_ART_SIZE,
		OS.get_environment("OPENING_ART_ROOT")
	)
	if player_texture != null:
		placeholder.name = "Age10RearIdleArtTrial"
		var sprite := Sprite2D.new()
		sprite.name = "HanLiAge10RearIdleProvisional"
		sprite.texture = player_texture
		sprite.centered = false
		var sprite_scale := PLAYER_ART_VISIBLE_HEIGHT / float(PLAYER_ART_ALPHA_BOUNDS.size.y)
		sprite.scale = Vector2.ONE * sprite_scale
		# The generated PNG keeps transparent padding; align its actual shoe pivot
		# to PlayerEntity's position instead of centering the full 1024x1536 canvas.
		sprite.position = -PLAYER_ART_FOOT_PIVOT * sprite_scale - placeholder.position
		placeholder.add_child(sprite)
		_player_art_active = true
		print("OPENING_HOME_PLAYER_ART_TRIAL_ACTIVE sha256=%s size=%s visible_h=%.1f pivot=%s pose=rear_idle animation=none scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % [PLAYER_ART_SHA256, str(PLAYER_ART_SIZE), PLAYER_ART_VISIBLE_HEIGHT, str(PLAYER_ART_FOOT_PIVOT)])
		return
	print("OPENING_HOME_PLAYER_ART_TRIAL_FALLBACK enabled=%s root_set=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % [OS.get_environment("OPENING_ART_TRIAL") == "1", not OS.get_environment("OPENING_ART_ROOT").is_empty()])
	var tunic := Polygon2D.new()
	tunic.name = "GenericUnidentifiedSilhouette"
	tunic.polygon = PackedVector2Array([
		Vector2(-6, -9), Vector2(6, -9), Vector2(8, 3), Vector2(5, 9), Vector2(-5, 9), Vector2(-8, 3)
	])
	tunic.color = Color("596b67")
	placeholder.add_child(tunic)
	var head := Polygon2D.new()
	head.name = "GenericHeadSilhouette"
	head.polygon = PackedVector2Array([
		Vector2(-4, -18), Vector2(0, -21), Vector2(4, -18), Vector2(4, -12), Vector2(0, -10), Vector2(-4, -12)
	])
	head.color = Color("b58b6b")
	placeholder.add_child(head)


func _build_environment() -> void:
	var texture: Texture2D = PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
		"OPENING_ART_TRIAL",
		YARD_ART_FILE,
		YARD_ART_SHA256,
		YARD_ART_SIZE,
		OS.get_environment("OPENING_ART_ROOT")
	)
	if texture != null:
		var background := Sprite2D.new()
		background.name = "ProvisionalYardBackground"
		background.texture = texture
		background.position = LOGICAL_VIEWPORT_SIZE * 0.5
		background.scale = Vector2.ONE * (LOGICAL_VIEWPORT_SIZE.x / float(YARD_ART_SIZE.x))
		background.z_index = -100
		add_child(background)
		_yard_art_active = true
		print("OPENING_HOME_ART_TRIAL_ACTIVE sha256=%s size=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL fallback=coordinate_graybox" % [YARD_ART_SHA256, str(YARD_ART_SIZE)])
		return
	print("OPENING_HOME_ART_TRIAL_FALLBACK enabled=%s root_set=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % [OS.get_environment("OPENING_ART_TRIAL") == "1", not OS.get_environment("OPENING_ART_ROOT").is_empty()])
	_build_graybox_environment()


func _build_graybox_environment() -> void:
	_add_polygon("Ground", Vector2.ZERO, PackedVector2Array([
		Vector2(0, 0), Vector2(640, 0), Vector2(640, 360), Vector2(0, 360)
	]), Color("787d65"), -20)
	_add_polygon("FrontYard", Vector2.ZERO, PackedVector2Array([
		Vector2(28, 186), Vector2(330, 155), Vector2(640, 260), Vector2(640, 360), Vector2(0, 360)
	]), Color("a68d63"), -18)
	_add_polygon("PathToDoor", Vector2.ZERO, PackedVector2Array([
		Vector2(0, 326), Vector2(20, 278), Vector2(322, 151), Vector2(395, 143), Vector2(265, 249), Vector2(112, 360)
	]), Color("c4a274"), -17)
	_add_polygon("RearYard", Vector2.ZERO, PackedVector2Array([
		Vector2(0, 0), Vector2(640, 0), Vector2(640, 28), Vector2(475, 83), Vector2(254, 102), Vector2(0, 112)
	]), Color("59684d"), -18)
	_add_polygon("HouseWall", Vector2(0, 0), PackedVector2Array([
		Vector2(264, 92), Vector2(466, 92), Vector2(466, 151), Vector2(264, 151)
	]), Color("a88763"), -1)
	_add_polygon("FrontRoomFloor", Vector2.ZERO, PackedVector2Array([
		Vector2(275, 58), Vector2(455, 58), Vector2(455, 138), Vector2(275, 138)
	]), Color("b9a17b"), -1)
	_add_polygon("Roof", Vector2.ZERO, PackedVector2Array([
		Vector2(249, 116), Vector2(258, 13), Vector2(278, 4), Vector2(461, 4), Vector2(480, 121), Vector2(463, 132), Vector2(264, 132)
	]), Color("514940"), 3)
	_add_polygon("FrontWallLeft", Vector2.ZERO, PackedVector2Array([
		Vector2(264, 137), Vector2(DOOR_LEFT, 137), Vector2(DOOR_LEFT, 153), Vector2(264, 153)
	]), Color("83664a"), 7)
	_add_polygon("FrontWallRight", Vector2.ZERO, PackedVector2Array([
		Vector2(DOOR_RIGHT, 137), Vector2(466, 137), Vector2(466, 153), Vector2(DOOR_RIGHT, 153)
	]), Color("83664a"), 7)
	_add_polygon("OpenDoorFrame", Vector2.ZERO, PackedVector2Array([
		Vector2(DOOR_LEFT, 137), Vector2(DOOR_RIGHT, 137), Vector2(DOOR_RIGHT, 141), Vector2(DOOR_LEFT, 141)
	]), Color("4c4036"), 8)
	_add_polygon("WoodBundle", Vector2.ZERO, PackedVector2Array([
		Vector2(194, 48), Vector2(244, 44), Vector2(252, 73), Vector2(199, 78)
	]), Color("694a35"), -2)
	_add_polygon("WoodBundleHighlight", Vector2.ZERO, PackedVector2Array([
		Vector2(197, 50), Vector2(242, 47), Vector2(246, 54), Vector2(198, 59)
	]), Color("ad8156"), -1)
	_add_rock(Vector2(84, 221), 0.85)
	_add_rock(Vector2(565, 247), 0.9)


func _build_collision() -> void:
	# Collision follows the actual illustration. Close the house footprint but
	# leave the visible south doorway (x=340..384) open for the presentation trigger.
	_add_solid(Rect2(HOUSE_LEFT, HOUSE_TOP, HOUSE_RIGHT - HOUSE_LEFT, 10), "BackWallCollision")
	_add_solid(Rect2(HOUSE_LEFT - 8, HOUSE_TOP + 10, 14, HOUSE_FRONT - HOUSE_TOP - 10), "LeftWallCollision")
	_add_solid(Rect2(HOUSE_RIGHT - 6, HOUSE_TOP + 10, 14, HOUSE_FRONT - HOUSE_TOP - 10), "RightWallCollision")
	_add_solid(Rect2(HOUSE_LEFT, HOUSE_FRONT - 14, DOOR_LEFT - HOUSE_LEFT, 16), "FrontWallLeftCollision")
	_add_solid(Rect2(DOOR_RIGHT, HOUSE_FRONT - 14, HOUSE_RIGHT - DOOR_RIGHT, 16), "FrontWallRightCollision")
	_add_solid(Rect2(191, 42, 62, 42), "FirewoodCollision")
	_add_solid(Rect2(0, -10, 640, 20), "NorthBoundary")
	_add_solid(Rect2(0, 360, 640, 20), "SouthBoundary")
	_add_solid(Rect2(-10, 0, 20, 360), "WestBoundary")
	_add_solid(Rect2(640, 0, 20, 360), "EastBoundary")


func _build_interactions() -> void:
	var wood_area := _area("WoodPileInteraction", WOODPILE_CENTER, Vector2(82, 70))
	wood_area.body_entered.connect(_on_woodpile_entered)
	wood_area.body_exited.connect(_on_woodpile_exited)
	var room_area := _area("FrontRoomEntry", Vector2(FRONT_DOOR_CENTER.x, HOUSE_FRONT - 10), Vector2(DOOR_RIGHT - DOOR_LEFT, 38))
	room_area.body_entered.connect(_on_front_room_entered)
	var departure_area := _area("DepartureInteraction", Vector2(FRONT_DOOR_CENTER.x, FRONT_DOOR_OUTSIDE.y + 4), Vector2(96, 48))
	departure_area.body_entered.connect(_on_departure_area_entered)
	departure_area.body_exited.connect(_on_departure_area_exited)


func _build_hud() -> void:
	_presentation_layer = CanvasLayer.new()
	_presentation_layer.name = "PreviewPresentationLayer"
	_presentation_layer.layer = 30
	add_child(_presentation_layer)
	var panel := PanelContainer.new()
	panel.name = "PreviewStatusPanel"
	panel.position = Vector2(14, 12)
	panel.size = Vector2(174, 82)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("202a27e8")
	style.border_color = Color("c6b38b")
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	panel.add_theme_stylebox_override("panel", style)
	_presentation_layer.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 3)
	panel.add_child(stack)
	_heading = Label.new()
	_heading.text = "家门前"
	_heading.add_theme_color_override("font_color", Color("f4eddb"))
	_heading.add_theme_font_size_override("font_size", 14)
	stack.add_child(_heading)
	_objective = Label.new()
	_objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_objective.custom_minimum_size = Vector2(156, 42)
	_objective.add_theme_color_override("font_color", Color("e4d9bd"))
	_objective.add_theme_font_size_override("font_size", 12)
	stack.add_child(_objective)
	_author_overlay = Label.new()
	_author_overlay.name = "AuthorOnlyArtNotice"
	_author_overlay.position = Vector2(496, 8)
	_author_overlay.size = Vector2(132, 20)
	_author_overlay.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_author_overlay.add_theme_color_override("font_color", Color("f4eddb"))
	_author_overlay.add_theme_color_override("font_outline_color", Color("252722"))
	_author_overlay.add_theme_constant_override("outline_size", 2)
	_author_overlay.add_theme_font_size_override("font_size", 8)
	_author_overlay.text = _author_notice_text()
	_presentation_layer.add_child(_author_overlay)
	_status = Label.new()
	_status.position = Vector2(14, 320)
	_status.size = Vector2(612, 28)
	_status.add_theme_color_override("font_color", Color("fff3d4"))
	_status.add_theme_font_size_override("font_size", 13)
	_status.add_theme_color_override("font_outline_color", Color("312b25"))
	_status.add_theme_constant_override("outline_size", 3)
	_presentation_layer.add_child(_status)


func _author_notice_text() -> String:
	if _player_art_active:
		return "仅内部 · 背向静帧"
	if _yard_art_active:
		return "仅内部 · 场景候选"
	return "开发预览 · 灰盒"


func _add_solid(rect: Rect2, node_name: String) -> void:
	var body := StaticBody2D.new()
	body.name = node_name
	body.position = rect.position + rect.size * 0.5
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)


func _area(node_name: String, center: Vector2, dimensions: Vector2) -> Area2D:
	var area := Area2D.new()
	area.name = node_name
	area.position = center
	area.collision_layer = 0
	area.collision_mask = 2
	area.monitoring = true
	area.monitorable = false
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = dimensions
	shape_node.shape = shape
	area.add_child(shape_node)
	add_child(area)
	return area


func _add_polygon(node_name: String, at: Vector2, points: PackedVector2Array, tint: Color, depth: int) -> Polygon2D:
	var polygon := Polygon2D.new()
	polygon.name = node_name
	polygon.position = at
	polygon.polygon = points
	polygon.color = tint
	polygon.z_index = depth
	add_child(polygon)
	return polygon


func _add_tree_cluster(at: Vector2, scale: float) -> void:
	var canopy := Polygon2D.new()
	canopy.name = "TreeCanopy"
	canopy.position = at
	canopy.polygon = PackedVector2Array([
		Vector2(0, -23), Vector2(18, -10), Vector2(15, 6), Vector2(5, 14), Vector2(-12, 11), Vector2(-20, -3)
	])
	canopy.scale = Vector2.ONE * scale
	canopy.color = Color("65775b")
	canopy.z_index = -3
	add_child(canopy)
	var trunk := Polygon2D.new()
	trunk.name = "TreeTrunk"
	trunk.position = at + Vector2(0, 9 * scale)
	trunk.polygon = PackedVector2Array([Vector2(-3, -1), Vector2(3, -1), Vector2(4, 14), Vector2(-4, 14)])
	trunk.color = Color("74573d")
	trunk.z_index = -4
	add_child(trunk)


func _add_rock(at: Vector2, scale: float) -> void:
	var rock := Polygon2D.new()
	rock.name = "YardStone"
	rock.position = at
	rock.scale = Vector2.ONE * scale
	rock.polygon = PackedVector2Array([
		Vector2(-14, 5), Vector2(-8, -6), Vector2(2, -10), Vector2(14, -2), Vector2(12, 7), Vector2(-2, 10)
	])
	rock.color = Color("8f9077")
	rock.z_index = -2
	add_child(rock)


func _on_woodpile_entered(body: Node2D) -> void:
	if body == player and not _wood_stacked:
		_near_woodpile = true
		_refresh_hud()


func _on_woodpile_exited(body: Node2D) -> void:
	if body == player:
		_near_woodpile = false
		_refresh_hud()


func _on_front_room_entered(body: Node2D) -> void:
	if body == player and not _story_started:
		_start_departure_preview()


func _on_departure_area_entered(body: Node2D) -> void:
	if body == player:
		_near_departure_door = true
		_refresh_hud()


func _on_departure_area_exited(body: Node2D) -> void:
	if body == player:
		_near_departure_door = false
		_refresh_hud()


func _start_departure_preview() -> void:
	if _story_started or _departed or player == null:
		return
	_story_started = true
	player.stop()
	player.input_enabled = false
	var instance := DEPARTURE_STAGE_SCENE.instantiate()
	_departure_stage = instance as NPSStage
	if _departure_stage == null:
		instance.queue_free()
		player.input_enabled = true
		_status.text = "离别演出暂不可用；可重新进入前屋重试。"
		_story_started = false
		return
	_departure_stage.name = "OpeningDeparturePreviewStage"
	_departure_stage.presentation_finished.connect(_on_departure_preview_finished)
	_presentation_layer.add_child(_departure_stage)
	_refresh_hud()


func _on_departure_preview_finished(outcome: String, _token: String) -> void:
	if outcome not in ["completed", "skipped"]:
		if player != null and is_instance_valid(player):
			player.global_position = FRONT_DOOR_OUTSIDE
			player.stop()
			player.input_enabled = true
		_story_started = false
		if is_instance_valid(_departure_stage):
			_departure_stage.queue_free()
		_departure_stage = null
		_status.text = "演出未完成，已恢复门外控制；可再次进入前屋。"
		_refresh_hud()
		return
	_story_completed = true
	if player != null and is_instance_valid(player):
		player.global_position = FRONT_DOOR_OUTSIDE
		player.stop()
		player.input_enabled = true
	if is_instance_valid(_departure_stage):
		_departure_stage.queue_free()
	_departure_stage = null
	# The existing presentation explicitly contains the one-month-plus time jump.
	# This graybox returns control only after that beat; it does not simulate a
	# persistent calendar or settle any Host story state.
	_refresh_hud()


func _depart() -> void:
	_departed = true
	departure_requested.emit()
	_refresh_hud()


func _refresh_hud() -> void:
	if _objective == null or _status == null:
		return
	if _departed:
		_objective.text = "下一段旅程尚未接入。"
		_status.text = "预览到此结束 · 尚未切换地图"
	elif _story_completed:
		_objective.text = "向父母道别，随三叔出发。"
		_status.text = "门外按 E 出发 · 方向键 / 手柄移动"
	elif _story_started:
		_objective.text = "与父母道别，听三叔说明出发安排。"
		_status.text = "演出中 · 可暂停、跳过或继续"
	elif _near_woodpile and not _wood_stacked:
		_objective.text = "按 E 放柴；也可直接进屋。"
		_status.text = "按 E 放柴 · 方向键 / 手柄移动"
	elif _wood_stacked:
		_objective.text = "柴已放好，进屋向父母道别。"
		_status.text = "走到敞开的门前"
	else:
		_objective.text = "可选：先放柴，再进屋。"
		_status.text = "方向键 / 手柄移动 · 走到门前"
	if _author_overlay != null:
		_author_overlay.visible = not _story_started or _story_completed
