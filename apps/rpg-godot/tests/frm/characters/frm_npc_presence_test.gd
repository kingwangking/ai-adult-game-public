extends SceneTree
## Source-bounded NPC presence, interaction and ephemeral response regression.

const ActorScene: PackedScene = preload("res://scenes/characters/frm_world_npc.tscn")
const InteractionScript = preload("res://scripts/characters/frm_character_interaction.gd")
const CampaignStateScript = preload("res://scripts/frm/frm_campaign_state.gd")
const SAVE_SENTINEL := {
	"npc_personal_state": {"fixture": {"keep": "unchanged"}},
	"quest_state": {"fixture.fixed": "leave-alone"},
	"nps_activations": {"fixture_receipt": "already-recorded"}
}

var passed := 0
var failures: Array[String] = []


func check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("FRM_NPC_PRESENCE_PASS ", label)
	else:
		failures.append(label)
		push_error("FRM_NPC_PRESENCE_FAIL " + label)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	for _frame in range(3):
		await process_frame
	check("Dialogue Manager is available for authored NPC resources", root.get_node_or_null("DialogueManager") != null)
	_check_presence_routes_and_rejections()
	await _check_localized_route_names()
	await _check_actor_proximity_and_dialogue()
	await _check_presence_rebind_invalidates_stale_dialogue()
	await _check_world_activity_reactions()
	await _check_source_bounded_dialogue_and_repeat_context()
	await _check_yue_post_briefing_reaction()
	await _check_li_threat_followup_dialogue()
	await _check_li_spies_report_reaction_dialogue()
	await _check_zhang_medicine_task_dialogue()
	await _check_zhang_practice_record_revisit_dialogue()
	await _check_mo_valley_task_stage_dialogue()
	await _check_mo_first_layer_followup_dialogue()
	await _check_zhang_peak_training_hint_dialogue()
	await _check_zhang_elephant_armor_request_dialogue()
	await _check_zhang_bottle_help_dialogue()
	await _check_jin_dongbao_contest_dialogue()
	print("FRM_NPC_PRESENCE_RESULT passed=", passed, " failed=", failures.size())
	quit(0 if failures.is_empty() else 2)


func _check_presence_routes_and_rejections() -> void:
	var catalog = InteractionScript.new()
	var uncle: FRMCharacterProfile = catalog.load_profile(&"frm_char_han_third_uncle")
	var zhang_tie: FRMCharacterProfile = catalog.load_profile(&"frm_char_zhang_tie")
	var mo: FRMCharacterProfile = catalog.load_profile(&"frm_char_mo_dafu")
	var li: FRMCharacterProfile = catalog.load_profile(&"frm_char_li_feiyu")
	var jin: FRMCharacterProfile = catalog.load_profile(&"frm_char_jin_dongbao")
	check("existing rural and town target IDs stage the uncle at their source cutoffs",
		uncle != null
		and not uncle.presence_route_at(&"frm_map_rural_village", &"third_uncle", 1).is_empty()
		and not uncle.presence_route_at(&"frm_map_qingniu_town", &"third_uncle_town", 2).is_empty())
	check("chapter and location gates reject mismatched presence routes",
		uncle != null
		and uncle.presence_route_at(&"frm_map_rural_village", &"third_uncle", 2).is_empty()
		and uncle.presence_route_at(&"frm_map_rural_village", &"unmapped_location", 1).is_empty())
	check("Mo's chapter-30 valley presence uses the existing confession target",
		mo != null and not mo.presence_route_at(&"frm_map_shenshou_valley", &"mo_confession", 30).is_empty())
	check("Mo and Zhang can be visibly staged at the CH0006 delivery and dummy activity targets",
		mo != null and zhang_tie != null
		and not mo.presence_route_at(&"frm_map_shenshou_valley", &"medicine_study", 6).is_empty()
		and mo.presence_route_at(&"frm_map_shenshou_valley", &"medicine_study", 5).is_empty()
		and not zhang_tie.presence_route_at(&"frm_map_shenshou_valley", &"dummy_practice", 6).is_empty()
		and zhang_tie.presence_route_at(&"frm_map_shenshou_valley", &"dummy_practice", 8).is_empty()
		and not zhang_tie.presence_route_at(&"frm_map_shenshou_valley", &"bottle_night", 11).is_empty()
		and zhang_tie.presence_route_at(&"frm_map_shenshou_valley", &"bottle_night", 12).is_empty())
	check("Mo is present for the unique CH0008 exam but not at that target earlier",
		mo != null
		and not mo.presence_route_at(&"frm_map_shenshou_valley", &"formula_exam", 8).is_empty()
		and mo.presence_route_at(&"frm_map_shenshou_valley", &"formula_exam", 7).is_empty())
	check("Li's chapter-69 courtyard presence uses the existing observation target",
		li != null and not li.presence_route_at(&"u3_frm_map_li_chang_courtyard", &"observe_li_and_girl", 69).is_empty())
	check("Li's post-report presence uses the existing CH0041 ravine-entry target",
		li != null
		and not li.presence_route_at(&"u3_frm_map_hidden_pool", &"enter_hidden_ravine", 41).is_empty()
		and li.presence_route_at(&"u3_frm_map_hidden_pool", &"enter_hidden_ravine", 43).is_empty())
	check("Jin's spectator presence follows the existing CH0016 and CH0018–19 bout markers",
		jin != null
		and jin.display_name == "小算盘"
		and jin.adult_status == &"unknown"
		and not jin.presence_route_at(&"u3_frm_map_caixia_gate_cliff", &"watch_wang_bout", 16).is_empty()
		and jin.presence_route_at(&"u3_frm_map_caixia_gate_cliff", &"watch_wang_bout", 17).is_empty()
		and not jin.presence_route_at(&"u3_frm_map_caixia_gate_cliff", &"watch_li_bout", 18).is_empty()
		and not jin.presence_route_at(&"u3_frm_map_caixia_gate_cliff", &"watch_li_bout", 19).is_empty()
		and jin.presence_route_at(&"u3_frm_map_caixia_gate_cliff", &"watch_li_bout", 20).is_empty())
	check("existing character catalog ends at its audited chapter range",
		uncle != null and uncle.last_available_chapter == 2
		and mo != null and mo.last_available_chapter == 56)
	check("chapter zero is rejected before dialogue preparation",
		catalog.prepare_interaction(&"frm_char_mo_dafu", 0) == ERR_INVALID_PARAMETER)
	check("unknown character IDs fail closed",
		catalog.load_profile(&"frm_char_unknown") == null
		and catalog.prepare_interaction(&"frm_char_unknown", 1) == ERR_DOES_NOT_EXIST)
	check("out-of-range and wrong-timepoint requests cannot create Mo presence",
		mo != null
		and mo.presence_route_at(&"frm_map_shenshou_valley", &"mo_intro", 70).is_empty()
		and mo.presence_route_at(&"frm_map_shenshou_valley", &"mo_intro", 30).is_empty())
	check("Zhang Tie is absent after his speaking window even at his old location",
		zhang_tie != null
		and zhang_tie.presence_route_at(&"frm_map_shenshou_valley", &"zhang_tie_meal", 14).is_empty())
	check("the minor Han Li profile cannot enable adult relationship content",
		catalog.load_profile(&"frm_char_han_li").adult_status == &"not_adult"
		and not catalog.load_profile(&"frm_char_han_li").adult_relationship_content_allowed(69))


func _check_localized_route_names() -> void:
	var cases: Array[Dictionary] = [
		{"id": &"frm_char_han_third_uncle", "map": &"frm_map_rural_village", "location": &"third_uncle", "chapter": 1, "name": "韩立三叔"},
		{"id": &"frm_char_wang_hufa", "map": &"frm_map_qingniu_town", "location": &"wang_hufa", "chapter": 2, "name": "王护法"},
		{"id": &"frm_char_yue_tangzhu", "map": &"frm_map_caixia_intake_route", "location": &"gate_briefing", "chapter": 3, "name": "岳堂主"},
		{"id": &"frm_char_zhang_tie", "map": &"frm_map_shenshou_valley", "location": &"zhang_tie_meal", "chapter": 6, "name": "张铁"},
		{"id": &"frm_char_zhang_tie", "map": &"frm_map_shenshou_valley", "location": &"bottle_night", "chapter": 11, "name": "张铁"},
		{"id": &"frm_char_jin_dongbao", "map": &"u3_frm_map_caixia_gate_cliff", "location": &"watch_wang_bout", "chapter": 16, "name": "小算盘"},
		{"id": &"frm_char_jin_dongbao", "map": &"u3_frm_map_caixia_gate_cliff", "location": &"watch_li_bout", "chapter": 18, "name": "小算盘"},
		{"id": &"frm_char_mo_dafu", "map": &"frm_map_shenshou_valley", "location": &"mo_intro", "chapter": 5, "name": "墨大夫"},
	]
	for entry in cases:
		var actor := ActorScene.instantiate() as FRMNPCPresenceActor
		var player := Node2D.new()
		root.add_child(actor)
		root.add_child(player)
		actor.global_position = Vector2(300, 300)
		player.global_position = Vector2(320, 300)
		var result := actor.configure_presence(
			StringName(entry["id"]), StringName(entry["map"]),
			StringName(entry["location"]), int(entry["chapter"]), player)
		var speaker_name := str(entry["name"])
		var nameplate := actor.get_node("Nameplate") as Label
		var dialogue_text := FileAccess.get_file_as_string(actor.profile.dialogue_path) if actor.profile != null else ""
		check("current-route nameplate, Q prompt and dialogue speaker use " + speaker_name,
			result == OK
			and nameplate.text == speaker_name
			and actor.interaction_prompt_copy() == speaker_name + " · Q 对话"
			and (dialogue_text.contains(speaker_name + ": ") or dialogue_text.contains(speaker_name + "：")))
		actor.queue_free()
		player.queue_free()
		await process_frame


func _check_actor_proximity_and_dialogue() -> void:
	await _check_missing_npc_art_fallback()
	var actor := ActorScene.instantiate() as FRMNPCPresenceActor
	var player := Node2D.new()
	player.name = "TestPlayer"
	root.add_child(actor)
	root.add_child(player)
	actor.global_position = Vector2(300, 300)
	player.global_position = Vector2(340, 300)
	var rejected: Array = []
	var requests: Array = []
	var opened: Array = []
	actor.interaction_rejected.connect(func(request: FRMCharacterDialogueRequest, error_code: int):
		rejected.append([request, error_code]))
	actor.interaction_requested.connect(func(request: FRMCharacterDialogueRequest): requests.append(request))
	actor.interaction_started.connect(func(request: FRMCharacterDialogueRequest, balloon: Node):
		opened.append([request, balloon]))
	var configured := actor.configure_presence(
		&"frm_char_han_third_uncle", &"frm_map_rural_village", &"third_uncle", 1, player)
	await process_frame
	var uncle_sheet: Texture2D = actor._npc_sheet
	var uncle_image: Image = uncle_sheet.get_image() if uncle_sheet != null else null
	var uncle_face := uncle_image.get_pixel(60, 12) if uncle_image != null and not uncle_image.is_empty() else Color.TRANSPARENT
	check("uncle reuses the existing neutral human fallback until identity-matched art is available",
		configured == OK and uncle_sheet != null and uncle_sheet.get_width() == 80 and uncle_sheet.get_height() == 200
		and absf(uncle_face.r - 0.78) < 0.01 and absf(uncle_face.g - 0.61) < 0.01
		and absf(uncle_face.b - 0.43) < 0.01 and uncle_face.a > 0.99)
	var proximity_hint := actor.get_node("ActionHint") as Label
	var action_hint_plate := actor.get_node("ActionHintPlate") as PanelContainer
	var action_hint_style := action_hint_plate.get_theme_stylebox("panel") as StyleBoxFlat
	var nameplate := actor.get_node("Nameplate") as Label
	var nameplate_backplate := actor.get_node("NameplatePlate") as Panel
	var nameplate_style := nameplate_backplate.get_theme_stylebox("panel") as StyleBoxFlat
	var nameplate_font := nameplate.get_theme_font("font")
	var nameplate_text_width := nameplate_font.get_string_size(
		nameplate.text, HORIZONTAL_ALIGNMENT_LEFT, -1, nameplate.get_theme_font_size("font_size")).x
	var prompt_key := actor.get_node("ActionHintPlate/PromptRow/Keycap/Key") as Label
	var prompt_key_style := (actor.get_node("ActionHintPlate/PromptRow/Keycap") as PanelContainer).get_theme_stylebox("panel") as StyleBoxFlat
	var prompt_action := actor.get_node("ActionHintPlate/PromptRow/ActionText") as Label
	var reaction_bubble := actor.get_node("ReactionBubble") as PanelContainer
	check("valid actor configuration creates visible physical presence", configured == OK and actor.is_present())
	check("nearby NPC nameplate uses a fitted dark backplate and larger centered type",
		nameplate != null and nameplate.text == actor.profile.display_name
		and nameplate.get_theme_font_size("font_size") == 14
		and nameplate.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER
		and nameplate.vertical_alignment == VERTICAL_ALIGNMENT_CENTER
		and nameplate_backplate != null and nameplate_backplate.visible
		and nameplate_style != null and nameplate_style.bg_color.a >= 0.9
		and nameplate_style.get_border_width(SIDE_LEFT) == 1
		and nameplate.offset_right - nameplate.offset_left >= nameplate_text_width
		and nameplate_backplate.offset_left < nameplate.offset_left
		and nameplate_backplate.offset_right > nameplate.offset_right)
	check("nearby actor shows a readable Q keycap above the nameplate",
		actor.is_within_interaction_range() and proximity_hint.visible
		and actor.interaction_prompt_copy().contains("Q 对话")
		and action_hint_plate.visible and action_hint_style != null
		and action_hint_style.bg_color.a >= 0.9
		and action_hint_style.get_border_width(SIDE_LEFT) == 1
		and prompt_key.text == "Q" and prompt_key.get_theme_font_size("font_size") == 12
		and prompt_key_style != null and prompt_key_style.bg_color.r >= 0.9
		and prompt_action.text == "对话"
		and not reaction_bubble.visible
		and (actor.get_node("Portrait") as Sprite2D).texture is AtlasTexture
		and ((actor.get_node("Portrait") as Sprite2D).texture as AtlasTexture).region.position.y == 100.0)
	var original_talk_events: Array[InputEvent] = InputMap.action_get_events("character_talk")
	InputMap.action_erase_events("character_talk")
	var talk_y := InputEventKey.new()
	talk_y.physical_keycode = KEY_Y
	InputMap.action_add_event("character_talk", talk_y)
	await process_frame
	await process_frame
	check("nearby NPC keycap follows the live character-talk binding",
		prompt_key.text == "Y" and action_hint_plate.visible)
	InputMap.action_erase_events("character_talk")
	var talk_button := InputEventJoypadButton.new()
	talk_button.button_index = JOY_BUTTON_A
	InputMap.action_add_event("character_talk", talk_button)
	await process_frame
	await process_frame
	check("nearby NPC keycap shows a controller binding when no keyboard key is mapped",
		prompt_key.text == talk_button.as_text() and prompt_key.text != "—")
	InputMap.action_erase_events("character_talk")
	for event: InputEvent in original_talk_events:
		InputMap.action_add_event("character_talk", event)
	var portrait := actor.get_node("Portrait") as Sprite2D
	InputMap.action_erase_events("character_talk")
	var rebound_talk := InputEventKey.new()
	rebound_talk.physical_keycode = KEY_Y
	InputMap.action_add_event("character_talk", rebound_talk)
	for _frame in range(3):
		await process_frame
	check("nearby NPC prompt follows the live talk binding", proximity_hint.text.contains("Y 对话") and not proximity_hint.text.contains("Q 对话"))
	InputMap.action_erase_events("character_talk")
	for _frame in range(3):
		await process_frame
	check("unbound talk action does not advertise an inactive Q key", not proximity_hint.text.contains("Q 对话") and proximity_hint.text.contains("未绑定"))
	for event: InputEvent in original_talk_events:
		InputMap.action_add_event("character_talk", event)
	var body_position := actor.global_position
	actor._reset_idle_routine()
	var portrait_home := portrait.position
	actor._advance_idle_routine(0.6)
	check("situated NPC has a gentle idle routine without drifting from its authored map anchor",
		not portrait.position.is_equal_approx(portrait_home) and actor.global_position.is_equal_approx(body_position))
	actor._advance_idle_routine(1.8)
	check("idle routine returns to its neutral pose after one cycle", portrait.position.is_equal_approx(portrait_home))
	player.global_position = Vector2(700, 300)
	await process_frame
	check("leaving proximity removes the prompt and rejects Q with feedback",
		not actor.get_node("ActionHint").visible
		and not actor.get_node("ActionHintPlate").visible
		and actor.request_interaction() == ERR_UNAVAILABLE
		and rejected.size() == 1
		and rejected[0][0].character_id == &"frm_char_han_third_uncle")
	player.global_position = Vector2(300, 320)
	await process_frame
	var start_result := actor.request_interaction()
	await process_frame
	check("nearby Q opens the existing authored Dialogue Manager balloon",
		start_result == OK and requests.size() == 1 and opened.size() == 1
		and opened[0][0].map_id == &"frm_map_rural_village"
		and opened[0][0].location_id == &"third_uncle"
		and is_instance_valid(opened[0][1]) and opened[0][1].is_inside_tree())
	await process_frame
	check("talk keycap hides while the authored conversation is open",
		is_instance_valid(actor.active_dialogue_balloon)
		and actor.active_dialogue_balloon.is_inside_tree()
		and not action_hint_plate.visible)
	actor._advance_idle_routine(0.6)
	check("NPC settles into a still pose while its authored conversation is open",
		portrait.position.is_equal_approx(portrait_home))
	check("actor uses the offline authored interaction path", actor.interaction_session.offline_only())
	if is_instance_valid(actor.active_dialogue_balloon):
		actor.active_dialogue_balloon.queue_free()
		await process_frame
		await process_frame
	check("talk keycap returns after the conversation closes while the player remains nearby",
		actor.is_within_interaction_range()
		and proximity_hint.visible and action_hint_plate.visible)
	actor.queue_free()
	player.queue_free()
	await process_frame

	var wrong_timepoint := ActorScene.instantiate() as FRMNPCPresenceActor
	root.add_child(wrong_timepoint)
	check("wrong chapter hides the actor instead of presenting stale dialogue",
		wrong_timepoint.configure_presence(&"frm_char_zhang_tie", &"frm_map_shenshou_valley", &"zhang_tie_meal", 14) == ERR_UNAVAILABLE
		and not wrong_timepoint.is_present())
	var hidden_portrait := wrong_timepoint.get_node("Portrait") as Sprite2D
	var hidden_home := hidden_portrait.position
	wrong_timepoint._advance_idle_routine(0.6)
	check("an absent source-timepoint NPC does not run its visible idle routine",
		hidden_portrait.position.is_equal_approx(hidden_home))
	wrong_timepoint.queue_free()
	var unknown := ActorScene.instantiate() as FRMNPCPresenceActor
	root.add_child(unknown)
	check("unknown actor configuration fails without a fallback character",
		unknown.configure_presence(&"frm_char_unknown", &"frm_map_rural_village", &"third_uncle", 1) == ERR_DOES_NOT_EXIST
		and not unknown.is_present())
	unknown.queue_free()


