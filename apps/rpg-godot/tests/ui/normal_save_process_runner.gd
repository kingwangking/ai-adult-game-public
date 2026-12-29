extends Node
## Legacy-village compatibility contract for menu → gameplay Save → process exit →
## fresh-process Continue path. This runner provides synthetic authored-state
## evidence only; it is not GUI evidence.
##
## Writer phase:
##   1. Start from the production StartScreen and invoke its New Game callback.
##   2. Complete the approved Han opening via authored village interactions and
##      the approved Host NPS event flow; record creek-discovery Explore memory.
##   3. Wait for FRMWorldLevel and its real PlayerRpgUI bridge, open pause, emit
##      the actual SaveButton.pressed signal, and require DataManager.game_saved
##      plus a successful native save result.
##   4. Print the writer phase/result markers and exit; the PowerShell driver
##      captures this process's actual exit code before launching the reader.
##
## Reader phase (a separate Godot process using the same isolated user profile):
##   1. Instantiate the normal StartScreen, verify Continue, and invoke its real
##      Continue callback; await SceneManager.load_complete, campaign-world
##      initialization, player spawn, and deferred player post-add setup.
##   2. Assert live map, player, quest, no-weapon opening equipment, and Explore
##      private memory restored from the normal Save action.
##   3. Request the approved story replay through the real PlayerRpgUI journal
##      control; assert replay is read-only for XP, items, quest, Host receipt,
##      and durable save bytes; print reader phase/result markers and exit.

var passed := 0
var failed: Array[String] = []
var _phase := "unknown"

const SAVE_PATH := "user://normal-save-process.tres"
const VILLAGE_SCENE := "res://scenes/levels/frm_han_village.tscn"
const VILLAGE_MAP_ID := "frm_map_rural_village"
const OPENING_EVENT_ID := "frm_event_departure_from_home"
const OPENING_QUEST_ID := "frm.story.departure.completed"
const OPENING_STORY_SCENE := "res://scenes/nps/frm_departure_from_home.tscn"
const WORLD_READY_TIMEOUT_MSEC := 20000
const STORY_TIMEOUT_MSEC := 15000
const DISCOVERY_SETUP_TIMEOUT_MSEC := 2000

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SaveFileManager.test_save_file_path = SAVE_PATH
	_phase = _requested_phase()
	print("NORMAL_SAVE_PROCESS_PHASE phase=", _phase,
		" run_id=", OS.get_environment("NORMAL_SAVE_PROCESS_RUN_ID"),
		" evidence=synthetic-not-gui")
	if not OS.is_debug_build() or SaveFileManager.get_save_file_path() != SAVE_PATH:
		check("runner is a debug build using only its isolated synthetic save path", false)
		call_deferred("_finish")
		return
	call_deferred("_run_phase")


func _requested_phase() -> String:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("phase="):
			return argument.trim_prefix("phase=")
	return "unknown"


func _run_phase() -> void:
	match _phase:
		"writer":
			await _run_writer()
		"reader":
			await _run_reader()
		_:
			check("runner receives phase=writer or phase=reader", false)
			_finish()


func check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("NORMAL_SAVE_PROCESS_PASS ", label)
	else:
		failed.append(label)
		push_error("NORMAL_SAVE_PROCESS_FAIL " + label)


func _finish() -> void:
	if _phase in ["writer", "reader"]:
		# Let the stopped presentation audio finish releasing its mixer playback before process exit.
		await get_tree().create_timer(0.25, true, false, true).timeout
	print("NORMAL_SAVE_PROCESS_RESULT phase=", _phase,
		" passed=", passed,
		" failed=", failed.size(),
		" evidence=synthetic-not-gui")
	get_tree().quit(0 if failed.is_empty() else 2)


