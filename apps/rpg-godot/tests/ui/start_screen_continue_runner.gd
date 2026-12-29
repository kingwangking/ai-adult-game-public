extends Node
## Validates that the normal title menu offers Continue only for a readable save target.

const AUDIO_EXIT_QUIESCENCE = preload("res://tests/support/audio_exit_quiescence.gd")

var passed := 0
var failed: Array[String] = []
var result_marker := "W2_START_SCREEN_RESULT"
const PROCESS_SAVE_PATH := "user://g08-w2-process-continue.tres"
const W3_LEGACY_SAVE_PATH := "user://g08-w3-practice-legacy.tres"
const PRACTICE_PROCESS_SAVE_PATH := "user://frm-u4-practice-recovery-process.tres"
const PRACTICE_PROCESS_WITNESS_PATH := "user://frm-u4-practice-recovery-process.json"

func _b01_title_trial_enabled() -> bool:
	return OS.get_environment("FRM_B01_TITLE_V03R2_TRIAL") == "1" \
		or (OS.is_debug_build() and OS.get_environment("OPENING_ART_TRIAL") == "1")


func _inventory_signature(inventory: Array) -> Array:
	var signature: Array = []
	for entry in inventory:
		if entry == null:
			signature.append(null)
		else:
			var item: DataItem = entry.item
			signature.append({"quantity": entry.quantity, "item_present": item != null,
				"item_path": item.resource_path if item != null else "",
				"item_name": item.resource_name if item != null else "",
				"description": item.description if item != null else "",
				"health_restore": item.health_restore if item != null else 0,
				"hidden": item.hide_from_inventory if item != null else false})
	return signature

func check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("W2_START_SCREEN_PASS ", label)
	else:
		failed.append(label)
		push_error("W2_START_SCREEN_FAIL " + label)

func _ready() -> void:
	var mode := "menu-invalid"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("mode="):
			mode = argument.trim_prefix("mode=")
	call_deferred("_run_mode", mode)


func _run_mode(mode: String) -> void:
	match mode:
		"process-write":
			await _run_process_write()
		"process-continue":
			await _run_process_continue()
		"practice-process-continue":
			result_marker = "FRM_U4_PRACTICE_PROCESS_CONTINUE_RESULT"
			await _run_practice_process_continue()
		"w3-legacy-write":
			result_marker = "W3_SAVE_COMPAT_RESULT"
			_run_w3_legacy_write()
		"w3-legacy-continue":
			result_marker = "W3_SAVE_COMPAT_RESULT"
			_run_w3_legacy_continue()
		"new-game-confirmation":
			await _run_new_game_confirmation()
		"saved-state-recovery":
			await _run_saved_state_recovery()
		_:
			await _run_menu_invalid_saves()


func _run_w3_legacy_write() -> void:
	SaveFileManager.test_save_file_path = W3_LEGACY_SAVE_PATH
	var owner := SaveFileManager.new()
	owner.game_data = DataGame.new()
	owner.game_data.level = "res://scenes/levels/frm_han_village.tscn"
	owner.game_data.set_practice_loadout_id(&"impact_drill")
	check("legacy migration fixture writes through the native save serializer", owner.write_save_file() == OK)
	var path := SaveFileManager.get_save_file_path()
	var source := FileAccess.get_file_as_string(path)
	var field_line := "practice_loadout_id = \"impact_drill\""
	check("fixture contains a durable W3 practice field before migration", source.contains(field_line))
	if source.contains(field_line):
		var migrated_text := source.replace(field_line + "\n", "")
		var output := FileAccess.open(path, FileAccess.WRITE)
		check("old-save fixture removes only the additive W3 field", output != null and migrated_text.length() < source.length())
		if output != null:
			output.store_string(migrated_text)
			output.close()
			check("old-save fixture remains a readable file for a fresh process", FileAccess.file_exists(path) and FileAccess.get_file_as_string(path).find(field_line) == -1)
	_finish()


func _run_w3_legacy_continue() -> void:
	SaveFileManager.test_save_file_path = W3_LEGACY_SAVE_PATH
	var persisted := SaveFileManager.load_save_file() as SaveFileManager
	check("a pre-W3 DataGame without the additive field defaults to empty", persisted != null
		and persisted.game_data != null and persisted.game_data.get_valid_practice_loadout_id().is_empty()
		and persisted.game_data.practice_loadout_id.is_empty())
	_finish()


