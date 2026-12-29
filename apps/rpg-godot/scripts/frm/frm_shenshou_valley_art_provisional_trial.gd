extends CanvasLayer
## ART_PROVISIONAL / INTERNAL_DEBUG_TRIAL only. Candidate bytes stay outside Git.
## The verified image paints the Valley map background; gameplay nodes remain authoritative.

const EXPECTED_SHA256 := "21e943d25e3c2c216b8474096b0132e95fe723c90a93b4538a0dc017c3647b66"
const EXPECTED_IMAGE_SIZE := Vector2i(1536, 864)
const CAPTURE_DIRECTORY := "user://r2r-eu01-art-provisional-trial"
const STATUS_BADGE_DURATION := 5.0
const ENABLE_ENVIRONMENT_VARIABLE := "FRM_EU01_ART_TRIAL"
const CANDIDATE_PATH_ENVIRONMENT_VARIABLE := "FRM_EU01_VALLEY_ART_PATH"
const PACKAGED_CANDIDATE_PATH := "res://internal_art/eu01/ink.png"
const PLAYER_CANDIDATE_PATH := "res://internal_art/web-player01/HanLi_EarlyValley_Player_600x200_v1.png"
const PLAYER_EXPECTED_SHA256 := "17c9540db233fe6b85b1e00ff9d0b4689489786b2230811b7c2fea2a5b96bc89"
const PLAYER_IMAGE_SIZE := Vector2i(600, 200)

var _status_badge: Control
var _capture_mode := false
var _player_trial_texture: Texture2D


func _ready() -> void:
	if OS.get_environment(ENABLE_ENVIRONMENT_VARIABLE) != "1":
		print("FRM_VALLEY_ART_TRIAL_DISABLED reason=explicit_internal_trial_flag_required fallback=existing_playable_map")
		return
	var candidate_path := OS.get_environment(CANDIDATE_PATH_ENVIRONMENT_VARIABLE).strip_edges()
	if candidate_path.is_empty():
		candidate_path = PACKAGED_CANDIDATE_PATH
		if not FileAccess.file_exists(candidate_path):
			candidate_path = OS.get_executable_path().get_base_dir().path_join("internal_art/eu01/ink.png")
	_capture_mode = OS.get_environment("FRM_EU01_ART_CAPTURE") == "1"
	if candidate_path.is_empty():
		print("FRM_VALLEY_ART_TRIAL_DISABLED reason=no_candidate_path fallback=existing_playable_map")
		return
	if not FileAccess.file_exists(candidate_path):
		push_warning("FRM art trial candidate path is missing; using the existing playable map")
		print("FRM_VALLEY_ART_TRIAL_REJECTED reason=missing_candidate_path fallback=existing_playable_map")
		return
	var actual_sha256 := FileAccess.get_sha256(candidate_path).to_lower()
	if actual_sha256 != EXPECTED_SHA256:
		push_warning("FRM art trial SHA mismatch; using the existing playable map")
		print("FRM_VALLEY_ART_TRIAL_REJECTED expected_sha256=%s actual_sha256=%s" % [EXPECTED_SHA256, actual_sha256])
		return
	var image := Image.new()
	var load_result := image.load(candidate_path)
	if load_result != OK or image.get_size() != EXPECTED_IMAGE_SIZE:
		push_warning("FRM art trial image decode or size check failed; using the existing playable map")
		print("FRM_VALLEY_ART_TRIAL_REJECTED load_error=%d size=%s" % [load_result, str(image.get_size())])
		return
	if not _is_16_9(_viewport_size()):
		push_warning("FRM art trial viewport is not 16:9; using the existing playable map")
		print("FRM_VALLEY_ART_TRIAL_REJECTED viewport=%s" % str(_viewport_size()))
		return
	var map_art := get_parent().get_node_or_null("Layers/FRMMapArt")
	if map_art == null or not map_art.has_method("set_internal_valley_trial_texture"):
		push_warning("FRM art trial could not find the Valley map art layer; using the existing playable map")
		print("FRM_VALLEY_ART_TRIAL_REJECTED reason=map_art_layer_missing")
		return
	map_art.call("set_internal_valley_trial_texture", ImageTexture.create_from_image(image))
	get_parent().campaign_world_initialized.connect(_prepare_player_trial, CONNECT_ONE_SHOT)
	_mount_status_badge()
	print("FRM_VALLEY_ART_TRIAL_ACTIVE sha256=%s size=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL mode=playable_map_background" % [actual_sha256, str(image.get_size())])
	if _capture_mode:
		_capture_trial()
	else:
		_expire_status_badge()


