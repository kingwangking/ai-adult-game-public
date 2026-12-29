extends FRMWorldLevel
class_name FRMContentMap
## Data-driven internal map consumer. It uses only FRMWorldLevel movement,
## interaction, Save, Host signal and Transfer contracts; it creates no Canon.

const DEFAULT_PROFILE: FRMContentMapProfile = preload("res://resources/maps/production/frm/content_map_a.tres")
const GENERATED_GROUP := "frm_content_map_generated"
const PRESENTATION_ROUTE_REGISTRY_PATH := "res://resources/performances/presentation-routes.tres"

@export var map_profile: FRMContentMapProfile = DEFAULT_PROFILE
var _profile_is_usable := false


func _ready() -> void:
	_profile_is_usable = map_profile_error(map_profile).is_empty()
	if _profile_is_usable:
		map_id = String(map_profile.map_id)
		source_chapters = map_profile.source_scope
		var player_entry := get_node_or_null("Entities/P1") as Node2D
		if player_entry != null:
			player_entry.position = map_profile.anchors[&"player_entry"]
	else:
		# Keep invalid content from falling through to a canonical map builder.
		map_id = ""
		source_chapters = "INVALID CONTENT MAP PROFILE"
	super._ready()
	if not _profile_is_usable:
		call_deferred("_close_invalid_profile_shell")


## Public consumer contract used by the content authoring tool.
func map_profile_error(candidate: FRMContentMapProfile) -> String:
	if candidate == null:
		return "content_map_profile_missing"
	return candidate.validation_error()


## UI replay discovery is limited to declared, catalog-approved event targets.
## The Host bridge still validates event map, route, prerequisite and receipt.
func get_story_replay_event_ids() -> Array[String]:
	var result: Array[String] = []
	if not map_profile_error(map_profile).is_empty():
		return result
	var registry := ResourceLoader.load(PRESENTATION_ROUTE_REGISTRY_PATH) as NPSPresentationRouteRegistry
	if registry == null:
		return result
	for target: Dictionary in map_profile.targets:
		if StringName(target.get("action_id", "")) != &"story_event":
			continue
		var event_id := str(target.get("event_id", ""))
		var route := registry.get_route(event_id)
		if route != null and route.map_id == String(map_profile.map_id) \
			and not NPSApprovedEventCatalog.get_definition(event_id).is_empty() and not result.has(event_id):
			result.append(event_id)
	return result


func _close_invalid_profile_shell() -> void:
	if is_instance_valid(map_art):
		map_art.hide()
	var valley_scenery := get_node_or_null("Layers/FRMShenshouValleyScenery")
	if valley_scenery != null:
		valley_scenery.hide()
	var player := Globals.get_player(1) as PlayerEntity
	if player != null:
		player.stop()
		player.input_enabled = false
	_show_message("内容地图配置无效，已停止该地图；请修复配置后重新进入。")


func _build_map() -> void:
	targets.clear()
	var profile_error := map_profile_error(map_profile)
	if not profile_error.is_empty():
		push_warning("Content map profile rejected: %s" % profile_error)
		return

	_remove_generated_children(transfers)
	map_id = String(map_profile.map_id)
	source_chapters = map_profile.source_scope
	if is_instance_valid(map_art):
		# The product identity is new, while old map art remains an explicit input.
		map_art.map_id = String(map_profile.art_source_map_id)
	_install_profile_collisions()
	_install_presentation()
	_install_arrival_marker()
	for target: Dictionary in map_profile.targets:
		var target_id := str(target.get("id", ""))
		var anchor_id := StringName(target.get("anchor_id", ""))
		_register(target_id, str(target.get("label", "")), map_profile.anchors[anchor_id],
			Color("c1a77c"), Callable(self, "_perform_profile_target").bind(target_id))
	for route: Dictionary in map_profile.routes:
		_install_profile_route(route)
	if map_profile.presentation_scene != null:
		_install_content_markers()
	if is_instance_valid(map_art):
		map_art.set_landmarks(_landmark_data())


func _mount_exploration_map() -> void:
	# The legacy survey network only contains authored canonical maps. This
	# consumer uses profile geometry and must not borrow another map's discoveries.
	return


func _install_presentation() -> void:
	var prior := get_node_or_null("Layers/ContentPresentation")
	if prior != null:
		prior.free()
	var custom := map_profile.presentation_scene != null
	if is_instance_valid(map_art):
		map_art.visible = not custom
	var scenery := get_node_or_null("Layers/FRMShenshouValleyScenery") as CanvasItem
	if scenery != null and custom:
		scenery.hide()
	if custom:
		var presentation := map_profile.presentation_scene.instantiate() as Node2D
		presentation.name = "ContentPresentation"
		get_node("Layers").add_child(presentation)