func _run_saved_state_recovery() -> void:
	result_marker = "SAVE_NODE_RECOVERY_RESULT"
	const SAVE_PATH := "user://g08-parallel-save-recovery.tres"
	SaveFileManager.test_save_file_path = SAVE_PATH
	_remove_save(SAVE_PATH)
	var manager: Node = get_tree().root.get_node_or_null("DataManager")
	var chest_scene := load("res://scenes/props/chest.tscn") as PackedScene
	var player_scene := load("res://entities/player/player.tscn") as PackedScene
	check("saved-state fixture loads the production chest and player scenes", manager != null and chest_scene != null and player_scene != null)
	if manager == null or chest_scene == null or player_scene == null:
		_finish()
		return
	var chest_names: Array[String] = ["ChestIndex", "ChestType", "ChestNull"]
	var chests: Array[Node2D] = []
	var machines: Array[StateMachine] = []
	for chest_name in chest_names:
		var chest := chest_scene.instantiate() as Node2D
		chest.name = chest_name
		chest.position = Vector2(chests.size() * 400, 0)
		add_child(chest)
		chests.append(chest)
		machines.append(chest.get_node("StateMachine") as StateMachine)
	var player := player_scene.instantiate() as PlayerEntity
	player.name = "RecoveryPlayer"
	add_child(player)
	for _frame in range(30):
		if _all_recovery_machines_initialized(machines):
			break
		await get_tree().process_frame
	check("saved-state fixture initializes production chest and player state machines",
		_all_recovery_machines_initialized(machines)
		and player != null and player.inventory != null)
	if not _all_recovery_machines_initialized(machines) or player == null or player.inventory == null:
		for chest in chests:
			chest.queue_free()
		if player != null:
			player.queue_free()
		await get_tree().process_frame
		_finish()
		return
	player.facing = Vector2.UP
	player.inventory.items.clear()
	_attach_recovery_reward(chests[0])
	var control_idle := machines[0].get_node("idle") as StateInteract
	var control_ready_deadline := Time.get_ticks_msec() + 3000
	while control_idle.interacting and Time.get_ticks_msec() < control_ready_deadline:
		await get_tree().process_frame
	Input.action_press("interact")
	control_idle.entity = player
	check("control input passes the production chest interaction gate", control_idle.call("_can_interact"))
	control_idle.entity = null
	control_idle.call("_set_entity", player)
	var control_deadline := Time.get_ticks_msec() + 3000
	while (player.inventory.is_item_in_inventory("recovery_probe_reward") < 0 or machines[0].current_state.name != "opened") and Time.get_ticks_msec() < control_deadline:
		await get_tree().process_frame
	Input.action_release("interact")
	check("production chest interaction control reaches its authored reward", player.inventory.is_item_in_inventory("recovery_probe_reward") >= 0
		and machines[0].current_state.name == "opened")
	player.inventory.items.clear()
	chests[0].queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	var reset_chest := chest_scene.instantiate() as Node2D
	reset_chest.name = chest_names[0]
	reset_chest.position = Vector2.ZERO
	add_child(reset_chest)
	chests[0] = reset_chest
	machines[0] = reset_chest.get_node("StateMachine") as StateMachine
	for _frame in range(30):
		if machines[0].initialized:
			break
		await get_tree().process_frame
	check("recovery fixture resets the control chest before injecting malformed bytes",
		machines[0].initialized and machines[0].current_state.name == "idle")
	var machine_paths: Array[String] = []
	for machine in machines:
		machine_paths.append(String(machine.get_path()))
	var save_owner := SaveFileManager.new()
	save_owner.game_data = DataGame.new()
	save_owner.game_data.level = "res://scenes/levels/frm_han_village.tscn"
	var bad_index := DataState.new()
	bad_index.state_index = machines[0].get_child_count()
	save_owner.nodes_data[machine_paths[0]] = bad_index
	save_owner.nodes_data[machine_paths[1]] = "not a DataState"
	save_owner.nodes_data[machine_paths[2]] = null
	check("out-of-range state index fixture writes through the real save serializer", save_owner.write_save_file() == OK)
	var malformed_bytes := FileAccess.get_file_as_bytes(SAVE_PATH)
	manager.call("load_file_data")
	manager.call("load_level_data")
	check("out-of-range, wrong-type, and explicit-null states fail closed", _all_recovery_machines_quarantined(machines))
	check("rejecting malformed state preserves the durable save bytes immediately", FileAccess.get_file_as_bytes(SAVE_PATH) == malformed_bytes)
	_attach_recovery_reward(chests[0])
	var malformed_idle := machines[0].get_node("idle") as StateInteract
	var malformed_ready_deadline := Time.get_ticks_msec() + 3000
	while malformed_idle.interacting and Time.get_ticks_msec() < malformed_ready_deadline:
		await get_tree().process_frame
	Input.action_press("interact")
	malformed_idle.call("_set_entity", player)
	var malformed_interaction_deadline := Time.get_ticks_msec() + 3000
	while not machines[0].disabled and machines[0].current_state.name != "opened" and Time.get_ticks_msec() < malformed_interaction_deadline:
		await get_tree().process_frame
	Input.action_release("interact")
	check("normal chest interaction cannot grant a reward from a rejected save", player.inventory.is_item_in_inventory("recovery_probe_reward") == -1)
	check("rejected chest remains unable to enter its reward state", machines[0].current_state.name == "idle" and not machines[0].current_state.active)
	check("saving does not replace malformed node entries with default chest state", manager.call("save_game") == OK)
	var persisted := SaveFileManager.load_save_file() as SaveFileManager
	var persisted_index: Variant = persisted.nodes_data.get(machine_paths[0]) if persisted != null else null
	check("out-of-range entry remains durable after Save", persisted != null and persisted.nodes_data.has(machine_paths[0])
		and persisted_index is DataState and persisted_index.state_index == bad_index.state_index)
	var persisted_wrong_type: Variant = persisted.nodes_data.get(machine_paths[1]) if persisted != null else null
	check("wrong-type and explicit-null entries remain durable after Save", persisted != null
		and typeof(persisted_wrong_type) == TYPE_STRING and persisted_wrong_type == "not a DataState"
		and persisted.nodes_data.has(machine_paths[2]) and persisted.nodes_data[machine_paths[2]] == null)
	for chest in chests:
		chest.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	chests.clear()
	machines.clear()
	for chest_name in chest_names:
		var chest := chest_scene.instantiate() as Node2D
		chest.name = chest_name
		chest.position = Vector2(chests.size() * 400, 0)
		add_child(chest)
		chests.append(chest)
		machines.append(chest.get_node("StateMachine") as StateMachine)
	manager.call("load_file_data")
	for _frame in range(30):
		if _all_recovery_machines_initialized(machines):
			break
		await get_tree().process_frame
	manager.call("load_level_data")
	check("same-process Continue re-quarantines all malformed saved state", _all_recovery_machines_quarantined(machines))
	_attach_recovery_reward(chests[0])
	var continue_idle := machines[0].get_node("idle") as StateInteract
	var continue_ready_deadline := Time.get_ticks_msec() + 3000
	while continue_idle.interacting and Time.get_ticks_msec() < continue_ready_deadline:
		await get_tree().process_frame
	Input.action_press("interact")
	continue_idle.call("_set_entity", player)
	var continue_interaction_deadline := Time.get_ticks_msec() + 3000
	while not machines[0].disabled and machines[0].current_state.name != "opened" and Time.get_ticks_msec() < continue_interaction_deadline:
		await get_tree().process_frame
	Input.action_release("interact")
	check("normal chest interaction remains blocked after Save→Continue", player.inventory.is_item_in_inventory("recovery_probe_reward") == -1)
	check("second Save→Continue cycle preserves the same malformed payloads", manager.call("save_game") == OK)
	persisted = SaveFileManager.load_save_file() as SaveFileManager
	var final_index: Variant = persisted.nodes_data.get(machine_paths[0]) if persisted != null else null
	var final_wrong_type: Variant = persisted.nodes_data.get(machine_paths[1]) if persisted != null else null
	check("malformed node entries remain quarantined across repeated saves", persisted != null
		and final_index is DataState and final_index.state_index == bad_index.state_index
		and typeof(final_wrong_type) == TYPE_STRING and final_wrong_type == "not a DataState"
		and persisted.nodes_data.has(machine_paths[2]) and persisted.nodes_data[machine_paths[2]] == null)
	Input.action_release("interact")
	for chest in chests:
		chest.queue_free()
	player.queue_free()
	await get_tree().process_frame
	persisted = null
	save_owner = null
	manager.call("reset_file_data")
	_remove_save(SAVE_PATH)
	SaveFileManager.test_save_file_path = ""
	_finish()


func _attach_recovery_reward(chest: Node2D) -> void:
	var reward := DataItem.new()
	reward.resource_name = "recovery_probe_reward"
	var reward_content := ContentItem.new()
	reward_content.item = reward
	reward_content.quantity = 1
	var chest_contents: Array[ContentItem] = [reward_content]
	(chest as Sprite2D).contents = chest_contents


func _all_recovery_machines_initialized(machines: Array[StateMachine]) -> bool:
	for machine in machines:
		if machine == null or not machine.initialized or machine.current_state == null:
			return false
	return true


func _all_recovery_machines_quarantined(machines: Array[StateMachine]) -> bool:
	for machine in machines:
		if not machine.disabled or machine.current_state == null or machine.current_state.active or not machine.states.is_empty():
			return false
	return true


func _run_process_write() -> void:
	SaveFileManager.test_save_file_path = PROCESS_SAVE_PATH
	_remove_save(SaveFileManager.get_save_file_path())
	var owner := SaveFileManager.new()
	owner.game_data = DataGame.new()
	owner.game_data.level = "res://scenes/levels/frm_han_village.tscn"
	owner.game_data.map_exploration_state = {"frm_map_rural_village": {"discovered": ["well-path"], "version": 1}}
	owner.game_data.npc_personal_state = {
		"lin-tinglan": {"last_topic": "village", "trust": 2},
		"frm_char_han_third_uncle": {"frm_character_explore": {
			"schema_version": 1, "interaction_count": 1, "topics_seen": ["family"],
			"private_memories": ["family"], "topic_first_seen_at": {"family": 1}, "last_topic_id": "family"
		}}
	}
	owner.game_data.practice_loadout_id = "impact_drill"
	var campaign := FRMCampaignState.new()
	campaign.set_chapter("u4_frm_gc_caixia_conflict")
	campaign.set_flag("frm_elder_treatment_started")
	campaign.set_flag("frm_li_chang_treatment_completed")
	campaign.set_flag("frm_wind_art_training_completed")
	campaign.set_flag("frm_wind_art_unlocked")
	campaign.set_flag("frm_luo_yan_step_unlocked")
	campaign.set_flag("frm_fireball_unlocked")
	campaign.set_protagonist_age_range(18, 18)
	campaign.set_changchun_gong_layer(8)
	owner.nodes_data["/root/Level/FRMCampaignState"] = campaign.get_data()
	campaign.free()
	var player := DataPlayer.new()
	player.position = Vector2(321.0, 234.0)
	player.facing = Vector2.RIGHT
	player.hp = 7
	player.max_hp = 10
	player.experience = 42
	player.mana = 31.5
	player.stamina = 26.0
	player.equipped = 1
	player.equipped_weapon = load("res://items/weapons/sword_1.tres") as DataWeapon
	owner.player_data[1] = player
	var ledger := NPSOutcomeLedger.new(owner)
	var treatment := NPSApprovedEventCatalog.get_definition("frm_event_li_chang_treatment")
	var training := NPSApprovedEventCatalog.get_definition("frm_event_wind_art_training")
	var treatment_started: Dictionary = ledger.begin_activation(
		str(treatment["event_id"]), str(treatment["event_id"]), str(treatment["skip_policy"]),
		treatment["allowed_effects"], treatment["mandatory"], treatment["business_plan"])
	var treatment_settled: Dictionary = ledger.resolve_activation(str(treatment["event_id"]), "skip")
	var training_started: Dictionary = ledger.begin_activation(
		str(training["event_id"]), str(training["event_id"]), str(training["skip_policy"]),
		training["allowed_effects"], training["mandatory"], training["business_plan"])
	var training_settled: Dictionary = ledger.resolve_activation(str(training["event_id"]), "skip")
	var departure := NPSApprovedEventCatalog.get_definition("frm_event_departure_from_home")
	var started: Dictionary = ledger.begin_activation(
		"g08-w2-process-departure", str(departure["event_id"]), str(departure["skip_policy"]),
		departure["allowed_effects"], departure["mandatory"], departure["business_plan"])
	var settled: Dictionary = ledger.resolve_activation("g08-w2-process-departure", "skip")
	var ferry := NPSApprovedEventCatalog.get_definition("mist_ferry_entrance")
	var ferry_activation := "g08-w2-process-mist-ferry"
	var ferry_started := ledger.begin_activation(
		ferry_activation, str(ferry["event_id"]), str(ferry["skip_policy"]),
		ferry["allowed_effects"], ferry["mandatory"], ferry["business_plan"])
	var ferry_inspected := ledger.commit_checkpoint(ferry_activation, "inspect_seal",
		ferry_activation + ":inspect_seal", "inspect", "朱印文字")
	var ferry_response := ledger.commit_checkpoint(ferry_activation, "personal_reply",
		ferry_activation + ":personal_reply", "personal_response", "ask")
	var ferry_settled := ledger.resolve_activation(ferry_activation, "complete")
	check("process fixture commits Host treatment and training receipts before saving growth",
		treatment_started.get("code") == "created" and treatment_settled.get("code") == "committed"
		and training_started.get("code") == "created" and training_settled.get("code") == "committed")
	check("process fixture settles one authored Host receipt", started.get("code") == "created" and settled.get("code") == "committed")
	check("process fixture commits one completed quest and its approved reward", ferry_started.get("code") == "created"
		and ferry_inspected.get("code") == "applied" and ferry_response.get("code") == "applied"
		and ferry_settled.get("code") == "committed" and owner.game_data.quest_state.get("mist_ferry_intro", {}).get("status") == "completed"
		and owner.player_data[1].experience == 67 and owner.player_data[1].inventory.size() == 1
		and owner.player_data[1].inventory[0].quantity == 1)
	check("process fixture writes save after native gameplay state is populated", owner.write_save_file() == OK)
	check("process fixture file exists for a fresh OS process", FileAccess.file_exists(SaveFileManager.get_save_file_path()))
	_finish()


