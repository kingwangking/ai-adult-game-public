extends Node
var passed := 0
var failed := 0
func check(label: String, value: bool) -> void:
	if value: passed += 1
	else:
		failed += 1
		push_error("TYPE_UPGRADE_FAIL " + label)
func _ready() -> void:
	call_deferred("_run")
func _run() -> void:
	for id in ["b1", "b2", "b3"]:
		var batch := load("res://content/production/type-engine/%s.tres" % id) as ContentProductionBatch
		var receipt := ContentProductionPreflight.new().validate(batch)
		check("batch " + id + " preflight: " + JSON.stringify(receipt.errors), receipt.ok)
	var before := ContentProductionCompatibility.snapshot(load("res://content/production/type-engine/b3.tres"))
	check("identical batch compatible", ContentProductionCompatibility.compare(before, before).compatible)
	var material := before.duplicate(true)
	material.files["technical-paper"] = "changed-hash"
	check("pure material change preserves Host", ContentProductionCompatibility.compare(before, material).compatible)
	var cue := before.duplicate(true)
	var score_path: String = cue.scores.keys()[0]
	cue.scores[score_path].cues = ["renamed_cue"]
	check("cue replacement needs presentation restart", not ContentProductionCompatibility.compare(before, cue).compatible)
	var stage_order := before.duplicate(true)
	var edition: String = stage_order.editions.keys()[0]
	stage_order.editions[edition].stage_ids = ["reordered_stage"]
	check("Stage change needs restart", not ContentProductionCompatibility.compare(before, stage_order).compatible)
	var scene_change := before.duplicate(true)
	scene_change.editions[edition].stage_scenes[0].sha256 = "changed-scene-with-stable-id"
	check("Stage contents with unchanged ID needs restart", not ContentProductionCompatibility.compare(before, scene_change).compatible)
	var fallback_change := before.duplicate(true)
	fallback_change.editions[edition].fallback_scenes[0].sha256 = "changed-fallback"
	check("fallback change needs restart", not ContentProductionCompatibility.compare(before, fallback_change).compatible)
	var edition_swap := before.duplicate(true)
	edition_swap.editions.erase(edition)
	check("edition removal needs restart", not ContentProductionCompatibility.compare(before, edition_swap).compatible)
	var unknown := before.duplicate(true)
	unknown.schema_version = 99
	check("unknown version refused", not ContentProductionCompatibility.compare(before, unknown).ok)
	unknown = before.duplicate(true)
	unknown.ok = false
	check("missing dependency refused", not ContentProductionCompatibility.compare(before, unknown).ok)
	var source := "res://tests/fixtures/type-production/old-world.tres"
	var hash := FileAccess.get_sha256(source)
	var original := load(source) as SaveFileManager
	var target := "res://content/production/type-engine/map-a.tscn"
	var mappings := {str(original.game_data.level): {"path": target, "arrival": "ContentMapArrivalA"}}
	var output := "user://content-upgrades/world.tres"
	var migration := ContentProductionCompatibility.migrate_copy(source, output, mappings)
	check("explicit map and arrival migrates a copy", migration.ok)
	var migrated := load(output) as SaveFileManager
	check("Canon and inventory survive migration", migrated != null and migrated.nps_activations == original.nps_activations and migrated.game_data.quest_state == original.game_data.quest_state and migrated.player_data[1].inventory.size() == original.player_data[1].inventory.size())
	check("migration updates saved map identity", migrated.nodes_data["/root/Level/FRMCampaignState"].last_map_id == "frm_map_content_type_a")
	check("old source bytes unchanged", hash == FileAccess.get_sha256(source))
	var sparse := original.duplicate(true) as SaveFileManager
	sparse.nodes_data.erase("/root/Level/FRMCampaignState")
	ResourceSaver.save(sparse, "user://sparse-world.tres")
	check("historical missing campaign node migrates explicitly", ContentProductionCompatibility.migrate_copy("user://sparse-world.tres", "user://content-upgrades/sparse-world.tres", mappings).ok)
	var sparse_migrated := load("user://content-upgrades/sparse-world.tres") as SaveFileManager
	check("missing node gets destination identity", sparse_migrated.nodes_data["/root/Level/FRMCampaignState"].last_map_id == "frm_map_content_type_a")
	check("existing output never overwritten", not ContentProductionCompatibility.migrate_copy(source, output, mappings).ok)
	check("unknown mapping refused without output", not ContentProductionCompatibility.migrate_copy(source, "user://content-upgrades/unknown.tres", {}).ok and not FileAccess.file_exists("user://content-upgrades/unknown.tres"))
	# Real M0 checkpoint: current Conductor resumes it and a completed old receipt stays read-only.
	SaveFileManager.test_save_file_path = "user://type-upgrade-checkpoint.tres"
	for fixture in ["old-checkpoint", "old-completed"]:
		var old_save := load("res://tests/fixtures/type-production/%s.tres" % fixture) as SaveFileManager
		check("old fixture copied", ResourceSaver.save(old_save, SaveFileManager.get_save_file_path()) == OK)
		DataManager.load_file_data()
		var conductor := NPSConductor.new()
		add_child(conductor)
		conductor.set_presentation_context({"map_id": "frm_map_shenshou_valley"})
		var definition := load("res://resources/performances/assessment-technical.tres") as NPSPerformanceDefinition
		var save_hash := FileAccess.get_sha256(SaveFileManager.get_save_file_path())
		if fixture == "old-checkpoint":
			check("old checkpoint starts", conductor.begin_bound_catalog_presentation(definition))
			check("stable cue retained after composition replacement", conductor.current != null and conductor.current.capture_presentation_checkpoint().get("cue_id") == "formula_assessment_han")
			conductor.abort_all()
		else:
			check("old completed replay begins", conductor.replay_bound_catalog_presentation(definition, definition.event_id))
			conductor.skip_all()
			check("old completed replay preserves save bytes", FileAccess.get_sha256(SaveFileManager.get_save_file_path()) == save_hash)
		conductor.queue_free()
		await get_tree().process_frame
	SaveFileManager.test_save_file_path = ""
	print("TYPE_CONTENT_UPGRADE_RESULT passed=", passed, " failed=", failed)
	get_tree().quit(0 if failed == 0 else 1)
