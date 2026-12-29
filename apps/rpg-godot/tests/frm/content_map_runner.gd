extends Node
## Focused source-level consumer check for a cloned CH9–CH10 map layout.
## It does not create Host receipts or advance the bottle story.

const TEST_SAVE_PATH := "user://frm-content-map-runner.tres"
const BOTTLE_SCENE := "res://scenes/levels/frm_opening_bottle_route.tscn"
const PROFILE_PATH := "res://resources/maps/frm/frm_opening_bottle_space.tres"
const ROUTE_MAP_ID: StringName = &"frm_map_red_water_peak"
const REQUIRED_ANCHORS: Array[StringName] = [&"player_entry", &"bottle", &"return_route"]
const DEFAULT_ENTRY := Vector2(106.0, 450.0)
const DEFAULT_BOTTLE := Vector2(890.0, 405.0)
const DEFAULT_RETURN := Vector2(164.0, 494.0)
const KICK_RADIUS := 50.0

var checks := 0
var failures: Array[String] = []
var _world: FRMOpeningBottleRoute
var _original_save_path := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")


func _check(condition: bool, label: String) -> void:
	checks += 1
	if condition:
		print("FRM_CONTENT_MAP_PASS ", label)
	else:
		failures.append(label)
		push_error("FRM_CONTENT_MAP_FAIL " + label)


func _run() -> void:
	_original_save_path = SaveFileManager.test_save_file_path
	_check(OS.is_debug_build(), "map profile runner is limited to a Godot Debug build")
	SaveFileManager.test_save_file_path = TEST_SAVE_PATH
	_remove_synthetic_save()
	DataManager.reset_file_data()
	DataManager.get_file_data().game_data = DataGame.new()

	var profile := ResourceLoader.load(PROFILE_PATH) as FRMMapAnchorProfile
	_check(profile != null and profile.map_id == ROUTE_MAP_ID,
		"the bottle map Resource names its existing canonical Red Water Peak map")
	if profile == null:
		await _finish()
		return
	_check(profile.validation_error().is_empty()
		and profile.validation_error(REQUIRED_ANCHORS).is_empty(),
		"the authored profile passes its own schema and consumer required-anchor checks")
	_check(profile.world_bounds == FRMWorldGeometry.PLAYABLE_BOUNDS
		and profile.required_anchors == REQUIRED_ANCHORS,
		"the profile is confined to the existing playable world and declares its local anchor contract")
	_verify_rejected_profiles(profile)

	var probe := profile.duplicate(true) as FRMMapAnchorProfile
	probe.anchors[&"player_entry"] = Vector2(124.0, 448.0)
	probe.anchors[&"bottle"] = Vector2(760.0, 405.0)
	probe.anchors[&"return_route"] = Vector2(176.0, 482.0)
	_check(probe.validation_error(REQUIRED_ANCHORS).is_empty(),
		"a layout variant with valid in-bounds anchors passes preflight")
	_world = await _load_world(probe)
	if _world == null:
		await _finish()
		return
	_verify_variant_consumed(probe)
	await _destroy_world()

	var invalid_map_id := profile.duplicate(true) as FRMMapAnchorProfile
	invalid_map_id.map_id = &"frm_map_qingniu_town"
	_world = await _load_world(invalid_map_id)
	if _world == null:
		await _finish()
		return
	_verify_default_fallback(invalid_map_id, "map_id_mismatch")
	await _destroy_world()

	var invalid_anchor := profile.duplicate(true) as FRMMapAnchorProfile
	invalid_anchor.anchors[&"bottle"] = Vector2(1025.0, 405.0)
	var invalid_consumer := FRMOpeningBottleRoute.new()
	var invalid_profile_error := invalid_consumer.map_profile_error(invalid_anchor)
	invalid_consumer.free()
	_check(invalid_profile_error == "anchor_out_of_bounds:bottle",
		"the consumer preflight rejects an anchor outside its existing playable bounds")
	_world = await _load_world(invalid_anchor)
	if _world == null:
		await _finish()
		return
	_verify_default_fallback(invalid_anchor, "anchor_out_of_bounds:bottle")
	await _destroy_world()
	await _finish()