func _run_process_continue() -> void:
	SaveFileManager.test_save_file_path = PROCESS_SAVE_PATH
	var persisted := SaveFileManager.load_save_file() as SaveFileManager
	check("new process reads the durable save and player equipment", persisted != null
		and persisted.game_data != null and persisted.player_data.has(1)
		and persisted.player_data[1].hp == 7 and persisted.player_data[1].experience == 67
		and persisted.player_data[1].equipped == 1 and persisted.player_data[1].equipped_weapon is DataWeapon
		and is_equal_approx(persisted.player_data[1].mana, 31.5)
		and is_equal_approx(persisted.player_data[1].stamina, 26.0))
	var persisted_ledger := NPSOutcomeLedger.new(persisted) if persisted != null else null
	check("fresh process retains one completed quest and one matching committed Host receipt", persisted != null
		and persisted.game_data.quest_state.get("mist_ferry_intro", {}).get("status") == "completed"
		and persisted.game_data.quest_state.get("mist_ferry_intro", {}).get("activation_id") == "g08-w2-process-mist-ferry"
		and persisted_ledger != null and persisted_ledger.committed_event_count("g08-w2-process-mist-ferry") == 1
		and persisted.player_data[1].inventory.size() == 1 and persisted.player_data[1].inventory[0].quantity == 1)
	check("new process restores the saved player world position and facing", persisted != null
		and persisted.player_data.has(1)
		and persisted.player_data[1].position == Vector2(321.0, 234.0)
		and persisted.player_data[1].facing == Vector2.RIGHT)
	check("new process reads exploration and private NPC memory", persisted != null
		and persisted.game_data.map_exploration_state.get("frm_map_rural_village", {}).get("discovered", []) == ["well-path"]
		and persisted.game_data.npc_personal_state.get("lin-tinglan", {}).get("trust", 0) == 2)
	check("W3 non-Canon practice preference survives a separate OS process", persisted != null
		and persisted.game_data != null
		and persisted.game_data.get_valid_practice_loadout_id() == &"impact_drill")
	check("W3 approved private NPC Explore memory survives a separate OS process", persisted != null
		and persisted.game_data != null
		and persisted.game_data.npc_personal_state.get("frm_char_han_third_uncle", {}).get("frm_character_explore", {}).get("topics_seen", []).has("family"))
	if persisted == null:
		_finish()
		return
	var saved_effects: Dictionary = persisted.game_data.quest_state.duplicate(true)
	var xp_before: int = persisted.player_data[1].experience
	var inventory_before: Array = _inventory_signature(persisted.player_data[1].inventory)

	var title_scene := load("res://scenes/menus/start_screen.tscn") as PackedScene
	var title := title_scene.instantiate() if title_scene != null else null
	check("normal title scene opens in the fresh process", title != null)
	if title == null:
		_finish()
		return
	get_tree().root.add_child(title)
	await get_tree().process_frame
	check("normal Continue control recognizes the persisted save", title.continue_button.visible
		and not title.continue_button.disabled)
	var scene_manager: Node = get_tree().root.get_node("SceneManager")
	var transition := {"scene": null}
	scene_manager.load_complete.connect(func(scene: Node) -> void: transition["scene"] = scene, CONNECT_ONE_SHOT)
	title.call("_on_continue_button_up")
	var deadline := Time.get_ticks_msec() + 15000
	while transition["scene"] == null and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	check("normal Continue callback opens the saved map", transition["scene"] != null
		and transition["scene"].scene_file_path == "res://scenes/levels/frm_han_village.tscn")
	var data_manager: Node = get_tree().root.get_node("DataManager")
	var continued_file: SaveFileManager = data_manager.call("get_file_data") as SaveFileManager
	check("Continue keeps saved player resources and settled progression", continued_file != null
		and continued_file.player_data[1].experience == 67
		and continued_file.game_data.quest_state.get("frm.story.departure.completed", {}).get("status") == "completed")
	if transition["scene"] == null:
		_finish()
		return
	var continued_scene: Node = transition["scene"]
	var continued_player: PlayerEntity
	for candidate in continued_scene.get_children():
		continued_player = _find_player(candidate)
		if continued_player != null:
			break
	check("normal Continue places the live player at the persisted location and facing",
		continued_player != null
		and continued_player.global_position == Vector2(321.0, 234.0)
		and continued_player.facing == Vector2.RIGHT)
	var restored_health: HealthController = continued_player.health_controller if continued_player != null else null
	var restored_bar: HpBar = restored_health.hp_bar if restored_health != null else null
	check("Continue synchronizes native HP bar capacity and fill with saved health",
		restored_bar != null and restored_health.max_hp == 10 and restored_health.hp == 7
		and restored_bar.max_value == 10 and restored_bar.value == 7
		and is_equal_approx(restored_bar.texture_under.size.x, restored_bar.gap * 10)
		and is_equal_approx(restored_bar.texture_progress.size.x, restored_bar.gap * 7))
	check("normal Continue preserves the saved depleted mana and stamina instead of resetting to full",
		continued_player != null
		and continued_player.mana < continued_player.max_mana - 1.0
		and continued_player.stamina < continued_player.max_stamina - 1.0)
	check("normal Continue restores the persisted equipped weapon and its power",
		continued_player != null
		and continued_file != null and continued_file.player_data.has(1)
		and continued_player.weapon is DataWeapon
		and continued_player.weapon.power == continued_file.player_data[1].equipped_weapon.power)
	var continued_campaign := continued_scene.get_node_or_null("FRMCampaignState") as FRMCampaignState
	check("separate-process Continue restores the Host-backed age, eighth layer and three unlocked techniques",
		continued_campaign != null
		and continued_campaign.protagonist_age_min == 18 and continued_campaign.protagonist_age_max == 18
		and continued_campaign.changchun_gong_layer == 8
		and continued_campaign.has_flag("frm_wind_art_training_completed")
		and continued_campaign.has_flag("frm_wind_art_unlocked")
		and continued_campaign.has_flag("frm_luo_yan_step_unlocked")
		and continued_campaign.has_flag("frm_fireball_unlocked"))
	var growth_ui := continued_scene.get_node_or_null("FRMPlayerRpgUi")
	var growth_page_opened := growth_ui != null and bool(growth_ui.call("open_page", "growth"))
	if growth_ui != null:
		growth_ui.call("refresh")
		await get_tree().process_frame
	var stage_summary := growth_ui.find_child("CultivationStageSummary", true, false) as Label if growth_ui != null else null
	var technique_summary := growth_ui.find_child("TechniqueSummary", true, false) as Label if growth_ui != null else null
	check("normal Continue status page reflects saved age, layer and all three unlocked abilities",
		growth_page_opened and stage_summary != null
		and stage_summary.text.contains("年龄 18") and stage_summary.text.contains("第8层")
		and technique_summary != null and technique_summary.text.contains("御风诀：已学会")
		and technique_summary.text.contains("罗烟步：已学会") and technique_summary.text.contains("火弹：已学会"))
	var growth_summary := growth_ui.find_child("GrowthSummary", true, false) as Label if growth_ui != null else null
	check("normal Continue status page shows the saved experience and equipped weapon power",
		continued_player != null and continued_player.weapon is DataWeapon
		and growth_summary != null and growth_summary.text.contains("累计经验\n67")
		and growth_summary.text.contains("攻击力：%d" % continued_player.weapon.power))
	var quest_ui_opened := growth_ui != null and bool(growth_ui.call("open_page", "quests"))
	var completed_filter := growth_ui.find_child("QuestStatusFilter", true, false) as OptionButton if growth_ui != null else null
	if completed_filter != null:
		completed_filter.select(2)
		growth_ui.call("_on_quest_filter_changed", 2)
	var completed_rows := growth_ui.find_child("QuestRows", true, false) as ItemList if growth_ui != null else null
	var completed_title := growth_ui.find_child("QuestTitle", true, false) as Label if growth_ui != null else null
	var completed_status := growth_ui.find_child("QuestStatus", true, false) as Label if growth_ui != null else null
	if completed_rows != null and completed_rows.item_count == 1:
		completed_rows.select(0)
		growth_ui.call("_on_quest_item_selected", 0)
	check("Continue journal shows the saved completed mist-ferry quest exactly once", quest_ui_opened
		and completed_filter != null and completed_rows != null and completed_rows.item_count == 1
		and completed_rows.get_item_text(0).contains("雾津初遇") and completed_rows.get_item_text(0).contains("已完成")
		and completed_title != null and completed_title.text == "雾津初遇"
		and completed_status != null and completed_status.text == "状态  已完成")
	var conductor := continued_scene.get_node_or_null("NPSConductor") as NPSConductor
	var departure_scene := load("res://scenes/nps/frm_departure_from_home.tscn") as PackedScene
	check("continued map provides its existing NPS conductor and authored departure Stage", conductor != null and departure_scene != null)
	if conductor == null or departure_scene == null:
		continued_scene.queue_free()
		_finish()
		return
	var replay_resolutions: Array[Dictionary] = []
	conductor.host_resolution.connect(func(result: Dictionary) -> void: replay_resolutions.append(result.duplicate(true)))
	var save_path := SaveFileManager.get_save_file_path()
	var save_bytes_before_replay := _record_save_bytes("before_departure_replay", save_path)
	var replay_stages: Array[PackedScene] = [departure_scene]
	check("normal Continue can replay the settled departure through NPSConductor",
		conductor.replay_host_presentation("g08-w2-process-departure", replay_stages))
	await get_tree().process_frame
	conductor.skip_all()
	var replay_deadline := Time.get_ticks_msec() + 15000
	while conductor.active and Time.get_ticks_msec() < replay_deadline:
		await get_tree().process_frame
	var replay_result: Dictionary = replay_resolutions.back() if not replay_resolutions.is_empty() else {}
	check("replayed Stage completes with an explicit read-only Host receipt", not conductor.active
		and replay_result.get("code") == "readonly_replay")
	var save_bytes_after_departure_replay := _record_save_bytes("after_departure_replay", save_path)
	var post_replay := SaveFileManager.load_save_file() as SaveFileManager
	var post_replay_ledger := NPSOutcomeLedger.new(post_replay) if post_replay != null else null
	check("post-Continue Stage replay preserves the one committed receipt without duplicating rewards",
		post_replay != null and post_replay_ledger.committed_event_count("g08-w2-process-departure") == 1
		and post_replay_ledger.committed_event_count("g08-w2-process-mist-ferry") == 1
		and post_replay.game_data.quest_state.get("mist_ferry_intro", {}).get("status") == "completed"
		and post_replay.player_data[1].experience == xp_before
		and _inventory_signature(post_replay.player_data[1].inventory) == inventory_before
		and post_replay.game_data.quest_state == saved_effects)
	check("read-only Stage replay does not rewrite the durable save file",
		save_bytes_after_departure_replay == save_bytes_before_replay)
	var ferry_replay_stages: Array[PackedScene] = [
		load("res://scenes/nps/letter_stage.tscn") as PackedScene,
		load("res://scenes/nps/music_stage.tscn") as PackedScene,
		load("res://scenes/nps/comic_stage.tscn") as PackedScene,
		load("res://scenes/nps/motion_stage.tscn") as PackedScene,
		load("res://scenes/nps/choice_stage.tscn") as PackedScene
	]
	var ferry_replay_resolutions: Array[Dictionary] = []
	conductor.host_resolution.connect(func(result: Dictionary) -> void: ferry_replay_resolutions.append(result.duplicate(true)))
	var ferry_replay_started := conductor.replay_host_presentation("g08-w2-process-mist-ferry", ferry_replay_stages)
	if ferry_replay_started:
		await get_tree().process_frame
		conductor.skip_all()
	var ferry_replay_deadline := Time.get_ticks_msec() + 15000
	while conductor.active and Time.get_ticks_msec() < ferry_replay_deadline:
		await get_tree().process_frame
	var ferry_replay_result: Dictionary = ferry_replay_resolutions.back() if not ferry_replay_resolutions.is_empty() else {}
	var save_bytes_after_ferry_replay := _record_save_bytes("after_ferry_replay", save_path)
	var after_ferry_replay := SaveFileManager.load_save_file() as SaveFileManager
	var after_ferry_ledger := NPSOutcomeLedger.new(after_ferry_replay) if after_ferry_replay != null else null
	check("completed rewarded quest replays through the normal NPS path as read-only", ferry_replay_started
		and not conductor.active and ferry_replay_result.get("code") == "readonly_replay"
		and after_ferry_ledger != null and after_ferry_ledger.committed_event_count("g08-w2-process-mist-ferry") == 1
		and after_ferry_replay.player_data[1].experience == xp_before
		and _inventory_signature(after_ferry_replay.player_data[1].inventory) == inventory_before
		and after_ferry_replay.game_data.quest_state == saved_effects
		and save_bytes_after_ferry_replay == save_bytes_before_replay)
	continued_scene.queue_free()
	await get_tree().process_frame
	_remove_save(SaveFileManager.get_save_file_path())
	_finish()


