class_name FRMPlayer18IdleArtTrial
extends Node
## Explicit private 18-year-old idle portrait trial. This only replaces the two
## down-idle SpriteFrames on Player 1 after the existing Host progression gate.

const TRIAL_LOADER := preload("res://scripts/frm/reuse/frm_private_art_trial_loader.gd")
const ENABLE_ENVIRONMENT_VARIABLE := "FRM_PLAYER18_IDLE_ART_TRIAL"
const CANDIDATE_PATH := "internal_art/native-player18-idle-dot01/player18_down_idle_native_v02.png"
const EXPECTED_SHA256 := "290820cd13815db6bc179d587b1c48cecb0f08f2f896a3ea8351a45921af2d94"
const EXPECTED_IMAGE_SIZE := Vector2i(40, 50)
const LI_TREATMENT_EVENT_ID := "frm_event_li_chang_treatment"
const LI_TREATMENT_STORY_FLAG := "frm.story.li_chang_treatment.completed"
const WIND_TRAINING_EVENT_ID := "frm_event_wind_art_training"
const WIND_TRAINING_STORY_FLAG := "frm.story.wind_art_training.completed"
const CAIXIA_RAID_EVENT_ID := "frm_event_caixia_raid"
const CAIXIA_RAID_STORY_FLAG := "frm.story.caixia_raid.completed"
const RETURN_HOME_EVENT_ID := "frm_event_frm_return_home"
const RETURN_HOME_STORY_FLAG := "frm.story.frm_return_home.completed"
const SHENSHOU_VALLEY_MAP_ID := "frm_map_shenshou_valley"
const CAIXIA_GATE_CLIFF_MAP_ID := "u3_frm_map_caixia_gate_cliff"
const RURAL_VILLAGE_MAP_ID := "frm_map_rural_village"
const CAMPAIGN_TRAINING_FLAG := "frm_wind_art_training_completed"
const CAMPAIGN_TREATMENT_FLAG := "frm_li_chang_treatment_completed"
const CAMPAIGN_RAID_FLAG := "frm_caixia_raid_completed"
const CAMPAIGN_RETURN_HOME_FLAG := "frm_return_home_completed"
const CAIXIA_CONFLICT_CHAPTER_ID := "u4_frm_gc_caixia_conflict"
const RETURN_HOME_CHAPTER_ID := "u4_frm_gc_return_home"
const TARGET_PLAYER_ID := 1
const IDLE_DOWN_ANIMATION: StringName = &"idle-down"

# Only the focused runner sets these non-exported seams to isolate temporary
# candidate files. Game scenes leave both empty and use the pinned production SHA.
var _test_candidate_root_override := ""
var _test_expected_sha256_override := ""

var _trial_texture: Texture2D
var _trial_sha256 := ""
var _original_sprite_frames: Dictionary[int, SpriteFrames] = {}
var _pending_player_ids: Dictionary[int, bool] = {}
var _last_campaign_revision := -1


