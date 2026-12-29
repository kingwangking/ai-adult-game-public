extends Node
## Focused gating, byte-validation and two-frame consumer checks for Player 1.

class FakeWorld:
	extends Node2D
	var map_id := "u3_frm_map_caixia_gate_cliff"
	var host_li_treatment_committed := true
	var host_wind_training_committed := true
	var host_caixia_raid_committed := true
	var host_return_home_committed := false

	func _host_story_event_committed(event_id: String, story_flag_id: String) -> bool:
		if event_id == "frm_event_li_chang_treatment" and story_flag_id == "frm.story.li_chang_treatment.completed":
			return host_li_treatment_committed
		if event_id == "frm_event_wind_art_training" and story_flag_id == "frm.story.wind_art_training.completed":
			return host_wind_training_committed
		if event_id == "frm_event_caixia_raid" and story_flag_id == "frm.story.caixia_raid.completed":
			return host_caixia_raid_committed
		if event_id == "frm_event_frm_return_home" and story_flag_id == "frm.story.frm_return_home.completed":
			return host_return_home_committed
		return false

class FakePlayer:
	extends PlayerEntity

	func _ready() -> void:
		pass

	func _process(_delta: float) -> void:
		pass

	func _physics_process(_delta: float) -> void:
		pass


const CAMPAIGN_SCRIPT = preload("res://scripts/frm/frm_campaign_state.gd")
const TRIAL_SCRIPT = preload("res://scripts/frm/frm_player18_idle_art_trial.gd")
const TRIAL_LOADER = preload("res://scripts/frm/reuse/frm_private_art_trial_loader.gd")
const ENABLE_ENVIRONMENT_VARIABLE := "FRM_PLAYER18_IDLE_ART_TRIAL"
const CANDIDATE_PATH := "internal_art/native-player18-idle-dot01/player18_down_idle_native_v02.png"
const EXPECTED_SHA256 := "290820cd13815db6bc179d587b1c48cecb0f08f2f896a3ea8351a45921af2d94"
const IMAGE_SIZE := Vector2i(40, 50)

var _passed := 0
var _failed: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var original_environment := OS.get_environment(ENABLE_ENVIRONMENT_VARIABLE)
	_check_real_candidate_load(original_environment)
	var fixture_root := "user://frm-player18-idle-art-test-%d" % Time.get_ticks_usec()
	var fixture_sha256 := _write_fixture(fixture_root)
	_check("40x50 test candidate is available", not fixture_sha256.is_empty())
	if fixture_sha256.is_empty():
		_finish(fixture_root, original_environment)
		return

	await _check_explicit_off(fixture_root, fixture_sha256)
	await _check_age_gate(fixture_root, fixture_sha256)
	await _check_scope_gates()
	await _check_missing_host_gate(fixture_root, fixture_sha256)
	await _check_bad_sha_gate(fixture_root, fixture_sha256)
	await _check_valid_player_one_replacement(fixture_root, fixture_sha256)
	await _check_late_player_signal(fixture_root, fixture_sha256)
	_check_campaign_gates()
	_finish(fixture_root, original_environment)


func _check_real_candidate_load(original_environment: String) -> void:
	var candidate_path := "res://" + CANDIDATE_PATH
	if not FileAccess.file_exists(candidate_path):
		print("FRM_PLAYER18_IDLE_ART_SKIP real_candidate_missing path=%s" % candidate_path)
		return
	OS.set_environment(ENABLE_ENVIRONMENT_VARIABLE, "1")
	var project_root := ProjectSettings.globalize_path("res://")
	var texture := TRIAL_LOADER.load_enabled_png(
		ENABLE_ENVIRONMENT_VARIABLE,
		CANDIDATE_PATH,
		EXPECTED_SHA256,
		IMAGE_SIZE,
		project_root
	)
	_check("real private 18-year-old PNG passes its pinned SHA and size", texture != null and texture.get_size() == Vector2(IMAGE_SIZE))
	OS.set_environment(ENABLE_ENVIRONMENT_VARIABLE, original_environment)


func _check_explicit_off(fixture_root: String, fixture_sha256: String) -> void:
	OS.set_environment(ENABLE_ENVIRONMENT_VARIABLE, "0")
	var world := await _make_world(true, 18, 18, 8)
	var player := await _make_player(world, 1)
	var original := (player.get_node("AnimatedSprite2D") as AnimatedSprite2D).sprite_frames
	var consumer := _make_consumer(fixture_root, fixture_sha256)
	world.add_child(consumer)
	await _wait_frames(2)
	_check("explicitly disabled trial leaves Player 1 on the shared frames",
		consumer.get("_trial_texture") == null
		and (player.get_node("AnimatedSprite2D") as AnimatedSprite2D).sprite_frames == original
		and not bool(consumer.call("_apply_loaded_trial", player)))
	await _discard_world(world)


