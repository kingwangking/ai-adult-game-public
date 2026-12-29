extends Node
## Checks private Web02 art is consumed only by the two pinned G08 practice roles.

const RUSHER_SCENE := preload("res://entities/enemies/g08/g08_practice_rusher.tscn")
const SKIRMISHER_SCENE := preload("res://entities/enemies/g08/g08_practice_skirmisher.tscn")
const BASE_ENEMY_SCENE := preload("res://entities/enemies/g08/g08_practice_enemy_base.tscn")
const ART_TRIAL_FLAG := "FRM_WEB02_PRACTICE_ENEMY_ART_TRIAL"
const ENEMY_ATLAS_PATH := "res://entities/enemies/enemy-1.png"
const DIRECTIONS := ["down", "left", "right", "up"]
const ACTIONS := ["attack", "hurt", "idle", "run", "walk"]
const CELL_SIZE := Vector2i(40, 50)
const SHEET_SIZE := Vector2i(600, 200)
const RUSHER_SHEET_PATH := "res://internal_art/web02/g08_gpweb02_rusher_600x200.png"
const SKIRMISHER_SHEET_PATH := "res://internal_art/web02/g08_gpweb02_skirmisher_600x200.png"

var _passed := 0
var _failed := 0
var _previous_trial_flag := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")


func _run() -> void:
	_previous_trial_flag = OS.get_environment(ART_TRIAL_FLAG)
	OS.set_environment(ART_TRIAL_FLAG, "0")
	var rusher_off := _make_enemy(RUSHER_SCENE, Vector2(-48, 0))
	var skirmisher_off := _make_enemy(SKIRMISHER_SCENE, Vector2(48, 0))
	var rusher_off_sprite := rusher_off.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var skirmisher_off_sprite := skirmisher_off.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var rusher_off_frames := rusher_off_sprite.sprite_frames
	var skirmisher_off_frames := skirmisher_off_sprite.sprite_frames
	add_child(rusher_off)
	add_child(skirmisher_off)
	await _wait_frames(3)
	_check("trial flag OFF preserves each role's original local SpriteFrames",
		rusher_off_sprite.sprite_frames == rusher_off_frames
		and skirmisher_off_sprite.sprite_frames == skirmisher_off_frames)
	_check("OFF fallback keeps all five actions and four directions visible in enemy-1 bounds",
		_has_original_enemy_frames(rusher_off_frames)
		and _has_original_enemy_frames(skirmisher_off_frames))
	rusher_off.queue_free()
	skirmisher_off.queue_free()
	await _wait_frames(2)

	OS.set_environment(ART_TRIAL_FLAG, "1")
	var rusher := _make_enemy(RUSHER_SCENE, Vector2(-48, 0))
	var skirmisher := _make_enemy(SKIRMISHER_SCENE, Vector2(48, 0))
	var rusher_sprite := rusher.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var skirmisher_sprite := skirmisher.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var rusher_original_frames := rusher_sprite.sprite_frames
	var skirmisher_original_frames := skirmisher_sprite.sprite_frames
	add_child(rusher)
	add_child(skirmisher)
	await _wait_frames(3)
	var rusher_frames := rusher_sprite.sprite_frames
	var skirmisher_frames := skirmisher_sprite.sprite_frames
	_check("enabled trial duplicates role-local SpriteFrames instead of mutating shared enemy resources",
		rusher_frames != rusher_original_frames
		and skirmisher_frames != skirmisher_original_frames
		and rusher_frames != skirmisher_frames)
	_check("rusher consumes its exact pinned WEB02 sheet bytes",
		_sheet_matches_file(_sheet_from_frames(rusher_frames), RUSHER_SHEET_PATH))
	_check("skirmisher consumes its exact pinned WEB02 sheet bytes",
		_sheet_matches_file(_sheet_from_frames(skirmisher_frames), SKIRMISHER_SHEET_PATH))
	for action in ACTIONS:
		for direction in DIRECTIONS:
			var animation_name := StringName("%s-%s" % [action, direction])
			_check("rusher %s maps the intended three-column action and direction cells" % animation_name,
				_trial_animation_matches(rusher_frames, rusher_original_frames, animation_name))
			_check("skirmisher %s maps the intended three-column action and direction cells" % animation_name,
				_trial_animation_matches(skirmisher_frames, skirmisher_original_frames, animation_name))
	_check("melee and ranged bodies keep their original distinct scene tints",
		rusher_sprite.self_modulate.r > rusher_sprite.self_modulate.b
		and skirmisher_sprite.self_modulate.b > skirmisher_sprite.self_modulate.r
		and rusher_sprite.self_modulate != skirmisher_sprite.self_modulate)
	var rusher_badge := rusher_sprite.get_node("RoleBadge") as Node2D
	var skirmisher_badge := skirmisher_sprite.get_node("RoleBadge") as Node2D
	_check("both role badges stay beside the body above the consumed art",
		rusher_badge.visible and skirmisher_badge.visible
		and rusher_badge.position == Vector2(26, 0)
		and skirmisher_badge.position == Vector2(26, 0)
		and rusher_badge.z_index == 12 and skirmisher_badge.z_index == 12)
	_check("the melee and ranged badges retain their separate combat silhouettes",
		rusher_badge.get_node("SlashA") is Line2D
		and rusher_badge.get_node("SlashB") is Line2D
		and skirmisher_badge.get_node("FanLeft") is Line2D
		and skirmisher_badge.get_node("FanCenter") is Line2D
		and skirmisher_badge.get_node("FanRight") is Line2D)
	_check("visual substitution leaves HP, speed and combat patterns unchanged",
		rusher.health_controller.hp == rusher.health_controller.max_hp
		and skirmisher.health_controller.hp == skirmisher.health_controller.max_hp
		and is_equal_approx(rusher.max_speed, 86.0)
		and is_equal_approx(skirmisher.max_speed, 72.0)
		and StringName(rusher.tuning.attack_pattern) == &"sweep"
		and StringName(skirmisher.tuning.attack_pattern) == &"fan_volley")
	rusher_sprite.sprite_frames = rusher_original_frames
	skirmisher_sprite.sprite_frames = skirmisher_original_frames
	rusher_frames = null
	skirmisher_frames = null
	await _wait_frames(2)

	await _test_corrupt_candidate_fallback()
	await _test_unknown_role_fallback()
	rusher.queue_free()
	skirmisher.queue_free()
	await _wait_frames(2)
	OS.set_environment(ART_TRIAL_FLAG, _previous_trial_flag)
	print("G08_PRACTICE_ENEMY_READABILITY_RESULT passed=%d failed=%d" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)


