extends Node

const AUDIO_EXIT_QUIESCENCE = preload("res://tests/support/audio_exit_quiescence.gd")
## Focused synthetic integration check for the CH0002–CH0003 Qingniu-town slice.
## It uses existing FRMWorldLevel actions and Transfer; this is not GUI evidence.

const SAVE_PATH := "user://frm-opening-town-runner.tres"
const TOWN_SCENE := "res://scenes/levels/frm_opening_town.tscn"
const QIXUAN_CLIMB_SCENE := "res://scenes/levels/frm_qixuan_climb_trial.tscn"
const TOWN_MAP_ID := "frm_map_qingniu_town"
const CLIMB_MAP_ID := "frm_map_caixia_intake_route"
const ARRIVAL_NAME := "CaixiaFromTown"
const CAPTURE_ENV := "FRM_OPENING_TOWN_CAPTURE_DIR"
const TOWN_ENTRY := Vector2(106, 405)
const TOWN_ROUTE_ARRIVAL := Vector2(160, 398)
const TOWN_THIRD_UNCLE := Vector2(365, 290)
const TOWN_WANG_HUFA := Vector2(666, 305)
const TOWN_ESCORT_EXIT := Vector2(908, 374)
const TOWN_HANLI_ART_ENV := "OPENING_ART_TRIAL"
const TOWN_HANLI_IMAGE_PATH := "res://local/art_trials/20261029-hanli-early-youth-town-static-turnaround-candidate-a-ART-PROVISIONAL.png"
const TOWN_HANLI_EXPECTED_SHA256 := "7e0d8b62b35ae2b4df2f9f85fb9d83a476068bad5df8d8e53b12d27939e215c0"
const TOWN_HANLI_ART_NODE_NAME := "OpeningTownHanLiStaticArt"
const TOWN_UNCLE_ART_PATH := "res://local/art_trials/20261029-GCH-OPEN-01-third-uncle-town-overhead-stand-B-ART-PROVISIONAL.png"
const TOWN_UNCLE_ART_FILE := "20261029-GCH-OPEN-01-third-uncle-town-overhead-stand-B-ART-PROVISIONAL.png"
const TOWN_UNCLE_ART_ROOT_ENV := "OPENING_ART_ROOT"
const TOWN_UNCLE_ART_EXPECTED_SHA256 := "8437b221ddd7842b19d5a1a29989863a70055f2dcc0542154b13723807a1f116"
const TOWN_UNCLE_ART_SIZE := Vector2i(1266, 1242)
const TOWN_UNCLE_ART_VISIBLE_BOUNDS := Rect2(314.0, 83.0, 656.0, 1101.0)
const TOWN_UNCLE_ART_FOOT_BOTTOM := 1183.0
const TOWN_UNCLE_ART_DISPLAY_WORLD_HEIGHT := 37.5
const TOWN_WANG_ART_PATH := "res://local/art_trials/20261029-GCH-OPEN-01-wang-hufa-town-overhead-stand-B-ART-PROVISIONAL.png"
const TOWN_WANG_ART_FILE := "20261029-GCH-OPEN-01-wang-hufa-town-overhead-stand-B-ART-PROVISIONAL.png"
const TOWN_WANG_ART_ROOT_ENV := "OPENING_ART_ROOT"
const TOWN_WANG_ART_EXPECTED_SHA256 := "97558ec937ee2f54481f8cd1cddea99313d6d763e508524eea29d639ea873428"
const TOWN_WANG_ART_SIZE := Vector2i(1266, 1243)
const TOWN_WANG_ART_VISIBLE_BOUNDS := Rect2(425.0, 85.0, 494.0, 1096.0)
const TOWN_WANG_ART_FOOT_BOTTOM := 1180.0
const TOWN_WANG_ART_DISPLAY_WORLD_HEIGHT := 37.5
const PRIVATE_ART_TRIAL_LOADER := preload("res://scripts/frm/reuse/frm_private_art_trial_loader.gd")

var checks := 0
var failures: Array[String] = []
var _original_save_path := ""
var _phase := "full"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")


func _check(condition: bool, label: String) -> void:
	checks += 1
	if condition:
		print("FRM_OPENING_TOWN_PASS ", label)
	else:
		failures.append(label)
		push_error("FRM_OPENING_TOWN_FAIL " + label)