func _check_presence_rebind_invalidates_stale_dialogue() -> void:
	var actor := ActorScene.instantiate() as FRMNPCPresenceActor
	var player := Node2D.new()
	player.name = "MoRebindTestPlayer"
	root.add_child(actor)
	root.add_child(player)
	actor.global_position = Vector2(300, 300)
	player.global_position = Vector2(320, 300)
	check("Mo actor binds to the authored CH0005 valley route before opening dialogue",
		actor.configure_presence(&"frm_char_mo_dafu", &"frm_map_shenshou_valley", &"mo_intro", 5, player) == OK)
	var stale_session: FRMCharacterInteraction = actor.interaction_session
	var forwarded_requests: Array[FRMCharacterPrivateTopicRequest] = []
	actor.private_topic_record_requested.connect(
		func(request: FRMCharacterPrivateTopicRequest): forwarded_requests.append(request))
	var opened := actor.request_interaction()
	await process_frame
	var stale_balloon := actor.active_dialogue_balloon
	check("a real authored Dialogue Manager balloon is open on the earlier Mo route",
		opened == OK and is_instance_valid(stale_balloon) and stale_balloon.is_inside_tree()
		and stale_session.current_chapter == 5 and not stale_session.can_answer("mo.age"))
	var manager := root.get_node_or_null("DataManager")
	if manager != null:
		manager.call("reset_file_data")
		var save_file: SaveFileManager = manager.call("get_file_data")
		save_file.game_data = DataGame.new()
		save_file.game_data.npc_personal_state = {"frm_char_mo_dafu": {"fixture": "unchanged"}}
	var save_file_before: Dictionary = {}
	if manager != null:
		var file_snapshot: SaveFileManager = manager.call("get_file_data")
		save_file_before = file_snapshot.game_data.npc_personal_state.duplicate(true)
	var stale_explore_before := stale_session.explore_state_snapshot()

	var rebound := actor.configure_presence(
		&"frm_char_mo_dafu", &"frm_map_shenshou_valley", &"mo_confession", 30, player)
	var fresh_session: FRMCharacterInteraction = actor.interaction_session
	check("rebinding Mo to CH0030 retires the earlier still-open dialogue balloon",
		rebound == OK and is_instance_valid(stale_balloon) and stale_balloon.is_queued_for_deletion()
		and actor.active_dialogue_balloon == null)
	check("CH0030 receives an independent session while the retired session loses its profile",
		fresh_session != stale_session and fresh_session.current_chapter == 30
		and fresh_session.can_answer("mo.age") and stale_session.current_profile == null
		and not stale_session.can_answer("mo.age"))
	var stale_line: DialogueLine = await stale_session.next_dialogue_line()
	check("continuing the retired session cannot reveal a later authored dialogue line", stale_line == null)
	var stale_recorded := stale_session.record_explore("medicine")
	check("the retired dialogue cannot record or forward a private Explore request",
		not stale_recorded and stale_session.last_error != OK
		and stale_session.explore_state_snapshot() == stale_explore_before
		and forwarded_requests.is_empty())
	if manager != null:
		var file_after: SaveFileManager = manager.call("get_file_data")
		check("stale dialogue activity leaves Host-owned NPC save state unchanged",
			file_after.game_data.npc_personal_state == save_file_before)
	else:
		check("DataManager is available for stale-write observation", false)
	await process_frame
	check("the retired Dialogue Manager balloon leaves the active scene tree", not is_instance_valid(stale_balloon))

	var world_scene: PackedScene = load("res://scenes/levels/frm_shenshou_valley.tscn")
	var world = world_scene.instantiate()
	root.add_child(world)
	await process_frame
	var world_player: Node = root.get_node("Globals").call("get_player", 1)
	if world_player != null:
		world_player.global_position = Vector2(100000, 100000)
	world.set("targets", [])
	world.set("_npc_presence_actor", actor)
	var actor_shape := actor.get_node("CollisionShape2D") as CollisionShape2D
	check("the active CH0030 actor has a visible body collider before route removal",
		world_player != null and actor.is_present() and actor.visible and not actor_shape.disabled)
	world.call("_sync_npc_presence")
	check("world no-target sync deactivates the actor and disables its hidden collider",
		not actor.is_present() and not actor.visible and actor_shape.disabled)
	world.queue_free()
	actor.queue_free()
	player.queue_free()
	await process_frame


func _check_missing_npc_art_fallback() -> void:
	var actor := ActorScene.instantiate() as FRMNPCPresenceActor
	root.add_child(actor)
	var fallback := actor._load_npc_sheet("res://entities/npcs/missing-first-import.png")
	actor._npc_sheet = fallback
	var portrait := actor.get_node("Portrait") as Sprite2D
	actor._facing_direction = &"down"
	actor._set_facing_direction(&"left")
	var frame := portrait.texture as AtlasTexture
	check("missing NPC art creates a visible fallback sheet with all four direction frames",
		fallback != null and fallback.get_width() == 80 and fallback.get_height() == 200
		and frame != null and frame.atlas == fallback
		and frame.region == Rect2(40, 50, 40, 50))
	actor.queue_free()
	await process_frame


func _check_world_activity_reactions() -> void:
	var catalog = InteractionScript.new()
	var uncle: FRMCharacterProfile = catalog.load_profile(&"frm_char_han_third_uncle")
	var mo: FRMCharacterProfile = catalog.load_profile(&"frm_char_mo_dafu")
	var zhang_tie: FRMCharacterProfile = catalog.load_profile(&"frm_char_zhang_tie")
	check("profile reaction rows are exact route and source-cutoff scoped",
		uncle.world_reaction_for(&"discovery", &"frm_map_rural_village", &"third_uncle", 1).get("topic_id") == &"family"
		and uncle.world_reaction_for(&"discovery", &"frm_map_rural_village", &"third_uncle", 2).is_empty()
		and uncle.world_reaction_for(&"discovery", &"frm_map_qingniu_town", &"third_uncle", 1).is_empty()
		and mo.world_reaction_for(&"practice", &"frm_map_shenshou_valley", &"formula_instruction", 6).get("topic_id") == &"formula"
		and mo.world_reaction_for(&"herb_delivery", &"frm_map_shenshou_valley", &"medicine_study", 6).get("topic_id") == &"herb_gathering"
		and mo.world_reaction_for(&"herb_delivery", &"frm_map_shenshou_valley", &"medicine_study", 5).is_empty()
		and mo.world_reaction_for(&"formula_exam", &"frm_map_shenshou_valley", &"formula_exam", 8).get("topic_id") == &"formal_exam"
		and mo.world_reaction_for(&"formula_exam", &"frm_map_shenshou_valley", &"formula_exam", 7).is_empty()
		and zhang_tie.world_reaction_for(&"dummy_practice", &"frm_map_shenshou_valley", &"dummy_practice", 6).get("topic_id") == &"straw_practice"
		and zhang_tie.world_reaction_for(&"dummy_practice", &"frm_map_shenshou_valley", &"dummy_practice", 7).is_empty())
	var private_profile := mo.duplicate(true) as FRMCharacterProfile
	private_profile.world_reactions = [{
		"activity_id": &"practice",
		"map_id": &"frm_map_shenshou_valley",
		"location_id": &"formula_instruction",
		"from_chapter": 6,
		"through_chapter": 6,
		"topic_id": &"private_future_topic",
		"text": "unsupported memory",
		"repeat_text": "unsupported memory repeat",
	}]
	check("profile cannot expose or request an undeclared private Explore topic",
		private_profile.world_reaction_for(&"practice", &"frm_map_shenshou_valley", &"formula_instruction", 6).is_empty())
	var mo_actor := ActorScene.instantiate() as FRMNPCPresenceActor
	var mo_player := Node2D.new()
	root.add_child(mo_actor)
	root.add_child(mo_player)
	mo_actor.global_position = Vector2(500, 330)
	mo_player.global_position = Vector2(520, 330)
	var mo_herb_configured := mo_actor.configure_presence(&"frm_char_mo_dafu", &"frm_map_shenshou_valley", &"medicine_study", 6, mo_player)
	var mo_herb_feedback: Dictionary = mo_actor.react_to_world_activity(&"herb_delivery") if mo_herb_configured == OK else {}
	check("Mo presents a brief, stage-valid reaction after herb delivery",
		mo_herb_feedback.get("accepted", false)
		and mo_herb_feedback.get("topic_id") == &"herb_gathering"
		and String(mo_herb_feedback.get("text", "")).contains("辨认方法")
		and (mo_actor.get_node("ReactionBubble") as PanelContainer).visible
		and (mo_actor.get_node("ReactionBubble/ReactionText") as Label).text == mo_herb_feedback.get("text"))
	var mo_portrait := mo_actor.get_node("Portrait") as Sprite2D
	var mo_portrait_home := mo_portrait.position
	await create_timer(0.08).timeout
	check("Mo gives a brief visible nod with the herb-delivery reaction",
		mo_portrait.position.y > mo_portrait_home.y + 0.5
		and (mo_actor.get_node("ReactionBubble") as PanelContainer).visible)
	mo_actor.queue_free()
	mo_player.queue_free()
	var zhang_actor := ActorScene.instantiate() as FRMNPCPresenceActor
	var zhang_player := Node2D.new()
	root.add_child(zhang_actor)
	root.add_child(zhang_player)
	zhang_actor.global_position = Vector2(720, 350)
	zhang_player.global_position = Vector2(740, 350)
	var zhang_dummy_configured := zhang_actor.configure_presence(&"frm_char_zhang_tie", &"frm_map_shenshou_valley", &"dummy_practice", 6, zhang_player)
	var zhang_dummy_feedback: Dictionary = zhang_actor.react_to_world_activity(&"dummy_practice") if zhang_dummy_configured == OK else {}
	check("Zhang reacts to CH0006 dummy practice with the non-combat adaptation clearly stated",
		zhang_dummy_feedback.get("accepted", false)
		and zhang_dummy_feedback.get("topic_id") == &"straw_practice"
		and String(zhang_dummy_feedback.get("text", "")).contains("不是真正交手")
		and (zhang_actor.get_node("ReactionBubble") as PanelContainer).visible
		and (zhang_actor.get_node("ReactionBubble/ReactionText") as Label).text == zhang_dummy_feedback.get("text"))
	var zhang_portrait := zhang_actor.get_node("Portrait") as Sprite2D
	var zhang_portrait_home := zhang_portrait.position
	await create_timer(0.08).timeout
	check("Zhang gives a brief visible nod with the practice reaction",
		zhang_portrait.position.y > zhang_portrait_home.y + 0.5
		and (zhang_actor.get_node("ReactionBubble") as PanelContainer).visible)
	zhang_actor.queue_free()
	zhang_player.queue_free()
	await process_frame

	var actor := ActorScene.instantiate() as FRMNPCPresenceActor
	var player := Node2D.new()
	player.name = "ReactionTestPlayer"
	root.add_child(actor)
	root.add_child(player)
	actor.global_position = Vector2(300, 300)
	player.global_position = Vector2(340, 300)
	var requests: Array[FRMCharacterPrivateTopicRequest] = []
	actor.private_topic_record_requested.connect(func(request: FRMCharacterPrivateTopicRequest): requests.append(request))
	var configured := actor.configure_presence(
		&"frm_char_han_third_uncle", &"frm_map_rural_village", &"third_uncle", 1, player)
	var first: Dictionary = actor.react_to_world_activity(&"discovery") if configured == OK else {}
	var hint: Label = actor.get_node("ActionHint") as Label
	var hint_plate := actor.get_node("ActionHintPlate") as PanelContainer
	var bubble := actor.get_node("ReactionBubble") as PanelContainer
	var bubble_text := actor.get_node("ReactionBubble/ReactionText") as Label
	check("nearby source-valid discovery presents authored feedback and emits one typed private request",
		first.get("accepted", false)
		and first.get("topic_id") == &"family"
		and first.get("memory_requested", false)
		and String(first.get("text", "")).contains("溪边的旧石刻")
		and String(first.get("text", "")).contains("路还长")
		and bubble.visible
		and bubble_text.text == first.get("text")
		and bubble_text.autowrap_mode == 3
		and bubble_text.custom_minimum_size.x >= 180.0
		and not hint.visible
		and not hint_plate.visible
		and requests.size() == 1
		and requests[0].character_id == &"frm_char_han_third_uncle"
		and requests[0].map_id == &"frm_map_rural_village"
		and requests[0].location_id == &"third_uncle"
		and requests[0].chapter_number == 1
		and requests[0].topic_id == &"family")
	check("world reaction leaves private Explore state mutation to the Host listener",
		actor.interaction_session.explore_state_snapshot().get("topics_seen", []).is_empty())
	var repeated: Dictionary = actor.react_to_world_activity(&"discovery")
	check("repeated nearby activity uses deterministic local memory feedback without another request",
		repeated.get("accepted", false)
		and repeated.get("remembered", false)
		and not repeated.get("memory_requested", true)
		and repeated.get("text") == "嗯，记下就好，赶路要紧。"
		and bubble.visible
		and bubble_text.text == repeated.get("text")
		and requests.size() == 1)
	player.global_position = Vector2(700, 300)
	var out_of_range: Dictionary = actor.react_to_world_activity(&"discovery")
	check("out-of-range world activity fails closed without a private memory request",
		not out_of_range.get("accepted", true)
		and requests.size() == 1)
	await process_frame
	check("leaving range clears transient dialogue feedback and hides the interaction prompt",
		not bubble.visible and bubble_text.text.is_empty() and not hint.visible and not hint_plate.visible)
	player.global_position = Vector2(340, 300)
	var absent := ActorScene.instantiate() as FRMNPCPresenceActor
	root.add_child(absent)
	var wrong_chapter := absent.configure_presence(
		&"frm_char_han_third_uncle", &"frm_map_rural_village", &"third_uncle", 2, player)
	check("absent or wrong-chapter NPC cannot react to world activity",
		wrong_chapter == ERR_UNAVAILABLE
		and not absent.react_to_world_activity(&"discovery").get("accepted", true)
		and requests.size() == 1)
	var wrong_memory := ActorScene.instantiate() as FRMNPCPresenceActor
	root.add_child(wrong_memory)
	wrong_memory.global_position = Vector2(300, 300)
	var mo_configured := wrong_memory.configure_presence(
		&"frm_char_mo_dafu", &"frm_map_shenshou_valley", &"formula_instruction", 6, player)
	wrong_memory.profile = private_profile
	check("an otherwise valid practice event rejects a profile row with unsupported private memory",
		mo_configured == OK
		and not wrong_memory.react_to_world_activity(&"practice").get("accepted", true)
		and requests.size() == 1)
	var wrong_activity: Dictionary = actor.react_to_world_activity(&"practice")
	check("valid NPC presence still rejects an activity without an authored profile reaction",
		not wrong_activity.get("accepted", true)
		and requests.size() == 1)
	actor._advance_world_reaction(FRMNPCPresenceActor.WORLD_REACTION_SECONDS)
	actor._refresh_proximity()
	check("world feedback returns to the ordinary proximity prompt after its fixed display interval",
		not bubble.visible and bubble_text.text.is_empty()
		and hint.visible and hint_plate.visible and hint.text == actor.interaction_prompt_copy())
	actor.queue_free()
	absent.queue_free()
	wrong_memory.queue_free()
	player.queue_free()
	await process_frame