func _verify_rejected_profiles(profile: FRMMapAnchorProfile) -> void:
	var missing_anchor := profile.duplicate(true) as FRMMapAnchorProfile
	missing_anchor.anchors.erase(&"bottle")
	_check(not missing_anchor.validation_error().is_empty()
		and not missing_anchor.validation_error(REQUIRED_ANCHORS).is_empty(),
		"the generic profile validator rejects a missing declared required anchor")

	var bad_position := profile.duplicate(true) as FRMMapAnchorProfile
	bad_position.anchors[&"bottle"] = Vector2(INF, 405.0)
	_check(not bad_position.validation_error().is_empty(),
		"the generic profile validator rejects non-finite anchor coordinates")

	var bad_bounds := profile.duplicate(true) as FRMMapAnchorProfile
	bad_bounds.world_bounds = Rect2(Vector2.ZERO, Vector2(0.0, 576.0))
	_check(not bad_bounds.validation_error().is_empty(),
		"the generic profile validator rejects empty world bounds")

	var weakened_profile := profile.duplicate(true) as FRMMapAnchorProfile
	weakened_profile.required_anchors.clear()
	weakened_profile.anchors.erase(&"bottle")
	var bottle_consumer := FRMOpeningBottleRoute.new()
	_check(weakened_profile.validation_error().is_empty()
		and bottle_consumer.map_profile_error(weakened_profile) == "consumer_required_anchor_missing:bottle",
		"the actual map consumer enforces its own required anchors when optional profile metadata is weakened")
	bottle_consumer.free()


func _load_world(profile: FRMMapAnchorProfile) -> FRMOpeningBottleRoute:
	var packed := ResourceLoader.load(BOTTLE_SCENE) as PackedScene
	if packed == null:
		_check(false, "the existing bottle map scene is available")
		return null
	var candidate := packed.instantiate() as FRMOpeningBottleRoute
	if candidate == null:
		_check(false, "the existing scene root retains its bottle route script")
		return null
	candidate.map_profile = profile
	candidate.name = "Level"
	get_tree().root.add_child(candidate)
	for _frame in range(120):
		if is_instance_valid(candidate) and Globals.get_player(1) != null:
			break
		await get_tree().process_frame
	if not is_instance_valid(candidate):
		_check(false, "the map variant remains alive through scene initialization")
		return null
	if Globals.get_player(1) == null:
		_check(false, "the normal PlayerInstantiator creates the player at the profile entry")
		return candidate
	await candidate.init_scene()
	for _frame in range(120):
		if candidate._campaign_world_initialized:
			break
		await get_tree().process_frame
	_check(candidate._campaign_world_initialized,
		"the normal FRMWorldLevel initialization completes for the scene variant")
	return candidate


