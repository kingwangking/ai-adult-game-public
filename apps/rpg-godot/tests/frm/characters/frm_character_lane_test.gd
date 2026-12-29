extends SceneTree
## Isolated regression for lane C's source-bounded offline character package.

const InteractionScript = preload("res://scripts/characters/frm_character_interaction.gd")
const SAVE_PATH := "user://frm_character_lane_test.tres"

var passed := 0
var failures: Array[String] = []


func check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("FRM_CHARACTER_PASS ", label)
	else:
		failures.append(label)
		push_error("FRM_CHARACTER_FAIL " + label)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	for _frame in range(3):
		await process_frame
	check("Dialogue Manager autoload is available", root.get_node_or_null("DialogueManager") != null)
	check("DataManager autoload is available", root.get_node_or_null("DataManager") != null)
	_check_age_boundaries()
	_check_knowledge_boundaries()
	await _check_offline_dialogues()
	await _check_explore_persistence_and_authority_separation()
	_check_malformed_explore_state_fails_closed()
	_clear_test_save()
	print("FRM_CHARACTER_RESULT passed=", passed, " failed=", failures.size())
	quit(0 if failures.is_empty() else 2)


func _check_age_boundaries() -> void:
	var han := _load_profile(&"frm_char_han_li")
	var wuyan := _load_profile(&"frm_char_wu_yan")
	var mo := _load_profile(&"frm_char_mo_dafu")
	var li := _load_profile(&"frm_char_li_feiyu")
	var yu := _load_profile(&"frm_char_yu_zitong")
	var uncle := _load_profile(&"frm_char_han_third_uncle")
	var wang := _load_profile(&"frm_char_wang_hufa")
	var zhang_tie := _load_profile(&"frm_char_zhang_tie")
	var unknown_cast := [
		_load_profile(&"frm_char_yue_tangzhu"),
		_load_profile(&"frm_char_zhang_jun"),
		_load_profile(&"frm_char_wu_mingrui"),
		_load_profile(&"frm_char_jin_dongbao"),
	]
	check("Han's exact age is ten at the opening", han != null and han.age_exact == 10 and han.age_evidence_chapter == &"CH0001")
	check("Han's age is stored only at named source timepoints", han != null and han.age_minimum == -1 and han.age_maximum == -1 and han.age_timepoints.size() == 4 and han.age_record_at(14).is_empty())
	check("Han is fourteen at CH0015, sixteen at CH0061, and 16–17 at CH0065", han != null and han.age_record_at(15).get("age", -1) == 14 and han.age_record_at(61).get("age", -1) == 16 and han.age_record_at(65).get("age_minimum", -1) == 16 and han.age_record_at(65).get("age_maximum", -1) == 17)
	check("Wuyan's source-confirmed age is thirteen", wuyan != null and wuyan.age_exact == 13 and wuyan.age_evidence_chapter == &"CH0003")
	check("Mo's age is his CH0030 self-report, not the earlier appearance", mo != null and mo.age_exact == 37 and mo.age_timepoints.size() == 1 and mo.age_record_at(5).is_empty() and mo.age_record_at(30).get("age", -1) == 37 and mo.confirmed_adult())
	check("Mo's CH0030 confession uses the canonical return-confession timepoint", mo != null and mo.timepoint_ids.has("frm_t3_mo_return_confession") and not mo.timepoint_ids.has("frm_t6_confession") and mo.timepoint_ids.has("frm_t3_four_years_later") and mo.timepoint_ids.has("frm_t7_coercion"))
	check("Third uncle is known adult while numeric age stays unknown", uncle != null and uncle.confirmed_adult() and uncle.age_exact == -1)
	check("Wang's forties are represented as a range, not an exact age", wang != null and wang.age_minimum == 40 and wang.age_maximum == 49 and wang.age_exact == -1)
	check("Zhang Tie remains a child with numeric age unknown", zhang_tie != null and zhang_tie.adult_status == &"not_adult" and zhang_tie.age_exact == -1)
	check("Li Feiyu has no numeric age or adult assumption", li != null and li.age_exact == -1 and li.age_certainty == &"unconfirmed_youth" and li.adult_status == &"unknown" and not li.adult_relationship_content_allowed(69))
	check("Yu Zitong's age and adult status remain unknown", yu != null and yu.age_exact == -1 and yu.adult_status == &"unknown" and not yu.adult_relationship_content_allowed(60))
	var unknowns_preserved := true
	for profile in unknown_cast:
		unknowns_preserved = unknowns_preserved and profile.age_certainty == &"numeric_unknown" and profile.age_exact == -1 and profile.age_minimum == -1 and profile.age_maximum == -1 and profile.adult_status == &"unknown"
	check("age-unknown supporting cast remains numerically and categorically unknown", unknowns_preserved)
	check("confirmed adulthood alone does not enable opening-slice adult content", mo != null and not mo.adult_relationship_content_allowed(10) and not mo.adult_relationship_content_allowed(11))
	var unknown_ages_fail_closed := true
	for profile in unknown_cast:
		unknown_ages_fail_closed = unknown_ages_fail_closed and not profile.confirmed_adult() and not profile.adult_relationship_content_allowed(11)
	check("unknown ages fail closed for adult eligibility", unknown_ages_fail_closed)
	check("child characters fail adult eligibility", han != null and not han.adult_relationship_content_allowed(11) and wuyan != null and not wuyan.adult_relationship_content_allowed(11))


