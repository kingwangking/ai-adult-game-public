extends "res://scripts/frm/frm_world_level.gd"
## CH0002–CH0003 opening town consumer composed from the existing Qingniu scene.
## It keeps the existing map, collision, NPC interactions, Save nodes, and Transfer.

const QIXUAN_CLIMB_SCENE := "res://scenes/levels/frm_qixuan_climb_trial.tscn"
const RETIRED_U4_ROUTE_ID := "u4_return_to_village"
const OPENING_TOWN_NAVIGATION_SCRIPT := preload("res://scripts/frm/frm_opening_town_navigation.gd")
var DEFAULT_MAP_SPACE: FRMOpeningMapSpace = load("res://resources/maps/frm/frm_opening_town_space.tres")
const TOWN_HANLI_ART_NODE_NAME := "OpeningTownHanLiStaticArt"

@export var map_space: FRMOpeningMapSpace = DEFAULT_MAP_SPACE

var _town_hud_layer: CanvasLayer
var _town_objective_label: Label
var _town_prompt_label: Label
var _town_message_panel: PanelContainer
var _town_message_label: Label
var _town_art_player: PlayerEntity
var _town_art_original_sprite: AnimatedSprite2D
var _town_art_sprite: AnimatedSprite2D
var _town_art_active_binding: FRMArtFrames
var _town_art_original_sprite_visible := true


func _ready() -> void:
	process_priority = 100
	super._ready()
	if is_in_group("frm_invalid_world"):
		return
	if FRMArtSurface.mount_presentation($Layers, _resolved_map_space().presentation_scene) != null:
		map_art.visible = false
	if not Globals.destination_found.is_connected(_on_town_destination_found):
		Globals.destination_found.connect(_on_town_destination_found)
	_hide_legacy_town_overlays()
	_build_opening_town_hud()
	_refresh_opening_town_hud()
	if not Globals.player_added_to_scene.is_connected(_on_town_player_added):
		Globals.player_added_to_scene.connect(_on_town_player_added)
	call_deferred("_try_install_town_hanli_art", Globals.get_player(1) as PlayerEntity)


func _exit_tree() -> void:
	if Globals.player_added_to_scene.is_connected(_on_town_player_added):
		Globals.player_added_to_scene.disconnect(_on_town_player_added)
	_restore_town_hanli_art()
	if Globals.destination_found.is_connected(_on_town_destination_found):
		Globals.destination_found.disconnect(_on_town_destination_found)
	super._exit_tree()


func _process(delta: float) -> void:
	super._process(delta)
	_hide_legacy_town_overlays()
	_refresh_opening_town_hud()
	if is_instance_valid(_town_message_panel):
		_town_message_panel.visible = message_time > 0.0


func _refresh_hud() -> void:
	super._refresh_hud()
	_refresh_opening_town_hud()


func _show_message(copy: String) -> void:
	super._show_message(copy)
	if is_instance_valid(_town_message_label):
		_town_message_label.text = copy
		_town_message_panel.visible = message_time > 0.0


func _on_town_destination_found(destination_path: String) -> void:
	var arrival := get_node_or_null("Transfers/QingniuFromVillage") as Node2D
	if arrival == null or NodePath(destination_path) != arrival.get_path():
		return
	_show_message("三日后，抵达青牛镇。")


func _on_town_player_added(player: PlayerEntity) -> void:
	if player != null and player.player_id == 1:
		_try_install_town_hanli_art.call_deferred(player)