func _verify_town_map_space_resource(town: FRMWorldLevel, player: PlayerEntity, art_enabled: bool) -> void:
	var original_space: FRMOpeningMapSpace = town.map_space
	var probe_space := original_space.duplicate(true) as FRMOpeningMapSpace
	var old_entry: Vector2 = original_space.anchors[&"player_entry"]
	var old_uncle: Vector2 = original_space.anchors[&"third_uncle_town"]
	var old_north_wall: Rect2 = original_space.collision_rects[&"OpeningTownCourtNorthWall"]
	var old_fit: Dictionary = original_space.actor_art_fits[&"hanli"]
	var changed_entry := old_entry + Vector2(4, 0)
	var changed_uncle := old_uncle + Vector2(4, 0)
	var changed_wall := old_north_wall
	changed_wall.position += Vector2(3, 0)
	probe_space.anchors[&"player_entry"] = changed_entry
	probe_space.anchors[&"third_uncle_town"] = changed_uncle
	probe_space.collision_rects[&"OpeningTownCourtNorthWall"] = changed_wall
	var changed_fit: Dictionary = probe_space.actor_art_fits[&"hanli"]
	changed_fit["foot_pivot"] = Vector2(old_fit.foot_pivot) + Vector2(0, 1)
	probe_space.actor_art_fits[&"hanli"] = changed_fit
	var old_sprite := player.get_node_or_null(TOWN_HANLI_ART_NODE_NAME) as AnimatedSprite2D
	var old_sprite_offset := old_sprite.offset if old_sprite != null else Vector2.ZERO
	town.map_space = probe_space
	town._apply_opening_map_space()
	town._build_opening_town_collision()
	if art_enabled:
		town._restore_town_hanli_art()
		await get_tree().process_frame
		await get_tree().process_frame
		town._try_install_town_hanli_art(player)
		await get_tree().process_frame
	var changed_sprite := player.get_node_or_null(TOWN_HANLI_ART_NODE_NAME) as AnimatedSprite2D
	var changed_wall_body := town.get_node_or_null("OpeningTownCourtNorthWall") as StaticBody2D
	var village_entry := town.get_node_or_null("Transfers/QingniuFromVillage") as Node2D
	var probe_valid: bool = bool(town.call("_map_space_is_usable", probe_space))
	var target_moved: bool = town._target_by_id("third_uncle_town").get("position", Vector2.ZERO) == changed_uncle
	var marker_moved: bool = village_entry != null and village_entry.position == changed_entry
	var collision_moved: bool = changed_wall_body != null and changed_wall_body.position == changed_wall.get_center()
	var foot_fit_moved: bool = not art_enabled or (changed_sprite != null and not is_equal_approx(changed_sprite.offset.y, old_sprite_offset.y))
	_check(probe_valid and target_moved and marker_moved and collision_moved and foot_fit_moved,
		"editing the local Resource updates town target, arrival, collision, and live actor foot-fit consumers")
	var stale_key_space := original_space.duplicate(true) as FRMOpeningMapSpace
	stale_key_space.collision_rects[&"OpeningTownTemporaryWall"] = Rect2(700, 400, 16, 12)
	stale_key_space.collision_polygons[&"OpeningTownTemporaryPolygon"] = PackedVector2Array([
		Vector2(700, 420), Vector2(720, 420), Vector2(710, 440)
	])
	town.map_space = stale_key_space
	town._build_opening_town_collision()
	var temporary_wall := town.get_node_or_null("OpeningTownTemporaryWall") as StaticBody2D
	var temporary_polygon := town.get_node_or_null("OpeningTownTemporaryPolygon") as StaticBody2D
	var temporary_bodies_owned := temporary_wall != null and temporary_polygon != null \
		and temporary_wall.is_in_group("frm_opening_town_map_space_collision") \
		and temporary_polygon.is_in_group("frm_opening_town_map_space_collision")
	stale_key_space.collision_rects.erase(&"OpeningTownTemporaryWall")
	stale_key_space.collision_polygons.erase(&"OpeningTownTemporaryPolygon")
	town._build_opening_town_collision()
	_check(temporary_bodies_owned and not is_instance_valid(temporary_wall)
		and not is_instance_valid(temporary_polygon)
		and town.get_node_or_null("OpeningTownTemporaryWall") == null
		and town.get_node_or_null("OpeningTownTemporaryPolygon") == null,
		"rebuilding town collision removes generated rect and polygon bodies whose Resource keys were deleted")
	var invalid_bounds := original_space.duplicate(true) as FRMOpeningMapSpace
	invalid_bounds.world_bounds = Rect2(0, 0, 2048, 576)
	var invalid_fit := original_space.duplicate(true) as FRMOpeningMapSpace
	var invalid_fit_values: Dictionary = invalid_fit.actor_art_fits[&"hanli"]
	invalid_fit_values["source_size"] = "not a Vector2"
	invalid_fit.actor_art_fits[&"hanli"] = invalid_fit_values
	var obstructed_anchor := original_space.duplicate(true) as FRMOpeningMapSpace
	obstructed_anchor.anchors[&"third_uncle_town"] = Vector2(520, 220)
	var duplicate_collision_name := original_space.duplicate(true) as FRMOpeningMapSpace
	duplicate_collision_name.collision_polygons[&"OpeningTownCourtNorthWall"] = PackedVector2Array([
		Vector2(700, 420), Vector2(720, 420), Vector2(710, 440)
	])
	var degenerate_polygon := original_space.duplicate(true) as FRMOpeningMapSpace
	degenerate_polygon.collision_polygons[&"OpeningTownInnRoof"] = PackedVector2Array([
		Vector2(435, 225), Vector2(520, 225), Vector2(607, 225)
	])
	var self_intersecting_polygon := original_space.duplicate(true) as FRMOpeningMapSpace
	self_intersecting_polygon.collision_polygons[&"OpeningTownSelfIntersect"] = PackedVector2Array([
		Vector2(435, 225), Vector2(610, 330), Vector2(435, 330), Vector2(580, 225)
	])
	_check(not town._map_space_is_usable(invalid_bounds)
		and not town._map_space_is_usable(invalid_fit)
		and not town._map_space_is_usable(obstructed_anchor)
		and not town._map_space_is_usable(duplicate_collision_name)
		and not town._map_space_is_usable(degenerate_polygon)
		and not town._map_space_is_usable(self_intersecting_polygon),
		"town rejects unsupported bounds, malformed actor fit types, obstructed anchors, duplicate IDs, and invalid polygons")
	var reserved_name_space := original_space.duplicate(true) as FRMOpeningMapSpace
	reserved_name_space.collision_rects[&"NPSConductor"] = old_north_wall
	town.map_space = reserved_name_space
	var conductor := town.get_node_or_null("NPSConductor")
	town._build_opening_town_collision()
	_check(not town._map_space_is_usable(reserved_name_space)
		and conductor != null and is_instance_valid(conductor)
		and town.get_node_or_null("NPSConductor") == conductor,
		"invalid town collider names fall back without deleting the NPS conductor")
	var mismatched_space := original_space.duplicate(true) as FRMOpeningMapSpace
	mismatched_space.map_id = &"frm_map_rural_village"
	town.map_space = mismatched_space
	var fallback_space: FRMOpeningMapSpace = town.call("_resolved_map_space") as FRMOpeningMapSpace
	town._apply_opening_map_space()
	town._build_opening_town_collision()
	if art_enabled:
		town._restore_town_hanli_art()
		await get_tree().process_frame
		await get_tree().process_frame
		town._try_install_town_hanli_art(player)
		await get_tree().process_frame
	var fallback_wall := town.get_node_or_null("OpeningTownCourtNorthWall") as StaticBody2D
	var fallback_sprite := player.get_node_or_null(TOWN_HANLI_ART_NODE_NAME) as AnimatedSprite2D
	_check(not town._map_space_is_usable(mismatched_space)
		and fallback_space.map_id == &"frm_map_qingniu_town"
		and town._target_by_id("third_uncle_town").get("position", Vector2.ZERO) == old_uncle
		and player.position == old_entry
		and fallback_wall != null and fallback_wall.position == old_north_wall.get_center()
		and (not art_enabled or (fallback_sprite != null and is_equal_approx(fallback_sprite.offset.y, old_sprite_offset.y))),
		"a mismatched town Resource is rejected and valid target, entry, collision, and art fit defaults remain usable")
	town.map_space = original_space
	town._apply_opening_map_space()
	town._build_opening_town_collision()
	if art_enabled:
		town._restore_town_hanli_art()
		await get_tree().process_frame
		await get_tree().process_frame
		town._try_install_town_hanli_art(player)
		await get_tree().process_frame
	await get_tree().physics_frame