func _check_source_bounded_dialogue_and_repeat_context() -> void:
	var manager := root.get_node_or_null("DataManager")
	check("DataManager is available for save-isolation observation", manager != null)
	if manager == null:
		return
	manager.call("reset_file_data")
	var save_file: SaveFileManager = manager.call("get_file_data")
	save_file.game_data = DataGame.new()
	save_file.game_data.npc_personal_state = SAVE_SENTINEL["npc_personal_state"].duplicate(true)
	save_file.game_data.quest_state = SAVE_SENTINEL["quest_state"].duplicate(true)
	save_file.nps_activations = SAVE_SENTINEL["nps_activations"].duplicate(true)
	var npc_before: Dictionary = save_file.game_data.npc_personal_state.duplicate(true)
	var quest_before: Dictionary = save_file.game_data.quest_state.duplicate(true)
	var receipt_before: Dictionary = save_file.nps_activations.duplicate(true)

	var han = InteractionScript.new()
	han.ephemeral_only = true
	han.context_map_id = &"frm_map_rural_village"
	han.context_location_id = &"third_uncle"
	var memory_requests: Array = []
	han.private_topic_record_requested.connect(func(request: FRMCharacterPrivateTopicRequest): memory_requests.append(request))
	check("Han dialogue prepares at its source-valid opening cutoff", han.prepare_interaction(&"frm_char_han_li", 1) == OK)
	var han_opening: DialogueLine = await han.next_dialogue_line()
	var family_response: Variant = _find_response(han_opening, "family")
	var first_family: DialogueLine = await han.next_dialogue_line(family_response.next_id) if family_response != null else null
	check("first authored topic response stays within Han's known family motive",
		first_family != null and first_family.text.contains("help my family"))
	var repeat_menu: DialogueLine = await han.next_dialogue_line()
	var repeat_family: Variant = _find_response(repeat_menu, "family")
	var repeat_line: DialogueLine = await han.next_dialogue_line(repeat_family.next_id) if repeat_family != null else null
	check("repeat response changes using this scene's ephemeral Explore memory",
		repeat_line != null and repeat_line.text.contains("not forgotten") and han.has_explored("family"))
	check("private topic produces a typed, source-context request for the Integrator",
		memory_requests.size() == 2
		and memory_requests[0] is FRMCharacterPrivateTopicRequest
		and memory_requests[0].character_id == &"frm_char_han_li"
		and memory_requests[0].topic_id == &"family"
		and memory_requests[0].chapter_number == 1
		and memory_requests[0].map_id == &"frm_map_rural_village"
		and memory_requests[0].location_id == &"third_uncle")
	check("changing the source cutoff clears scene-local repeat memory",
		han.prepare_interaction(&"frm_char_han_li", 2) == OK and not han.has_explored("family"))
	var uncle: FRMCharacterInteraction = InteractionScript.new()
	uncle.ephemeral_only = true
	uncle.context_map_id = &"frm_map_rural_village"
	uncle.context_location_id = &"third_uncle"
	check("Third Uncle's visible CH0001 scene is available at the existing village target",
		uncle.prepare_interaction(&"frm_char_han_third_uncle", 1) == OK)
	var uncle_opening: DialogueLine = await uncle.next_dialogue_line()
	check("Third Uncle uses the existing speaker label instead of a name embedded in prose",
		uncle_opening != null and uncle_opening.character == "韩立三叔"
		and not uncle_opening.text.begins_with("韩立三叔"))
	check("Third Uncle responds to the family decision before offering source-bounded questions",
		uncle_opening != null
		and uncle_opening.text.contains("家里已经答应")
		and uncle_opening.text.contains("入门考验")
		and uncle_opening.responses.size() >= 3)
	var recommendation_response: Variant = _find_response(uncle_opening, "想到让我去试")
	var family_question_response: Variant = _find_response(uncle_opening, "我爹")
	check("Third Uncle's choices read as Han Li speaking directly, not third-person test prompts",
		recommendation_response != null
		and recommendation_response.text == "三叔，为什么想到让我去试？"
		and family_question_response != null
		and family_question_response.text == "我爹是怎么答应的？")
	var uncle_age_question_present := false
	if uncle_opening != null:
		for response in uncle_opening.responses:
			if response.text.contains("岁") or response.text.contains("年纪") or response.text.contains("年龄"):
				uncle_age_question_present = true
	check("Third Uncle's unsupported numeric age remains unknown and is not offered as a dialogue choice",
		uncle.current_profile != null
		and uncle.current_profile.age_certainty == &"numeric_unknown"
		and uncle.current_profile.age_exact == -1
		and uncle.current_profile.age_minimum == -1
		and uncle.current_profile.age_maximum == -1
		and not uncle_age_question_present)
	var recommendation_reply: DialogueLine = await uncle.next_dialogue_line(recommendation_response.next_id) if recommendation_response != null else null
	check("first recommendation answer describes only his new outer-member role and the entry test",
		recommendation_reply != null
		and recommendation_reply.text.contains("外门")
		and recommendation_reply.text.contains("招收内门弟子")
		and recommendation_reply.text.contains("考验")
		and not uncle.can_answer("uncle.qingniu_tavern"))
	var uncle_family_response: Variant = family_question_response
	var uncle_family_reply: DialogueLine = await uncle.next_dialogue_line(uncle_family_response.next_id) if uncle_family_response != null else null
	check("family answer follows the CH0001 father-consent event without adding future town knowledge",
		uncle_family_reply != null
		and uncle_family_reply.text.contains("告诉你爹")
		and uncle_family_reply.text.contains("答应")
		and not uncle.can_answer("uncle.qingniu_tavern"))
	var uncle_town_response: Variant = _find_response(uncle_opening, "青牛镇")
	var uncle_town_reply: DialogueLine = await uncle.next_dialogue_line(uncle_town_response.next_id) if uncle_town_response != null else null
	check("CH0001 town question keeps CH0002 tavern facts gated until arrival",
		uncle_town_reply != null
		and uncle_town_reply.text.contains("还没到青牛镇")
		and not uncle_town_reply.text.contains("客店"))
	var preexisting_wang_world: Node = get_first_node_in_group("frm_world")
	check("Wang timing test starts without another Host world", preexisting_wang_world == null)
	if preexisting_wang_world != null:
		return
	var wang_world := Node.new()
	wang_world.name = "FRMWangTimingTestWorld"
	wang_world.add_to_group("frm_world")
	var wang_campaign := CampaignStateScript.new() as FRMCampaignState
	wang_campaign.name = "FRMCampaignState"
	wang_world.add_child(wang_campaign)
	root.add_child(wang_world)
	var wang: FRMCharacterInteraction = InteractionScript.new()
	wang.ephemeral_only = true
	wang.context_map_id = &"frm_map_qingniu_town"
	wang.context_location_id = &"wang_hufa"
	check("Wang Hufa's distinct CH0002 escort conversation opens at the existing town target",
		wang.prepare_interaction(&"frm_char_wang_hufa", 2) == OK)
	var wang_opening: DialogueLine = await wang.next_dialogue_line()
	check("Wang uses the existing ASCII speaker label rather than embedding his name in prose",
		wang_opening != null and wang_opening.character == "王护法"
		and not wang_opening.text.begins_with("王护法"))
	var wang_escort_response: Variant = _find_response(wang_opening, "职责")
	var wang_escort_reply: DialogueLine = await wang.next_dialogue_line(wang_escort_response.next_id) if wang_escort_response != null else null
	check("Wang gives the direct first-person duty question a brief procedural answer",
		wang_escort_response != null and wang_escort_response.text == "我能问问你的职责吗？"
		and wang_escort_reply != null
		and wang_escort_reply.text.contains("护送")
		and wang_escort_reply.text.contains("报名参加七玄门入门试炼的孩子们")
		and wang_escort_reply.text.contains("跟紧队伍")
		and not wang.can_answer("wang.candidate_trip"))
	var wang_trip_response: Variant = _find_response(wang_opening, "彩霞山")
	var wang_trip_reply: DialogueLine = await wang.next_dialogue_line(wang_trip_response.next_id) if wang_trip_response != null else null
	check("Wang withholds CH0003 travel details before departure",
		wang_trip_response != null and wang_trip_response.text == "我到彩霞山要走多久？"
		and wang_trip_reply != null
		and wang_trip_reply.text.contains("还没上路")
		and not wang_trip_reply.text.contains("五日")
		and not wang.can_answer("wang.candidate_trip")
		and not wang.host_has_flag("frm_seven_xuan_departure_started"))
	var wang_departure_response: Variant = _find_response(wang_opening, "什么时候能出发")
	var wang_departure_reply: DialogueLine = await wang.next_dialogue_line(wang_departure_response.next_id) if wang_departure_response != null else null
	check("Wang's meet-up answer keeps the actual inn and escort order",
		wang_departure_response != null and wang_departure_response.text == "我什么时候能出发？"
		and wang_departure_reply != null
		and wang_departure_reply.text.contains("客店后院")
		and wang_departure_reply.text.contains("三叔")
		and wang_departure_reply.text.contains("歇息")
		and wang_departure_reply.text.contains("人齐")
		and not wang_departure_reply.text.contains("五日")
		and wang.has_explored("departure")
		and not wang.can_answer("wang.candidate_trip"))
	var wang_unknown_response: Variant = _find_response(wang_opening, "私下")
	var wang_unknown_reply: DialogueLine = await wang.next_dialogue_line(wang_unknown_response.next_id) if wang_unknown_response != null else null
	check("Wang refuses to invent what the uncle told him privately",
		wang_unknown_response != null and wang_unknown_response.text == "我三叔私下跟你说了什么？"
		and wang_unknown_reply != null
		and wang_unknown_reply.text.contains("没听到的话，不要自己猜"))
	var wang_repeat_opening: DialogueLine = await wang.next_dialogue_line()
	var wang_repeat_trip_response: Variant = _find_response(wang_repeat_opening, "彩霞山")
	var wang_repeat_trip_reply: DialogueLine = await wang.next_dialogue_line(wang_repeat_trip_response.next_id) if wang_repeat_trip_response != null else null
	check("Wang's repeated CH0002 route answer stays before the journey",
		wang_repeat_trip_response != null
		and wang_repeat_trip_reply != null
		and wang_repeat_trip_reply.text.contains("队伍还没出镇")
		and not wang_repeat_trip_reply.text.contains("这一路已经走完")
		and not wang_repeat_trip_reply.text.contains("五日")
		and not wang.can_answer("wang.candidate_trip")
		and not wang.host_has_flag("frm_seven_xuan_departure_started"))
	var wang_repeat_menu: DialogueLine = await wang.next_dialogue_line()
	var wang_repeat_departure_response: Variant = _find_response(wang_repeat_menu, "什么时候能出发")
	var wang_repeat_departure: DialogueLine = await wang.next_dialogue_line(wang_repeat_departure_response.next_id) if wang_repeat_departure_response != null else null
	check("Wang's repeated meet-up answer stays procedural and source-bounded",
		wang_repeat_departure != null
		and wang_repeat_departure.text.contains("安顿妥当后")
		and wang_repeat_departure.text.contains("带队出镇")
		and not wang_repeat_departure.text.contains("五日"))

	var wang_ch3_before_departure: FRMCharacterInteraction = InteractionScript.new()
	wang_ch3_before_departure.ephemeral_only = true
	wang_ch3_before_departure.context_map_id = &"frm_map_qingniu_town"
	wang_ch3_before_departure.context_location_id = &"wang_hufa"
	var wang_ch3_ready := wang_ch3_before_departure.prepare_interaction(&"frm_char_wang_hufa", 3) == OK
	var wang_ch3_opening: DialogueLine = await wang_ch3_before_departure.next_dialogue_line() if wang_ch3_ready else null
	var wang_ch3_trip: Variant = _find_response(wang_ch3_opening, "彩霞山")
	var wang_ch3_predeparture_reply: DialogueLine = await wang_ch3_before_departure.next_dialogue_line(wang_ch3_trip.next_id) if wang_ch3_trip != null else null
	check("CH0003 knowledge alone cannot claim the Host has departed",
		wang_ch3_ready
		and wang_ch3_before_departure.can_answer("wang.candidate_trip")
		and not wang_ch3_before_departure.host_has_flag("frm_seven_xuan_departure_started")
		and wang_ch3_predeparture_reply != null
		and wang_ch3_predeparture_reply.text.contains("还没上路")
		and not wang_ch3_predeparture_reply.text.contains("五日"))
	var wang_ch3_repeat_opening: DialogueLine = await wang_ch3_before_departure.next_dialogue_line()
	var wang_ch3_repeat_trip: Variant = _find_response(wang_ch3_repeat_opening, "彩霞山")
	var wang_ch3_repeat_predeparture: DialogueLine = await wang_ch3_before_departure.next_dialogue_line(wang_ch3_repeat_trip.next_id) if wang_ch3_repeat_trip != null else null
	check("CH0003 repeated question also waits for the Host departure flag",
		wang_ch3_repeat_predeparture != null
		and wang_ch3_repeat_predeparture.text.contains("队伍还没出镇")
		and not wang_ch3_repeat_predeparture.text.contains("五日"))

	wang_campaign.set_flag("frm_seven_xuan_departure_started")
	var wang_ch3_after_departure: FRMCharacterInteraction = InteractionScript.new()
	wang_ch3_after_departure.ephemeral_only = true
	wang_ch3_after_departure.context_map_id = &"frm_map_qingniu_town"
	wang_ch3_after_departure.context_location_id = &"wang_hufa"
	var wang_ch3_departed_ready := wang_ch3_after_departure.prepare_interaction(&"frm_char_wang_hufa", 3) == OK
	var wang_ch3_departed_opening: DialogueLine = await wang_ch3_after_departure.next_dialogue_line() if wang_ch3_departed_ready else null
	var wang_ch3_departed_trip: Variant = _find_response(wang_ch3_departed_opening, "彩霞山")
	var wang_ch3_departed_reply: DialogueLine = await wang_ch3_after_departure.next_dialogue_line(wang_ch3_departed_trip.next_id) if wang_ch3_departed_trip != null else null
	check("after the Host departure flag, Wang answers with his sourced CH0003 five-day journey fact",
		wang_ch3_departed_ready
		and wang_ch3_after_departure.can_answer("wang.candidate_trip")
		and wang_ch3_after_departure.host_has_flag("frm_seven_xuan_departure_started")
		and wang_ch3_departed_reply != null
		and wang_ch3_departed_reply.text.contains("五日路程")
		and wang_ch3_departed_reply.text.contains("抵达彩霞山"))
	var wang_ch3_repeat_departed_opening: DialogueLine = await wang_ch3_after_departure.next_dialogue_line()
	var wang_ch3_repeat_departed_trip: Variant = _find_response(wang_ch3_repeat_departed_opening, "彩霞山")
	var wang_ch3_repeat_departed_reply: DialogueLine = await wang_ch3_after_departure.next_dialogue_line(wang_ch3_repeat_departed_trip.next_id) if wang_ch3_repeat_departed_trip != null else null
	check("CH0003 repeat uses the same sourced travel answer only after Host departure",
		wang_ch3_repeat_departed_reply != null
		and wang_ch3_repeat_departed_reply.text.contains("五日路程")
		and wang_ch3_repeat_departed_reply.text.contains("抵达彩霞山"))
	wang_world.queue_free()
	await process_frame
	var yue_early: FRMCharacterInteraction = InteractionScript.new()
	yue_early.ephemeral_only = true
	yue_early.context_map_id = &"frm_map_caixia_intake_route"
	yue_early.context_location_id = &"gate_briefing"
	check("Yue's intake briefing route is available before the trial starts",
		yue_early.prepare_interaction(&"frm_char_yue_tangzhu", 3) == OK)
	var yue_early_opening: DialogueLine = await yue_early.next_dialogue_line()
	check("Yue's CH0003 greeting keeps the briefing ahead of the route",
		yue_early_opening != null
		and yue_early_opening.text.contains("试路的起点")
		and yue_early_opening.text.contains("先听山门说明")
		and not yue_early_opening.text.contains("规矩已经说明"))
	var yue_early_result_response: Variant = _find_response(yue_early_opening, "谁通过")
	var yue_early_result: DialogueLine = await yue_early.next_dialogue_line(yue_early_result_response.next_id) if yue_early_result_response != null else null
	check("Yue does not announce CH0005 placements during the CH0003 briefing",
		yue_early_result != null
		and yue_early_result.text.contains("结果还没有公布")
		and not yue_early.can_answer("yue.placements"))
	var yue_early_route_response: Variant = _find_response(yue_early_opening, "攀山路线")
	var yue_early_route_reply: DialogueLine = await yue_early.next_dialogue_line(yue_early_route_response.next_id) if yue_early_route_response != null else null
	var yue_repeat_opening: DialogueLine = await yue_early.next_dialogue_line()
	var yue_repeat_route_response: Variant = _find_response(yue_repeat_opening, "攀山路线")
	var yue_repeat_route_reply: DialogueLine = await yue_early.next_dialogue_line(yue_repeat_route_response.next_id) if yue_repeat_route_response != null else null
	check("Yue's repeated CH0003 route answer does not reveal the later trial details",
		yue_early_route_reply != null
		and yue_repeat_route_reply != null
		and yue_repeat_route_reply.text.contains("试路还没开始")
		and not yue_repeat_route_reply.text.contains("竹坡")
		and not yue_repeat_route_reply.text.contains("绳索")
		and not yue_early.can_answer("yue.challenge"))
	var yue_at_results: FRMCharacterInteraction = InteractionScript.new()
	yue_at_results.ephemeral_only = true
	yue_at_results.context_map_id = &"frm_map_caixia_intake_route"
	yue_at_results.context_location_id = &"noon_cutoff"
	check("Yue's results conversation is available at its CH0005 route cutoff",
		yue_at_results.prepare_interaction(&"frm_char_yue_tangzhu", 5) == OK
		and yue_at_results.can_answer("yue.placements"))
	var yue_results_opening: DialogueLine = await yue_at_results.next_dialogue_line()
	check("Yue's CH0005 opening acknowledges the noon cutoff and announced result",
		yue_results_opening != null
		and yue_results_opening.text.contains("午时已到")
		and yue_results_opening.text.contains("已经公布"))
	var yue_result_response: Variant = _find_response(yue_results_opening, "谁通过")
	var yue_result_reply: DialogueLine = await yue_at_results.next_dialogue_line(yue_result_response.next_id) if yue_result_response != null else null
	check("Yue's formal answer distinguishes the seven qualifiers from the two named disciples",
		yue_result_reply != null
		and yue_result_reply.text.contains("合格的共七人")
		and yue_result_reply.text.contains("另有安排")
		and yue_result_reply.text.contains("记名弟子")
		and yue_result_reply.text.contains("半年后再考核"))
	var yue_npc_state_before: Dictionary = save_file.game_data.npc_personal_state.duplicate(true)
	var yue_saved_memory: FRMCharacterInteraction = InteractionScript.new()
	yue_saved_memory.persist_immediately = false
	yue_saved_memory.context_map_id = &"frm_map_caixia_intake_route"
	yue_saved_memory.context_location_id = &"gate_briefing"
	check("Yue's existing placements Explore topic can be recorded before results exist",
		yue_saved_memory.prepare_interaction(&"frm_char_yue_tangzhu", 3) == OK)
	var yue_saved_early_opening: DialogueLine = await yue_saved_memory.next_dialogue_line()
	var yue_saved_early_choice: Variant = _find_response(yue_saved_early_opening, "谁通过")
	var yue_saved_early_reply: DialogueLine = await yue_saved_memory.next_dialogue_line(yue_saved_early_choice.next_id) if yue_saved_early_choice != null else null
	var yue_saved_state: Dictionary = save_file.game_data.npc_personal_state.get("frm_char_yue_tangzhu", {}).get("frm_character_explore", {})
	check("CH0003 placement question keeps its existing topic ID and first-seen cutoff",
		yue_saved_early_reply != null
		and yue_saved_early_reply.text.contains("结果还没有公布")
		and yue_saved_state.get("topics_seen", []).has("placements")
		and yue_saved_state.get("topic_first_seen_at", {}).get("placements", 0) == 3)
	yue_saved_memory.context_location_id = &"noon_cutoff"
	check("persisted CH0003 Explore memory does not block the CH0005 result fact",
		yue_saved_memory.prepare_interaction(&"frm_char_yue_tangzhu", 5) == OK
		and yue_saved_memory.has_explored("placements")
		and yue_saved_memory.can_answer("yue.placements"))
	var yue_saved_results_opening: DialogueLine = await yue_saved_memory.next_dialogue_line()
	var yue_saved_results_choice: Variant = _find_response(yue_saved_results_opening, "谁通过")
	var yue_saved_results_reply: DialogueLine = await yue_saved_memory.next_dialogue_line(yue_saved_results_choice.next_id) if yue_saved_results_choice != null else null
	check("CH0005 placement answer reveals the detailed result despite earlier Explore memory",
		yue_saved_results_reply != null
		and yue_saved_results_reply.text.contains("合格的共七人")
		and yue_saved_results_reply.text.contains("张铁先留下作记名弟子"))
	save_file.game_data.npc_personal_state = yue_npc_state_before
	var zhang_early: FRMCharacterInteraction = InteractionScript.new()
	zhang_early.ephemeral_only = true
	zhang_early.context_map_id = &"frm_map_shenshou_valley"
	zhang_early.context_location_id = &"zhang_tie_meal"
	check("Zhang keeps his group-practice response closed before the CH0006 lesson cutoff",
		zhang_early.prepare_interaction(&"frm_char_zhang_tie", 5) == OK
		and not zhang_early.can_answer("zhang_tie.group_lessons"))
	var zhang_early_opening: DialogueLine = await zhang_early.next_dialogue_line()
	var zhang_early_training_response: Variant = _find_response(zhang_early_opening, "接下来还想怎么练")
	var zhang_early_training_reply: DialogueLine = await zhang_early.next_dialogue_line(zhang_early_training_response.next_id) if zhang_early_training_response != null else null
	check("Zhang's earlier answer does not reveal the later stance and straw-figure lessons",
		zhang_early_training_reply != null
		and zhang_early_training_reply.text.contains("等师傅安排")
		and not zhang_early_training_reply.text.contains("站桩")
		and not zhang_early_training_reply.text.contains("草人"))
	var zhang_at_lesson: FRMCharacterInteraction = InteractionScript.new()
	zhang_at_lesson.ephemeral_only = true
	zhang_at_lesson.context_map_id = &"frm_map_shenshou_valley"
	zhang_at_lesson.context_location_id = &"zhang_tie_meal"
	check("Zhang's practice invitation opens at his existing CH0006 valley route",
		zhang_at_lesson.prepare_interaction(&"frm_char_zhang_tie", 6) == OK
		and zhang_at_lesson.can_answer("zhang_tie.group_lessons"))
	var zhang_lesson_opening: DialogueLine = await zhang_at_lesson.next_dialogue_line()
	var zhang_unknown_question: Variant = _find_response(zhang_lesson_opening, "墨大夫没告诉")
	var zhang_end_conversation: Variant = _find_response(zhang_lesson_opening, "结束交谈")
	check("Zhang's CH0006 compact menu parses both goto options without exposing Dialogue Manager syntax",
		zhang_unknown_question != null
		and zhang_end_conversation != null
		and not zhang_unknown_question.text.contains("=>")
		and not zhang_end_conversation.text.contains("=>")
		and not zhang_unknown_question.next_id.is_empty()
		and not zhang_end_conversation.next_id.is_empty())
	var zhang_unknown_reply: DialogueLine = await zhang_at_lesson.next_dialogue_line(zhang_unknown_question.next_id) if zhang_unknown_question != null else null
	check("Zhang's unknown-question option reaches his bounded authored response",
		zhang_unknown_reply != null
		and zhang_unknown_reply.text.contains("墨大夫没跟我说的事"))
	var zhang_training_response: Variant = _find_response(zhang_lesson_opening, "接下来还想怎么练")
	var zhang_training_reply: DialogueLine = await zhang_at_lesson.next_dialogue_line(zhang_training_response.next_id) if zhang_training_response != null else null
	check("Zhang turns the shared source-grounded lesson into an energetic invitation",
		zhang_training_reply != null
		and zhang_training_reply.text.contains("叹气也补不回来")
		and zhang_training_reply.text.contains("站桩")
		and zhang_training_reply.text.contains("草人")
		and zhang_training_reply.text.contains("一道")
		and zhang_training_reply.responses.size() == 2)
	var zhang_join_response: Variant = _find_response(zhang_training_reply, "一道练")
	var zhang_join_reply: DialogueLine = await zhang_at_lesson.next_dialogue_line(zhang_join_response.next_id) if zhang_join_response != null else null
	check("accepting Zhang's invitation receives a route-aware acknowledgment before the Mo assignment",
		zhang_join_reply != null
		and zhang_join_reply.text.contains("墨大夫交代的差事办完")
		and zhang_join_reply.text.contains("草人那边练"))
	var zhang_defer: FRMCharacterInteraction = InteractionScript.new()
	zhang_defer.ephemeral_only = true
	zhang_defer.context_map_id = &"frm_map_shenshou_valley"
	zhang_defer.context_location_id = &"zhang_tie_meal"
	zhang_defer.prepare_interaction(&"frm_char_zhang_tie", 6)
	var zhang_defer_opening: DialogueLine = await zhang_defer.next_dialogue_line()
	var zhang_defer_prompt_response: Variant = _find_response(zhang_defer_opening, "接下来还想怎么练")
	var zhang_defer_prompt: DialogueLine = await zhang_defer.next_dialogue_line(zhang_defer_prompt_response.next_id) if zhang_defer_prompt_response != null else null
	var zhang_defer_response: Variant = _find_response(zhang_defer_prompt, "先去听墨大夫安排")
	var zhang_defer_reply: DialogueLine = await zhang_defer.next_dialogue_line(zhang_defer_response.next_id) if zhang_defer_response != null else null
	check("choosing to hear Mo's instructions gets a distinct practical acknowledgment from Zhang",
		zhang_defer_reply != null
		and zhang_defer_reply.text.contains("先去听墨大夫安排")
		and zhang_defer_reply.text.contains("差事办完再练"))
	var context_variation: FRMCharacterInteraction = InteractionScript.new()
	context_variation.ephemeral_only = true
	context_variation.context_map_id = &"frm_map_rural_village"
	context_variation.context_location_id = &"third_uncle"
	check("a fresh scene context starts without Explore memory",
		context_variation.prepare_interaction(&"frm_char_han_li", 1) == OK
		and context_variation.record_explore("family"))
	context_variation.context_location_id = &"different_scene"
	check("repeat memory does not leak across map-target context changes",
		context_variation.prepare_interaction(&"frm_char_han_li", 1) == OK
		and not context_variation.has_explored("family"))

	var mo_early: FRMCharacterInteraction = InteractionScript.new()
	mo_early.ephemeral_only = true
	check("Mo's early chapter dialogue loads from its existing resource", mo_early.prepare_interaction(&"frm_char_mo_dafu", 5) == OK)
	var early_opening: DialogueLine = await mo_early.next_dialogue_line()
	var confession_response: Variant = _find_response(early_opening, "身世")
	var early_reply: DialogueLine = await mo_early.next_dialogue_line(confession_response.next_id) if confession_response != null else null
	check("early Mo cannot answer with his later self-reported age", early_reply != null and early_reply.text.contains("还没有告诉你"))
	check("early Mo does not expose the later ritual revelation",
		not mo_early.can_answer("mo.body_transfer_revealed"))
	var mo_pre_layer: FRMCharacterInteraction = InteractionScript.new()
	mo_pre_layer.ephemeral_only = true
	mo_pre_layer.context_map_id = &"frm_map_shenshou_valley"
	mo_pre_layer.context_location_id = &"first_layer"
	check("pre-layer Mo conversation remains available at its existing CH0009 target",
		mo_pre_layer.prepare_interaction(&"frm_char_mo_dafu", 9) == OK
		and not mo_pre_layer.host_has_flag("frm_first_layer_passed"))
	var early_menu: DialogueLine = await mo_pre_layer.next_dialogue_line()
	var early_instruction_response: Variant = _find_response(early_menu, "准许学些什么")
	var early_instruction_reply: DialogueLine = await mo_pre_layer.next_dialogue_line(early_instruction_response.next_id) if early_instruction_response != null else null
	check("before first-layer completion, Mo keeps his existing basic-lessons answer",
		early_instruction_reply != null
		and early_instruction_reply.text.contains("基础功课")
		and not early_instruction_reply.text.contains("第一层已过"))
	var mo_npc_state_before: Dictionary = save_file.game_data.npc_personal_state.duplicate(true)
	var mo_formula_revisit: FRMCharacterInteraction = InteractionScript.new()
	mo_formula_revisit.persist_immediately = false
	mo_formula_revisit.context_map_id = &"frm_map_shenshou_valley"
	mo_formula_revisit.context_location_id = &"mo_intro"
	check("Mo's CH0005 formula question remains before the lesson",
		mo_formula_revisit.prepare_interaction(&"frm_char_mo_dafu", 5) == OK)
	var mo_formula_early_opening: DialogueLine = await mo_formula_revisit.next_dialogue_line()
	var mo_formula_early_choice: Variant = _find_response(mo_formula_early_opening, "无名口诀")
	var mo_formula_early_reply: DialogueLine = await mo_formula_revisit.next_dialogue_line(mo_formula_early_choice.next_id) if mo_formula_early_choice != null else null
	check("Mo's early answer does not claim the formula was taught",
		mo_formula_early_reply != null
		and mo_formula_early_reply.text.contains("还没开始教"))
	var mo_formula_early_repeat_opening: DialogueLine = await mo_formula_revisit.next_dialogue_line()
	var mo_formula_early_repeat_choice: Variant = _find_response(mo_formula_early_repeat_opening, "无名口诀")
	var mo_formula_early_repeat_reply: DialogueLine = await mo_formula_revisit.next_dialogue_line(mo_formula_early_repeat_choice.next_id) if mo_formula_early_repeat_choice != null else null
	check("Mo's repeated CH0005 question still stays before the formula lesson",
		mo_formula_early_repeat_reply != null
		and mo_formula_early_repeat_reply.text.contains("还没开始教")
		and not mo_formula_early_repeat_reply.text.contains("教过的口诀"))
	mo_formula_revisit.context_location_id = &"medicine_study"
	check("Mo's existing CH0005 Explore memory survives into the CH0006 study scene",
		mo_formula_revisit.prepare_interaction(&"frm_char_mo_dafu", 6) == OK
		and mo_formula_revisit.has_explored("formula"))
	mo_formula_revisit.context_location_id = &"formula_instruction"
	check("Mo's formula-instruction anchor retains its source fact and existing Explore memory",
		mo_formula_revisit.prepare_interaction(&"frm_char_mo_dafu", 6) == OK
		and mo_formula_revisit.can_answer("mo.formula_lessons")
		and mo_formula_revisit.has_explored("formula"))
	save_file.game_data.npc_personal_state = mo_npc_state_before
	var mo_returned: FRMCharacterInteraction = InteractionScript.new()
	mo_returned.ephemeral_only = true
	check("Mo's later source cutoff remains dialogue-available", mo_returned.prepare_interaction(&"frm_char_mo_dafu", 30) == OK)
	var later_opening: DialogueLine = await mo_returned.next_dialogue_line()
	check("CH0030 Mo keeps a Valley-appropriate opening instead of the Peak weapon refusal",
		later_opening != null and later_opening.text.contains("说吧") and not later_opening.text.contains("赤水峰"))
	var later_confession_response: Variant = _find_response(later_opening, "身世")
	var later_reply: DialogueLine = await mo_returned.next_dialogue_line(later_confession_response.next_id) if later_confession_response != null else null
	check("the existing Mo dialogue reveals his age only at its source cutoff",
		later_reply != null and later_reply.text.contains("三十七") and not later_reply.text.contains("夺取你的身体"))
	check("the ritual revelation remains unavailable before chapter 55",
		mo_returned.prepare_interaction(&"frm_char_mo_dafu", 54) == OK
		and not mo_returned.can_answer("mo.body_transfer_revealed"))
	check("the ritual revelation becomes knowable only at its existing source chapter",
		mo_returned.prepare_interaction(&"frm_char_mo_dafu", 55) == OK
		and mo_returned.can_answer("mo.body_transfer_revealed"))
	check("ephemeral dialogue leaves private save, quest and NPS receipt state unchanged",
		save_file.game_data.npc_personal_state == npc_before
		and save_file.game_data.quest_state == quest_before
		and save_file.nps_activations == receipt_before)

	var distinct_openings: Dictionary = {}
	var valid_routes := [
		[&"frm_char_han_third_uncle", &"frm_map_rural_village", &"third_uncle", 1],
		[&"frm_char_wang_hufa", &"frm_map_qingniu_town", &"wang_hufa", 2],
		[&"frm_char_yue_tangzhu", &"frm_map_caixia_intake_route", &"gate_briefing", 3],
		[&"frm_char_zhang_tie", &"frm_map_shenshou_valley", &"zhang_tie_meal", 6],
		[&"frm_char_mo_dafu", &"frm_map_shenshou_valley", &"mo_intro", 5],
		[&"frm_char_li_feiyu", &"u3_frm_map_caixia_gate_cliff", &"find_li_at_stream", 21],
	]
	for route: Array in valid_routes:
		var interaction = InteractionScript.new()
		interaction.ephemeral_only = true
		interaction.context_map_id = route[1]
		interaction.context_location_id = route[2]
		var error: Error = interaction.prepare_interaction(route[0], route[3])
		var opening: DialogueLine = await interaction.next_dialogue_line() if error == OK else null
		check("existing authored opening dialogue resolves for " + String(route[0]),
			error == OK and opening != null and opening.responses.size() >= 1)
		if opening != null:
			distinct_openings[opening.text] = true
			var farewell: Variant = _find_response(opening, "结束交谈")
			check("player-facing farewell label is readable for " + String(route[0]),
				farewell != null and farewell.text.strip_edges() == "结束交谈。" and not farewell.text.contains("=>"))
	check("existing cast has distinct source-bounded opening voices", distinct_openings.size() == valid_routes.size())
	check("dialogue responses do not persist into Host-owned save fields",
		save_file.game_data.npc_personal_state == npc_before
		and save_file.game_data.quest_state == quest_before
		and save_file.nps_activations == receipt_before)