func _run_writer() -> void:
	var save_file_path := SaveFileManager.get_save_file_path()
	if FileAccess.file_exists(save_file_path):
		var remove_result := DirAccess.remove_absolute(ProjectSettings.globalize_path(save_file_path))
		check("writer clears only its unique synthetic user:// slot before New Game", remove_result == OK)
	else:
		check("writer begins with an empty isolated save slot", true)
	check("SaveFileManager uses the isolated synthetic save path", save_file_path == SAVE_PATH)

	var title := await _open_start_screen()
	check("writer enters through the production StartScreen scene", title != null)
	if title == null:
		_finish()
		return
	check("normal New Game callback sees an empty slot and bypasses overwrite confirmation",
		not SaveFileManager.save_file_exists() and title.continue_button != null)
	var new_game_transition: Dictionary = await _invoke_title_callback(title, "_on_new_game_button_up")
	var level := new_game_transition.get("scene") as FRMWorldLevel
	check("production New Game callback opens the authored Han village scene",
		level != null and str(level.scene_file_path) == VILLAGE_SCENE)
	if level == null:
		_finish()
		return

	var campaign_initialized := await _wait_for_campaign_initialization(level)
	var ready_predicate := func() -> bool:
		var player := Globals.get_player(1) as PlayerEntity
		return (
			level.get_node_or_null("FRMCampaignHostBridge") != null
			and level.get_node_or_null("FRMPlayerRpgUi") != null
			and player != null and player.is_inside_tree() and player.inventory != null
			and int(level.get("configured_player_id")) == player.get_instance_id()
		)
	var ready := await _wait_for(ready_predicate, WORLD_READY_TIMEOUT_MSEC)
	var player := Globals.get_player(1) as PlayerEntity
	var player_ui := level.get_node_or_null("FRMPlayerRpgUi") as CanvasLayer
	var campaign := level.get_node_or_null("FRMCampaignState") as FRMCampaignState
	check("New Game waits for campaign initialization, live player, deferred setup, and real UI bridge",
		campaign_initialized and ready and player != null and player_ui != null and campaign != null)
	if not campaign_initialized or not ready or player == null or player_ui == null or campaign == null:
		_finish()
		return

	check("synthetic run begins in the authored rural village and Han opening with no weapon",
		level.map_id == VILLAGE_MAP_ID and campaign != null and campaign.chapter_id == "frm_opening"
		and player.weapon == null and player.equipped == 0)

	var exploration := level.exploration_map as FRMExplorationMap
	var discovery_position := exploration.get_discovery_position("creek_stones") if exploration != null else Vector2.ZERO
	var creek_target: Dictionary = level._target_by_id("ga_discovery_rural_village_creek_stones")
	var uncle_target: Dictionary = level._target_by_id("third_uncle")
	var uncle_position: Vector2 = uncle_target.get("position", Vector2.ZERO)
	var overlap_position := discovery_position.lerp(uncle_position, 0.5)
	player.global_position = level.to_global(overlap_position)
	player.velocity = Vector2.ZERO
	level._sync_npc_presence()
	var discovery_setup_predicate: Callable = func() -> bool:
		if not is_instance_valid(player) or not is_instance_valid(level):
			return false
		# This is a synthetic setup: keep the player settled while the real world
		# target/actor route catches up, without bypassing the later target action.
		player.velocity = Vector2.ZERO
		level._sync_npc_presence()
		var actor := level.get("_npc_presence_actor") as FRMNPCPresenceActor
		return (
			actor != null and actor.is_present()
			and actor.character_id == &"frm_char_han_third_uncle"
			and actor.map_id == &"frm_map_rural_village"
			and actor.location_id == &"third_uncle"
			and actor.is_within_interaction_range()
		)
	var discovery_setup_ready := await _wait_for(discovery_setup_predicate, DISCOVERY_SETUP_TIMEOUT_MSEC)
	var discovery_target_position: Vector2 = creek_target.get("position", discovery_position)
	var discovery_distance := player.global_position.distance_to(discovery_target_position)
	var creek_in_range := discovery_distance <= FRMWorldLevel.INTERACT_RANGE
	var actor := level.get("_npc_presence_actor") as FRMNPCPresenceActor
	var uncle_distance := player.global_position.distance_to(actor.global_position) if actor != null else -1.0
	var uncle_in_range := (
		actor != null and actor.is_present()
		and actor.is_within_interaction_range()
		and uncle_distance <= actor.interaction_radius
	)
	check("creek discovery remains inside the real 62 px Host target range", creek_in_range)
	check("third uncle is present and in range from the creek discovery overlap", discovery_setup_ready and uncle_in_range)
	if not discovery_setup_ready or not creek_in_range or not uncle_in_range:
		print("NORMAL_SAVE_PROCESS_DIAGNOSTIC discovery_setup ",
			_discovery_setup_diagnostic(level, player, exploration, discovery_position, uncle_position))
	var discovery_accepted := level.interact_target("ga_discovery_rural_village_creek_stones")
	var explore_state := _third_uncle_explore_state(DataManager.get_file_data())
	check("authored creek discovery uses the Host target path and records third-uncle private family Explore memory",
		discovery_accepted and exploration != null
		and _owner_has_discovery(DataManager.get_file_data(), "creek_stones")
		and explore_state.get("topics_seen", []).has("family")
		and not explore_state.get("private_memories", []).is_empty())
	if not discovery_accepted or not explore_state.get("topics_seen", []).has("family") \
		or explore_state.get("private_memories", []).is_empty():
		print("NORMAL_SAVE_PROCESS_DIAGNOSTIC discovery_result ",
			_discovery_setup_diagnostic(level, player, exploration, discovery_position, uncle_position),
			" explore_state=", explore_state)
	check("creek Explore discovery does not advance a quest", DataManager.get_file_data().game_data.quest_state.is_empty())

	check("authored firewood action grants its opening XP and item", await _interact(level, "gather_firewood")
		and player.get_data().experience == 3 and player.inventory.is_item_in_inventory("柴捆") >= 0)
	var berries_collected := await _interact(level, "pick_red_berries")
	var family_opened := await _interact(level, "speak_family")
	var family_completed := await _complete_family_dialogue(level)
	check("authored berry and family dialogue advance the valid village opening",
		berries_collected and player.inventory.is_item_in_inventory("红果") >= 0
		and family_opened and family_completed
		and campaign.has_flag("frm_gathered_firewood")
		and campaign.has_flag("frm_gathered_red_berries")
		and campaign.has_flag("frm_spoke_with_family"))

	check("authored third-uncle interaction requests the approved departure event",
		await _interact(level, "third_uncle") and campaign.has_flag("frm_third_uncle_visit"))
	var conductor := level.get_node_or_null("NPSConductor") as NPSConductor
	var event_started := await _wait_for(func() -> bool:
		return conductor != null and conductor.active and conductor.event_id == OPENING_EVENT_ID,
		STORY_TIMEOUT_MSEC)
	check("departure begins through the integrated approved FRM Host NPS flow",
		event_started and DataManager.get_file_data().nps_activations.get(OPENING_EVENT_ID, {}).get("status", "") == "pending")
	if event_started:
		await _capture_opening_frame("normal-entry-stage.png")
		conductor.skip_all()
		await _confirm_opening_recaps(conductor)
	var opening_committed_predicate := func() -> bool:
		var owner := DataManager.get_file_data() as SaveFileManager
		return (
			owner != null and owner.game_data != null
			and conductor != null and not conductor.active
			and NPSOutcomeLedger.new(owner).committed_event_count(OPENING_EVENT_ID) == 1
			and owner.game_data.quest_state.get(OPENING_QUEST_ID, {}).get("status", "") == "completed"
		)
	var opening_committed := await _wait_for(opening_committed_predicate, STORY_TIMEOUT_MSEC)
	var owner := DataManager.get_file_data() as SaveFileManager
	check("approved departure settles one completed Host story receipt without rewards",
		opening_committed and owner != null
		and owner.nps_activations.get(OPENING_EVENT_ID, {}).get("status", "") == "committed"
		and owner.game_data.quest_state.get(OPENING_QUEST_ID, {}).get("status", "") == "completed"
		and player.get_data().experience == 3
		and player.inventory.is_item_in_inventory("柴捆") >= 0
		and player.inventory.is_item_in_inventory("红果") >= 0)
	if not opening_committed:
		_finish()
		return

	check("completed opening preserves Han's authored no-weapon state", player.weapon == null and player.equipped == 0)
	var page_opened: bool = bool(player_ui.call("open_page", "pause"))
	var save_button := player_ui.find_child("SaveButton", true, false) as Button
	check("writer opens the normal pause page and finds its actual Save button",
		page_opened and bool(player_ui.get("_modal_open")) and get_tree().paused and save_button != null)
	if not page_opened or save_button == null:
		_finish()
		return
	var saved_events: Array[String] = []
	var saved_callable: Callable = func() -> void: saved_events.append("game_saved")
	DataManager.game_saved.connect(saved_callable, CONNECT_ONE_SHOT)
	save_button.pressed.emit()
	var saved_owner := SaveFileManager.load_save_file() as SaveFileManager
	var saved_player := saved_owner.player_data.get(1) as DataPlayer if saved_owner != null else null
	check("actual SaveButton.pressed emits DataManager.game_saved for a successful save result",
		saved_events == ["game_saved"] and FileAccess.file_exists(save_file_path)
		and saved_owner != null and saved_owner.game_data != null and saved_player != null
		and saved_owner.game_data.level == VILLAGE_SCENE
		and saved_owner.game_data.quest_state.get(OPENING_QUEST_ID, {}).get("status", "") == "completed"
		and saved_player.experience == 3
		and saved_player.inventory.size() >= 2
		and saved_player.equipped == 0 and saved_player.equipped_weapon == null)
	var persisted_explore := _third_uncle_explore_state(saved_owner)
	check("normal Save persists creek discovery and private Explore memory beside opening state",
		_owner_has_discovery(saved_owner, "creek_stones")
		and persisted_explore.get("topics_seen", []).has("family")
		and not persisted_explore.get("private_memories", []).is_empty())
	var save_message := player_ui.get("_message") as Label
	check("normal Save result is shown by the live PlayerRpgUI",
		save_message != null and save_message.text.contains("已保存"))
	player_ui.call("close_page")
	check("writer leaves the gameplay tree unpaused before its real process exit", not get_tree().paused)
	_finish()


