extends Node2D
## Composes the actual valley map-art layer with its route-specific scenery for visual review.

class MotionActorFixture:
	extends Node2D
	var velocity := Vector2.ZERO

class PracticeEncounterFixture:
	extends Node2D
	var active := true
	var player: Node2D
	var enemies: Array[Node2D] = []

const MAP_ID := "frm_map_shenshou_valley"
const CAPTURE_SIZE := Vector2i(640, 360)
const CAPTURE_DIRECTORY := "user://r2r-game-v-shenshou-sites"
const HUD_CAPTURE_DIRECTORY := "user://r2r-game-v-hud-occlusion"
const TRAINING_DUMMY_SCENE := preload("res://scenes/levels/frm_training_dummy.tscn")
const PLAYER_SCENE := preload("res://entities/player/player.tscn")
const SITE_CAPTURES := [
	{"name": "herb-garden.png", "center": Vector2(676, 360)},
	{"name": "straw-dummy.png", "center": Vector2(728, 352)},
	{"name": "formula-practice.png", "center": Vector2(608, 224)},
	{"name": "sparring-yard.png", "center": Vector2(780, 420)},
	{"name": "spring-bank.png", "center": Vector2(544, 450), "zoom": Vector2(1.35, 1.35)},
]

var map_id := MAP_ID
var targets := [{"id": "g08_optional_practice", "position": Vector2(780, 420)}]
var _passed := 0
var _failed := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_window().size = CAPTURE_SIZE
	call_deferred("_run")


