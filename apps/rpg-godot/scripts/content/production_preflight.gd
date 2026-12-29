@tool
class_name ContentProductionPreflight
extends RefCounted
## Read-only bounded resource graph. Scenes are inspected without running _ready.
const MAX_RESOURCES := 4096
var report: Dictionary
var _queue: Array[String] = []
var _visited: Dictionary = {}
var _objects: Dictionary = {}
var _identities: Dictionary = {}
var _maps: Dictionary = {}
var _map_sources: Dictionary = {}
var _registry: NPSPresentationRouteRegistry
var _definitions: NPSStoryEventDefinitions
var _text_sources: Dictionary = {}

func validate(batch: ContentProductionBatch) -> Dictionary:
	report = {"ok": false, "errors": [], "warnings": [], "dependencies": {}, "reverse_dependencies": {}, "identities": {}, "asset_sources": {}}
	_queue.clear()
	_visited.clear()
	_objects.clear()
	_identities.clear()
	_maps.clear()
	_map_sources.clear()
	_text_sources.clear()
	if batch == null:
		_error("batch_missing", "", "batch", "", "Select a production batch.")
		return report
	var error := batch.validation_error()
	if not error.is_empty():
		_error(error, batch.resource_path, "batch", batch.batch_id, "Correct the batch header and roots.")
	_registry = batch.route_registry if batch.route_registry != null else load("res://resources/performances/presentation-routes.tres") as NPSPresentationRouteRegistry
	_definitions = batch.event_definitions
	if _definitions != null:
		_inspect(_definitions, batch.resource_path)
	if batch.route_registry != null:
		_inspect(batch.route_registry, batch.resource_path)
	for path in batch.roots + batch.entry_scenes:
		_edge(batch.resource_path, path)
	while not _queue.is_empty():
		if _visited.size() >= MAX_RESOURCES:
			_error("dependency_limit", batch.resource_path, "roots", "", "Split the batch; no validation was skipped silently.")
			break
		var path: String = _queue.pop_front()
		if _visited.has(path):
			continue
		_visited[path] = true
		if not FileAccess.file_exists(path) and not ResourceLoader.exists(path):
			_error("dependency_missing", path, "path", "", "Restore the referenced input or correct its path.")
			continue
		# Scripts and imported binaries are graph leaves; preflight does not execute gameplay.
		for dependency in ResourceLoader.get_dependencies(path):
			var parts := dependency.split("::")
			var target: String = parts[parts.size() - 1]
			if target.begins_with("uid://"):
				var uid := ResourceUID.text_to_id(target)
				target = ResourceUID.get_id_path(uid) if ResourceUID.has_id(uid) else ""
			_edge(path, target)
		if path.get_extension() not in ["tres", "tscn", "res", "scn"]:
			continue
		var resource := ResourceLoader.load(path)
		if resource == null:
			_error("resource_load_failed", path, "path", "", "Repair the resource and repeat isolated import.")
			continue
		if resource is PackedScene:
			_scan_scene_values(resource, path)
			for property: StringName in [&"map_space", &"map_assembly"]:
				var input: Variant = root_property(resource, property)
				if input is Resource: _scan_value(input, path)
			if SceneContractRead.script_extends(root_property(resource, &"script"), "res://scripts/nps/opening_entry.gd"):
				var entry_error := NPSOpeningEntry.configuration_error(root_property(resource, &"stages"), root_property(resource, &"destination"), str(root_property(resource, &"presentation_id")), str(root_property(resource, &"map_id")), root_property(resource, &"media"))
				if not entry_error.is_empty(): _error(entry_error, path, "stages/destination", "", "Bind matching display-only stages and a World destination; no Host event is registered.")
				if not SceneContractRead.script_extends(SceneContractRead.node_property(resource, NodePath("NPSConductor"), &"script"), "res://scripts/nps/conductor.gd"):
					_error("opening_conductor_missing", path, "NPSConductor", "", "Use the existing NPSConductor child to own presentation and input.")
			_check_practice_bindings(resource, path)
			var profile: Variant = root_property(resource, "map_profile")
			if profile is FRMContentMapProfile:
				_maps[path] = profile
				_map_sources[path] = profile.resource_path
				_identity("map", String(profile.map_id), path)
				_inspect(profile, path)
			var score: Variant = root_property(resource, "score")
			if score is NPSStageScore:
				_inspect(score, path)
		else:
			_inspect(resource, path)
	for path: String in _maps:
		_check_map(path, _maps[path])
	if batch.route_registry != null:
		for route in batch.route_registry.routes:
			if route != null: _check_route_assets(route, batch.resource_path)
	for path in batch.entry_scenes:
		if FileAccess.file_exists(path) and not ResourceLoader.load(path) is PackedScene:
			_error("entry_not_scene", path, "entry_scenes", "", "Select a PackedScene entry.")
	report.identities = _identities.duplicate(true)
	report.ok = report.errors.is_empty()
	return report