func _run_reader() -> void:
	var save_file_path := SaveFileManager.get_save_file_path()
	check("reader starts in a fresh process with the writer's isolated user profile save",
		FileAccess.file_exists(save_file_path))
	var persisted := SaveFileManager.load_save_file() as SaveFileManager
	check("reader deserializes a completed synthetic Han opening from the real Save button",
		persisted != null and persisted.game_data != null
		and persisted.game_data.level == VILLAGE_SCENE and persisted.player_data.has(1)
		and persisted.game_data.quest_state.get(OPENING_QUEST_ID, {}).get("status", "") == "completed"
		and persisted.nps_activations.get(OPENING_EVENT_ID, {}).get("status", "") == "committed"
		and NPSOutcomeLedger.new(persisted).committed_event_count(OPENING_EVENT_ID) == 1
		and _owner_has_discovery(persisted, "creek_stones")
		and _third_uncle_explore_state(persisted).get("topics_seen", []).has("family"))
	if persisted == null or persisted.game_data == null or not persisted.player_data.has(1):
		_finish()
		return

	var title := await _open_start_screen()
	check("reader instantiates the normal StartScreen scene", title != null)
	if title == null:
		_finish()
		return
	check("normal Continue control is visible and enabled for the writer's save",
		title.continue_button.visible and not title.continue_button.disabled)
	var continue_transition: Dictionary = await _invoke_title_callback(title, "_on_continue_button_up")
	var level := continue_transition.get("scene") as FRMWorldLevel
	check("normal Continue callback loads the saved Han village map",
		level != null and level.scene_file_path == VILLAGE_SCENE and level.map_id == VILLAGE_MAP_ID)
	if level == null:
		_finish()
		return

	var campaign_initialized := await _wait_for_campaign_initialization(level)
	var ready_predicate := func() -> bool:
		var live_player := Globals.get_player(1) as PlayerEntity
		return (
			level.get_node_or_null("FRMPlayerRpgUi") != null
			and live_player != null and live_player.is_inside_tree() and live_player.inventory != null
			and int(level.get("configured_player_id")) == live_player.get_instance_id()
		)
	var ready := await _wait_for(ready_predicate, WORLD_READY_TIMEOUT_MSEC)
	var player := Globals.get_player(1) as PlayerEntity
	var player_ui := level.get_node_or_null("FRMPlayerRpgUi") as CanvasLayer
	check("reader waits through campaign_world_initialized, player spawn, UI bridge, and deferred post-add setup",
		campaign_initialized and ready and player != null and player_ui != null)
	if not campaign_initialized or not ready or player == null or player_ui == null:
		_finish()
		return

	var campaign := level.get_node_or_null("FRMCampaignState") as FRMCampaignState
	var saved_campaign: Dictionary = persisted.nodes_data.get("/root/Level/FRMCampaignState", {})
	var saved_flags: Dictionary = saved_campaign.get("flags", {})
	check("Continue restores authoritative opening flags and chapter", campaign != null
		and campaign.chapter_id == "frm_opening"
		and campaign.has_flag("frm_gathered_firewood")
		and campaign.has_flag("frm_gathered_red_berries")
		and campaign.has_flag("frm_spoke_with_family")
		and campaign.has_flag("frm_third_uncle_visit")
		and saved_campaign.get("chapter_id", "") == "frm_opening"
		and bool(saved_flags.get("frm_gathered_firewood", false))
		and bool(saved_flags.get("frm_gathered_red_berries", false))
		and bool(saved_flags.get("frm_spoke_with_family", false))
		and bool(saved_flags.get("frm_third_uncle_visit", false)))
	check("Continue restores live Han with expected XP, both authored items, and no starter weapon",
		player.get_data().experience == 3
		and player.inventory.is_item_in_inventory("柴捆") >= 0
		and player.inventory.is_item_in_inventory("红果") >= 0
		and player.weapon == null and player.equipped == 0)
	check("Continue restores creek exploration and third-uncle private memory in the Host save",
		_owner_has_discovery(DataManager.get_file_data(), "creek_stones")
		and _third_uncle_explore_state(DataManager.get_file_data()).get("topics_seen", []).has("family"))
	var uncle_target: Dictionary = level._target_by_id("third_uncle")
	check("Continue restores the saved player beside the source-valid third uncle",
		not uncle_target.is_empty() and player.global_position.distance_to(level.to_global(uncle_target.position)) <= 48.0)
	var live_explore_hydrated := await _wait_for(func() -> bool:
		return _live_third_uncle_has_explored(level, "family"), STORY_TIMEOUT_MSEC)
	check("Continue hydrates the saved private Explore memory into the live nearby NPC session",
		live_explore_hydrated)
	check("Continue restores the committed opening quest and a single approved receipt",
		DataManager.get_file_data().game_data.quest_state.get(OPENING_QUEST_ID, {}).get("status", "") == "completed"
		and NPSOutcomeLedger.new(DataManager.get_file_data()).committed_event_count(OPENING_EVENT_ID) == 1)

	var quest_before: Dictionary = DataManager.get_file_data().game_data.quest_state.duplicate(true)
	var receipt_before: Dictionary = DataManager.get_file_data().nps_activations.get(OPENING_EVENT_ID, {}).duplicate(true)
	var xp_before: int = int(player.get_data().experience)
	var items_before := _inventory_snapshot(player.inventory.items)
	var save_bytes_before := FileAccess.get_file_as_bytes(save_file_path)
	var replay_button_available: bool = bool(player_ui.call("open_page", "story"))
	var replay_button := player_ui.find_child("ReplayDepartureButton", true, false) as Button
	check("normal journal offers the approved departure replay after Continue",
		replay_button_available and replay_button != null and not replay_button.disabled)
	if not replay_button_available or replay_button == null or replay_button.disabled:
		_finish()
		return
	var conductor := level.get_node_or_null("NPSConductor") as NPSConductor
	var resolutions: Array[Dictionary] = []
	var resolution_callable: Callable = func(result: Dictionary) -> void: resolutions.append(result.duplicate(true))
	if conductor != null:
		conductor.host_resolution.connect(resolution_callable)
	replay_button.pressed.emit()
	var replay_started := await _wait_for(func() -> bool:
		return conductor != null and conductor.active and conductor.event_id == OPENING_EVENT_ID,
		STORY_TIMEOUT_MSEC)
	check("real PlayerRpgUI replay button routes through the existing approved Host bridge",
		replay_started)
	check("approved replay mounts the authored departure presentation scene",
		replay_started and conductor.current != null
		and conductor.current.scene_file_path == _opening_scene_path())
	if replay_started:
		await get_tree().process_frame
		conductor.skip_all()
		await _confirm_opening_recaps(conductor)
	var replay_finished := await _wait_for(func() -> bool:
		return conductor != null and not conductor.active and not resolutions.is_empty(),
		STORY_TIMEOUT_MSEC)
	var replay_result: Dictionary = resolutions.back() if not resolutions.is_empty() else {}
	check("approved departure replay completes as read-only", replay_finished
		and replay_result.get("code", "") == "readonly_replay")

	var live_owner := DataManager.get_file_data() as SaveFileManager
	var persisted_after_replay := SaveFileManager.load_save_file() as SaveFileManager
	var save_bytes_after := FileAccess.get_file_as_bytes(save_file_path)
	check("read-only replay leaves live XP, items, quest, and Host receipt unchanged",
		player.get_data().experience == xp_before
		and _inventory_snapshot(player.inventory.items) == items_before
		and live_owner != null and live_owner.game_data != null and live_owner.game_data.quest_state == quest_before
		and live_owner.nps_activations.get(OPENING_EVENT_ID, {}) == receipt_before
		and NPSOutcomeLedger.new(live_owner).committed_event_count(OPENING_EVENT_ID) == 1)
	check("read-only replay leaves the independently reloaded durable quest, items, XP, and receipt unchanged",
		persisted_after_replay != null and persisted_after_replay.game_data != null
		and persisted_after_replay.game_data.quest_state == quest_before
		and persisted_after_replay.nps_activations.get(OPENING_EVENT_ID, {}) == receipt_before
		and persisted_after_replay.player_data.get(1) != null
		and persisted_after_replay.player_data[1].experience == xp_before
		and _inventory_snapshot(persisted_after_replay.player_data[1].inventory) == items_before
		and NPSOutcomeLedger.new(persisted_after_replay).committed_event_count(OPENING_EVENT_ID) == 1)
	check("read-only story replay does not rewrite a single byte of the durable save",
		save_bytes_after == save_bytes_before)
	_finish()


