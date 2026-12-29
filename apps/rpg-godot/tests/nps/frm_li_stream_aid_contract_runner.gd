extends Node

const AUDIO_EXIT_QUIESCENCE = preload("res://tests/support/audio_exit_quiescence.gd")
## Typed Stage-contract and failure-closed checks for the Li stream-side scene.

var _passed := 0
var _failures: Array[String] = []

func _ready() -> void:
	call_deferred("_run")

func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("FRM_LI_CONTRACT_PASS ", label)
	else:
		_failures.append(label)
		push_error("FRM_LI_CONTRACT_FAIL " + label)

func _run() -> void:
	var packed: PackedScene = load("res://scenes/nps/frm_li_stream_aid.tscn") as PackedScene
	_check("authored scene loads from the stable path", packed != null)
	if packed == null:
		_finish()
		return

	var invalid_event: NPSStage = packed.instantiate() as NPSStage
	_check("scene root implements the typed NPSStage contract", invalid_event is FRMLiStreamAidStage)
	if invalid_event == null:
		_finish()
		return
	add_child(invalid_event)
	var event_failures: Array[String] = []
	invalid_event.stage_failed.connect(func(reason: String, _token: String) -> void: event_failures.append(reason))
	invalid_event.prepare({"event_id": "wrong_event", "token": "contract:wrong-event"}, null, {})
	_check("unapproved event ID fails closed", event_failures == ["frm_event_mismatch"] and invalid_event.state == "detached")
	invalid_event.queue_free()
	await get_tree().process_frame

	var invalid_map: NPSStage = packed.instantiate() as NPSStage
	add_child(invalid_map)
	var map_failures: Array[String] = []
	invalid_map.stage_failed.connect(func(reason: String, _token: String) -> void: map_failures.append(reason))
	invalid_map.prepare({
		"event_id": "frm_event_li_stream_aid",
		"map_id": "unexpected_map",
		"token": "contract:wrong-map"
	}, null, {})
	_check("unexpected map context fails closed", map_failures == ["frm_map_mismatch"] and invalid_map.state == "detached")
	invalid_map.queue_free()
	await get_tree().process_frame

	var missing_token: NPSStage = packed.instantiate() as NPSStage
	add_child(missing_token)
	var token_failures: Array[String] = []
	missing_token.stage_failed.connect(func(reason: String, _token: String) -> void: token_failures.append(reason))
	missing_token.prepare({"event_id": "frm_event_li_stream_aid"}, null, {})
	_check("missing playback token fails through the shared contract", token_failures == ["no_token"] and missing_token.state == "detached")
	missing_token.queue_free()
	await get_tree().process_frame

	var ready_tokens: Array[String] = []
	var stage: NPSStage = await _make_stage(packed, "contract:valid", ready_tokens)
	if stage == null:
		_finish()
		return
	_check("source provenance declares local-only rights and both chapters",
		FRMLiStreamAidStage.PROVENANCE.get("asset_rights") == "local_internal_unlicensed"
		and FRMLiStreamAidStage.PROVENANCE.get("source_chapter_ids") == ["CH0020", "CH0021"])
	_check("valid event prepares with its exact token", stage.state == "ready" and ready_tokens == ["contract:valid"])
	var cue_ids: Array[String] = []
	var interaction_ids: Array[String] = []
	var outcomes: Array[String] = []
	stage.cue_reached.connect(func(cue: String, _token: String) -> void: cue_ids.append(cue))
	stage.interaction_requested.connect(func(checkpoint: String, _value: String, _token: String) -> void: interaction_ids.append(checkpoint))
	stage.presentation_finished.connect(func(outcome: String, _token: String) -> void: outcomes.append(outcome))
	stage.play_stage()
	_check("prepared Stage starts under the shared lifecycle", stage.state == "playing" and cue_ids == ["stream_distress"])
	_check("local action surface has no generic item or XP grant controls",
		stage.get_node_or_null("Action") is Button and stage.get_node_or_null("Advance") is Button
		and stage.get_node_or_null("Reward") == null and stage.get_node_or_null("XP") == null)
	var skip_button := stage.get_node("Skip") as Button
	_check("visible skip is available to keyboard users while playing",
		skip_button.visible and not skip_button.disabled and skip_button.focus_mode == Control.FOCUS_ALL)
	skip_button.pressed.emit()
	_check("skip remains distinct from successful completion", outcomes == ["skipped"] and stage.state == "skipped")
	_check("skip stops the local soundscape", not stage.get_node("ProceduralSound").playing)
	_check("performance never asks the Host to apply a gameplay checkpoint", interaction_ids.is_empty())
	stage.cleanup_stage()
	stage.cleanup_stage()
	_check("cleanup is repeatable and returns the Stage to detached", stage.state == "detached")
	stage.queue_free()
	await get_tree().process_frame

	var silent: NPSStage = await _make_stage(packed, "contract:silent", [], 0)
	if silent != null:
		silent.play_stage()
		_check("invalid local audio falls back to legible text and code-drawn art",
			silent.get_node("SoundFallback").text.contains("静态画面与字幕")
			and silent.get_node("ProceduralSound").stream == null)
		silent.abort_stage()
		_check("fallback abort is not reported as completion", silent.state == "aborted")
		silent.cleanup_stage()
		silent.queue_free()
		await get_tree().process_frame

	var conductor_packed: PackedScene = load("res://scenes/nps/conductor.tscn") as PackedScene
	var conductor: NPSConductor = conductor_packed.instantiate() as NPSConductor if conductor_packed != null else null
	_check("existing NPSConductor scene loads for the authored Stage", conductor != null)
	if conductor != null:
		add_child(conductor)
		await get_tree().process_frame
		var conductor_outcomes: Array[String] = []
		conductor.ended.connect(func(_event_id: String, outcome: String) -> void: conductor_outcomes.append(outcome))
		_check("existing Conductor can start the proposal event with this Stage scene",
			conductor.start_presentation("frm_event_li_stream_aid", [packed]))
		_check("Conductor supplies the proposal event and receives a playing typed Stage",
			conductor.active and conductor.event_id == "frm_event_li_stream_aid"
			and conductor.current is FRMLiStreamAidStage and conductor.current.state == "playing")
		conductor.abort_all()
		await get_tree().process_frame
		_check("Conductor restores caller pause state after abort", conductor_outcomes == ["aborted"]
			and not conductor.active and not get_tree().paused)
		conductor.queue_free()
		await get_tree().process_frame

	_finish()

func _make_stage(packed: PackedScene, token: String, ready_tokens: Array[String], sample_rate: int = -1) -> NPSStage:
	var stage: NPSStage = packed.instantiate() as NPSStage
	if stage == null:
		_check("stage instance keeps its typed NPSStage root", false)
		return null
	if sample_rate >= 0:
		stage.set("sound_sample_rate", sample_rate)
	add_child(stage)
	stage.ready_for_play.connect(func(ready_token: String) -> void: ready_tokens.append(ready_token))
	stage.prepare({"event_id": "frm_event_li_stream_aid", "token": token}, null, {})
	await get_tree().process_frame
	_check("scene reaches Ready only after valid local preparation", stage.state == "ready")
	return stage

func _finish() -> void:
	await AUDIO_EXIT_QUIESCENCE.stop_and_drain(get_tree())
	print("FRM_LI_CONTRACT_RESULT passed=", _passed, " failed=", _failures.size())
	get_tree().quit(0 if _failures.is_empty() else 2)