static func root_property(scene: PackedScene, property: StringName) -> Variant:
	return SceneContractRead.root_property(scene, property)

func _scan_scene_values(scene: PackedScene, path: String) -> void:
	var state := scene.get_state()
	while state != null:
		for node in range(state.get_node_count()):
			var node_path := state.get_node_path(node)
			var component := SceneContractRead.node_property(scene, node_path, &"script") as Script
			if component != null:
				var error := ""
				var field := "source"
				if component.resource_path == "res://scripts/frm/reuse/frm_art_surface.gd":
					var rect: Variant = SceneContractRead.node_property(scene, node_path, &"display_rect")
					error = FRMArtSurface.input_error(SceneContractRead.node_property(scene, node_path, &"source") as FRMArtSource, rect if rect is Rect2 else Rect2())
					if error.begins_with("display_rect"): field = "display_rect"
				elif component.resource_path == "res://scripts/frm/reuse/frm_art_actor.gd":
					field = "binding"
					var height: Variant = SceneContractRead.node_property(scene, node_path, &"display_height")
					var pivot: Variant = SceneContractRead.node_property(scene, node_path, &"foot_pivot")
					error = FRMArtActor.input_error(SceneContractRead.node_property(scene, node_path, &"binding") as FRMArtFrames, float(height) if height is float or height is int else 0.0, pivot if pivot is Vector2 else Vector2(INF, INF))
					if error.begins_with("display_height"): field = "display_height"
					if error.begins_with("foot_pivot"): field = "foot_pivot"
				if not error.is_empty(): _error("art_component_invalid", path, field, "%s:%s" % [node_path, error], "Open the Scene node; repair its typed source/binding and fit before preview.")
			for field in range(state.get_node_property_count(node)):
				_scan_value(state.get_node_property_value(node, field), path)
		state = state.get_base_scene_state()

static func _is_stage_scene(scene: PackedScene) -> bool:
	var script := SceneContractRead.root_property(scene, &"script") as Script
	while script != null:
		if script.resource_path == "res://scripts/nps/stage.gd": return true
		script = script.get_base_script()
	return false

func _check_practice_bindings(scene: PackedScene, source: String) -> void:
	var state := scene.get_state()
	var visited: Dictionary = {}
	while state != null:
		for index in range(state.get_node_count()):
			var node := state.get_node_path(index)
			if visited.has(node): continue
			visited[node] = true
			var script := SceneContractRead.node_property(scene, node, &"script") as Script
			if not SceneContractRead.script_extends(script, "res://scripts/frm/reuse/practice_station.gd"): continue
			var binding: Variant = SceneContractRead.node_property(scene, node, &"world_path")
			if binding == null or String(binding).is_empty(): continue # Standalone local practice is supported.
			var target := String(node).path_join(String(binding)).simplify_path().trim_prefix("./")
			if target.is_empty(): target = "."
			var world_script: Script = SceneContractRead.root_property(scene, &"script") if target == "." else SceneContractRead.node_property(scene, NodePath(target), &"script")
			var conductor_path := "NPSConductor" if target == "." else target.path_join("NPSConductor")
			var conductor_script := SceneContractRead.node_property(scene, NodePath(conductor_path), &"script") as Script
			if String(binding).begins_with("/") or target.begins_with("..") or not SceneContractRead.script_extends(world_script, "res://scripts/frm/frm_world_level.gd") or not SceneContractRead.script_extends(conductor_script, "res://scripts/nps/conductor.gd"):
				_error("practice_world_binding_invalid", source, String(node) + ".world_path", String(binding), "Bind the practice station to this Scene's existing FRMWorldLevel with NPSConductor, or leave empty for local-only practice.")
		state = state.get_base_scene_state()