func _run() -> void:
	var map_art := $Layers/FRMMapArt as FRMMapArt
	var site_art := $Layers/FRMShenshouValleyScenery as Node2D
	map_art.set_process(false)
	await _wait_frames(3)
	_check("valley scenery is attached to the existing world layer", site_art != null and site_art.get_parent() == $Layers)
	_check("valley scenery script loads", site_art != null and site_art.get_script() != null)
	_check("decorative scenery adds no collision objects", site_art.find_children("*", "CollisionObject2D", true, false).is_empty())
	var initial_breeze_phase := float(site_art.get("_herb_breeze_phase"))
	await get_tree().create_timer(0.5).timeout
	var advanced_breeze_phase := float(site_art.get("_herb_breeze_phase"))
	_check("Valley drying herbs respond to a gentle scene-local breeze", advanced_breeze_phase > initial_breeze_phase + 0.1)
	_check("sparring court reads the registered optional-practice position",
		site_art.call("_practice_target_position") == Vector2(780, 420))
	var spring_player := PLAYER_SCENE.instantiate() as PlayerEntity
	spring_player.position = Vector2(850, 500)
	$Entities.add_child(spring_player)
	spring_player.set_process(false)
	spring_player.set_physics_process(false)
	spring_player.visible = false
	site_art.call("_update_spring_approach_feedback", 0.34)
	_check("spring approach cue stays off for a distant player",
		is_zero_approx(float(site_art.get("_spring_approach_strength"))))
	spring_player.position = Vector2(550, 500)
	site_art.call("_update_spring_approach_feedback", 0.34)
	_check("spring approach cue responds to the real player-group position",
		float(site_art.get("_spring_approach_strength")) > 0.99)
	spring_player.position = Vector2(850, 500)
	site_art.call("_update_spring_approach_feedback", 0.34)
	_check("spring approach cue reaches full strength beside the runoff",
		is_equal_approx(float(site_art.call("_approach_strength_for_distance", 60.0)), 1.0))
	var mid_range_approach := float(site_art.call("_approach_strength_for_distance", 154.0))
	_check("spring approach cue fades in before the player reaches the runoff",
		mid_range_approach > 0.0 and mid_range_approach < 1.0)
	_check("spring approach cue stays quiet when the player is far from the runoff",
		is_zero_approx(float(site_art.call("_approach_strength_for_distance", 260.0))))
	var camera := $PreviewCamera as Camera2D
	var directory := ProjectSettings.globalize_path(CAPTURE_DIRECTORY)
	if DisplayServer.get_name() == "headless":
		print("FRM_SHENSOU_SITE_ART_RENDER_CAPTURE_SKIPPED headless display driver")
		await _verify_sparring_motion(site_art, camera, directory, false)
		print("FRM_SHENSOU_SITE_ART_RESULT passed=%d failed=%d changed_pixels=unavailable" % [_passed, _failed])
		get_tree().quit(0 if _failed == 0 else 1)
		return

	site_art.visible = false
	await _wait_frames(2)
	var baseline := get_viewport().get_texture().get_image()
	site_art.visible = true
	site_art.queue_redraw()
	await _wait_frames(2)
	var with_sites := get_viewport().get_texture().get_image()
	var changed_pixels := _count_changed_pixels(baseline, with_sites)
	_check("herb, dummy, formula, and sparring-yard accents render over the existing valley art", changed_pixels >= 350)

	map_id = "frm_map_rural_village"
	site_art.queue_redraw()
	await _wait_frames(2)
	var other_map := get_viewport().get_texture().get_image()
	_check("site accents draw only on the Shenshou Valley map", _count_changed_pixels(baseline, other_map) == 0)

	map_id = MAP_ID
	site_art.queue_redraw()
	camera.zoom = Vector2(0.625, 0.625)
	camera.position = Vector2(512, 288)
	await _wait_frames(2)
	var mkdir_result := DirAccess.make_dir_recursive_absolute(directory)
	var overview := get_viewport().get_texture().get_image()
	var overview_saved := _save_image(overview, "overview.png") \
		if mkdir_result == OK or mkdir_result == ERR_ALREADY_EXISTS else false
	_check("the full valley composition is captured in a 640x360 review frame",
		overview_saved and overview.get_size() == CAPTURE_SIZE)
	var scenery_was_processing := site_art.is_processing()
	site_art.set_process(false)
	camera.zoom = Vector2(1.35, 1.35)
	camera.position = Vector2(544, 450)
	spring_player.position = Vector2(850, 500)
	site_art.call("_update_spring_approach_feedback", 0.34)
	site_art.set("_spring_ripple_elapsed", 0.0)
	await _wait_frames(2)
	var spring_without_player_cue := get_viewport().get_texture().get_image()
	spring_player.position = Vector2(550, 500)
	site_art.call("_update_spring_approach_feedback", 0.34)
	site_art.set("_spring_ripple_elapsed", 0.475)
	site_art.queue_redraw()
	await _wait_frames(2)
	var spring_with_player_cue := get_viewport().get_texture().get_image()
	var spring_cue_changed_pixels := _count_changed_pixels_in_region(
		spring_without_player_cue, spring_with_player_cue, Rect2i(185, 232, 270, 92))
	var spring_cue_captures_saved := _save_image(spring_without_player_cue, "spring-bank-approach-idle.png") \
		and _save_image(spring_with_player_cue, "spring-bank-approach-near.png")
	_check("approaching the runoff adds a visible water ripple",
		spring_cue_captures_saved and spring_cue_changed_pixels > 20)
	spring_player.position = Vector2(850, 500)
	site_art.call("_update_spring_approach_feedback", 0.34)
	site_art.set_process(scenery_was_processing)
	camera.zoom = Vector2(3.0, 3.0)
	camera.position = Vector2(815, 342)
	await _wait_frames(2)
	var first_breeze_frame := get_viewport().get_texture().get_image()
	await get_tree().create_timer(0.75).timeout
	var second_breeze_frame := get_viewport().get_texture().get_image()
	var breeze_changed_pixels := _count_changed_pixels(first_breeze_frame, second_breeze_frame)
	var breeze_frames_saved := _save_image(first_breeze_frame, "herb-garden-breeze-a.png") \
		and _save_image(second_breeze_frame, "herb-garden-breeze-b.png")
	_check("the herb rack's breeze motion is visible across two rendered frames",
		breeze_frames_saved and breeze_changed_pixels > 0)
	camera.zoom = Vector2(3.0, 3.0)
	camera.position = Vector2(635, 348)
	await _wait_frames(2)
	var first_herb_bed_frame := get_viewport().get_texture().get_image()
	await get_tree().create_timer(1.1).timeout
	var second_herb_bed_frame := get_viewport().get_texture().get_image()
	var herb_bed_changed_pixels := _count_changed_pixels(first_herb_bed_frame, second_herb_bed_frame)
	var herb_bed_frames_saved := _save_image(first_herb_bed_frame, "herb-bed-breeze-a.png") \
		and _save_image(second_herb_bed_frame, "herb-bed-breeze-b.png")
	_check("a valley-local gust moves leaf tips and light across existing herb rows",
		herb_bed_frames_saved and herb_bed_changed_pixels > 0)
	camera.zoom = Vector2.ONE
	var site_captures_saved := 0
	for capture: Dictionary in SITE_CAPTURES:
		camera.zoom = Vector2(capture.get("zoom", Vector2.ONE))
		camera.position = capture["center"]
		await _wait_frames(2)
		var site_image := get_viewport().get_texture().get_image()
		if site_image.get_size() == CAPTURE_SIZE and _save_image(site_image, str(capture["name"])):
			site_captures_saved += 1
	camera.zoom = Vector2.ONE
	_check("herb, dummy, formula, sparring-yard, and spring-bank locations each have a camera crop",
		site_captures_saved == SITE_CAPTURES.size())
	await _verify_sparring_motion(site_art, camera, directory, true)
	await _capture_completed_dummy_hud(camera)
	print("FRM_SHENSHOU_SITE_ART_RESULT passed=%d failed=%d changed_pixels=%d" % [_passed, _failed, changed_pixels])
	print("FRM_SHENSHOU_SITE_ART_CAPTURE_DIR ", directory)
	_finish()