func _check_age_gate(fixture_root: String, fixture_sha256: String) -> void:
	OS.set_environment(ENABLE_ENVIRONMENT_VARIABLE, "1")
	var world := await _make_world(true, 14, 14, 8)
	var player := await _make_player(world, 1)
	var sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var original := sprite.sprite_frames
	var consumer := _make_consumer(fixture_root, fixture_sha256)
	world.add_child(consumer)
	await _wait_frames(2)
	_check("age 14 remains outside the age-18 art window", not TRIAL_SCRIPT.target_level_is_eligible(world)
		and sprite.sprite_frames == original and not bool(consumer.call("_apply_loaded_trial", player)))
	await _discard_world(world)


func _check_missing_host_gate(fixture_root: String, fixture_sha256: String) -> void:
	OS.set_environment(ENABLE_ENVIRONMENT_VARIABLE, "1")
	var world := Node2D.new()
	add_child(world)
	var campaign := CAMPAIGN_SCRIPT.new() as FRMCampaignState
	campaign.name = "FRMCampaignState"
	world.add_child(campaign)
	await get_tree().process_frame
	_set_campaign(campaign, 18, 18, 8, true)
	var player := await _make_player(world, 1)
	var sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var original := sprite.sprite_frames
	var consumer := _make_consumer(fixture_root, fixture_sha256)
	world.add_child(consumer)
	await _wait_frames(2)
	_check("missing Host completion method fails closed and preserves frames",
		not TRIAL_SCRIPT.target_level_is_eligible(world) and sprite.sprite_frames == original
		and not bool(consumer.call("_apply_loaded_trial", player)))
	await _discard_world(world)


func _check_scope_gates() -> void:
	var world := await _make_world(true, 18, 18, 8)
	var campaign := world.get_node("FRMCampaignState") as FRMCampaignState
	_check("Caixia Cliff post-raid and pre-homeward is eligible",
		TRIAL_SCRIPT.target_level_is_eligible(world))
	world.map_id = "frm_map_shenshou_valley"
	_check("Shen Shou Valley post-raid is eligible for a legal return visit",
		TRIAL_SCRIPT.target_level_is_eligible(world))
	world.map_id = "frm_map_rural_village"
	_check("the village is eligible after the raid in the return-home chapter",
		TRIAL_SCRIPT.target_level_is_eligible(world))
	world.host_return_home_committed = true
	campaign.set_flag("frm_return_home_completed")
	_check("the village remains eligible during and after the committed return-home beat",
		TRIAL_SCRIPT.target_level_is_eligible(world))
	world.map_id = "frm_map_shenshou_valley"
	_check("Shen Shou Valley remains eligible for a legal post-homeward revisit",
		TRIAL_SCRIPT.target_level_is_eligible(world))
	world.map_id = "u3_frm_map_caixia_gate_cliff"
	_check("Caixia Cliff closes after Host and Campaign return-home completion",
		not TRIAL_SCRIPT.target_level_is_eligible(world))
	world.host_return_home_committed = false
	_check("Caixia Cliff remains closed when only the Campaign return-home flag remains",
		not TRIAL_SCRIPT.target_level_is_eligible(world))
	campaign.set_flag("frm_return_home_completed", false)
	_check("Caixia Cliff returns to its post-raid/pre-homeward eligibility",
		TRIAL_SCRIPT.target_level_is_eligible(world))
	world.host_caixia_raid_committed = false
	campaign.set_flag("frm_caixia_raid_completed", false)
	campaign.set_chapter("u4_frm_gc_caixia_conflict")
	_check("Caixia Cliff is eligible after Wind but before the raid receipt",
		TRIAL_SCRIPT.target_level_is_eligible(world))
	world.map_id = "frm_map_shenshou_valley"
	_check("Shen Shou Valley is eligible in the post-training/pre-raid chapter",
		TRIAL_SCRIPT.target_level_is_eligible(world))
	world.map_id = "frm_map_rural_village"
	_check("village is not eligible before the night raid has settled",
		not TRIAL_SCRIPT.target_level_is_eligible(world))
	world.map_id = "frm_map_qingniu_town"
	_check("unlisted same-age map remains outside the private trial scope",
		not TRIAL_SCRIPT.target_level_is_eligible(world))
	world.map_id = "frm_map_shenshou_valley"
	campaign.set_chapter("u4_frm_gc_li_chang_treatment")
	_check("the earlier treatment chapter is outside the post-training age-18 window",
		not TRIAL_SCRIPT.target_level_is_eligible(world))
	campaign.set_chapter("u4_frm_gc_caixia_conflict")
	world.host_li_treatment_committed = false
	_check("missing Host treatment receipt fails closed on the valley map",
		not TRIAL_SCRIPT.target_level_is_eligible(world))
	world.host_li_treatment_committed = true
	world.host_wind_training_committed = false
	_check("missing Host Wind receipt fails closed on the cliff map",
		not TRIAL_SCRIPT.target_level_is_eligible(world))
	await _discard_world(world)


