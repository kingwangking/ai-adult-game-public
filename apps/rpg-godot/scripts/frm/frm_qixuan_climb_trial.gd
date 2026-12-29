extends "res://scripts/frm/frm_world_level.gd"
## Continuous, player-controlled CH0003–CH0005 ascent on the existing intake map.
## Campaign outcomes and Host presentation remain owned by FRMWorldLevel.

enum CoursePhase {
	NOT_STARTED,
	WALK_TO_BAMBOO,
	WALK_TO_ROCK,
	CLIMB_ROCK,
	WALK_TO_ROPE,
	CLIMB_ROPE,
	WALK_TO_NOON,
	SETTLEMENT_READY,
	SETTLEMENT_PENDING,
	COMPLETE,
}

const COURSE_MAP_ID := "frm_map_caixia_intake_route"
const COURSE_MARKERS := ["bamboo_slope", "rock_face", "rope_climb"]
const CANDIDATE_ART_ENV := "OPENING_ART_TRIAL"
const CANDIDATE_ART_ROOT_ENV := "OPENING_ART_ROOT"
const CANDIDATE_ART_FILE := "20261029-GCH-OPEN-01-B3-qixuan-climb-background-candidate-C-ART-PROVISIONAL.png"
const CANDIDATE_ART_REPO_PATH := "docs/product/game-design/art/candidates/" + CANDIDATE_ART_FILE
const CANDIDATE_ART_SHA256 := "f8ee1c9e1cdc9166aef9c6b1813bd2f6b62c179465c03ce2080f043274fa50b2"
const CANDIDATE_ART_SIZE := Vector2i(1672, 941)
const CANDIDATE_ART_WORLD_SIZE := Vector2(1024.0, 576.0)
const CANDIDATE_ART_LOADER := preload("res://scripts/frm/reuse/frm_private_art_trial_loader.gd")
const CANDIDATE_ROPE_POSE_FILE := "20261029-GCH-OPEN-01-B3-hanli-climbing-rope-back-static-candidate-A-ART-PROVISIONAL.png"
const CANDIDATE_ROPE_POSE_REPO_PATH := "docs/product/game-design/art/candidates/" + CANDIDATE_ROPE_POSE_FILE
const CANDIDATE_ROPE_POSE_SHA256 := "bb3c457c7cee3cf5c78f7fa5de2f9e7f8a0c062ac2d5bdadbe8dc7c110faab02"
const CANDIDATE_ROPE_POSE_SIZE := Vector2i(1024, 1536)
const CANDIDATE_ROPE_POSE_VISIBLE_SOURCE_HEIGHT := 1339.0
# The source alpha bounds are (303,84)–(786,1422). Keep the visible figure near
# 48 WU tall and place its raised right hand on the player/rope contact point.
const CANDIDATE_ROPE_POSE_HAND_ANCHOR := Vector2(620.0, 140.0)
const CANDIDATE_ROPE_POSE_VISIBLE_HEIGHT := 48.0
const COURSE_HANLI_IMAGE_PATH := "res://local/art_trials/20261029-hanli-early-youth-town-static-turnaround-candidate-a-ART-PROVISIONAL.png"
const COURSE_HANLI_FRAMES_PATH := "res://resources/art_trials/hanli-early-youth-town-static-turnaround-candidate-a-ART-PROVISIONAL.tres"
const COURSE_HANLI_SHA256 := "7e0d8b62b35ae2b4df2f9f85fb9d83a476068bad5df8d8e53b12d27939e215c0"
const COURSE_HANLI_FRAME_SIZE := Vector2(320.0, 960.0)
const COURSE_HANLI_FOOT_BASELINE := 945.0
const COURSE_HANLI_DISPLAY_HEIGHT := 33.75
const COURSE_HANLI_NODE_NAME := "QixuanClimbHanLiStaticArt"
const COURSE_HANLI_IDLE_ANIMATIONS := ["idle-down", "idle-left", "idle-right", "idle-up"]
const OPENING_TRAINING_LEVEL := "res://scenes/levels/frm_opening_training_level.tscn"

const FALLBACK_BRIEFING_POSITION := Vector2(170.0, 310.0)
const FALLBACK_BAMBOO_POSITION := Vector2(304.0, 392.0)
const FALLBACK_ROCK_BASE := Vector2(510.0, 398.0)
const FALLBACK_ROCK_TOP := Vector2(510.0, 178.0)
const FALLBACK_ROPE_BASE := Vector2(686.0, 276.0)
const FALLBACK_ROPE_TOP := Vector2(800.0, 128.0)
const FALLBACK_NOON_POSITION := Vector2(922.0, 390.0)

# Candidate C is almost exactly 16:9. These anchors follow the lower trail, the
# short vertical rope to its middle ledge, then the diagonal fixed rope and upper trail.
# The arrival is already on the lower trail. Keep the briefing and bamboo
# checkpoint on the visible road before the first wall.
const ART_ENTRY_POSITION := Vector2(76.0, 470.0)
const ART_BRIEFING_POSITION := Vector2(135.0, 416.0)
const ART_BAMBOO_POSITION := Vector2(257.0, 361.0)
const ART_LOWER_TRAIL_WAYPOINT := Vector2(367.0, 349.0)
const ART_ROCK_BASE := Vector2(481.0, 340.0)
const ART_ROCK_TOP := Vector2(481.0, 251.0)
const ART_ROPE_BASE := Vector2(514.0, 230.0)
const ART_ROPE_TOP := Vector2(617.0, 64.0)
# Visual fit anchors read from candidate C's 1672×941 source: rope base (840,375),
# bowed middle (950,240), and top (1008,105), scaled to the 1024×576 world.
# This fit is local to the art trial; the straight fallback route is unchanged.
const ART_ROPE_MID_ANCHOR := Vector2(582.0, 147.0)
const ART_NOON_POSITION := Vector2(930.0, 240.0)
const ART_EXIT_POSITION := Vector2(990.0, 280.0)

const FALLBACK_REST_PROGRESS := 0.42
const ROCK_REST_PROGRESS := 0.92
const ROPE_REST_PROGRESS := 0.47
const ART_ROUTE_HALF_WIDTH := 20.0
const ART_ROUTE_WALL_THICKNESS := 12.0
const ART_ROUTE_WALL_LAYER := 1

const WALK_ARRIVAL_RADIUS := 34.0
const CLIMB_START_RADIUS := 28.0
const CLIMB_SPEED := 72.0
const CLIMB_CENTERING_SPEED := 96.0
const FAST_CLIMB_MULTIPLIER := 1.35
const GRIP_CLIMB_DRAIN := 0.34
const GRIP_FAST_DRAIN := 0.48
const GRIP_HANG_DRAIN := 0.12
const GRIP_REST_RATE := 0.70
const REST_HOLD_TOLERANCE := 0.055
const LOOSE_HOLD_PROGRESS := 0.64
const SLIP_GRIP_THRESHOLD := 0.40
const FALL_SECONDS := 0.42
const FALL_TIME_COST := 2.0

const QIXUAN_EVENT := "frm_event_qixuan_admission_trial"
const QIXUAN_STORY_FLAG := "frm.story.qixuan_named_disciple.placed"