func _open_start_screen() -> StartScreen:
	var title_scene := load("res://scenes/menus/start_screen.tscn") as PackedScene
	if title_scene == null:
		return null
	var title := title_scene.instantiate() as StartScreen
	if title == null:
		return null
	get_tree().root.add_child(title)
	await get_tree().process_frame
	return title


func _invoke_title_callback(title: StartScreen, method: String) -> Dictionary:
	var scene_manager: Node = get_tree().root.get_node_or_null("SceneManager")
	if scene_manager == null:
		return {"scene": null, "timed_out": false}
	var loaded: Array[Node] = []
	var load_callable: Callable = func(scene: Node) -> void: loaded.append(scene)
	scene_manager.connect("load_complete", load_callable, CONNECT_ONE_SHOT)
	# Keep this fixture on its authored legacy village, including its historical
	# chores/Explore assertions. The new home has its own normal-entry runner.
	# Restore the presentation flag immediately so B1 Host-stage compatibility
	# can still be checked here without pretending this is the new home route.
	var had_trial := OS.has_environment("OPENING_ART_TRIAL")
	var trial_value := OS.get_environment("OPENING_ART_TRIAL")
	if method == "_on_new_game_button_up":
		OS.set_environment("OPENING_ART_TRIAL", "0")
	title.call(method)
	if had_trial:
		OS.set_environment("OPENING_ART_TRIAL", trial_value)
	else:
		OS.unset_environment("OPENING_ART_TRIAL")
	var completed := await _wait_for(func() -> bool: return not loaded.is_empty(), WORLD_READY_TIMEOUT_MSEC)
	return {"scene": loaded.back() if not loaded.is_empty() else null, "timed_out": not completed}


