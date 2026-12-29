extends "res://tests/frm/world/frm_opening_training_level_runner.gd"
## Reuse the normal title/Host helpers; only prerequisite is a synthetic receipt.
func _ready() -> void:
	_run.call_deferred()

func _run() -> void:
	SaveFileManager.test_save_file_path = "user://type-practice-host.tres"
	DataManager.reset_file_data()
	var title := await _open_start_screen()
	if title != null:
		title.start_level = "res://content/production/type-engine/practice-world.tscn"
		var transition: Dictionary = await _invoke_title_callback(title, "_on_new_game_button_up")
		var level := transition.get("scene") as FRMWorldLevel
		check("normal world initialized", level != null and await _wait_for_campaign_initialization(level))
		if level != null:
			var station := level.get_node("TechnicalPractice/Station") as FRMPracticeStation
			check("authored world_path binds existing Host", station._world == level and station._conductor != null)
			var player := Globals.get_player(1) as PlayerEntity
			var original_input := player.input_enabled
			station.begin()
			check("local practice owns bounded input lease", not player.input_enabled)
			station.breath(true)
			station.breath(false)
			check("completion restores original input", player.input_enabled == original_input)
			check("live missing prerequisite refuses request", not station.request_result())
			var owner: SaveFileManager = DataManager.get_file_data()
			check("synthetic legitimate prerequisite", _commit_approved_story_event(owner, "frm_event_qixuan_admission_trial"))
			check("practice never writes target receipt", NPSOutcomeLedger.new(owner).committed_event_count("frm_event_formula_assessment") == 0)
			check("second consumer requests actual Stage", station.request_result())
			check("inflight duplicate refused", not station.request_result())
			var conductor := level.get_node("NPSConductor") as NPSConductor
			check("Bridge Conductor Host settles once", await _finish_story_event(level, conductor, "frm_event_formula_assessment", "frm.story.formula_assessment.completed"))
			check("return releases request", station.session.pending_event.is_empty())
			check("completed event can request readonly replay", station.request_result())
			check("replay returns without second receipt", await _finish_story_event(level, conductor, "frm_event_formula_assessment", "frm.story.formula_assessment.completed"))
	else:
		check("title available", false)
	if get_tree().current_scene != null and get_tree().current_scene != self:
		get_tree().current_scene.queue_free()
		await get_tree().process_frame
	SaveFileManager.test_save_file_path = ""
	print("TYPE_PRACTICE_HOST_RESULT passed=", checks - failures.size(), " failed=", failures.size())
	get_tree().quit(0 if failures.is_empty() else 1)