func _make_enemy(scene: PackedScene, enemy_position: Vector2) -> G08PracticeEnemy:
	var enemy := scene.instantiate() as G08PracticeEnemy
	if enemy.combat_brain != null:
		enemy.combat_brain.disabled = true
	enemy.position = enemy_position
	return enemy


func _test_corrupt_candidate_fallback() -> void:
	var test_root := ProjectSettings.globalize_path("user://g08-web02-corrupt-candidate")
	var bad_path := test_root.path_join("internal_art/web02/g08_gpweb02_rusher_600x200.png")
	var directory_result := DirAccess.make_dir_recursive_absolute(bad_path.get_base_dir())
	var candidate_file := FileAccess.open(bad_path, FileAccess.WRITE)
	if (directory_result != OK and directory_result != ERR_ALREADY_EXISTS) or candidate_file == null:
		_check("corrupt-candidate fixture can be written", false)
		return
	candidate_file.store_buffer(PackedByteArray([0, 1, 2, 3, 4, 5, 6, 7]))
	candidate_file.close()
	OS.set_environment(ART_TRIAL_FLAG, "1")
	var enemy := RUSHER_SCENE.instantiate() as G08PracticeEnemy
	var sprite := enemy.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var original_frames := sprite.sprite_frames
	var applied := bool(enemy.call("_apply_web02_practice_enemy_art_trial", test_root))
	OS.set_environment(ART_TRIAL_FLAG, "0")
	if enemy.combat_brain != null:
		enemy.combat_brain.disabled = true
	add_child(enemy)
	await _wait_frames(2)
	_check("bad candidate bytes are rejected and leave the original rusher frames active",
		not applied and sprite.sprite_frames == original_frames
		and _has_original_enemy_frames(sprite.sprite_frames))
	enemy.queue_free()
	await _wait_frames(2)
	DirAccess.remove_absolute(bad_path)
	DirAccess.remove_absolute(bad_path.get_base_dir())
	DirAccess.remove_absolute(test_root.path_join("internal_art"))
	DirAccess.remove_absolute(test_root)