func _wait_for(predicate: Callable, timeout_msec: int) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_msec
	while Time.get_ticks_msec() < deadline:
		if bool(predicate.call()):
			return true
		await get_tree().process_frame
	return bool(predicate.call())


func _wait_for_campaign_initialization(level: FRMWorldLevel) -> bool:
	if bool(level.get("_campaign_world_initialized")):
		# FRMWorldLevel sets this flag immediately before emitting its signal in _ready;
		# SceneManager.load_complete arrives after that synchronous ready path.
		return true
	var emitted: Array[bool] = [false]
	var initialized_callable: Callable = func() -> void: emitted[0] = true
	level.connect("campaign_world_initialized", initialized_callable, CONNECT_ONE_SHOT)
	var initialized_predicate: Callable = func() -> bool:
		return emitted[0] or bool(level.get("_campaign_world_initialized"))
	return await _wait_for(initialized_predicate, WORLD_READY_TIMEOUT_MSEC)


func _interact(level: FRMWorldLevel, target_id: String) -> bool:
	if level == null:
		return false
	var target: Dictionary = level._target_by_id(target_id)
	if target.is_empty():
		return false
	var player := Globals.get_player(1) as PlayerEntity
	if player == null:
		return false
	player.global_position = level.to_global(target.position)
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	return level.interact_target(target_id)


