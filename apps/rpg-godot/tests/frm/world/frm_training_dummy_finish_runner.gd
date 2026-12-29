extends Node
## Exercises the CH0006 target's final straw reaction against the current HUD version.

const DUMMY_SCENE := preload("res://scenes/levels/frm_training_dummy.tscn")

var _passed := 0
var _failed := 0

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	get_viewport().size = Vector2i(640, 360)
	var dummy := DUMMY_SCENE.instantiate() as FRMTrainingDummy
	dummy.position = Vector2(320, 180)
	add_child(dummy)
	await get_tree().process_frame
	dummy.set_practice_gear_ready(true)
	var health := dummy.get_node("HealthController") as HealthController
	_check("fresh target has full health and no finish animation",
		health.hp == 3 and float(dummy.get("_finish_settle_elapsed")) < 0.0)
	for hit in range(3):
		health.change_hp(-1, "final straw presentation runner")
		await get_tree().process_frame
		if hit < 2:
			await get_tree().create_timer(health.recovery_time + 0.02).timeout
	_check("third actual health change triggers the final local animation",
		health.hp == 0 and is_equal_approx(float(dummy.get("_finish_settle_elapsed")), 0.0))
	dummy.set_basic_practice_completed(true)
	dummy.call("_process", 0.31)
	_check("straw-fiber animation advances while HP remains defeated",
		float(dummy.get("_finish_settle_elapsed")) > 0.3 and health.hp == 0)
	await _capture(dummy)
	dummy.call("_process", 0.31)
	_check("target settles in a slumped pose without changing HP",
		is_equal_approx(float(dummy.get("_finish_settle_elapsed")), FRMTrainingDummy.FINISH_SETTLE_SECONDS)
		and health.hp == 0)
	print("FRM_TRAINING_DUMMY_FINISH_RESULT passed=%d failed=%d" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)

func _capture(_dummy: FRMTrainingDummy) -> void:
	var capture_dir := OS.get_environment("FRM_DUMMY_CAPTURE_DIR")
	if capture_dir.is_empty():
		return
	await get_tree().process_frame
	var texture := get_viewport().get_texture()
	if texture == null:
		_check("window viewport exists for finish capture", false)
		return
	var image := texture.get_image()
	if image == null or image.is_empty():
		_check("window image exists for finish capture", false)
		return
	var path := capture_dir.path_join("training-dummy-final-hit.png")
	_check("window capture saves final practice hit", image.save_png(path) == OK)

func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("FRM_TRAINING_DUMMY_FINISH_PASS ", label)
	else:
		_failed += 1
		push_error("FRM_TRAINING_DUMMY_FINISH_FAIL " + label)
