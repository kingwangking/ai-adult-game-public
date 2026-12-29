extends Node
## Focused render check for the final CH0005 Qixuan placement tableau.

var _passed := 0
var _failures: Array[String] = []

func _ready() -> void:
	call_deferred("_run")

func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("QIXUAN_VALLEY_ARRIVAL_PASS ", label)
	else:
		_failures.append(label)
		push_error("QIXUAN_VALLEY_ARRIVAL_FAIL " + label)

func _run() -> void:
	get_viewport().size = Vector2i(640, 360)
	var packed := load("res://scenes/nps/frm_qixuan_admission_trial.tscn") as PackedScene
	_check("existing Qixuan NPS scene loads", packed != null)
	if packed == null:
		_finish()
		return
	var stage := packed.instantiate() as NPSStage
	_check("the arrival remains an NPS Stage", stage != null)
	if stage == null:
		_finish()
		return
	add_child(stage)
	await get_tree().process_frame
	stage.prepare({"event_id": "frm_event_qixuan_admission_trial", "token": "local:valley-arrival"}, null, {})
	stage.play_stage()
	_check("stage enters normal playback", stage.state == "playing")
	stage.set("_beat", 2)
	stage.set("_placement_elapsed", 0.0)
	stage.call("_refresh")
	var duration := float(stage.get_script().get("ARRIVAL_SETTLE_DURATION"))
	stage.call("_process", duration * 0.55)
	var progress := float(stage.call("_placement_progress"))
	_check("the final valley tableau runs its local arrival beat", progress > 0.5 and progress < 1.0)
	_check("the existing story remains the fixed named-disciple placement", (stage.get_node("Story") as Label).text.contains("记名弟子") and (stage.get_node("Story") as Label).text.contains("神手谷"))
	if not OS.get_environment("FRM_QIXUAN_CAPTURE_DIR").is_empty():
		await RenderingServer.frame_post_draw
		_capture("qixuan-valley-arrival.png")
	stage.call("_process", duration)
	_check("arrival settles without changing the beat or outcome", is_equal_approx(float(stage.call("_placement_progress")), 1.0) and int(stage.get("_beat")) == 2 and stage.state == "playing")
	stage.pause_stage()
	_check("pause disables examination, advance and skip controls", stage.state == "paused"
		and (stage.get_node("Inspect") as Button).disabled
		and (stage.get_node("Advance") as Button).disabled
		and (stage.get_node("Skip") as Button).disabled)
	stage.resume_stage()
	_check("resume restores the available stage controls", stage.state == "playing"
		and not (stage.get_node("Inspect") as Button).disabled
		and not (stage.get_node("Advance") as Button).disabled
		and not (stage.get_node("Skip") as Button).disabled)
	if not OS.get_environment("FRM_QIXUAN_CAPTURE_DIR").is_empty():
		await RenderingServer.frame_post_draw
		_capture("qixuan-valley-arrival-settled.png")
	stage.cleanup_stage()
	stage.queue_free()
	await get_tree().process_frame
	_finish()

func _capture(filename: String) -> void:
	var capture_dir := OS.get_environment("FRM_QIXUAN_CAPTURE_DIR")
	if capture_dir.is_empty():
		return
	DirAccess.make_dir_recursive_absolute(capture_dir)
	var image := get_viewport().get_texture().get_image()
	var path := capture_dir.path_join(filename)
	var result := image.save_png(path)
	_check("640x360 rendered frame is saved", result == OK and image.get_width() == 640 and image.get_height() == 360)
	print("QIXUAN_VALLEY_ARRIVAL_CAPTURE ", path, " ", image.get_width(), "x", image.get_height())

func _finish() -> void:
	print("QIXUAN_VALLEY_ARRIVAL_RESULT passed=", _passed, " failed=", _failures.size())
	get_tree().quit(1 if not _failures.is_empty() else 0)