func _run() -> void:
	var user_args := OS.get_cmdline_user_args()
	for index in range(user_args.size() - 1):
		if user_args[index] == "--phase":
			_phase = user_args[index + 1]
	_check(_phase in ["town", "full"], "runner phase is town or full")
	if _phase not in ["town", "full"]:
		_finish()
		return

	_original_save_path = SaveFileManager.test_save_file_path
	_check(OS.is_debug_build(), "runner is limited to a Godot Debug build")
	SaveFileManager.test_save_file_path = SAVE_PATH
	_remove_synthetic_save()
	DataManager.reset_file_data()
	if DataManager.get_file_data().game_data == null:
		DataManager.get_file_data().game_data = DataGame.new()

	var initial_scenes: Array[Node] = []
	var on_initial_load := func(scene: Node) -> void: initial_scenes.append(scene)
	SceneManager.load_complete.connect(on_initial_load, CONNECT_ONE_SHOT)
	SceneManager.swap_scenes(TOWN_SCENE, get_tree().root, null, "no_transition")
	var town_node := await _wait_for_loaded_scene(initial_scenes, 360)
	var town := town_node as FRMWorldLevel
	_check(town != null and town.scene_file_path == TOWN_SCENE,
		"normal SceneManager loads the composed opening town as a FRMWorldLevel")
	if town == null:
		_finish()
		return
	await _capture("01-town-arrival.png")

	_check(town.map_id == TOWN_MAP_ID
		and "CH0002" in town.source_chapters and "CH0003" in town.source_chapters,
		"opening town stays within the CH0002–CH0003 source span")
	_check(town.get_node_or_null("QingniuArrivalCamera") != null
		and town.get_node_or_null("FRMCampaignHostBridge") != null
		and town.get_node_or_null("NPSConductor") != null,
		"composed scene retains the existing arrival camera, Host bridge, and NPS conductor")
	var town_art := town.get_node_or_null("Layers/FRMMapArt") as FRMMapArt
	_check(town_art != null and town_art.get_script().resource_path == "res://scripts/frm/frm_opening_town_map_art.gd",
		"opening town uses its local scene art consumer without changing shared map art")
	_check(town_art != null and town_art.has_method("has_provisional_town_art"),
		"town candidate is isolated behind its debug-only provisional loader")
	var opening_navigation := town.exploration_map
	var navigation_legend := opening_navigation.get_node_or_null("ExplorationLegend") as CanvasLayer \
		if opening_navigation != null else null
	var navigation_hint := opening_navigation.find_child("NavigationHint", true, false) as Control \
		if opening_navigation != null else null
	_check(opening_navigation != null
		and opening_navigation.get_script().resource_path == "res://scripts/frm/frm_opening_town_navigation.gd"
		and opening_navigation.visible
		and navigation_hint != null and not navigation_hint.visible
		and opening_navigation.get_route_paths().is_empty()
		and opening_navigation.get_discovery_ids().is_empty()
		and opening_navigation.get_hazard_cues().is_empty()
		and opening_navigation.get_obstacle_bodies().is_empty()
		and navigation_legend != null and not navigation_legend.visible,
		"town has no invisible legacy discovery, hazard, route or obstacle proxies")
	var world_boundaries := ["WorldBoundaryLeft", "WorldBoundaryRight", "WorldBoundaryTop", "WorldBoundaryBottom"]
	var boundaries_intact := true
	for boundary_name in world_boundaries:
		var boundary := town.get_node_or_null(boundary_name) as StaticBody2D
		boundaries_intact = boundaries_intact and boundary != null \
			and boundary.get_node_or_null("CollisionShape2D") is CollisionShape2D
	_check(boundaries_intact, "the town visual cleanup leaves all four world-boundary collision bodies intact")
	var town_hud := town.get_node_or_null("OpeningTownHud") as CanvasLayer
	var player_ui := town.get_node_or_null("FRMPlayerRpgUi") as CanvasLayer
	var footer := player_ui.find_child("InteractionPanel", true, false) as Control if player_ui != null else null
	var journey_button := player_ui.find_child("ValleyMenuButton", true, false) as Control if player_ui != null else null
	var action_bar := player_ui.find_child("ActionBar", true, false) as Control if player_ui != null else null
	var goal_panel := town_hud.find_child("OpeningTownGoalPanel", true, false) as PanelContainer \
		if town_hud != null else null
	_check(town_hud != null and not town.hud_layer.visible
		and goal_panel != null
		and (footer == null or not footer.visible)
		and (journey_button == null or not journey_button.visible)
		and action_bar != null and not action_bar.visible
		and town.find_child("OpeningTownTitle", true, false) == null
		and town.find_child("OpeningTownResources", true, false) == null
		and player_ui.find_child("PausePageSaveButton", true, false) is Button,
		"town HUD removes oversized duplicate controls and resource rows while retaining Pause-page Save")
	town._refresh_opening_town_hud()
	var opening_prompt := town.find_child("OpeningTownPrompt", true, false) as Label
	var expected_movement := "/".join([
		town._input_action_binding("move_up").get_slice(" / ", 0),
		town._input_action_binding("move_down").get_slice(" / ", 0),
		town._input_action_binding("move_left").get_slice(" / ", 0),
		town._input_action_binding("move_right").get_slice(" / ", 0)
	])
	_check(opening_prompt != null and opening_prompt.text.contains(expected_movement)
		and opening_prompt.text.contains(town._input_action_binding("interact").get_slice(" / ", 0))
		and opening_prompt.text.contains(town._input_action_binding("ui_cancel").get_slice(" / ", 0)),
		"compact town goal card shows mapped movement, interaction, and Escape/pause keys")
	var feedback_label := town.find_child("OpeningTownFeedback", true, false) as Label
	_check(feedback_label != null and feedback_label.text.is_empty(),
		"loading or resuming town does not misannounce a new travel arrival")
	var village_arrival := town.get_node_or_null("Transfers/QingniuFromVillage") as Node2D
	_check(village_arrival != null and Globals.destination_found.is_connected(Callable(town, "_on_town_destination_found")),
		"town listens to the existing actual-transfer arrival signal")
	if village_arrival != null:
		town._on_town_destination_found(str(village_arrival.get_path()))
		_check(feedback_label != null and feedback_label.text == "三日后，抵达青牛镇。",
			"only QingniuFromVillage arrival shows the existing three-day travel feedback")
		town._show_message("")
	_check(town._target_by_id("u4_return_to_village").is_empty()
		and town.transfers.get_node_or_null("Route_u4_return_to_village") == null,
		"the U4 return-home route and its interaction are absent from the opening town")
	_check(not town._target_is_ready("u4_return_to_village")
		and not town._route_is_open("u4_return_to_village"),
		"the retired U4 return gate cannot be reopened through inherited route checks")

	var player := Globals.get_player(1) as PlayerEntity
	_check(player != null, "existing PlayerInstantiator creates the normal player")
	if player == null:
		_finish()
		return
	await get_tree().process_frame
	var shared_player_sprite := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	var town_hanli_sprite := player.get_node_or_null(TOWN_HANLI_ART_NODE_NAME) as AnimatedSprite2D
	var town_art_enabled := OS.is_debug_build() and OS.get_environment(TOWN_HANLI_ART_ENV) == "1"
	if town_art_enabled:
		var town_fit: Dictionary = town.map_space.actor_fit(&"hanli")
		var frame_size: Vector2 = town_fit.source_size
		var foot_pivot: Vector2 = town_fit.foot_pivot
		var display_height: float = town_fit.display_height
		var candidate_sha_matches: bool = bool(town.call("_town_hanli_candidate_sha_matches",
			TOWN_HANLI_IMAGE_PATH, TOWN_HANLI_EXPECTED_SHA256))
		var invalid_sha_matches: bool = bool(town.call("_town_hanli_candidate_sha_matches",
			TOWN_HANLI_IMAGE_PATH, "0000000000000000000000000000000000000000000000000000000000000000"))
		_check(candidate_sha_matches and not invalid_sha_matches,
			"town player candidate accepts only its pinned image SHA-256")
		_check(town_hanli_sprite != null and town_hanli_sprite.visible
			and shared_player_sprite != null and not shared_player_sprite.visible
			and shared_player_sprite.sprite_frames.has_animation("walk-down")
			and town_hanli_sprite.sprite_frames.get_animation_names().size() == 4
			and not town_hanli_sprite.sprite_frames.has_animation("walk-down"),
			"the town-only four-idle overlay leaves shared movement frames intact and hides only the local base drawing")
		var grounded_baseline := (
			(foot_pivot.y - frame_size.y * 0.5 + town_hanli_sprite.offset.y) * town_hanli_sprite.scale.y
			if town_hanli_sprite != null else INF
		)
		var camera := town.get_node_or_null("GameCamera2D") as Camera2D
		var screen_stretch := 1024.0 / 640.0
		_check(town_hanli_sprite != null and camera != null
			and absf(town_hanli_sprite.scale.x - display_height / frame_size.y) < 0.0001
			and absf(town_hanli_sprite.scale.y - display_height / frame_size.y) < 0.0001
			and absf(display_height * camera.zoom.y * screen_stretch - 54.0) < 0.001
			and absf(grounded_baseline) < 0.001,
			"the Resource atlas canvas and foot pivot render at the existing size and land on the actor root")
		var original_facing := player.facing
		player.facing = Vector2.RIGHT
		_check(town_hanli_sprite != null and town_hanli_sprite.animation == "idle-right" and town_hanli_sprite.flip_h,
			"right-facing static profile mirrors the authored left-facing view")
		player.facing = Vector2.LEFT
		_check(town_hanli_sprite != null and town_hanli_sprite.animation == "idle-left" and not town_hanli_sprite.flip_h,
			"left-facing static profile uses the authored orientation")
		player.facing = Vector2.UP
		_check(town_hanli_sprite != null and town_hanli_sprite.animation == "idle-up",
			"up-facing static view maps to the back turnaround")
		player.facing = Vector2.DOWN
		_check(town_hanli_sprite != null and town_hanli_sprite.animation == "idle-down",
			"down-facing static view maps to the front turnaround")
		player.facing = original_facing
	else:
		_check(town_hanli_sprite == null and shared_player_sprite != null and shared_player_sprite.visible,
			"without the explicit debug trial flag, the original town player sprite remains visible")
	var town_village_arrival := town.get_node_or_null("Transfers/QingniuFromVillage") as Node2D
	var town_route_arrival := town.get_node_or_null("Transfers/QingniuFromRoute") as Node2D
	var escort_route_anchor := town.get_node_or_null("Transfers/Route_escort_to_trial") as Transfer
	_check(town_village_arrival != null and town_village_arrival.position == TOWN_ENTRY
		and town_route_arrival != null and town_route_arrival.position == TOWN_ROUTE_ARRIVAL
		and player.position.distance_to(TOWN_ENTRY) < 1.0,
		"new-game and incoming-transfer markers place Han on the visible main street")
	_check(town._target_by_id("third_uncle_town").get("position", Vector2.ZERO) == TOWN_THIRD_UNCLE
		and town._target_by_id("wang_hufa").get("position", Vector2.ZERO) == TOWN_WANG_HUFA
		and escort_route_anchor != null and escort_route_anchor.position == TOWN_ESCORT_EXIT,
		"uncle, roadside escort and exit targets match the town composition")
	await get_tree().physics_frame
	_check(_is_opening_town_obstacle_at(town, Vector2(520, 220))
		and _is_opening_town_obstacle_at(town, Vector2(302, 280)),
		"visible inn roof and courtyard wall have matching local collision")
	_check(not _is_opening_town_obstacle_at(town, TOWN_ENTRY)
		and not _is_opening_town_obstacle_at(town, Vector2(365, 392))
		and not _is_opening_town_obstacle_at(town, Vector2(365, 340))
		and not _is_opening_town_obstacle_at(town, Vector2(365, 305))
		and not _is_opening_town_obstacle_at(town, TOWN_WANG_HUFA)
		and not _is_opening_town_obstacle_at(town, TOWN_ESCORT_EXIT),
		"street, courtyard gate/interior, Wang's clearing and escort exit remain open")
	await _verify_town_map_space_resource(town, player, town_art_enabled)
	town_hanli_sprite = player.get_node_or_null(TOWN_HANLI_ART_NODE_NAME) as AnimatedSprite2D

	_check(town._objective_target_id() == "third_uncle_town",
		"first town objective directs Han to meet his uncle at the inn")
	var walked_to_courtyard := await _walk_player_waypoints(player, [
		Vector2(260, 382), Vector2(365, 392), Vector2(365, 340), Vector2(365, 305)
	])
	_check(walked_to_courtyard
		and town._nearest_target(true).get("id", "") == "third_uncle_town"
		and player.global_position.distance_to(TOWN_THIRD_UNCLE) <= 62.0,
		"real player movement can follow street and enter the courtyard gate into interaction range")
	var uncle_actor := town.get("_npc_presence_actor") as FRMNPCPresenceActor
	var uncle_portrait := uncle_actor.get_node_or_null("Portrait") as Sprite2D \
		if uncle_actor != null else null
	if town_art_enabled:
		var art_root_override := OS.get_environment(TOWN_UNCLE_ART_ROOT_ENV).strip_edges()
		var external_candidate_file := art_root_override.path_join(TOWN_UNCLE_ART_FILE) \
			if not art_root_override.is_empty() else ""
		var use_external_candidate := not external_candidate_file.is_empty() \
			and FileAccess.file_exists(external_candidate_file)
		var candidate_file := external_candidate_file if use_external_candidate \
			else ProjectSettings.globalize_path(TOWN_UNCLE_ART_PATH)
		var candidate_relative_path := TOWN_UNCLE_ART_FILE if use_external_candidate \
			else "local/art_trials/" + TOWN_UNCLE_ART_FILE
		var candidate_root_override := art_root_override if use_external_candidate else ""
		var candidate_sha_matches := FileAccess.file_exists(candidate_file) \
			and FileAccess.get_sha256(candidate_file).to_lower() == TOWN_UNCLE_ART_EXPECTED_SHA256
		var candidate_texture := PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
			TOWN_HANLI_ART_ENV, candidate_relative_path, TOWN_UNCLE_ART_EXPECTED_SHA256,
			TOWN_UNCLE_ART_SIZE, candidate_root_override
		)
		var bad_sha_texture := PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
			TOWN_HANLI_ART_ENV, candidate_relative_path,
			"0000000000000000000000000000000000000000000000000000000000000000",
			TOWN_UNCLE_ART_SIZE, candidate_root_override
		)
		var bad_size_texture := PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
			TOWN_HANLI_ART_ENV, candidate_relative_path, TOWN_UNCLE_ART_EXPECTED_SHA256,
			Vector2i(1, 1), candidate_root_override
		)
		_check(candidate_sha_matches and candidate_texture != null and bad_sha_texture == null
			and bad_size_texture == null,
			"third-uncle trial requires the exact pinned PNG bytes and dimensions")
		var portrait_matches_candidate := false
		if candidate_texture != null and uncle_portrait != null \
			and uncle_portrait.texture != null \
			and uncle_portrait.texture.get_size() == Vector2(TOWN_UNCLE_ART_SIZE):
			var actual_uncle_image := uncle_portrait.texture.get_image()
			var expected_uncle_image := candidate_texture.get_image()
			portrait_matches_candidate = actual_uncle_image != null and expected_uncle_image != null \
				and actual_uncle_image.get_data() == expected_uncle_image.get_data()
		_check(uncle_actor != null and uncle_actor.is_present()
			and uncle_actor.character_id == &"frm_char_han_third_uncle"
			and uncle_portrait != null and uncle_portrait.texture != null
			and uncle_portrait.texture.get_size() == Vector2(TOWN_UNCLE_ART_SIZE)
			and portrait_matches_candidate,
			"the existing uncle Portrait Sprite2D consumes only its town-local full-image texture")
		var uncle_camera := town.get_node_or_null("GameCamera2D") as Camera2D
		var uncle_screen_stretch := 1024.0 / 640.0
		var uncle_display_scale := TOWN_UNCLE_ART_DISPLAY_WORLD_HEIGHT / TOWN_UNCLE_ART_VISIBLE_BOUNDS.size.y
		var uncle_portrait_home_position := Vector2(uncle_actor.get("_portrait_home_position")) \
			if uncle_actor != null else Vector2.ZERO
		var uncle_idle_breath_offset := uncle_portrait.position.y - uncle_portrait_home_position.y \
			if uncle_portrait != null else INF
		var uncle_ground_baseline := (
			uncle_portrait.position.y
			+ (TOWN_UNCLE_ART_FOOT_BOTTOM - float(TOWN_UNCLE_ART_SIZE.y) * 0.5 + uncle_portrait.offset.y)
			* uncle_portrait.scale.y
			if uncle_portrait != null else INF
		)
		_check(uncle_portrait != null and uncle_camera != null
			and absf(uncle_portrait.scale.x - uncle_display_scale) < 0.00001
			and absf(uncle_portrait.scale.y - uncle_display_scale) < 0.00001
			and absf(TOWN_UNCLE_ART_DISPLAY_WORLD_HEIGHT * uncle_camera.zoom.y * uncle_screen_stretch - 60.0) < 0.001
			and absf(uncle_ground_baseline - uncle_idle_breath_offset) < 0.001
			and absf(uncle_idle_breath_offset) <= 1.25,
			"the uncle candidate renders about 60 screen pixels high and follows the existing 1.25-unit idle-breath pivot")
	else:
		_check(uncle_actor != null and uncle_actor.is_present()
			and uncle_actor.character_id == &"frm_char_han_third_uncle"
			and uncle_portrait != null and uncle_portrait.texture != null
			and uncle_portrait.texture.get_size() != Vector2(TOWN_UNCLE_ART_SIZE)
			and uncle_portrait.scale == Vector2.ONE and uncle_portrait.offset == Vector2.ZERO,
			"without Debug+OPENING_ART_TRIAL, the uncle keeps the existing fallback Portrait unchanged")
	town._refresh_hud()
	town._refresh_opening_town_hud()
	var near_uncle_prompt := town.find_child("OpeningTownPrompt", true, false) as Label
	var interact_key := town._input_action_binding("interact").get_slice(" / ", 0)
	_check(navigation_hint != null and not navigation_hint.visible
		and town._objective_target_id() == "third_uncle_town"
		and town.current_interaction_action.contains(interact_key)
		and near_uncle_prompt != null and near_uncle_prompt.text.contains(interact_key),
		"town keeps the compact objective and nearby E action while suppressing the inherited street-covering card")
	var uncle_prompt_panel := uncle_actor.get_node_or_null("OpeningTownCompactNpcPrompt") as PanelContainer \
		if uncle_actor != null else null
	var player_input_before_dialogue := player.input_enabled
	var uncle_focus_cue := town.get("_interaction_focus_cue") as Node2D
	var uncle_portrait_canvas_bottom := INF
	var uncle_candidate_is_active := uncle_portrait != null and uncle_portrait.texture != null \
		and uncle_portrait.texture.get_size() == Vector2(TOWN_UNCLE_ART_SIZE)
	if uncle_portrait != null and uncle_portrait.texture != null:
		uncle_portrait_canvas_bottom = uncle_portrait.position.y \
			+ (uncle_portrait.texture.get_size().y * 0.5 + uncle_portrait.offset.y) * uncle_portrait.scale.y
	var uncle_prompt_min_gap := 12.0 if uncle_candidate_is_active else 0.0
	_check(uncle_prompt_panel != null and uncle_focus_cue != null
		and uncle_prompt_panel.position.y - uncle_portrait_canvas_bottom >= uncle_prompt_min_gap
		and uncle_prompt_panel.z_index > uncle_focus_cue.z_index,
		"town interaction prompt stays below the portrait with a 12-unit candidate foot gap and clear cue z-order")
	var uncle_dialogue_started := town.talk_to_nearest_character()
	var uncle_dialogue_balloon: Node
	for _frame_index in range(60):
		uncle_dialogue_balloon = uncle_actor.active_dialogue_balloon \
			if uncle_actor != null else null
		if is_instance_valid(uncle_dialogue_balloon) and uncle_dialogue_balloon.is_inside_tree():
			break
		await get_tree().process_frame
	if opening_navigation != null and opening_navigation.has_method("_sync_town_npc_prompt"):
		opening_navigation.call("_sync_town_npc_prompt")
	town._refresh_opening_town_hud()
	_check(uncle_dialogue_started and town.is_dialogue_open()
		and is_instance_valid(uncle_dialogue_balloon) and uncle_dialogue_balloon.is_inside_tree()
		and uncle_prompt_panel != null and not uncle_prompt_panel.visible
		and goal_panel != null and not goal_panel.visible
		and not player.input_enabled,
		"town hides NPC/objective cards and disables player input during the real nearby uncle dialogue")
	var locked_player_position := player.global_position
	_set_action("move_down", true)
	for _frame_index in range(8):
		await get_tree().physics_frame
	_set_action("move_down", false)
	_check(player.global_position.distance_to(locked_player_position) <= 0.01,
		"directional movement input cannot move the player during town dialogue")
	if is_instance_valid(uncle_dialogue_balloon):
		uncle_dialogue_balloon.queue_free()
	for _frame_index in range(4):
		await get_tree().process_frame
	if opening_navigation != null and opening_navigation.has_method("_sync_town_npc_prompt"):
		opening_navigation.call("_sync_town_npc_prompt")
	town._refresh_opening_town_hud()
	_check(not town.is_dialogue_open()
		and uncle_actor != null and uncle_actor.is_present()
		and uncle_prompt_panel != null and uncle_prompt_panel.visible
		and goal_panel != null and goal_panel.visible
		and player.input_enabled == player_input_before_dialogue,
		"town restores objective/NPC prompts and the player's prior input state after an aborted dialogue")
	var restored_input_position := player.global_position
	_set_action("move_down", true)
	for _frame_index in range(8):
		await get_tree().physics_frame
	_set_action("move_down", false)
	var moved_after_abort := player.global_position.distance_to(restored_input_position) > 0.5
	_check(moved_after_abort,
		"directional movement works again after town dialogue abort restores player input")
	for _frame_index in range(180):
		var return_offset := restored_input_position - player.global_position
		if return_offset.length() <= 6.0:
			break
		_set_movement_actions(return_offset.normalized())
		await get_tree().physics_frame
	_release_movement_actions()
	await get_tree().physics_frame
	var uncle_completion_started := town.talk_to_nearest_character()
	var uncle_completion_balloon: Node
	var end_response: DialogueResponse
	for _frame_index in range(120):
		uncle_completion_balloon = uncle_actor.active_dialogue_balloon \
			if uncle_actor != null else null
		var dialogue_line := uncle_completion_balloon.get("dialogue_line") as DialogueLine \
			if is_instance_valid(uncle_completion_balloon) else null
		if dialogue_line != null:
			for response in dialogue_line.responses:
				if str(response.text).strip_edges() == "结束交谈。":
					end_response = response
					break
		if end_response != null:
			break
		await get_tree().process_frame
	var dialogue_completed_normally := false
	if end_response != null and is_instance_valid(uncle_completion_balloon):
		uncle_completion_balloon.call("next", end_response.next_id)
		for _frame_index in range(120):
			if not town.is_dialogue_open():
				dialogue_completed_normally = true
				break
			await get_tree().process_frame
	if opening_navigation != null and opening_navigation.has_method("_sync_town_npc_prompt"):
		opening_navigation.call("_sync_town_npc_prompt")
	town._refresh_opening_town_hud()
	_check(uncle_completion_started and end_response != null and dialogue_completed_normally
		and uncle_prompt_panel != null and uncle_prompt_panel.visible
		and goal_panel != null and goal_panel.visible
		and player.input_enabled == player_input_before_dialogue,
		"town restores objective/NPC prompts and prior player input after the authored end-dialogue choice")
	_check(town.interact()
		and town.campaign.has_flag("frm_qingniu_rest")
		and town._objective_target_id() == "wang_hufa",
		"the existing nearby-key interaction advances to Wang Hufa without adding a new quest system")
	town._refresh_opening_town_hud()
	var objective_label := town.find_child("OpeningTownObjective", true, false) as Label
	_check(objective_label != null and objective_label.text.contains("王护法"),
		"compact town objective updates after the existing inn interaction")
	await _capture("02-town-after-inn.png")
	var escort_events: Array[Dictionary] = []
	town.story_beat_requested.connect(func(event_id: String, map_id: String) -> void:
		escort_events.append({"event_id": event_id, "map_id": map_id})
	)
	_check(await _interact(town, "wang_hufa")
		and town.campaign.has_flag("frm_wang_hufa_escort")
		and town._objective_target_id() == "escort_to_trial",
		"Wang Hufa interaction unlocks the existing escort route")
	var wang_actor := town.get("_npc_presence_actor") as FRMNPCPresenceActor
	for _frame_index in range(60):
		if is_instance_valid(wang_actor) and wang_actor.is_present() \
			and wang_actor.character_id == &"frm_char_wang_hufa":
			break
		await get_tree().process_frame
		wang_actor = town.get("_npc_presence_actor") as FRMNPCPresenceActor
	await get_tree().process_frame
	var wang_portrait := wang_actor.get_node_or_null("Portrait") as Sprite2D \
		if wang_actor != null else null
	if town_art_enabled:
		var art_root_override := OS.get_environment(TOWN_WANG_ART_ROOT_ENV).strip_edges()
		var external_candidate_file := art_root_override.path_join(TOWN_WANG_ART_FILE) \
			if not art_root_override.is_empty() else ""
		var use_external_candidate := not external_candidate_file.is_empty() \
			and FileAccess.file_exists(external_candidate_file)
		var candidate_file := external_candidate_file if use_external_candidate \
			else ProjectSettings.globalize_path(TOWN_WANG_ART_PATH)
		var candidate_relative_path := TOWN_WANG_ART_FILE if use_external_candidate \
			else "local/art_trials/" + TOWN_WANG_ART_FILE
		var candidate_root_override := art_root_override if use_external_candidate else ""
		var candidate_sha_matches := FileAccess.file_exists(candidate_file) \
			and FileAccess.get_sha256(candidate_file).to_lower() == TOWN_WANG_ART_EXPECTED_SHA256
		var candidate_texture := PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
			TOWN_HANLI_ART_ENV, candidate_relative_path, TOWN_WANG_ART_EXPECTED_SHA256,
			TOWN_WANG_ART_SIZE, candidate_root_override
		)
		var bad_sha_texture := PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
			TOWN_HANLI_ART_ENV, candidate_relative_path,
			"0000000000000000000000000000000000000000000000000000000000000000",
			TOWN_WANG_ART_SIZE, candidate_root_override
		)
		var bad_size_texture := PRIVATE_ART_TRIAL_LOADER.load_enabled_png(
			TOWN_HANLI_ART_ENV, candidate_relative_path, TOWN_WANG_ART_EXPECTED_SHA256,
			Vector2i(1, 1), candidate_root_override
		)
		_check(candidate_sha_matches and candidate_texture != null
			and bad_sha_texture == null and bad_size_texture == null,
			"Wang Hufa trial requires the exact pinned PNG bytes and source dimensions")
		var portrait_matches_candidate := false
		if candidate_texture != null and wang_portrait != null \
			and wang_portrait.texture != null \
			and wang_portrait.texture.get_size() == Vector2(TOWN_WANG_ART_SIZE):
			var actual_wang_image := wang_portrait.texture.get_image()
			var expected_wang_image := candidate_texture.get_image()
			portrait_matches_candidate = actual_wang_image != null and expected_wang_image != null \
				and actual_wang_image.get_data() == expected_wang_image.get_data()
		_check(wang_actor != null and wang_actor.is_present()
			and wang_actor.character_id == &"frm_char_wang_hufa"
			and wang_portrait != null and wang_portrait.texture != null
			and wang_portrait.texture.get_size() == Vector2(TOWN_WANG_ART_SIZE)
			and portrait_matches_candidate,
			"the existing Wang Hufa Portrait Sprite2D consumes only the town-local overhead candidate")
		var wang_camera := town.get_node_or_null("GameCamera2D") as Camera2D
		var wang_screen_stretch := 1024.0 / 640.0
		var wang_display_scale := TOWN_WANG_ART_DISPLAY_WORLD_HEIGHT / TOWN_WANG_ART_VISIBLE_BOUNDS.size.y
		var wang_portrait_home_position := Vector2(wang_actor.get("_portrait_home_position")) \
			if wang_actor != null else Vector2.ZERO
		var wang_idle_breath_offset := wang_portrait.position.y - wang_portrait_home_position.y \
			if wang_portrait != null else INF
		var wang_ground_baseline := (
			wang_portrait.position.y
			+ (TOWN_WANG_ART_FOOT_BOTTOM - float(TOWN_WANG_ART_SIZE.y) * 0.5 + wang_portrait.offset.y)
			* wang_portrait.scale.y
			if wang_portrait != null else INF
		)
		var wang_visible_center_x := TOWN_WANG_ART_VISIBLE_BOUNDS.position.x \
			+ TOWN_WANG_ART_VISIBLE_BOUNDS.size.x * 0.5
		var wang_center_offset_x := float(TOWN_WANG_ART_SIZE.x) * 0.5 - wang_visible_center_x
		_check(wang_portrait != null and wang_camera != null
			and absf(wang_portrait.scale.x - wang_display_scale) < 0.00001
			and absf(wang_portrait.scale.y - wang_display_scale) < 0.00001
			and absf(TOWN_WANG_ART_DISPLAY_WORLD_HEIGHT * wang_camera.zoom.y * wang_screen_stretch - 60.0) < 0.001
			and absf(wang_portrait.offset.x - wang_center_offset_x) < 0.001
			and absf(wang_ground_baseline - wang_idle_breath_offset) < 0.001
			and absf(wang_idle_breath_offset) <= 1.25,
			"Wang Hufa candidate renders about 60 screen pixels high, centers on the actor root, and grounds its visible feet")
	else:
		_check(wang_actor != null and wang_actor.is_present()
			and wang_actor.character_id == &"frm_char_wang_hufa"
			and wang_portrait != null and wang_portrait.texture != null
			and wang_portrait.texture.get_size() != Vector2(TOWN_WANG_ART_SIZE)
			and wang_portrait.scale == Vector2.ONE and wang_portrait.offset == Vector2.ZERO,
			"without Debug+OPENING_ART_TRIAL, Wang Hufa keeps his original Portrait unchanged")
	_check(escort_events == [{"event_id": "frm_ch2_wang_hufa_escort", "map_id": TOWN_MAP_ID}],
		"the existing CH2 Wang escort beat is requested from the town map")
	_check(not town.campaign.has_flag("frm_seven_xuan_departure_started")
		and not town.campaign.has_flag("frm_return_home_completed")
		and town.campaign.chapter_id == "frm_opening",
		"the opening town did not advance into a later return-home chapter or outcome")
	await _capture("03-town-escort-ready.png")

	var escort_route := town.transfers.get_node_or_null("Route_escort_to_trial") as Transfer
	_check(escort_route != null and escort_route.level_path == QIXUAN_CLIMB_SCENE,
		"the existing escort Transfer targets the active continuous-climb scene")
	if escort_route == null:
		_finish()
		return
	if _phase == "town":
		_finish()
		return
	_check(town._route_transfer_validation_message(escort_route).is_empty(),
		"existing Transfer validates the climb scene's authored CaixiaFromTown marker")
	_check(await _interact(town, "escort_to_trial"),
		"the normal town interaction starts the existing escort Transfer")
	var climbed_node := await _wait_for_map(CLIMB_MAP_ID, 360)
	var climbed := climbed_node as FRMWorldLevel
	_check(climbed != null and climbed.scene_file_path == QIXUAN_CLIMB_SCENE,
		"Transfer reaches the authored Qixuan climb-trial scene")
	if climbed != null:
		var arrival := climbed.transfers.get_node_or_null(ARRIVAL_NAME) as Node2D
		player = Globals.get_player(1) as PlayerEntity
		_check(arrival != null and player != null
			and player.global_position.distance_to(arrival.global_position) < 2.0,
			"the live player arrives at CaixiaFromTown via the existing transfer handoff")
		_check(climbed.campaign.chapter_id == "frm_opening"
			and not climbed.campaign.has_flag("frm_seven_xuan_departure_started")
			and not climbed.campaign.has_flag("frm_return_home_completed"),
			"town-to-climb transfer preserves opening state without later chapter flags")

	_finish()