func _check_li_threat_followup_dialogue() -> void:
	var existing_world: Node = get_first_node_in_group("frm_world")
	check("Li follow-up fixture has an isolated Host flag source", existing_world == null)
	if existing_world != null:
		return
	var test_world := Node.new()
	test_world.add_to_group("frm_world")
	var campaign := CampaignStateScript.new() as FRMCampaignState
	campaign.name = "FRMCampaignState"
	test_world.add_child(campaign)
	root.add_child(test_world)
	var session: FRMCharacterInteraction = InteractionScript.new()
	session.ephemeral_only = true
	session.context_map_id = &"u3_frm_map_caixia_gate_cliff"
	session.context_location_id = &"find_li_at_stream"
	var before_result: Dictionary = await _read_li_threat_followup(session)
	var before_reply: DialogueLine = before_result.get("reply") as DialogueLine
	check("before the fixed CH0021 threat event, Li does not claim it happened",
		not campaign.has_flag("frm_li_threat_survived")
		and before_reply != null
		and before_reply.text.contains("溪边的事还没到时候"))
	campaign.set_flag("frm_li_threat_survived")
	var first_result: Dictionary = await _read_li_threat_followup(session)
	var first_reply: DialogueLine = first_result.get("reply") as DialogueLine
	check("after the event, Li acknowledges only the fixed shallow injury and Han's non-response",
		_find_response(first_result.get("opening") as DialogueLine, "提起颈侧的浅伤") != null
		and first_reply != null
		and first_reply.text.contains("颈侧的伤不深")
		and first_reply.text.contains("你没有还手"))
	var repeat_result: Dictionary = await _read_li_threat_followup(session)
	var repeat_reply: DialogueLine = repeat_result.get("reply") as DialogueLine
	check("Li's repeat response keeps the encounter non-combat and bounded",
		repeat_reply != null
		and repeat_reply.text.contains("别把刚才当作一场比试")
		and repeat_reply.text.contains("事情已经过去了"))
	campaign.set_flag("frm_four_years_later")
	var later_session: FRMCharacterInteraction = InteractionScript.new()
	later_session.ephemeral_only = true
	later_session.context_map_id = &"u3_frm_map_li_chang_courtyard"
	later_session.context_location_id = &"observe_li_and_girl"
	var later_first_result: Dictionary = await _read_li_threat_followup(later_session, 69)
	var later_first_reply: DialogueLine = later_first_result.get("reply") as DialogueLine
	check("Li's CH0069 first response refers to the old threat as a past event",
		later_first_reply != null
		and later_first_reply.text.contains("那次是我先动的刀")
		and not later_first_reply.text.contains("方才"))
	var later_repeat_result: Dictionary = await _read_li_threat_followup(later_session, 69)
	var later_repeat_reply: DialogueLine = later_repeat_result.get("reply") as DialogueLine
	check("Li's CH0069 repeat response also avoids implying the threat just happened",
		later_repeat_reply != null
		and later_repeat_reply.text.contains("别把那次当作一场比试")
		and not later_repeat_reply.text.contains("刚才"))
	test_world.queue_free()
	await process_frame