func _run_practice_process_continue() -> void:
	SaveFileManager.test_save_file_path = PRACTICE_PROCESS_SAVE_PATH
	var witness: Dictionary = {}
	if FileAccess.file_exists(PRACTICE_PROCESS_WITNESS_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PRACTICE_PROCESS_WITNESS_PATH))
		if parsed is Dictionary:
			witness = parsed
	var persisted := SaveFileManager.load_save_file() as SaveFileManager
	var saved_player: DataPlayer
	if persisted != null:
		saved_player = persisted.player_data.get(1) as DataPlayer
	var witness_is_real_recovery: bool = witness.get("version") == 1 \
		and witness.get("source") == "live_player_after_host_practice_recovery" \
		and bool(witness.get("host_round_ended", false)) and int(witness.get("ended_round_count", 0)) > 0 \
		and int(witness.get("retry_ack_count", 0)) > 0 and bool(witness.get("session_clean", false)) \
		and bool(witness.get("resource_baseline_cleared", false)) \
		and bool(witness.get("recovered_entry_resources", false))
	check("separate process receives the actual-recovery witness from the gameplay writer", witness_is_real_recovery)
	var expected_weapon_path := str(witness.get("weapon_path", ""))
	var expected_weapon_present := bool(witness.get("weapon_present", false))
	var saved_weapon_matches := saved_player != null \
		and saved_weapon_matches_witness(saved_player.equipped_weapon, expected_weapon_present, expected_weapon_path)
	check("fresh process reads native saved resources, equipment, and selected practice preference",
		persisted != null and persisted.game_data != null and saved_player != null
		and persisted.game_data.level == str(witness.get("save_level", ""))
		and saved_player.hp == int(witness.get("hp", -1))
		and saved_player.max_hp == int(witness.get("max_hp", -1))
		and is_equal_approx(saved_player.mana, float(witness.get("mana", -1.0)))
		and is_equal_approx(saved_player.max_mana, float(witness.get("max_mana", -1.0)))
		and is_equal_approx(saved_player.stamina, float(witness.get("stamina", -1.0)))
		and is_equal_approx(saved_player.max_stamina, float(witness.get("max_stamina", -1.0)))
		and saved_player.equipped == int(witness.get("equipped", -1))
		and persisted.game_data.get_valid_practice_loadout_id() == StringName(str(witness.get("practice_loadout_id", "")))
		and saved_weapon_matches
		and (saved_player.equipped_weapon == null or saved_player.equipped_weapon.power == int(witness.get("weapon_power", -1))))
	if persisted == null or persisted.game_data == null or saved_player == null or not witness_is_real_recovery:
		_finish()
		return
	var title_scene := load("res://scenes/menus/start_screen.tscn") as PackedScene
	var title := title_scene.instantiate() if title_scene != null else null
	check("normal title scene is available in the second OS process", title != null)
	if title == null:
		_finish()
		return
	get_tree().root.add_child(title)
	await get_tree().process_frame
	check("normal title Continue is enabled for the actual recovered save",
		title.continue_button.visible and not title.continue_button.disabled)
	var scene_manager: Node = get_tree().root.get_node("SceneManager")
	var transition := {"scene": null}
	var incoming := {"map": null, "world_initialized": false}
	scene_manager.scene_added.connect(func(scene: Node, _loading_screen: Node) -> void:
		var map := scene as FRMWorldLevel
		if map == null:
			return
		incoming["map"] = map
		# Freeze only ordinary simulation on the incoming map before its init_scene
		# data hydration and the loading-screen fade can advance passive resources.
		map.process_mode = Node.PROCESS_MODE_DISABLED
		map.campaign_world_initialized.connect(func() -> void:
			incoming["world_initialized"] = true
		, CONNECT_ONE_SHOT)
	, CONNECT_ONE_SHOT)
	scene_manager.load_complete.connect(func(scene: Node) -> void:
		transition["scene"] = scene
	, CONNECT_ONE_SHOT)
	title.call("_on_continue_button_up")
	var deadline := Time.get_ticks_msec() + 15000
	while transition["scene"] == null and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	var continued_scene := transition["scene"] as FRMWorldLevel
	check("normal Continue enters the exact map saved by the real U4 recovery run",
		continued_scene != null and continued_scene.scene_file_path == persisted.game_data.level)
	check("pre-fade pause targets only the incoming map while normal world initialization completes",
		continued_scene != null and incoming["map"] == continued_scene
		and incoming["world_initialized"] and bool(continued_scene.get("_campaign_world_initialized")))
	var continued_file := get_tree().root.get_node("DataManager").call("get_file_data") as SaveFileManager
	var continued_player: PlayerEntity = _find_player(continued_scene) if continued_scene != null else null
	var continued_data: DataPlayer
	if continued_file != null:
		continued_data = continued_file.player_data.get(1) as DataPlayer
	var continued_weapon: DataWeapon = continued_player.weapon if continued_player != null else null
	var continued_weapon_matches := saved_weapon_matches_witness(continued_weapon, expected_weapon_present, expected_weapon_path)
	check("normal Continue restores the same recovered HP, mana, and stamina",
		continued_player != null and continued_data != null
		and continued_player.health_controller.hp == int(witness.get("hp", -1))
		and is_equal_approx(continued_player.mana, float(witness.get("mana", -1.0)))
		and is_equal_approx(continued_player.stamina, float(witness.get("stamina", -1.0)))
		and continued_data.hp == continued_player.health_controller.hp
		and is_equal_approx(continued_data.mana, continued_player.mana)
		and is_equal_approx(continued_data.stamina, continued_player.stamina))
	check("normal Continue restores the same equipped item and its saved power",
		continued_player != null and continued_data != null
		and continued_player.equipped == int(witness.get("equipped", -1))
		and continued_weapon_matches
		and (continued_weapon == null or continued_weapon.power == int(witness.get("weapon_power", -1)))
		and saved_weapon_matches_witness(continued_data.equipped_weapon, expected_weapon_present, expected_weapon_path))
	if continued_scene != null:
		var encounter := continued_scene.get("_g08_practice_encounter") as G08PracticeEncounter
		var adapter := continued_scene.get("_g08_practice_loadout_adapter") as G08PracticeLoadoutAdapter
		var combat := continued_scene.get("_g08_combat_adapter") as G08CultivationCombatAdapter
		var saved_profile := continued_file.game_data.get_valid_practice_loadout_id() if continued_file != null \
			and continued_file.game_data != null else &""
		var no_stale_session := (encounter == null or not encounter.active) \
			and (adapter == null or (adapter.active_loadout_id.is_empty() and not bool(adapter.get("_active"))))
		var baseline := load("res://entities/enemies/g08/g08_cultivation_tuning.tres") as G08CultivationTuning
		var default_tuning_restored := combat != null and combat.tuning != null and baseline != null \
			and combat.tuning.practice_strike_damage == baseline.practice_strike_damage \
			and is_equal_approx(combat.tuning.fireball_mana_cost, baseline.fireball_mana_cost) \
			and is_equal_approx(combat.tuning.step_stamina_cost, baseline.step_stamina_cost)
		check("Continue retains the stable practice preference but restores no active encounter or loadout session",
			saved_profile == StringName(str(witness.get("practice_loadout_id", "")))
			and saved_profile == G08PracticeLoadoutAdapter.FIREBALL_BREATH and no_stale_session)
		check("Continue does not persist temporary practice tuning into the new gameplay session", default_tuning_restored)
	else:
		check("Continue has no active practice session without a restored gameplay scene", false)
	_remove_save(SaveFileManager.get_save_file_path())
	_finish()