func _check_bad_sha_gate(fixture_root: String, _fixture_sha256: String) -> void:
	OS.set_environment(ENABLE_ENVIRONMENT_VARIABLE, "1")
	var world := await _make_world(true, 18, 18, 8)
	var player := await _make_player(world, 1)
	var sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var original := sprite.sprite_frames
	var consumer := _make_consumer(fixture_root, "0".repeat(64))
	world.add_child(consumer)
	await _wait_frames(2)
	_check("bad SHA keeps the shared sprite frames without a partial swap",
		consumer.get("_trial_texture") == null and sprite.sprite_frames == original
		and not bool(consumer.call("_apply_loaded_trial", player)))
	await _discard_world(world)


func _check_valid_player_one_replacement(fixture_root: String, fixture_sha256: String) -> void:
	OS.set_environment(ENABLE_ENVIRONMENT_VARIABLE, "1")
	var world := await _make_world(true, 18, 18, 8)
	var player_one := await _make_player(world, 1)
	var player_two := await _make_player(world, 2)
	var sprite_one := player_one.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var sprite_two := player_two.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var original := sprite_one.sprite_frames
	var other_player_original := sprite_two.sprite_frames
	var sprite_position := sprite_one.position
	var sprite_offset := sprite_one.offset
	var sprite_scale := sprite_one.scale
	var collision := player_one.get_node("CollisionShape2D") as CollisionShape2D
	var collision_position := collision.position
	var collision_shape := collision.shape
	var consumer := _make_consumer(fixture_root, fixture_sha256)
	world.add_child(consumer)
	await _wait_frames(3)
	var replacement := sprite_one.sprite_frames
	_check("completed Host Wind, age 18/18 and layer 8 apply only to Player 1",
		TRIAL_SCRIPT.target_level_is_eligible(world) and consumer.get("_trial_texture") != null
		and replacement != original and sprite_two.sprite_frames == other_player_original)
	_check_replacement_frames(original, replacement, consumer.get("_trial_texture") as Texture2D)
	_check("sprite offset, scale and collision stay unchanged",
		sprite_one.position == sprite_position and sprite_one.offset == sprite_offset
		and sprite_one.scale == sprite_scale and collision.position == collision_position
		and collision.shape == collision_shape)
	var campaign := world.get_node("FRMCampaignState") as FRMCampaignState
	campaign.set_flag("frm_return_home_completed")
	await _wait_frames(3)
	_check("trial qualification loss restores the shared Player 1 frames immediately",
		sprite_one.sprite_frames == original and not TRIAL_SCRIPT.target_level_is_eligible(world))
	consumer.queue_free()
	await get_tree().process_frame
	_check("leaving the trial restores Player 1's original SpriteFrames", sprite_one.sprite_frames == original)
	await _discard_world(world)


func _check_late_player_signal(fixture_root: String, fixture_sha256: String) -> void:
	OS.set_environment(ENABLE_ENVIRONMENT_VARIABLE, "1")
	var world := await _make_world(true, 18, 18, 8)
	var consumer := _make_consumer(fixture_root, fixture_sha256)
	world.add_child(consumer)
	await _wait_frames(2)
	_check("consumer waits safely when Player 1 has not spawned yet", consumer.get("_original_sprite_frames").is_empty())
	var player := await _make_player(world, 1)
	var sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var original := sprite.sprite_frames
	Globals.player_added_to_scene.emit(player)
	await _wait_frames(3)
	_check("late Player 1 is trialed only after the existing player-added signal", sprite.sprite_frames != original)
	consumer.queue_free()
	await get_tree().process_frame
	_check("leaving after a late spawn restores its original frames", sprite.sprite_frames == original)
	await _discard_world(world)