func _finish() -> void:
	print("FRM_SHENSHOU_SITE_ART_RESULT passed=%d failed=%d" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)


func _capture_completed_dummy_hud(camera: Camera2D) -> void:
	var dummy := TRAINING_DUMMY_SCENE.instantiate() as FRMTrainingDummy
	dummy.position = Vector2(728, 352)
	add_child(dummy)
	await _wait_frames(3)
	var panel := dummy.get_node("TrainingTargetPanel") as Control
	var title := panel.find_child("TargetTitle", true, false) as Label
	var status := panel.find_child("TargetStatus", true, false) as Label
	var attack_hint := panel.find_child("TargetAttackHint", true, false) as Label
	var active_height := panel.size.y
	var directory := ProjectSettings.globalize_path(HUD_CAPTURE_DIRECTORY)
	var mkdir_result := DirAccess.make_dir_recursive_absolute(directory)
	camera.zoom = Vector2.ONE
	camera.position = Vector2(728, 352)
	await _wait_frames(2)
	var active_capture := get_viewport().get_texture().get_image()
	var active_saved := _save_hud_image(active_capture, "dummy-hud-active.png") \
		if mkdir_result == OK or mkdir_result == ERR_ALREADY_EXISTS else false
	dummy.set_basic_practice_completed(true)
	await _wait_frames(3)
	var completed_capture := get_viewport().get_texture().get_image()
	var completed_saved := _save_hud_image(completed_capture, "dummy-hud-complete.png")
	print("FRM_SHENSHOU_DUMMY_HUD_SIZES active=", active_height, " completed=", panel.size.y)
	_check("completed dummy status takes less map height", active_height >= 70.0 and panel.size.y <= 50.0)
	_check("compact status retains completion and next-practice copy in one line",
		title != null and title.visible and title.text.contains("已完成") and title.text.contains("口诀")
		and status != null and not status.visible)
	_check("completed status hides redundant status and attack rows",
		status != null and not status.visible and attack_hint != null and not attack_hint.visible)
	_check("active and completed dummy HUD crops render at normal map scale",
		active_saved and completed_saved and active_capture.get_size() == CAPTURE_SIZE
		and completed_capture.get_size() == CAPTURE_SIZE)
	print("FRM_SHENSHOU_HUD_CAPTURE_DIR ", directory)