func saved_weapon_matches_witness(weapon: DataWeapon, expected_present: bool, expected_path: String) -> bool:
	if not expected_present:
		return weapon == null
	return weapon != null and (expected_path.is_empty() or weapon.resource_path == expected_path)


func _find_player(node: Node) -> PlayerEntity:
	if node is PlayerEntity:
		return node as PlayerEntity
	for child in node.get_children():
		var found := _find_player(child)
		if found != null:
			return found
	return null


func _record_save_bytes(label: String, save_path: String) -> PackedByteArray:
	var save_bytes := FileAccess.get_file_as_bytes(save_path)
	var hash_context := HashingContext.new()
	var hash_started: Error = hash_context.start(HashingContext.HASH_SHA256)
	check("save hash context starts for " + label, hash_started == OK)
	if hash_started != OK:
		return save_bytes
	hash_context.update(save_bytes)
	var hash_hex := hash_context.finish().hex_encode().to_upper()
	print("W2_SAVE_BYTES label=%s bytes=%d sha256=%s" % [label, save_bytes.size(), hash_hex])
	return save_bytes


func _run_menu_invalid_saves() -> void:
	_check_sparse_player_slots()
	var original_locale := TranslationServer.get_locale()
	SaveFileManager.test_save_file_path = "user://g08-w2-valid-title-save.tres"
	_remove_save(SaveFileManager.get_save_file_path())
	var title_scene := load("res://scenes/menus/start_screen.tscn") as PackedScene
	var title := title_scene.instantiate() if title_scene != null else null
	check("normal title scene loads without a save", title != null)
	if title == null:
		_finish()
		return
	get_tree().root.add_child(title)
	await get_tree().process_frame
	if OS.get_environment("OPENING_ART_TRIAL") == "1" or OS.get_environment("FRM_UI_INK_ART_TRIAL") == "1":
		var title_art := title.get_node_or_null("TitleBackdropProvisionalTrial") as TextureRect
		check("internal title backdrop loads as an imported texture resource",
			title_art != null and title_art.texture != null
			and Vector2i(title_art.texture.get_width(), title_art.texture.get_height()) == Vector2i(640, 360))
		var packaged_title_art := title.call("_load_title_backdrop_texture",
			"res://local/art_trials/title02_b_dusk_640x360_v01.png", "") as Texture2D
		check("title backdrop ResourceLoader path works without a raw PNG sidecar",
			packaged_title_art != null
			and Vector2i(packaged_title_art.get_width(), packaged_title_art.get_height()) == Vector2i(640, 360))
	title.apply_accessibility_preferences(1.0, false)
	await get_tree().process_frame
	TranslationServer.set_locale("en")
	await get_tree().process_frame
	var expected_empty_english_status := "No save yet.\nSave later from Pause." if _b01_title_trial_enabled() else "Journey save (single slot): not created. Start a game to create a save from the pause menu."
	check("empty save slot explains where the player can create the first save",
		not title.continue_button.visible and title.continue_status.visible
		and title.continue_status.text == expected_empty_english_status)
	if _b01_title_trial_enabled():
		var menu_bounds: Rect2 = (title.get_node("MenuPanel") as Control).get_global_rect()
		var status_bounds: Rect2 = title.continue_status.get_global_rect()
		var new_game_bounds: Rect2 = title.newgame_button.get_global_rect()
		var settings_bounds: Rect2 = title.settings_button.get_global_rect()
		var quit_bounds: Rect2 = title.quit_button.get_global_rect()
		check("B01 empty title keeps the menu card compact around its content",
			menu_bounds.size.x <= 224.0 and menu_bounds.size.y <= 160.0)
		check("B01 empty-save copy fits above New Game and all four menu actions stay inside the card",
			title.continue_status.get_line_count() == title.continue_status.get_visible_line_count()
			and status_bounds.position.y >= menu_bounds.position.y
			and status_bounds.end.y <= new_game_bounds.position.y
			and new_game_bounds.end.y <= settings_bounds.position.y
			and settings_bounds.end.x <= quit_bounds.position.x
			and quit_bounds.end.x <= menu_bounds.end.x
			and quit_bounds.end.y <= menu_bounds.end.y)
		title.apply_accessibility_preferences(1.4, false)
		await get_tree().process_frame
		status_bounds = title.continue_status.get_global_rect()
		new_game_bounds = title.newgame_button.get_global_rect()
		settings_bounds = title.settings_button.get_global_rect()
		quit_bounds = title.quit_button.get_global_rect()
		menu_bounds = (title.get_node("MenuPanel") as Control).get_global_rect()
		check("B01 empty-save guidance remains readable and controls separated at 140% text",
			title.continue_status.get_line_count() == title.continue_status.get_visible_line_count()
			and status_bounds.end.y <= new_game_bounds.position.y
			and new_game_bounds.end.y <= settings_bounds.position.y
			and quit_bounds.end.x <= menu_bounds.end.x
			and quit_bounds.end.y <= menu_bounds.end.y)
		title.apply_accessibility_preferences(1.0, false)
		await get_tree().process_frame
	TranslationServer.set_locale("it")
	await get_tree().process_frame
	check("empty Continue guidance updates live to Italian",
		title.continue_status.text == ("Nessun salvataggio\nSalva dal menu Pausa." if _b01_title_trial_enabled() else "Salvataggio del viaggio (slot singolo): non creato. Avvia una partita per creare un salvataggio dal menu di pausa."))
	TranslationServer.set_locale("zh_CN")
	await get_tree().process_frame
	check("empty Continue guidance updates live to Chinese",
		title.continue_status.text == ("存档：尚未创建\n开始后可在暂停菜单保存。" if _b01_title_trial_enabled() else "旅途存档（唯一存档位）：尚未创建。开始游戏后，可从暂停菜单创建存档。"))
	TranslationServer.set_locale("en")
	await get_tree().process_frame

	var valid := SaveFileManager.new()
	valid.game_data = DataGame.new()
	valid.game_data.level = "res://scenes/levels/frm_han_village.tscn"
	var valid_player := DataPlayer.new()
	valid_player.hp = 7
	valid_player.max_hp = 20
	valid.player_data[1] = valid_player
	check("valid save fixture writes through the existing SaveFileManager", valid.write_save_file() == OK)
	title.call("_check_continue")
	var expected_valid_english_status := "Journey saved" if _b01_title_trial_enabled() else "Journey save (single slot): written · Ready to continue."
	check("valid existing map enables the normal Continue control",
		title.continue_button.visible and not title.continue_button.disabled
		and title.continue_status.visible
		and title.continue_status.text == expected_valid_english_status)
	if _b01_title_trial_enabled():
		var saved_menu_bounds: Rect2 = (title.get_node("MenuPanel") as Control).get_global_rect()
		var continue_bounds: Rect2 = title.continue_button.get_global_rect()
		var saved_new_game_bounds: Rect2 = title.newgame_button.get_global_rect()
		var saved_settings_bounds: Rect2 = title.settings_button.get_global_rect()
		var saved_quit_bounds: Rect2 = title.quit_button.get_global_rect()
		check("B01 saved title separates Continue, New Game and the utility row",
			continue_bounds.end.y <= saved_new_game_bounds.position.y
			and saved_new_game_bounds.end.y <= saved_settings_bounds.position.y)
		check("B01 saved title keeps Settings and Quit on separate controls",
			saved_settings_bounds.end.x <= saved_quit_bounds.position.x)
		check("B01 saved title keeps the utility row inside the compact card",
			saved_quit_bounds.end.x <= saved_menu_bounds.end.x
			and saved_quit_bounds.end.y <= saved_menu_bounds.end.y)
	TranslationServer.set_locale("it")
	await get_tree().process_frame
	var expected_valid_italian_status := "Viaggio salvato" if _b01_title_trial_enabled() else "Salvataggio del viaggio (slot singolo): scritto · Puoi continuare."
	check("valid Continue status updates live to Italian",
		title.continue_status.text == expected_valid_italian_status
		and (not _b01_title_trial_enabled() or title.settings_button.text == "Opzioni"))
	TranslationServer.set_locale("zh_CN")
	await get_tree().process_frame
	check("valid Continue status updates live to Chinese",
		title.continue_status.text == "唯一存档：已写入 · 可继续。")
	var saved_status_scale := float(title.get("_ui_text_scale"))
	var saved_status_contrast := bool(title.get("_high_contrast_ui"))
	title.call("apply_accessibility_preferences", 1.0, false)
	await get_tree().process_frame
	check("Chinese saved status stays on one natural line at 100% text",
		title.continue_status.get_line_count() == 1
		and title.continue_status.get_visible_line_count() == 1)
	title.call("apply_accessibility_preferences", 1.4, true)
	await get_tree().process_frame
	check("Chinese saved status stays on one natural line at 140% high contrast",
		title.continue_status.get_line_count() == 1
		and title.continue_status.get_visible_line_count() == 1)
	title.call("apply_accessibility_preferences", saved_status_scale, saved_status_contrast)
	await get_tree().process_frame
	TranslationServer.set_locale("en")
	await get_tree().process_frame
	var valid_path := SaveFileManager.get_save_file_path()
	ResourceLoader.load(valid_path)
	_remove_save(valid_path)
	title.call("_check_continue")
	check("removed save is not reported as available after its resource was cached",
		not SaveFileManager.save_file_exists() and not title.continue_button.visible
		and title.continue_status.text.contains("No save yet." if _b01_title_trial_enabled() else "not created"))
	check("fixture recreates the valid save after the cache regression check", valid.write_save_file() == OK)
	title.call("_check_continue")
	var expected_recreated_english_status := "Journey saved" if _b01_title_trial_enabled() else "Journey save (single slot): written · Ready to continue."
	check("recreated save is available again through the normal Continue control",
		title.continue_button.visible and not title.continue_button.disabled
		and title.continue_status.text == expected_recreated_english_status)

	SaveFileManager.test_save_file_path = "user://g08-w2-wrong-type-title-save.tres"
	_remove_save(SaveFileManager.get_save_file_path())
	check("wrong-type fixture writes without replacing the valid save", ResourceSaver.save(DataGame.new(), SaveFileManager.get_save_file_path()) == OK
		and FileAccess.file_exists(SaveFileManager.get_save_file_path()))
	var wrong_type_bytes := FileAccess.get_file_as_bytes(SaveFileManager.get_save_file_path())
	title.call("_check_continue")
	check("wrong resource type remains visible but cannot be continued",
		title.continue_button.visible and title.continue_button.disabled
		and title.continue_status.visible
		and title.continue_status.text == "A save file was found, but its contents could not be read. The file is preserved; you can start a new game and inspect it later.")
	title.call("_on_continue_button_up")
	check("invalid Continue stays on the title screen and reports the recovery option",
		not get_tree().root.get_node("SceneManager").get("_loading_in_progress")
		and title.is_inside_tree() and title.continue_status.text.contains("start a new game"))
	check("failed validation preserves the original save file for recovery",
		FileAccess.file_exists(SaveFileManager.get_save_file_path()))
	check("wrong-type recovery keeps the original save bytes unchanged",
		FileAccess.get_file_as_bytes(SaveFileManager.get_save_file_path()) == wrong_type_bytes)
	TranslationServer.set_locale("zh_CN")
	await get_tree().process_frame
	check("unreadable-save recovery guidance is exactly two lines in Chinese",
		title.continue_status.text == "存档读取失败，原文件保留\n新游戏首次保存将覆盖旧档")
	TranslationServer.set_locale("en")
	await get_tree().process_frame

	SaveFileManager.test_save_file_path = "user://g08-w2-corrupt-title-save.tres"
	_remove_save(SaveFileManager.get_save_file_path())
	var corrupt_save := SaveFileManager.new()
	corrupt_save.game_data = null
	check("damaged-save fixture writes through the existing serializer with missing journey data",
		ResourceSaver.save(corrupt_save, SaveFileManager.get_save_file_path()) == OK)
	var corrupt_bytes := FileAccess.get_file_as_bytes(SaveFileManager.get_save_file_path())
	check("incomplete save fixture is present byte-for-byte", not corrupt_bytes.is_empty())
	title.call("_check_continue")
	check("save missing journey data stays visible but Continue is disabled with recovery guidance",
		title.continue_button.visible and title.continue_button.disabled
		and title.continue_status.visible
		and title.continue_status.text == "The save is missing the current journey data. The file is preserved; you can start a new game.")
	TranslationServer.set_locale("it")
	await get_tree().process_frame
	check("save recovery guidance updates live to Italian",
		title.continue_status.text == "Il salvataggio non contiene i dati del viaggio corrente. Il file è conservato; puoi iniziare una nuova partita.")
	TranslationServer.set_locale("zh_CN")
	await get_tree().process_frame
	check("missing-journey recovery guidance is exactly two lines in Chinese",
		title.continue_status.text == "存档缺少旅途数据，原文件保留\n新游戏首次保存将覆盖旧档")
	TranslationServer.set_locale("en")
	await get_tree().process_frame
	title.call("_on_continue_button_up")
	check("Continue on an unreadable save remains on the title screen",
		title.is_inside_tree() and not get_tree().root.get_node("SceneManager").get("_loading_in_progress"))
	check("Continue recovery preserves every original corrupt-save byte",
		FileAccess.get_file_as_bytes(SaveFileManager.get_save_file_path()) == corrupt_bytes)

	SaveFileManager.test_save_file_path = "user://g08-w2-unavailable-map-title-save.tres"
	_remove_save(SaveFileManager.get_save_file_path())
	var unavailable_map := SaveFileManager.new()
	unavailable_map.game_data = DataGame.new()
	unavailable_map.game_data.level = "res://scenes/levels/removed_map.tscn"
	check("unavailable-map fixture writes through the native save serializer", unavailable_map.write_save_file() == OK)
	title.call("_check_continue")
	check("unavailable map blocks Continue with English recovery guidance",
		title.continue_button.disabled
		and title.continue_status.text == "The map recorded in the save is unavailable. The file is preserved; you can start a new game.")
	TranslationServer.set_locale("it")
	await get_tree().process_frame
	check("unavailable-map recovery guidance updates live to Italian",
		title.continue_status.text == "La mappa indicata nel salvataggio non è disponibile. Il file è conservato; puoi iniziare una nuova partita.")
	TranslationServer.set_locale("zh_CN")
	await get_tree().process_frame
	check("unavailable-map recovery guidance is exactly two lines in Chinese",
		title.continue_status.text == "存档地图不可用，原文件保留\n新游戏首次保存将覆盖旧档")
	TranslationServer.set_locale("en")
	await get_tree().process_frame

	SaveFileManager.test_save_file_path = "user://g08-w2-unstartable-map-title-save.tres"
	_remove_save(SaveFileManager.get_save_file_path())
	var unstartable_map := SaveFileManager.new()
	unstartable_map.game_data = DataGame.new()
	unstartable_map.game_data.level = "res://items/weapons/sword_1.tres"
	check("unstartable-map fixture writes through the native save serializer", unstartable_map.write_save_file() == OK)
	title.call("_check_continue")
	check("non-scene map target blocks Continue with localized recovery guidance",
		title.continue_button.disabled
		and title.continue_status.text == "The map recorded in the save cannot be started. The file is preserved; you can start a new game.")
	TranslationServer.set_locale("zh_CN")
	await get_tree().process_frame
	check("unstartable-map recovery guidance is exactly two lines in Chinese",
		title.continue_status.text == "存档地图无法启动，原文件保留\n新游戏首次保存将覆盖旧档")
	TranslationServer.set_locale("en")
	await get_tree().process_frame
	await _check_invalid_player_saves(title)

	title.queue_free()
	await get_tree().process_frame
	_remove_save("user://g08-w2-valid-title-save.tres")
	_remove_save("user://g08-w2-wrong-type-title-save.tres")
	_remove_save("user://g08-w2-corrupt-title-save.tres")
	_remove_save("user://g08-w2-unavailable-map-title-save.tres")
	_remove_save("user://g08-w2-unstartable-map-title-save.tres")
	SaveFileManager.test_save_file_path = ""
	TranslationServer.set_locale(original_locale)
	await _run_new_game_confirmation(false)
	_finish()