func _check_replacement_frames(original: SpriteFrames, replacement: SpriteFrames, texture: Texture2D) -> void:
	var animation := StringName("idle-down")
	var idle_frames_match := replacement != null and replacement.has_animation(animation)
	if idle_frames_match:
		idle_frames_match = replacement.get_frame_count(animation) == 2 \
			and replacement.get_frame_texture(animation, 0) == texture \
			and replacement.get_frame_texture(animation, 1) == texture \
			and replacement.get_frame_duration(animation, 0) == original.get_frame_duration(animation, 0) \
			and replacement.get_frame_duration(animation, 1) == original.get_frame_duration(animation, 1) \
			and replacement.get_animation_speed(animation) == original.get_animation_speed(animation) \
			and replacement.get_animation_loop(animation) == original.get_animation_loop(animation)
	_check("only the two down-idle frames use the checked 40x50 image", idle_frames_match
		and original.get_frame_texture(animation, 0) != texture
		and original.get_frame_texture(animation, 1) != texture)
	var untouched_animations := replacement != null and replacement.get_animation_names() == original.get_animation_names()
	if untouched_animations:
		for name in original.get_animation_names():
			if StringName(name) == animation:
				continue
			if replacement.get_frame_count(name) != original.get_frame_count(name) \
				or replacement.get_animation_speed(name) != original.get_animation_speed(name) \
				or replacement.get_animation_loop(name) != original.get_animation_loop(name):
				untouched_animations = false
				break
			for frame_index in range(original.get_frame_count(name)):
				if not _same_frame(original.get_frame_texture(name, frame_index), replacement.get_frame_texture(name, frame_index)) \
					or replacement.get_frame_duration(name, frame_index) != original.get_frame_duration(name, frame_index):
					untouched_animations = false
					break
			if not untouched_animations:
				break
	_check("all non-down-idle animations retain their original frames and timing", untouched_animations)
	_check("original shared idle-down frames are not modified in place",
		original.get_frame_texture(animation, 0) != texture and original.get_frame_texture(animation, 1) != texture)


func _same_frame(first: Texture2D, second: Texture2D) -> bool:
	if first == second:
		return true
	if first is AtlasTexture and second is AtlasTexture:
		return first.atlas == second.atlas and first.region == second.region
	return first != null and second != null and first.get_size() == second.get_size()


func _check_campaign_gates() -> void:
	var campaign := CAMPAIGN_SCRIPT.new() as FRMCampaignState
	campaign.protagonist_age_min = 18
	campaign.protagonist_age_max = 18
	campaign.changchun_gong_layer = 8
	var missing_flags := TRIAL_SCRIPT.campaign_state_is_eligible(campaign, true, true)
	campaign.set_flag("frm_li_chang_treatment_completed")
	campaign.set_flag("frm_wind_art_training_completed")
	campaign.changchun_gong_layer = 7
	var layer_seven := TRIAL_SCRIPT.campaign_state_is_eligible(campaign, true, true)
	campaign.changchun_gong_layer = 8
	var missing_treatment_receipt := TRIAL_SCRIPT.campaign_state_is_eligible(campaign, false, true)
	var missing_wind_receipt := TRIAL_SCRIPT.campaign_state_is_eligible(campaign, true, false)
	_check("age, treatment/Wind flags, eighth-layer and both Host receipts are required",
		not missing_flags and not layer_seven and not missing_treatment_receipt
		and not missing_wind_receipt and TRIAL_SCRIPT.campaign_state_is_eligible(campaign, true, true))


func _make_world(host_complete: bool, age_min: int, age_max: int, layer: int) -> FakeWorld:
	var world := FakeWorld.new()
	world.host_wind_training_committed = host_complete
	add_child(world)
	var campaign := CAMPAIGN_SCRIPT.new() as FRMCampaignState
	campaign.name = "FRMCampaignState"
	world.add_child(campaign)
	await get_tree().process_frame
	_set_campaign(campaign, age_min, age_max, layer, true)
	campaign.set_flag("frm_caixia_raid_completed")
	campaign.set_chapter("u4_frm_gc_return_home")
	return world


func _set_campaign(campaign: FRMCampaignState, age_min: int, age_max: int, layer: int, training_complete: bool) -> void:
	campaign.protagonist_age_min = age_min
	campaign.protagonist_age_max = age_max
	campaign.changchun_gong_layer = layer
	campaign.set_flag("frm_li_chang_treatment_completed", training_complete)
	if training_complete:
		campaign.set_flag("frm_wind_art_training_completed")
	else:
		campaign.set_flag("frm_wind_art_training_completed", false)


