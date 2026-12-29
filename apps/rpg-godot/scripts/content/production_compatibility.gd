@tool
class_name ContentProductionCompatibility
extends RefCounted
## Explicit snapshots and copy-only migration; never writes the active Save slot.
static func snapshot(batch: ContentProductionBatch) -> Dictionary:
	var preflight := ContentProductionPreflight.new().validate(batch)
	var result := {"schema_version": 1, "batch_id": batch.batch_id, "content_version": batch.content_version, "ok": preflight.ok, "errors": preflight.errors, "files": {}, "maps": {}, "editions": {}, "scores": {}}
	result.asset_sources = preflight.get("asset_sources", {}).duplicate(true)
	for path: String in preflight.reverse_dependencies:
		if FileAccess.file_exists(path): result.files[path] = FileAccess.get_sha256(path)
		if path.get_extension() not in ["tres", "tscn"] or not ResourceLoader.exists(path): continue
		var resource := load(path)
		if resource is PackedScene:
			var profile: Variant = SceneContractRead.root_property(resource, "map_profile")
			if profile is FRMContentMapProfile:
				result.maps[path] = {"id": String(profile.map_id), "arrival": String(profile.arrival_marker)}
		elif resource is NPSPerformanceDefinition:
			var scenes: Array[Dictionary] = []
			for stage in resource.stages:
				var script: Script = SceneContractRead.root_property(stage, &"script")
				scenes.append({"path": stage.resource_path, "sha256": FileAccess.get_sha256(stage.resource_path.get_slice("::", 0)), "script_sha256": FileAccess.get_sha256(script.resource_path) if script != null else ""})
			var fallbacks: Array[Dictionary] = []
			for fallback in resource.fallback_stages:
				var script: Script = SceneContractRead.root_property(fallback, &"script")
				fallbacks.append({"path": fallback.resource_path, "sha256": FileAccess.get_sha256(fallback.resource_path.get_slice("::", 0)), "script_sha256": FileAccess.get_sha256(script.resource_path) if script != null else ""})
			result.editions[resource.edition_id] = {"event": resource.event_id, "stage_ids": resource.stage_ids.duplicate(), "stage_scenes": scenes, "fallback_scenes": fallbacks, "contract_version": resource.contract_version, "path": path}
		elif resource is NPSStageScore:
			var cues: Array[String] = []
			var texts: Dictionary = {}
			for beat: Dictionary in resource.beats:
				cues.append(str(beat.cue))
				texts[str(beat.get("text_id", beat.cue))] = str(beat.body).sha256_text()
			result.scores[path] = {"event": resource.event_id, "map": resource.map_id, "cues": cues, "texts": texts}
	return result

static func compare(before: Dictionary, after: Dictionary) -> Dictionary:
	var result := {"ok": false, "compatible": false, "changes": [], "errors": []}
	if int(before.get("schema_version", 0)) != 1 or int(after.get("schema_version", 0)) != 1:
		result.errors.append("unknown_snapshot_version")
		return result
	if not before.get("ok", false) or not after.get("ok", false):
		result.errors.append("batch_preflight_failed")
		return result
	if before.get("batch_id", "") != after.get("batch_id", ""):
		result.errors.append("batch_identity_mismatch")
		return result
	for section in ["maps", "editions", "scores", "files", "asset_sources"]:
		var old: Dictionary = before.get(section, {})
		var current: Dictionary = after.get(section, {})
		for id: String in old:
			if not current.has(id):
				result.changes.append({"kind": section + "_removed", "id": id, "policy": "revalidate_art_bindings" if section == "asset_sources" else "reject_or_explicit_map_migration" if section == "maps" else "restart_presentation" if section in ["editions", "scores"] else "revalidate_dependencies"})
			elif old[id] != current[id]:
				var policy := "preserve_host"
				if section == "maps": policy = "explicit_map_migration"
				if section == "editions" and (old[id].stage_ids != current[id].stage_ids or old[id].contract_version != current[id].contract_version or old[id].get("stage_scenes", []) != current[id].get("stage_scenes", []) or old[id].get("fallback_scenes", []) != current[id].get("fallback_scenes", [])): policy = "restart_presentation"
				if section == "scores" and (old[id].cues != current[id].cues or old[id].event != current[id].event or old[id].map != current[id].map): policy = "restart_presentation"
				if section == "asset_sources": policy = "revalidate_art_bindings"
				result.changes.append({"kind": section + "_changed", "id": id, "policy": policy})
		for id: String in current:
			if not old.has(id): result.changes.append({"kind": section + "_added", "id": id, "policy": "revalidate_art_bindings" if section == "asset_sources" else "preserve_host"})
	result.ok = true
	result.compatible = true
	for change: Dictionary in result.changes:
		if change.policy != "preserve_host": result.compatible = false
	return result

static func migrate_copy(source_path: String, output_path: String, mappings: Dictionary) -> Dictionary:
	if source_path == output_path or not output_path.begins_with("user://content-upgrades/") or output_path.contains("..") or FileAccess.file_exists(output_path):
		return {"ok": false, "error": "new_isolated_output_required"}
	var original := ResourceLoader.load(source_path, "", ResourceLoader.CACHE_MODE_IGNORE) as SaveFileManager
	if original == null or original.game_data == null:
		return {"ok": false, "error": "save_unreadable"}
	var before := FileAccess.get_sha256(source_path)
	var old_path := str(original.game_data.level)
	if not mappings.has(old_path) or not mappings[old_path] is Dictionary:
		return {"ok": false, "error": "explicit_map_mapping_required", "source_sha256": before}
	var mapping: Dictionary = mappings[old_path]
	var target := str(mapping.get("path", ""))
	if not target.begins_with("res://content/production/") or target.contains("..") or not ResourceLoader.exists(target):
		return {"ok": false, "error": "target_missing", "source_sha256": before}
	var scene := load(target) as PackedScene
	if scene == null: return {"ok": false, "error": "target_not_scene"}
	var profile: Variant = SceneContractRead.root_property(scene, "map_profile")
	if not profile is FRMContentMapProfile or not profile.validation_error().is_empty() or str(mapping.get("arrival", "")) != String(profile.arrival_marker):
		return {"ok": false, "error": "arrival_contract_mismatch", "source_sha256": before}
	var copy := original.duplicate(true) as SaveFileManager
	if not copy.player_data.has(1): return {"ok": false, "error": "player_missing"}
	copy.game_data.level = target
	copy.player_data[1].position = profile.anchors[profile.arrival_anchor_id]
	var campaign_key := "/root/Level/FRMCampaignState"
	if not copy.nodes_data.has(campaign_key): copy.nodes_data[campaign_key] = {}
	if not copy.nodes_data[campaign_key] is Dictionary:
		return {"ok": false, "error": "campaign_state_unreadable", "source_sha256": before}
	copy.nodes_data[campaign_key]["last_map_id"] = String(profile.map_id)
	DirAccess.make_dir_recursive_absolute(output_path.get_base_dir())
	var error := ResourceSaver.save(copy, output_path)
	return {"ok": error == OK and before == FileAccess.get_sha256(source_path), "error": error, "source_sha256": before, "output_path": output_path, "output_sha256": FileAccess.get_sha256(output_path) if error == OK else ""}