func _check_invalid_player_saves(title: StartScreen) -> void:
	SaveFileManager.test_save_file_path = "user://g08-r2-invalid-player-save.tres"
	var live_file: SaveFileManager = DataManager.get_file_data()
	for fixture in ["missing", "zero_max", "negative_hp", "over_max"]:
		var damaged := SaveFileManager.new()
		damaged.game_data = DataGame.new()
		damaged.game_data.level = "res://scenes/levels/frm_han_village.tscn"
		if fixture != "missing":
			var player := DataPlayer.new()
			player.max_hp = 0 if fixture == "zero_max" else 20
			player.hp = -1 if fixture == "negative_hp" else (21 if fixture == "over_max" else 0)
			damaged.player_data[1] = player
		check("invalid player fixture persists: " + fixture, damaged.write_save_file() == OK)
		var bytes_before := FileAccess.get_file_as_bytes(SaveFileManager.get_save_file_path())
		title._check_continue()
		title._on_continue_button_up()
		check("invalid player Continue stays on title with recovery guidance: " + fixture,
			title.continue_button.visible and title.continue_button.disabled
			and title.continue_status.text == title.tr("CONTINUE_ERROR_PLAYER_INVALID")
			and not SceneManager._loading_in_progress and title.is_inside_tree())
		check("invalid player Continue preserves live state and save bytes: " + fixture,
			DataManager.get_file_data() == live_file
			and FileAccess.get_file_as_bytes(SaveFileManager.get_save_file_path()) == bytes_before)
	var original_locale := TranslationServer.get_locale()
	TranslationServer.set_locale("zh_CN")
	await get_tree().process_frame
	title._check_continue()
	check("invalid-player recovery guidance is exactly two lines in Chinese",
		title.continue_status.text == "存档角色生命异常，原文件保留\n新游戏首次保存将覆盖旧档")
	TranslationServer.set_locale(original_locale)
	await get_tree().process_frame
	var downed := SaveFileManager.new()
	downed.game_data = DataGame.new()
	downed.game_data.level = "res://scenes/levels/frm_han_village.tscn"
	var downed_player := DataPlayer.new()
	downed_player.hp = 0
	downed_player.max_hp = 20
	downed.player_data[1] = downed_player
	check("valid downed player remains eligible for existing recovery flow", title._continue_block_reason(downed).is_empty())
	_remove_save(SaveFileManager.get_save_file_path())


