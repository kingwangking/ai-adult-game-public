extends Node
class_name FRMOpeningTrainingHanliArtTrial
## Local debug consumer for the existing early-youth four-direction static candidate.
## It adds one view to this training Level's Player only; no shared Player resource,
## Save data, Host state, or movement animation is changed.

const ENABLE_ENVIRONMENT_VARIABLE := "OPENING_ART_TRIAL"
const CANDIDATE_IMAGE_PATH := "res://local/art_trials/20261029-hanli-early-youth-town-static-turnaround-candidate-a-ART-PROVISIONAL.png"
const CANDIDATE_FRAMES_PATH := "res://resources/art_trials/hanli-early-youth-town-static-turnaround-candidate-a-ART-PROVISIONAL.tres"
const EXPECTED_SHA256 := "7e0d8b62b35ae2b4df2f9f85fb9d83a476068bad5df8d8e53b12d27939e215c0"
const FRAME_SIZE := Vector2(320.0, 960.0)
const FOOT_BASELINE := 945.0
const DISPLAY_HEIGHT := 33.75
const ART_NODE_NAME := "OpeningTrainingHanLiStaticArt"
const IDLE_ANIMATIONS := ["idle-down", "idle-left", "idle-right", "idle-up"]
const TRAINING_MAP_ID := "frm_map_shenshou_valley"

var _level: FRMOpeningTrainingLevel
var _candidate_frames: SpriteFrames
var _player: PlayerEntity
var _base_sprite: AnimatedSprite2D
var _art_sprite: AnimatedSprite2D
var _base_sprite_was_visible := true
var _status := "pending"


func _ready() -> void:
	_level = get_parent() as FRMOpeningTrainingLevel
	if _level == null or _level.map_id != TRAINING_MAP_ID:
		_status = "rejected"
		print("FRM_OPENING_TRAINING_HANLI_ART_FALLBACK reason=unexpected_level")
		return
	if not OS.is_debug_build() or OS.get_environment(ENABLE_ENVIRONMENT_VARIABLE) != "1":
		_status = "disabled"
		print("FRM_OPENING_TRAINING_HANLI_ART_DISABLED reason=debug_flag_required fallback=shared_player")
		return
	if not _candidate_sha_matches(CANDIDATE_IMAGE_PATH, EXPECTED_SHA256):
		_status = "rejected"
		print("FRM_OPENING_TRAINING_HANLI_ART_FALLBACK reason=missing_or_sha_mismatch fallback=shared_player")
		return
	_candidate_frames = ResourceLoader.load(CANDIDATE_FRAMES_PATH) as SpriteFrames
	if not _frames_are_compatible(_candidate_frames):
		_status = "rejected"
		print("FRM_OPENING_TRAINING_HANLI_ART_FALLBACK reason=invalid_static_turnaround_frames fallback=shared_player")
		return
	_status = "waiting_for_level_player"
	if not Globals.player_added_to_scene.is_connected(_on_player_added):
		Globals.player_added_to_scene.connect(_on_player_added)
	if not _level.campaign_world_initialized.is_connected(_on_level_initialized):
		_level.campaign_world_initialized.connect(_on_level_initialized)
	call_deferred("_try_install")


func _process(_delta: float) -> void:
	# SceneManager may still be completing the authored Transfer when the Player
	# or campaign-ready signal arrives. Keep trying only during that short handoff.
	if _status == "waiting_for_level_player":
		_try_install()


func _exit_tree() -> void:
	if Globals.player_added_to_scene.is_connected(_on_player_added):
		Globals.player_added_to_scene.disconnect(_on_player_added)
	if is_instance_valid(_level) and _level.campaign_world_initialized.is_connected(_on_level_initialized):
		_level.campaign_world_initialized.disconnect(_on_level_initialized)
	_restore_player_art()


func get_trial_status() -> String:
	return _status


func is_trial_setup_complete() -> bool:
	return _status in ["disabled", "rejected", "active"]


func is_trial_active() -> bool:
	return _status == "active"


func get_candidate_sha256() -> String:
	return EXPECTED_SHA256


func get_bound_player() -> PlayerEntity:
	return _player if is_instance_valid(_player) else null


func get_base_sprite() -> AnimatedSprite2D:
	return _base_sprite if is_instance_valid(_base_sprite) else null


func get_original_base_sprite_visibility() -> bool:
	return _base_sprite_was_visible


func get_art_sprite() -> AnimatedSprite2D:
	return _art_sprite if is_instance_valid(_art_sprite) else null


func _candidate_sha_matches(path: String, expected_sha256: String) -> bool:
	return not path.is_empty() and not expected_sha256.is_empty() \
		and FileAccess.file_exists(path) \
		and FileAccess.get_sha256(path).to_lower() == expected_sha256.to_lower()