var _course_phase := CoursePhase.NOT_STARTED
var _course_started := false
var _course_notice := ""
var _course_elapsed := 0.0
var _climb_elapsed := 0.0
var _briefing_position := FALLBACK_BRIEFING_POSITION
var _bamboo_position := FALLBACK_BAMBOO_POSITION
var _rock_base := FALLBACK_ROCK_BASE
var _rock_top := FALLBACK_ROCK_TOP
var _rope_base := FALLBACK_ROPE_BASE
var _rope_top := FALLBACK_ROPE_TOP
var _rope_climb_curve: Curve2D
var _noon_position := FALLBACK_NOON_POSITION
var _exit_position := Vector2(914.0, 480.0)
var _rock_rest_progress := FALLBACK_REST_PROGRESS
var _rope_rest_progress := FALLBACK_REST_PROGRESS
var _candidate_art_texture: Texture2D
var _candidate_rope_pose_texture: Texture2D
var _candidate_art_sprite: Sprite2D
var _course_hanli_art_player: PlayerEntity
var _course_hanli_art_original_sprite: AnimatedSprite2D
var _course_hanli_art_sprite: AnimatedSprite2D
var _course_hanli_art_original_sprite_visible := true
var _candidate_art_attempted := false
var _course_boundaries_built := false
var _climb_kind := ""
var _climb_base := Vector2.ZERO
var _climb_top := Vector2.ZERO
var _active_climb_curve: Curve2D
var _climb_rest_progress := ROCK_REST_PROGRESS
var _climb_progress := 0.0
var _last_safe_progress := 0.0
var _grip := 1.0
var _strain := 0.0
var _loose_hold_cleared := false
var _falling := false
var _fall_elapsed := 0.0
var _fall_from := Vector2.ZERO
var _fall_to := Vector2.ZERO
var _saved_player_input_enabled := true
var _saved_state_machine_disabled := false
var _climb_player: PlayerEntity
var _climb_state_machine: StateMachine
var _climb_pose_player: PlayerEntity
var _climb_pose_sprite: Sprite2D
var _climb_pose_original_sprite_visible := true
var _climb_pose_original_shadow_visible := true
var _course_hud_layer: CanvasLayer
var _course_hud_panel: PanelContainer
var _course_hud_title: Label
var _course_hud_prompt: Label
var _course_hud_grip_row: HBoxContainer
var _course_hud_grip_bar: ProgressBar
var _course_hud_grip_copy: Label
var _course_hud_pause_hint: Label
var _course_hud_text_scale := 1.0
var _course_hud_high_contrast := false


func _ready() -> void:
	process_priority = 100
	_load_candidate_art()
	super._ready()
	if map_id != COURSE_MAP_ID:
		push_error("Qixuan climb scene expected map_id=%s, got %s" % [COURSE_MAP_ID, map_id])
	if is_instance_valid(exploration_map):
		# The old overview routes are no longer this course's navigation layer.
		# Keep its blocker bodies active, while hiding both its route overlay and
		# independent CanvasLayer legend.
		exploration_map.hide()
		var legend := exploration_map.get_node_or_null("ExplorationLegend") as CanvasLayer
		if legend != null:
			legend.hide()
		_hide_legacy_navigation_hint()
	if _candidate_art_texture != null:
		_install_candidate_art()
		call_deferred("_disable_candidate_legacy_blockers")
	_build_course_hud()
	_hide_legacy_hud()
	_collapse_persistent_player_footer()
	if not campaign_world_initialized.is_connected(_on_campaign_world_initialized):
		campaign_world_initialized.connect(_on_campaign_world_initialized)
	if Globals.user_prefs != null:
		apply_accessibility_preferences(Globals.user_prefs.ui_text_scale, Globals.user_prefs.high_contrast_ui)
	if not Globals.player_added_to_scene.is_connected(_on_course_player_added):
		Globals.player_added_to_scene.connect(_on_course_player_added)
	call_deferred("_try_install_course_hanli_art", Globals.get_player(1) as PlayerEntity)
	_refresh_course_hud()


func _build_map() -> void:
	super._build_map()
	var valley_route := transfers.get_node_or_null("Route_move_to_shenshou_valley") as Transfer if is_instance_valid(transfers) else null
	if valley_route != null:
		valley_route.level_path = OPENING_TRAINING_LEVEL
	if _candidate_art_texture == null:
		return
	_briefing_position = ART_BRIEFING_POSITION
	_bamboo_position = ART_BAMBOO_POSITION
	_rock_base = ART_ROCK_BASE
	_rock_top = ART_ROCK_TOP
	_rope_base = ART_ROPE_BASE
	_rope_top = ART_ROPE_TOP
	_rope_climb_curve = _make_art_rope_curve()
	_noon_position = ART_NOON_POSITION
	_exit_position = ART_EXIT_POSITION
	_rock_rest_progress = ROCK_REST_PROGRESS
	_rope_rest_progress = ROPE_REST_PROGRESS
	_move_course_target("gate_briefing", _briefing_position)
	_move_course_target("bamboo_slope", _bamboo_position)
	_move_course_target("rock_face", _rock_top)
	_move_course_target("rope_climb", _climb_path_position(_rope_climb_curve, 0.5, _rope_base, _rope_top))
	_move_course_target("noon_cutoff", _noon_position)
	_move_course_target("move_to_shenshou_valley", _exit_position)
	_add_candidate_route_boundaries()
	if is_instance_valid(map_art):
		map_art.set_landmarks(_landmark_data())


func _move_course_target(target_id: String, position: Vector2) -> void:
	for index in range(targets.size()):
		if str(targets[index].get("id", "")) == target_id:
			var updated: Dictionary = targets[index].duplicate(true)
			updated["position"] = position
			targets[index] = updated
			break
	var route := transfers.get_node_or_null("Route_%s" % target_id) as Transfer if is_instance_valid(transfers) else null
	if route != null:
		route.position = position


func _load_candidate_art() -> void:
	if _candidate_art_attempted:
		return
	_candidate_art_attempted = true
	if not OS.is_debug_build():
		return
	var root_override := OS.get_environment(CANDIDATE_ART_ROOT_ENV).strip_edges()
	var relative_path := CANDIDATE_ART_FILE if not root_override.is_empty() else CANDIDATE_ART_REPO_PATH
	_candidate_art_texture = CANDIDATE_ART_LOADER.load_enabled_png(
		CANDIDATE_ART_ENV, relative_path, CANDIDATE_ART_SHA256, CANDIDATE_ART_SIZE, root_override
	)
	var rope_pose_path := CANDIDATE_ROPE_POSE_FILE if not root_override.is_empty() else CANDIDATE_ROPE_POSE_REPO_PATH
	_candidate_rope_pose_texture = CANDIDATE_ART_LOADER.load_enabled_png(
		CANDIDATE_ART_ENV, rope_pose_path, CANDIDATE_ROPE_POSE_SHA256, CANDIDATE_ROPE_POSE_SIZE, root_override
	)
	if _candidate_art_texture != null:
		print("FRM_QIXUAN_CLIMB_ART_TRIAL_ACTIVE sha256=%s size=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % [
			CANDIDATE_ART_SHA256, CANDIDATE_ART_SIZE
		])
	else:
		print("FRM_QIXUAN_CLIMB_ART_TRIAL_FALLBACK enabled=%s reason=missing_or_invalid_candidate" % (OS.get_environment(CANDIDATE_ART_ENV) == "1"))
	if _candidate_rope_pose_texture != null:
		print("FRM_QIXUAN_CLIMB_ROPE_POSE_TRIAL_ACTIVE sha256=%s size=%s pose=STATIC_SINGLE_FRAME scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % [
			CANDIDATE_ROPE_POSE_SHA256, CANDIDATE_ROPE_POSE_SIZE
		])
	else:
		print("FRM_QIXUAN_CLIMB_ROPE_POSE_TRIAL_FALLBACK enabled=%s reason=missing_sha_size_or_decode" % (OS.get_environment(CANDIDATE_ART_ENV) == "1"))


func _on_course_player_added(player: PlayerEntity) -> void:
	if player != null and player.player_id == 1:
		_try_install_course_hanli_art.call_deferred(player)


