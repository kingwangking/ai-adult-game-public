extends Control
## Optional ART_PROVISIONAL overlay for the existing CH0013-CH0014 night Stage.
## It only softens the verified Valley map image; NPS cues and game state stay unchanged.

const EXPECTED_SHA256 := "21e943d25e3c2c216b8474096b0132e95fe723c90a93b4538a0dc017c3647b66"
const EXPECTED_IMAGE_SIZE := Vector2i(1536, 864)
const ENABLE_ENVIRONMENT_VARIABLE := "FRM_EU01_ART_TRIAL"
const CANDIDATE_PATH_ENVIRONMENT_VARIABLE := "FRM_EU01_VALLEY_ART_PATH"
const PACKAGED_CANDIDATE_PATH := "res://internal_art/eu01/ink.png"
const NIGHT_VISUALS := ["night_outdoor", "unknown_glyphs", "opened_green_drop"]
const REDRAW_INTERVAL := 0.12

var _stage: Node
var _background: Texture2D
var _trial_enabled := false
var _refresh_elapsed := 0.0
var _last_visual := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage = get_parent()
	if OS.get_environment(ENABLE_ENVIRONMENT_VARIABLE) != "1":
		visible = false
		print("FRM_BOTTLE_NIGHT_ART_TRIAL_DISABLED reason=explicit_internal_trial_flag_required")
		return
	var candidate_path := OS.get_environment(CANDIDATE_PATH_ENVIRONMENT_VARIABLE).strip_edges()
	if candidate_path.is_empty():
		candidate_path = PACKAGED_CANDIDATE_PATH
		if not FileAccess.file_exists(candidate_path):
			candidate_path = OS.get_executable_path().get_base_dir().path_join("internal_art/eu01/ink.png")
	if not FileAccess.file_exists(candidate_path):
		visible = false
		print("FRM_BOTTLE_NIGHT_ART_TRIAL_DISABLED reason=candidate_missing fallback=existing_night_stage")
		return
	var actual_sha256 := FileAccess.get_sha256(candidate_path).to_lower()
	if actual_sha256 != EXPECTED_SHA256:
		visible = false
		print("FRM_BOTTLE_NIGHT_ART_TRIAL_REJECTED expected_sha256=%s actual_sha256=%s" % [EXPECTED_SHA256, actual_sha256])
		return
	var image := Image.new()
	var load_result := image.load(candidate_path)
	if load_result != OK or image.get_size() != EXPECTED_IMAGE_SIZE:
		visible = false
		print("FRM_BOTTLE_NIGHT_ART_TRIAL_REJECTED load_error=%d size=%s" % [load_result, str(image.get_size())])
		return
	_background = ImageTexture.create_from_image(image)
	_trial_enabled = true
	set_process(true)
	_sync_to_stage_beat()
	print("FRM_BOTTLE_NIGHT_ART_TRIAL_READY sha256=%s mode=existing_green_liquid_nps" % actual_sha256)


func _process(delta: float) -> void:
	_refresh_elapsed += delta
	if _refresh_elapsed < REDRAW_INTERVAL:
		return
	_refresh_elapsed = fposmod(_refresh_elapsed, REDRAW_INTERVAL)
	_sync_to_stage_beat()


func _sync_to_stage_beat() -> void:
	if not _trial_enabled or not is_instance_valid(_stage) or not _stage.has_method("_current_visual"):
		visible = false
		return
	var visual := str(_stage.call("_current_visual"))
	var show_night_backdrop := visual in NIGHT_VISUALS
	if visual != _last_visual or visible != show_night_backdrop:
		_last_visual = visual
		visible = show_night_backdrop
		queue_redraw()


func _draw() -> void:
	if not _trial_enabled or _background == null:
		return
	var canvas := Rect2(Vector2.ZERO, size)
	# Reuse the verified Valley candidate as a low-contrast night vista.
	draw_texture_rect(_background, canvas, false, Color(0.72, 0.84, 1.0, 0.14))
	draw_rect(canvas, Color(0.025, 0.065, 0.15, 0.08))
	var moon_center := Vector2(size.x * 0.84, size.y * 0.19)
	draw_circle(moon_center, 48.0, Color(0.53, 0.70, 0.91, 0.065))
	draw_circle(moon_center, 11.0, Color(0.80, 0.88, 0.92, 0.28))
	_draw_mist_band(0.67, 0.05)
	_draw_mist_band(0.79, 0.035)


func _draw_mist_band(vertical_fraction: float, alpha: float) -> void:
	var y := size.y * vertical_fraction
	var mist := PackedVector2Array([
		Vector2(0.0, y + 8.0), Vector2(size.x * 0.18, y - 3.0),
		Vector2(size.x * 0.41, y + 2.0), Vector2(size.x * 0.62, y - 7.0),
		Vector2(size.x * 0.84, y + 1.0), Vector2(size.x, y - 5.0),
		Vector2(size.x, y + 24.0), Vector2(0.0, y + 31.0),
	])
	draw_colored_polygon(mist, Color(0.69, 0.79, 0.85, alpha))