func _check_li_spies_report_reaction_dialogue() -> void:
	var existing_world: Node = get_first_node_in_group("frm_world")
	check("Li spy-report reaction fixture has an isolated Host flag source", existing_world == null)
	if existing_world != null:
		return
	var test_world := Node.new()
	test_world.name = "FRMLiSpyReportReactionTestWorld"
	test_world.add_to_group("frm_world")
	var campaign := CampaignStateScript.new() as FRMCampaignState
	campaign.name = "FRMCampaignState"
	test_world.add_child(campaign)
	root.add_child(test_world)
	var before_report := InteractionScript.new() as FRMCharacterInteraction
	before_report.ephemeral_only = true
	before_report.context_map_id = &"u3_frm_map_hidden_pool"
	before_report.context_location_id = &"enter_hidden_ravine"
	var before_ready := before_report.prepare_interaction(&"frm_char_li_feiyu", 41) == OK
	var before_opening: DialogueLine = await before_report.next_dialogue_line() if before_ready else null
	var before_question: Variant = _find_response(before_opening, "问他准备如何处置这条线索")
	check("Li's report reaction stays unavailable until the existing Host report flag is set",
		before_ready
		and not campaign.has_flag("frm_spies_reported_to_li")
		and not before_report.host_can_ask_li_about_spy_report()
		and (before_question == null or not before_question.is_allowed))
	campaign.set_flag("frm_spies_reported_to_li")
	var li := InteractionScript.new() as FRMCharacterInteraction
	li.ephemeral_only = true
	li.context_map_id = &"u3_frm_map_hidden_pool"
	li.context_location_id = &"enter_hidden_ravine"
	var li_ready := li.prepare_interaction(&"frm_char_li_feiyu", 41) == OK
	var opening: DialogueLine = await li.next_dialogue_line() if li_ready else null
	var reaction_question: Variant = _find_response(opening, "问他准备如何处置这条线索")
	var campaign_before_reply := campaign.get_data().duplicate(true)
	var first_reply: DialogueLine = await li.next_dialogue_line(reaction_question.next_id) \
		if reaction_question != null and reaction_question.is_allowed else null
	check("Li accepts responsibility for checking Han's CH0041 spy lead and acknowledges the trust",
		li_ready
		and li.host_can_ask_li_about_spy_report()
		and reaction_question != null and reaction_question.is_allowed
		and first_reply != null
		and first_reply.text.contains("这条线索我会查")
		and first_reply.text.contains("我记下这份情")
		and first_reply.text.contains("门里的事我去办")
		and not li.can_answer("li.spies_captured")
		and not first_reply.text.contains("护法")
		and campaign.get_data() == campaign_before_reply
		and li.has_explored("spies_report_reaction"))
	var repeat_opening: DialogueLine = await li.next_dialogue_line()
	var repeat_question: Variant = _find_response(repeat_opening, "问他准备如何处置这条线索")
	var repeat_reply: DialogueLine = await li.next_dialogue_line(repeat_question.next_id) \
		if repeat_question != null and repeat_question.is_allowed else null
	check("Li's repeat answer keeps the lead with him without claiming the later capture",
		repeat_question != null and repeat_question.is_allowed
		and repeat_reply != null
		and repeat_reply.text.contains("门里的事我会查")
		and not repeat_reply.text.contains("抓到")
		and campaign.get_data() == campaign_before_reply)
	campaign.set_flag("frm_sixth_layer_reached")
	var later_opening: DialogueLine = await li.next_dialogue_line()
	var later_question: Variant = _find_response(later_opening, "问他准备如何处置这条线索")
	check("Li's pending spy-investigation answer closes after the CH0043 return milestone",
		not li.host_can_ask_li_about_spy_report()
		and (later_question == null or not later_question.is_allowed))
	var off_route := InteractionScript.new() as FRMCharacterInteraction
	off_route.ephemeral_only = true
	off_route.context_map_id = &"u3_frm_map_hidden_pool"
	off_route.context_location_id = &"study_li_manuals"
	var off_route_ready := off_route.prepare_interaction(&"frm_char_li_feiyu", 41) == OK
	var off_route_opening: DialogueLine = await off_route.next_dialogue_line() if off_route_ready else null
	check("Li's spy-report response is bound to the existing ravine-entry route point",
		off_route_ready
		and not off_route.host_can_ask_li_about_spy_report()
		and (
			_find_response(off_route_opening, "问他准备如何处置这条线索") == null
			or not _find_response(off_route_opening, "问他准备如何处置这条线索").is_allowed
		))
	test_world.queue_free()
	await process_frame