func _try_install_course_hanli_art(player: PlayerEntity) -> void:
	if not OS.is_debug_build() or OS.get_environment(CANDIDATE_ART_ENV) != "1":
		return
	if map_id != COURSE_MAP_ID or player == null or player.player_id != 1:
		return
	if not player.is_inside_tree():
		await get_tree().process_frame
	if not is_instance_valid(player) or not player.is_inside_tree():
		return
	if campaign == null or campaign.chapter_id != "frm_opening":
		return
	if player == _course_hanli_art_player and is_instance_valid(_course_hanli_art_sprite):
		return
	if _course_hanli_art_player != null:
		_restore_course_hanli_art()
	if not _course_hanli_candidate_sha_matches():
		print("FRM_QIXUAN_CLIMB_HANLI_ART_FALLBACK reason=missing_or_sha_mismatch fallback=shared_player")
		return
	var candidate_frames := ResourceLoader.load(COURSE_HANLI_FRAMES_PATH) as SpriteFrames
	if not _course_hanli_frames_are_compatible(candidate_frames):
		print("FRM_QIXUAN_CLIMB_HANLI_ART_FALLBACK reason=invalid_sprite_frames fallback=shared_player")
		return
	var base_sprite := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if base_sprite == null or base_sprite.sprite_frames == null:
		print("FRM_QIXUAN_CLIMB_HANLI_ART_FALLBACK reason=shared_sprite_missing fallback=shared_player")
		return

	var static_sprite := AnimatedSprite2D.new()
	static_sprite.name = COURSE_HANLI_NODE_NAME
	static_sprite.sprite_frames = candidate_frames
	static_sprite.centered = true
	static_sprite.offset = Vector2(0.0, -(COURSE_HANLI_FOOT_BASELINE - COURSE_HANLI_FRAME_SIZE.y * 0.5))
	static_sprite.scale = Vector2.ONE * (COURSE_HANLI_DISPLAY_HEIGHT / COURSE_HANLI_FRAME_SIZE.y)
	static_sprite.z_index = base_sprite.z_index
	static_sprite.texture_filter = base_sprite.texture_filter
	player.add_child(static_sprite)
	if not is_instance_valid(static_sprite) or not static_sprite.is_inside_tree():
		static_sprite.queue_free()
		return

	_course_hanli_art_player = player
	_course_hanli_art_original_sprite = base_sprite
	# The same persistent Player may arrive from the town overlay, which hides
	# this base Sprite and restores it while the Transfer finishes. Preserve the
	# shared Player's real scene default (visible) for eventual cleanup.
	_course_hanli_art_original_sprite_visible = true \
		if player.get_node_or_null("OpeningTownHanLiStaticArt") is AnimatedSprite2D \
		else base_sprite.visible
	_course_hanli_art_sprite = static_sprite
	base_sprite.hide()
	var outgoing_town_overlay := player.get_node_or_null("OpeningTownHanLiStaticArt") as AnimatedSprite2D
	if outgoing_town_overlay != null:
		outgoing_town_overlay.queue_free()
	if not player.direction_changed.is_connected(_on_course_hanli_direction_changed):
		player.direction_changed.connect(_on_course_hanli_direction_changed)
	_update_course_hanli_art_direction(player.facing)
	print("FRM_QIXUAN_CLIMB_HANLI_ART_TRIAL_ACTIVE sha256=%s scale=%.5f foot_baseline=%.1f scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL map=%s pose=STATIC_4_DIRECTION_NOT_WALK_ANIMATION" % [
		COURSE_HANLI_SHA256, COURSE_HANLI_DISPLAY_HEIGHT / COURSE_HANLI_FRAME_SIZE.y,
		COURSE_HANLI_FOOT_BASELINE, map_id
	])


func _course_hanli_candidate_sha_matches() -> bool:
	return FileAccess.file_exists(COURSE_HANLI_IMAGE_PATH) \
		and FileAccess.get_sha256(COURSE_HANLI_IMAGE_PATH).to_lower() == COURSE_HANLI_SHA256.to_lower()


func _course_hanli_frames_are_compatible(frames: SpriteFrames) -> bool:
	if frames == null:
		return false
	for animation_name in COURSE_HANLI_IDLE_ANIMATIONS:
		if not frames.has_animation(animation_name) or frames.get_frame_count(animation_name) != 1:
			return false
		var texture := frames.get_frame_texture(animation_name, 0) as AtlasTexture
		if texture == null or texture.region.size != COURSE_HANLI_FRAME_SIZE \
			or texture.atlas == null or texture.atlas.resource_path != COURSE_HANLI_IMAGE_PATH:
			return false
	return true


func _update_course_hanli_art_direction(direction: Vector2) -> void:
	if not is_instance_valid(_course_hanli_art_sprite):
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
	_course_hanli_art_sprite.flip_h = flip_h
	if _course_hanli_art_sprite.animation != animation_name:
		_course_hanli_art_sprite.play(animation_name)
	else:
		_course_hanli_art_sprite.frame = 0


func _restore_course_hanli_art() -> void:
	if is_instance_valid(_course_hanli_art_player) and _course_hanli_art_player.direction_changed.is_connected(_on_course_hanli_direction_changed):
		_course_hanli_art_player.direction_changed.disconnect(_on_course_hanli_direction_changed)
	if is_instance_valid(_course_hanli_art_original_sprite):
		_course_hanli_art_original_sprite.visible = _course_hanli_art_original_sprite_visible
	if is_instance_valid(_course_hanli_art_sprite):
		_course_hanli_art_sprite.queue_free()
	_course_hanli_art_player = null
	_course_hanli_art_original_sprite = null
	_course_hanli_art_sprite = null


func _on_course_hanli_direction_changed(direction: Vector2) -> void:
	_update_course_hanli_art_direction(direction)


func _apply_candidate_rope_pose(player: PlayerEntity) -> void:
	if _candidate_rope_pose_texture == null or not is_instance_valid(player):
		return
	if is_instance_valid(_climb_pose_sprite) and _climb_pose_player == player:
		return
	_restore_candidate_rope_pose()
	var base_sprite := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if base_sprite == null:
		print("FRM_QIXUAN_CLIMB_ROPE_POSE_TRIAL_FALLBACK reason=player_sprite_missing")
		return
	_climb_pose_player = player
	_climb_pose_original_sprite_visible = base_sprite.visible
	if _course_hanli_art_player == player and is_instance_valid(_course_hanli_art_sprite):
		_course_hanli_art_sprite.hide()
	var shadow := player.get_node_or_null("Shadow") as Sprite2D
	_climb_pose_original_shadow_visible = shadow.visible if shadow != null else false
	base_sprite.hide()
	if shadow != null:
		shadow.hide()
	_climb_pose_sprite = Sprite2D.new()
	_climb_pose_sprite.name = "QixuanClimbRopeStaticPoseTrial"
	_climb_pose_sprite.texture = _candidate_rope_pose_texture
	_climb_pose_sprite.centered = true
	_climb_pose_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var pose_scale := CANDIDATE_ROPE_POSE_VISIBLE_HEIGHT / CANDIDATE_ROPE_POSE_VISIBLE_SOURCE_HEIGHT
	_climb_pose_sprite.scale = Vector2.ONE * pose_scale
	_climb_pose_sprite.offset = Vector2(CANDIDATE_ROPE_POSE_SIZE) * 0.5 - CANDIDATE_ROPE_POSE_HAND_ANCHOR
	player.add_child(_climb_pose_sprite)