func _complete_family_dialogue(level: FRMWorldLevel) -> bool:
	# The Host records this step only when Dialogue Manager ends the authored
	# conversation. Drive the actual balloon, including a choice and final line.
	var balloon_ready := await _wait_for(func() -> bool:
		var current: Node = level.get("_family_dialogue_balloon") as Node
		return is_instance_valid(current) and current.get("dialogue_line") != null,
		STORY_TIMEOUT_MSEC)
	if not balloon_ready:
		return false
	var balloon: Node = level.get("_family_dialogue_balloon") as Node
	var opening: DialogueLine = balloon.get("dialogue_line") as DialogueLine
	if opening == null or opening.responses.is_empty():
		return false
	var label := balloon.get_node_or_null("Balloon/Panel/Dialogue/VBoxContainer/DialogueLabel") as DialogueLabel
	if label != null and label.is_typing:
		label.skip_typing()
	balloon.call("_on_responses_menu_response_selected", opening.responses[0])
	var answer_ready := await _wait_for(func() -> bool:
		return (is_instance_valid(balloon) and balloon.get("dialogue_line") != null
			and (balloon.get("dialogue_line") as DialogueLine).id != opening.id),
		STORY_TIMEOUT_MSEC)
	if not answer_ready:
		return false
	if label != null and label.is_typing:
		label.skip_typing()
	var answer: DialogueLine = balloon.get("dialogue_line") as DialogueLine
	balloon.call("next", answer.next_id)
	return await _wait_for(func() -> bool:
		return level.campaign != null and level.campaign.has_flag("frm_spoke_with_family"),
		STORY_TIMEOUT_MSEC)


