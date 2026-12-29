class_name FRMOpeningMapSpace extends Resource
## Scene-local spatial contract for the two CH0001–CH0003 opening consumers.
## It stores authored geometry and fit points only; Host and world routing stay in their owners.

@export var map_id: StringName = &""
@export var schema_version := 1
@export var presentation_scene: PackedScene
@export var world_bounds: Rect2 = Rect2(0.0, 0.0, 1024.0, 576.0)
@export var anchors: Dictionary[StringName, Vector2] = {}
@export var collision_rects: Dictionary[StringName, Rect2] = {}
@export var collision_polygons: Dictionary[StringName, PackedVector2Array] = {}
@export var art_surface_rects: Dictionary[StringName, Rect2] = {}
@export var art_surface_z_indices: Dictionary[StringName, int] = {}
@export var actor_art_fits: Dictionary[StringName, Dictionary] = {}
@export var surface_sources: Dictionary[StringName, FRMArtSource] = {}
@export var actor_sources: Dictionary[StringName, FRMArtSource] = {}
@export var actor_frames: Dictionary[StringName, FRMArtFrames] = {}

func actor_fit(actor_id: StringName) -> Dictionary:
	if schema_version != 1: return {} # Runtime consumers reject unknown geometry too.
	var fit: Dictionary = actor_art_fits.get(actor_id, {}).duplicate()
	# v0 Resources may still carry source_size. New bindings derive it from the
	# sole byte/frame authority, so replacing a PNG never requires duplicate sizes.
	if fit.has("source_size") and not fit.source_size is Vector2:
		return fit
	var source: FRMArtSource = actor_sources.get(actor_id)
	var binding: FRMArtFrames = actor_frames.get(actor_id)
	if source != null: fit.source_size = Vector2(source.source_size)
	elif binding != null: fit.source_size = Vector2(binding.frame_size)
	return fit

func validation_error() -> String:
	if schema_version != 1: return "schema_version_unsupported"
	if presentation_scene != null and not ClassDB.is_parent_class(SceneContractRead.node_type(presentation_scene, NodePath(".")), &"Node2D"):
		return "presentation_scene_requires_node2d"
	if map_id not in [&"frm_map_rural_village", &"frm_map_qingniu_town"]: return "map_id_unsupported"
	if world_bounds != FRMWorldGeometry.PLAYABLE_BOUNDS: return "world_bounds_unsupported"
	var required: Array = [&"player_start", &"firewood", &"enter_home", &"leave_home"] if map_id == &"frm_map_rural_village" \
		else [&"player_entry", &"route_arrival", &"third_uncle_town", &"wang_hufa", &"escort_exit"]
	for key: StringName in required:
		if not anchors.has(key): return "anchors_missing:" + String(key)
	for key: StringName in anchors:
		if not anchors[key].is_finite() or not world_bounds.has_point(anchors[key]): return "anchors_invalid:" + String(key)
	for key: StringName in collision_rects:
		var rect: Rect2 = collision_rects[key]
		if not rect.position.is_finite() or not rect.size.is_finite() or rect.size.x <= 0 or rect.size.y <= 0 or not world_bounds.encloses(rect): return "collision_rects_invalid:" + String(key)
	var fit := actor_fit(&"hanli")
	if not fit.get("source_size") is Vector2 or not fit.get("foot_pivot") is Vector2: return "actor_art_fits_canvas_or_pivot_invalid"
	var canvas: Vector2 = fit.source_size
	var pivot: Vector2 = fit.foot_pivot
	var height: Variant = fit.get("display_height")
	if not canvas.is_finite() or canvas.x <= 0 or canvas.y <= 0 or not pivot.is_finite() \
		or pivot.x < 0 or pivot.y < 0 or pivot.x > canvas.x or pivot.y > canvas.y \
		or (not height is float and not height is int) or not is_finite(float(height)) or float(height) <= 0:
		return "actor_art_fits_invalid"
	if fit.has("alpha_bounds"):
		var alpha: Variant = fit.alpha_bounds
		if not alpha is Rect2 or not alpha.position.is_finite() or not alpha.size.is_finite() \
			or alpha.size.x <= 0 or alpha.size.y <= 0 or not Rect2(Vector2.ZERO, canvas).encloses(alpha) or not alpha.has_point(pivot):
			return "actor_art_fits_alpha_bounds_invalid"
	# Detailed polygon/interaction semantics remain in the owning map consumer.
	for group: Dictionary in [surface_sources, actor_sources, actor_frames]:
		for key: StringName in group:
			var item: Resource = group[key]
			if item == null: return "art_binding_missing:" + String(key)
			var error: String = item.validation_error()
			if not error.is_empty(): return "art_binding:%s:%s" % [key, error]
	return ""
