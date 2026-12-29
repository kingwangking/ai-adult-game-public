extends Node

const AUDIO_EXIT_QUIESCENCE = preload("res://tests/support/audio_exit_quiescence.gd")
## Deterministic U3 flow across real FRM map transfers and persistent campaign state.
## Source anchors: BOOK-FRM CH0011–0032, CH0033–0043, CH0044–0069.
## Player-paced controls and spatial shortcuts are gameplay adaptations; fixed source outcomes stay authoritative.

var passed := 0
var failed: Array[String] = []
var requested_events: Array[String] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func _run() -> void:
	SaveFileManager.test_save_file_path = "user://frm-world-arc-test.tres"
	var save_path := SaveFileManager.get_save_file_path()
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	DataManager.reset_file_data()
	DataManager.get_file_data().game_data = DataGame.new()

	var level := await _load_level("res://scenes/levels/frm_shenshou_valley.tscn")
	if level == null:
		_finish()
		return
	var player: PlayerEntity = Globals.get_player(1)
	if player == null:
		check("valley loads a real player", false)
		_finish()
		return
	if DataManager.get_player_data(1) == null:
		var initial_player_data := player.get_data() as DataPlayer
		if initial_player_data != null:
			DataManager.get_file_data().player_data[1] = initial_player_data
	_track_events(level)
	var campaign: FRMCampaignState = level.campaign
	check("CH0030 Mo context is hidden before the four-year return and confession gates", level.get_mo_agent_context().is_empty() and not level._mo_agent_target_is_current("mo_confession"))
	var early_mo_target: Dictionary = level._target_by_id("mo_confession")
	player.global_position = level.to_global(early_mo_target.position)
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	level._sync_npc_presence()
	var early_npc_state: Dictionary = DataManager.get_file_data().game_data.npc_personal_state.duplicate(true)
	check("fresh valley cannot mount Mo's future CH0030 confession route", level._character_dialogue_spec(early_mo_target).is_empty()
		and (level._npc_presence_actor == null or not level._npc_presence_actor.is_present()))
	check("Q cannot open future confession dialogue or write Mo memory at the early chapter", not level.talk_to_nearest_character()
		and not is_instance_valid(level.active_character_balloon)
		and DataManager.get_file_data().game_data.npc_personal_state == early_npc_state
		and not campaign.has_flag("frm_mo_confession_heard"))
	check("E cannot target or settle the confession before its four-year return chapter", not level._target_is_ready("mo_confession")
		and not level.interact_target("mo_confession")
		and not campaign.has_flag("frm_mo_confession_heard"))
	var sealed_bottle_target: Dictionary = level._target_by_id("bottle_sealed_exam")
	var bottle_night_target: Dictionary = level._target_by_id("bottle_night")
	check("Zhang's follow-up is not staged before the bottle event is found",
		not sealed_bottle_target.is_empty() and not bottle_night_target.is_empty()
		and level._character_dialogue_spec(bottle_night_target).is_empty())
	for opening_flag in ["frm_green_bottle_found", "frm_first_layer_passed", "frm_peak_foot_injury", "frm_chapter_two_complete", "frm_mo_refused_weapon_lessons"]:
		check("CH0010 setup flag accepted: %s" % opening_flag, campaign.set_flag(opening_flag))
	campaign.set_chapter("u3_frm_gc_bottle_anomaly")
	if campaign.has_method("set_protagonist_age_range"):
		campaign.call("set_protagonist_age_range", 10, 10)
	player.global_position = level.to_global(bottle_night_target.position)
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	level._sync_npc_presence()
	check("Zhang's follow-up remains hidden while the sealed-bottle Host scene is pending",
		level._character_dialogue_spec(bottle_night_target).is_empty()
		and (level._npc_presence_actor == null or not level._npc_presence_actor.is_present()))
	var xp_before := _xp()
	check("future bottle-cycle marker cannot steal E during the eight-night objective",
		not level._target_is_ready("confirm_bottle_cycle")
		and not level.interact_target("confirm_bottle_cycle"))
	check("bottle phase hides later Valley chapters while keeping the sealed bottle ready",
		level._target_is_ready("bottle_sealed_exam")
		and not level._target_is_ready("bottle_night")
		and not level._target_is_ready("four_year_passage")
		and not level._target_is_ready("rabbit_liquid_test"))

	# CH0011–14: the seal and the green drop are authored observations, never an explanation.
	check("night progression fails closed when no bottle stage activation exists", not level._host_story_event_committed("frm_event_mysterious_bottle_sealed", "frm.story.mysterious_bottle.sealed_observed") and not await _interact(level, "bottle_night"))
	check("sealed bottle observation is one-time", await _interact(level, "bottle_sealed_exam") and not await _interact(level, "bottle_sealed_exam") and campaign.has_flag("frm_bottle_sealed_examined"))
	check("CH0011–13 keeps Han's age source-bounded as an approximate range",
		int(campaign.get("protagonist_age_min")) == 10 and int(campaign.get("protagonist_age_max")) == 13
		and level._status_copy().contains("年龄 10–13"))
	var owner: SaveFileManager = DataManager.get_file_data()
	var sealed_activation: Dictionary = owner.nps_activations.get("frm_event_mysterious_bottle_sealed", {})
	check("pending bottle activation cannot authorize night progression", sealed_activation.get("status", "") == "pending" and not level._host_story_event_committed("frm_event_mysterious_bottle_sealed", "frm.story.mysterious_bottle.sealed_observed") and not await _interact(level, "bottle_night"))
	await _finish_stage(level)
	var sealed_committed_activation: Dictionary = owner.nps_activations.get("frm_event_mysterious_bottle_sealed", {}).duplicate(true)
	var sealed_story_flag: Dictionary = owner.game_data.quest_state.get("frm.story.mysterious_bottle.sealed_observed", {}).duplicate(true)
	owner.nps_activations.erase("frm_event_mysterious_bottle_sealed")
	check("a completed story flag without its exact event activation stays locked", not level._host_story_event_committed("frm_event_mysterious_bottle_sealed", "frm.story.mysterious_bottle.sealed_observed"))
	owner.nps_activations["frm_event_mysterious_bottle_sealed"] = sealed_committed_activation
	owner.game_data.quest_state["frm.story.mysterious_bottle.sealed_observed"] = {"status": "completed", "activation_id": "different_event"}
	check("a story flag with a mismatched activation cannot unlock the bottle", not level._host_story_event_committed("frm_event_mysterious_bottle_sealed", "frm.story.mysterious_bottle.sealed_observed"))
	owner.game_data.quest_state["frm.story.mysterious_bottle.sealed_observed"] = sealed_story_flag
	check("matching committed receipt and Host flag unlock night progression", level._host_story_event_committed("frm_event_mysterious_bottle_sealed", "frm.story.mysterious_bottle.sealed_observed"))
	player = Globals.get_player(1)
	player.global_position = level.to_global(bottle_night_target.position)
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	level._sync_npc_presence()
	check("after the committed sealed-bottle event, Zhang appears for a playable Q follow-up",
		level._character_dialogue_spec(bottle_night_target).get("character_id") == &"frm_char_zhang_tie"
		and level._npc_presence_actor != null and level._npc_presence_actor.is_present()
		and level._npc_presence_actor.location_id == &"bottle_night"
		and level._npc_presence_actor.source_chapter_number == 11)
	var sealed_bottle_objective := str(level.get_frm_ui_context().objective)
	check("normal sealed-bottle stage advances the objective to the first night observation",
		level._objective_target_id() == "bottle_night"
		and sealed_bottle_objective.contains("当前进度 0/8")
		and not sealed_bottle_objective.contains("Host")
		and not sealed_bottle_objective.contains("CH0011"))
	check("committed sealed-bottle stage exposes nights but still hides later chapters",
		level._target_is_ready("bottle_night") and not level._target_is_ready("four_year_passage")
		and not level._target_is_ready("rabbit_liquid_test"))
	check("duplicate sealed-bottle request is rejected after commit", not await _interact(level, "bottle_sealed_exam") and requested_events.count("frm_event_mysterious_bottle_sealed") == 1)
	var bottle_gameplay := level.get_node_or_null("ValleyBottleRouteGameplay")
	var bottle_player: PlayerEntity = Globals.get_player(1) as PlayerEntity
	if bottle_player != null and not bottle_night_target.is_empty():
		bottle_player.global_position = level.to_global(bottle_night_target.position)
		bottle_player.velocity = Vector2.ZERO
		await get_tree().physics_frame
	var first_night_started := bottle_player != null and level.interact_target("bottle_night")
	var repeated_e_rejected := first_night_started and not level.interact_target("bottle_night")
	check("E starts a paced first-night observation and repeated E cannot advance its Host counter",
		first_night_started and bottle_gameplay != null and bool(bottle_gameplay.call("is_observation_active"))
		and repeated_e_rejected and int(campaign.get("bottle_nights_observed")) == 0)
	var bottle_night_status := bottle_gameplay.get("_status_label") as Label if bottle_gameplay != null else null
	var bottle_status_panel := bottle_gameplay.get("_status_panel") as PanelContainer if bottle_gameplay != null else null
	check("night status card stays left of the Valley's eastern route label",
		bottle_status_panel != null
		and bottle_status_panel.position.x + maxf(bottle_status_panel.size.x,
			bottle_status_panel.custom_minimum_size.x) <= 500.0
		and bottle_status_panel.size.y >= bottle_status_panel.custom_minimum_size.y)
	check("night status card participates in the existing navigation HUD avoidance",
		bottle_status_panel != null and bottle_status_panel.is_in_group("frm_navigation_overlay_obstacle"))
	check("first-night HUD identifies the bright ring, hold time and 20-second observation window",
		first_night_started and bottle_night_status != null
		and bottle_night_status.text.contains("白色亮圈")
		and bottle_night_status.text.contains("0.72 秒")
		and bottle_night_status.text.contains("窗口剩余 20 秒")
		and not bottle_night_status.text.contains("亮圈内"))
	if first_night_started and bottle_gameplay != null:
		await _wait_frames(20)
	var bottle_night_ambience := level.get_node_or_null("BottleNightAmbient") as CanvasModulate
	check("active light tracking fades the valley world canvas toward cool night hues",
		bottle_night_ambience != null
		and float(bottle_gameplay.get("_night_ambience_target_weight")) == 1.0
		and float(bottle_gameplay.get("_night_ambience_weight")) > 0.95
		and bottle_night_ambience.color.r < 1.0
		and bottle_night_ambience.color.b >= bottle_night_ambience.color.r)
	var observation_light := bottle_gameplay.get_node_or_null("BottleObservationLight") as PointLight2D
	check("active bottle light illuminates the currently tracked point",
		observation_light != null and observation_light.enabled
		and observation_light.position.is_equal_approx(
			bottle_gameplay.call("get_observation_point_position")))
	if first_night_started and bottle_gameplay != null and bottle_player != null:
		var first_light_position: Vector2 = bottle_gameplay.call("get_observation_point_position")
		bottle_player.global_position = level.to_global(first_light_position)
		await get_tree().physics_frame
		await get_tree().process_frame
		check("entering the light ring changes the HUD to a truthful hold-time cue",
			bottle_night_status != null
			and bottle_night_status.text.contains("亮圈内")
			and not bottle_night_status.text.contains("走到光点旁"))
		await _wait_frames(55)
	await _wait_frames(20)
	check("between-night pause fades the valley world canvas back to its authored colors",
		bottle_night_ambience != null
		and float(bottle_gameplay.get("_night_ambience_target_weight")) == 0.0
		and bottle_night_ambience.color.is_equal_approx(Color.WHITE))
	check("completed observation turns off the local bottle light",
		observation_light != null and not observation_light.enabled)
	var first_night_recorded := int(campaign.get("bottle_nights_observed")) == 1
	level._sync_npc_presence()
	check("Zhang's first-night conversation closes once bottle observations begin",
		level._npc_presence_actor == null or not level._npc_presence_actor.is_present())
	check("first bottle night offers optional existing valley exploration without replacing the quest", first_night_recorded
		and level._objective_target_id() == "bottle_night"
		and bottle_gameplay != null and not bool(bottle_gameplay.call("is_observation_active"))
		and level.get_frm_ui_context().objective.contains("当前进度 1/8")
		and level.get_frm_ui_context().objective.contains("间隙探索")
		and level.get_frm_ui_context().objective.contains("泉水支流"))
	var valley_note_recorded := await _interact(level, "ga_discovery_shenshou_valley_spring_runoff")
	var after_valley_note_objective: String = level.get_frm_ui_context().objective
	check("recording the suggested valley note alternates to exploration and returns to bottle progress", valley_note_recorded
		and "spring_runoff" in level._known_discoveries_for_map("frm_map_shenshou_valley")
		and level._objective_target_id() == "bottle_night"
		and bottle_gameplay != null and not bool(bottle_gameplay.call("is_observation_active"))
		and int(campaign.get("bottle_nights_observed")) == 1
		and after_valley_note_objective.contains("当前进度 1/8")
		and after_valley_note_objective.contains("石壁药草台"))
	for night in range(1, 8):
		if night == 5 and bottle_player != null and bottle_gameplay != null:
			var previous_light_position := bottle_player.global_position
			await _wait_frames(55)
			var before_sixth_night := int(campaign.get("bottle_nights_observed"))
			var stayed_near_previous_light := not bool(bottle_gameplay.call("is_observation_active"))
			var sixth_repeat_e_rejected := not level.interact_target("bottle_night")
			var bottle_position: Vector2 = level.to_global(bottle_night_target.position)
			bottle_player.global_position = bottle_position
			bottle_player.velocity = Vector2.ZERO
			await _wait_frames(3)
			var sixth_night_started := bool(bottle_gameplay.call("is_observation_active"))
			var sixth_light_position: Vector2 = level.to_global(
				bottle_gameplay.call("get_observation_point_position"))
			var consecutive_light_spacing := previous_light_position.distance_to(sixth_light_position)
			check("night six waits for a return near the bottle, then starts without E",
				stayed_near_previous_light and sixth_repeat_e_rejected and sixth_night_started
				and consecutive_light_spacing >= 34.0
				and int(campaign.get("bottle_nights_observed")) == before_sixth_night)
			bottle_gameplay.set("_observation_elapsed", 20.0)
			await _wait_frames(2)
			check("an untracked night times out without advancing or auto-restarting",
				not bool(bottle_gameplay.call("is_observation_active"))
				and not bool(bottle_gameplay.get("_night_sequence_started"))
				and float(bottle_gameplay.get("_night_ambience_target_weight")) == 0.0
				and int(campaign.get("bottle_nights_observed")) == before_sixth_night)
			await _wait_frames(3)
			check("E explicitly restarts the canceled night",
				level.interact_target("bottle_night")
				and bool(bottle_gameplay.call("is_observation_active")))
			bottle_player.global_position = previous_light_position
			bottle_player.velocity = Vector2.ZERO
			await _wait_frames(55)
			check("E during night six does not skip the observation",
				not level.interact_target("bottle_night")
				and bool(bottle_gameplay.call("is_observation_active")))
			await _wait_frames(55)
			check("waiting at the previous light point cannot record night six",
				bool(bottle_gameplay.call("is_observation_active"))
				and int(campaign.get("bottle_nights_observed")) == before_sixth_night)
			bottle_player.global_position = sixth_light_position
			bottle_player.velocity = Vector2.ZERO
			await _wait_frames(55)
			check("tracking the separated sixth-night light records its observation",
				int(campaign.get("bottle_nights_observed")) == before_sixth_night + 1)
		elif night == 1:
			check("returning to the bottle starts night two automatically without another E",
				await _interact(level, "bottle_night"))
		else:
			check("bottle observation night %d is recorded" % (night + 1), await _interact(level, "bottle_night"))
		if night == 7:
			var green_pending: Dictionary = owner.nps_activations.get("frm_event_mysterious_bottle_green_liquid", {})
			owner.nps_activations.erase("frm_event_mysterious_bottle_green_liquid")
			check("missing green-drop activation cannot authorize the four-year jump", not level._host_story_event_committed("frm_event_mysterious_bottle_green_liquid", "frm.story.mysterious_bottle.green_drop_observed") and not await _interact(level, "four_year_passage"))
			owner.nps_activations["frm_event_mysterious_bottle_green_liquid"] = green_pending
			check("pending green-drop activation blocks the four-year jump", green_pending.get("status", "") == "pending" and not level._host_story_event_committed("frm_event_mysterious_bottle_green_liquid", "frm.story.mysterious_bottle.green_drop_observed") and not await _interact(level, "four_year_passage"))
			await _finish_stage(level)
			await _wait_frames(20)
			check("the eighth night restores the valley's authored ambient colors",
				bottle_night_ambience != null
				and float(bottle_gameplay.get("_night_ambience_target_weight")) == 0.0
				and bottle_night_ambience.color.is_equal_approx(Color.WHITE))
			var green_committed_activation: Dictionary = owner.nps_activations.get("frm_event_mysterious_bottle_green_liquid", {}).duplicate(true)
			var green_story_flag: Dictionary = owner.game_data.quest_state.get("frm.story.mysterious_bottle.green_drop_observed", {}).duplicate(true)
			owner.game_data.quest_state.erase("frm.story.mysterious_bottle.green_drop_observed")
			check("green-drop activation alone cannot unlock the four-year jump", not level._host_story_event_committed("frm_event_mysterious_bottle_green_liquid", "frm.story.mysterious_bottle.green_drop_observed") and not await _interact(level, "four_year_passage"))
			owner.game_data.quest_state["frm.story.mysterious_bottle.green_drop_observed"] = green_story_flag
			owner.nps_activations.erase("frm_event_mysterious_bottle_green_liquid")
			check("green-drop flag without its exact event activation remains locked", not level._host_story_event_committed("frm_event_mysterious_bottle_green_liquid", "frm.story.mysterious_bottle.green_drop_observed"))
			owner.nps_activations["frm_event_mysterious_bottle_green_liquid"] = green_committed_activation
	check("green-drop receipt is committed exactly once", level._host_story_event_committed("frm_event_mysterious_bottle_green_liquid", "frm.story.mysterious_bottle.green_drop_observed") and requested_events.count("frm_event_mysterious_bottle_green_liquid") == 1)
	check("only the source-sized drop is revealed; bottle event requests remain bounded", campaign.has_flag("frm_bottle_green_drop_seen") and int(campaign.get("bottle_nights_observed")) == 8 and requested_events.count("frm_event_mysterious_bottle_sealed") == 1 and requested_events.count("frm_event_mysterious_bottle_green_liquid") == 1)
	var four_year_objective := str(level.get_frm_ui_context().objective)
	check("committed eighth-night stage gives the next route without exposing implementation labels",
		level._objective_target_id() == "four_year_passage"
		and four_year_objective.contains("弟子聚集处")
		and not four_year_objective.contains("时间标记")
		and not four_year_objective.contains("Host")
		and not four_year_objective.contains("CH0011"))
	var four_year_target: Dictionary = level._target_by_id("four_year_passage")
	var other_spells_target: Dictionary = level._target_by_id("attempt_other_spells")
	var formerly_overlapped_spell_position := Vector2(471, 165)
	var focus_test_position := level.to_global(four_year_target.position.lerp(formerly_overlapped_spell_position, 0.5))
	var player_before_four_year_focus := Globals.get_player(1) as PlayerEntity
	if player_before_four_year_focus != null:
		player_before_four_year_focus.global_position = focus_test_position
		player_before_four_year_focus.velocity = Vector2.ZERO
		level._refresh_hud()
	var mainline_focus: Dictionary = level._nearest_target(true)
	check("the relocated optional spell point no longer overlaps the four-year E interaction radius",
		four_year_target.position.distance_to(other_spells_target.position) > FRMWorldLevel.INTERACT_RANGE * 2.0
		and str(other_spells_target.get("label", "")).begins_with("可选："))
	check("near the former overlap point, the four-year mainline target owns the prompt and E",
		str(mainline_focus.get("id", "")) == "four_year_passage"
		and level.get_frm_ui_context().get("prompt", "").contains("四年后的故事时点")
		and level.interact()
		and campaign.has_flag("frm_four_years_later")
		and not campaign.has_flag("frm_other_intro_spells_unlearned"))
	var optional_spell_player := Globals.get_player(1) as PlayerEntity
	if optional_spell_player != null:
		optional_spell_player.global_position = level.to_global(other_spells_target.position)
		level._refresh_hud()
	check("the relocated optional spell marker keeps its own clear optional prompt",
		str(level._nearest_target(true).get("id", "")) == "attempt_other_spells"
		and level.get_frm_ui_context().get("prompt", "").contains("可选：尝试其余入门法术"))
	check("four-year transition retains Han's source-bounded age and cultivation progress",
		int(campaign.get("protagonist_age_min")) == 14 and int(campaign.get("protagonist_age_max")) == 14
		and int(campaign.get("changchun_gong_layer")) == 3)
	check("four-year route opens after the time jump", level._route_is_open("four_year_return"))
	check("standard Transfer reaches the observation cliff", await _travel(level, "four_year_return", "u3_frm_map_caixia_gate_cliff"))
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	campaign = level.campaign
	player = Globals.get_player(1)
	var cliff_weapon_before: DataWeapon = player.weapon if player != null else null
	var cliff_inventory_before := _inventory_signature(player)
	check("gate-cliff route preserves CH0015 age fourteen and layer three", int(campaign.get("protagonist_age_min")) == 14 and int(campaign.get("protagonist_age_max")) == 14 and int(campaign.get("changchun_gong_layer")) == 3)
	check("Mo conversation context remains unavailable on the observation cliff", level.get_mo_agent_context().is_empty())
	var jin_wang_target: Dictionary = level._target_by_id("watch_wang_bout")
	if player != null and not jin_wang_target.is_empty():
		player.global_position = level.to_global(jin_wang_target.position)
		player.velocity = Vector2.ZERO
		await get_tree().physics_frame
	level._sync_npc_presence()
	var jin_at_wang := level._npc_presence_actor
	var jin_origin_result: Dictionary = await _read_jin_option(jin_at_wang, level, "王大胖这一边")
	var jin_origin_reply: DialogueLine = jin_origin_result.get("reply") as DialogueLine
	var jin_origin_opening: DialogueLine = jin_origin_result.get("opening") as DialogueLine
	var premature_jin_name: Variant = _find_response(jin_origin_opening, "叫什么名字")
	check("the CH0016 spectator marker presents Jin's contest account before the first bout",
		level._character_dialogue_spec(jin_wang_target).get("character_id") == &"frm_char_jin_dongbao"
		and jin_at_wang != null and jin_at_wang.is_present()
		and jin_at_wang.location_id == &"watch_wang_bout"
		and jin_at_wang.source_chapter_number == 16
		and jin_origin_reply != null and jin_origin_reply.text.contains("听来的经过")
		and (premature_jin_name == null or not premature_jin_name.is_allowed))
	var wang_bout_ok := await _interact(level, "watch_wang_bout")
	var jin_li_target: Dictionary = level._target_by_id("watch_li_bout")
	player.global_position = level.to_global(jin_li_target.position)
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	level._sync_npc_presence()
	var jin_before_li := level._npc_presence_actor
	var jin_li_result: Dictionary = await _read_jin_option(jin_before_li, level, "厉师兄的来历")
	var jin_li_reply: DialogueLine = jin_li_result.get("reply") as DialogueLine
	var jin_li_opening: DialogueLine = jin_li_result.get("opening") as DialogueLine
	var early_jin_name: Variant = _find_response(jin_li_opening, "叫什么名字")
	check("after the first bout, Jin's CH0018 Li story is hearsay and his name stays gated",
		jin_before_li != null and jin_before_li.is_present()
		and jin_before_li.location_id == &"watch_li_bout"
		and jin_before_li.source_chapter_number == 18
		and jin_li_reply != null and jin_li_reply.text.contains("厉虎")
		and jin_li_reply.text.contains("听说")
		and (early_jin_name == null or not early_jin_name.is_allowed))
	var li_bout_ok := await _interact(level, "watch_li_bout")
	level._sync_npc_presence()
	var jin_after_li := level._npc_presence_actor
	var jin_post_menu: Dictionary = await _read_jin_menu(jin_after_li, level)
	var jin_name_choice: Variant = _find_response(jin_post_menu.get("opening") as DialogueLine, "问他叫什么名字")
	var jin_sect_choice: Variant = _find_response(jin_post_menu.get("opening") as DialogueLine, "年长的师兄")
	check("only after Li's Host-recorded result does Jin's name and the CH0019 history unlock",
		li_bout_ok and jin_after_li != null and jin_after_li.is_present()
		and jin_after_li.location_id == &"watch_li_bout"
		and jin_after_li.source_chapter_number == 19
		and jin_name_choice != null and jin_name_choice.is_allowed
		and jin_sect_choice != null and jin_sect_choice.is_allowed)
	var jin_name_result: Dictionary = await _read_jin_option(jin_after_li, level, "问他叫什么名字")
	var jin_name_reply: DialogueLine = jin_name_result.get("reply") as DialogueLine
	var jin_han_offer: DialogueLine = jin_name_result.get("follow_up") as DialogueLine
	check("the post-bout exchange uses 金冬宝's chosen nickname and keeps Han's offer in dialogue",
		jin_name_reply != null and jin_name_reply.text.contains("金冬宝")
		and jin_han_offer != null and jin_han_offer.text.contains("免费医治")
		and campaign.has_flag("frm_spectated_li_bout")
		and not campaign.has_flag("frm_han_fought_at_gate")
		and _xp() == xp_before
		and _inventory_signature(Globals.get_player(1)) == cliff_inventory_before)
	check("Han watches the Wang bout and the Li bout without combat or rewards",
		wang_bout_ok and li_bout_ok and not campaign.has_flag("frm_han_fought_at_gate")
		and _xp() == xp_before
		and _inventory_signature(Globals.get_player(1)) == cliff_inventory_before
		and Globals.get_player(1).weapon == cliff_weapon_before)
	var blocked_stream_search := await _interact(level, "find_li_at_stream")
	var stream_shelf_discovery := await _interact(level, "ga_discovery_caixia_gate_cliff_stream_shelf")
	var find_li_ok := await _interact(level, "find_li_at_stream")
	check("the stream route requires its existing bank discovery before Li can be found",
		not blocked_stream_search and stream_shelf_discovery and find_li_ok
		and level._known_discoveries_for_map("u3_frm_map_caixia_gate_cliff").has("stream_shelf")
		and campaign.has_flag("frm_li_stream_found"))
	var aid_choice := level.get_node_or_null("GateCliffRouteGameplay")
	var chapter_before_aid_choice := campaign.chapter_id
	var aid_choice_opened := await _interact(level, "treat_li_at_stream")
	var repeat_e_rejected := aid_choice_opened and not await _interact(level, "treat_li_at_stream")
	var aid_choice_panel := aid_choice.find_child("GateCliffAidChoice", true, false) as PanelContainer if aid_choice != null else null
	var treat_now_button := aid_choice.find_child("TreatLiNow", true, false) as Button if aid_choice != null else null
	var defer_button := aid_choice.find_child("ObserveLiLonger", true, false) as Button if aid_choice != null else null
	check("the creek aid decision opens without committing treatment, and repeated E cannot skip it",
		aid_choice != null and aid_choice_opened and bool(aid_choice.call("is_treatment_choice_open"))
		and aid_choice_panel != null and aid_choice_panel.visible
		and treat_now_button != null and treat_now_button.text.contains("针法施救")
		and defer_button != null and defer_button.text.contains("暂缓施针")
		and repeat_e_rejected and not campaign.has_flag("frm_li_medical_aid")
		and requested_events.count("frm_event_li_stream_aid") == 0)
	var aid_player := Globals.get_player(1) as PlayerEntity
	var aid_position := aid_player.global_position if aid_player != null else Vector2.ZERO
	Input.action_press("move_right")
	for _frame in range(4):
		await get_tree().physics_frame
	Input.action_release("move_right")
	check("the creek aid modal holds Han in place while a movement key is pressed",
		aid_player != null and not aid_player.input_enabled
		and aid_player.global_position.distance_to(aid_position) < 0.5)
	if aid_choice != null:
		_press_scene_key(aid_choice, KEY_2)
	var treatment_deferred := aid_choice != null and not bool(aid_choice.call("is_treatment_choice_open"))
	check("waiting to observe leaves the Host story state and aid event untouched",
		treatment_deferred and not campaign.has_flag("frm_li_medical_aid")
		and aid_player != null and aid_player.input_enabled
		and campaign.chapter_id == chapter_before_aid_choice
		and requested_events.count("frm_event_li_stream_aid") == 0)
	var treatment_choice_reopened := await _interact(level, "treat_li_at_stream")
	if aid_choice != null:
		_press_scene_key(aid_choice, KEY_1)
	var treat_li_ok := campaign.has_flag("frm_li_medical_aid")
	var repeat_li_aid_ok := await _interact(level, "treat_li_at_stream")
	check("the chosen needle treatment delegates to the existing story action exactly once",
		treatment_choice_reopened and treat_li_ok and not repeat_li_aid_ok
		and requested_events.count("frm_event_li_stream_aid") == 1)
	check("CH0020 aid emits no XP, item, or equipment/combat reward", _xp() == xp_before and _inventory_signature(Globals.get_player(1)) == cliff_inventory_before and Globals.get_player(1).weapon == cliff_weapon_before)
	await _finish_stage(level)
	check("fixed CH0021 threat resolves without retaliation", await _interact(level, "accept_li_threat") and campaign.has_flag("frm_li_threat_survived"))
	check("after the creek threat the objective directs Han back to Valley",
		level._objective_target_id() == "leave_gate_cliff"
		and level.get_frm_ui_context().objective.contains("返回神手谷"))
	check("return to valley requires the fixed non-combat outcome", await _travel(level, "leave_gate_cliff", "frm_map_shenshou_valley"))
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	campaign = level.campaign
	var return_valley_inventory_before := _inventory_signature(Globals.get_player(1))
	check("four-year return points to the uncompleted rabbit observation", level._objective_target_id() == "rabbit_liquid_test"
		and level.get_frm_ui_context().objective.contains("两只试验兔"))
	var rabbits_observed := await _interact(level, "rabbit_liquid_test")
	check("after the rabbit observation the next objective advances to herbs", rabbits_observed
		and level._objective_target_id() == "mature_herbs"
		and level.get_frm_ui_context().objective.contains("药草"))
	var herbs_observed := await _interact(level, "mature_herbs")
	check("after the herb observation the next objective advances to the bottle cycle", herbs_observed
		and level._objective_target_id() == "confirm_bottle_cycle"
		and level.get_frm_ui_context().objective.contains("瓶液周期"))
	check("rabbit and herb observations do not mint loot or XP", _inventory_signature(Globals.get_player(1)) == return_valley_inventory_before and _xp() == xp_before)
	check("CH0030 Mo context stays closed before the fourth-layer return beat", level.get_mo_agent_context().is_empty() and not level._mo_agent_target_is_current("mo_confession"))
	var bottle_cycle_confirmed := await _interact(level, "confirm_bottle_cycle")
	check("after bottle-cycle confirmation the next objective advances to the fourth layer", bottle_cycle_confirmed
		and level._objective_target_id() == "reach_fourth_layer"
		and level.get_frm_ui_context().objective.contains("第四层"))
	var fourth_layer_reached := await _interact(level, "reach_fourth_layer")
	check("fourth-layer Host result advances to Mo's return without repeating observations", fourth_layer_reached
		and int(level.campaign.get("changchun_gong_layer")) == 4
		and level._objective_target_id() == "mo_confession")
	var mo_target: Dictionary = level._target_by_id("mo_confession")
	if not mo_target.is_empty():
		player = Globals.get_player(1)
		player.global_position = level.to_global(mo_target.position)
		player.velocity = Vector2.ZERO
		await get_tree().physics_frame
	var mo30_context: Dictionary = level.get_mo_agent_context()
	check("Mo context exposes the exact CH0030 timepoint and beat before confession", mo30_context.get("actor_id") == "frm_char_mo_dafu" and mo30_context.get("source_chapter_number") == 30 and mo30_context.get("timepoint_id") == "frm_t3_mo_return_confession" and mo30_context.get("beat_id") == "frm_beat_mo_age_and_formula_revelation" and level._mo_agent_target_is_current("mo_confession"))
	level._sync_npc_presence()
	var chapter30_dialogue_opened := level.talk_to_nearest_character()
	await _wait_frames(18)
	var chapter30_dialogue_label := level.active_character_balloon.find_child("DialogueLabel", true, false) as RichTextLabel if is_instance_valid(level.active_character_balloon) else null
	var chapter30_responses := level.active_character_balloon.find_child("ResponsesMenu", true, false) as DialogueResponsesMenu if is_instance_valid(level.active_character_balloon) else null
	var confession_choice_available := false
	if chapter30_responses != null:
		for response: Control in chapter30_responses.get_menu_items():
			if response is Button and (response as Button).text.contains("身世"):
				confession_choice_available = true
	var chapter30_confession_line: DialogueLine = await level._npc_presence_actor.interaction_session.next_dialogue_line("mo_confession") if level._npc_presence_actor != null else null
	check("Mo's CH0030 world dialogue becomes present and playable at its authored return gate", chapter30_dialogue_opened
		and level._npc_presence_actor != null and level._npc_presence_actor.is_present()
		and level._npc_presence_actor.location_id == &"mo_confession"
		and level._npc_presence_actor.source_chapter_number == 30
		and level._npc_presence_actor.interaction_session.current_chapter == 30
		and chapter30_dialogue_label != null and chapter30_dialogue_label.visible_characters > 0
		and confession_choice_available)
	check("the unlocked CH0030 confession choice returns the age self-report but not future transfer knowledge",
		chapter30_confession_line != null and chapter30_confession_line.text.contains("三十七")
		and not chapter30_confession_line.text.contains("夺取你的身体"))
	if is_instance_valid(level.active_character_balloon):
		level.active_character_balloon.queue_free()
		await _wait_frames(2)
	player.global_position += Vector2(180, 0)
	await get_tree().physics_frame
	check("CH0030 scoped context closes after Han leaves the Mo target", level.get_mo_agent_context().is_empty())
	check("Mo's CH0030 explanation does not expose the later transfer plan", await _interact(level, "mo_confession") and not level.campaign.has_flag("frm_mo_transfer_plan_known"))
	check("CH0030 Mo context closes after the authored confession phase", level.get_mo_agent_context().is_empty() and not level._mo_agent_target_is_current("mo_confession"))
	check("the deadline threat is the next visible objective before the antidote test",
		level._objective_target_id() == "accept_corpse_insect"
		and level.get_frm_ui_context().objective.contains("先听墨大夫以虫丸相胁"))
	var corpse_insect_accepted := await _interact(level, "accept_corpse_insect")
	check("the objective moves to the antidote only after the deadline arrangement",
		corpse_insect_accepted and level._objective_target_id() == "test_claimed_antidote"
		and level.get_frm_ui_context().objective.contains("谨慎检验墨大夫所称的解药"))
	check("threat and failed antidote test open preparation", corpse_insect_accepted and await _interact(level, "test_claimed_antidote") and level._route_is_open("hidden_pool"))
	check("standard Transfer reaches hidden pool", await _travel(level, "hidden_pool", "u3_frm_map_hidden_pool"))
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	campaign = level.campaign
	var pool_inventory_before := _inventory_signature(Globals.get_player(1))
	var replay_before := int(level.campaign.get("li_sparring_replays"))
	var spar_one := await _interact(level, "spar_li_feiyu")
	var spar_two := await _interact(level, "spar_li_feiyu")
	check("repeatable Li practice records two source-bounded losses", spar_one and spar_two and int(level.campaign.get("li_sparring_replays")) == replay_before + 2)
	check("Li practice yields no XP or item reward", _xp() == xp_before and _inventory_signature(Globals.get_player(1)) == pool_inventory_before)
	check("Li's months of instruction reach layer five only", await _interact(level, "practice_li_months") and int(level.campaign.get("changchun_gong_layer")) == 5)
	check("manual reading and report do not grant full skills or Li's capture credit", await _interact(level, "study_li_manuals") and await _interact(level, "tell_li_about_spies") and not level.campaign.has_flag("frm_han_captured_spies"))
	check("ravine route opens after lessons, report, and manual reading", level._route_is_open("hidden_ravine") and await _travel(level, "enter_hidden_ravine", "u3_frm_map_hidden_ravine"))
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	campaign = level.campaign
	var physician_valley_inventory_before := _inventory_signature(Globals.get_player(1))
	check("four-month ravine progression reaches layer six with partial Luo Yan", await _interact(level, "practice_luo_yan_step") and int(level.campaign.get("changchun_gong_layer")) == 6)
	check("source-authored confrontation opens from the ravine return", level._route_is_open("mo_confrontation") and await _travel(level, "return_to_mo", "u3_frm_map_mo_ritual_room"))
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	campaign = level.campaign
	check("ritual-room route preserves the CH0043 sixth-layer state", int(campaign.get("changchun_gong_layer")) == 6)
	check("combat sequence rejects an out-of-order counter", not await _interact(level, "mo_concealed_spike") and int(level.campaign.get("mo_encounter_phase")) == 0)
	var combat_xp := _xp()
	var combat_inventory := _inventory_signature(Globals.get_player(1))
	check("Han loses ground and is captured in the fixed fight arc", await _interact(level, "mo_pulse_check") and await _interact(level, "mo_smoke_counter") and await _interact(level, "mo_silver_hands") and await _interact(level, "mo_concealed_spike") and await _interact(level, "iron_slave_capture") and await _interact(level, "mo_bind_talisman") and level.campaign.has_flag("frm_iron_slave_captured_han"))
	check("failed transfer fixes Han's survival, Mo's death, and one aftermath event", await _interact(level, "mo_failed_transfer") and level.campaign.has_flag("frm_mo_dead") and requested_events.count("frm_event_mo_transfer_aftermath") == 1 and int(level.campaign.get("protagonist_age_min")) == 16)
	var aftermath_activation: Dictionary = DataManager.get_file_data().nps_activations.get("frm_event_mo_transfer_aftermath", {})
	DataManager.get_file_data().nps_activations.erase("frm_event_mo_transfer_aftermath")
	check("missing aftermath activation cannot unlock Yu's testimony", not level._host_story_event_committed("frm_event_mo_transfer_aftermath", "frm.story.mo_transfer.aftermath_observed") and not await _interact(level, "yu_testimony"))
	DataManager.get_file_data().nps_activations["frm_event_mo_transfer_aftermath"] = aftermath_activation
	check("pending aftermath activation blocks Yu's testimony", aftermath_activation.get("status", "") == "pending" and not level._host_story_event_committed("frm_event_mo_transfer_aftermath", "frm.story.mo_transfer.aftermath_observed") and not await _interact(level, "yu_testimony"))
	await _finish_stage(level)
	check("matching aftermath receipt unlocks Yu's testimony", level._host_story_event_committed("frm_event_mo_transfer_aftermath", "frm.story.mo_transfer.aftermath_observed"))
	var aftermath_committed_activation: Dictionary = DataManager.get_file_data().nps_activations.get("frm_event_mo_transfer_aftermath", {}).duplicate(true)
	var aftermath_flag: Dictionary = DataManager.get_file_data().game_data.quest_state.get("frm.story.mo_transfer.aftermath_observed", {}).duplicate(true)
	DataManager.get_file_data().nps_activations.erase("frm_event_mo_transfer_aftermath")
	check("aftermath story flag alone cannot unlock Yu's testimony", not level._host_story_event_committed("frm_event_mo_transfer_aftermath", "frm.story.mo_transfer.aftermath_observed") and not await _interact(level, "yu_testimony"))
	DataManager.get_file_data().nps_activations["frm_event_mo_transfer_aftermath"] = aftermath_committed_activation
	DataManager.get_file_data().game_data.quest_state["frm.story.mo_transfer.aftermath_observed"] = {"status": "completed", "activation_id": "wrong_activation"}
	check("matching event receipt with a wrong story-flag activation stays locked", not level._host_story_event_committed("frm_event_mo_transfer_aftermath", "frm.story.mo_transfer.aftermath_observed"))
	DataManager.get_file_data().game_data.quest_state["frm.story.mo_transfer.aftermath_observed"] = aftermath_flag
	check("duplicate aftermath request cannot be issued after commit", not await _interact(level, "mo_failed_transfer") and requested_events.count("frm_event_mo_transfer_aftermath") == 1)
	check("Yu's memories and skills remain unusable; no combat reward is given", await _interact(level, "yu_testimony") and level.campaign.has_flag("frm_yu_memory_limit_known") and not level.campaign.has_flag("frm_yu_skills_usable") and _xp() == combat_xp and _inventory_signature(Globals.get_player(1)) == combat_inventory)
	check("poison and daylight finish Yu without XP or drops", await _interact(level, "yu_poison_attack") and await _interact(level, "yu_daylight") and level.campaign.has_flag("frm_yu_dead") and _xp() == combat_xp)
	check("letter, Quhun, and room aftermath stay within CH0062–64", await _interact(level, "read_mo_letter") and await _interact(level, "bind_iron_slave") and await _interact(level, "destroy_ritual_room") and level.campaign.has_flag("frm_capsule_poison_revealed") and level.campaign.has_flag("frm_quhun_named"))
	check("six-month return uses stable Shen Shou Valley state", await _travel(level, "return_after_six_months", "frm_map_shenshou_valley"))
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	campaign = level.campaign
	check("first six-month return records the U3 physician milestone",
		campaign.has_flag("frm_six_months_later") and campaign.chapter_id == "u3_frm_gc_valley_physician")
	var retired_valley_character_targets := [
		"zhang_tie_meal", "dummy_practice", "bottle_night",
		"mo_intro", "medicine_study", "formula_instruction", "formula_exam",
		"after_exam_state", "first_layer", "mo_confession"
	]
	for retired_target_id: String in retired_valley_character_targets:
		var retired_target: Dictionary = level._target_by_id(retired_target_id)
		check("six-month return closes retired character dialogue spec: %s" % retired_target_id,
			not retired_target.is_empty() and level._character_dialogue_spec(retired_target).is_empty())
		if retired_target.is_empty():
			continue
		var retired_player: PlayerEntity = Globals.get_player(1)
		retired_player.global_position = level.to_global(retired_target.position)
		retired_player.velocity = Vector2.ZERO
		await get_tree().physics_frame
		level._sync_npc_presence()
		var retired_actor: FRMNPCPresenceActor = level._npc_presence_actor
		check("six-month return mounts no Zhang/Mo actor at retired anchor: %s" % retired_target_id,
			not is_instance_valid(retired_actor) or not retired_actor.is_present()
			or not [StringName("frm_char_zhang_tie"), StringName("frm_char_mo_dafu")].has(retired_actor.character_id))
		check("six-month return cannot open Q dialogue at retired anchor: %s" % retired_target_id,
			not level.talk_to_nearest_character() and not level.is_dialogue_open())
	var first_six_month_age_min := campaign.protagonist_age_min
	var first_six_month_age_max := campaign.protagonist_age_max
	var first_six_month_layer := campaign.changchun_gong_layer
	var first_six_month_chapter := campaign.chapter_id
	var repeat_return_routes_open := level._route_is_open("hidden_pool")
	check("late save can retrace the existing valley-to-Mo route", repeat_return_routes_open)
	if not repeat_return_routes_open:
		_finish()
		return
	var repeat_return_ok := await _travel(level, "hidden_pool", "u3_frm_map_hidden_pool")
	if repeat_return_ok:
		level = Globals.get_current_level() as FRMWorldLevel
		repeat_return_ok = await _travel(level, "enter_hidden_ravine", "u3_frm_map_hidden_ravine")
	if repeat_return_ok:
		level = Globals.get_current_level() as FRMWorldLevel
		repeat_return_ok = await _travel(level, "return_to_mo", "u3_frm_map_mo_ritual_room")
	check("late save reaches the existing ritual-room return route", repeat_return_ok)
	if not repeat_return_ok:
		_finish()
		return
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	campaign = level.campaign
	var first_six_month_flags: Dictionary = campaign.flags.duplicate(true)
	for later_u4_flag: String in [
		"frm_elder_treatment_started", "frm_li_chang_treatment_completed",
		"frm_wind_art_training_completed", "frm_wind_art_unlocked",
		"frm_luo_yan_step_unlocked", "frm_fireball_unlocked",
		"frm_wind_art_used", "frm_luo_yan_step_used", "frm_fireball_close_contact_used",
		"frm_caixia_infiltration_started", "frm_caixia_raid_completed",
		"frm_seven_xuan_departure_started", "frm_return_home_completed",
	]:
		campaign.set_flag(later_u4_flag)
	campaign.set_protagonist_age_range(18, 18)
	campaign.set_changchun_gong_layer(8)
	campaign.set_chapter("u4_frm_gc_return_home")
	var later_story_state := {
		"age_min": campaign.protagonist_age_min,
		"age_max": campaign.protagonist_age_max,
		"layer": campaign.changchun_gong_layer,
		"chapter": campaign.chapter_id,
	}
	var repeated_six_month_return := await _travel(level, "return_after_six_months", "frm_map_shenshou_valley")
	level = Globals.get_current_level() as FRMWorldLevel
	campaign = level.campaign
	check("revisiting the six-month return after later progression preserves age, layer, and chapter",
		repeated_six_month_return and campaign.has_flag("frm_six_months_later")
		and campaign.protagonist_age_min == int(later_story_state["age_min"])
		and campaign.protagonist_age_max == int(later_story_state["age_max"])
		and campaign.changchun_gong_layer == int(later_story_state["layer"])
		and campaign.chapter_id == str(later_story_state["chapter"]))
	if not repeated_six_month_return:
		_finish()
		return
	campaign.protagonist_age_min = first_six_month_age_min
	campaign.protagonist_age_max = first_six_month_age_max
	campaign.changchun_gong_layer = first_six_month_layer
	campaign.chapter_id = first_six_month_chapter
	campaign.flags = first_six_month_flags
	check("CH0065–69 valley and courtyard chronology retains age sixteen to seventeen and layer six", int(campaign.get("protagonist_age_min")) == 16 and int(campaign.get("protagonist_age_max")) == 17 and int(campaign.get("changchun_gong_layer")) == 6)
	check("CH0065 physician role and last two layers do not claim layer seven", await _interact(level, "take_medical_duties") and await _interact(level, "find_last_two_layers") and int(level.campaign.get("changchun_gong_layer")) == 6)
	check("CH0066 private valley and maid refusal remain fixed", await _interact(level, "secure_private_valley") and await _interact(level, "decline_maid_offer") and level.campaign.has_flag("frm_maid_offer_refused"))
	check("bell rule enables CH0068 physician request", await _interact(level, "valley_bell_rule") and level._route_is_open("poisoned_elder_call"))
	var fireball_ok := await _interact(level, "practice_fireball")
	level._input(_eye_sight_key_event())
	check("CH0068 Eye Sight stays unavailable until it is learned", level.find_child("FRMEyeSightAura", true, false) == null)
	var eye_sight_ok := await _interact(level, "practice_eye_sight")
	var eye_sight_player: PlayerEntity = Globals.get_player(1)
	var eye_sight_revision := campaign.revision
	var eye_sight_mana := eye_sight_player.mana if eye_sight_player != null else -1.0
	var eye_sight_stamina := eye_sight_player.stamina if eye_sight_player != null else -1.0
	level._input(_eye_sight_key_event())
	var eye_sight_aura := level.find_child("FRMEyeSightAura", true, false) as FRMEyeSightAura
	level._refresh_hud()
	var eye_sight_button := level.find_child("FRMEyeSightButton", true, false) as Button
	check("learned Eye Sight shows only Han's local aura and becomes an available action",
		eye_sight_ok and eye_sight_aura != null and eye_sight_aura.is_observing()
		and eye_sight_aura.global_position == eye_sight_player.global_position
		and eye_sight_button != null and eye_sight_button.visible and eye_sight_button.text == "收起天眼术 V")
	level._input(_eye_sight_key_event())
	check("Eye Sight can be dismissed without changing campaign or player resources",
		eye_sight_aura != null and not eye_sight_aura.is_observing()
		and campaign.revision == eye_sight_revision
		and eye_sight_player.mana == eye_sight_mana and eye_sight_player.stamina == eye_sight_stamina)
	var search_field := LineEdit.new()
	level.add_child(search_field)
	search_field.grab_focus()
	level._input(_eye_sight_key_event())
	check("typing V in a focused text field leaves Eye Sight unchanged",
		get_viewport().gui_get_focus_owner() == search_field and not eye_sight_aura.is_observing())
	search_field.release_focus()
	search_field.queue_free()
	var dialogue_stub := Node.new()
	level.add_child(dialogue_stub)
	level.active_character_balloon = dialogue_stub
	level._input(_eye_sight_key_event())
	check("dialogue V input leaves Eye Sight unchanged", not eye_sight_aura.is_observing())
	level.active_character_balloon = null
	dialogue_stub.queue_free()
	var other_spells_ok := await _interact(level, "attempt_other_spells")
	check("CH0067–68 partial spell progression is recorded without advancing the layer", fireball_ok and eye_sight_ok and other_spells_ok and int(level.campaign.get("changchun_gong_layer")) == 6)
	check("partial spell practice grants no XP or items", _xp() == xp_before and _inventory_signature(Globals.get_player(1)) == physician_valley_inventory_before)
	check("bell call transfers to the accepted Li Chang courtyard map", await _travel(level, "answer_poisoned_elder_bell", "u3_frm_map_li_chang_courtyard"))
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	campaign = level.campaign
	var courtyard_inventory_before := _inventory_signature(Globals.get_player(1))
	check("courtyard route preserves source age range and layer", int(campaign.get("protagonist_age_min")) == 16 and int(campaign.get("protagonist_age_max")) == 17 and int(campaign.get("changchun_gong_layer")) == 6)
	check("CH0069 observes Li and the unnamed girl without relationship mechanics", await _interact(level, "observe_li_and_girl") and level.campaign.has_flag("frm_li_girl_observed"))
	var triage_started := await _interact(level, "begin_elder_triage")
	check("courtyard endpoint starts only an adapted exam and asserts no cure", triage_started and level.campaign.has_flag("frm_elder_treatment_started") and not level.campaign.has_flag("frm_elder_cured"))
	check("CH0069 observation and triage grant no XP or items", _xp() == xp_before and _inventory_signature(Globals.get_player(1)) == courtyard_inventory_before)
	check("full continuation retains no unsupported XP or inventory rewards", _xp() == xp_before and _inventory_signature(Globals.get_player(1)) == courtyard_inventory_before)
	var expected_story_events: Array[String] = ["frm_event_mysterious_bottle_sealed", "frm_event_mysterious_bottle_green_liquid", "frm_event_li_stream_aid", "frm_event_mo_transfer_aftermath", "frm_event_li_chang_treatment"]
	check("only the five accepted story presentation requests fire in authored order", requested_events == expected_story_events)
	print("FRM_WORLD_ARC_EVENTS ", requested_events)
	_finish()