func _owner_has_discovery(owner: SaveFileManager, discovery_id: String) -> bool:
	if owner == null or owner.game_data == null:
		return false
	var by_map: Dictionary = owner.game_data.map_exploration_state.get("by_map", {})
	var discoveries: Array = by_map.get(VILLAGE_MAP_ID, [])
	return discoveries.has(discovery_id)


func _third_uncle_explore_state(owner: SaveFileManager) -> Dictionary:
	if owner == null or owner.game_data == null:
		return {}
	var npc_state: Dictionary = owner.game_data.npc_personal_state.get("frm_char_han_third_uncle", {})
	var explore: Variant = npc_state.get("frm_character_explore", {})
	return explore as Dictionary if explore is Dictionary else {}


func _discovery_setup_diagnostic(
	level: FRMWorldLevel,
	player: PlayerEntity,
	exploration: FRMExplorationMap,
	discovery_position: Vector2,
	uncle_position: Vector2
) -> Dictionary:
	var actor := level.get("_npc_presence_actor") as FRMNPCPresenceActor if level != null else null
	var profile: FRMCharacterProfile = actor.profile if actor != null else null
	var session: FRMCharacterInteraction = actor.get("interaction_session") as FRMCharacterInteraction if actor != null else null
	var session_profile: FRMCharacterProfile = session.current_profile if session != null else null
	var nearest: Dictionary = level._nearest_character_target() if level != null else {}
	var creek_target: Dictionary = level._target_by_id("ga_discovery_rural_village_creek_stones") if level != null else {}
	var creek_target_position: Vector2 = creek_target.get("position", discovery_position)
	var creek_global := level.to_global(discovery_position) if level != null else discovery_position
	var uncle_global := level.to_global(uncle_position) if level != null else uncle_position
	var player_global := player.global_position if player != null else Vector2.ZERO
	var actor_global := actor.global_position if actor != null else Vector2.ZERO
	var profile_reaction: Dictionary = profile.world_reaction_for(
		&"discovery", actor.map_id, actor.location_id, actor.source_chapter_number
	) if actor != null and profile != null else {}
	return {
		"player_global": player_global,
		"velocity": player.velocity if player != null else Vector2.ZERO,
		"creek_global": creek_global,
		"creek_target_position_used_by_host": creek_target_position,
		"creek_distance_used_by_host": player_global.distance_to(creek_target_position),
		"creek_radius": FRMWorldLevel.INTERACT_RANGE,
		"uncle_target_global": uncle_global,
		"uncle_target_distance": player_global.distance_to(uncle_global),
		"nearest_character_target": str(nearest.get("id", "")),
		"actor_global": actor_global,
		"actor_present": actor != null and actor.is_present(),
		"actor_distance": player_global.distance_to(actor_global) if actor != null else -1.0,
		"actor_radius": actor.interaction_radius if actor != null else -1.0,
		"actor_character": String(actor.character_id) if actor != null else "",
		"actor_map": String(actor.map_id) if actor != null else "",
		"actor_location": String(actor.location_id) if actor != null else "",
		"actor_profile_loaded": actor != null and actor.profile != null,
		"actor_last_error": int(actor.get("last_error")) if actor != null else -1,
		"actor_requested_world_topics": actor.get("_requested_world_topics") if actor != null else {},
		"private_topic_signal_connections": actor.get_signal_connection_list("private_topic_record_requested").size() if actor != null else 0,
		"session_profile_character": String(session_profile.character_id) if session_profile != null else "",
		"session_profile_matches_actor_profile": session_profile != null and session_profile == profile,
		"session_current_chapter": session.current_chapter if session != null else -1,
		"session_context_map": String(session.context_map_id) if session != null else "",
		"session_context_location": String(session.context_location_id) if session != null else "",
		"profile_explore_topics": profile.explore_topics if profile != null else PackedStringArray(),
		"profile_family_topic_available": profile.explore_topics.has("family") if profile != null else false,
		"profile_world_reactions": profile.world_reactions if profile != null else [],
		"profile_world_reaction_lookup": profile_reaction,
		"world_reaction_text": String(actor.get("_world_reaction_text")) if actor != null else "",
		"npc_personal_state": DataManager.get_file_data().game_data.npc_personal_state
			if DataManager.get_file_data() != null and DataManager.get_file_data().game_data != null else {},
		"discovery_pending": exploration.is_discovery_pending("creek_stones") if exploration != null else false,
	}