func _check_knowledge_boundaries() -> void:
	var han := _load_profile(&"frm_char_han_li")
	var mo := _load_profile(&"frm_char_mo_dafu")
	check("Han at CH0001 cannot know Wuyan's later placement explanation", han != null and not han.has_knowledge(&"han.wuyan_connection", 1))
	check("Han learns the attributed Wuyan explanation only after the trial", han != null and han.has_knowledge(&"han.wuyan_connection", 5))
	check("Han's CH0015 age is explicit without interpolation", han != null and han.has_knowledge(&"han.age_fourteen", 15) and not han.has_knowledge(&"han.age_fourteen", 14))
	check("Han cannot know the bottle before CH0010", han != null and not han.has_knowledge(&"han.sealed_bottle", 9))
	check("Han can discuss the still-unexplained bottle at CH0010", han != null and han.has_knowledge(&"han.sealed_bottle", 10))
	check("Mo's undisclosed motive is not projected as knowledge", mo != null and not mo.has_knowledge(&"mo.hidden_motive", 10))
	check("Han cannot know about the body-transfer plan before the ritual", han != null and not han.has_knowledge(&"han.mo_transfer_revealed", 54) and han.has_knowledge(&"han.mo_transfer_revealed", 57))
	check("Han hears Yu only as testimony after the ritual", han != null and not han.has_knowledge(&"han.yu_account", 57) and han.fact_for(&"han.yu_account", 58).get("kind", "") == "testimony")
	check("Zhang Tie's fate stays unknown to Han until Quhun appears", han != null and not han.has_knowledge(&"han.quhun_resemblance", 62) and han.has_knowledge(&"han.quhun_resemblance", 63))
	check("Han's later pages are not mistaken for reaching layer seven", han != null and han.has_knowledge(&"han.levels_seven_eight_unreached", 65) and not han.has_knowledge(&"han.level_seven", 69))
	check("Yu poison mechanics and the unnamed girl's age or identity do not leak to Han", han != null and not han.has_knowledge(&"han.yu_poison_mechanism", 69) and not han.has_knowledge(&"han.girl_age", 69) and not han.has_knowledge(&"han.girl_identity", 69))
	check("Mo's true plan is not disclosed in the early Han timepoint", mo != null and not mo.has_knowledge(&"mo.body_transfer_revealed", 54) and mo.has_knowledge(&"mo.body_transfer_revealed", 55))
	check("unmapped future knowledge is denied", han != null and not han.has_knowledge(&"future_revelation", 10))
	check("Han remains available through the audited post-conflict route", InteractionScript.new().prepare_interaction(&"frm_char_han_li", 69) == OK)
	check("chapter after the audited source packet is unavailable", InteractionScript.new().prepare_interaction(&"frm_char_han_li", 70) == ERR_UNAVAILABLE)
	check("Mo is absent while away and after his death", InteractionScript.new().prepare_interaction(&"frm_char_mo_dafu", 20) == ERR_UNAVAILABLE and InteractionScript.new().prepare_interaction(&"frm_char_mo_dafu", 57) == ERR_UNAVAILABLE)
	check("Mo returns for the confrontation timepoints", InteractionScript.new().prepare_interaction(&"frm_char_mo_dafu", 50) == OK and InteractionScript.new().prepare_interaction(&"frm_char_mo_dafu", 56) == OK)
	check("Zhang Tie cannot appear before the source introduces him", InteractionScript.new().prepare_interaction(&"frm_char_zhang_tie", 4) == ERR_UNAVAILABLE)
	check("Zhang Tie is not a speaking NPC after his source window", InteractionScript.new().prepare_interaction(&"frm_char_zhang_tie", 14) == ERR_UNAVAILABLE)
	check("Quhun is not registered as a speaking character", InteractionScript.new().load_profile(&"frm_char_quhun") == null and InteractionScript.new().prepare_interaction(&"frm_char_quhun", 63) == ERR_DOES_NOT_EXIST)
	check("Li appears only at source-backed encounter and training windows", InteractionScript.new().prepare_interaction(&"frm_char_li_feiyu", 21) == OK and InteractionScript.new().prepare_interaction(&"frm_char_li_feiyu", 32) == ERR_UNAVAILABLE and InteractionScript.new().prepare_interaction(&"frm_char_li_feiyu", 69) == OK)
	check("Yu's authored interaction ends before his CH0061 death", InteractionScript.new().prepare_interaction(&"frm_char_yu_zitong", 58) == OK and InteractionScript.new().prepare_interaction(&"frm_char_yu_zitong", 61) == ERR_UNAVAILABLE)