func _try_install_town_hanli_art(player: PlayerEntity) -> void:
	if not OS.is_debug_build() or OS.get_environment("OPENING_ART_TRIAL") != "1":
		return
	if map_id != "frm_map_qingniu_town" or player == null or player.player_id != 1:
		return
	if not player.is_inside_tree():
		await get_tree().process_frame
	if not is_instance_valid(player) or not player.is_inside_tree():
		return
	var campaign_state := get_node_or_null("FRMCampaignState") as FRMCampaignState
	if campaign_state == null or campaign_state.chapter_id != "frm_opening":
		return
	if player == _town_art_player and is_instance_valid(_town_art_sprite):
		return
	if _town_art_player != null:
		_restore_town_hanli_art()

	var binding := _town_art_binding()
	var candidate_frames := binding.load_enabled_frames() if binding != null else null
	var fit := _actor_art_fit()
	var frame_size: Vector2 = fit.get("source_size", Vector2.ZERO)
	var foot_pivot: Vector2 = fit.get("foot_pivot", Vector2.ZERO)
	var display_height := float(fit.get("display_height", 0.0))
	if candidate_frames == null or binding.frame_size != Vector2i(frame_size) or binding.direction_animations.size() != 4:
		print("FRM_OPENING_TOWN_HANLI_ART_FALLBACK reason=invalid_sprite_frames fallback=shared_player")
		return
	var base_sprite := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if base_sprite == null or base_sprite.sprite_frames == null:
		print("FRM_OPENING_TOWN_HANLI_ART_FALLBACK reason=shared_sprite_missing fallback=shared_player")
		return

	var static_sprite := AnimatedSprite2D.new()
	static_sprite.name = TOWN_HANLI_ART_NODE_NAME
	static_sprite.sprite_frames = candidate_frames
	static_sprite.centered = true
	static_sprite.offset = Vector2(
		-(foot_pivot.x - frame_size.x * 0.5),
		-(foot_pivot.y - frame_size.y * 0.5)
	)
	var display_scale := display_height / frame_size.y
	static_sprite.scale = Vector2.ONE * display_scale
	static_sprite.z_index = base_sprite.z_index
	static_sprite.texture_filter = base_sprite.texture_filter
	player.add_child(static_sprite)
	if not is_instance_valid(static_sprite) or not static_sprite.is_inside_tree():
		static_sprite.queue_free()
		return

	_town_art_player = player
	_town_art_original_sprite = base_sprite
	_town_art_original_sprite_visible = base_sprite.visible
	_town_art_sprite = static_sprite
	_town_art_active_binding = binding
	base_sprite.visible = false
	if not player.direction_changed.is_connected(_on_town_hanli_direction_changed):
		player.direction_changed.connect(_on_town_hanli_direction_changed)
	_update_town_hanli_art_direction(player.facing)
	print("FRM_OPENING_TOWN_HANLI_ART_TRIAL_ACTIVE sha256=%s scale=%.5f foot_baseline=%.1f scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL map=%s" % [
		binding.source.sha256, display_scale, foot_pivot.y, map_id
	])


func _town_hanli_candidate_sha_matches(path: String, expected_sha256: String) -> bool:
	# Kept for the retained diagnostic consumer; production uses the typed input.
	return FRMArtSource.sha_matches(path, expected_sha256)


func _town_art_binding() -> FRMArtFrames:
	return _resolved_map_space().actor_frames.get(&"hanli", DEFAULT_MAP_SPACE.actor_frames[&"hanli"])


func _update_town_hanli_art_direction(direction: Vector2) -> void:
	if not is_instance_valid(_town_art_sprite):
		return
	var binding := _town_art_active_binding
	var facing := FRMArtFrames.direction_key(direction)
	var animation_name: StringName = binding.direction_animations.get(facing, binding.default_animation)
	_town_art_sprite.flip_h = facing in binding.mirrored_directions
	if _town_art_sprite.animation != animation_name:
		_town_art_sprite.play(animation_name)
	else:
		_town_art_sprite.frame = 0


func _restore_town_hanli_art() -> void:
	if is_instance_valid(_town_art_player) and _town_art_player.direction_changed.is_connected(_on_town_hanli_direction_changed):
		_town_art_player.direction_changed.disconnect(_on_town_hanli_direction_changed)
	if is_instance_valid(_town_art_original_sprite):
		_town_art_original_sprite.visible = _town_art_original_sprite_visible
	if is_instance_valid(_town_art_sprite):
		_town_art_sprite.queue_free()
	_town_art_player = null
	_town_art_original_sprite = null
	_town_art_sprite = null
	_town_art_active_binding = null


func _on_town_hanli_direction_changed(direction: Vector2) -> void:
	_update_town_hanli_art_direction(direction)


