class_name FRMContentMapProfile
extends Resource
## Bounded spatial/content input for internal production map consumers.
## Event IDs are requests only; Host and its route registry retain authority.

const ALLOWED_ART_MAP_IDS: Array[StringName] = [
	&"frm_map_rural_village", &"frm_map_qingniu_town", &"frm_map_caixia_intake_route",
	&"frm_map_shenshou_valley", &"frm_map_red_water_peak",
]
const REQUIRED_ANCHORS: Array[StringName] = [
	&"player_entry", &"arrival", &"event", &"message", &"return",
]
const ALLOWED_TARGET_ACTIONS: Array[StringName] = [&"message", &"story_event"]

@export var map_id: StringName = &""
@export var map_title := ""
@export var source_scope := "INTERNAL CONTENT FIXTURE · NOT CANON"
@export var art_source_map_id: StringName = &"frm_map_rural_village"
@export var presentation_scene: PackedScene
@export var world_bounds: Rect2 = FRMWorldGeometry.PLAYABLE_BOUNDS
@export var anchors: Dictionary[StringName, Vector2] = {}
@export var collision_rects: Dictionary[StringName, Rect2] = {}
@export var targets: Array[Dictionary] = []
@export var routes: Array[Dictionary] = []
@export var arrival_marker: StringName = &""
@export var arrival_anchor_id: StringName = &"arrival"
@export var objective_copy := ""


func validation_error(candidate_definitions: NPSStoryEventDefinitions = null) -> String:
	var map_id_pattern := RegEx.new()
	if map_id_pattern.compile("^frm_map_content_[a-z0-9_]+$") != OK:
		return "map_id_pattern_unavailable"
	if map_id_pattern.search(String(map_id)) == null:
		return "map_id_invalid"
	if String(map_title).strip_edges().is_empty():
		return "map_title_missing"
	if String(source_scope).strip_edges().is_empty():
		return "source_scope_missing"
	if presentation_scene != null and not ClassDB.is_parent_class(SceneContractRead.node_type(presentation_scene, NodePath(".")), &"Node2D"):
		return "presentation_root_requires_node2d"
	if presentation_scene == null and art_source_map_id not in ALLOWED_ART_MAP_IDS:
		return "art_source_map_id_unsupported"
	if world_bounds != FRMWorldGeometry.PLAYABLE_BOUNDS:
		return "world_bounds_unsupported"
	if not _identifier_is_safe(String(arrival_marker)) or not anchors.has(arrival_anchor_id):
		return "arrival_marker_or_anchor_missing"
	for required_anchor: StringName in REQUIRED_ANCHORS:
		if not anchors.has(required_anchor):
			return "required_anchor_missing:%s" % required_anchor
	for anchor_id: StringName in anchors:
		if not _identifier_is_safe(String(anchor_id)):
			return "anchor_key_empty"
		var anchor: Vector2 = anchors[anchor_id]
		if not anchor.is_finite() or not world_bounds.has_point(anchor):
			return "anchor_invalid:%s" % anchor_id

	for collider_id: StringName in collision_rects:
		var collider_name := String(collider_id)
		if not collider_name.begins_with("ContentMap_") or not _identifier_is_safe(collider_name):
			return "collision_id_invalid:%s" % collider_id
		var rect: Rect2 = collision_rects[collider_id]
		if not rect.position.is_finite() or not rect.size.is_finite() \
			or rect.size.x <= 0.0 or rect.size.y <= 0.0 or not world_bounds.encloses(rect):
			return "collision_rect_invalid:%s" % collider_id
		for anchor_id: StringName in anchors:
			if rect.has_point(anchors[anchor_id]):
				return "anchor_inside_collision:%s:%s" % [anchor_id, collider_id]

	var target_ids: Dictionary[StringName, bool] = {}
	for target: Dictionary in targets:
		var target_id_value: Variant = target.get("id", "")
		var anchor_value: Variant = target.get("anchor_id", "")
		var action_value: Variant = target.get("action_id", "")
		if not _is_identifier_value(target_id_value) or not _is_identifier_value(anchor_value) \
			or not _is_identifier_value(action_value):
			return "target_identifier_type_or_value_invalid"
		var target_id := StringName(str(target_id_value))
		var anchor_id := StringName(str(anchor_value))
		var action_id := StringName(str(action_value))
		if target_ids.has(target_id):
			return "target_id_missing_or_duplicate:%s" % target_id
		if not anchors.has(anchor_id) or not target.get("label", "") is String \
			or String(target.get("label", "")).strip_edges().is_empty():
			return "target_anchor_or_label_missing:%s" % target_id
		if action_id not in ALLOWED_TARGET_ACTIONS:
			return "target_action_unsupported:%s" % action_id
		if action_id == &"message":
			if not target.get("message", "") is String \
				or String(target.get("message", "")).strip_edges().is_empty():
				return "target_message_missing:%s" % target_id
		elif action_id == &"story_event":
			var event_value: Variant = target.get("event_id", "")
			if not event_value is String and not event_value is StringName:
				return "target_event_id_type_invalid:%s" % target_id
			var event_id := str(event_value)
			if NPSApprovedEventCatalog.get_definition(event_id).is_empty() and (candidate_definitions == null or not candidate_definitions.story_flags.has(event_id)):
				return "target_event_not_host_approved:%s" % target_id
		target_ids[target_id] = true
	if target_ids.has(arrival_marker):
		return "arrival_marker_target_collision"

	var route_ids: Dictionary[StringName, bool] = {}
	for route: Dictionary in routes:
		var route_id_value: Variant = route.get("id", "")
		var gate_value: Variant = route.get("gate", "")
		var anchor_value: Variant = route.get("anchor_id", "")
		var destination_value: Variant = route.get("destination_marker", "")
		var scene_value: Variant = route.get("scene_path", "")
		if not _is_identifier_value(route_id_value) or not _is_identifier_value(gate_value) \
			or not _is_identifier_value(anchor_value) or not _is_identifier_value(destination_value) \
			or not scene_value is String:
			return "route_identifier_type_or_value_invalid"
		var route_id := StringName(str(route_id_value))
		var gate_id := StringName(str(gate_value))
		var anchor_id := StringName(str(anchor_value))
		var scene_path := str(scene_value)
		var destination_marker := StringName(str(destination_value))
		if route_ids.has(route_id) or target_ids.has(route_id):
			return "route_id_or_gate_missing:%s" % route_id
		if not anchors.has(anchor_id) or not route.get("label", "") is String \
			or String(route.get("label", "")).strip_edges().is_empty():
			return "route_anchor_or_label_missing:%s" % route_id
		if not _safe_scene_path(scene_path) or String(destination_marker).strip_edges().is_empty():
			return "route_destination_invalid:%s" % route_id
		route_ids[route_id] = true
	if route_ids.has(arrival_marker):
		return "arrival_marker_route_collision"
	if objective_copy.strip_edges().is_empty():
		return "objective_copy_missing"
	return ""


func _identifier_is_safe(value: String) -> bool:
	if value.is_empty():
		return false
	for index in range(value.length()):
		var code := value.unicode_at(index)
		if not ((code >= 48 and code <= 57) or (code >= 65 and code <= 90) \
			or (code >= 97 and code <= 122) or code == 95):
			return false
	return true


func _is_identifier_value(value: Variant) -> bool:
	if not value is String and not value is StringName:
		return false
	return _identifier_is_safe(str(value))


func _safe_scene_path(path: String) -> bool:
	return path.begins_with("res://") and path.ends_with(".tscn") \
		and not path.contains("..") and not path.contains("\\") \
		and not path.contains("\n") and not path.contains("\r")