func _check_sparse_player_slots() -> void:
	var save_owner: SaveFileManager = DataManager.get_file_data()
	var original_slots := save_owner.player_data.duplicate()
	save_owner.player_data.clear()
	var saved_player := DataPlayer.new()
	saved_player.hp = 7
	saved_player.max_hp = 20
	save_owner.player_data[17] = saved_player
	check("sparse player slot resolves by ID instead of dictionary size",
		DataManager.get_player_data(17) == saved_player)
	check("missing player slot does not borrow a different player's record",
		DataManager.get_player_data(1) == null)
	DataManager.save_player_data(17, {"hp": 6})
	check("sparse player slot receives level-transition updates", saved_player.hp == 6)
	DataManager.save_player_data(1, {"hp": 1})
	check("missing player update preserves the other record and does not create a slot",
		saved_player.hp == 6 and not save_owner.player_data.has(1))
	save_owner.player_data.assign(original_slots)


func _run_new_game_confirmation(finish_after := true) -> void:
	const NEW_GAME_SAVE_PATH := "user://g08-w2-new-game-overwrite.tres"
	SaveFileManager.test_save_file_path = NEW_GAME_SAVE_PATH
	_remove_save(SaveFileManager.get_save_file_path())
	var title_scene := load("res://scenes/menus/start_screen.tscn") as PackedScene
	var scene_manager: Node = get_tree().root.get_node("SceneManager")
	var data_manager: Node = get_tree().root.get_node("DataManager")
	var title := title_scene.instantiate() if title_scene != null else null
	check("New Game overwrite fixture opens the normal title scene", title != null)
	if title == null:
		if finish_after:
			_finish()
		return
	var original_locale := TranslationServer.get_locale()
	get_tree().root.add_child(title)
	await get_tree().process_frame
	TranslationServer.set_locale("en")
	await get_tree().process_frame
	var previous_journey := SaveFileManager.new()
	previous_journey.game_data = DataGame.new()
	previous_journey.game_data.level = "res://scenes/levels/frm_han_village.tscn"
	previous_journey.player_data[1] = DataPlayer.new()
	previous_journey.player_data[1].experience = 73
	check("single-slot New Game fixture writes an established journey", previous_journey.write_save_file() == OK)
	title.call("_check_continue")
	var old_bytes := FileAccess.get_file_as_bytes(SaveFileManager.get_save_file_path())
	var previous_owner: SaveFileManager = data_manager.call("get_file_data") as SaveFileManager
	var confirmation := title.new_game_confirmation as ConfirmationDialog
	var expected_start_level := str(title.start_level)
	var transitions: Array[Node] = []
	scene_manager.load_complete.connect(func(loaded: Node) -> void: transitions.append(loaded), CONNECT_ONE_SHOT)
	title.call("_on_new_game_button_up")
	await get_tree().process_frame
	check("existing-save New Game requests confirmation before resetting or changing scene",
		confirmation != null and confirmation.visible and title.is_inside_tree()
		and not scene_manager.get("_loading_in_progress")
		and data_manager.call("get_file_data") == previous_owner
		and FileAccess.get_file_as_bytes(SaveFileManager.get_save_file_path()) == old_bytes)
	check("overwrite confirmation defaults keyboard focus to safe Cancel action",
		confirmation != null and confirmation.get_cancel_button().has_focus())
	if _b01_title_trial_enabled():
		check("B01 English overwrite dialog matches the signed three-line copy",
			confirmation != null and confirmation.title == "Replace existing save?"
			and confirmation.dialog_text == "Start from the beginning.\nFirst save replaces this file.\nCancel keeps the old save."
			and confirmation.get_ok_button().text == "Start New Game"
			and confirmation.get_cancel_button().text == "Cancel")
	else:
		check("New Game overwrite dialog starts in the selected English locale",
			confirmation != null and confirmation.title == "Replace existing save?"
			and confirmation.dialog_text == "A save already exists in the only slot. The first save in the new game will replace it. Cancel to return to the title and keep the existing file."
			and confirmation.get_ok_button().text == "Start New Game"
			and confirmation.get_cancel_button().text == "Cancel")
	TranslationServer.set_locale("zh_CN")
	await get_tree().process_frame
	if _b01_title_trial_enabled():
		check("B01 Chinese overwrite dialog matches the signed three-line copy",
			confirmation.title == "开始新的旅途？"
			and confirmation.dialog_text == "新旅程从开篇开始。\n首次保存将替换当前存档。\n取消将保留已有存档。"
			and confirmation.get_ok_button().text == "确认新游戏"
			and confirmation.get_cancel_button().text == "取消")
	else:
		check("legacy Chinese overwrite dialog keeps its existing translation",
			confirmation.title == "已有旅途存档"
			and confirmation.dialog_text == "当前使用唯一存档位。新游戏的首次保存将替换现有旅途。选择取消可返回标题并保留现有文件。"
			and confirmation.get_ok_button().text == "开始新游戏"
			and confirmation.get_cancel_button().text == "取消")
	TranslationServer.set_locale("it")
	await get_tree().process_frame
	var italian_dialog_body := "Ricomincia dall'inizio.\nPrimo salvataggio: file sostituito.\nAnnulla conserva il vecchio file." if _b01_title_trial_enabled() else "Esiste già un salvataggio nello slot unico. Il primo salvataggio della nuova partita lo sostituirà. Annulla per tornare al titolo e conservare il file esistente."
	var italian_confirm := "Nuova partita" if _b01_title_trial_enabled() else "Avvia nuova partita"
	check("open New Game overwrite dialog updates its title, warning and buttons to Italian",
		confirmation.title == "Sovrascrivere il salvataggio esistente?"
		and confirmation.dialog_text == italian_dialog_body
		and confirmation.get_ok_button().text == italian_confirm
		and confirmation.get_cancel_button().text == "Annulla")
	TranslationServer.set_locale("en")
	await get_tree().process_frame
	if confirmation != null:
		confirmation.get_cancel_button().pressed.emit()
	await get_tree().process_frame
	check("cancel leaves the player on the title with old save bytes and live data intact",
		title.is_inside_tree() and not confirmation.visible and transitions.is_empty()
		and data_manager.call("get_file_data") == previous_owner
		and FileAccess.get_file_as_bytes(SaveFileManager.get_save_file_path()) == old_bytes)
	title.call("_on_new_game_button_up")
	check("retrying New Game shows the overwrite confirmation again", confirmation.visible)
	if confirmation != null:
		confirmation.get_ok_button().pressed.emit()
	var deadline := Time.get_ticks_msec() + 15000
	while transitions.is_empty() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	var entered_map: Node = transitions.back() if not transitions.is_empty() else null
	var expected_opening := "res://scenes/levels/frm_opening_home.tscn" \
		if OS.is_debug_build() and OS.get_environment("OPENING_ART_TRIAL") == "1" \
		else "res://scenes/levels/frm_han_village.tscn"
	check("confirm starts the configured opening New Game path",
		entered_map != null and entered_map.scene_file_path == expected_opening
		and expected_start_level == "res://scenes/levels/frm_han_village.tscn"
		and data_manager.call("get_file_data") != previous_owner)
	check("confirm does not replace the previous journey before a new manual save",
		FileAccess.get_file_as_bytes(SaveFileManager.get_save_file_path()) == old_bytes)
	if entered_map == null:
		_remove_save(SaveFileManager.get_save_file_path())
		SaveFileManager.test_save_file_path = ""
		TranslationServer.set_locale(original_locale)
		if finish_after:
			_finish()
		return
	_remove_save(SaveFileManager.get_save_file_path())
	var title_again: Array[Node] = []
	scene_manager.load_complete.connect(func(loaded: Node) -> void: title_again.append(loaded), CONNECT_ONE_SHOT)
	scene_manager.swap_scenes("res://scenes/menus/start_screen.tscn", get_tree().root, entered_map,
		Const.TRANSITION.FADE_TO_WHITE)
	deadline = Time.get_ticks_msec() + 15000
	while title_again.is_empty() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	var fresh_title: StartScreen = title_again.back() as StartScreen if not title_again.is_empty() else null
	check("fresh-slot title sees no journey and needs no overwrite confirmation", fresh_title != null
		and not SaveFileManager.save_file_exists() and not fresh_title.new_game_confirmation.visible)
	transitions.clear()
	if fresh_title != null:
		scene_manager.load_complete.connect(func(loaded: Node) -> void: transitions.append(loaded), CONNECT_ONE_SHOT)
		fresh_title.call("_on_new_game_button_up")
		deadline = Time.get_ticks_msec() + 15000
		while transitions.is_empty() and Time.get_ticks_msec() < deadline:
			await get_tree().process_frame
	var fresh_map: Node = transitions.back() if not transitions.is_empty() else null
	check("fresh-slot New Game enters the configured opening directly without prompting",
		fresh_map != null and fresh_map.scene_file_path == expected_opening
		and not SaveFileManager.save_file_exists())
	_remove_save(SaveFileManager.get_save_file_path())
	SaveFileManager.test_save_file_path = ""
	TranslationServer.set_locale(original_locale)
	if finish_after:
		_finish()

func _remove_save(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _finish() -> void:
	await AUDIO_EXIT_QUIESCENCE.stop_and_drain(get_tree())
	print(result_marker, " passed=", passed, " failed=", failed.size())
	get_tree().quit(0 if failed.is_empty() else 1)