func _build_town() -> void:
	super._build_town()
	source_chapters = "BOOK-FRM CH0002–CH0003 · 青牛镇至七玄门途中"
	_apply_opening_map_space()
	_build_opening_town_collision()
	_remove_target(RETIRED_U4_ROUTE_ID)
	_remove_town_child("Route_u4_return_to_village")

	var escort_route := transfers.get_node_or_null("Route_escort_to_trial") as Transfer
	if escort_route == null:
		push_error("Opening town is missing the existing Qixuan escort Transfer")
		return
	escort_route.level_path = QIXUAN_CLIMB_SCENE


func _resolved_map_space() -> FRMOpeningMapSpace:
	if _map_space_is_usable(map_space):
		return map_space
	push_warning("Opening town map-space reference is missing or mismatched; using the valid authored default.")
	return DEFAULT_MAP_SPACE


func _map_space_is_usable(space: FRMOpeningMapSpace) -> bool:
	if space == null or space.map_id != &"frm_map_qingniu_town" \
		or space.world_bounds != FRMWorldGeometry.PLAYABLE_BOUNDS:
		return false
	for anchor_id: StringName in [
		&"player_entry", &"route_arrival", &"third_uncle_town", &"wang_hufa", &"escort_exit"
	]:
		if not space.anchors.has(anchor_id) or not space.anchors[anchor_id].is_finite() \
			or not space.world_bounds.has_point(space.anchors[anchor_id]):
			return false
	for collider_id: StringName in space.collision_rects:
		if not _is_opening_town_collision_name(collider_id):
			return false
		var rect: Rect2 = space.collision_rects[collider_id]
		if not rect.position.is_finite() or not rect.size.is_finite() \
			or rect.size.x <= 0.0 or rect.size.y <= 0.0 or not space.world_bounds.encloses(rect):
			return false
	for collider_id: StringName in [
		&"OpeningTownCourtNorthWall", &"OpeningTownCourtWestWall", &"OpeningTownCourtEastWall",
		&"OpeningTownCourtSouthWestWall", &"OpeningTownCourtSouthEastWall",
		&"OpeningTownWestHouseA", &"OpeningTownWestHouseB", &"OpeningTownWestHouseC",
		&"OpeningTownEastHouseA", &"OpeningTownEastHouseB",
		&"OpeningTownSouthShopA", &"OpeningTownSouthShopB", &"OpeningTownSouthShopC",
		&"OpeningTownSouthShopD", &"OpeningTownSouthShopE", &"OpeningTownSouthShopF"
	]:
		if not space.collision_rects.has(collider_id):
			return false
	for collider_id: StringName in space.collision_polygons:
		if not _is_opening_town_collision_name(collider_id) or space.collision_rects.has(collider_id):
			return false
	if not space.collision_polygons.has(&"OpeningTownInnRoof"):
		return false
	for collider_id: StringName in space.collision_polygons:
		var polygon: PackedVector2Array = space.collision_polygons[collider_id]
		if polygon.size() < 3:
			return false
		for point: Vector2 in polygon:
			if not point.is_finite() or not space.world_bounds.has_point(point):
				return false
		var triangles := Geometry2D.triangulate_polygon(polygon)
		if triangles.size() < 3 or triangles.size() % 3 != 0:
			return false
		var twice_area := 0.0
		for point_index in range(polygon.size()):
			twice_area += polygon[point_index].cross(polygon[(point_index + 1) % polygon.size()])
		if absf(twice_area) <= 0.001 or _opening_town_polygon_self_intersects(polygon):
			return false
	for anchor_id: StringName in [
		&"player_entry", &"route_arrival", &"third_uncle_town", &"wang_hufa", &"escort_exit"
	]:
		var anchor_position: Vector2 = space.anchors[anchor_id]
		for rect: Rect2 in space.collision_rects.values():
			if rect.has_point(anchor_position):
				return false
		for polygon: PackedVector2Array in space.collision_polygons.values():
			if Geometry2D.is_point_in_polygon(anchor_position, polygon):
				return false
	var fit: Dictionary = space.actor_fit(&"hanli")
	var source_size_value: Variant = fit.get("source_size")
	var foot_pivot_value: Variant = fit.get("foot_pivot")
	var display_height_value: Variant = fit.get("display_height")
	if typeof(source_size_value) != TYPE_VECTOR2 or typeof(foot_pivot_value) != TYPE_VECTOR2 \
		or typeof(display_height_value) not in [TYPE_FLOAT, TYPE_INT]:
		return false
	var source_size: Vector2 = source_size_value
	var foot_pivot: Vector2 = foot_pivot_value
	var display_height := float(display_height_value)
	return source_size.x > 0.0 and source_size.y > 0.0 \
		and source_size.is_finite() and foot_pivot.is_finite() and is_finite(display_height) \
		and foot_pivot.x >= 0.0 and foot_pivot.x <= source_size.x \
		and foot_pivot.y >= 0.0 and foot_pivot.y <= source_size.y \
		and display_height > 0.0