func _load_level(path: String) -> FRMWorldLevel:
	var packed := load(path) as PackedScene
	if packed == null:
		push_error("FRM arc test could not load scene: " + path)
		return null
	var level := packed.instantiate() as FRMWorldLevel
	get_tree().root.add_child(level)
	await _wait_frames(8)
	await level.init_scene()
	await _wait_frames(2)
	return level

func _track_events(level: FRMWorldLevel) -> void:
	if level != null:
		level.story_beat_requested.connect(func(event_id: String, _map: String) -> void: requested_events.append(event_id))

func _travel(level: FRMWorldLevel, route_id: String, expected_map_id: String) -> bool:
	if level == null or not await _interact(level, route_id):
		return false
	for _frame in range(480):
		await get_tree().process_frame
		var current := Globals.get_current_level() as FRMWorldLevel
		if current != null and current.map_id == expected_map_id and not SceneManager._loading_in_progress:
			await _wait_frames(3)
			return current.get_path() == NodePath("/root/Level") and current.campaign.get_path() == NodePath("/root/Level/FRMCampaignState")
	return false

func _eye_sight_key_event() -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = KEY_V
	event.physical_keycode = KEY_V
	event.pressed = true
	return event

func _interact(level: FRMWorldLevel, target_id: String) -> bool:
	if level == null:
		return false
	var target: Dictionary = level._target_by_id(target_id)
	var player: PlayerEntity = Globals.get_player(1)
	if target.is_empty() or player == null:
		return false
	player.global_position = level.to_global(target.position)
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	if target_id != "bottle_night":
		return level.interact_target(target_id)
	var gameplay := level.get_node_or_null("ValleyBottleRouteGameplay")
	var before := int(level.campaign.get("bottle_nights_observed"))
	await _wait_frames(55)
	if gameplay == null or not bool(gameplay.call("is_observation_active")):
		return false
	var light_position: Vector2 = gameplay.call("get_observation_point_position")
	player.global_position = level.to_global(light_position)
	await _wait_frames(55)
	return int(level.campaign.get("bottle_nights_observed")) == before + 1