func _verify_sparring_motion(site_art: Node2D, camera: Camera2D, capture_directory: String,
		capture_image: bool) -> void:
	var encounter := PracticeEncounterFixture.new()
	encounter.name = "G08OptionalPracticeEncounter"
	var player_actor := MotionActorFixture.new()
	player_actor.position = Vector2(760, 420)
	player_actor.velocity = Vector2(90, 0)
	var enemy_actor := MotionActorFixture.new()
	enemy_actor.position = Vector2(800, 420)
	enemy_actor.velocity = Vector2(-76, 0)
	encounter.player = player_actor
	encounter.enemies.append(enemy_actor)
	encounter.add_child(player_actor)
	encounter.add_child(enemy_actor)
	$Entities.add_child(encounter)
	await _wait_frames(3)
	var first_strokes: Array[Dictionary] = site_art.call("_practice_footfall_strokes")
	_check("sparring yard draws live footfalls from player and enemy movement", first_strokes.size() >= 6)
	var first_position: Vector2 = first_strokes[0]["from"] if not first_strokes.is_empty() else Vector2.ZERO
	await _wait_frames(4)
	var moved_strokes: Array[Dictionary] = site_art.call("_practice_footfall_strokes")
	_check("footfall marks travel and fade instead of remaining static decals",
		moved_strokes.size() >= 6 and moved_strokes[0]["from"] != first_position)
	if capture_image:
		camera.position = Vector2(780, 420)
		await _wait_frames(2)
		var active_capture := get_viewport().get_texture().get_image()
		var capture_saved := _save_image(active_capture, "sparring-yard-active.png")
		_check("the moving sparring-yard composition captures at normal camera scale",
			capture_saved and active_capture.get_size() == CAPTURE_SIZE
			and DirAccess.dir_exists_absolute(capture_directory))
	encounter.active = false
	await _wait_frames(2)
	var stopped_strokes: Array[Dictionary] = site_art.call("_practice_footfall_strokes")
	_check("sparring footfalls stop when the optional encounter ends", stopped_strokes.is_empty())
	encounter.queue_free()
	await get_tree().process_frame


func _save_hud_image(image: Image, file_name: String) -> bool:
	return image.save_png(ProjectSettings.globalize_path(HUD_CAPTURE_DIRECTORY + "/" + file_name)) == OK


func _count_changed_pixels(first: Image, second: Image) -> int:
	if first == null or second == null or first.get_size() != second.get_size():
		return 0
	var changed := 0
	for y in range(0, first.get_height(), 2):
		for x in range(0, first.get_width(), 2):
			var before := first.get_pixel(x, y)
			var after := second.get_pixel(x, y)
			var difference := absf(before.r - after.r) + absf(before.g - after.g) + absf(before.b - after.b)
			if difference > 0.12:
				changed += 1
	return changed


func _count_changed_pixels_in_region(first: Image, second: Image, region: Rect2i) -> int:
	if first == null or second == null or first.get_size() != second.get_size():
		return 0
	var bounds := Rect2i(Vector2i.ZERO, first.get_size()).intersection(region)
	var changed := 0
	for y in range(bounds.position.y, bounds.end.y, 2):
		for x in range(bounds.position.x, bounds.end.x, 2):
			var before := first.get_pixel(x, y)
			var after := second.get_pixel(x, y)
			var difference := absf(before.r - after.r) + absf(before.g - after.g) + absf(before.b - after.b)
			if difference > 0.12:
				changed += 1
	return changed


func _save_image(image: Image, file_name: String) -> bool:
	return image.save_png(ProjectSettings.globalize_path(CAPTURE_DIRECTORY + "/" + file_name)) == OK


func _wait_frames(count: int) -> void:
	for _index in count:
		await get_tree().process_frame


func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("FRM_SHENSOU_SITE_ART_PASS " + label)
	else:
		_failed += 1
		push_error("FRM_SHENSOU_SITE_ART_FAIL " + label)
