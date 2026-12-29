extends Node
## Native Resource/Scene authoring helper. Run after isolated editor import.
## Never edits Host rules or registers a new canonical outcome.

var options: Dictionary = {}
const ACTION_ARGUMENTS := {
	"snapshot-batch": ["action", "source", "output"],
	"compare-batch": ["action", "source", "target"],
	"validate-batch": ["action", "source"],
	"validate": ["action", "source"],
	"clone": ["action", "source", "output", "identity", "event", "map", "scene", "return_label", "patch", "title", "route_scene", "route_marker", "file_name", "refresh_source", "append_stage", "append_stage_id", "append_media"],
	"event-add": ["action", "source", "output", "event", "flag"],
	"route-add": ["action", "source", "output", "event", "map", "scene", "technical", "replacement", "title", "source_label", "button_name"],
	"map-variant": ["action", "source", "output", "profile"],
	"stage-variant": ["action", "source", "output", "score"]
}

func _ready() -> void:
	call_deferred("_run")

func quit(exit_code: int) -> void:
	get_tree().quit(exit_code)

func _fail(reason: String) -> void:
	print("CONTENT_AUTHOR_RESULT " + JSON.stringify({"ok": false, "error": reason}))
	quit(1)

func _run() -> void:
	for arg in OS.get_cmdline_user_args():
		var split := arg.find("=")
		if split < 1:
			_fail("argument_requires_key_value:" + arg)
			return
		var key := arg.substr(0, split)
		var known := false
		for keys: Array in ACTION_ARGUMENTS.values():
			if key in keys:
				known = true
				break
		if not known or options.has(key):
			_fail("unknown_or_duplicate_argument:" + key)
			return
		options[key] = arg.substr(split + 1)
	var action := str(options.get("action", "validate"))
	var allowed := ACTION_ARGUMENTS
	if not allowed.has(action):
		_fail("action_unknown:" + action)
		return
	for key in options:
		if key not in allowed[action]:
			_fail("argument_not_applicable:" + key)
			return
	var source := str(options.get("source", ""))
	if not _safe_resource_path(source) or not ResourceLoader.exists(source):
		_fail("source_missing_or_invalid:" + source)
		return
	var resource := load(source)
	if resource == null:
		_fail("source_load_failed:" + source)
		return
	if action == "validate-batch":
		var batch_report := ContentProductionPreflight.new().validate(resource as ContentProductionBatch)
		print("CONTENT_AUTHOR_RESULT " + JSON.stringify(batch_report))
		quit(0 if batch_report.ok else 1)
		return
	if action == "compare-batch":
		var target := str(options.get("target", ""))
		if not resource is ContentProductionBatch or not _safe_resource_path(target) or not ResourceLoader.exists(target):
			_fail("compare_requires_two_batches")
			return
		var current := load(target) as ContentProductionBatch
		if current == null:
			_fail("target_not_batch")
			return
		var before: Dictionary = resource.frozen_snapshot if not resource.frozen_snapshot.is_empty() else ContentProductionCompatibility.snapshot(resource)
		var comparison := ContentProductionCompatibility.compare(before, ContentProductionCompatibility.snapshot(current))
		print("CONTENT_AUTHOR_RESULT " + JSON.stringify(comparison))
		quit(0 if comparison.ok else 1)
		return
	var error := _validate(resource)
	if not error.is_empty():
		_fail(source + ":" + error)
		return
	if action == "validate":
		print("CONTENT_AUTHOR_RESULT " + JSON.stringify({"ok": true, "action": action, "source": source, "sha256": FileAccess.get_sha256(source)}))
		quit(0)
		return
	if action not in ["clone", "map-variant", "stage-variant", "event-add", "route-add", "snapshot-batch"]:
		_fail("action_unknown:" + action)
		return
	var output := str(options.get("output", ""))
	if not _safe_resource_path(output) or not output.begins_with("res://content/production/") \
			or output.get_extension() != ("tscn" if action in ["map-variant", "stage-variant"] or resource is PackedScene else "tres"):
		_fail("output_requires_new_content_production_resource")
		return
	if FileAccess.file_exists(output):
		_fail("output_already_exists:" + output)
		return
	var candidate: Resource
	if action in ["clone", "event-add", "route-add", "snapshot-batch"]:
		candidate = resource.duplicate(false)
		if action == "snapshot-batch":
			if not candidate is ContentProductionBatch:
				_fail("snapshot_requires_batch")
				return
			var snapshot := ContentProductionCompatibility.snapshot(candidate)
			if not snapshot.ok:
				_fail("snapshot_preflight_failed:" + JSON.stringify(snapshot.errors))
				return
			candidate.frozen_snapshot = snapshot
		if action == "route-add":
			if not candidate is NPSPresentationRouteRegistry:
				_fail("route_add_requires_presentation_registry")
				return
			var route := NPSPresentationRoute.new()
			route.event_id = str(options.get("event", ""))
			route.map_id = str(options.get("map", ""))
			route.default_scene_path = str(options.get("scene", ""))
			route.technical_edition_path = str(options.get("technical", ""))
			route.replacement_edition_path = str(options.get("replacement", ""))
			route.set("journal_title", str(options.get("title", "")))
			route.set("journal_source", str(options.get("source_label", "")))
			route.set("journal_button_name", str(options.get("button_name", "")))
			candidate.routes = candidate.routes.duplicate()
			candidate.routes.append(route)
		if action == "event-add":
			if not candidate is NPSStoryEventDefinitions:
				_fail("event_add_requires_host_story_definitions")
				return
			var event_id := str(options.get("event", ""))
			var flag := str(options.get("flag", ""))
			if event_id.is_empty() or candidate.story_flags.has(event_id) or not NPSApprovedEventCatalog.get_definition(event_id).is_empty():
				_fail("event_empty_or_already_registered")
				return
			candidate.story_flags = candidate.story_flags.duplicate()
			candidate.story_flags[event_id] = flag
		if options.has("identity"):
			if str(options.identity).is_empty() or (not candidate is NPSPerformanceDefinition and not candidate is FRMArtSource):
				_fail("identity_requires_performance_definition")
				return
			if candidate is FRMArtSource: candidate.source_id = StringName(options.identity)
			else: candidate.edition_id = str(options.identity)
		if options.has("file_name") or options.has("refresh_source"):
			if not candidate is FRMArtSource or str(options.get("refresh_source", "true")) != "true":
				_fail("file_metadata_requires_art_source")
				return
			candidate.file_name = str(options.get("file_name", candidate.file_name))
			var input_path: String = candidate.resolved_path()
			var image := Image.new()
			if input_path.is_empty() or not FileAccess.file_exists(input_path) or image.load(input_path) != OK:
				_fail("art_source_file_unavailable_or_invalid")
				return
			candidate.sha256 = FileAccess.get_sha256(input_path)
			candidate.source_size = image.get_size()
		if action == "clone" and options.has("event"):
			if candidate is FRMContentMapProfile:
				var targets: Array[Dictionary] = candidate.targets.duplicate(true)
				var found := false
				for target: Dictionary in targets:
					if str(target.get("action_id", "")) == "story_event":
						target["id"] = "content_story"
						target["event_id"] = str(options.event)
						target["action_id"] = "story_event"
						found = true
				if not found:
					targets.append({"id": "content_story", "anchor_id": "event", "action_id": "story_event", "event_id": str(options.event), "label": "查看技术演出"})
				candidate.targets = targets
			elif candidate is NPSPerformanceDefinition or candidate is NPSStageScore:
				candidate.event_id = str(options.event)
			else:
				_fail("event_override_requires_performance_or_score")
				return
		if action == "clone" and options.has("map"):
			if not candidate is NPSStageScore and not candidate is FRMMapAnchorProfile and not candidate is FRMContentMapProfile:
				_fail("map_override_requires_score_or_anchor_profile")
				return
			candidate.set("map_id", str(options.map) if candidate is NPSStageScore else StringName(options.map))
		if action == "clone" and options.has("title"):
			if not candidate is FRMContentMapProfile:
				_fail("title_requires_content_map_profile")
				return
			candidate.map_title = str(options.title)
		if options.has("route_scene") or options.has("route_marker"):
			if not candidate is FRMContentMapProfile or candidate.routes.size() != 1 or not options.has("route_scene") or not options.has("route_marker") or not _safe_resource_path(str(options.route_scene)) or not str(options.route_marker).is_valid_identifier():
				_fail("single_route_scene_and_marker_required")
				return
			candidate.routes = candidate.routes.duplicate(true)
			candidate.routes[0].scene_path = str(options.route_scene)
			candidate.routes[0].destination_marker = str(options.route_marker)
		if action == "clone" and options.has("return_label"):
			if not candidate is NPSStageScore:
				_fail("return_label_requires_score")
				return
			candidate.return_label = str(options.return_label)
		if action == "clone" and options.has("scene"):
			var scene_path := str(options.scene)
			if not _safe_resource_path(scene_path) or not ResourceLoader.exists(scene_path):
				_fail("scene_override_requires_single_stage_definition")
				return
			var stage_scene := load(scene_path) as PackedScene
			if stage_scene == null:
				_fail("scene_override_requires_packed_scene")
				return
			if candidate is FRMContentMapProfile or candidate is FRMOpeningMapSpace:
				candidate.presentation_scene = stage_scene
			elif candidate is NPSPerformanceDefinition and candidate.stages.size() == 1:
				var scene_list: Array[PackedScene] = [stage_scene]
				candidate.stages = scene_list
				candidate.fallback_stages = scene_list.duplicate()
			else:
				_fail("scene_override_requires_single_stage_definition_or_content_map")
				return
		if options.has("append_stage") or options.has("append_stage_id") or options.has("append_media"):
			if not candidate is NPSPerformanceDefinition or not str(options.get("append_stage_id", "")).is_valid_identifier() \
				or not _safe_resource_path(str(options.get("append_stage", ""))) or not _safe_resource_path(str(options.get("append_media", ""))):
				_fail("append_requires_definition_stage_id_and_media")
				return
			var appended_stage := load(str(options.append_stage)) as PackedScene
			var appended_media := load(str(options.append_media)) as Resource
			if appended_stage == null or appended_media == null:
				_fail("append_dependency_missing")
				return
			candidate.stage_ids = candidate.stage_ids.duplicate()
			candidate.stage_ids.append(str(options.append_stage_id))
			candidate.stages = candidate.stages.duplicate()
			candidate.stages.append(appended_stage)
			candidate.fallback_stages = candidate.fallback_stages.duplicate()
			candidate.fallback_stages.append(appended_stage)
			candidate.media = candidate.media.duplicate()
			candidate.media.append(appended_media)
		if options.has("patch"):
			error = _apply_anchor_patch(candidate, str(options.patch))
			if not error.is_empty():
				_fail(error)
				return
		error = _validate(candidate)
		if not error.is_empty():
			_fail("candidate:" + error)
			return
	else:
		var property := "score" if action == "stage-variant" else "map_profile"
		var profile_path := str(options.get("score" if action == "stage-variant" else "profile", ""))
		if not resource is PackedScene or not _safe_resource_path(profile_path) or not ResourceLoader.exists(profile_path):
			_fail("map_variant_requires_scene_and_profile")
			return
		var profile := load(profile_path)
		if profile == null or not profile.has_method("validation_error"):
			_fail("profile_load_or_contract_invalid")
			return
		error = str(profile.call("validation_error"))
		var node := (resource as PackedScene).instantiate()
		var original: Variant = node.get(property)
		if original == null or not original is Resource:
			error = "scene_has_no_map_profile"
		elif profile.get_script() != original.get_script():
			error = "profile_scene_contract_mismatch"
		elif action == "map-variant" and error.is_empty():
			error = str(node.call("map_profile_error", profile)) if node.has_method("map_profile_error") else "scene_map_contract_missing"
		if not error.is_empty():
			node.free()
			_fail(error)
			return
		node.set(property, profile)
		if action == "map-variant" and node is FRMWorldLevel:
			# The consumer approves map identity/bounds; keep scene and save routing
			# identity synchronized with the profile it has accepted.
			node.map_id = String(profile.get("map_id"))
		var scene := PackedScene.new()
		var packed := scene.pack(node)
		node.free()
		if packed != OK:
			_fail("scene_pack_failed:%d" % packed)
			return
		candidate = scene
	var parent := ProjectSettings.globalize_path(output.get_base_dir())
	if DirAccess.make_dir_recursive_absolute(parent) != OK:
		_fail("output_directory_unwritable")
		return
	# Save only to a fresh task-owned temporary path; existing source is untouched.
	var temporary := output.get_basename() + ".pending." + output.get_extension()
	if FileAccess.file_exists(temporary):
		_fail("temporary_already_exists:" + temporary)
		return
	var saved := ResourceSaver.save(candidate, temporary)
	if saved != OK:
		_fail("resource_save_failed:%d" % saved)
		return
	var reopened := ResourceLoader.load(temporary, "", ResourceLoader.CACHE_MODE_IGNORE)
	error = _validate(reopened) if reopened != null else "roundtrip_load_failed"
	if not error.is_empty():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary))
		_fail(error)
		return
	if FileAccess.file_exists(output):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary))
		_fail("output_already_exists:" + output)
		return
	var moved := DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(output))
	if moved != OK:
		_fail("resource_publish_failed:%d" % moved)
		return
	print("CONTENT_AUTHOR_RESULT " + JSON.stringify({"ok": true, "action": action, "source": source,
		"source_sha256": FileAccess.get_sha256(source), "output": output, "sha256": FileAccess.get_sha256(output),
		"registration": "NOT_REGISTERED", "core_files_modified": 0}))
	quit(0)