func _check_yue_post_briefing_reaction() -> void:
	var existing_world: Node = get_first_node_in_group("frm_world")
	check("Yue post-briefing dialogue uses an isolated Host flag source", existing_world == null)
	if existing_world != null:
		return
	var test_world := Node.new()
	test_world.name = "FRMTestWorld"
	test_world.add_to_group("frm_world")
	var campaign := CampaignStateScript.new() as FRMCampaignState
	campaign.name = "FRMCampaignState"
	test_world.add_child(campaign)
	root.add_child(test_world)
	campaign.set_flag("frm_gate_briefing")

	var yue: FRMCharacterInteraction = InteractionScript.new()
	yue.ephemeral_only = true
	yue.context_map_id = &"frm_map_caixia_intake_route"
	yue.context_location_id = &"gate_briefing"
	var prepared := yue.prepare_interaction(&"frm_char_yue_tangzhu", 3) == OK
	check("Yue remains available at her CH0003 briefing marker after the Host records the briefing", prepared and yue.host_has_flag("frm_gate_briefing"))
	check("the post-briefing CH0003 check still withholds later route and placement facts",
		prepared and not yue.can_answer("yue.challenge") and not yue.can_answer("yue.placements"))
	var opening: DialogueLine = await yue.next_dialogue_line() if prepared else null
	check("Yue acknowledges that the player already heard the briefing",
		opening != null and opening.text.contains("说明也听过") and not opening.text.contains("先听山门说明"))
	var result_response: Variant = _find_response(opening, "谁通过")
	var result_reply: DialogueLine = await yue.next_dialogue_line(result_response.next_id) if result_response != null else null
	check("Yue keeps CH0005 placements unavailable after the CH0003 briefing",
		result_reply != null and result_reply.text.contains("结果还没有公布") and not yue.can_answer("yue.placements"))
	var menu_after_result: DialogueLine = await yue.next_dialogue_line()
	var route_response: Variant = _find_response(menu_after_result, "攀山路线")
	var route_reply: DialogueLine = await yue.next_dialogue_line(route_response.next_id) if route_response != null else null
	check("Yue's reachable CH0003 route reply acknowledges the briefing and points to the existing markers",
		route_reply != null
		and route_reply.text.contains("说明已经听过")
		and route_reply.text.contains("路标")
		and route_reply.text.contains("午时收队")
		and not route_reply.text.contains("试路还没开始")
		and not route_reply.text.contains("竹坡")
		and not route_reply.text.contains("绳索"))
	var repeat_menu: DialogueLine = await yue.next_dialogue_line()
	var repeat_route_response: Variant = _find_response(repeat_menu, "攀山路线")
	var repeat_route_reply: DialogueLine = await yue.next_dialogue_line(repeat_route_response.next_id) if repeat_route_response != null else null
	check("Yue's repeated post-briefing route reply keeps the same timing and knowledge boundary",
		repeat_route_reply != null
		and repeat_route_reply.text.contains("说明已经听过")
		and repeat_route_reply.text.contains("午时收队")
		and not repeat_route_reply.text.contains("试路还没开始")
		and not repeat_route_reply.text.contains("竹坡")
		and not repeat_route_reply.text.contains("绳索"))
	test_world.queue_free()
	await process_frame


func _read_li_threat_followup(session: FRMCharacterInteraction, chapter_number: int = 21) -> Dictionary:
	var prepared := session.prepare_interaction(&"frm_char_li_feiyu", chapter_number) == OK
	var opening: DialogueLine = await session.next_dialogue_line() if prepared else null
	var response: Variant = _find_response(opening, "提起颈侧的浅伤")
	var reply: DialogueLine = await session.next_dialogue_line(response.next_id) if response != null else null
	return {"opening": opening, "reply": reply}


func _check_zhang_medicine_task_dialogue() -> void:
	var existing_world: Node = get_first_node_in_group("frm_world")
	check("Zhang task-state dialogue fixture starts without another Host", existing_world == null)
	if existing_world != null:
		return
	var test_world := Node.new()
	test_world.add_to_group("frm_world")
	var campaign := CampaignStateScript.new() as FRMCampaignState
	campaign.name = "FRMCampaignState"
	test_world.add_child(campaign)
	root.add_child(test_world)
	campaign.set_flag("frm_medicine_studied")
	var zhang := InteractionScript.new()
	zhang.ephemeral_only = true
	zhang.context_map_id = &"frm_map_shenshou_valley"
	zhang.context_location_id = &"zhang_tie_meal"
	check("Zhang's medicine follow-up stays at his existing CH0006 route",
		zhang.prepare_interaction(&"frm_char_zhang_tie", 6) == OK
		and zhang.host_has_flag("frm_medicine_studied")
		and not zhang.host_has_flag("frm_basic_dummy_practice"))
	var opening: DialogueLine = await zhang.next_dialogue_line()
	var response: Variant = _find_response(opening, "接下来还想怎么练")
	var reply: DialogueLine = await zhang.next_dialogue_line(response.next_id) if response != null else null
	check("after Mo checks the herbs, Zhang points Han toward the current straw-practice objective",
		reply != null
		and reply.text.contains("墨大夫看过药草")
		and reply.text.contains("草人处")
		and reply.text.contains("站桩练扎实")
		and reply.responses.is_empty())
	campaign.set_flag("frm_basic_dummy_practice")
	var practice_snapshot: Dictionary = campaign.get_data().duplicate(true)
	var after_basic_practice: FRMCharacterInteraction = InteractionScript.new()
	after_basic_practice.ephemeral_only = true
	after_basic_practice.context_map_id = &"frm_map_shenshou_valley"
	after_basic_practice.context_location_id = &"zhang_tie_meal"
	check("Zhang's Q topic remains available after the Host completes the straw practice",
		after_basic_practice.prepare_interaction(&"frm_char_zhang_tie", 6) == OK
		and after_basic_practice.host_has_flag("frm_basic_dummy_practice"))
	var after_practice_opening: DialogueLine = await after_basic_practice.next_dialogue_line()
	var after_practice_response: Variant = _find_response(after_practice_opening, "接下来还想怎么练")
	var after_practice_reply: DialogueLine = await after_basic_practice.next_dialogue_line(after_practice_response.next_id) if after_practice_response != null else null
	check("after straw practice, Zhang explains optional sparring is replayable with no story or reward effect",
		after_practice_reply != null
		and after_practice_reply.text.contains("你把草人基础功课练完了")
		and after_practice_reply.text.contains("不算真正交手")
		and after_practice_reply.text.contains("练习场")
		and after_practice_reply.text.contains("可选对练")
		and after_practice_reply.text.contains("反复练")
		and after_practice_reply.text.contains("不推进主线")
		and after_practice_reply.text.contains("没有奖励")
		and after_practice_reply.text.contains("我还得把站桩练扎实"))
	var repeat_practice_opening: DialogueLine = await after_basic_practice.next_dialogue_line()
	var repeat_practice_response: Variant = _find_response(repeat_practice_opening, "接下来还想怎么练")
	var repeat_practice_reply: DialogueLine = await after_basic_practice.next_dialogue_line(repeat_practice_response.next_id) if repeat_practice_response != null else null
	check("Zhang's repeat Q answer keeps his post-practice state and sparring boundary",
		repeat_practice_reply != null
		and repeat_practice_reply.text.contains("草人只是基础功课")
		and repeat_practice_reply.text.contains("可选对练可以反复练")
		and repeat_practice_reply.text.contains("不推进主线")
		and repeat_practice_reply.text.contains("没有奖励")
		and repeat_practice_reply.text.contains("我继续练站桩")
		and campaign.get_data() == practice_snapshot)
	test_world.queue_free()
	await process_frame


func _check_zhang_practice_record_revisit_dialogue() -> void:
	var existing_world: Node = get_first_node_in_group("frm_world")
	check("Zhang practice-record fixture starts without another Host", existing_world == null)
	if existing_world != null:
		return
	var manager := root.get_node_or_null("DataManager")
	var save_file: SaveFileManager = manager.call("get_file_data") as SaveFileManager \
		if manager != null and manager.has_method("get_file_data") else null
	check("Zhang practice-record fixture can read the Host save resource", save_file != null)
	if save_file == null:
		return
	var test_world := Node.new()
	test_world.name = "FRMZhangPracticeRecordTestWorld"
	test_world.add_to_group("frm_world")
	var campaign := CampaignStateScript.new() as FRMCampaignState
	campaign.name = "FRMCampaignState"
	test_world.add_child(campaign)
	var entities := Node.new()
	entities.name = "Entities"
	test_world.add_child(entities)
	root.add_child(test_world)
	campaign.set_flag("frm_basic_dummy_practice")
	var record_path := String(entities.get_path()) + "/G08OptionalPracticeEncounter"
	var had_saved_record := save_file.nodes_data.has(record_path)
	var prior_saved_record: Variant = save_file.nodes_data.get(record_path, null)
	save_file.nodes_data.erase(record_path)
	var no_record := InteractionScript.new()
	no_record.ephemeral_only = true
	no_record.context_map_id = &"frm_map_shenshou_valley"
	no_record.context_location_id = &"dummy_practice"
	var no_record_prepared := no_record.prepare_interaction(&"frm_char_zhang_tie", 6) == OK
	var no_record_opening: DialogueLine = await no_record.next_dialogue_line() if no_record_prepared else null
	var no_record_response: Variant = _find_response(no_record_opening, "练习场的最佳记录")
	check("Zhang's CH0006 sparring-record topic stays hidden when the Host has no saved record",
		no_record_prepared
		and not no_record.host_has_zhang_starter_practice_record()
		and no_record_response != null
		and not no_record_response.is_allowed)
	save_file.nodes_data[record_path] = {
		"schema_version": 1,
		"records": {
			"g08_optional_practice:starter": {
				"best_clear_elapsed_seconds": 42.5,
				"best_clear_damage_taken": 17,
			}
		},
	}
	campaign.set_flag("frm_basic_dummy_practice", false)
	var missing_flag := InteractionScript.new()
	missing_flag.ephemeral_only = true
	missing_flag.context_map_id = &"frm_map_shenshou_valley"
	missing_flag.context_location_id = &"dummy_practice"
	var missing_flag_prepared := missing_flag.prepare_interaction(&"frm_char_zhang_tie", 6) == OK
	var missing_flag_opening: DialogueLine = await missing_flag.next_dialogue_line() if missing_flag_prepared else null
	var missing_flag_response: Variant = _find_response(missing_flag_opening, "练习场的最佳记录")
	check("a saved practice record stays hidden until the Host reaches the completed straw-practice stage",
		missing_flag_prepared
		and not missing_flag.host_has_flag("frm_basic_dummy_practice")
		and not missing_flag.host_has_zhang_starter_practice_record()
		and missing_flag_response != null
		and not missing_flag_response.is_allowed)
	campaign.set_flag("frm_basic_dummy_practice")
	save_file.nodes_data[record_path] = {
		"schema_version": 1,
		"records": {
			"g08_optional_practice:starter": {
				"best_clear_elapsed_seconds": -1.0,
				"best_clear_damage_taken": 17,
			}
		},
	}
	var invalid_record := InteractionScript.new()
	invalid_record.ephemeral_only = true
	invalid_record.context_map_id = &"frm_map_shenshou_valley"
	invalid_record.context_location_id = &"dummy_practice"
	var invalid_record_prepared := invalid_record.prepare_interaction(&"frm_char_zhang_tie", 6) == OK
	var invalid_record_opening: DialogueLine = await invalid_record.next_dialogue_line() if invalid_record_prepared else null
	var invalid_record_response: Variant = _find_response(invalid_record_opening, "练习场的最佳记录")
	check("an out-of-range Host summary cannot create a practice-record reply",
		invalid_record_prepared
		and not invalid_record.host_has_zhang_starter_practice_record()
		and invalid_record_response != null
		and not invalid_record_response.is_allowed)
	save_file.nodes_data[record_path] = {
		"schema_version": 1,
		"records": {
			"g08_optional_practice:starter": {
				"best_clear_elapsed_seconds": 42.5,
				"best_clear_damage_taken": 17,
			}
		},
	}
	var zhang := InteractionScript.new()
	zhang.ephemeral_only = true
	zhang.context_map_id = &"frm_map_shenshou_valley"
	zhang.context_location_id = &"dummy_practice"
	var prepared := zhang.prepare_interaction(&"frm_char_zhang_tie", 6) == OK
	var opening: DialogueLine = await zhang.next_dialogue_line() if prepared else null
	var response: Variant = _find_response(opening, "练习场的最佳记录")
	var reply: DialogueLine = await zhang.next_dialogue_line(response.next_id) if response != null and response.is_allowed else null
	check("Zhang's CH0006 Host query finds the saved starter-practice record",
		prepared and zhang.host_has_zhang_starter_practice_record())
	check("Zhang's Q menu exposes the saved practice-record topic",
		response != null and response.is_allowed)
	check("Zhang's practice-record reply reports the saved time, damage, and nonprogress boundary",
		reply != null
		and reply.text.contains("42.5 秒")
		and reply.text.contains("受伤 17 点")
		and reply.text.contains("练习场成绩")
		and reply.text.contains("不算修为增长")
		and reply.text.contains("学会招式")
		and reply.text.contains("主线进度"))
	var later_chapter := InteractionScript.new()
	later_chapter.ephemeral_only = true
	later_chapter.context_map_id = &"frm_map_shenshou_valley"
	later_chapter.context_location_id = &"dummy_practice"
	var later_prepared := later_chapter.prepare_interaction(&"frm_char_zhang_tie", 8) == OK
	var later_opening: DialogueLine = await later_chapter.next_dialogue_line() if later_prepared else null
	var later_response: Variant = _find_response(later_opening, "练习场的最佳记录")
	check("the CH0006 record does not appear outside Zhang's reachable source-stage route",
		later_prepared
		and not later_chapter.host_has_zhang_starter_practice_record()
		and later_response != null
		and not later_response.is_allowed)
	if had_saved_record:
		save_file.nodes_data[record_path] = prior_saved_record
	else:
		save_file.nodes_data.erase(record_path)
	test_world.queue_free()
	await process_frame