func _test_unknown_role_fallback() -> void:
	OS.set_environment(ART_TRIAL_FLAG, "1")
	var unknown_role := _make_enemy(BASE_ENEMY_SCENE, Vector2.ZERO)
	var sprite := unknown_role.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var original_frames := sprite.sprite_frames
	add_child(unknown_role)
	await _wait_frames(2)
	_check("flag ON does not apply WEB02 sheets to the unlisted base practice scene",
		unknown_role.scene_file_path == "res://entities/enemies/g08/g08_practice_enemy_base.tscn"
		and sprite.sprite_frames == original_frames
		and _has_original_enemy_frames(sprite.sprite_frames))
	unknown_role.queue_free()
	await _wait_frames(2)


func _trial_animation_matches(frames: SpriteFrames, original_frames: SpriteFrames, animation_name: StringName) -> bool:
	if frames.get_animation_names().size() != original_frames.get_animation_names().size():
		return false
	if not frames.has_animation(animation_name) or not original_frames.has_animation(animation_name):
		return false
	if frames.get_frame_count(animation_name) != original_frames.get_frame_count(animation_name) \
		or frames.get_animation_loop(animation_name) != original_frames.get_animation_loop(animation_name) \
		or not is_equal_approx(frames.get_animation_speed(animation_name), original_frames.get_animation_speed(animation_name)):
		return false
	var action := String(animation_name).get_slice("-", 0)
	var direction := String(animation_name).get_slice("-", 1)
	var action_index := ACTIONS.find(action)
	var direction_index := DIRECTIONS.find(direction)
	if action_index < 0 or direction_index < 0:
		return false
	for frame_index in range(frames.get_frame_count(animation_name)):
		if not is_equal_approx(
			frames.get_frame_duration(animation_name, frame_index),
			original_frames.get_frame_duration(animation_name, frame_index)
		):
			return false
		var frame := frames.get_frame_texture(animation_name, frame_index) as AtlasTexture
		var expected_region := Rect2(
			float((action_index * 3 + frame_index) * CELL_SIZE.x),
			float(direction_index * CELL_SIZE.y),
			float(CELL_SIZE.x),
			float(CELL_SIZE.y)
		)
		if frame == null or frame.atlas == null or frame.atlas.get_size() != Vector2(SHEET_SIZE) \
			or not frame.filter_clip \
			or frame.region != expected_region or not _texture_has_visible_pixel(frame):
			return false
	return true


func _sheet_from_frames(frames: SpriteFrames) -> Texture2D:
	if frames == null or not frames.has_animation("idle-down") or frames.get_frame_count("idle-down") == 0:
		return null
	var first_frame := frames.get_frame_texture("idle-down", 0) as AtlasTexture
	return first_frame.atlas if first_frame != null else null


func _sheet_matches_file(sheet: Texture2D, path: String) -> bool:
	if sheet == null or sheet.get_size() != Vector2(SHEET_SIZE):
		return false
	var expected_image := Image.new()
	if expected_image.load(ProjectSettings.globalize_path(path)) != OK or expected_image.get_size() != SHEET_SIZE:
		return false
	var actual_image := sheet.get_image()
	return actual_image != null and not actual_image.is_empty() \
		and actual_image.get_size() == SHEET_SIZE \
		and actual_image.get_data() == expected_image.get_data()


func _has_original_enemy_frames(frames: SpriteFrames) -> bool:
	if frames == null:
		return false
	for action in ACTIONS:
		for direction in DIRECTIONS:
			var animation_name := StringName("%s-%s" % [action, direction])
			if not frames.has_animation(animation_name) or frames.get_frame_count(animation_name) == 0:
				return false
			for frame_index in range(frames.get_frame_count(animation_name)):
				var frame := frames.get_frame_texture(animation_name, frame_index) as AtlasTexture
				if frame == null or frame.atlas.resource_path != ENEMY_ATLAS_PATH \
					or not _atlas_region_is_in_bounds(frame) or not _texture_has_visible_pixel(frame):
					return false
	return true


func _atlas_region_is_in_bounds(texture: AtlasTexture) -> bool:
	var region := texture.region
	var atlas_size := texture.atlas.get_size()
	return region.size == Vector2(CELL_SIZE) \
		and region.position.x >= 0.0 and region.position.y >= 0.0 \
		and region.end.x <= atlas_size.x and region.end.y <= atlas_size.y


func _texture_has_visible_pixel(texture: Texture2D) -> bool:
	var image := texture.get_image()
	if image == null or image.is_empty():
		return false
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			if image.get_pixel(x, y).a > 0.01:
				return true
	return false


func _wait_frames(count: int) -> void:
	for _index in count:
		await get_tree().process_frame


func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("G08_PRACTICE_ENEMY_READABILITY_PASS " + label)
	else:
		_failed += 1
		push_error("G08_PRACTICE_ENEMY_READABILITY_FAIL " + label)
