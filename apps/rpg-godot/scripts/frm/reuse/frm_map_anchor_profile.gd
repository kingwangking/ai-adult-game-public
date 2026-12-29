class_name FRMMapAnchorProfile
extends Resource
## Authored map-local bounds and named spatial anchors.
## Gameplay rules and Host outcomes remain in the consuming map/Host.

@export var map_id: StringName = &""
@export var world_bounds: Rect2 = Rect2(Vector2.ZERO, Vector2(1024.0, 576.0))
@export var anchors: Dictionary[StringName, Vector2] = {}
@export var required_anchors: Array[StringName] = []


## Empty means the serialized profile is structurally sound. Consumers pass
## their own required keys as well, so deleting required_anchors cannot weaken
## their binding contract.
func validation_error(required_keys: Array[StringName] = []) -> String:
	if String(map_id).strip_edges().is_empty():
		return "map_id_missing"
	if not world_bounds.position.is_finite() or not world_bounds.size.is_finite() \
		or not world_bounds.end.is_finite() \
		or world_bounds.size.x <= 0.0 or world_bounds.size.y <= 0.0:
		return "world_bounds_invalid"

	var seen_required: Dictionary[StringName, bool] = {}
	for anchor_id: StringName in required_anchors:
		if String(anchor_id).strip_edges().is_empty():
			return "required_anchor_key_empty"
		if seen_required.has(anchor_id):
			return "required_anchor_duplicate:%s" % anchor_id
		seen_required[anchor_id] = true
		if not anchors.has(anchor_id):
			return "required_anchor_missing:%s" % anchor_id

	for anchor_id: StringName in anchors:
		if String(anchor_id).strip_edges().is_empty():
			return "anchor_key_empty"
		var anchor_value: Variant = anchors[anchor_id]
		if typeof(anchor_value) != TYPE_VECTOR2:
			return "anchor_not_vector2:%s" % anchor_id
		var anchor: Vector2 = anchor_value
		if not anchor.is_finite():
			return "anchor_non_finite:%s" % anchor_id
		if not world_bounds.has_point(anchor):
			return "anchor_out_of_bounds:%s" % anchor_id

	var seen_consumer_keys: Dictionary[StringName, bool] = {}
	for anchor_id: StringName in required_keys:
		if String(anchor_id).strip_edges().is_empty():
			return "consumer_required_anchor_key_empty"
		if seen_consumer_keys.has(anchor_id):
			return "consumer_required_anchor_duplicate:%s" % anchor_id
		seen_consumer_keys[anchor_id] = true
		if not anchors.has(anchor_id):
			return "consumer_required_anchor_missing:%s" % anchor_id
	return ""