func _install_content_markers() -> void:
	# Interaction discovery cannot depend on the retired background renderer.
	var presentation := get_node("Layers/ContentPresentation") as Node2D
	for target: Dictionary in targets:
		var marker := Polygon2D.new()
		marker.position = target.get("position", Vector2.ZERO)
		marker.polygon = PackedVector2Array([Vector2(0,-6), Vector2(6,0), Vector2(0,6), Vector2(-6,0)])
		marker.color = Color("e5c485")
		marker.z_index = 5
		presentation.add_child(marker)
		var label := Label.new()
		label.text = str(target.get("label", ""))
		label.position = Vector2(-60,-28)
		label.size = Vector2(120,20)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 10)
		label.add_theme_color_override("font_shadow_color", Color.BLACK)
		label.add_theme_constant_override("shadow_offset_x", 1)
		label.add_theme_constant_override("shadow_offset_y", 1)
		marker.add_child(label)


func _install_profile_collisions() -> void:
	_remove_generated_children(self)
	for collider_id: StringName in map_profile.collision_rects:
		var rect: Rect2 = map_profile.collision_rects[collider_id]
		var body := StaticBody2D.new()
		body.name = String(collider_id)
		body.position = rect.get_center()
		body.collision_layer = 1
		body.collision_mask = 0
		body.add_to_group(GENERATED_GROUP)
		var shape := CollisionShape2D.new()
		shape.name = "CollisionShape2D"
		var rectangle := RectangleShape2D.new()
		rectangle.size = rect.size
		shape.shape = rectangle
		body.add_child(shape)
		add_child(body)


func _install_arrival_marker() -> void:
	var marker := Marker2D.new()
	marker.name = String(map_profile.arrival_marker)
	marker.position = map_profile.anchors[map_profile.arrival_anchor_id]
	marker.add_to_group("destination")
	marker.add_to_group(GENERATED_GROUP)
	transfers.add_child(marker)


func _install_profile_route(route_data: Dictionary) -> void:
	var route_id := str(route_data.get("id", ""))
	var gate := str(route_data.get("gate", ""))
	var anchor_id := StringName(route_data.get("anchor_id", ""))
	var route := Transfer.new()
	route.name = "Route_%s" % route_id
	route.position = map_profile.anchors[anchor_id]
	route.level_path = str(route_data.get("scene_path", ""))
	route.destination_name = str(route_data.get("destination_marker", ""))
	route.add_to_group("destination")
	route.add_to_group(GENERATED_GROUP)
	transfers.add_child(route)
	_register(route_id, str(route_data.get("label", "")), route.position,
		Color("d2bd8a"), Callable(self, "_request_profile_route").bind(route_id, gate))


func _remove_generated_children(parent: Node) -> void:
	for child: Node in parent.get_children():
		if not child.is_in_group(GENERATED_GROUP):
			continue
		child.free()


func _perform_profile_target(target_id: String) -> bool:
	for target: Dictionary in map_profile.targets:
		if str(target.get("id", "")) != target_id:
			continue
		match StringName(target.get("action_id", "")):
			&"message":
				_show_message(str(target.get("message", "")))
				return true
			&"story_event":
				var event_id := str(target.get("event_id", ""))
				# Event is a request only; FRMCampaignHostBridge checks catalog,
				# current map, route, Host prerequisite and receipt before playback.
				story_beat_requested.emit(event_id, map_id)
				return true
		return false
	return false


func _request_profile_route(route_id: String, gate: String) -> bool:
	return _request_route(route_id, gate)


func _target_is_ready(target_id: String) -> bool:
	if _profile_is_usable and map_profile_error(map_profile).is_empty():
		for target: Dictionary in map_profile.targets:
			if str(target.get("id", "")) == target_id:
				return true
		for route: Dictionary in map_profile.routes:
			if str(route.get("id", "")) == target_id:
				return true
	return false


func _route_is_open(gate: String) -> bool:
	if _profile_is_usable and map_profile_error(map_profile).is_empty():
		for route: Dictionary in map_profile.routes:
			if str(route.get("gate", "")) == gate:
				return true
	return false


func _objective_target_id() -> String:
	if _profile_is_usable and map_profile_error(map_profile).is_empty() and not map_profile.targets.is_empty():
		return str(map_profile.targets[0].get("id", ""))
	return ""


func _objective_copy() -> String:
	return map_profile.objective_copy if _profile_is_usable and map_profile_error(map_profile).is_empty() else "地图内容暂不可用。"


func _refresh_hud() -> void:
	super._refresh_hud()
	if is_instance_valid(map_title_label) and _profile_is_usable and map_profile_error(map_profile).is_empty():
		map_title_label.text = "凡人修仙传 · 韩立　|　%s" % map_profile.map_title
	elif is_instance_valid(map_title_label):
		map_title_label.text = "内容地图配置无效"


func _configure_player(player: PlayerEntity) -> void:
	super._configure_player(player)
	if not _profile_is_usable and player != null:
		player.stop()
		player.input_enabled = false