func _frames_are_compatible(frames: SpriteFrames) -> bool:
	if frames == null:
		return false
	for animation_name in IDLE_ANIMATIONS:
		if not frames.has_animation(animation_name) or frames.get_frame_count(animation_name) != 1:
			return false
		var atlas_frame := frames.get_frame_texture(animation_name, 0) as AtlasTexture
		if atlas_frame == null or atlas_frame.region.size != FRAME_SIZE \
			or atlas_frame.atlas == null or atlas_frame.atlas.resource_path != CANDIDATE_IMAGE_PATH:
			return false
	return true


func _on_player_added(player: PlayerEntity) -> void:
	if _player_belongs_to_level(player):
		call_deferred("_try_install")


func _on_level_initialized() -> void:
	call_deferred("_try_install")


func _try_install() -> void:
	if _status != "waiting_for_level_player" or not is_instance_valid(_level) \
		or not _level.is_inside_tree() or _level.map_id != TRAINING_MAP_ID:
		return
	if not bool(_level.get("_campaign_world_initialized")) \
		or Globals.get_current_level() != _level or SceneManager._loading_in_progress:
		return
	var candidate := _player_owned_by_level()
	if candidate == null or not candidate.input_enabled or Globals.get_player(1) != candidate:
		return
	var base_sprite := candidate.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if base_sprite == null or base_sprite.sprite_frames == null:
		_status = "rejected"
		print("FRM_OPENING_TRAINING_HANLI_ART_FALLBACK reason=player_sprite_missing fallback=shared_player")
		return
	var static_sprite := AnimatedSprite2D.new()
	static_sprite.name = ART_NODE_NAME
	static_sprite.sprite_frames = _candidate_frames
	static_sprite.animation = "idle-down"
	static_sprite.centered = true
	static_sprite.offset = Vector2(0.0, -(FOOT_BASELINE - FRAME_SIZE.y * 0.5))
	static_sprite.scale = Vector2.ONE * (DISPLAY_HEIGHT / FRAME_SIZE.y)
	static_sprite.z_index = base_sprite.z_index
	static_sprite.texture_filter = base_sprite.texture_filter
	candidate.add_child(static_sprite)
	if not is_instance_valid(static_sprite) or not static_sprite.is_inside_tree():
		static_sprite.queue_free()
		_status = "rejected"
		return
	_player = candidate
	_base_sprite = base_sprite
	_art_sprite = static_sprite
	_base_sprite_was_visible = base_sprite.visible
	base_sprite.hide()
	if not candidate.direction_changed.is_connected(_on_player_direction_changed):
		candidate.direction_changed.connect(_on_player_direction_changed)
	_update_art_direction(candidate.facing)
	_status = "active"
	print("FRM_OPENING_TRAINING_HANLI_ART_TRIAL_ACTIVE sha256=", EXPECTED_SHA256,
		" frames=4x1 scale=", str(DISPLAY_HEIGHT / FRAME_SIZE.y),
		" foot_baseline=", str(FOOT_BASELINE), " map=", _level.map_id,
		" scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL pose=STATIC_4_DIRECTION_NOT_WALK_ANIMATION source_ch6_ch7_time_continuity=DESIGN_INFERENCE_ONLY")


func _player_owned_by_level() -> PlayerEntity:
	if not is_instance_valid(_level):
		return null
	var entities := _level.get_node_or_null("Entities")
	if entities == null:
		return null
	for child: Node in entities.get_children():
		if child is PlayerEntity and (child as PlayerEntity).player_id == 1 \
			and child.is_inside_tree():
			return child as PlayerEntity
	return null


func _player_belongs_to_level(player: PlayerEntity) -> bool:
	return is_instance_valid(player) and is_instance_valid(_level) \
		and player.player_id == 1 and player.get_parent() == _level.get_node_or_null("Entities")


func _update_art_direction(direction: Vector2) -> void:
	if not is_instance_valid(_art_sprite):
		return
	var facing := direction.normalized() if direction != Vector2.ZERO else Vector2.DOWN
	var animation_name := "idle-down"
	var flip_h := false
	if absf(facing.x) > absf(facing.y):
		if facing.x > 0.0:
			animation_name = "idle-right"
			flip_h = true
		else:
			animation_name = "idle-left"
	elif facing.y < 0.0:
		animation_name = "idle-up"
	_art_sprite.flip_h = flip_h
	_art_sprite.animation = animation_name
	_art_sprite.frame = 0
	_art_sprite.stop()


func _on_player_direction_changed(direction: Vector2) -> void:
	_update_art_direction(direction)


func _restore_player_art() -> void:
	if is_instance_valid(_player) and _player.direction_changed.is_connected(_on_player_direction_changed):
		_player.direction_changed.disconnect(_on_player_direction_changed)
	if is_instance_valid(_base_sprite):
		_base_sprite.visible = _base_sprite_was_visible
	if is_instance_valid(_art_sprite):
		_art_sprite.queue_free()
	_player = null
	_base_sprite = null
	_art_sprite = null
