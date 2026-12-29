extends Node
## ART_PROVISIONAL / INTERNAL_DEBUG_TRIAL for the CH0001, age-10 village appearance only.
## Candidate bytes remain private under internal_art and never affect Host or Save state.

const ENABLE_ENVIRONMENT_VARIABLE := "FRM_CH0001_HAN_VILLAGE_PLAYER_ART_TRIAL"
const CANDIDATE_PATH_ENVIRONMENT_VARIABLE := "FRM_CH0001_HAN_VILLAGE_PLAYER_ART_PATH"
const PACKAGED_CANDIDATE_PATH := "res://internal_art/web-player01/HanLi_EarlyValley_Player_600x200_v1.png"
const EXPECTED_SHA256 := "17c9540db233fe6b85b1e00ff9d0b4689489786b2230811b7c2fea2a5b96bc89"
const EXPECTED_IMAGE_SIZE := Vector2i(600, 200)
const TARGET_MAP_ID := "frm_map_rural_village"
const TARGET_CHAPTER_ID := "frm_opening"

var _trial_texture: Texture2D
var _original_sprite_frames: Dictionary = {}
var _pending_player_ids: Dictionary = {}


func _ready() -> void:
	if not _is_target_context():
		print("FRM_CH0001_HAN_VILLAGE_PLAYER_ART_TRIAL_DISABLED reason=outside_ch0001_han_village fallback=shared_hero")
		return
	if OS.get_environment(ENABLE_ENVIRONMENT_VARIABLE) != "1":
		print("FRM_CH0001_HAN_VILLAGE_PLAYER_ART_TRIAL_DISABLED reason=explicit_internal_trial_flag_required fallback=shared_hero")
		return
	var candidate_path := _candidate_path()
	if not FileAccess.file_exists(candidate_path):
		print("FRM_CH0001_HAN_VILLAGE_PLAYER_ART_TRIAL_REJECTED reason=missing_candidate fallback=shared_hero")
		return
	var actual_sha256 := FileAccess.get_sha256(candidate_path).to_lower()
	if actual_sha256 != EXPECTED_SHA256:
		print("FRM_CH0001_HAN_VILLAGE_PLAYER_ART_TRIAL_REJECTED reason=sha_mismatch expected=%s actual=%s fallback=shared_hero" % [EXPECTED_SHA256, actual_sha256])
		return
	var image := Image.new()
	var load_result := image.load(candidate_path)
	if load_result != OK or image.get_size() != EXPECTED_IMAGE_SIZE:
		print("FRM_CH0001_HAN_VILLAGE_PLAYER_ART_TRIAL_REJECTED reason=decode_or_size load_error=%d size=%s fallback=shared_hero" % [load_result, str(image.get_size())])
		return
	_trial_texture = ImageTexture.create_from_image(image)
	if not Globals.player_added_to_scene.is_connected(_on_player_added):
		Globals.player_added_to_scene.connect(_on_player_added)
	var existing_player := Globals.get_player(1) as PlayerEntity
	if existing_player != null:
		_apply_trial.call_deferred(existing_player)
	print("FRM_CH0001_HAN_VILLAGE_PLAYER_ART_TRIAL_READY sha256=%s size=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % [actual_sha256, str(image.get_size())])


func _exit_tree() -> void:
	if Globals.player_added_to_scene.is_connected(_on_player_added):
		Globals.player_added_to_scene.disconnect(_on_player_added)
	for instance_id in _original_sprite_frames:
		var player := instance_from_id(int(instance_id)) as PlayerEntity
		if is_instance_valid(player):
			var sprite := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
			if sprite != null:
				sprite.sprite_frames = _original_sprite_frames[instance_id] as SpriteFrames
	_original_sprite_frames.clear()
	_pending_player_ids.clear()


func _is_target_context() -> bool:
	var level := get_parent()
	if level == null or str(level.get("map_id")) != TARGET_MAP_ID:
		return false
	var campaign := level.get_node_or_null("FRMCampaignState") as FRMCampaignState
	return campaign != null \
		and campaign.chapter_id == TARGET_CHAPTER_ID \
		and campaign.protagonist_age_min == 10 \
		and campaign.protagonist_age_max == 10


func _candidate_path() -> String:
	var override_path := OS.get_environment(CANDIDATE_PATH_ENVIRONMENT_VARIABLE).strip_edges()
	if not override_path.is_empty():
		return override_path
	if FileAccess.file_exists(PACKAGED_CANDIDATE_PATH):
		return PACKAGED_CANDIDATE_PATH
	return OS.get_executable_path().get_base_dir().path_join("internal_art/web-player01/HanLi_EarlyValley_Player_600x200_v1.png")


func _on_player_added(player: PlayerEntity) -> void:
	_apply_trial.call_deferred(player)


func _apply_trial(player: PlayerEntity) -> void:
	if not is_instance_valid(player):
		return
	var player_instance_id := player.get_instance_id()
	if _original_sprite_frames.has(player_instance_id) or _pending_player_ids.has(player_instance_id):
		return
	_pending_player_ids[player_instance_id] = true
	await get_tree().process_frame
	_pending_player_ids.erase(player_instance_id)
	if not is_instance_valid(player) or not player.is_inside_tree() or player.player_id != 1:
		return
	if not _is_target_context() or _trial_texture == null:
		return
	var sprite := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite == null or sprite.sprite_frames == null:
		print("FRM_CH0001_HAN_VILLAGE_PLAYER_ART_TRIAL_REJECTED reason=player_sprite_missing fallback=shared_hero")
		return
	var original_frames := sprite.sprite_frames
	var trial_frames := original_frames.duplicate(true) as SpriteFrames
	var frame_total := 0
	for animation in trial_frames.get_animation_names():
		for frame_index in range(trial_frames.get_frame_count(animation)):
			var source_frame := trial_frames.get_frame_texture(animation, frame_index) as AtlasTexture
			if source_frame == null or not _region_fits_candidate(source_frame.region):
				print("FRM_CH0001_HAN_VILLAGE_PLAYER_ART_TRIAL_REJECTED reason=atlas_layout_mismatch animation=%s frame=%d fallback=shared_hero" % [animation, frame_index])
				return
			var candidate_frame := source_frame.duplicate() as AtlasTexture
			candidate_frame.atlas = _trial_texture
			trial_frames.set_frame(animation, frame_index, candidate_frame, trial_frames.get_frame_duration(animation, frame_index))
			frame_total += 1
	if frame_total == 0:
		print("FRM_CH0001_HAN_VILLAGE_PLAYER_ART_TRIAL_REJECTED reason=no_atlas_frames fallback=shared_hero")
		return
	_original_sprite_frames[player_instance_id] = original_frames
	sprite.sprite_frames = trial_frames
	print("FRM_CH0001_HAN_VILLAGE_PLAYER_ART_TRIAL_ACTIVE player_id=1 chapter=%s map=%s frames=%d sha256=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % [TARGET_CHAPTER_ID, TARGET_MAP_ID, frame_total, EXPECTED_SHA256])


func _region_fits_candidate(region: Rect2) -> bool:
	return region.position.x >= 0.0 \
		and region.position.y >= 0.0 \
		and region.size.x > 0.0 \
		and region.size.y > 0.0 \
		and region.end.x <= EXPECTED_IMAGE_SIZE.x \
		and region.end.y <= EXPECTED_IMAGE_SIZE.y