func _check_offline_dialogues() -> void:
	var ids := _character_ids()
	check("catalog has all twelve source-mapped speaking characters", ids.size() == 12)
	var opening_lines: Array[String] = []
	for character_id in ids:
		var interaction = InteractionScript.new()
		var profile := _load_profile(StringName(character_id))
		check("profile loads for " + character_id, profile != null)
		if profile == null:
			continue
		check("local dialogue file exists for " + character_id, ResourceLoader.exists(profile.dialogue_path))
		check("offline interaction mode for " + character_id, interaction.offline_only())
		check("source, timepoint, age, knowledge, and rights metadata for " + character_id, profile.source_chapters.size() > 0 and profile.timepoint_ids.size() > 0 and not profile.age_certainty.is_empty() and not profile.knowledge_scope.is_empty() and profile.asset_rights == &"local_internal_unlicensed")
		check("profile is available at its first source chapter for " + character_id, interaction.prepare_interaction(profile.character_id, profile.first_available_chapter) == OK)
		if interaction.current_profile == null:
			continue
		var line: DialogueLine = await interaction.next_dialogue_line()
		check("Dialogue Manager returns an authored opening line for " + character_id, line != null)
		if line != null:
			opening_lines.append(line.text)
			check("conversation offers player choices for " + character_id, line.responses.size() >= 3)
	var distinct_openings: Dictionary = {}
	for opening in opening_lines:
		distinct_openings[opening] = true
	check("offline character openings are distinguishable", opening_lines.size() == 12 and distinct_openings.size() == 12)
	var late_li := InteractionScript.new()
	check("Li can be prepared at the CH0069 courtyard sighting", late_li.prepare_interaction(&"frm_char_li_feiyu", 69) == OK)
	var late_li_opening: DialogueLine = await late_li.next_dialogue_line()
	check("Li's CH0069 opening matches the physician call rather than the earlier pill scene", late_li_opening != null and late_li_opening.text.contains("诊治"))
	var early_mo := InteractionScript.new()
	check("Mo can be prepared at his earlier source appearance", early_mo.prepare_interaction(&"frm_char_mo_dafu", 5) == OK)
	var early_mo_confession: DialogueLine = await early_mo.next_dialogue_line("mo_confession")
	check("Mo's CH0030 confession target does not reveal age at CH0005", early_mo_confession != null and not early_mo_confession.text.contains("三十七"))
	var returned_mo := InteractionScript.new()
	check("Mo can be prepared after his four-year absence", returned_mo.prepare_interaction(&"frm_char_mo_dafu", 30) == OK)
	var mo_confession: DialogueLine = await returned_mo.next_dialogue_line("mo_confession")
	check("Mo's CH0030 confession target includes his self-reported age without transfer knowledge", mo_confession != null and mo_confession.text.contains("三十七") and not mo_confession.text.contains("夺取你的身体"))
	var ui_interaction = InteractionScript.new()
	check("UI interaction context prepares", ui_interaction.prepare_interaction(&"frm_char_han_li", 10) == OK)
	var balloon := ui_interaction.start_dialogue(&"frm_char_han_li", 10)
	await process_frame
	check("installed Dialogue Manager opens its existing balloon with lane context", balloon != null and balloon.is_inside_tree())
	if balloon != null:
		balloon.queue_free()
		await process_frame