func _install_candidate_art() -> void:
	if _candidate_art_texture == null:
		return
	if is_instance_valid(map_art):
		map_art.hide()
	_candidate_art_sprite = Sprite2D.new()
	_candidate_art_sprite.name = "QixuanClimbCandidateCBackground"
	_candidate_art_sprite.texture = _candidate_art_texture
	_candidate_art_sprite.centered = true
	_candidate_art_sprite.position = CANDIDATE_ART_WORLD_SIZE * 0.5
	_candidate_art_sprite.scale = Vector2(
		CANDIDATE_ART_WORLD_SIZE.x / float(CANDIDATE_ART_SIZE.x),
		CANDIDATE_ART_WORLD_SIZE.y / float(CANDIDATE_ART_SIZE.y)
	)
	_candidate_art_sprite.z_index = -2
	_candidate_art_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(_candidate_art_sprite)


func _add_candidate_route_boundaries() -> void:
	if _course_boundaries_built:
		return
	_course_boundaries_built = true
	var corridor_pieces: Array[PackedVector2Array] = []
	_append_route_corridor_pieces(corridor_pieces, PackedVector2Array([
		ART_ENTRY_POSITION, _briefing_position, _bamboo_position,
		ART_LOWER_TRAIL_WAYPOINT, _rock_base
	]), ART_ROUTE_HALF_WIDTH)
	_append_route_corridor_pieces(corridor_pieces, PackedVector2Array([_rock_base, _rock_top]), 38.0)
	_append_route_corridor_pieces(corridor_pieces, PackedVector2Array([_rock_top, _rope_base]), 34.0)
	_append_route_corridor_pieces(corridor_pieces, _rope_boundary_points(), 38.0)
	_append_route_corridor_pieces(corridor_pieces, PackedVector2Array([
		_rope_top, Vector2(715.0, 103.0), Vector2(808.0, 160.0), _noon_position, _exit_position
	]), ART_ROUTE_HALF_WIDTH)
	var boundary_polygons := _merge_route_corridor_pieces(corridor_pieces)
	for polygon_index in range(boundary_polygons.size()):
		var polygon := boundary_polygons[polygon_index]
		for edge_index in range(polygon.size()):
			var next_index := (edge_index + 1) % polygon.size()
			_add_candidate_wall(
				"CourseBoundary_Outer_%d_%d" % [polygon_index, edge_index],
				polygon[edge_index], polygon[next_index]
			)


func _hide_legacy_navigation_hint() -> void:
	if not is_instance_valid(exploration_map):
		return
	# FRMExplorationMap puts this card in its own CanvasLayer, so hiding the map
	# Node2D alone does not hide it. The local climb HUD replaces that cue.
	var navigation_hint := exploration_map.find_child("NavigationHint", true, false) as Control
	if is_instance_valid(navigation_hint):
		navigation_hint.hide()
	exploration_map.set("_navigation_hint_remaining", 0.0)
	exploration_map.set("_navigation_required_last_frame", false)
	exploration_map.set("_has_navigation_player_position", false)
	exploration_map.call("_set_navigation_target", "")


func _append_route_corridor_pieces(pieces: Array[PackedVector2Array], points: PackedVector2Array, half_width: float) -> void:
	if points.size() < 2 or half_width <= 0.0:
		return
	for index in range(points.size() - 1):
		var start := points[index]
		var end := points[index + 1]
		var direction := end - start
		if direction.length_squared() <= 1.0:
			continue
		var offset := direction.normalized().orthogonal() * half_width
		pieces.append(PackedVector2Array([
			start + offset, end + offset, end - offset, start - offset
		]))
	for point in points:
		pieces.append(PackedVector2Array([
			point + Vector2(-half_width, -half_width),
			point + Vector2(half_width, -half_width),
			point + Vector2(half_width, half_width),
			point + Vector2(-half_width, half_width),
		]))


func _merge_route_corridor_pieces(pieces: Array[PackedVector2Array]) -> Array[PackedVector2Array]:
	var merged: Array[PackedVector2Array] = []
	for piece in pieces:
		var candidate := piece
		var absorbed := true
		while absorbed:
			absorbed = false
			for index in range(merged.size()):
				var union := Geometry2D.merge_polygons(merged[index], candidate)
				if union.size() == 1:
					candidate = union[0]
					merged.remove_at(index)
					absorbed = true
					break
		merged.append(candidate)
	return merged


func _disable_candidate_legacy_blockers() -> void:
	# The candidate has its own local walk corridors. Keep the inherited discovery
	# map and route cues, but prevent its three old-layout stones from blocking them.
	await get_tree().process_frame
	if _candidate_art_texture == null or not is_instance_valid(exploration_map):
		return
	for body: StaticBody2D in exploration_map.get_obstacle_bodies():
		if is_instance_valid(body):
			body.collision_layer = 0
			body.collision_mask = 0


func _add_candidate_wall(wall_name: String, start: Vector2, end: Vector2) -> void:
	var direction := end - start
	if direction.length_squared() <= 1.0:
		return
	var wall := StaticBody2D.new()
	wall.name = wall_name
	wall.position = start.lerp(end, 0.5)
	wall.rotation = direction.angle()
	wall.collision_layer = ART_ROUTE_WALL_LAYER
	wall.collision_mask = 0
	var collision := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(direction.length() + ART_ROUTE_WALL_THICKNESS, ART_ROUTE_WALL_THICKNESS)
	collision.shape = rectangle
	wall.add_child(collision)
	add_child(wall)


func _make_art_rope_curve() -> Curve2D:
	var curve := Curve2D.new()
	curve.bake_interval = 2.0
	# A quadratic fit through the three image anchors above, represented by the
	# equivalent cubic handles required by Curve2D.
	var control := ART_ROPE_MID_ANCHOR * 2.0 - (_rope_base + _rope_top) * 0.5
	curve.add_point(_rope_base, Vector2.ZERO, (control - _rope_base) * (2.0 / 3.0))
	curve.add_point(_rope_top, (control - _rope_top) * (2.0 / 3.0), Vector2.ZERO)
	return curve


func _rope_boundary_points() -> PackedVector2Array:
	var points := PackedVector2Array()
	if _rope_climb_curve == null:
		return PackedVector2Array([_rope_base, _rope_top])
	# Keep the collision corridor light while matching the same line used by the
	# climber and its recovery positions.
	for index in range(13):
		points.append(_climb_path_position(_rope_climb_curve, float(index) / 12.0, _rope_base, _rope_top))
	return points


func _exit_tree() -> void:
	if Globals.player_added_to_scene.is_connected(_on_course_player_added):
		Globals.player_added_to_scene.disconnect(_on_course_player_added)
	_restore_climb_controls()
	_restore_course_hanli_art()
	super._exit_tree()


func _process(delta: float) -> void:
	super._process(delta)
	if is_instance_valid(_course_hanli_art_original_sprite) and is_instance_valid(_course_hanli_art_sprite):
		# The outgoing town scene may restore its own shared-sprite visibility
		# during Transfer. Keep the local overlay exclusive until this scene exits.
		_course_hanli_art_original_sprite.hide()
		var outgoing_town_overlay := _course_hanli_art_player.get_node_or_null("OpeningTownHanLiStaticArt") as AnimatedSprite2D
		if outgoing_town_overlay != null:
			outgoing_town_overlay.queue_free()
	_hide_legacy_navigation_hint()
	_hide_legacy_hud()
	_collapse_persistent_player_footer()
	if not _course_started or get_tree().paused:
		return
	_course_elapsed += delta
	_advance_walk_course()
	_refresh_course_hud()
	if _course_phase == CoursePhase.SETTLEMENT_PENDING and _qixuan_receipt_committed():
		_set_course_phase(CoursePhase.COMPLETE, "记名弟子结果已结算；沿既有山路前往神手谷。")