func _prepare_player_trial() -> void:
	var campaign_state := get_parent().get_node_or_null("FRMCampaignState") as FRMCampaignState
	if campaign_state == null or campaign_state.chapter_id not in ["frm_opening", "frm_seven_mystic_gate"] or campaign_state.has_flag("frm_four_years_later"):
		print("FRM_PLAYER01_ART_TRIAL_DISABLED reason=outside_early_valley_timepoint fallback=shared_hero")
		return
	var player_path := PLAYER_CANDIDATE_PATH
	if not FileAccess.file_exists(player_path):
		player_path = OS.get_executable_path().get_base_dir().path_join("internal_art/web-player01/HanLi_EarlyValley_Player_600x200_v1.png")
	if not FileAccess.file_exists(player_path) or FileAccess.get_sha256(player_path).to_lower() != PLAYER_EXPECTED_SHA256:
		print("FRM_PLAYER01_ART_TRIAL_DISABLED reason=missing_or_sha_mismatch fallback=shared_hero")
		return
	var image := Image.new()
	if image.load(player_path) != OK or image.get_size() != PLAYER_IMAGE_SIZE:
		print("FRM_PLAYER01_ART_TRIAL_DISABLED reason=decode_or_size fallback=shared_hero")
		return
	_player_trial_texture = ImageTexture.create_from_image(image)
	if not Globals.player_added_to_scene.is_connected(_on_player_added_for_art):
		Globals.player_added_to_scene.connect(_on_player_added_for_art)
	var existing_player: PlayerEntity = Globals.get_player(1)
	if existing_player != null:
		_apply_player_trial.call_deferred(existing_player)


func _on_player_added_for_art(player: PlayerEntity) -> void:
	_apply_player_trial.call_deferred(player)


func _apply_player_trial(player: PlayerEntity) -> void:
	await get_tree().process_frame
	if not is_instance_valid(player) or not player.is_inside_tree() or _player_trial_texture == null:
		return
	var sprite := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite == null or sprite.sprite_frames == null:
		return
	var frames := sprite.sprite_frames.duplicate(true) as SpriteFrames
	for animation in frames.get_animation_names():
		for frame_index in range(frames.get_frame_count(animation)):
			var original := frames.get_frame_texture(animation, frame_index) as AtlasTexture
			if original == null:
				print("FRM_PLAYER01_ART_TRIAL_DISABLED reason=non_atlas_frame fallback=shared_hero")
				return
			var candidate_frame := original.duplicate() as AtlasTexture
			candidate_frame.atlas = _player_trial_texture
			frames.set_frame(animation, frame_index, candidate_frame, frames.get_frame_duration(animation, frame_index))
	sprite.sprite_frames = frames
	print("FRM_PLAYER01_ART_TRIAL_ACTIVE sha256=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % PLAYER_EXPECTED_SHA256)


func _is_16_9(viewport_size: Vector2) -> bool:
	if viewport_size.y <= 0.0:
		return false
	return absf(viewport_size.x / viewport_size.y - 16.0 / 9.0) <= 0.01


func _viewport_size() -> Vector2:
	return get_viewport().get_visible_rect().size


func _mount_status_badge() -> void:
	_status_badge = PanelContainer.new()
	_status_badge.name = "InternalArtTrialStatusBadge"
	_status_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_badge.position = Vector2(maxf(8.0, _viewport_size().x - 500.0), 8.0)
	_status_badge.size = Vector2(minf(492.0, _viewport_size().x - 16.0), 30.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.09, 0.06, 0.86)
	style.border_color = Color("d3b67d", 0.9)
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	_status_badge.add_theme_stylebox_override("panel", style)
	add_child(_status_badge)
	var notice := Label.new()
	notice.text = "ART PROVISIONAL · INTERNAL DEBUG · NOT FOR RELEASE"
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	notice.add_theme_color_override("font_color", Color("fff0d0"))
	notice.add_theme_font_size_override("font_size", 12)
	notice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_badge.add_child(notice)


func _expire_status_badge() -> void:
	await get_tree().create_timer(STATUS_BADGE_DURATION).timeout
	if not is_instance_valid(_status_badge):
		return
	var tween := create_tween()
	# A replay pauses the world; the temporary notice must still finish fading.
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(_status_badge, "modulate:a", 0.0, 0.65)
	await tween.finished
	_status_badge.queue_free()


func _capture_trial() -> void:
	var output_dir := ProjectSettings.globalize_path(CAPTURE_DIRECTORY)
	var mkdir_result := DirAccess.make_dir_recursive_absolute(output_dir)
	if mkdir_result != OK and mkdir_result != ERR_ALREADY_EXISTS:
		push_error("Could not create art-trial screenshot directory: %s" % output_dir)
		get_tree().quit(1)
		return
	await get_tree().create_timer(0.6).timeout
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var target := ProjectSettings.globalize_path(CAPTURE_DIRECTORY + "/playable-valley-art-trial.png")
	var result := image.save_png(target)
	print("FRM_VALLEY_ART_TRIAL_CAPTURE %s error=%d size=%s" % [target, result, str(image.get_size())])
	if result != OK or image.get_size() != Vector2i(_viewport_size()):
		push_error("Failed to capture Valley art-trial viewport")
		get_tree().quit(1)
		return
	print("FRM_VALLEY_ART_TRIAL_CAPTURE_DIR ", output_dir)
	get_tree().quit(0)
