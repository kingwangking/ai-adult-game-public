class_name NPSPresentationRouteRegistry
extends Resource
## Registry of presentation targets for Host-approved story event IDs.
## This is content routing only; NPSApprovedEventCatalog remains authoritative.

@export var routes: Array[NPSPresentationRoute] = []

func get_route(event_id: String) -> NPSPresentationRoute:
	var matched_route: NPSPresentationRoute
	var match_count := 0
	for candidate in routes:
		if candidate != null and candidate.event_id == event_id:
			matched_route = candidate
			match_count += 1
	if match_count != 1 or matched_route == null:
		return null
	if not matched_route.validation_error().is_empty() or NPSApprovedEventCatalog.get_definition(event_id).is_empty():
		return null
	return matched_route

func contains_event_id(event_id: String) -> bool:
	for candidate in routes:
		if candidate != null and candidate.event_id == event_id:
			return true
	return false

func validation_error() -> String:
	var errors := validation_errors()
	return str(errors[0]) if not errors.is_empty() else ""

func validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()
	var seen: Dictionary = {}
	for index in range(routes.size()):
		var route := routes[index]
		if route == null:
			errors.append("route_entry_missing:%d" % index)
			continue
		if seen.has(route.event_id):
			errors.append("route_duplicate_event:%s" % route.event_id)
		else:
			seen[route.event_id] = true
		var route_error := route.validation_error()
		if not route_error.is_empty():
			errors.append("%s:%s" % [route.event_id, route_error])
		if NPSApprovedEventCatalog.get_definition(route.event_id).is_empty():
			errors.append("%s:event_not_host_approved" % route.event_id)
		errors.append_array(_validate_route_assets(route))
	return errors

func journal_entries() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var seen_event_ids: Dictionary = {}
	for candidate in routes:
		if candidate == null or seen_event_ids.has(candidate.event_id):
			continue
		seen_event_ids[candidate.event_id] = true
		var route := get_route(candidate.event_id)
		if route == null or route.journal_title.strip_edges().is_empty():
			continue
		if not bool(resolve(route.event_id, "").get("ok", false)):
			continue
		var button_name := route.journal_button_name
		if button_name.strip_edges().is_empty():
			button_name = "Replay_%sButton" % route.event_id.trim_prefix("frm_event_")
		result.append({
			"event_id": route.event_id,
			"button_name": button_name,
			"title": route.journal_title,
			"source": route.journal_source
		})
	return result

func resolve(event_id: String, world_scene_path: String) -> Dictionary:
	var result := _empty_resolution(event_id, world_scene_path)
	var matched_route: NPSPresentationRoute
	var match_count := 0
	for candidate in routes:
		if candidate != null and candidate.event_id == event_id:
			matched_route = candidate
			match_count += 1
	if match_count == 0:
		result.error = "route_unregistered"
		return result
	if match_count > 1:
		result.error = "route_duplicate_event"
		return result
	if matched_route == null:
		result.error = "route_entry_missing"
		return result
	var route_error := matched_route.validation_error()
	if not route_error.is_empty():
		result.error = route_error
		return result
	if NPSApprovedEventCatalog.get_definition(event_id).is_empty():
		result.error = "event_not_host_approved"
		return result
	result.map_id = matched_route.map_id
	var variant := matched_route.variant_for_world_scene(world_scene_path)
	var scene_path := matched_route.default_scene_path
	var technical_path := matched_route.technical_edition_path
	var replacement_path := matched_route.replacement_edition_path
	if variant != null:
		if not ResourceLoader.exists(variant.world_scene_path):
			result.error = "route_world_scene_missing"
			return result
		if not ResourceLoader.load(variant.world_scene_path) is PackedScene:
			result.error = "route_world_scene_invalid"
			return result
		scene_path = variant.scene_path
		if not variant.technical_edition_path.is_empty() or not variant.replacement_edition_path.is_empty():
			technical_path = variant.technical_edition_path
			replacement_path = variant.replacement_edition_path
	result.scene_path = scene_path
	if not ResourceLoader.exists(scene_path):
		result.error = "route_scene_missing"
		return result
	var scene := ResourceLoader.load(scene_path) as PackedScene
	if scene == null:
		result.error = "route_scene_invalid"
		return result
	result.scene = scene
	result.default_scene = scene
	var has_technical := not technical_path.is_empty()
	var has_replacement := not replacement_path.is_empty()
	if has_technical != has_replacement:
		result.error = "route_edition_pair_incomplete"
		return result
	result.has_edition_pair = has_technical
	if not result.has_edition_pair:
		result.ok = true
		return result
	var editions := _load_editions(technical_path, replacement_path, event_id)
	if not bool(editions.get("ok", false)):
		result.error = str(editions.get("error", "route_edition_invalid"))
		return result
	result.technical = editions.technical
	result.replacement = editions.replacement
	result.ok = true
	return result