func _physics_process(delta: float) -> void:
	if not _is_climbing_phase() or get_tree().paused:
		return
	var player := Globals.get_player(1) as PlayerEntity
	if player == null or not is_instance_valid(player):
		return
	_climb_elapsed += delta
	if _falling:
		_process_fall(delta, player)
		_refresh_hud()
		queue_redraw()
		return
	_process_climb(delta, player)
	_refresh_hud()
	queue_redraw()


func _input(event: InputEvent) -> void:
	# The climbing state machine owns movement until the player reaches solid ground.
	# UI nodes still receive input; world E/technique actions cannot fire mid-climb.
	if _is_climbing_phase():
		return
	super._input(event)


func _draw() -> void:
	if not _course_started or _course_phase == CoursePhase.COMPLETE:
		return
	if _candidate_art_texture != null:
		return
	_draw_climb_route(_rock_base, _rock_top, _rock_rest_progress, _course_phase in [CoursePhase.WALK_TO_ROCK, CoursePhase.CLIMB_ROCK])
	_draw_climb_route(_rope_base, _rope_top, _rope_rest_progress, _course_phase in [CoursePhase.WALK_TO_ROPE, CoursePhase.CLIMB_ROPE])
	for point in [_bamboo_position, _noon_position]:
		var active: bool = point == _bamboo_position and _course_phase == CoursePhase.WALK_TO_BAMBOO \
			or point == _noon_position and _course_phase in [CoursePhase.WALK_TO_NOON, CoursePhase.SETTLEMENT_READY, CoursePhase.SETTLEMENT_PENDING]
		draw_circle(point, 10.0, Color("dcb66a", 0.95) if active else Color("d4d1bd", 0.78), false, 2.0, true)


func _draw_climb_route(base: Vector2, top: Vector2, rest_progress: float, active: bool) -> void:
	var color := Color("f2d08a", 0.94) if active else Color("c6c3b5", 0.60)
	draw_line(base, top, Color(0.06, 0.08, 0.07, 0.78), 8.0, true)
	draw_line(base, top, color, 3.0, true)
	var hold := base.lerp(top, rest_progress)
	draw_circle(hold, 10.0, Color("4a5d4e", 0.96), false, 2.0, true)
	draw_circle(hold, 4.0, Color("ead39a", 0.96), true, -1.0, true)


func _on_campaign_world_initialized() -> void:
	call_deferred("_resume_course_from_campaign")


func _resume_course_from_campaign() -> void:
	if not is_inside_tree() or campaign == null:
		return
	if campaign.has_flag("frm_record_disciple"):
		if _qixuan_receipt_committed():
			_set_course_phase(CoursePhase.COMPLETE, "记名弟子结果已结算；沿既有山路前往神手谷。")
		else:
			_set_course_phase(CoursePhase.WALK_TO_NOON, "试路结果尚待演出结算；请前往午时集合处。")
		_course_started = true
		_refresh_hud()
		return
	if not campaign.has_flag("frm_gate_briefing"):
		_course_started = false
		_course_phase = CoursePhase.NOT_STARTED
		_refresh_hud()
		return
	_course_started = true
	if not campaign.has_flag("frm_bamboo_slope"):
		_set_course_phase(CoursePhase.WALK_TO_BAMBOO, "沿竹坡向前，走到岩壁下方。")
	elif not campaign.has_flag("frm_rock_face"):
		if _player_is_on_climb_line(_rock_base, _rock_top):
			_start_climb("rock", _rock_base, _rock_top)
		else:
			_set_course_phase(CoursePhase.WALK_TO_ROCK, "走到岩壁下方，再沿岩面攀行。")
	elif not campaign.has_flag("frm_rope_climb"):
		if _player_is_on_climb_line(_rope_base, _rope_top, _rope_climb_curve):
			_start_climb("rope", _rope_base, _rope_top)
		else:
			_set_course_phase(CoursePhase.WALK_TO_ROPE, "沿山道走到旧绳索下方。")
	else:
		_set_course_phase(CoursePhase.WALK_TO_NOON, "沿山道前往午时集合处。")
	_refresh_hud()


func _gate_briefing() -> bool:
	if _course_started:
		_course_notice = "试路已开始；沿竹坡、岩壁和旧绳索继续前行。"
		_refresh_course_hud()
		return false
	var accepted := super._gate_briefing()
	if accepted:
		_course_started = true
		_set_course_phase(CoursePhase.WALK_TO_BAMBOO, "沿竹坡向前，走到岩壁下方。")
		_refresh_hud()
	return accepted


func _target_is_ready(target_id: String) -> bool:
	if map_id == COURSE_MAP_ID and campaign != null:
		if target_id == "gate_briefing":
			return not campaign.has_flag("frm_gate_briefing") and super._target_is_ready(target_id)
		if target_id in COURSE_MARKERS:
			return false
		if target_id == "noon_cutoff":
			return _course_phase in [CoursePhase.SETTLEMENT_READY, CoursePhase.SETTLEMENT_PENDING]
	return super._target_is_ready(target_id)


func _objective_copy() -> String:
	if map_id != COURSE_MAP_ID or campaign == null:
		return super._objective_copy()
	if campaign.has_flag("frm_record_disciple"):
		if _qixuan_receipt_committed():
			return "主线 · 正午前未能登顶；韩立与张铁仍被留下作记名弟子，随后由墨大夫带往神手谷。"
		return "主线 · 前往午时集合处，重新播放尚未结算的记名弟子演出。"
	if not campaign.has_flag("frm_gate_briefing"):
		return "主线 · 在山门附近听取七玄门入门试路说明。"
	match _course_phase:
		CoursePhase.WALK_TO_BAMBOO:
			return "主线 · 沿竹坡上行，走到岩壁下方。"
		CoursePhase.WALK_TO_ROCK:
			return "主线 · 沿竹坡前行，走到岩壁下方。"
		CoursePhase.CLIMB_ROCK:
			return "主线 · 沿岩壁向上攀行，在浅台稳住后继续。"
		CoursePhase.WALK_TO_ROPE:
			return "主线 · 越过岩壁后，走到旧绳索下方。"
		CoursePhase.CLIMB_ROPE:
			return "主线 · 沿旧绳索攀过陡处，注意握力与休息。"
		CoursePhase.WALK_TO_NOON, CoursePhase.SETTLEMENT_READY:
			return "主线 · 沿山道前往午时集合处。"
		CoursePhase.SETTLEMENT_PENDING:
			return "主线 · 午时收队演出进行中；等待记名弟子结果结算。"
		_:
			return "主线 · 按入门试路说明继续前行。"


