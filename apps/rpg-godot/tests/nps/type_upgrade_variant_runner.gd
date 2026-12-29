extends Node
## Each invocation gets a fresh profile and reads an immutable M0 save fixture.
var passed := 0
var failed := 0
func check(label: String, value: bool) -> void:
	if value: passed += 1
	else:
		failed += 1
		push_error("TYPE_UPGRADE_VARIANT_FAIL " + label)
func _ready() -> void:
	_run.call_deferred()
func _run() -> void:
	var variant := "material"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("variant="): variant = argument.trim_prefix("variant=")
	var fixture := "res://tests/fixtures/type-production/old-checkpoint.tres"
	var original_hash := FileAccess.get_sha256(fixture)
	SaveFileManager.test_save_file_path = "user://upgrade-variant.tres"
	check("copy old immutable save", ResourceSaver.save(load(fixture), SaveFileManager.get_save_file_path()) == OK)
	DataManager.load_file_data()
	var definition := (load("res://resources/performances/assessment-technical.tres") as NPSPerformanceDefinition).duplicate(true) as NPSPerformanceDefinition
	var stage := definition.stages[0].instantiate() as NPSStage
	var score := (stage.get("score") as NPSStageScore).duplicate(true) as NPSStageScore
	var expected_cue := "formula_assessment_han"
	match variant:
		"material":
			score.beats[1].body = "技术文本更新 · 不改变事件结果"
		"cue":
			score.beats[1].cue = "technical_renamed_cue"
			expected_cue = str(score.beats[0].cue)
		"stage":
			# A new introductory Stage moves the old Stage to index 1. Author explicitly
			# versions the edition as required by the compatibility restart policy.
			definition.stage_ids = ["technical_intro_stage", definition.stage_ids[0]]
			definition.edition_id = "technical-reordered-v2"
			expected_cue = str(score.beats[0].cue)
		"edition":
			definition.edition_id = "technical-upgrade-v2"
			expected_cue = str(score.beats[0].cue)
		"unknown": definition.contract_version = 99
		"missing": definition.stages[0] = null
		_:
			check("known bounded variant", false)
	stage.set("score", score)
	var packed := PackedScene.new()
	check("pack altered presentation", packed.pack(stage) == OK)
	stage.free()
	if variant != "missing": definition.stages[0] = packed
	if variant == "stage":
		definition.stages.append(packed)
		if not definition.media.is_empty(): definition.media.append(definition.media[0])
		if not definition.fallback_stages.is_empty(): definition.fallback_stages.append(packed)
	var conductor := NPSConductor.new()
	add_child(conductor)
	conductor.set_presentation_context({"map_id": "frm_map_shenshou_valley"})
	var before := FileAccess.get_sha256(SaveFileManager.get_save_file_path())
	var started := conductor.begin_bound_catalog_presentation(definition)
	if variant in ["unknown", "missing"]:
		check("invalid content refuses activation", not started and not conductor.active)
		check("refusal leaves copy bytes unchanged", before == FileAccess.get_sha256(SaveFileManager.get_save_file_path()))
	else:
		check("changed edition starts", started and conductor.current != null)
		if conductor.current != null:
			check("resume or restart uses declared cue", conductor.current.capture_presentation_checkpoint().get("cue_id") == expected_cue)
			conductor.skip_all()
			await get_tree().process_frame
			check("Host resolves once", NPSOutcomeLedger.new(DataManager.get_file_data()).committed_event_count(definition.event_id) == 1)
			var committed_hash := FileAccess.get_sha256(SaveFileManager.get_save_file_path())
			check("changed edition readonly replay starts", conductor.replay_bound_catalog_presentation(definition, definition.event_id))
			conductor.skip_all()
			await get_tree().process_frame
			check("readonly replay preserves bytes", committed_hash == FileAccess.get_sha256(SaveFileManager.get_save_file_path()))
	check("M0 original bytes unchanged", original_hash == FileAccess.get_sha256(fixture))
	conductor.queue_free()
	await get_tree().process_frame
	SaveFileManager.test_save_file_path = ""
	print("TYPE_UPGRADE_VARIANT_RESULT variant=", variant, " passed=", passed, " failed=", failed)
	get_tree().quit(0 if failed == 0 else 1)
