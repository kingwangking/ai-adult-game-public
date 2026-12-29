extends Node
## New Game -> catalog Stage -> Host settlement -> Continue/replay integration probe.

const AUDIO_EXIT_QUIESCENCE = preload("res://tests/support/audio_exit_quiescence.gd")

var passed: int = 0
var failed: Array[String] = []

func check(label: String, ok: bool) -> void:
	if ok:
		passed += 1
		print("FRM_CONDUCTOR_PASS ", label)
	else:
		failed.append(label)
		push_error("FRM_CONDUCTOR_FAIL " + label)

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	SaveFileManager.test_save_file_path = "user://frm-conductor-continue.tres"
	var path: String = SaveFileManager.get_save_file_path()
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DataManager.reset_file_data()
	var level_scene := load("res://scenes/levels/Level.tscn") as PackedScene
	var departure_scene := load("res://scenes/nps/frm_departure_from_home.tscn") as PackedScene
	check("original RPG Level and authored departure Stage load", level_scene != null and departure_scene != null)
	if level_scene == null or departure_scene == null:
		_finish()
		return
	var level := level_scene.instantiate()
	get_tree().root.add_child(level)
	for _i in range(8):
		await get_tree().process_frame
	var conductor := level.get_node_or_null("NPSConductor") as NPSConductor
	check("real Level exposes its existing NPS conductor", conductor != null)
	if conductor == null:
		_finish()
		return
	check("first story event starts through the author catalog",
		conductor.begin_catalog_presentation("frm_event_departure_from_home",
			"frm_event_departure_from_home", [departure_scene]))
	var owner: SaveFileManager = DataManager.get_file_data()
	check("first New Game event saves the current Level path before Host activation",
		owner != null and owner.game_data != null and owner.game_data.level == level.scene_file_path)
	conductor.skip_all()
	for _i in range(8):
		await get_tree().process_frame
	check("normal Stage skip commits the approved story-only Host flag",
		not conductor.active and owner.game_data.quest_state.get("frm.story.departure.completed", {}).get("status") == "completed"
		and NPSOutcomeLedger.new(owner).committed_event_count("frm_event_departure_from_home") == 1)
	check("Host story completion never changes player XP or inventory",
		owner.player_data.get(1) != null and owner.player_data[1].experience == 0
		and owner.player_data[1].inventory.is_empty())
	DataManager.load_file_data()
	var restored: SaveFileManager = DataManager.get_file_data()
	var ledger := NPSOutcomeLedger.new(restored)
	check("Continue reload retains the Level route and story flag",
		restored.game_data.level == level.scene_file_path
		and restored.game_data.quest_state.get("frm.story.departure.completed", {}).get("status") == "completed"
		and ledger.replay_receipt("frm_event_departure_from_home").get("code") == "readonly_replay")
	var ui_scene := load("res://scenes/ui/player_rpg_ui.tscn") as PackedScene
	var ui := ui_scene.instantiate() as CanvasLayer if ui_scene != null else null
	check("Continue can open the reusable RPG UI for its saved event", ui != null)
	if ui != null:
		get_tree().root.add_child(ui)
		await get_tree().process_frame
		ui.call("refresh")
		check("settled departure becomes available in the story replay journal",
			ui.call("open_page", "story")
			and not (ui.find_child("ReplayDepartureButton", true, false) as Button).disabled)
		var replay_requests: Array[String] = []
		ui.connect("story_replay_requested", func(event_id: String) -> void: replay_requests.append(event_id))
		(ui.find_child("ReplayDepartureButton", true, false) as Button).pressed.emit()
		check("journal requests only the saved stable EventId", replay_requests == ["frm_event_departure_from_home"])
		ui.call("close_page")
	check("committed performance replays on the existing conductor in read-only mode",
		conductor.replay_host_presentation("frm_event_departure_from_home", [departure_scene]))
	conductor.skip_all()
	for _i in range(6):
		await get_tree().process_frame
	check("replay completes without changing its one committed flag",
		not conductor.active
		and ledger.committed_event_count("frm_event_departure_from_home") == 1
		and restored.game_data.quest_state.size() == 1)
	if ui != null:
		ui.queue_free()
	level.queue_free()
	await get_tree().process_frame
	_finish()

func _finish() -> void:
	await AUDIO_EXIT_QUIESCENCE.stop_and_drain(get_tree())
	print("FRM_CONDUCTOR_RESULT passed=", passed, " failed=", failed.size())
	get_tree().quit(0 if failed.is_empty() else 2)