func _verify_variant_consumed(profile: FRMMapAnchorProfile) -> void:
	var player := Globals.get_player(1) as PlayerEntity
	var entry_marker := _world.transfers.get_node_or_null("PeakFromValley") as Node2D
	var bottle_target := _world._target_by_id("opening_ch10_bottle")
	var return_target := _world._target_by_id("opening_ch10_return_room")
	var return_route := _world.transfers.get_node_or_null("Route_opening_ch10_return_room") as Transfer
	var bottle_visual := _world.get_node_or_null("Props/OpeningBottleGroundPlaceholder/SealedOpaqueBottlePlaceholder") as Node2D
	var leaf := _world.get_node_or_null("Props/OpeningBottleGroundPlaceholder/AutumnLeaf0") as Polygon2D
	_check(_world._map_profile_is_usable(profile)
		and _world.map_profile_error(profile).is_empty()
		and _world.map_id == ROUTE_MAP_ID
		and player != null and player.global_position.distance_to(profile.anchors[&"player_entry"]) <= 1.0
		and entry_marker != null and entry_marker.position == profile.anchors[&"player_entry"],
		"profile entry updates the live player start and incoming PeakFromValley arrival")
	_check(bottle_target.get("position", Vector2.ZERO) == profile.anchors[&"bottle"]
		and bottle_visual != null and bottle_visual.position == profile.anchors[&"bottle"] + Vector2(0.0, -3.0)
		and leaf != null and leaf.position == profile.anchors[&"bottle"] + Vector2(-18.0, 0.0),
		"one bottle anchor moves the interaction target, sealed placeholder, and leaf cover together")
	_check(return_target.get("position", Vector2.ZERO) == profile.anchors[&"return_route"]
		and return_route != null and return_route.position == profile.anchors[&"return_route"]
		and return_route.level_path == "res://scenes/levels/frm_opening_bottle_return_room.tscn",
		"the return target and existing return-room Transfer consume the profile return anchor")
	_check(_world._bottle_trigger_contains(profile.anchors[&"bottle"])
		and not _world._bottle_trigger_contains(DEFAULT_BOTTLE),
		"the walk-distance kick trigger follows the replacement bottle anchor")
	_check(_world.get_node_or_null("WorldBoundaryLeft") is StaticBody2D
		and _world.get_node_or_null("WorldBoundaryRight") is StaticBody2D
		and _world.get_node_or_null("WorldBoundaryTop") is StaticBody2D
		and _world.get_node_or_null("WorldBoundaryBottom") is StaticBody2D,
		"changing map anchors preserves the existing world collision boundaries")
	_check(not _world._ch9_host_receipt_ready()
		and _world._bottle_state() == "none"
		and not _world._target_is_ready("opening_ch10_bottle")
		and not _world._target_is_ready("opening_ch10_return_room")
		and not _world._route_is_open("return_to_valley")
		and not _world._return_to_room(),
		"layout data cannot bypass the Host prerequisite, mandatory pickup, or stowed return gate")


func _verify_default_fallback(rejected_profile: FRMMapAnchorProfile, expected_error: String) -> void:
	var player := Globals.get_player(1) as PlayerEntity
	var entry_marker := _world.transfers.get_node_or_null("PeakFromValley") as Node2D
	var bottle_target := _world._target_by_id("opening_ch10_bottle")
	var return_target := _world._target_by_id("opening_ch10_return_room")
	var return_route := _world.transfers.get_node_or_null("Route_opening_ch10_return_room") as Transfer
	_check(_world.map_profile_error(rejected_profile) == expected_error
		and not _world._map_profile_is_usable(rejected_profile)
		and _world._active_map_profile == FRMOpeningBottleRoute.DEFAULT_MAP_PROFILE
		and player != null and player.global_position.distance_to(DEFAULT_ENTRY) <= 1.0
		and entry_marker != null and entry_marker.position == DEFAULT_ENTRY,
		"%s is rejected by the public consumer check and the live player/arrival use valid default entry positions" % expected_error)
	_check(bottle_target.get("position", Vector2.ZERO) == DEFAULT_BOTTLE
		and return_target.get("position", Vector2.ZERO) == DEFAULT_RETURN
		and return_route != null and return_route.position == DEFAULT_RETURN,
		"%s falls back to the original bottle interaction and return layout" % expected_error)


func _destroy_world() -> void:
	if is_instance_valid(_world):
		_world.queue_free()
		_world = null
	for _frame in range(4):
		await get_tree().process_frame
	DataManager.reset_file_data()
	DataManager.get_file_data().game_data = DataGame.new()


func _remove_synthetic_save() -> void:
	var path := ProjectSettings.globalize_path(TEST_SAVE_PATH)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	var pending := path.get_basename() + ".pending." + path.get_extension()
	if FileAccess.file_exists(pending):
		DirAccess.remove_absolute(pending)


func _finish() -> void:
	if is_instance_valid(_world):
		_world.queue_free()
		_world = null
	await get_tree().process_frame
	SaveFileManager.test_save_file_path = _original_save_path
	_remove_synthetic_save()
	print("FRM_CONTENT_MAP_RESULT passed=%d failed=%d evidence=profile-consumer-not-GUI" % [checks - failures.size(), failures.size()])
	get_tree().quit(1 if not failures.is_empty() else 0)