func _interact(level: FRMWorldLevel, target_id: String) -> bool:
	var target := level._target_by_id(target_id)
	var player := Globals.get_player(1) as PlayerEntity
	if target.is_empty() or player == null:
		return false
	player.global_position = level.to_global(target.position)
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	return level.interact_target(target_id)


func _is_opening_town_obstacle_at(level: Node2D, world_position: Vector2) -> bool:
	var query := PhysicsPointQueryParameters2D.new()
	query.position = world_position
	query.collision_mask = 1
	query.collide_with_bodies = true
	var hits := level.get_world_2d().direct_space_state.intersect_point(query, 64)
	for hit: Dictionary in hits:
		var collider := hit.get("collider") as Node
		if collider != null and collider.is_in_group("frm_opening_town_art_obstacle"):
			return true
	return false


func _walk_player_waypoints(player: PlayerEntity, waypoints: Array[Vector2]) -> bool:
	for waypoint in waypoints:
		if not await _walk_player_to(player, waypoint):
			return false
	_release_movement_actions()
	await get_tree().physics_frame
	return true


func _walk_player_to(player: PlayerEntity, destination: Vector2) -> bool:
	for _frame in range(300):
		var offset := destination - player.global_position
		if offset.length() <= 6.0:
			break
		_set_movement_actions(offset.normalized())
		await get_tree().physics_frame
	_release_movement_actions()
	await get_tree().physics_frame
	return player.global_position.distance_to(destination) <= 14.0


