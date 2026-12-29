extends SceneTree
## Focused, state-driven checks for the NON_CANON opening route prototype.
## Optional OPENING_ROUTE_CAPTURE_DIR saves rendered frames; this does not test physical input feel.

const SCENE_PATH := "res://scenes/prototypes/opening_route.tscn"
const CAPTURE_ENV := "OPENING_ROUTE_CAPTURE_DIR"

var failures: Array[String] = []
var debugger: Node


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, label: String) -> void:
	print("CHECK %s %s" % ["PASS" if condition else "FAIL", label])
	if not condition:
		failures.append(label)


func _frames(count: int) -> void:
	for _i in range(count):
		await physics_frame


func _run() -> void:
	root.size = Vector2i(640, 360)
	debugger = root.get_node("Debugger") as Node
	var ordinary_save_path := ProjectSettings.globalize_path("user://save.tres")
	var save_existed := FileAccess.file_exists(ordinary_save_path)
	var save_before := FileAccess.get_file_as_bytes(ordinary_save_path) if save_existed else PackedByteArray()
	var packed := load(SCENE_PATH) as PackedScene
	_check(packed != null, "prototype scene loads")
	if packed == null:
		quit(2)
		return
	var route := packed.instantiate()
	root.add_child(route)
	await process_frame
	_check(not debugger.is_processing_unhandled_key_input(), "global F1/F2 debugger shortcuts are disabled in prototype")
	_check(SaveFileManager.get_save_file_path() == "user://opening-route-prototype/save.tres", "prototype Save path is isolated")
	_check(not route.player.is_in_group("save"), "prototype player is excluded from durable Save group")
	_check(route.player.get_node("StateMachine/move/input_actions").input_actions.is_empty(), "combat/jump listeners are cleared on this instance")
	_check(not route.player.health_controller.hp_bar.visible, "unrelated combat hearts stay out of the climbing HUD")
	_check(Rect2(Vector2.ZERO, Vector2(640, 360)).encloses(route.status.get_global_rect()), "status card remains inside the 640x360 viewport")
	_check(_action_has_physical_key("move_up", KEY_UP) and _action_has_physical_key("move_down", KEY_DOWN)
		and _action_has_physical_key("run", KEY_SHIFT), "HUD arrow/Shift hints match the project InputMap")
	await _capture("01-start.png")

	route.player.global_position = route.CLIMB_BASE
	await _frames(3)
	_check(route._climbing and not route.player.input_enabled, "touching the rock face enters single-owner climb mode")
	Input.action_press("move_up")
	await _frames(45)
	_check(route._climb_progress > 0.15 and route._climb_progress < 0.32, "held Up traverses the contact face continuously")
	await _capture("02-climb.png")
	await _frames(35)
	Input.action_release("move_up")
	var first_progress: float = route._climb_progress
	var first_grip: float = route._grip
	_check(first_progress > 0.37 and first_progress < 0.47, "held Up reaches the secure rest hold")
	_check(absf(route._last_safe_progress - route.SAFE_HOLD_PROGRESS) < 0.01, "reaching the ledge records it as the last secure hold")
	await _frames(30)
	await _capture("03-rest.png")
	await _frames(60)
	_check(route._grip > first_grip, "releasing at the secure hold recovers grip")
	Input.action_press("move_up")
	await _frames(120)
	Input.action_release("move_up")
	await _frames(3)
	_check(not route._climbing and route.landing == 1 and route.player.input_enabled, "rested trace reaches upper lip and restores ordinary movement")
	_check(route._climb_gate_collision.disabled, "successful traversal opens the route beyond the rock face")
	await _capture("05-complete.png")

	var reset := InputEventKey.new()
	reset.pressed = true
	reset.keycode = KEY_R
	route._unhandled_key_input(reset)
	await _frames(2)
	_check(route.landing == 0 and not route._climbing and route.player.global_position == route.START, "R retries the whole local route")
	route.player.global_position = route.CLIMB_BASE
	await _frames(3)
	Input.action_press("move_up")
	var frames_until_slip := 0
	while not route._falling and frames_until_slip < 180:
		await physics_frame
		frames_until_slip += 1
	Input.action_release("move_up")
	_check(route._falling, "a rushed continuous climb reaches its visible slip state")
	await _frames(10)
	_check(route.status.text.contains("回落中"), "fall HUD names the current failure state")
	await _capture("04-fall.png")
	await _frames(20)
	_check(not route._falling and route._climbing and absf(route._climb_progress - route.SAFE_HOLD_PROGRESS) < 0.04, "rushed trace falls back to the last secure hold")
	_check(route._strain > 0.0 and route.elapsed > 4.0, "slip adds temporary strain and a time cost")
	_check(not FileAccess.file_exists("user://opening-route-prototype/save.tres"), "traversal itself writes no isolated Save")
	var save_exists_after := FileAccess.file_exists(ordinary_save_path)
	var save_after := FileAccess.get_file_as_bytes(ordinary_save_path) if save_exists_after else PackedByteArray()
	_check(save_exists_after == save_existed and (not save_existed or save_after == save_before), "ordinary player Save remains byte-identical")
	print("OPENING_ROUTE_RESULT failed=%d progress=%.3f grip=%.3f strain=%.3f elapsed=%.2f frames_until_slip=%d" % [failures.size(), route._climb_progress, route._grip, route._strain, route.elapsed, frames_until_slip])
	route.queue_free()
	await process_frame
	_check(SaveFileManager.test_save_file_path.is_empty(), "prototype restores previous save-path override on exit")
	_check(debugger.is_processing_unhandled_key_input(), "prototype restores global debugger shortcut processing on exit")
	print("OPENING_ROUTE_FINAL failed=%d captures=%s" % [failures.size(), "enabled" if not OS.get_environment(CAPTURE_ENV).is_empty() else "disabled"])
	quit(1 if not failures.is_empty() else 0)


func _capture(filename: String) -> void:
	var capture_dir := OS.get_environment(CAPTURE_ENV)
	if capture_dir.is_empty():
		return
	var directory := ProjectSettings.globalize_path(capture_dir)
	var mkdir_result := DirAccess.make_dir_recursive_absolute(directory)
	_check(mkdir_result == OK or mkdir_result == ERR_ALREADY_EXISTS, "capture directory is available")
	await process_frame
	await RenderingServer.frame_post_draw
	var texture := root.get_texture()
	_check(texture != null, "render viewport exists for " + filename)
	if texture == null:
		return
	var image := texture.get_image()
	var path := directory.path_join(filename)
	_check(image != null and not image.is_empty() and image.get_size() == Vector2i(640, 360)
		and image.save_png(path) == OK, "640x360 graphical frame captured: " + filename)
	print("OPENING_ROUTE_CAPTURE ", path)


func _action_has_physical_key(action: StringName, keycode: Key) -> bool:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey and event.physical_keycode == keycode:
			return true
	return false