func _ready() -> void:
	if OS.get_environment(ENABLE_ENVIRONMENT_VARIABLE) != "1":
		print("FRM_PLAYER18_IDLE_ART_TRIAL_DISABLED reason=explicit_internal_trial_flag_required fallback=shared_player")
		set_process(false)
		return

	var expected_sha256 := EXPECTED_SHA256
	if not _test_expected_sha256_override.is_empty():
		expected_sha256 = _test_expected_sha256_override
	_trial_texture = TRIAL_LOADER.load_enabled_png(
		ENABLE_ENVIRONMENT_VARIABLE,
		CANDIDATE_PATH,
		expected_sha256,
		EXPECTED_IMAGE_SIZE,
		_test_candidate_root_override
	)
	if _trial_texture == null:
		print("FRM_PLAYER18_IDLE_ART_TRIAL_REJECTED reason=missing_sha_size_or_decode fallback=shared_player")
		set_process(false)
		return
	_trial_sha256 = expected_sha256

	if not Globals.player_added_to_scene.is_connected(_on_player_added):
		Globals.player_added_to_scene.connect(_on_player_added)
	call_deferred("_refresh_target")
	print("FRM_PLAYER18_IDLE_ART_TRIAL_READY sha256=%s size=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % [expected_sha256, str(EXPECTED_IMAGE_SIZE)])


func _process(_delta: float) -> void:
	var campaign := _campaign_state()
	if campaign == null or campaign.revision == _last_campaign_revision:
		return
	_refresh_target()


func _exit_tree() -> void:
	if Globals.player_added_to_scene.is_connected(_on_player_added):
		Globals.player_added_to_scene.disconnect(_on_player_added)
	_restore_original_frames()
	_pending_player_ids.clear()
	_trial_texture = null


func _campaign_state() -> FRMCampaignState:
	var level := get_parent()
	if level == null:
		return null
	return level.get_node_or_null("FRMCampaignState") as FRMCampaignState


func _refresh_target() -> void:
	var campaign := _campaign_state()
	if campaign == null:
		_restore_original_frames()
		return
	_last_campaign_revision = campaign.revision
	if not target_level_is_eligible(get_parent()):
		_restore_original_frames()
		return
	var player := Globals.get_player(TARGET_PLAYER_ID) as PlayerEntity
	if player != null:
		_queue_player_apply(player)


func _on_player_added(player: PlayerEntity) -> void:
	_queue_player_apply(player)


func _queue_player_apply(player: PlayerEntity) -> void:
	if not is_instance_valid(player) or player.player_id != TARGET_PLAYER_ID:
		return
	var instance_id := player.get_instance_id()
	if _original_sprite_frames.has(instance_id) or _pending_player_ids.has(instance_id):
		return
	_pending_player_ids[instance_id] = true
	_apply_after_ready.call_deferred(player, instance_id)


func _apply_after_ready(player: PlayerEntity, instance_id: int) -> void:
	await get_tree().process_frame
	_pending_player_ids.erase(instance_id)
	if not is_instance_valid(player) or not player.is_inside_tree() or player.player_id != TARGET_PLAYER_ID:
		return
	_apply_loaded_trial(player)


func _apply_loaded_trial(player: PlayerEntity) -> bool:
	if OS.get_environment(ENABLE_ENVIRONMENT_VARIABLE) != "1" or _trial_texture == null:
		return false
	if not is_instance_valid(player) or not player.is_inside_tree() or player.player_id != TARGET_PLAYER_ID:
		return false
	if not target_level_is_eligible(get_parent()):
		return false
	var sprite := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite == null or sprite.sprite_frames == null:
		print("FRM_PLAYER18_IDLE_ART_TRIAL_REJECTED reason=player_sprite_missing fallback=shared_player")
		return false
	if _original_sprite_frames.has(player.get_instance_id()):
		return true
	var replacement := make_trial_sprite_frames(sprite.sprite_frames, _trial_texture)
	if replacement == null:
		print("FRM_PLAYER18_IDLE_ART_TRIAL_REJECTED reason=idle_down_animation_mismatch fallback=shared_player")
		return false
	_original_sprite_frames[player.get_instance_id()] = sprite.sprite_frames
	sprite.sprite_frames = replacement
	print("FRM_PLAYER18_IDLE_ART_TRIAL_ACTIVE player_id=1 frames=2 sha256=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % _trial_sha256)
	return true


func _restore_original_frames() -> void:
	for instance_id in _original_sprite_frames.keys():
		var player := instance_from_id(int(instance_id)) as PlayerEntity
		if is_instance_valid(player):
			var sprite := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
			if sprite != null:
				sprite.sprite_frames = _original_sprite_frames[instance_id]
	_original_sprite_frames.clear()


static func target_level_is_eligible(level: Node) -> bool:
	if level == null \
		or not level.has_method("_host_story_event_committed"):
		return false
	var campaign := level.get_node_or_null("FRMCampaignState") as FRMCampaignState
	if campaign == null:
		return false
	var map_id := str(level.get("map_id"))
	var host_wind_training_committed := bool(level.call(
		"_host_story_event_committed",
		WIND_TRAINING_EVENT_ID,
		WIND_TRAINING_STORY_FLAG
	))
	var host_li_treatment_committed := bool(level.call(
		"_host_story_event_committed",
		LI_TREATMENT_EVENT_ID,
		LI_TREATMENT_STORY_FLAG
	))
	if not campaign_state_is_eligible(campaign, host_li_treatment_committed, host_wind_training_committed):
		return false
	var host_caixia_raid_committed := bool(level.call(
		"_host_story_event_committed",
		CAIXIA_RAID_EVENT_ID,
		CAIXIA_RAID_STORY_FLAG
	))
	var host_return_home_committed := bool(level.call(
		"_host_story_event_committed",
		RETURN_HOME_EVENT_ID,
		RETURN_HOME_STORY_FLAG
	))
	return map_story_scope_is_eligible(map_id, campaign, host_caixia_raid_committed, host_return_home_committed)


static func campaign_state_is_eligible(
	campaign: FRMCampaignState,
	host_li_treatment_committed: bool,
	host_wind_training_committed: bool
) -> bool:
	return campaign != null \
		and host_li_treatment_committed \
		and host_wind_training_committed \
		and campaign.has_flag(CAMPAIGN_TREATMENT_FLAG) \
		and campaign.has_flag(CAMPAIGN_TRAINING_FLAG) \
		and campaign.protagonist_age_min == 18 \
		and campaign.protagonist_age_max == 18 \
		and campaign.changchun_gong_layer >= 8


static func map_story_scope_is_eligible(
	map_id: String,
	campaign: FRMCampaignState,
	host_caixia_raid_committed: bool,
	host_return_home_committed: bool
) -> bool:
	if campaign == null:
		return false
	var chapter_id := campaign.chapter_id
	var campaign_raid_completed := campaign.has_flag(CAMPAIGN_RAID_FLAG)
	var campaign_return_home_completed := campaign.has_flag(CAMPAIGN_RETURN_HOME_FLAG)
	match map_id:
		SHENSHOU_VALLEY_MAP_ID:
			if chapter_id == CAIXIA_CONFLICT_CHAPTER_ID:
				return not host_caixia_raid_committed and not campaign_raid_completed \
					and not host_return_home_committed and not campaign_return_home_completed
			if chapter_id == RETURN_HOME_CHAPTER_ID:
				return host_caixia_raid_committed and campaign_raid_completed
			return false
		CAIXIA_GATE_CLIFF_MAP_ID:
			if chapter_id == CAIXIA_CONFLICT_CHAPTER_ID:
				return not host_caixia_raid_committed and not campaign_raid_completed \
					and not host_return_home_committed and not campaign_return_home_completed
			if chapter_id == RETURN_HOME_CHAPTER_ID:
				return host_caixia_raid_committed and campaign_raid_completed \
					and not host_return_home_committed and not campaign_return_home_completed
			return false
		RURAL_VILLAGE_MAP_ID:
			return chapter_id == RETURN_HOME_CHAPTER_ID \
				and host_caixia_raid_committed and campaign_raid_completed
	return false


static func make_trial_sprite_frames(source: SpriteFrames, trial_texture: Texture2D) -> SpriteFrames:
	if source == null or trial_texture == null or trial_texture.get_size() != Vector2(EXPECTED_IMAGE_SIZE):
		return null
	if not source.has_animation(IDLE_DOWN_ANIMATION) or source.get_frame_count(IDLE_DOWN_ANIMATION) != 2:
		return null
	var replacement := source.duplicate(true) as SpriteFrames
	if replacement == null:
		return null
	for frame_index in range(2):
		var duration := source.get_frame_duration(IDLE_DOWN_ANIMATION, frame_index)
		replacement.set_frame(IDLE_DOWN_ANIMATION, frame_index, trial_texture, duration)
	return replacement