func _set_movement_actions(direction: Vector2) -> void:
	_set_action("move_left", direction.x < -0.2)
	_set_action("move_right", direction.x > 0.2)
	_set_action("move_up", direction.y < -0.2)
	_set_action("move_down", direction.y > 0.2)


func _release_movement_actions() -> void:
	for action in ["move_left", "move_right", "move_up", "move_down"]:
		_set_action(action, false)


func _set_action(action: String, pressed: bool) -> void:
	if pressed and not Input.is_action_pressed(action):
		Input.action_press(action)
	elif not pressed and Input.is_action_pressed(action):
		Input.action_release(action)


func _wait_for_loaded_scene(loaded: Array[Node], max_frames: int) -> Node:
	for _frame in range(max_frames):
		if not loaded.is_empty() and not SceneManager._loading_in_progress:
			return loaded.back()
		await get_tree().process_frame
	return loaded.back() if not loaded.is_empty() else null


func _wait_for_map(expected_map_id: String, max_frames: int) -> Node:
	for _frame in range(max_frames):
		var level := Globals.get_current_level() as FRMWorldLevel
		if level != null and level.map_id == expected_map_id and not SceneManager._loading_in_progress:
			return level
		await get_tree().process_frame
	return null


func _remove_synthetic_save() -> void:
	var path := SaveFileManager.get_save_file_path()
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _capture(file_name: String) -> void:
	var capture_dir := OS.get_environment(CAPTURE_ENV).strip_edges()
	if capture_dir.is_empty():
		return
	if DisplayServer.get_name() == "headless":
		print("FRM_OPENING_TOWN_CAPTURE_SKIPPED headless-renderer file=%s" % file_name)
		return
	var directory := ProjectSettings.globalize_path(capture_dir)
	var mkdir_result := DirAccess.make_dir_recursive_absolute(directory)
	if mkdir_result != OK and mkdir_result != ERR_ALREADY_EXISTS:
		push_error("FRM opening-town capture directory unavailable: " + directory)
		return
	await RenderingServer.frame_post_draw
	var viewport := get_viewport()
	var image := viewport.get_texture().get_image() if viewport != null and viewport.get_texture() != null else null
	var output_path := directory.path_join(file_name)
	if image == null or image.is_empty() or image.save_png(output_path) != OK:
		push_error("FRM opening-town capture failed: " + output_path)
		return
	print("FRM_OPENING_TOWN_CAPTURE_SAVED ", output_path, " size=", image.get_size())


func _finish() -> void:
	await AUDIO_EXIT_QUIESCENCE.stop_and_drain(get_tree())
	print("FRM_OPENING_TOWN_RESULT passed=%d failed=%d evidence=synthetic-not-gui" % [checks - failures.size(), failures.size()])
	_remove_synthetic_save()
	SaveFileManager.test_save_file_path = _original_save_path
	get_tree().quit(0 if failures.is_empty() else 2)