func _read_jin_menu(actor: FRMNPCPresenceActor, level: FRMWorldLevel) -> Dictionary:
	return await _read_jin_dialogue(actor, level, "")

func _read_jin_option(actor: FRMNPCPresenceActor, level: FRMWorldLevel, fragment: String) -> Dictionary:
	return await _read_jin_dialogue(actor, level, fragment)

func _read_jin_dialogue(actor: FRMNPCPresenceActor, level: FRMWorldLevel, fragment: String) -> Dictionary:
	if actor == null or actor.interaction_session == null or level == null:
		return {}
	var dialogue_manager: Node = get_tree().root.get_node_or_null("DialogueManager")
	if dialogue_manager == null:
		return {}
	var previous_get_current_scene: Callable = dialogue_manager.get_current_scene
	dialogue_manager.get_current_scene = func() -> Node: return level
	var session := actor.interaction_session
	var prepared := session.prepare_interaction(actor.character_id, actor.source_chapter_number) == OK
	var opening: DialogueLine = await session.next_dialogue_line() if prepared else null
	var response: Variant = _find_response(opening, fragment) if not fragment.is_empty() else null
	var reply: DialogueLine = await session.next_dialogue_line(response.next_id) \
		if response != null and response.is_allowed else null
	var follow_up: DialogueLine = await session.next_dialogue_line(reply.next_id) \
		if reply != null and fragment.contains("问他叫什么名字") else null
	dialogue_manager.get_current_scene = previous_get_current_scene
	return {"prepared": prepared, "opening": opening, "response": response, "reply": reply, "follow_up": follow_up}

