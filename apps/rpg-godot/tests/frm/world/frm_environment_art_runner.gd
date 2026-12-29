extends SceneTree
## Captures two existing FRM map-art backgrounds as route-relevant 640x360 crops.
## The village ambience crop matches the opening camera bounds; this runner still
## does not instantiate the world camera or validate camera-safe bounds.

const MAP_ART_SCRIPT := preload("res://scripts/frm/frm_map_art.gd")
const FRAME_SIZE := Vector2i(640, 360)
const CROP_ORIGIN := Vector2(0, 216)
const VILLAGE_CAMERA_CROP_ORIGIN := Vector2(0, 140)
const VALLEY_RUNOFF_REGION := Rect2i(466, 278, 140, 50)
const VILLAGE_HOME_LIGHT_REGION := Rect2i(96, 85, 40, 42)
const MOUNTAIN_MIST_REGION := Rect2i(32, 17, 122, 34)
const ZONES := [
	{"map_id": "frm_map_shenshou_valley", "name": "valley"},
	{"map_id": "frm_map_caixia_intake_route", "name": "mountain_route"},
]

var passed := 0
var failed := 0
var capture_paths: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var output_dir := "user://w4-a-environment"
	var absolute_output_dir := ProjectSettings.globalize_path(output_dir)
	var directory_result := DirAccess.make_dir_recursive_absolute(absolute_output_dir)
	check("art-crop capture directory is available", directory_result == OK or directory_result == ERR_ALREADY_EXISTS)
	var captures: Array[Image] = []

	for zone: Dictionary in ZONES:
		var viewport := SubViewport.new()
		viewport.size = FRAME_SIZE
		viewport.transparent_bg = false
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(viewport)
		var art := MAP_ART_SCRIPT.new() as Node2D
		art.set("map_id", str(zone["map_id"]))
		art.position = -CROP_ORIGIN
		viewport.add_child(art)
		for _frame in range(3):
			await process_frame
		var viewport_texture := viewport.get_texture()
		if viewport_texture == null:
			push_error("The active renderer cannot provide SubViewport pixels; run this capture with the normal Windows renderer, not --headless.")
			print("W4A_ENVIRONMENT_RESULT passed=%d failed=%d renderer_capture=unavailable" % [passed, failed + 1])
			quit(2)
			return
		var image := viewport_texture.get_image()
		if image == null:
			push_error("The active renderer returned no SubViewport image.")
			print("W4A_ENVIRONMENT_RESULT passed=%d failed=%d renderer_capture=unavailable" % [passed, failed + 1])
			quit(2)
			return
		check(str(zone["map_id"]) + " renders a non-empty 640x360 art crop", not image.is_empty() and image.get_size() == FRAME_SIZE)
		var output_path := ProjectSettings.globalize_path(output_dir + "/" + str(zone["name"]) + "-640x360.png")
		var save_result := image.save_png(output_path)
		check(str(zone["map_id"]) + " art crop is saved", save_result == OK)
		capture_paths.append(output_path)
		captures.append(image)
		root.remove_child(viewport)
		viewport.free()
		viewport_texture = null
		art = null
		image = null
		await process_frame
	await _check_map_art_phase_animation(
		"frm_map_shenshou_valley", CROP_ORIGIN, VALLEY_RUNOFF_REGION,
		"valley spring runoff glints change between ambience phases")
	await _check_map_art_phase_animation(
		"frm_map_rural_village", VILLAGE_CAMERA_CROP_ORIGIN, VILLAGE_HOME_LIGHT_REGION,
		"village home window lighting changes between ambience phases")
	await _check_map_art_phase_animation(
		"frm_map_caixia_intake_route", CROP_ORIGIN, MOUNTAIN_MIST_REGION,
		"intake route ridge mist drifts between ambience phases")

	var distinct_samples := 0
	if captures.size() == 2 and captures[0].get_size() == FRAME_SIZE and captures[1].get_size() == FRAME_SIZE:
		for y in range(0, FRAME_SIZE.y, 3):
			for x in range(0, FRAME_SIZE.x, 3):
				var first := captures[0].get_pixel(x, y)
				var second := captures[1].get_pixel(x, y)
				var difference := absf(first.r - second.r) + absf(first.g - second.g) + absf(first.b - second.b)
				if difference > 0.12:
					distinct_samples += 1
	check("valley and mountain-route art crops are visually distinct", distinct_samples >= 500)
	print("W4A_ENVIRONMENT_RESULT passed=%d failed=%d distinct_samples=%d crop=%dx%d" % [passed, failed, distinct_samples, FRAME_SIZE.x, FRAME_SIZE.y])
	for path in capture_paths:
		print("W4A_ENVIRONMENT_CAPTURE ", path)
	captures.clear()
	quit(0 if failed == 0 else 1)

func _check_map_art_phase_animation(map_id: String, crop_origin: Vector2, region: Rect2i, label: String) -> void:
	var viewport := SubViewport.new()
	viewport.size = FRAME_SIZE
	viewport.transparent_bg = false
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var art := MAP_ART_SCRIPT.new() as Node2D
	art.set("map_id", map_id)
	art.position = -crop_origin
	viewport.add_child(art)
	art.set_process(false)
	art.set("_scene_ambience_phase", 0.0)
	art.queue_redraw()
	for _frame in range(3):
		await process_frame
	var first: Image = viewport.get_texture().get_image() if viewport.get_texture() != null else null
	art.set("_scene_ambience_phase", 0.5)
	art.queue_redraw()
	for _frame in range(3):
		await process_frame
	var second: Image = viewport.get_texture().get_image() if viewport.get_texture() != null else null
	var changed_pixels := 0
	if first != null and second != null and first.get_size() == FRAME_SIZE and second.get_size() == FRAME_SIZE:
		for y in range(region.position.y, region.end.y):
			for x in range(region.position.x, region.end.x):
				if first.get_pixel(x, y).is_equal_approx(second.get_pixel(x, y)):
					continue
				changed_pixels += 1
	root.remove_child(viewport)
	viewport.free()
	check(label, changed_pixels >= 12)

func check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		push_error("FAIL: " + label)
	print("%s %s" % ["PASS" if condition else "FAIL", label])