func _inspect(resource: Resource, path: String) -> void:
	if _objects.has(resource.get_instance_id()):
		return
	_objects[resource.get_instance_id()] = true
	if resource.has_method("validation_error") and not resource is NPSPresentationRouteRegistry:
		var error: String = resource.validation_error(_definitions) if resource is FRMContentMapProfile or resource is NPSPerformanceDefinition else resource.call("validation_error")
		if not error.is_empty():
			var field := "resource"
			for property: Dictionary in resource.get_property_list():
				if error.begins_with(String(property.name) + "_") or error.begins_with(String(property.name) + ":"):
					field = String(property.name)
					break
			_error("contract_invalid", path, field, error, "Correct the reported resource contract; rejected inputs never authorize registration.")
	if resource is FRMArtSource:
		var source_path := resource.resource_path
		if source_path.is_empty():
			_error("art_source_requires_saved_identity", path, "source_id", String(resource.source_id), "Save the Resource or its owning Scene before making a compatibility snapshot.")
			source_path = path + "::unsaved_art_source_" + str(resource.get_instance_id())
		_identity("art_source", String(resource.source_id), source_path)
		if source_path != path: _edge(path, source_path, false)
		report.asset_sources[source_path] = {"id": String(resource.source_id), "schema_version": resource.schema_version, "file_name": resource.file_name, "sha256": resource.sha256, "source_size": [resource.source_size.x, resource.source_size.y], "scope": resource.source_scope, "root_kind": resource.root_kind}
		# Read the same controlled roots as runtime without importing, displaying or
		# approving private art. A contract-only graph must never look production-ready.
		if resource.validation_error().is_empty():
			var checked := FRMPrivateArtLoader.inspect_png(resource.resolved_path(), resource.sha256, resource.source_size)
			report.asset_sources[source_path].observed = {"sha256": checked.sha256, "source_size": checked.source_size, "bytes": checked.get("bytes", 0), "verified": String(checked.error).is_empty()}
			if not String(checked.error).is_empty():
				_error("art_source_bytes_invalid", path, String(checked.field), String(resource.source_id) + ":" + String(checked.error), "Supply the declared PNG in its controlled root, then repeat preflight; declaration alone is not verified input.")
	if resource is NPSPerformanceDefinition:
		_identity("edition", resource.edition_id, path)
		for stage in resource.stages + resource.fallback_stages:
			if stage == null:
				continue
			if not _is_stage_scene(stage):
				_error("edition_scene_not_stage", path, "stages/fallback_stages", stage.resource_path, "Both primary and fallback must inherit NPSStage.")
			var score: Variant = root_property(stage, "score")
			if score is NPSStageScore and score.event_id != resource.event_id:
				_error("stage_event_mismatch", path, "stages", score.event_id, "Bind the edition to a Stage for its approved event.")
	if resource is FRMContentMapProfile:
		for route: Dictionary in resource.routes:
			_edge(path, str(route.get("scene_path", "")))
	if resource is FRMWorldMapAssembly and resource.validation_error().is_empty():
		for route: Dictionary in resource.routes:
			var destination_path := str(FRMWorldLevel.SCENE_PATHS.get(route.path_key, ""))
			_edge(path, destination_path)
			var probe := Transfer.new()
			probe.level_path = destination_path
			probe.destination_name = route.destination
			var route_error: String = preload("res://scripts/frm/reuse/frm_route_transfer_validation.gd").validation_message(probe, false)
			probe.free()
			if not route_error.is_empty():
				_error("world_route_destination_invalid", path, "routes", str(route.id), "Restore the destination scene and its authored arrival marker.")
	if resource is NPSStageScore and resource.text_bindings != null:
		for beat: Dictionary in resource.beats:
			if beat.has("text_id"):
				var id := str(beat.text_id)
				var source_hash := str(beat.get("body", "")).sha256_text()
				if _text_sources.has(id) and _text_sources[id] != source_hash:
					_error("text_id_source_conflict", path, "beats", id, "Use distinct IDs for different source strings.")
				_text_sources[id] = source_hash
			if beat.has("text_id") and resource.text_bindings.resolve(str(beat.text_id), str(beat.body)).stale:
				report.warnings.append({"code": "text_source_changed", "resource_path": path, "field": "text_bindings", "related_id": beat.text_id, "hint": "Review translation and voice; stale local bindings fall back to source/silence."})
	if resource is NPSPresentationRouteRegistry:
		for route_index in range(resource.routes.size()):
			var route: NPSPresentationRoute = resource.routes[route_index]
			if route == null:
				_error("route_missing", path, "routes", "", "Restore the route entry.")
				continue
			_identity("route", route.event_id, path + "#" + str(route_index))
			if NPSApprovedEventCatalog.get_definition(route.event_id).is_empty():
				if _definitions == null or not _definitions.story_flags.has(route.event_id):
					_error("event_not_declared", path, "routes", route.event_id, "Declare the candidate Host event explicitly; preflight never registers it.")
				else:
					report.warnings.append({"code": "candidate_not_registered", "resource_path": path, "field": "routes", "related_id": route.event_id, "hint": "Candidate contract only; runtime Host remains unchanged."})
	# Traverse stored resource values and soft project paths, including embedded media.
	for property in resource.get_property_list():
		if int(property.usage) & PROPERTY_USAGE_STORAGE == 0 or property.name == &"script":
			continue
		_scan_value(resource.get(property.name), path)

