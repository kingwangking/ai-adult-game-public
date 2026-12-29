extends Node
var passed := 0
var failed := 0
const ROOT := "res://content/production/type-engine/preflight-test/"

func check(label: String, value: bool) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		push_error("TYPE_PREFLIGHT_FAIL " + label)

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ROOT)
	var profiles: Array[FRMContentMapProfile] = []
	for index in range(2):
		var profile := (load("res://resources/maps/production/frm/content_map_a.tres") as FRMContentMapProfile).duplicate(true) as FRMContentMapProfile
		profile.map_id = StringName("frm_map_content_preflight_%d" % index)
		profile.targets = [{"id": "message", "label": "Technical message", "anchor_id": &"message", "action_id": &"message", "message": "Old asset consumer"}]
		profile.arrival_marker = StringName("Arrival%d" % index)
		profile.routes = [{"id": "return", "gate": "return_gate", "label": "Return", "anchor_id": &"return", "scene_path": ROOT + "%d.tscn" % (1 - index), "destination_marker": "Arrival%d" % (1 - index)}]
		check("save profile", ResourceSaver.save(profile, ROOT + "%d.tres" % index) == OK)
		var scene_text := '[gd_scene load_steps=3 format=3]\n[ext_resource type="Script" path="res://scripts/frm/frm_content_map.gd" id="1"]\n[ext_resource type="Resource" path="%s%d.tres" id="2"]\n[node name="TechnicalMap" type="Node2D"]\nscript = ExtResource("1")\nmap_profile = ExtResource("2")\n' % [ROOT, index]
		var file := FileAccess.open(ROOT + "%d.tscn" % index, FileAccess.WRITE)
		file.store_string(scene_text)
		file.close()
		profiles.append(load(ROOT + "%d.tres" % index) as FRMContentMapProfile)
	var batch := ContentProductionBatch.new()
	batch.batch_id = "preflight_fixture"
	batch.roots = [ROOT + "0.tscn"]
	batch.entry_scenes = [ROOT + "0.tscn", ROOT + "1.tscn"]
	var validator := ContentProductionPreflight.new()
	var before := FileAccess.get_sha256(ROOT + "0.tres")
	var result := validator.validate(batch)
	check("legal reciprocal routes terminate and pass: " + JSON.stringify(result.errors), result.ok)
	check("reverse dependency has map consumer", result.reverse_dependencies.has(ROOT + "0.tres"))
	check("read-only validation", before == FileAccess.get_sha256(ROOT + "0.tres"))
	profiles[1].arrival_marker = &"WrongArrival"
	profiles[1].map_id = profiles[0].map_id
	batch.roots.append(ROOT + "missing.tres")
	result = validator.validate(batch)
	check("aggregate missing dependency", has_code(result, "dependency_missing"))
	check("aggregate duplicate map", has_code(result, "duplicate_identity"))
	check("aggregate arrival mismatch", has_code(result, "arrival_marker_mismatch"))
	for error: Dictionary in result.errors:
		check("actionable diagnostic", error.has("resource_path") and error.has("field") and error.has("related_id") and not error.hint.is_empty())
	profiles[1].arrival_marker = &"Arrival1"
	profiles[1].map_id = &"frm_map_content_preflight_1"
	batch.roots = [ROOT + "0.tscn"]
	profiles[0].targets.append({"id": "wrong_event", "label": "Negative", "anchor_id": &"event", "action_id": &"story_event", "event_id": "frm_event_first_layer_recovery"})
	check("cross-map Host route rejected", has_code(validator.validate(batch), "event_map_mismatch"))
	profiles[0].targets.pop_back()
	batch.roots.append("res://../escape.tres")
	check("outside path rejected", has_code(validator.validate(batch), "dependency_path_invalid"))
	batch.roots = [ROOT + "0.tscn"]
	check("repair converges", validator.validate(batch).ok)
	var event := "frm_event_candidate_preflight"
	var definition := NPSStoryEventDefinitions.new()
	definition.story_flags[event] = "frm.story.candidate_preflight.completed"
	batch.event_definitions = definition
	var scene := (load("res://scenes/nps/frm_first_layer_recovery.tscn") as PackedScene).instantiate() as NPSStage
	var score := (scene.get("score") as NPSStageScore).duplicate(true) as NPSStageScore
	score.event_id = event
	score.map_id = String(profiles[0].map_id)
	scene.set("score", score)
	var packed := PackedScene.new()
	packed.pack(scene)
	scene.free()
	ResourceSaver.save(packed, ROOT + "candidate-stage.tscn")
	var route := NPSPresentationRoute.new()
	route.event_id = event
	route.map_id = String(profiles[0].map_id)
	route.default_scene_path = ROOT + "candidate-stage.tscn"
	batch.route_registry = NPSPresentationRouteRegistry.new()
	batch.route_registry.routes = [route]
	profiles[0].targets.append({"id": "candidate_event", "label": "Candidate", "anchor_id": &"event", "action_id": &"story_event", "event_id": event})
	var host_before := FileAccess.get_sha256("res://resources/story/approved_story_events.tres")
	result = validator.validate(batch)
	check("candidate route validates without registration: " + JSON.stringify(result.errors), result.ok)
	check("candidate remains absent from live Host", NPSApprovedEventCatalog.get_definition(event).is_empty() and host_before == FileAccess.get_sha256("res://resources/story/approved_story_events.tres"))
	batch.route_registry.routes.append(route)
	check("duplicate candidate routes rejected", has_code(validator.validate(batch), "duplicate_identity"))
	batch.route_registry.routes.pop_back()
	route.default_scene_path = ROOT + "0.tscn"
	check("ordinary world scene rejected as Stage", has_code(validator.validate(batch), "route_scene_not_stage"))
	var station_scene := (load("res://content/production/type-engine/practice-station.tscn") as PackedScene).instantiate() as FRMPracticeStation
	station_scene.profile = station_scene.profile.duplicate(true)
	station_scene.profile.breath_count = 0
	var invalid_station := PackedScene.new()
	invalid_station.pack(station_scene)
	station_scene.free()
	ResourceSaver.save(invalid_station, ROOT + "invalid-station.tscn")
	batch.roots.append(ROOT + "invalid-station.tscn")
	check("embedded gameplay profile validated", has_code(validator.validate(batch), "contract_invalid"))
	var fallback_batch := ContentProductionBatch.new()
	fallback_batch.batch_id = "fallback_negative"
	var fallback_definition := (load("res://resources/performances/assessment-technical.tres") as NPSPerformanceDefinition).duplicate(true) as NPSPerformanceDefinition
	fallback_definition.fallback_stages = [load(ROOT + "0.tscn") as PackedScene]
	ResourceSaver.save(fallback_definition, ROOT + "bad-fallback.tres")
	fallback_batch.roots = [ROOT + "bad-fallback.tres"]
	check("ordinary scene fallback rejected", has_code(validator.validate(fallback_batch), "edition_scene_not_stage"))
	var bad_world := (load("res://content/production/type-engine/practice-world.tscn") as PackedScene).instantiate()
	bad_world.get_node("TechnicalPractice/Station").world_path = NodePath("../../MissingWorld")
	var bad_world_scene := PackedScene.new()
	bad_world_scene.pack(bad_world)
	bad_world.free()
	ResourceSaver.save(bad_world_scene, ROOT + "bad-world.tscn")
	fallback_batch.roots = [ROOT + "bad-world.tscn"]
	check("invalid authored practice World rejected", has_code(validator.validate(fallback_batch), "practice_world_binding_invalid"))
	print("TYPE_CONTENT_PREFLIGHT_RESULT passed=", passed, " failed=", failed)
	get_tree().quit(0 if failed == 0 else 1)

func has_code(result: Dictionary, code: String) -> bool:
	for error: Dictionary in result.errors:
		if error.code == code:
			return true
	return false
