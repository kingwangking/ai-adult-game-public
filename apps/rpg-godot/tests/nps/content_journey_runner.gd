extends "res://tests/frm/content_map_identity_runner.gd"
## Runs only against the explicit isolated content rehearsal outputs.
## The normal project does not register this synthetic event.
var EVENT := "frm_event_production_rehearsal"
var FLAG := "frm.story.production_rehearsal.observed"
var map_identity := "frm_map_content_production_rehearsal"
const ROOT := "res://content/production/rehearsal/"
var failures := 0
var checks := 0
var manual := false
var world: Node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("variant=") and arg.trim_prefix("variant=") in ["1", "2", "3"]:
			var suffix := "_u" + arg.trim_prefix("variant=")
			EVENT += suffix
			FLAG += suffix
			map_identity += suffix
	manual = "mode=manual" in OS.get_cmdline_user_args()
	call_deferred("_run")

func check(label: String, passed: bool) -> void:
	checks += 1
	if not passed:
		failures += 1
		push_error("CONTENT_JOURNEY_FAIL " + label)
	else:
		print("CONTENT_JOURNEY_PASS " + label)

func _check(condition: bool, label: String) -> void:
	check(label, condition)

func _run() -> void:
	if not OS.is_debug_build() or NPSApprovedEventCatalog.get_definition(EVENT).is_empty() \
			or not ResourceLoader.exists(ROOT + "map.tscn") or not ResourceLoader.exists(ROOT + "routes.tres"):
		push_error("CONTENT_JOURNEY requires an isolated rehearsal with explicitly registered fixture data")
		get_tree().quit(1)
		return
	SaveFileManager.test_save_file_path = "user://content-rehearsal-save.tres"
	if "phase=read" in OS.get_cmdline_user_args():
		DataManager.load_file_data()
		var saved_owner: SaveFileManager = DataManager.get_file_data()
		check("fresh process restores generated map and exactly one new event", saved_owner.game_data != null \
			and saved_owner.game_data.level == ROOT + "map.tscn" \
			and saved_owner.game_data.quest_state.get(FLAG, {}).get("status") == "completed" \
			and NPSOutcomeLedger.new(saved_owner).committed_event_count(EVENT) == 1)
		var title_screen := load("res://scenes/menus/start_screen.tscn") as PackedScene
		check("title screen exists", title_screen != null)
		if title_screen != null:
			var title := title_screen.instantiate()
			var map_profile := load(ROOT + "map-profile.tres") as FRMContentMapProfile
			check("new map title does not need a title-screen code entry", title.call("_saved_route_display_name", ROOT + "map.tscn") == map_profile.map_title)
			title.free()
		print("CONTENT_JOURNEY_READ_RESULT checks=%d failures=%d fixture_only=true" % [checks, failures])
		get_tree().quit(0 if failures == 0 else 1)
		return
	DataManager.reset_file_data()
	var owner: SaveFileManager = DataManager.get_file_data()
	owner.game_data = DataGame.new()
	owner.game_data.level = ROOT + "map.tscn"
	check("isolated initial save", owner.write_save_file() == OK)
	# A presentation may load the same source Resource, but cannot mutate Host's
	# detached read-only snapshot after initialization.
	var definitions := load("res://resources/story/approved_story_events.tres") as NPSStoryEventDefinitions
	var original: String = definitions.story_flags[EVENT]
	definitions.story_flags[EVENT] = "frm.story.untrusted.changed"
	check("loaded resource mutation cannot rewrite Host authority", NPSApprovedEventCatalog.get_definition(EVENT).business_plan.story_flag == FLAG)
	definitions.story_flags[EVENT] = original
	world = load(ROOT + "map.tscn").instantiate()
	world.name = "Level"
	get_tree().root.add_child(world)
	for _frame in range(120):
		if Globals.get_player(1) != null:
			break
		await get_tree().process_frame
	await world.call("init_scene")
	for _frame in range(120):
		if bool(world.get("_campaign_world_initialized")):
			break
		await get_tree().process_frame
	var player: PlayerEntity = Globals.get_player(1)
	var profile: Resource = world.get("map_profile")
	check("generated map consumes changed entry", player != null and player.global_position.distance_to(profile.anchors[&"player_entry"]) < 1.0)
	check("generated map has a new identity and consumes configured interaction", world.get("map_id") == map_identity \
		and world.call("_target_by_id", "content_story").get("position") == profile.anchors[&"event"])
	var surface := world.get_node_or_null("Layers/ContentPresentation/SourceSurface")
	if surface != null:
		check("authored source bytes actually displayed", surface.get("_texture") is Texture2D)
	var actor := world.get_node_or_null("Layers/ContentPresentation/ConfiguredActor") as FRMArtActor
	if actor != null:
		check("authored actor frames actually bound", actor.sprite_frames != null and actor.is_playing())
		var expected := "town-idle" if "variant=2" in OS.get_cmdline_user_args() else "home-walk"
		check("configured replacement Frames and animation actually consumed", actor.binding.resource_path == "res://resources/art_bindings/%s-frames.tres" % expected and actor.animation == actor.binding.default_animation)
	var bridge := world.get_node("FRMCampaignHostBridge")
	var conductor := world.get_node("NPSConductor") as NPSConductor
	var initial_position := player.global_position
	bridge.call("_on_story_beat_requested", EVENT, "wrong_map")
	check("cross-map request rejected", not conductor.active)
	if manual:
		print("CONTENT_JOURNEY_MANUAL_READY fixture_only=true press_E_at_content_target=true map=" + world.scene_file_path)
		return
	await _walk_to_profile_anchor(world as FRMContentMap, &"event")
	initial_position = player.global_position
	var handover := {"position": initial_position, "velocity": player.velocity}
	var capture_handover := func(_event: String) -> void:
		handover.position = player.global_position
		handover.velocity = player.velocity
	conductor.started.connect(capture_handover, CONNECT_ONE_SHOT)
	await _press_e()
	initial_position = handover.position
	await get_tree().process_frame
	check("new data event enters generated Stage through unchanged Bridge", conductor.active and conductor.current != null and conductor.current.scene_file_path == ROOT + "stage.tscn")
	if not conductor.active or conductor.current == null:
		get_tree().quit(1)
		return
	check("new score and old media actually consumed", conductor.current.get("score").event_id == EVENT and conductor.current.get("_stage_media") != null)
	conductor.pause_presentation()
	check("shared pause works", conductor.current.state == "paused")
	conductor.resume_presentation()
	for _beat in range(12):
		if not conductor.active:
			break
		conductor.current.call("_advance")
		await get_tree().process_frame
	print("CONTENT_JOURNEY_RETURN_STATE " + JSON.stringify({"active": conductor.active, "paused": get_tree().paused, "actual": [player.global_position.x, player.global_position.y], "trigger": [initial_position.x, initial_position.y], "entry_velocity": [handover.velocity.x, handover.velocity.y], "delta": player.global_position.distance_to(initial_position)}))
	check("normal completion returns world control", not conductor.active and not get_tree().paused and player.global_position == initial_position)
	var ledger := NPSOutcomeLedger.new(owner)
	check("new event commits once via unchanged Host", ledger.committed_event_count(EVENT) == 1 and owner.game_data.quest_state.get(FLAG, {}).get("status") == "completed")
	var before: Dictionary = owner.game_data.quest_state.duplicate(true)
	var ui := world.get_node("FRMPlayerRpgUi")
	ui.call("open_page", "story")
	var replay := ui.find_child("ReplayProductionRehearsal", true, false) as Button
	check("new event journal entry needs no UI script change", replay != null and not replay.disabled)
	if replay != null:
		replay.pressed.emit()
	await get_tree().process_frame
	check("new event replays through unchanged Bridge", conductor.active)
	conductor.skip_all()
	await get_tree().process_frame
	check("replay does not repeat outcome", ledger.committed_event_count(EVENT) == 1 and owner.game_data.quest_state == before)
	ui.call("close_page")
	if ResourceLoader.exists(ROOT + "map-peer.tscn"):
		await _walk_to_profile_anchor(world as FRMContentMap, &"return")
		await _press_e()
		world = await _wait_for_map(StringName(map_identity.replace("production_rehearsal", "production_peer")))
		check("physical movement and E reach generated peer map", world != null)
		if world == null:
			get_tree().quit(1)
			return
		var peer_surface := world.get_node_or_null("Layers/ContentPresentation/SourceSurface")
		check("second actual map consumes the source contract", peer_surface != null and peer_surface.get("_texture") is Texture2D)
		await _walk_to_profile_anchor(world as FRMContentMap, &"return")
		await _press_e()
		world = await _wait_for_map(StringName(map_identity))
		check("reciprocal Transfer returns to generated map", world != null)
		if world == null:
			get_tree().quit(1)
			return
		check("transfer and return preserve exactly one Host outcome", NPSOutcomeLedger.new(DataManager.get_file_data()).committed_event_count(EVENT) == 1)
	check("new event save writes", owner.write_save_file() == OK)
	DataManager.load_file_data()
	var restored: SaveFileManager = DataManager.get_file_data()
	check("saved receipt and generated map survive reload", restored.game_data.level == ROOT + "map.tscn" and NPSOutcomeLedger.new(restored).committed_event_count(EVENT) == 1)
	world.queue_free()
	await get_tree().process_frame
	print("CONTENT_JOURNEY_RESULT checks=%d failures=%d fixture_only=true" % [checks, failures])
	get_tree().quit(0 if failures == 0 else 1)
