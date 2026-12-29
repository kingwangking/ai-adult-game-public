extends Node
var passed := 0
var failed := 0
func check(label: String, value: bool) -> void:
	if value: passed += 1
	else:
		failed += 1
		push_error("TYPE_STAGE_FAIL " + label)
func _ready() -> void:
	call_deferred("_run")
func _run() -> void:
	var bad := (load("res://resources/performances/compositions/assessment.tscn") as PackedScene).instantiate() as NPSStageComposition
	bad.cue_roles = {"invalid_cue": "undeclared_role"}
	var bad_scene := PackedScene.new()
	bad_scene.pack(bad)
	check("unknown role rejected before playback", NPSStageComposition.scene_validation_error(bad_scene).begins_with("composition_cue_role_unknown"))
	bad.cue_roles = {}
	bad.camera_path = NodePath("MissingCamera")
	bad_scene = PackedScene.new()
	bad_scene.pack(bad)
	check("missing camera rejected before playback", NPSStageComposition.scene_validation_error(bad_scene) == "composition_camera_path_invalid")
	bad.free()
	for name in ["formula_assessment", "first_layer_recovery"]:
		var stage := (load("res://scenes/nps/frm_%s.tscn" % name) as PackedScene).instantiate() as NPSStage
		var score := (stage.get("score") as NPSStageScore).duplicate(true) as NPSStageScore
		var first: Dictionary = score.beats[0]
		score.text_bindings.entries[str(first.text_id)] = {"source_sha256": str(first.body).sha256_text(), "voices": {TranslationServer.get_locale(): load("res://scenes/nps/original_motif.wav")}}
		stage.set("score", score)
		add_child(stage)
		stage.prepare({"token": "composition-test", "event_id": "frm_event_" + name, "map_id": "frm_map_shenshou_valley"}, null, {})
		check("existing event prepares", stage.state == "ready")
		var view := stage.get_node_or_null("CompositionView") as SubViewportContainer
		check("composition isolated from world camera", view != null and view.get_child(0) is SubViewport)
		stage.play_stage()
		var voice := stage.get_node("BoundVoice") as AudioStreamPlayer
		check("old audio bound through stable text ID", voice.playing)
		stage.pause_stage()
		check("bound voice pauses", voice.stream_paused)
		stage.resume_stage()
		# Real readers can pause after the finite camera tween has completed.
		await get_tree().create_timer(0.7).timeout
		var settled_cue := str(stage.capture_presentation_checkpoint().get("cue_id", ""))
		stage.pause_stage()
		stage.resume_stage()
		check("settled camera resumes without replaying an expired tween", stage.state == "playing" and str(stage.capture_presentation_checkpoint().get("cue_id", "")) == settled_cue)
		check("bound voice resumes", not voice.stream_paused)
		stage.get_node("Continue").grab_focus()
		await get_tree().process_frame
		var accept := InputEventKey.new()
		accept.keycode = KEY_ENTER
		accept.physical_keycode = KEY_ENTER
		accept.pressed = true
		Input.parse_input_event(accept)
		await get_tree().process_frame
		accept.pressed = false
		Input.parse_input_event(accept)
		await get_tree().process_frame
		accept = null
		check("one accept press-release advances exactly one cue", stage.capture_presentation_checkpoint().get("cue_id") == score.beats[1].cue)
		stage.call("_advance")
		var cue := str(stage.capture_presentation_checkpoint().get("cue_id", ""))
		stage.pause_stage()
		stage.call("_advance")
		check("paused cue stable", stage.state == "paused" and stage.capture_presentation_checkpoint().get("cue_id") == cue)
		stage.resume_stage()
		stage.apply_presentation_preferences(true)
		check("composition responds to reduced motion", stage.reduced_motion)
		stage.skip_stage()
		stage.cleanup_stage()
		check("viewport and voice cleaned", stage.get_node_or_null("CompositionView") == null and not (stage.get_node("BoundVoice") as AudioStreamPlayer).playing)
		stage.queue_free()
		await get_tree().process_frame
	# AudioServer releases stopped playback on its own mixing cycle, even headless.
	await get_tree().create_timer(0.1).timeout
	print("TYPE_STAGE_COMPOSITION_RESULT passed=", passed, " failed=", failed)
	get_tree().quit(0 if failed == 0 else 1)