func _validate_route_assets(route: NPSPresentationRoute) -> PackedStringArray:
	var errors := PackedStringArray()
	if route == null:
		return errors
	var scene_paths := [route.default_scene_path]
	var world_scene_paths: Array[String] = []
	var edition_pairs: Array[PackedStringArray] = [PackedStringArray([route.technical_edition_path, route.replacement_edition_path])]
	for variant in route.world_scene_variants:
		if variant == null:
			continue
		world_scene_paths.append(variant.world_scene_path)
		scene_paths.append(variant.scene_path)
		if not variant.technical_edition_path.is_empty() or not variant.replacement_edition_path.is_empty():
			edition_pairs.append(PackedStringArray([variant.technical_edition_path, variant.replacement_edition_path]))
	for scene_path_value: Variant in scene_paths:
		var scene_path := str(scene_path_value)
		if not ResourceLoader.exists(scene_path) or not ResourceLoader.load(scene_path) is PackedScene:
			errors.append("%s:route_scene_unavailable:%s" % [route.event_id, scene_path])
	for world_scene_path in world_scene_paths:
		if not ResourceLoader.exists(world_scene_path) or not ResourceLoader.load(world_scene_path) is PackedScene:
			errors.append("%s:route_world_scene_unavailable:%s" % [route.event_id, world_scene_path])
	for pair in edition_pairs:
		if pair[0].is_empty() and pair[1].is_empty():
			continue
		var editions := _load_editions(pair[0], pair[1], route.event_id)
		if not bool(editions.get("ok", false)):
			errors.append("%s:%s" % [route.event_id, str(editions.get("error", "route_edition_invalid"))])
	return errors

func _load_editions(technical_path: String, replacement_path: String, event_id: String) -> Dictionary:
	var result := {"ok": false, "error": "", "technical": null, "replacement": null}
	for path in [technical_path, replacement_path]:
		if not NPSPresentationRouteWorldScene._is_project_path_any(path, ["res://resources/performances/", "res://content/production/"], ".tres") \
				or not ResourceLoader.exists(path):
			result.error = "route_edition_missing"
			return result
	var technical := ResourceLoader.load(technical_path) as NPSPerformanceDefinition
	var replacement := ResourceLoader.load(replacement_path) as NPSPerformanceDefinition
	if technical == null or replacement == null:
		result.error = "route_edition_invalid"
		return result
	if technical.event_id != event_id or replacement.event_id != event_id:
		result.error = "route_edition_event_mismatch"
		return result
	if technical.edition_id == replacement.edition_id:
		result.error = "route_edition_identity_duplicate"
		return result
	var technical_error := technical.validation_error()
	var replacement_error := replacement.validation_error()
	if not technical_error.is_empty() or not replacement_error.is_empty():
		result.error = "route_edition_contract_invalid:%s:%s" % [technical_error, replacement_error]
		return result
	result.ok = true
	result.technical = technical
	result.replacement = replacement
	return result

func _empty_resolution(event_id: String, world_scene_path: String) -> Dictionary:
	return {
		"ok": false,
		"error": "",
		"event_id": event_id,
		"map_id": "",
		"world_scene_path": world_scene_path,
		"scene_path": "",
		"scene": null,
		"default_scene": null,
		"technical": null,
		"replacement": null,
		"has_edition_pair": false
	}