func _safe_resource_path(path: String) -> bool:
	return path.begins_with("res://") and not path.contains("..") and not path.contains("\\") \
		and not path.contains("\n") and not path.contains("\r") and not path.contains("\"")

func _apply_anchor_patch(resource: Resource, path: String) -> String:
	if not _safe_resource_path(path) or not FileAccess.file_exists(path):
		return "patch_missing_or_invalid"
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK or not parser.data is Dictionary:
		return "patch_invalid_json"
	var anchors: Variant = resource.get("anchors")
	if not anchors is Dictionary:
		return "patch_requires_map_anchors"
	anchors = anchors.duplicate(true)
	for key: Variant in parser.data:
		var value: Variant = parser.data[key]
		if not key is String or not anchors.has(StringName(key)) or not value is Array or value.size() != 2:
			return "patch_unknown_anchor_or_shape:" + str(key)
		if not (value[0] is float or value[0] is int) or not (value[1] is float or value[1] is int):
			return "patch_coordinate_not_number:" + str(key)
		anchors[StringName(key)] = Vector2(float(value[0]), float(value[1]))
	resource.set("anchors", anchors)
	return ""

func _validate(resource: Resource, expected_map: String = "") -> String:
	if resource == null:
		return "resource_missing"
	if resource is PackedScene:
		if not resource.can_instantiate():
			return "scene_cannot_instantiate"
		var node := (resource as PackedScene).instantiate()
		var profile: Variant = node.get("score" if node is NPSStage else "map_profile")
		var error := ""
		if node is NPSStage:
			if profile != null:
				error = str(profile.call("validation_error")) if profile is Resource and profile.has_method("validation_error") else "score_contract_invalid"
				if error.is_empty() and not expected_map.is_empty() and profile.get("map_id") != expected_map:
					error = "score_map_mismatch"
		elif node.has_method("map_profile_error"):
			error = str(node.call("map_profile_error", profile))
		else:
			error = "scene_has_no_production_validation_contract"
		node.free()
		return error
	if not resource.has_method("validation_error"):
		return "resource_has_no_validation_contract"
	var error := str(resource.call("validation_error"))
	if not error.is_empty():
		return error
	if resource is NPSPerformanceDefinition:
		for scene: PackedScene in resource.stages + resource.fallback_stages:
			if scene == null:
				return "stage_scene_missing"
			var stage := scene.instantiate()
			var valid := stage is NPSStage
			var score: Variant = stage.get("score")
			if score is NPSStageScore:
				valid = valid and score.validation_error().is_empty() and score.event_id == resource.event_id
				valid = valid and (expected_map.is_empty() or score.map_id == expected_map)
			stage.free()
			if not valid:
				return "stage_or_score_contract_mismatch"
		for index in range(resource.media.size()):
			var media: Resource = resource.media[index]
			if media == null or not media.has_method("validation_error"):
				return "media_contract_missing:%d" % index
			error = str(media.call("validation_error"))
			if not error.is_empty():
				return "media[%d]:%s" % [index, error]
	if resource.has_method("resolve") and resource.get("routes") is Array:
		for route: Resource in resource.get("routes"):
			var contexts: Array[String] = [""]
			for variant: Resource in route.get("world_scene_variants"):
				contexts.append(str(variant.get("world_scene_path")))
			for context in contexts:
				var result: Dictionary = resource.call("resolve", str(route.get("event_id")), context)
				if not bool(result.get("ok", false)):
					return str(route.get("event_id")) + ":" + str(result.get("error", "route_failed"))
				for key in ["scene", "technical", "replacement"]:
					if result.get(key) == null:
						continue
					error = _validate(result[key], str(route.get("map_id")))
					if not error.is_empty():
						return str(route.get("event_id")) + ":" + key + ":" + error
	return ""
