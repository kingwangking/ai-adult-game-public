class_name NPSPresentationRoute
extends Resource
## Data-only routing for one Host-approved event; it does not define outcomes.

@export var event_id: String = ""
@export var map_id: String = ""
@export var default_scene_path: String = ""
@export var technical_edition_path: String = ""
@export var replacement_edition_path: String = ""
@export var world_scene_variants: Array[NPSPresentationRouteWorldScene] = []
## Optional field-journal presentation metadata. It does not alter Host receipts.
@export var journal_title: String = ""
@export var journal_source: String = ""
@export var journal_button_name: String = ""

func validation_error() -> String:
	if not event_id.is_valid_identifier() or not event_id.begins_with("frm_event_"):
		return "route_event_id_invalid"
	if not map_id.is_valid_identifier():
		return "route_map_id_invalid"
	if not NPSPresentationRouteWorldScene._is_project_path_any(default_scene_path, ["res://scenes/nps/", "res://content/production/"], ".tscn"):
		return "route_default_scene_path_invalid"
	var edition_error := NPSPresentationRouteWorldScene._edition_pair_error(technical_edition_path, replacement_edition_path)
	if not edition_error.is_empty():
		return edition_error
	var seen_world_scenes: Dictionary = {}
	for variant in world_scene_variants:
		if variant == null:
			return "route_variant_missing"
		if seen_world_scenes.has(variant.world_scene_path):
			return "route_duplicate_world_scene_variant"
		seen_world_scenes[variant.world_scene_path] = true
		var variant_error := variant.validation_error()
		if not variant_error.is_empty():
			return variant_error
	return ""

func variant_for_world_scene(world_scene_path: String) -> NPSPresentationRouteWorldScene:
	for variant in world_scene_variants:
		if variant != null and variant.world_scene_path == world_scene_path:
			return variant
	return null