func _find_response(line: DialogueLine, text_fragment: String) -> Variant:
	if line == null:
		return null
	for response in line.responses:
		if response.text.contains(text_fragment):
			return response
	return null

func _finish_stage(level: FRMWorldLevel) -> void:
	await _wait_frames(3)
	var conductor := level.get_node_or_null("NPSConductor") as NPSConductor
	if conductor != null and conductor.active and conductor.current != null:
		conductor.current.finish_stage("completed")
		await _wait_frames(12)

func _wait_frames(count: int) -> void:
	for _frame in range(count):
		await get_tree().physics_frame

func _inventory_signature(player: PlayerEntity) -> Array[String]:
	var result: Array[String] = []
	if player == null or player.inventory == null:
		return result
	for stack: ContentItem in player.inventory.items:
		if stack != null and stack.item != null:
			result.append("%s:%d" % [stack.item.resource_name, stack.quantity])
	result.sort()
	return result

func _press_scene_key(controller: Node, key_code: int) -> void:
	var event := InputEventKey.new()
	event.keycode = key_code
	event.physical_keycode = key_code
	event.pressed = true
	controller.call("_input", event)

func _xp() -> int:
	var data := DataManager.get_player_data(1) as DataPlayer
	return data.experience if data != null else -1

func check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("FRM_WORLD_ARC_PASS ", label)
	else:
		failed.append(label)
		push_error("FRM_WORLD_ARC_FAIL " + label)

func _finish() -> void:
	await AUDIO_EXIT_QUIESCENCE.stop_and_drain(get_tree())
	print("FRM_WORLD_ARC_RESULT passed=%d failed=%d" % [passed, failed.size()])
	for label in failed:
		printerr("FRM_WORLD_ARC_FAILURE ", label)
	get_tree().quit(0 if failed.is_empty() else 1)