func _check_explore_persistence_and_authority_separation() -> void:
	_clear_test_save()
	SaveFileManager.test_save_file_path = SAVE_PATH
	var manager := _data_manager()
	manager.call("reset_file_data")
	var save_file: SaveFileManager = manager.call("get_file_data")
	save_file.game_data = DataGame.new()
	save_file.game_data.quest_state = {"frm.story.fixed_test_canon": "admission-result"}
	save_file.game_data.npc_personal_state = {"unrelated_character": {"keep": "unchanged"}}
	save_file.nps_activations = {"fixed_event_receipt": "already-recorded"}
	var original_quest := save_file.game_data.quest_state.duplicate(true)
	var original_activations := save_file.nps_activations.duplicate(true)
	var original_player_count := save_file.player_data.size()
	var interaction = InteractionScript.new()
	check("Han opens at a source-valid cutoff", interaction.prepare_interaction(&"frm_char_han_li", 1) == OK)
	check("Explore starts private and empty", interaction.explore_state_snapshot().get("topics_seen", []).is_empty())
	var first_line: DialogueLine = await interaction.next_dialogue_line()
	var family_response: Variant = null
	if first_line != null:
		for response in first_line.responses:
			if response.text.contains("family"):
				family_response = response
				break
	check("Han's offline dialogue has a family topic", family_response != null)
	if family_response != null:
		var family_line: DialogueLine = await interaction.next_dialogue_line(family_response.next_id)
		check("selected response produces a character-authored answer", family_line != null and family_line.text.contains("family"))
		var repeat_menu: DialogueLine = await interaction.next_dialogue_line()
		var repeat_response: Variant = null
		if repeat_menu != null:
			for response in repeat_menu.responses:
				if response.text.contains("family"):
					repeat_response = response
					break
		var repeat_line: DialogueLine = await interaction.next_dialogue_line(repeat_response.next_id) if repeat_response != null else null
		check("repeat interaction reflects this character's private Explore memory", repeat_line != null and repeat_line.text.contains("not forgotten"))
	check("selected topic is written to private Explore state", interaction.has_explored("family"))
	var han_explore := interaction.explore_state_snapshot()
	check("repeat interaction count remains private to Explore", han_explore.get("interaction_count", 0) == 2)
	check("Explore state stores a private memory token and no freeform canon", han_explore.get("private_memories", []).has("frm_char_han_li.family") and not han_explore.has("canon"))
	var current_save: SaveFileManager = manager.call("get_file_data")
	check("Explore interactions do not modify fixed quest canon", current_save.game_data.quest_state == original_quest)
	check("Explore interactions do not modify NPS receipts", current_save.nps_activations == original_activations)
	check("Explore interactions do not modify player/economy data", current_save.player_data.size() == original_player_count)
	check("unrelated character memory is preserved", current_save.game_data.npc_personal_state.get("unrelated_character", {}).get("keep", "") == "unchanged")
	var other_character = InteractionScript.new()
	check("Zhang Tie opens only at his source-supported chapter", other_character.prepare_interaction(&"frm_char_zhang_tie", 5) == OK)
	check("Explore state is isolated per character", other_character.explore_state_snapshot().get("topics_seen", []).is_empty())
	check("unapproved Explore topic is rejected", not other_character.record_explore("rewards") and other_character.last_error == ERR_INVALID_PARAMETER)
	check("data persisted through the existing save API", SaveFileManager.save_file_exists())
	var reloaded := SaveFileManager.load_save_file() as SaveFileManager
	check("saved Explore topic survives save reload", reloaded != null and reloaded.game_data.npc_personal_state.get("frm_char_han_li", {}).get("frm_character_explore", {}).get("topics_seen", []).has("family"))
	check("save reload keeps fixed quest state", reloaded != null and reloaded.game_data.quest_state == original_quest)
	var future_memory = InteractionScript.new()
	check("future-topic memory is recorded at its source chapter", future_memory.prepare_interaction(&"frm_char_han_li", 21) == OK and future_memory.record_explore("li_meeting"))
	var earlier_replay = InteractionScript.new()
	check("future Explore memory and Li knowledge stay hidden on an earlier replay", earlier_replay.prepare_interaction(&"frm_char_han_li", 20) == OK and not earlier_replay.has_explored("li_meeting") and not earlier_replay.can_answer("han.li_feiyu_promise"))
	var meeting_replay = InteractionScript.new()
	check("the same Explore memory and fact appear at the source chapter", meeting_replay.prepare_interaction(&"frm_char_han_li", 21) == OK and meeting_replay.has_explored("li_meeting") and meeting_replay.can_answer("han.li_feiyu_promise"))