func _status_copy() -> String:
	if map_id != COURSE_MAP_ID or not _course_started or _course_phase == CoursePhase.COMPLETE:
		return super._status_copy()
	match _course_phase:
		CoursePhase.CLIMB_ROCK, CoursePhase.CLIMB_ROPE:
			var name := "岩壁" if _climb_kind == "rock" else "绳索"
			var hold := "浅台可休息" if _at_rest_hold() else "安全落点 %.0f%%" % (_last_safe_progress * 100.0)
			if _falling:
				return "%s攀行 · 回落中\n握力 %.0f%% · 临时负荷 %.0f%% · 路段 %.0f%%" % [name, _grip * 100.0, _strain * 100.0, _climb_progress * 100.0]
			return "%s攀行 · ↑上攀 / ↓回退 · Shift 快攀\n松开方向键在浅台休息 · 握力 %.0f%% · %s" % [name, _grip * 100.0, hold]
		CoursePhase.WALK_TO_BAMBOO:
			return "试路 1/3 · 方向键沿竹坡上行\n经过竹坡后继续走到岩壁下方。"
		CoursePhase.WALK_TO_ROCK:
			return "试路 2/3 · 走到岩壁下方\n靠近岩面后，按住 ↑ 攀行；松开可在浅台休息。"
		CoursePhase.WALK_TO_ROPE:
			return "试路 3/3 · 越过岩壁后走到旧绳索下方\n按住 ↑ 沿绳攀行；松开可在浅台休息。"
		CoursePhase.WALK_TO_NOON:
			return "攀行路段已通过 · 方向键前往午时集合处\n试路结果固定：正午前未登顶，仍被留下作记名弟子。"
		CoursePhase.SETTLEMENT_READY:
			return "已到午时集合处 · 按 E 听候收队\n结果不受用时、握力或失误次数影响。"
		CoursePhase.SETTLEMENT_PENDING:
			return "午时收队演出进行中\n等待记名弟子结果写入 Host。"
		_:
			return super._status_copy()


func _refresh_hud() -> void:
	super._refresh_hud()
	_hide_legacy_hud()
	_collapse_persistent_player_footer()
	if is_instance_valid(status_label):
		status_label.visible = _course_started and _course_phase != CoursePhase.COMPLETE
		if status_label.visible:
			status_label.text = _status_copy()
	if is_instance_valid(_frm_status_panel):
		_layout_frm_hud_panels()
	_refresh_course_hud()
	queue_redraw()


func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
	super.apply_accessibility_preferences(text_scale, high_contrast)
	_course_hud_text_scale = clampf(text_scale, 0.9, 1.4)
	_course_hud_high_contrast = high_contrast
	_apply_course_hud_accessibility()


func _build_course_hud() -> void:
	_course_hud_layer = CanvasLayer.new()
	_course_hud_layer.name = "QixuanClimbHud"
	_course_hud_layer.layer = 20
	add_child(_course_hud_layer)
	var screen := Control.new()
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_course_hud_layer.add_child(screen)
	_course_hud_panel = PanelContainer.new()
	_course_hud_panel.name = "CoursePromptPanel"
	_course_hud_panel.position = Vector2(8.0, 8.0)
	_course_hud_panel.custom_minimum_size = Vector2(176.0, 0.0)
	_course_hud_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(_course_hud_panel)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.08, 0.07, 0.68)
	style.border_color = Color("d3bd7d", 0.42)
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = 5.0
	style.content_margin_right = 5.0
	style.content_margin_top = 3.0
	style.content_margin_bottom = 3.0
	_course_hud_panel.add_theme_stylebox_override("panel", style)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 1)
	_course_hud_panel.add_child(stack)
	_course_hud_title = _course_hud_label("七玄门试路", 8, Color("f1dda8"))
	stack.add_child(_course_hud_title)
	_course_hud_prompt = _course_hud_label("山门 · E 听试路说明", 9, Color("f0eee2"))
	_course_hud_prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_course_hud_prompt.max_lines_visible = 1
	stack.add_child(_course_hud_prompt)
	_course_hud_grip_row = HBoxContainer.new()
	_course_hud_grip_row.name = "GripRow"
	_course_hud_grip_row.add_theme_constant_override("separation", 5)
	_course_hud_grip_row.visible = false
	stack.add_child(_course_hud_grip_row)
	_course_hud_grip_copy = _course_hud_label("握力", 7, Color("eddda8"))
	_course_hud_grip_row.add_child(_course_hud_grip_copy)
	_course_hud_grip_bar = ProgressBar.new()
	_course_hud_grip_bar.name = "GripBar"
	_course_hud_grip_bar.min_value = 0.0
	_course_hud_grip_bar.max_value = 100.0
	_course_hud_grip_bar.value = 100.0
	_course_hud_grip_bar.show_percentage = false
	_course_hud_grip_bar.custom_minimum_size = Vector2(86.0, 6.0)
	_course_hud_grip_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bar_background := StyleBoxFlat.new()
	bar_background.bg_color = Color("202720")
	bar_background.set_corner_radius_all(2)
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color("d5b968")
	bar_fill.set_corner_radius_all(2)
	_course_hud_grip_bar.add_theme_stylebox_override("background", bar_background)
	_course_hud_grip_bar.add_theme_stylebox_override("fill", bar_fill)
	_course_hud_grip_row.add_child(_course_hud_grip_bar)
	_course_hud_pause_hint = _course_hud_label("Esc 暂停 / 存档", 7, Color("c9d1c3"))
	_course_hud_pause_hint.visible = false
	stack.add_child(_course_hud_pause_hint)
	_course_hud_panel.reset_size()
	_apply_course_hud_accessibility()
	_course_hud_panel.reset_size()
	_refresh_course_hud()


