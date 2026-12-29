class_name NPSPresentationRouteWorldScene
extends Resource
## A world-scene-specific presentation target. Paths stay strings so one bad
## optional scene/edition cannot make the entire route registry unloadable.

@export var world_scene_path: String = ""
@export var scene_path: String = ""
@export var technical_edition_path: String = ""
@export var replacement_edition_path: String = ""

func validation_error() -> String:
	if not _is_project_path_any(world_scene_path, ["res://scenes/levels/", "res://content/production/"], ".tscn"):
		return "route_world_scene_path_invalid"
	if not _is_project_path_any(scene_path, ["res://scenes/nps/", "res://content/production/"], ".tscn"):
		return "route_variant_scene_path_invalid"
	return _edition_pair_error(technical_edition_path, replacement_edition_path)

static func _edition_pair_error(technical_path: String, replacement_path: String) -> String:
	if technical_path.is_empty() and replacement_path.is_empty():
		return ""
	if technical_path.is_empty() or replacement_path.is_empty():
		return "route_edition_pair_incomplete"
	if technical_path == replacement_path:
		return "route_edition_pair_duplicate"
	if not _is_project_path_any(technical_path, ["res://resources/performances/", "res://content/production/"], ".tres"):
		return "route_technical_edition_path_invalid"
	if not _is_project_path_any(replacement_path, ["res://resources/performances/", "res://content/production/"], ".tres"):
		return "route_replacement_edition_path_invalid"
	return ""

static func _is_project_path_any(path: String, prefixes: Array[String], suffix: String) -> bool:
	if path.is_empty() or not path.ends_with(suffix) or path.contains("..") or path.contains("\\"):
		return false
	for prefix in prefixes:
		if path.begins_with(prefix):
			return true
	return false