func _check_mo_valley_task_stage_dialogue() -> void:
	var existing_world: Node = get_first_node_in_group("frm_world")
	check("Mo task-stage dialogue fixture uses an isolated Host flag source", existing_world == null)
	if existing_world != null:
		return
	var test_world := Node.new()
	test_world.name = "FRMTestWorld"
	test_world.add_to_group("frm_world")
	var campaign := FRMCampaignState.new()
	campaign.name = "FRMCampaignState"
	test_world.add_child(campaign)
	root.add_child(test_world)

	var before_task := _new_mo_stage_dialogue_session()
	var before_task_ready := before_task.prepare_interaction(&"frm_char_mo_dafu", 6) == OK
	var before_task_opening: DialogueLine = await before_task.next_dialogue_line() if before_task_ready else null
	var before_task_choice: Variant = _find_response(before_task_opening, "准许学些什么")
	var before_task_reply: DialogueLine = await before_task.next_dialogue_line(before_task_choice.next_id) if before_task_choice != null else null
	var before_task_state: Dictionary = campaign.get_data().duplicate(true)
	check("before Mo assigns the herb task, his existing answer stays general and reveals no later steps",
		before_task_reply != null
		and before_task_reply.text.contains("基础功课")
		and not before_task_reply.text.contains("药圃")
		and not before_task_reply.text.contains("草人处")
		and not before_task_reply.text.contains("口诀")
		and campaign.get_data() == before_task_state)

	campaign.set_flag("frm_mo_medicine_instruction")
	var assigned_task := _new_mo_stage_dialogue_session()
	var assigned_task_ready := assigned_task.prepare_interaction(&"frm_char_mo_dafu", 6) == OK
	var assigned_task_opening: DialogueLine = await assigned_task.next_dialogue_line() if assigned_task_ready else null
	var assigned_task_choice: Variant = _find_response(assigned_task_opening, "准许学些什么")
	var assigned_task_reply: DialogueLine = await assigned_task.next_dialogue_line(assigned_task_choice.next_id) if assigned_task_choice != null else null
	var assigned_state: Dictionary = campaign.get_data().duplicate(true)
	check("after the Host assigns the herb task, Mo gives the current Valley objective",
		assigned_task_reply != null
		and assigned_task_reply.text.contains("药圃")
		and assigned_task_reply.text.contains("采回药草")
		and assigned_task_reply.text.contains("给我查验")
		and campaign.get_data() == assigned_state)

	campaign.set_flag("frm_gathered_herbs")
	var herbs_ready := _new_mo_stage_dialogue_session()
	var herbs_ready_state: Dictionary = campaign.get_data().duplicate(true)
	var herbs_ready_opening: DialogueLine = await herbs_ready.next_dialogue_line() if herbs_ready.prepare_interaction(&"frm_char_mo_dafu", 6) == OK else null
	var herbs_ready_choice: Variant = _find_response(herbs_ready_opening, "准许学些什么")
	var herbs_ready_reply: DialogueLine = await herbs_ready.next_dialogue_line(herbs_ready_choice.next_id) if herbs_ready_choice != null else null
	check("after gathering, Mo asks Han to bring the herbs for inspection",
	herbs_ready_reply != null
		and herbs_ready_reply.text.contains("药草已经采回")
		and herbs_ready_reply.text.contains("给我查验")
		and campaign.get_data() == herbs_ready_state)

	campaign.set_flag("frm_medicine_studied")
	var herbs_checked := _new_mo_stage_dialogue_session()
	var herbs_checked_state: Dictionary = campaign.get_data().duplicate(true)
	var herbs_checked_opening: DialogueLine = await herbs_checked.next_dialogue_line() if herbs_checked.prepare_interaction(&"frm_char_mo_dafu", 6) == OK else null
	var herbs_checked_choice: Variant = _find_response(herbs_checked_opening, "准许学些什么")
	var herbs_checked_reply: DialogueLine = await herbs_checked.next_dialogue_line(herbs_checked_choice.next_id) if herbs_checked_choice != null else null
	check("after herb delivery, Mo acknowledges the check and points to the current dummy practice",
	herbs_checked_reply != null
		and herbs_checked_reply.text.contains("药草我已查过")
		and herbs_checked_reply.text.contains("草人处")
		and campaign.get_data() == herbs_checked_state)

	campaign.set_flag("frm_basic_dummy_practice")
	var dummy_done := _new_mo_stage_dialogue_session()
	var dummy_done_state: Dictionary = campaign.get_data().duplicate(true)
	var dummy_done_opening: DialogueLine = await dummy_done.next_dialogue_line() if dummy_done.prepare_interaction(&"frm_char_mo_dafu", 6) == OK else null
	var dummy_done_choice: Variant = _find_response(dummy_done_opening, "准许学些什么")
	var dummy_done_reply: DialogueLine = await dummy_done.next_dialogue_line(dummy_done_choice.next_id) if dummy_done_choice != null else null
	check("after dummy practice, Mo introduces only the next lesson and does not reveal later cultivation",
	dummy_done_reply != null
		and dummy_done_reply.text.contains("草人基础练习已经完成")
		and dummy_done_reply.text.contains("来听我讲口诀")
		and dummy_done_reply.text.contains("之后再照我教的法子练")
		and not dummy_done_reply.text.contains("讲过的法子")
		and not dummy_done_reply.text.contains("第一层")
		and not dummy_done_reply.text.contains("第四层")
		and campaign.get_data() == dummy_done_state)
	var dummy_done_repeat_opening: DialogueLine = await dummy_done.next_dialogue_line()
	var dummy_done_repeat_choice: Variant = _find_response(dummy_done_repeat_opening, "准许学些什么")
	var dummy_done_repeat_reply: DialogueLine = await dummy_done.next_dialogue_line(dummy_done_repeat_choice.next_id) if dummy_done_repeat_choice != null else null
	check("Mo's repeated answer keeps the formula lesson in the future until the Host starts it",
		dummy_done_repeat_reply != null
		and dummy_done_repeat_reply.text.contains("接下来听我讲口诀")
		and dummy_done_repeat_reply.text.contains("学会后再照我教的法子练")
		and not dummy_done_repeat_reply.text.contains("讲过的法子")
		and not campaign.has_flag("frm_formula_instruction")
		and campaign.get_data() == dummy_done_state)
	var dummy_report := _new_mo_stage_dialogue_session()
	var dummy_report_opening: DialogueLine = await dummy_report.next_dialogue_line() if dummy_report.prepare_interaction(&"frm_char_mo_dafu", 6) == OK else null
	var dummy_report_choice: Variant = _find_response(dummy_report_opening, "告诉他草人基础练习已经完成")
	var dummy_report_reply: DialogueLine = await dummy_report.next_dialogue_line(dummy_report_choice.next_id) if dummy_report_choice != null else null
	check("Mo responds to the completed dummy report as a basic exercise rather than real combat",
	dummy_report_reply != null
		and dummy_report_reply.text.contains("草人是基础练习")
		and dummy_report_reply.text.contains("不是真正交手"))

	campaign.set_flag("frm_formula_instruction")
	var formula_started := _new_mo_stage_dialogue_session()
	var formula_started_state: Dictionary = campaign.get_data().duplicate(true)
	var formula_opening: DialogueLine = await formula_started.next_dialogue_line() if formula_started.prepare_interaction(&"frm_char_mo_dafu", 6) == OK else null
	var formula_choice: Variant = _find_response(formula_opening, "准许学些什么")
	var formula_reply: DialogueLine = await formula_started.next_dialogue_line(formula_choice.next_id) if formula_choice != null else null
	check("after formula instruction starts, Mo confirms the lesson without claiming later progress",
	formula_reply != null
		and formula_reply.text.contains("口诀已经开始教你")
		and formula_reply.text.contains("刚讲的法子")
		and formula_reply.text.contains("稳步修习")
		and not formula_reply.text.contains("第一层")
		and not formula_reply.text.contains("第四层")
		and campaign.get_data() == formula_started_state)
	test_world.queue_free()
	await process_frame


func _new_mo_stage_dialogue_session() -> FRMCharacterInteraction:
	var session := InteractionScript.new() as FRMCharacterInteraction
	session.ephemeral_only = true
	session.context_map_id = &"frm_map_shenshou_valley"
	session.context_location_id = &"medicine_study"
	return session


func _check_mo_first_layer_followup_dialogue() -> void:
	var existing_world: Node = get_first_node_in_group("frm_world")
	check("Mo first-layer follow-up uses an isolated Host flag source", existing_world == null)
	if existing_world != null:
		return
	var test_world := Node.new()
	test_world.name = "FRMTestWorld"
	test_world.add_to_group("frm_world")
	var campaign := FRMCampaignState.new()
	campaign.name = "FRMCampaignState"
	test_world.add_child(campaign)
	root.add_child(test_world)
	campaign.set_flag("frm_formal_disciple")
	campaign.set_flag("frm_first_layer_passed")
	var mo: FRMCharacterInteraction = InteractionScript.new()
	mo.ephemeral_only = true
	mo.context_map_id = &"frm_map_shenshou_valley"
	mo.context_location_id = &"first_layer"
	check("Mo's CH0009 response is available at the existing Shen Shou Valley target",
		mo.prepare_interaction(&"frm_char_mo_dafu", 9) == OK
		and mo.host_has_flag("frm_first_layer_passed"))
	var opening: DialogueLine = await mo.next_dialogue_line()
	var permission_response: Variant = _find_response(opening, "准许学些什么")
	var first_reply: DialogueLine = await mo.next_dialogue_line(permission_response.next_id) if permission_response != null else null
	check("after the first layer, Mo confirms formula and medicine study and points to Zhang's existing Peak route",
		first_reply != null
		and first_reply.text.contains("第一层已过")
		and first_reply.text.contains("医术")
		and first_reply.text.contains("医书")
		and first_reply.text.contains("赤水峰下瀑布")
		and first_reply.text.contains("张铁"))
	var repeat_opening: DialogueLine = await mo.next_dialogue_line()
	var repeat_permission_response: Variant = _find_response(repeat_opening, "准许学些什么")
	var repeat_reply: DialogueLine = await mo.next_dialogue_line(repeat_permission_response.next_id) if repeat_permission_response != null else null
	check("Mo's repeat permission answer keeps the formula boundary and next-action hint",
		repeat_reply != null
		and repeat_reply.text.contains("仍专修口诀")
		and repeat_reply.text.contains("赤水峰下的瀑布"))
	test_world.queue_free()
	await process_frame


func _check_zhang_peak_training_hint_dialogue() -> void:
	var existing_world: Node = get_first_node_in_group("frm_world")
	check("Zhang Peak hint uses an isolated Host flag source", existing_world == null)
	if existing_world != null:
		return
	var test_world := Node.new()
	test_world.add_to_group("frm_world")
	var campaign := CampaignStateScript.new() as FRMCampaignState
	campaign.name = "FRMCampaignState"
	test_world.add_child(campaign)
	root.add_child(test_world)
	campaign.set_flag("frm_first_layer_passed")

	var actor := ActorScene.instantiate() as FRMNPCPresenceActor
	var player := Node2D.new()
	root.add_child(actor)
	root.add_child(player)
	actor.global_position = Vector2(300, 300)
	player.global_position = Vector2(320, 300)
	var configured := actor.configure_presence(
		&"frm_char_zhang_tie", &"frm_map_red_water_peak", &"watch_zhang_tie", 10, player)
	var peak_portrait := actor.get_node("Portrait") as Sprite2D
	var peak_portrait_home := peak_portrait.position
	var q_opened := configured == OK \
		and actor.interaction_prompt_copy() == "张铁 · Q 对话" \
		and actor.request_interaction() == OK
	await process_frame
	check("Zhang's existing Peak actor opens the same nearby Q dialogue after first-layer completion",
		q_opened
		and actor.is_present()
		and actor.location_id == &"watch_zhang_tie"
		and is_instance_valid(actor.active_dialogue_balloon)
		and actor.active_dialogue_balloon.is_inside_tree())
	await create_timer(0.05).timeout
	check("Zhang briefly shifts into practice stance during his CH0010 presence dialogue",
		q_opened and peak_portrait.position.x > peak_portrait_home.x + 0.5
		and is_instance_valid(actor.active_dialogue_balloon)
		and actor.active_dialogue_balloon.is_inside_tree())
	actor.queue_free()
	player.queue_free()
	await process_frame
	await process_frame

	campaign.set_flag("frm_first_layer_passed", false)
	var before_layer := InteractionScript.new() as FRMCharacterInteraction
	before_layer.ephemeral_only = true
	before_layer.context_map_id = &"frm_map_red_water_peak"
	before_layer.context_location_id = &"watch_zhang_tie"
	var before_prepared := before_layer.prepare_interaction(&"frm_char_zhang_tie", 10) == OK
	var before_opening: DialogueLine = await before_layer.next_dialogue_line() if before_prepared else null
	var before_response: Variant = _find_response(before_opening, "接下来还想怎么练")
	var before_reply: DialogueLine = await before_layer.next_dialogue_line(before_response.next_id) if before_response != null else null
	check("Zhang does not reveal the Peak drill cue before the Host marks first-layer completion",
		before_reply != null
		and not before_reply.text.contains("瀑布下")
		and not before_reply.text.contains("落石练习")
		and not before_reply.text.contains("按 E 再试"))

	campaign.set_flag("frm_first_layer_passed")
	var off_peak := InteractionScript.new() as FRMCharacterInteraction
	off_peak.ephemeral_only = true
	off_peak.context_map_id = &"frm_map_shenshou_valley"
	off_peak.context_location_id = &"zhang_tie_meal"
	var off_peak_prepared := off_peak.prepare_interaction(&"frm_char_zhang_tie", 10) == OK
	var off_peak_opening: DialogueLine = await off_peak.next_dialogue_line() if off_peak_prepared else null
	var off_peak_response: Variant = _find_response(off_peak_opening, "接下来还想怎么练")
	var off_peak_reply: DialogueLine = await off_peak.next_dialogue_line(off_peak_response.next_id) if off_peak_response != null else null
	check("the first-layer flag alone does not move Peak drill directions into the valley",
		off_peak_reply != null
		and not off_peak_reply.text.contains("瀑布下")
		and not off_peak_reply.text.contains("落石练习")
		and not off_peak_reply.text.contains("按 E 重试"))

	var after_layer := InteractionScript.new() as FRMCharacterInteraction
	after_layer.ephemeral_only = true
	after_layer.context_map_id = &"frm_map_red_water_peak"
	after_layer.context_location_id = &"watch_zhang_tie"
	var after_prepared := after_layer.prepare_interaction(&"frm_char_zhang_tie", 10) == OK
	var after_opening: DialogueLine = await after_layer.next_dialogue_line() if after_prepared else null
	var after_response: Variant = _find_response(after_opening, "接下来还想怎么练")
	var after_reply: DialogueLine = await after_layer.next_dialogue_line(after_response.next_id) if after_response != null else null
	check("Zhang's post-layer Q topic points to waterfall practice and the existing three-dodge retry",
		after_reply != null
		and after_reply.text.contains("瀑布下练象甲功")
		and after_reply.text.contains("落石练习分四段")
		and after_reply.text.contains("按 E 开始或重试")
		and after_reply.text.contains("Esc 可退出"))
	check("the retry cue adds no Explore or persistent drill state",
		after_layer.explore_state_snapshot().get("topics_seen", []).is_empty()
		and after_layer.explore_state_snapshot().get("topic_first_seen_at", {}).is_empty())
	test_world.queue_free()
	await process_frame