func _course_hud_label(copy: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = copy
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _apply_course_hud_accessibility() -> void:
	if not is_instance_valid(_course_hud_panel):
		return
	var panel_style := _course_hud_panel.get_theme_stylebox("panel") as StyleBoxFlat
	if panel_style != null:
		panel_style = panel_style.duplicate() as StyleBoxFlat
		if _course_hud_high_contrast:
			panel_style.bg_color = Color("000000", 0.98)
			panel_style.border_color = Color("fff0a8")
			panel_style.set_border_width_all(2)
		_course_hud_panel.add_theme_stylebox_override("panel", panel_style)
	for label: Label in [_course_hud_title, _course_hud_prompt, _course_hud_grip_copy, _course_hud_pause_hint]:
		if not is_instance_valid(label):
			continue
		if not label.has_meta("course_hud_base_font_size"):
			label.set_meta("course_hud_base_font_size", label.get_theme_font_size("font_size"))
		var base_size := int(label.get_meta("course_hud_base_font_size"))
		label.add_theme_font_size_override("font_size", maxi(1, roundi(float(base_size) * _course_hud_text_scale)))
		label.add_theme_color_override("font_color", Color("fffdf3") if _course_hud_high_contrast else (
			Color("f1dda8") if label == _course_hud_title or label == _course_hud_grip_copy else Color("f0eee2")))
	if is_instance_valid(_course_hud_panel):
		_course_hud_panel.reset_size()


func _hide_legacy_hud() -> void:
	if is_instance_valid(hud_layer):
		hud_layer.hide()
	if is_instance_valid(exploration_map):
		exploration_map.hide()
		var legend := exploration_map.get_node_or_null("ExplorationLegend") as CanvasLayer
		if legend != null:
			legend.hide()


func _collapse_persistent_player_footer() -> void:
	var player_ui := get_node_or_null("FRMPlayerRpgUi")
	if player_ui == null:
		return
	var interaction_panel := player_ui.find_child("InteractionPanel", true, false) as Control
	if interaction_panel != null:
		interaction_panel.hide()
	var journey_button := player_ui.find_child("ValleyMenuButton", true, false) as Control
	if journey_button != null:
		journey_button.hide()


func _refresh_course_hud() -> void:
	if not is_instance_valid(_course_hud_panel):
		return
	_course_hud_title.visible = not _course_started
	_course_hud_prompt.text = _course_prompt_copy()
	_course_hud_grip_row.visible = _is_climbing_phase() and _course_started
	_course_hud_pause_hint.visible = false
	if _course_hud_grip_row.visible:
		_course_hud_grip_bar.value = clampf(_grip * 100.0, 0.0, 100.0)
		_course_hud_grip_copy.text = "握力 %.0f%%" % (_grip * 100.0)
		if _falling:
			_course_hud_prompt.text = "回落中"
	_course_hud_panel.reset_size()


func _course_prompt_copy() -> String:
	if not _course_started:
		if campaign != null and not campaign.has_flag("frm_gate_briefing"):
			return "山门 · E 听试路说明"
		return "方向键前行"
	match _course_phase:
		CoursePhase.WALK_TO_BAMBOO:
			return "沿竹坡前行"
		CoursePhase.WALK_TO_ROCK:
			return "岩壁下方 · ↑攀行"
		CoursePhase.CLIMB_ROCK:
			return "岩面 · ↑攀 / ↓退"
		CoursePhase.WALK_TO_ROPE:
			return "石台接固定绳"
		CoursePhase.CLIMB_ROPE:
			return "固定绳 · ↑攀 / ↓退"
		CoursePhase.WALK_TO_NOON:
			return "沿上山径前往集合处"
		CoursePhase.SETTLEMENT_READY:
			return "午时收队 · E"
		CoursePhase.SETTLEMENT_PENDING:
			return "正午前未登顶 · 记名弟子"
		CoursePhase.COMPLETE:
			return "随墨大夫前往神手谷"
		_:
			return "方向键沿试路前行"


func _clear_legacy_world_message() -> void:
	message_time = 0.0
	if is_instance_valid(message_label):
		message_label.text = ""
	if is_instance_valid(_world_message_panel):
		_world_message_panel.hide()


func _finish_trial_route() -> bool:
	if not campaign.has_flag("frm_record_disciple"):
		if _course_phase != CoursePhase.SETTLEMENT_READY:
			_show_message("先完成竹坡、岩壁和绳索路段，再到午时集合处。")
			return false
		var completed := super._finish_trial_route()
		if completed:
			_set_course_phase(CoursePhase.SETTLEMENT_PENDING, "午时收队演出进行中，等待 Host 结算。")
			_refresh_hud()
		return completed
	if _qixuan_receipt_committed():
		_set_course_phase(CoursePhase.COMPLETE, "记名弟子结果已结算；沿既有山路前往神手谷。")
		_refresh_hud()
		return false
	var conductor := get_node_or_null("NPSConductor") as NPSConductor
	if conductor != null and conductor.active:
		return false
	# Recover an interrupted presentation after a Save/Continue without re-awarding
	# XP or rewriting the already established Campaign result.
	story_beat_requested.emit(QIXUAN_EVENT, map_id)
	_set_course_phase(CoursePhase.SETTLEMENT_PENDING, "重新播放记名弟子演出，等待 Host 结算。")
	_refresh_hud()
	return true


func _advance_walk_course() -> void:
	var player := Globals.get_player(1) as PlayerEntity
	if player == null or not is_instance_valid(player):
		return
	match _course_phase:
		CoursePhase.WALK_TO_BAMBOO:
			if player.global_position.distance_to(_bamboo_position) <= WALK_ARRIVAL_RADIUS:
				_bamboo_checkpoint()
				_set_course_phase(CoursePhase.WALK_TO_ROCK, "竹坡已通过；沿山道走到岩壁下方。")
				_refresh_hud()
		CoursePhase.WALK_TO_ROCK:
			if player.global_position.distance_to(_rock_base) <= CLIMB_START_RADIUS:
				_start_climb("rock", _rock_base, _rock_top)
		CoursePhase.WALK_TO_ROPE:
			if player.global_position.distance_to(_rope_base) <= CLIMB_START_RADIUS:
				_start_climb("rope", _rope_base, _rope_top)
		CoursePhase.WALK_TO_NOON:
			if player.global_position.distance_to(_noon_position) <= INTERACT_RANGE:
				_set_course_phase(CoursePhase.SETTLEMENT_READY, "抵达午时集合处；按 E 听候收队。")
				_refresh_hud()
		CoursePhase.SETTLEMENT_READY:
			if player.global_position.distance_to(_noon_position) > INTERACT_RANGE + 16.0:
				_set_course_phase(CoursePhase.WALK_TO_NOON, "沿山道前往午时集合处。")
				_refresh_hud()


func _start_climb(kind: String, base: Vector2, top: Vector2) -> void:
	var player := Globals.get_player(1) as PlayerEntity
	if player == null or not is_instance_valid(player) or not player.input_enabled:
		return
	_climb_kind = kind
	_climb_base = base
	_climb_top = top
	_active_climb_curve = _rope_climb_curve if kind == "rope" else null
	_climb_rest_progress = _rock_rest_progress if kind == "rock" else _rope_rest_progress
	_climb_progress = _current_climb_progress(player.global_position)
	_last_safe_progress = _climb_rest_progress if _climb_progress >= _climb_rest_progress else 0.0
	_grip = 1.0
	_strain = 0.0
	_loose_hold_cleared = _climb_progress >= LOOSE_HOLD_PROGRESS
	_falling = false
	_climb_elapsed = 0.0
	_climb_player = player
	_saved_player_input_enabled = player.input_enabled
	_climb_state_machine = player.get_node_or_null("StateMachine") as StateMachine
	_saved_state_machine_disabled = _climb_state_machine.disabled if is_instance_valid(_climb_state_machine) else false
	if kind == "rope":
		_apply_candidate_rope_pose(player)
	elif _course_hanli_art_player == player:
		# This is a single back-facing standing frame, not a climb animation.
		_update_course_hanli_art_direction(Vector2.UP)
	player.input_enabled = false
	player.velocity = Vector2.ZERO
	if is_instance_valid(_climb_state_machine):
		_climb_state_machine.disabled = true
	_set_course_phase(CoursePhase.CLIMB_ROCK if kind == "rock" else CoursePhase.CLIMB_ROPE,
		"按住 ↑ 攀行；松开方向键在浅台休息，握力耗尽会回到安全落点。")
	_refresh_hud()


func _process_climb(delta: float, player: PlayerEntity) -> void:
	var direction := 0.0
	if Input.is_action_pressed("move_up"):
		direction = -1.0
	elif Input.is_action_pressed("move_down"):
		direction = 1.0
	var fast := Input.is_action_pressed("run")
	var hold_tolerance := REST_HOLD_TOLERANCE
	var at_rest_hold := _climb_progress <= 0.035 \
		or absf(_climb_progress - _climb_rest_progress) <= hold_tolerance
	var axis := _climb_tangent(_climb_progress)
	var centering_velocity := _climb_centering_velocity(player, delta)
	if direction < 0.0:
		var speed := CLIMB_SPEED * (FAST_CLIMB_MULTIPLIER if fast else 1.0)
		player.velocity = axis * speed + centering_velocity
		_grip = maxf(0.0, _grip - (GRIP_FAST_DRAIN if fast else GRIP_CLIMB_DRAIN) * delta)
	elif direction > 0.0:
		player.velocity = -axis * CLIMB_SPEED * 0.8 + centering_velocity
		_grip = maxf(0.0, _grip - GRIP_CLIMB_DRAIN * delta)
	else:
		player.velocity = centering_velocity
		if at_rest_hold:
			_grip = minf(1.0, _grip + GRIP_REST_RATE * delta)
			_strain = maxf(0.0, _strain - 0.12 * delta)
		else:
			_grip = maxf(0.0, _grip - GRIP_HANG_DRAIN * delta)
	_climb_progress = _current_climb_progress(player.global_position)
	if _climb_progress >= _climb_rest_progress - hold_tolerance:
		_last_safe_progress = _climb_rest_progress
	if not _loose_hold_cleared and _climb_progress >= LOOSE_HOLD_PROGRESS:
		if _grip < SLIP_GRIP_THRESHOLD:
			_begin_fall(player, "松动处握力不足，失手回落。")
			return
		_loose_hold_cleared = true
		_course_notice = "稳住松动处，继续攀行。"
	if _grip <= 0.0:
		_begin_fall(player, "握力耗尽，回到最近安全落点。")
	elif _climb_progress >= 0.999:
		_finish_climb(player)


func _climb_centering_velocity(player: PlayerEntity, delta: float) -> Vector2:
	if delta <= 0.0:
		return Vector2.ZERO
	var line_position: Vector2
	var curve_tangent := Vector2.ZERO
	if _active_climb_curve == null:
		# Preserve the original unbounded straight-line projection in the art-off
		# fallback and on the vertical rock face.
		var axis := (_climb_top - _climb_base).normalized()
		var along_axis := (player.global_position - _climb_base).dot(axis)
		line_position = _climb_base + axis * along_axis
	else:
		# Project the live player position, not the previous physics tick's
		# progress. Pulling toward stale progress adds a backward tangent force
		# that can cancel the player's upward velocity. Center only across the
		# curve so rope correction never subtracts deliberate climbing progress.
		var live_progress := _curve_progress(_active_climb_curve, player.global_position)
		line_position = _climb_path_position(_active_climb_curve, live_progress, _climb_base, _climb_top)
		curve_tangent = _climb_tangent(live_progress)
	var offset := line_position - player.global_position
	if curve_tangent.length_squared() > 0.0001:
		offset -= curve_tangent * offset.dot(curve_tangent)
	var distance := offset.length()
	if distance <= 0.5:
		return Vector2.ZERO
	return offset.normalized() * minf(CLIMB_CENTERING_SPEED, distance / delta)


func _begin_fall(player: PlayerEntity, reason: String) -> void:
	_falling = true
	_fall_elapsed = 0.0
	_fall_from = player.global_position
	_fall_to = _climb_path_position(_active_climb_curve, _last_safe_progress, _climb_base, _climb_top)
	player.velocity = Vector2.ZERO
	_strain = minf(1.0, _strain + 0.35)
	_grip = 0.25
	_climb_elapsed += FALL_TIME_COST
	_course_notice = "%s 回到落点后松手休整，再攀过恢复段。" % reason


func _process_fall(delta: float, player: PlayerEntity) -> void:
	_fall_elapsed = minf(FALL_SECONDS, _fall_elapsed + delta)
	var t := _fall_elapsed / FALL_SECONDS
	var eased := t * t * (3.0 - 2.0 * t)
	player.global_position = _fall_from.lerp(_fall_to, eased)
	player.velocity = Vector2.ZERO
	if _fall_elapsed >= FALL_SECONDS:
		_climb_progress = _last_safe_progress
		_falling = false
		_loose_hold_cleared = false
		_course_notice = "已回到安全落点 %.0f%%；松开方向键恢复握力。" % (_last_safe_progress * 100.0)


func _finish_climb(player: PlayerEntity) -> void:
	_falling = false
	_climb_progress = 1.0
	player.global_position = _climb_path_position(_active_climb_curve, 1.0, _climb_base, _climb_top)
	player.velocity = Vector2.ZERO
	_restore_climb_controls()
	if _climb_kind == "rock":
		_rock_checkpoint()
		_set_course_phase(CoursePhase.WALK_TO_ROPE, "岩壁已通过；沿山道走到旧绳索下方。")
	else:
		_rope_checkpoint()
		_set_course_phase(CoursePhase.WALK_TO_NOON, "绳索路段已通过；沿山道前往午时集合处。")
	_refresh_hud()


func _restore_climb_controls() -> void:
	_restore_candidate_rope_pose()
	if is_instance_valid(_climb_player):
		_climb_player.input_enabled = _saved_player_input_enabled
		_climb_player.velocity = Vector2.ZERO
	if is_instance_valid(_climb_state_machine):
		_climb_state_machine.disabled = _saved_state_machine_disabled
	_climb_player = null
	_climb_state_machine = null
	_active_climb_curve = null


func _restore_candidate_rope_pose() -> void:
	if is_instance_valid(_climb_pose_player):
		var base_sprite := _climb_pose_player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		if base_sprite != null:
			base_sprite.visible = _climb_pose_original_sprite_visible
		var shadow := _climb_pose_player.get_node_or_null("Shadow") as Sprite2D
		if shadow != null:
			shadow.visible = _climb_pose_original_shadow_visible
	if is_instance_valid(_climb_pose_sprite):
		_climb_pose_sprite.hide()
		_climb_pose_sprite.queue_free()
	if _course_hanli_art_player == _climb_pose_player and is_instance_valid(_course_hanli_art_sprite):
		_course_hanli_art_sprite.show()
	_climb_pose_player = null
	_climb_pose_sprite = null
	_climb_pose_original_sprite_visible = true
	_climb_pose_original_shadow_visible = true


func _set_course_phase(next_phase: int, notice: String) -> void:
	if _course_phase == next_phase and _course_notice == notice:
		return
	_course_phase = next_phase
	_course_notice = notice
	_clear_legacy_world_message()
	_refresh_course_hud()
	queue_redraw()


func _is_climbing_phase() -> bool:
	return _course_phase in [CoursePhase.CLIMB_ROCK, CoursePhase.CLIMB_ROPE]


func _at_rest_hold() -> bool:
	return _climb_progress <= 0.035 or absf(_climb_progress - _climb_rest_progress) <= REST_HOLD_TOLERANCE


func _project_progress(point: Vector2, base: Vector2, top: Vector2) -> float:
	var axis := (top - base).normalized()
	return clampf((point - base).dot(axis) / base.distance_to(top), 0.0, 1.0)


func _climb_path_position(curve: Curve2D, progress: float, base: Vector2, top: Vector2) -> Vector2:
	if curve == null:
		return base.lerp(top, clampf(progress, 0.0, 1.0))
	var length := curve.get_baked_length()
	if length <= 0.0:
		return base.lerp(top, clampf(progress, 0.0, 1.0))
	return curve.sample_baked(length * clampf(progress, 0.0, 1.0), true)


func _curve_progress(curve: Curve2D, point: Vector2) -> float:
	if curve == null:
		return 0.0
	var length := curve.get_baked_length()
	if length <= 0.0:
		return 0.0
	return clampf(curve.get_closest_offset(point) / length, 0.0, 1.0)


func _current_climb_progress(point: Vector2) -> float:
	if _active_climb_curve != null:
		return _curve_progress(_active_climb_curve, point)
	return _project_progress(point, _climb_base, _climb_top)


func _climb_tangent(progress: float) -> Vector2:
	if _active_climb_curve == null:
		return (_climb_top - _climb_base).normalized()
	var length := _active_climb_curve.get_baked_length()
	if length <= 0.0:
		return (_climb_top - _climb_base).normalized()
	var offset := clampf(progress, 0.0, 1.0) * length
	var before := _active_climb_curve.sample_baked(maxf(0.0, offset - 2.0), true)
	var after := _active_climb_curve.sample_baked(minf(length, offset + 2.0), true)
	var tangent := after - before
	return tangent.normalized() if tangent.length_squared() > 0.0001 else (_climb_top - _climb_base).normalized()


func _player_is_on_climb_line(base: Vector2, top: Vector2, curve: Curve2D = null) -> bool:
	var player := Globals.get_player(1) as PlayerEntity
	if player == null or not is_instance_valid(player):
		return false
	var progress := _curve_progress(curve, player.global_position) if curve != null else _project_progress(player.global_position, base, top)
	var projected := _climb_path_position(curve, progress, base, top)
	return progress > 0.02 and progress < 0.98 and player.global_position.distance_to(projected) <= 26.0


func _qixuan_receipt_committed() -> bool:
	return _host_story_event_committed(QIXUAN_EVENT, QIXUAN_STORY_FLAG)