func _is_opening_town_collision_name(collider_id: StringName) -> bool:
	var name := String(collider_id)
	const PREFIX := "OpeningTown"
	if not name.begins_with(PREFIX) or name.length() <= PREFIX.length():
		return false
	for index in range(name.length()):
		var code := name.unicode_at(index)
		if not ((code >= 48 and code <= 57) or (code >= 65 and code <= 90) \
			or (code >= 97 and code <= 122) or code == 95):
			return false
	return true


func _opening_town_polygon_self_intersects(polygon: PackedVector2Array) -> bool:
	for first_index in range(polygon.size()):
		var first_start := polygon[first_index]
		var first_end := polygon[(first_index + 1) % polygon.size()]
		for second_index in range(first_index + 1, polygon.size()):
			if second_index == first_index + 1 \
				or (first_index == 0 and second_index == polygon.size() - 1):
				continue
			var second_start := polygon[second_index]
			var second_end := polygon[(second_index + 1) % polygon.size()]
			if _opening_town_segments_intersect(first_start, first_end, second_start, second_end):
				return true
	return false


func _opening_town_segments_intersect(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> bool:
	const EPSILON := 0.0001
	var ab_c := (b - a).cross(c - a)
	var ab_d := (b - a).cross(d - a)
	var cd_a := (d - c).cross(a - c)
	var cd_b := (d - c).cross(b - c)
	if ((ab_c > EPSILON and ab_d < -EPSILON) or (ab_c < -EPSILON and ab_d > EPSILON)) \
		and ((cd_a > EPSILON and cd_b < -EPSILON) or (cd_a < -EPSILON and cd_b > EPSILON)):
		return true
	return (absf(ab_c) <= EPSILON and _opening_town_point_on_segment(c, a, b)) \
		or (absf(ab_d) <= EPSILON and _opening_town_point_on_segment(d, a, b)) \
		or (absf(cd_a) <= EPSILON and _opening_town_point_on_segment(a, c, d)) \
		or (absf(cd_b) <= EPSILON and _opening_town_point_on_segment(b, c, d))


func _opening_town_point_on_segment(point: Vector2, start: Vector2, end: Vector2) -> bool:
	const EPSILON := 0.0001
	return point.x >= minf(start.x, end.x) - EPSILON and point.x <= maxf(start.x, end.x) + EPSILON \
		and point.y >= minf(start.y, end.y) - EPSILON and point.y <= maxf(start.y, end.y) + EPSILON


func _actor_art_fit() -> Dictionary:
	return _resolved_map_space().actor_fit(&"hanli")


func _apply_opening_map_space() -> void:
	var space := _resolved_map_space()
	_set_opening_town_target_position("third_uncle_town", &"third_uncle_town")
	_set_opening_town_target_position("wang_hufa", &"wang_hufa")
	_set_opening_town_target_position("escort_to_trial", &"escort_exit")
	_set_opening_town_marker_position("QingniuFromVillage", &"player_entry")
	_set_opening_town_marker_position("QingniuFromRoute", &"route_arrival")
	var player_spawn := entities.get_node_or_null("P1") as Node2D
	if player_spawn != null:
		player_spawn.position = space.anchors[&"player_entry"]


func _set_opening_town_target_position(target_id: String, anchor_id: StringName) -> bool:
	var space := _resolved_map_space()
	if not space.anchors.has(anchor_id):
		return false
	var world_position: Vector2 = space.anchors[anchor_id]
	var found := false
	for index in range(targets.size()):
		var target: Dictionary = targets[index]
		if str(target.get("id", "")) != target_id:
			continue
		target["position"] = world_position
		targets[index] = target
		found = true
		break
	var route := transfers.get_node_or_null("Route_%s" % target_id) as Node2D
	if route != null:
		route.position = world_position
	return found


func _set_opening_town_marker_position(marker_name: String, anchor_id: StringName) -> bool:
	var space := _resolved_map_space()
	if not space.anchors.has(anchor_id):
		return false
	var marker := transfers.get_node_or_null(marker_name) as Node2D
	if marker != null:
		marker.position = space.anchors[anchor_id]
		return true
	return false


func _build_opening_town_collision() -> void:
	var space := _resolved_map_space()
	# Sweep all bodies owned by this consumer, including keys removed from a replacement Resource.
	for child in get_children():
		if child is StaticBody2D and child.is_in_group("frm_opening_town_map_space_collision"):
			child.free()
	for collider_id: StringName in space.collision_rects:
		_add_opening_town_collision_rect(String(collider_id), space.collision_rects[collider_id])
	for collider_id: StringName in space.collision_polygons:
		_add_opening_town_collision_polygon(String(collider_id), space.collision_polygons[collider_id])


func _add_opening_town_collision_rect(body_name: String, rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.name = body_name
	body.position = rect.get_center()
	body.collision_layer = 1
	body.collision_mask = 0
	body.add_to_group("frm_opening_town_art_obstacle")
	body.add_to_group("frm_opening_town_map_space_collision")
	var collision := CollisionShape2D.new()
	collision.name = "CollisionShape2D"
	var rectangle := RectangleShape2D.new()
	rectangle.size = rect.size
	collision.shape = rectangle
	body.add_child(collision)
	add_child(body)


func _add_opening_town_collision_polygon(body_name: String, points: PackedVector2Array) -> void:
	var body := StaticBody2D.new()
	body.name = body_name
	body.collision_layer = 1
	body.collision_mask = 0
	body.add_to_group("frm_opening_town_art_obstacle")
	body.add_to_group("frm_opening_town_map_space_collision")
	var collision := CollisionPolygon2D.new()
	collision.name = "CollisionPolygon2D"
	collision.build_mode = CollisionPolygon2D.BUILD_SOLIDS
	collision.polygon = points
	body.add_child(collision)
	add_child(body)


func _mount_exploration_map() -> void:
	var packed := load("res://scenes/levels/frm_exploration_map.tscn") as PackedScene
	if packed == null:
		push_error("FRM exploration map component is missing")
		return
	exploration_map = packed.instantiate() as FRMExplorationMap
	if exploration_map == null:
		push_error("FRM exploration map component has an invalid root")
		return
	# Keep the mature exploration/discovery layer and replace only this scene's
	# map-specific strokes. Other maps still instantiate the original script.
	exploration_map.set_script(OPENING_TOWN_NAVIGATION_SCRIPT)
	exploration_map.name = "FRMExplorationMap"
	add_child(exploration_map)
	exploration_map.discovery_requested.connect(_on_discovery_requested)
	_initialize_exploration_map.call_deferred()


func _hide_legacy_town_overlays() -> void:
	if is_instance_valid(hud_layer):
		hud_layer.hide()
	var player_ui := get_node_or_null("FRMPlayerRpgUi")
	if player_ui == null:
		return
	var interaction_panel := player_ui.find_child("InteractionPanel", true, false) as Control
	if interaction_panel != null:
		interaction_panel.hide()
	var journey_button := player_ui.find_child("ValleyMenuButton", true, false) as Control
	if journey_button != null:
		journey_button.hide()
	var action_bar := player_ui.find_child("ActionBar", true, false) as Control
	if action_bar != null:
		# Keep the existing PlayerRpgUI mounted for Escape and Pause-page Save, but
		# do not stack its oversized inventory/quest/status/help strip over the map.
		action_bar.hide()


func _build_opening_town_hud() -> void:
	_town_hud_layer = CanvasLayer.new()
	_town_hud_layer.name = "OpeningTownHud"
	_town_hud_layer.layer = 20
	add_child(_town_hud_layer)
	var screen := Control.new()
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_town_hud_layer.add_child(screen)
	var viewport_width := maxf(0.0, get_viewport_rect().size.x - 16.0)
	var panel := PanelContainer.new()
	panel.name = "OpeningTownGoalPanel"
	panel.position = Vector2(8.0, 8.0)
	panel.custom_minimum_size = Vector2(minf(242.0, viewport_width), 0.0)
	panel.add_theme_stylebox_override("panel", _panel_style(
		Color(0.035, 0.052, 0.043, 0.9), Color("cbb77f", 0.9)))
	screen.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 2)
	panel.add_child(stack)
	_town_objective_label = _label("", 10, Color("f0eee2"))
	_town_objective_label.name = "OpeningTownObjective"
	_town_objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_town_objective_label.max_lines_visible = 2
	stack.add_child(_town_objective_label)
	_town_prompt_label = _label("", 9, Color("d7ceb6"))
	_town_prompt_label.name = "OpeningTownPrompt"
	_town_prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_town_prompt_label.max_lines_visible = 2
	stack.add_child(_town_prompt_label)
	_town_message_panel = PanelContainer.new()
	_town_message_panel.name = "OpeningTownFeedbackPanel"
	_town_message_panel.position = Vector2(8.0, 68.0)
	_town_message_panel.custom_minimum_size = Vector2(minf(242.0, viewport_width), 0.0)
	_town_message_panel.add_theme_stylebox_override("panel", _panel_style(
		Color(0.035, 0.052, 0.043, 0.92), Color("b89a65", 0.88)))
	_town_message_panel.visible = false
	screen.add_child(_town_message_panel)
	_town_message_label = _label("", 10, Color("f0eee2"))
	_town_message_label.name = "OpeningTownFeedback"
	_town_message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_town_message_label.max_lines_visible = 3
	_town_message_panel.add_child(_town_message_label)


func _refresh_opening_town_hud() -> void:
	if not is_instance_valid(_town_objective_label):
		return
	_town_objective_label.text = _objective_copy()
	var movement := "/".join([
		_input_action_binding("move_up").get_slice(" / ", 0),
		_input_action_binding("move_down").get_slice(" / ", 0),
		_input_action_binding("move_left").get_slice(" / ", 0),
		_input_action_binding("move_right").get_slice(" / ", 0)
	])
	var interaction := current_interaction_action
	if interaction.is_empty():
		interaction = "%s 互动" % _input_action_binding("interact").get_slice(" / ", 0)
	var pause := _input_action_binding("ui_cancel").get_slice(" / ", 0)
	_town_prompt_label.text = "%s 移动 · %s · %s 暂停" % [movement, interaction, pause]


func _remove_target(target_id: String) -> void:
	for index in range(targets.size() - 1, -1, -1):
		if str(targets[index].get("id", "")) == target_id:
			targets.remove_at(index)


func _remove_town_child(child_name: String) -> void:
	var child := transfers.get_node_or_null(child_name)
	if child == null:
		return
	transfers.remove_child(child)
	child.free()


func _target_is_ready(target_id: String) -> bool:
	if target_id == RETIRED_U4_ROUTE_ID:
		return false
	return super._target_is_ready(target_id)


func _route_is_open(gate: String) -> bool:
	if gate == RETIRED_U4_ROUTE_ID:
		return false
	return super._route_is_open(gate)


func _objective_target_id() -> String:
	if campaign == null:
		return ""
	if not campaign.has_flag("frm_qingniu_rest"):
		return "third_uncle_town"
	if not campaign.has_flag("frm_wang_hufa_escort"):
		return "wang_hufa"
	return "escort_to_trial"


func _objective_copy() -> String:
	if campaign == null or not campaign.has_flag("frm_qingniu_rest"):
		return "到客店后院找三叔，在青牛镇安顿。"
	if not campaign.has_flag("frm_wang_hufa_escort"):
		return "与王护法会合，随队前往七玄门。"
	return "随王护法前往七玄门参加入门试路。"


func _target_display_label(target: Dictionary) -> String:
	var target_id := str(target.get("id", ""))
	if target_id == "escort_to_trial":
		return "随王护法前往七玄门"
	if target_id == RETIRED_U4_ROUTE_ID:
		return ""
	return super._target_display_label(target)


func _status_copy() -> String:
	if campaign != null and campaign.chapter_id not in ["frm_opening", "frm_seven_mystic_gate"]:
		return "青牛镇 · 开篇行程"
	return super._status_copy()