func _live_third_uncle_has_explored(level: FRMWorldLevel, topic_id: String) -> bool:
	if level == null:
		return false
	var actor: Node = level.get("_npc_presence_actor") as Node
	if actor == null:
		return false
	var session: Object = actor.get("interaction_session") as Object
	return (
		session != null and session.has_method("has_explored")
		and bool(session.call("has_explored", topic_id))
	)


func _inventory_snapshot(items: Array) -> Array[Dictionary]:
	var snapshot: Array[Dictionary] = []
	for value: Variant in items:
		if value is ContentItem:
			var content := value as ContentItem
			var item := content.item as DataItem
			snapshot.append({
				"resource_path": item.resource_path if item != null else "",
				"resource_name": item.resource_name if item != null else "",
				"quantity": content.quantity
			})
	return snapshot

func _opening_scene_path() -> String:
	return "res://scenes/nps/frm_opening_family.tscn" if OS.is_debug_build() and OS.get_environment("OPENING_ART_TRIAL") == "1" else OPENING_STORY_SCENE

func _confirm_opening_recaps(conductor: NPSConductor) -> void:
	if _opening_scene_path() == OPENING_STORY_SCENE:
		return
	await get_tree().process_frame
	var stage := conductor.current
	check("private family presentation requires initial recap", is_instance_valid(stage) and bool(stage.get("recap_pending")))
	if not is_instance_valid(stage) or not bool(stage.get("recap_pending")):
		return
	var advance := stage.get("next") as Button
	check("family recap has the actual enabled advance control", advance != null and not advance.disabled)
	if advance == null or advance.disabled:
		return
	advance.pressed.emit()
	await get_tree().process_frame
	check("initial recap reaches distinct later farewell", int(stage.get("beat")) == 7 and conductor.active)
	conductor.skip_all()
	check("farewell also requires its recap", bool(stage.get("recap_pending")))
	advance.pressed.emit()
	await get_tree().process_frame
func _capture_opening_frame(filename: String) -> void:
	var directory := OS.get_environment("OPENING_NORMAL_CAPTURE_DIR")
	if directory.is_empty():
		return
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(directory)
	check("normal game viewport captured", get_viewport().get_texture().get_image().save_png(directory.path_join(filename)) == OK)