func _check_malformed_explore_state_fails_closed() -> void:
	var manager := _data_manager()
	var save_file: SaveFileManager = manager.call("get_file_data")
	var interaction = InteractionScript.new()
	check("malformed-state fixture opens Han at a valid chapter", interaction.prepare_interaction(&"frm_char_han_li", 1) == OK)
	var invalid_fixtures: Array[Dictionary] = [
		{"label": "character entry", "state": {"frm_char_han_li": "corrupt"}},
		{"label": "Explore object", "state": {"frm_char_han_li": {"frm_character_explore": "corrupt"}}},
		{"label": "topics list", "state": {"frm_char_han_li": {"frm_character_explore": {"schema_version": 1, "topics_seen": "corrupt", "private_memories": [], "topic_first_seen_at": {}}}}},
		{"label": "memory list", "state": {"frm_char_han_li": {"frm_character_explore": {"schema_version": 1, "topics_seen": [], "private_memories": 7, "topic_first_seen_at": {}}}}},
		{"label": "first-seen map", "state": {"frm_char_han_li": {"frm_character_explore": {"schema_version": 1, "topics_seen": [], "private_memories": [], "topic_first_seen_at": "corrupt"}}}},
		{"label": "interaction count", "state": {"frm_char_han_li": {"frm_character_explore": {"schema_version": 1, "interaction_count": "corrupt", "topics_seen": [], "private_memories": [], "topic_first_seen_at": {}}}}},
		{"label": "negative interaction count", "state": {"frm_char_han_li": {"frm_character_explore": {"schema_version": 1, "interaction_count": -1, "topics_seen": [], "private_memories": [], "topic_first_seen_at": {}}}}},
		{"label": "maximum interaction count", "state": {"frm_char_han_li": {"frm_character_explore": {"schema_version": 1, "interaction_count": InteractionScript.MAX_INTERACTION_COUNT, "topics_seen": [], "private_memories": [], "topic_first_seen_at": {}}}}},
	]
	for fixture: Dictionary in invalid_fixtures:
		save_file.game_data.npc_personal_state = fixture["state"].duplicate(true)
		var original_state: Dictionary = save_file.game_data.npc_personal_state.duplicate(true)
		var accepted := interaction.record_explore("family")
		check("malformed %s fails with ERR_INVALID_DATA without mutation" % str(fixture["label"]),
			not accepted and interaction.last_error == ERR_INVALID_DATA
			and save_file.game_data.npc_personal_state == original_state)


func _clear_test_save() -> void:
	var absolute_path := ProjectSettings.globalize_path(SAVE_PATH)
	var pending_path := ProjectSettings.globalize_path("user://frm_character_lane_test.pending.tres")
	if FileAccess.file_exists(absolute_path):
		DirAccess.remove_absolute(absolute_path)
	if FileAccess.file_exists(pending_path):
		DirAccess.remove_absolute(pending_path)
	SaveFileManager.test_save_file_path = ""


func _data_manager() -> Node:
	return root.get_node_or_null("DataManager")


func _load_profile(character_id: StringName) -> FRMCharacterProfile:
	var catalog = InteractionScript.new()
	return catalog.load_profile(character_id)


func _character_ids() -> PackedStringArray:
	var catalog = InteractionScript.new()
	return catalog.character_ids()
