extends Node

const SCORE_PATH := "res://resources/performances/scores/first-layer-recovery.tres"
const STAGE_PATH := "res://scenes/nps/frm_first_layer_recovery.tscn"
const EVENT_ID := "frm_event_first_layer_recovery"
const MAP_ID := "frm_map_shenshou_valley"

var passed := 0
var failed := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()


func _run() -> void:
	var base := load(SCORE_PATH) as NPSStageScore
	_check("first-layer score loads and validates", base != null and base.validation_error().is_empty())
	if base == null:
		_finish()
		return
	_check("first-layer score uses a non-empty return label", not base.return_label.strip_edges().is_empty())

	var duplicate_cue := base.duplicate(true) as NPSStageScore
	duplicate_cue.beats = duplicate_cue.beats.duplicate(true)
	duplicate_cue.beats[1]["cue"] = duplicate_cue.beats[0]["cue"]
	_check("duplicate cue is rejected", duplicate_cue.validation_error() == "score_cue_invalid")

	var missing_body := _clone_with_changed_beat("body", null)
	missing_body.beats[0].erase("body")
	_check("missing body is rejected", missing_body.validation_error() == "score_body_invalid")

	var illegal_visual := _clone_with_changed_beat("visual", "unregistered_visual")
	_check("custom composition is independent from legacy visual enum", illegal_visual.validation_error().is_empty())
	illegal_visual.composition_scene = null
	_check("unregistered visual is rejected", illegal_visual.validation_error() == "score_visual_invalid")

	var nonfinite_focus := _clone_with_changed_beat("focus_x", NAN)
	_check("non-finite focus is rejected", nonfinite_focus.validation_error() == "score_focus_invalid")

	var missing_focus := _clone_with_changed_beat("focus_x", null)
	missing_focus.beats[0].erase("focus_x")
	_check("missing focus is not replaced by a camera default", missing_focus.validation_error() == "score_focus_invalid")

	var nonfinite_zoom := _clone_with_changed_beat("zoom", NAN)
	_check("non-finite zoom is rejected", nonfinite_zoom.validation_error() == "score_zoom_invalid")

	var missing_zoom := _clone_with_changed_beat("zoom", null)
	missing_zoom.beats[0].erase("zoom")
	_check("missing zoom is not replaced by a camera default", missing_zoom.validation_error() == "score_zoom_invalid")

	var empty_return := base.duplicate(true) as NPSStageScore
	empty_return.return_label = "  "
	_check("blank return label is rejected", empty_return.validation_error() == "score_return_label_invalid")

	await _check_stage_rejection("wrong event", "frm_event_other", MAP_ID, base, "frm_event_mismatch")
	await _check_stage_rejection("wrong map", EVENT_ID, "frm_map_other", base, "frm_map_mismatch")
	await _check_stage_rejection("invalid score", EVENT_ID, MAP_ID, empty_return,
		"score_invalid:score_return_label_invalid")
	await _check_stage_rejection("missing focus score", EVENT_ID, MAP_ID, missing_focus,
		"score_invalid:score_focus_invalid")
	var candidate_route := base.duplicate(true) as NPSStageScore
	candidate_route.event_id = "frm_event_candidate_route"
	candidate_route.map_id = "frm_map_candidate_route"
	candidate_route.return_label = "回到候选地图"
	await _check_stage_accepts_score_clone(candidate_route)
	_finish()


func _clone_with_changed_beat(key: String, value: Variant) -> NPSStageScore:
	var candidate := load(SCORE_PATH).duplicate(true) as NPSStageScore
	candidate.beats = candidate.beats.duplicate(true)
	candidate.beats[0][key] = value
	return candidate


func _check_stage_rejection(label: String, event_id: String, map_id: String,
		candidate_score: NPSStageScore, expected_reason: String) -> void:
	var packed := load(STAGE_PATH) as PackedScene
	var stage := packed.instantiate() as NPSStage if packed != null else null
	_check(label + " stage scene loads", stage != null)
	if stage == null:
		return
	if candidate_score != null:
		stage.set("score", candidate_score)
	add_child(stage)
	await get_tree().process_frame
	var failure_reasons: Array[String] = []
	var ready_tokens: Array[String] = []
	stage.stage_failed.connect(func(reason: String, _token: String) -> void: failure_reasons.append(reason))
	stage.ready_for_play.connect(func(token: String) -> void: ready_tokens.append(token))
	stage.prepare({"event_id": event_id, "map_id": map_id, "token": "score-rejection"}, null, {})
	_check(label + " is rejected for the expected reason",
		failure_reasons == [expected_reason])
	_check(label + " never enters ready or emits ready_for_play",
		stage.state != "ready" and ready_tokens.is_empty())
	stage.cleanup_stage()
	stage.queue_free()
	await get_tree().process_frame


func _check_stage_accepts_score_clone(candidate_score: NPSStageScore) -> void:
	var packed := load(STAGE_PATH) as PackedScene
	var stage := packed.instantiate() as NPSStage if packed != null else null
	_check("score clone stage scene loads", stage != null)
	if stage == null:
		return
	stage.set("score", candidate_score)
	add_child(stage)
	await get_tree().process_frame
	stage.prepare({"event_id": candidate_score.event_id, "map_id": candidate_score.map_id,
		"token": "score-clone"}, null, {})
	_check("same Stage accepts a valid score clone with a new event and map",
		candidate_score.validation_error().is_empty() and stage.state == "ready")
	if stage.state == "ready":
		stage.set("_beat", candidate_score.beats.size() - 1)
		stage.call("_refresh")
		var next_button := stage.get_node_or_null("Continue") as Button
		_check("score clone supplies the final map return label",
			next_button != null and next_button.text == candidate_score.return_label)
	else:
		_check("score clone supplies the final map return label", false)
	stage.cleanup_stage()
	stage.queue_free()
	await get_tree().process_frame


func _check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		push_error("PERFORMANCE_SCORE_FAIL " + label)


func _finish() -> void:
	print("PERFORMANCE_SCORE_RESULT passed=%d failed=%d" % [passed, failed])
	get_tree().quit(0 if failed == 0 else 1)
