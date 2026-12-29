extends Node

var passed := 0
var failed := 0

func check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		push_error("PRESENTATION_RECOVERY_FAIL " + label)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func _run() -> void:
	var phase := "writer"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("phase="):
			phase = arg.trim_prefix("phase=")
	SaveFileManager.test_save_file_path = "user://gv001-presentation-process.tres"
	if phase == "writer":
		DataManager.reset_file_data()
		var file: SaveFileManager = DataManager.get_file_data()
		file.game_data = DataGame.new()
		file.game_data.level = "res://scenes/levels/frm_han_village.tscn"
	else:
		check("fresh process finds real persisted save", SaveFileManager.save_file_exists())
		DataManager.load_file_data()
	var conductor := NPSConductor.new()
	add_child(conductor)
	conductor.set_presentation_context({"map_id": "frm_map_shenshou_valley"})
	var definition := load("res://resources/performances/assessment-technical.tres") as NPSPerformanceDefinition
	check("bound Host event begins", conductor.begin_bound_catalog_presentation(definition))
	if conductor.current != null:
		if phase == "writer":
			conductor.current.call("_advance")
			check("writer reaches second authored cue", conductor.current.capture_presentation_checkpoint().get("cue_id") == "formula_assessment_han")
			check("checkpoint persisted successfully", conductor.checkpoint_persist_error == OK)
			conductor.abort_all()
		else:
			check("new process resumes exact stable cue instead of first beat", conductor.current.capture_presentation_checkpoint().get("cue_id") == "formula_assessment_han")
			conductor.skip_all()
			await get_tree().process_frame
			var file: SaveFileManager = DataManager.get_file_data()
			check("skip produces one durable Host outcome", file.nps_activations[definition.event_id].get("status") == "committed")
			var before := FileAccess.get_file_as_bytes(SaveFileManager.get_save_file_path())
			conductor.set_presentation_context({"map_id": "frm_map_shenshou_valley"})
			var replacement := load("res://resources/performances/assessment-replacement.tres") as NPSPerformanceDefinition
			check("committed event replays with replacement edition", conductor.replay_bound_catalog_presentation(replacement, definition.event_id))
			if conductor.current != null:
				check("replacement is visibly consumed", (conductor.current.get_node("TechnicalEdition") as Label).text == (replacement.media[0] as NPSStageMedia).edition_caption)
				conductor.skip_all()
				await get_tree().process_frame
			check("replay keeps durable save bytes unchanged", FileAccess.get_file_as_bytes(SaveFileManager.get_save_file_path()) == before)
	conductor.queue_free()
	await get_tree().process_frame
	SaveFileManager.test_save_file_path = ""
	print("PRESENTATION_RECOVERY_RESULT phase=", phase, " passed=", passed, " failed=", failed)
	get_tree().quit(0 if failed == 0 else 1)