func _make_player(world: Node, player_id: int) -> PlayerEntity:
	var player := FakePlayer.new() as PlayerEntity
	player.player_id = player_id
	player.add_to_group(Const.GROUP.PLAYER)
	var jumper := Path2D.new()
	jumper.name = "Jumper"
	jumper.unique_name_in_owner = true
	player.add_child(jumper)
	jumper.owner = player
	var sprite := AnimatedSprite2D.new()
	sprite.name = "AnimatedSprite2D"
	sprite.position = Vector2(3, -4)
	sprite.offset = Vector2(5, 7)
	sprite.scale = Vector2(1.1, 0.9)
	sprite.sprite_frames = _make_source_frames()
	player.add_child(sprite)
	var collision := CollisionShape2D.new()
	collision.name = "CollisionShape2D"
	collision.position = Vector2(-2, 6)
	collision.shape = CircleShape2D.new()
	(collision.shape as CircleShape2D).radius = 13.0
	player.add_child(collision)
	world.add_child(player)
	await get_tree().process_frame
	return player


func _make_source_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	var idle_textures: Array[Texture2D] = [_solid_texture(Color("653d32")), _solid_texture(Color("7c4a39"))]
	frames.add_animation("idle-down")
	frames.set_animation_speed("idle-down", 6.5)
	frames.set_animation_loop("idle-down", true)
	frames.add_frame("idle-down", idle_textures[0], 0.75)
	frames.add_frame("idle-down", idle_textures[1], 1.25)
	frames.add_animation("walk-down")
	frames.set_animation_speed("walk-down", 8.0)
	frames.set_animation_loop("walk-down", false)
	frames.add_frame("walk-down", _solid_texture(Color("345466")), 1.0)
	frames.add_frame("walk-down", _solid_texture(Color("426a5b")), 0.5)
	frames.add_animation("attack-down")
	frames.set_animation_speed("attack-down", 5.0)
	frames.set_animation_loop("attack-down", true)
	frames.add_frame("attack-down", _solid_texture(Color("963642")), 1.0)
	return frames


func _solid_texture(color: Color) -> Texture2D:
	var image := Image.create(IMAGE_SIZE.x, IMAGE_SIZE.y, false, Image.FORMAT_RGBA8)
	image.fill(color)
	return ImageTexture.create_from_image(image)


func _make_consumer(fixture_root: String, expected_sha256: String) -> Node:
	var consumer := TRIAL_SCRIPT.new() as Node
	consumer.set("_test_candidate_root_override", fixture_root)
	consumer.set("_test_expected_sha256_override", expected_sha256)
	return consumer


func _write_fixture(root: String) -> String:
	var path := root.path_join(CANDIDATE_PATH)
	var absolute_parent := ProjectSettings.globalize_path(path.get_base_dir())
	if DirAccess.make_dir_recursive_absolute(absolute_parent) != OK:
		return ""
	var image := Image.create(IMAGE_SIZE.x, IMAGE_SIZE.y, false, Image.FORMAT_RGBA8)
	if image == null or image.is_empty():
		return ""
	image.fill(Color("d68d54"))
	image.set_pixel(0, 0, Color("3d6257"))
	if image.save_png(path) != OK:
		return ""
	return FileAccess.get_sha256(path).to_lower()


func _discard_world(world: Node) -> void:
	world.queue_free()
	await get_tree().process_frame


func _wait_frames(count: int) -> void:
	for _frame in range(count):
		await get_tree().process_frame


func _finish(fixture_root: String, original_environment: String) -> void:
	OS.set_environment(ENABLE_ENVIRONMENT_VARIABLE, original_environment)
	var path := fixture_root.path_join(CANDIDATE_PATH)
	var absolute_path := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(absolute_path)
	var directory := path.get_base_dir()
	while directory.begins_with(fixture_root) and directory != fixture_root:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(directory))
		directory = directory.get_base_dir()
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(fixture_root)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(fixture_root))
	print("FRM_PLAYER18_IDLE_ART_RESULT passed=%d failed=%d" % [_passed, _failed.size()])
	for failure in _failed:
		push_error(failure)
	get_tree().quit(0 if _failed.is_empty() else 1)


func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("FRM_PLAYER18_IDLE_ART_PASS ", label)
	else:
		_failed.append(label)
		push_error("FRM_PLAYER18_IDLE_ART_FAIL " + label)