func _scan_value(value: Variant, path: String) -> void:
	if value is Resource:
		if not value.resource_path.is_empty() and not value.resource_path.contains("::"):
			_edge(path, value.resource_path)
		elif not value is PackedScene and not value is Script:
			_inspect(value, path)
	elif value is Array:
		for item in value:
			_scan_value(item, path)
	elif value is Dictionary:
		for item: Variant in value.values():
			_scan_value(item, path)
	elif value is String and value.begins_with("res://"):
		_edge(path, value)

func _check_map(path: String, profile: FRMContentMapProfile) -> void:
	for route: Dictionary in profile.routes:
		var target := str(route.get("scene_path", ""))
		var marker := str(route.get("destination_marker", ""))
		if not _maps.has(target):
			_error("destination_contract_missing", path, "routes", target, "Use a declared content map with a statically inspectable arrival contract.")
		elif String(_maps[target].arrival_marker) != marker:
			_error("arrival_marker_mismatch", path, "routes", marker, "Match the destination map arrival marker.")
	for target: Dictionary in profile.targets:
		if str(target.get("action_id", "")) != "story_event":
			continue
		var event := str(target.get("event_id", ""))
		var matches: Array[NPSPresentationRoute] = []
		if _registry != null:
			for route in _registry.routes:
				if route != null and route.event_id == event: matches.append(route)
		if matches.size() != 1 or matches[0].map_id != String(profile.map_id):
			_error("event_map_mismatch", path, "targets", event, "Use an approved route for this map; negative test targets are not production-ready.")
		else:
			_check_route_assets(matches[0], path)

func _check_route_assets(route: NPSPresentationRoute, source: String) -> void:
	var paths: Array[String] = [route.default_scene_path, route.technical_edition_path, route.replacement_edition_path]
	for variant in route.world_scene_variants:
		if variant != null:
			paths.append_array([variant.scene_path, variant.technical_edition_path, variant.replacement_edition_path])
	for path in paths:
		if path.is_empty(): continue
		if not ResourceLoader.exists(path):
			_error("route_asset_missing", source, "routes", path, "Restore the bound Stage/edition.")
			continue
		var resource := load(path)
		var scenes: Array[PackedScene] = []
		if resource is PackedScene: scenes.append(resource)
		elif resource is NPSPerformanceDefinition:
			if resource.event_id != route.event_id:
				_error("route_edition_event_mismatch", source, "routes", path, "Match edition and route event IDs.")
			scenes.append_array(resource.stages + resource.fallback_stages)
		else:
			_error("route_asset_type_invalid", source, "routes", path, "Use a Stage Scene or performance edition.")
		for scene in scenes:
			if scene == null: continue
			if not _is_stage_scene(scene):
				_error("route_scene_not_stage", source, "routes", path, "Bind a Scene inheriting NPSStage; arbitrary Scenes cannot be played by the Conductor.")
			var score: Variant = root_property(scene, "score")
			if score is NPSStageScore and (score.event_id != route.event_id or score.map_id != route.map_id):
				_error("route_score_binding_mismatch", source, "routes", path, "Match Stage score event/map to this route.")

func _identity(kind: String, id: String, path: String) -> void:
	var key := kind + ":" + id
	if _identities.has(key) and _identities[key] != path:
		_error("duplicate_identity", path, kind, id, "Choose a unique ID; first declared by " + str(_identities[key]))
	else:
		_identities[key] = path

func _edge(source: String, target: String, load_target := true) -> void:
	if not target.begins_with("res://") or target.contains("..") or target.contains("\\") or target.contains("\n"):
		_error("dependency_path_invalid", source, "dependency", target, "Use a project-local normalized resource path.")
		return
	if not report.dependencies.has(source):
		report.dependencies[source] = []
	if not report.dependencies[source].has(target):
		report.dependencies[source].append(target)
	if not report.reverse_dependencies.has(target):
		report.reverse_dependencies[target] = []
	if not report.reverse_dependencies[target].has(source):
		report.reverse_dependencies[target].append(source)
	if load_target and not _visited.has(target) and not _queue.has(target):
		_queue.append(target)

func _error(code: String, path: String, field: String, id: String, hint: String) -> void:
	report.errors.append({"code": code, "resource_path": path, "field": field, "related_id": id, "hint": hint})