func _check_zhang_elephant_armor_request_dialogue() -> void:
	var existing_world: Node = get_first_node_in_group("frm_world")
	check("Zhang training-request fixture starts without another Host", existing_world == null)
	if existing_world != null:
		return
	var test_world := Node.new()
	test_world.name = "FRMZhangTrainingRequestTestWorld"
	test_world.add_to_group("frm_world")
	var campaign := CampaignStateScript.new() as FRMCampaignState
	campaign.name = "FRMCampaignState"
	test_world.add_child(campaign)
	root.add_child(test_world)
	campaign.set_flag("frm_first_layer_passed")
	campaign.set_flag("frm_formula_instruction")
	campaign.set_flag("frm_mo_refused_weapon_lessons")
	var before_observation := InteractionScript.new() as FRMCharacterInteraction
	before_observation.ephemeral_only = true
	before_observation.context_map_id = &"frm_map_red_water_peak"
	before_observation.context_location_id = &"watch_zhang_tie"
	var before_ready := before_observation.prepare_interaction(&"frm_char_zhang_tie", 10) == OK
	var before_opening: DialogueLine = await before_observation.next_dialogue_line() if before_ready else null
	var before_request: Variant = _find_response(before_opening, "请教张铁能否教你象甲功")
	check("Zhang does not offer the Elephant Armor follow-up before the Host records that Han saw his practice",
		before_ready
		and not before_observation.host_can_ask_zhang_about_elephant_armor()
		and (before_request == null or not before_request.is_allowed))
	campaign.set_flag("frm_zhang_tie_observed_bout")
	var peak := InteractionScript.new() as FRMCharacterInteraction
	peak.ephemeral_only = true
	peak.context_map_id = &"frm_map_red_water_peak"
	peak.context_location_id = &"watch_zhang_tie"
	var peak_ready := peak.prepare_interaction(&"frm_char_zhang_tie", 10) == OK
	var peak_opening: DialogueLine = await peak.next_dialogue_line() if peak_ready else null
	var request_response: Variant = _find_response(peak_opening, "请教张铁能否教你象甲功")
	var before_request_campaign := campaign.get_data().duplicate(true)
	var request_reply: DialogueLine = await peak.next_dialogue_line(request_response.next_id) \
		if request_response != null and request_response.is_allowed else null
	check("the reachable CH0010 Peak follow-up answers the player's request within Mo's Host-recorded weapon restriction",
		peak_ready
		and peak.host_can_ask_zhang_about_elephant_armor()
		and request_response != null and request_response.is_allowed
		and request_reply != null
		and request_reply.text.contains("象甲功是墨大夫分给我的功课")
		and request_reply.text.contains("他教的口诀")
		and request_reply.text.contains("不许你另学兵器")
		and request_reply.text.contains("听墨大夫安排")
		and campaign.get_data() == before_request_campaign
		and peak.has_explored("elephant_request"))
	var repeat_opening: DialogueLine = await peak.next_dialogue_line()
	var repeat_request: Variant = _find_response(repeat_opening, "请教张铁能否教你象甲功")
	var repeat_reply: DialogueLine = await peak.next_dialogue_line(repeat_request.next_id) \
		if repeat_request != null and repeat_request.is_allowed else null
	check("Zhang's repeat answer keeps the same training boundary without changing the Host story state",
		repeat_request != null and repeat_request.is_allowed
		and repeat_reply != null
		and repeat_reply.text.contains("我还是按墨大夫分给我的功法练")
		and repeat_reply.text.contains("我不替他做主")
		and campaign.get_data() == before_request_campaign)
	var off_route := InteractionScript.new() as FRMCharacterInteraction
	off_route.ephemeral_only = true
	off_route.context_map_id = &"frm_map_shenshou_valley"
	off_route.context_location_id = &"zhang_tie_meal"
	var off_route_ready := off_route.prepare_interaction(&"frm_char_zhang_tie", 10) == OK
	var off_route_opening: DialogueLine = await off_route.next_dialogue_line() if off_route_ready else null
	var off_route_request: Variant = _find_response(off_route_opening, "请教张铁能否教你象甲功")
	check("Zhang's Host-backed Elephant Armor gate rejects the off-route Valley context",
		off_route_ready
		and not off_route.host_can_ask_zhang_about_elephant_armor())
	check("the Elephant Armor follow-up is disallowed away from Zhang's CH0010 Peak presence",
		off_route_request == null or not off_route_request.is_allowed)
	test_world.queue_free()
	await process_frame


func _check_zhang_bottle_help_dialogue() -> void:
	var existing_world: Node = get_first_node_in_group("frm_world")
	check("Zhang bottle-help dialogue uses an isolated Host flag source", existing_world == null)
	if existing_world != null:
		return
	var test_world := Node.new()
	test_world.name = "FRMZhangBottleHelpTestWorld"
	test_world.add_to_group("frm_world")
	var campaign := CampaignStateScript.new() as FRMCampaignState
	campaign.name = "FRMCampaignState"
	test_world.add_child(campaign)
	root.add_child(test_world)
	var before_discovery := _new_zhang_bottle_session()
	var before_ready := before_discovery.prepare_interaction(&"frm_char_zhang_tie", 11) == OK
	var before_opening: DialogueLine = await before_discovery.next_dialogue_line() if before_ready else null
	var before_question: Variant = _find_response(before_opening, "问张铁刚才试瓶的结果")
	var before_follow_up: Variant = _find_response(before_opening, "问他打算怎么处置这只瓶子")
	check("Zhang's bottle-help request stays hidden before Han finds the bottle",
		before_ready and not before_discovery.host_can_ask_zhang_about_bottle()
		and (before_question == null or not before_question.is_allowed)
		and (before_follow_up == null or not before_follow_up.is_allowed))

	campaign.set_flag("frm_green_bottle_found")
	campaign.set_flag("frm_bottle_sealed_examined")
	var bottle_actor := ActorScene.instantiate() as FRMNPCPresenceActor
	var bottle_player := Node2D.new()
	test_world.add_child(bottle_actor)
	test_world.add_child(bottle_player)
	bottle_actor.global_position = Vector2(300, 300)
	bottle_player.global_position = Vector2(320, 300)
	var bottle_route_ready := bottle_actor.configure_presence(
		&"frm_char_zhang_tie", &"frm_map_shenshou_valley", &"bottle_night", 11, bottle_player) == OK
	var dialogue_manager := root.get_node("DialogueManager")
	var previous_get_current_scene: Callable = dialogue_manager.get_current_scene
	dialogue_manager.get_current_scene = func() -> Node: return test_world
	var bottle_dialogue_started := bottle_actor.request_interaction() == OK
	var bottle_portrait := bottle_actor.get_node("Portrait") as Sprite2D
	var bottle_portrait_home := bottle_portrait.position
	await create_timer(0.08).timeout
	check("Zhang nods while opening the source-valid CH0011 bottle follow-up",
		bottle_route_ready and bottle_dialogue_started
		and bottle_actor.interaction_session.host_can_ask_zhang_about_bottle()
		and is_instance_valid(bottle_actor.active_dialogue_balloon)
		and bottle_portrait.position.y > bottle_portrait_home.y + 0.5)
	bottle_actor.deactivate_presence()
	bottle_actor.queue_free()
	bottle_player.queue_free()
	dialogue_manager.get_current_scene = previous_get_current_scene
	await process_frame

	var zhang := _new_zhang_bottle_session()
	var prepared := zhang.prepare_interaction(&"frm_char_zhang_tie", 11) == OK
	var opening: DialogueLine = await zhang.next_dialogue_line() if prepared else null
	var request: Variant = _find_response(opening, "问张铁刚才试瓶的结果")
	var campaign_before_reply := campaign.get_data().duplicate(true)
	var reply: DialogueLine = await zhang.next_dialogue_line(request.next_id) \
		if request != null and request.is_allowed else null
	check("after the CH0011 sealed-bottle scene, Zhang confirms he could not open it",
		prepared and zhang.host_can_ask_zhang_about_bottle()
		and request != null and request.is_allowed
		and reply != null and reply.text.contains("瓶盖还是打不开")
		and zhang.has_explored("bottle_help")
		and campaign.get_data() == campaign_before_reply
		and not campaign.has_flag("frm_bottle_green_drop_seen"))
	var bottle_follow_up_menu: DialogueLine = await zhang.next_dialogue_line()
	var follow_up_request: Variant = _find_response(bottle_follow_up_menu, "问他打算怎么处置这只瓶子")
	var follow_up_reply: DialogueLine = await zhang.next_dialogue_line(follow_up_request.next_id) \
		if follow_up_request != null and follow_up_request.is_allowed else null
	check("Zhang responds to the shared sealed bottle without claiming Han's solitary night observations",
		follow_up_request != null and follow_up_request.is_allowed
		and follow_up_reply != null and follow_up_reply.text.contains("我俩都打不开")
		and follow_up_reply.text.contains("先收好")
		and not follow_up_reply.text.contains("光点")
		and not follow_up_reply.text.contains("绿液")
		and zhang.has_explored("bottle_follow_up")
		and campaign.get_data() == campaign_before_reply)
	var repeat_opening: DialogueLine = await zhang.next_dialogue_line()
	var repeat_request: Variant = _find_response(repeat_opening, "问张铁刚才试瓶的结果")
	var repeat_reply: DialogueLine = await zhang.next_dialogue_line(repeat_request.next_id) \
		if repeat_request != null and repeat_request.is_allowed else null
	check("Zhang's repeat bottle response remains source-bounded and grants no game progress",
		repeat_reply != null and repeat_reply.text.contains("纹丝不动")
		and campaign.get_data() == campaign_before_reply)
	var repeat_follow_up_menu: DialogueLine = await zhang.next_dialogue_line()
	var repeat_follow_up_request: Variant = _find_response(repeat_follow_up_menu, "问他打算怎么处置这只瓶子")
	var repeat_follow_up_reply: DialogueLine = await zhang.next_dialogue_line(repeat_follow_up_request.next_id) \
		if repeat_follow_up_request != null and repeat_follow_up_request.is_allowed else null
	check("Zhang's repeated bottle follow-up stays practical and does not change Host state",
		repeat_follow_up_reply != null
		and repeat_follow_up_reply.text.contains("眼下也猜不出用途")
		and not repeat_follow_up_reply.text.contains("光点")
		and not repeat_follow_up_reply.text.contains("绿液")
		and campaign.get_data() == campaign_before_reply)

	campaign.add_bottle_night_observed()
	var after_first_night := _new_zhang_bottle_session()
	var after_first_ready := after_first_night.prepare_interaction(&"frm_char_zhang_tie", 11) == OK
	var after_first_opening: DialogueLine = await after_first_night.next_dialogue_line() if after_first_ready else null
	var after_first_question: Variant = _find_response(after_first_opening, "问张铁刚才试瓶的结果")
	var after_first_follow_up: Variant = _find_response(after_first_opening, "问他打算怎么处置这只瓶子")
	check("Zhang's sealed-bottle prompts close after Han's first solitary night observation",
		after_first_ready and not after_first_night.host_can_ask_zhang_about_bottle()
		and (after_first_question == null or not after_first_question.is_allowed)
		and (after_first_follow_up == null or not after_first_follow_up.is_allowed))

	campaign.set_flag("frm_bottle_green_drop_seen")
	var after_scene := _new_zhang_bottle_session()
	var after_ready := after_scene.prepare_interaction(&"frm_char_zhang_tie", 11) == OK
	var after_opening: DialogueLine = await after_scene.next_dialogue_line() if after_ready else null
	var after_question: Variant = _find_response(after_opening, "问张铁刚才试瓶的结果")
	var after_follow_up: Variant = _find_response(after_opening, "问他打算怎么处置这只瓶子")
	check("Zhang's bottle-help prompt closes after the first green drop appears",
		after_ready and not after_scene.host_can_ask_zhang_about_bottle()
		and (after_question == null or not after_question.is_allowed)
		and (after_follow_up == null or not after_follow_up.is_allowed))
	test_world.queue_free()
	await process_frame


func _check_jin_dongbao_contest_dialogue() -> void:
	check("Jin's pre-contest dialogue test has no live Host campaign", get_first_node_in_group("frm_world") == null)
	var early := InteractionScript.new() as FRMCharacterInteraction
	early.ephemeral_only = true
	early.context_map_id = &"u3_frm_map_caixia_gate_cliff"
	early.context_location_id = &"watch_wang_bout"
	var early_ready := early.prepare_interaction(&"frm_char_jin_dongbao", 16) == OK
	var early_opening: DialogueLine = await early.next_dialogue_line() if early_ready else null
	var contest_question: Variant = _find_response(early_opening, "王大胖这一边")
	var name_question: Variant = _find_response(early_opening, "叫什么名字")
	var contest_reply: DialogueLine = await early.next_dialogue_line(contest_question.next_id) \
		if contest_question != null and contest_question.is_allowed else null
	check("at CH0016 Jin explains the contest as his account without revealing his later name",
		early_ready and contest_question != null and contest_question.is_allowed
		and contest_reply != null and contest_reply.text.contains("王样")
		and contest_reply.text.contains("听来的经过")
		and (name_question == null or not name_question.is_allowed))

	var li_session := InteractionScript.new() as FRMCharacterInteraction
	li_session.ephemeral_only = true
	li_session.context_map_id = &"u3_frm_map_caixia_gate_cliff"
	li_session.context_location_id = &"watch_li_bout"
	var li_ready := li_session.prepare_interaction(&"frm_char_jin_dongbao", 18) == OK
	var li_opening: DialogueLine = await li_session.next_dialogue_line() if li_ready else null
	var li_question: Variant = _find_response(li_opening, "厉师兄的来历")
	var sect_question: Variant = _find_response(li_opening, "年长的师兄")
	var li_reply: DialogueLine = await li_session.next_dialogue_line(li_question.next_id) \
		if li_question != null and li_question.is_allowed else null
	check("at CH0018 Jin's Li Feiyu history is available as reported hearsay only",
		li_ready and li_question != null and li_question.is_allowed
		and li_reply != null and li_reply.text.contains("厉虎")
		and li_reply.text.contains("听说")
		and (sect_question == null or not sect_question.is_allowed)
		and (_find_response(li_opening, "叫什么名字") == null
			or not _find_response(li_opening, "叫什么名字").is_allowed))


func _new_zhang_bottle_session() -> FRMCharacterInteraction:
	var session := InteractionScript.new() as FRMCharacterInteraction
	session.ephemeral_only = true
	session.context_map_id = &"frm_map_shenshou_valley"
	session.context_location_id = &"bottle_night"
	return session


func _find_response(line: DialogueLine, text_fragment: String) -> Variant:
	if line == null:
		return null
	for response in line.responses:
		if response.text.contains(text_fragment):
			return response
	return null
