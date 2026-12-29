extends Node
## Verifies Mo's Host-gated formula dialogue and authored valley activity feedback.

const VALLEY_SCENE := "res://scenes/levels/frm_shenshou_valley.tscn"
const InteractionScript = preload("res://scripts/characters/frm_character_interaction.gd")

var passed := 0
var failures: Array[String] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")


func _run() -> void:
	for _frame in range(3):
		await get_tree().process_frame
	SaveFileManager.test_save_file_path = "user://frm-character-activity-reaction-test.tres"
	var save_path := SaveFileManager.get_save_file_path()
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	DataManager.reset_file_data()
	DataManager.get_file_data().game_data = DataGame.new()

	var packed := load(VALLEY_SCENE) as PackedScene
	var level := packed.instantiate() as FRMWorldLevel if packed != null else null
	if level == null:
		check("Shen Shou Valley test scene loads", false)
		_finish()
		return
	get_tree().root.add_child(level)
	for _frame in range(5):
		await get_tree().process_frame
	await level.init_scene()
	for _frame in range(3):
		await get_tree().process_frame
	var player: PlayerEntity = Globals.get_player(1)
	check("valley scene creates the playable CH0006 context", player != null and level.map_id == "frm_map_shenshou_valley")
	if player == null:
		_finish()
		return

	level.campaign.set_chapter("frm_seven_mystic_gate")
	level.campaign.set_flag("frm_zhang_tie_meal")
	level.campaign.set_flag("frm_mo_medicine_instruction")
	var herb_target: Dictionary = level._target_by_id("herbs")
	player.global_position = level.to_global(herb_target.position)
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	check("herb gathering remains the real prerequisite action", level.interact_target("herbs") and level.campaign.has_flag("frm_gathered_herbs"))
	var zhang_before_herb_study := _new_zhang_dialogue(level, &"dummy_practice")
	var zhang_before_herb_report: Dictionary = await _read_zhang_herb_report(zhang_before_herb_study, level)
	var zhang_pre_herb_reply: DialogueLine = zhang_before_herb_report.get("reply") as DialogueLine
	check("before Mo's herb lesson, Zhang's reply stays neutral about the unfinished work",
		not level.campaign.has_flag("frm_medicine_studied")
		and zhang_pre_herb_reply != null
		and zhang_pre_herb_reply.text.contains("先把墨大夫交代的差事做好")
		and not zhang_pre_herb_reply.text.contains("辨药是墨大夫安排"))
	var study_target: Dictionary = level._target_by_id("medicine_study")
	player.global_position = level.to_global(study_target.position)
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	var studied := level.interact_target("medicine_study")
	await get_tree().process_frame
	var mo_actor := level._npc_presence_actor
	check("successful herb delivery presents Mo's authored reaction at his CH0006 study anchor",
		studied
		and level.campaign.has_flag("frm_medicine_studied")
		and mo_actor != null
		and mo_actor.is_present()
		and mo_actor.character_id == &"frm_char_mo_dafu"
		and mo_actor.location_id == &"medicine_study"
		and mo_actor.get_node("ReactionBubble").visible
		and mo_actor.get_node("ReactionBubble/ReactionText").text.contains("辨认方法"))
	var zhang_after_herb_study := _new_zhang_dialogue(level, &"dummy_practice")
	var zhang_first_herb_report: Dictionary = await _read_zhang_herb_report(zhang_after_herb_study, level)
	var zhang_first_herb_reply: DialogueLine = zhang_first_herb_report.get("reply") as DialogueLine
	check("after herb study, Zhang gives a distinct hands-on-practice response",
		level.campaign.has_flag("frm_medicine_studied")
		and _find_response(zhang_first_herb_report.get("opening") as DialogueLine, "说起墨大夫安排的功课") != null
		and zhang_first_herb_reply != null
		and zhang_first_herb_reply.text.contains("草人和站桩练扎实"))
	var zhang_repeat_herb_report: Dictionary = await _read_zhang_herb_report(zhang_after_herb_study, level)
	var zhang_repeat_herb_reply: DialogueLine = zhang_repeat_herb_report.get("reply") as DialogueLine
	check("Zhang's repeat herb-study response keeps his practical focus",
		zhang_repeat_herb_reply != null
		and zhang_repeat_herb_reply.text.contains("各自把眼前的事做好"))

	var dummy_target: Dictionary = level._target_by_id("dummy_practice")
	player.global_position = level.to_global(dummy_target.position)
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	var pre_practice_zhang := _new_zhang_dialogue(level, &"dummy_practice")
	var pre_practice_reply: DialogueLine = await _read_zhang_training_drive(pre_practice_zhang, level)
	check("before the Host completion flag, Zhang still offers the reachable straw-practice choice",
		not level.campaign.has_flag("frm_basic_dummy_practice")
		and pre_practice_reply != null
		and _find_response(pre_practice_reply, "忙完差事后跟他一道练") != null)
	var mo_before_practice_report := _new_mo_dialogue(&"medicine_study")
	var mo_before_report_result: Dictionary = await _read_mo_practice_report(mo_before_practice_report, level)
	var mo_before_report_reply: DialogueLine = mo_before_report_result.get("reply") as DialogueLine
	check("before practice, Mo keeps the completion report bounded and does not claim it happened",
		not level.campaign.has_flag("frm_basic_dummy_practice")
		and _find_response(mo_before_report_result.get("opening") as DialogueLine, "告诉他草人基础练习已经完成") != null
		and mo_before_report_reply != null
		and mo_before_report_reply.text.contains("草人基础练习还没完成"))
	check("dummy practice unlock still follows herb delivery", level.interact_target("dummy_practice") and level.dummy_health != null and level.dummy_health.hp == 3)
	if level.dummy_health != null:
		level.dummy_health.change_hp(-level.dummy_health.hp, "focused reaction test")
		await get_tree().process_frame
		var zhang_actor := level._npc_presence_actor
		check("dummy completion presents Zhang's CH0006 non-combat reaction",
			level.campaign.has_flag("frm_basic_dummy_practice")
			and zhang_actor != null
			and zhang_actor.is_present()
			and zhang_actor.character_id == &"frm_char_zhang_tie"
			and zhang_actor.location_id == &"dummy_practice"
			and zhang_actor.get_node("ReactionBubble").visible
			and zhang_actor.get_node("ReactionBubble/ReactionText").text.contains("不是真正交手"))
		var completed_zhang := _new_zhang_dialogue(level, &"dummy_practice")
		var completed_training_reply: DialogueLine = await _read_zhang_training_drive(completed_zhang, level)
		check("after practice, Zhang acknowledges the completed action without inviting it again",
			completed_training_reply != null
			and completed_training_reply.text.contains("动作稳些了")
			and completed_training_reply.text.contains("不是真正交手")
			and _find_response(completed_training_reply, "忙完差事后跟他一道练") == null)
		var repeat_training_reply: DialogueLine = await _read_zhang_training_drive(completed_zhang, level)
		check("Zhang's repeat reply keeps the completed-state boundary and practice feedback",
			repeat_training_reply != null
			and repeat_training_reply.text.contains("你已经练过了")
			and repeat_training_reply.text.contains("把动作和站桩练稳")
			and _find_response(repeat_training_reply, "忙完差事后跟他一道练") == null)
		var zhang_before_formula := await _read_zhang_formula_report(zhang_actor.interaction_session, level) if zhang_actor != null else {}
		var zhang_before_formula_reply: DialogueLine = zhang_before_formula.get("reply") as DialogueLine
		check("before Mo starts the formula lesson, Zhang does not say it has begun",
			not level.campaign.has_flag("frm_formula_instruction")
			and zhang_before_formula_reply != null
			and zhang_before_formula_reply.text.contains("墨大夫还没开始教口诀"))
		var mo_after_practice_report := _new_mo_dialogue(&"formula_instruction")
		var mo_first_report_result: Dictionary = await _read_mo_practice_report(mo_after_practice_report, level)
		var mo_first_report_reply: DialogueLine = mo_first_report_result.get("reply") as DialogueLine
		check("after practice, the player can report completion to Mo and receive a bounded reply",
			level.campaign.has_flag("frm_basic_dummy_practice")
			and _find_response(mo_first_report_result.get("opening") as DialogueLine, "告诉他草人基础练习已经完成") != null
			and mo_first_report_reply != null
			and mo_first_report_reply.text.contains("不是真正交手")
			and mo_first_report_reply.text.contains("把动作练稳")
			and mo_first_report_reply.text.contains("我不亲自教你们武艺"))
		var mo_repeat_report_result: Dictionary = await _read_mo_practice_report(mo_after_practice_report, level)
		var mo_repeat_report_reply: DialogueLine = mo_repeat_report_result.get("reply") as DialogueLine
		check("Mo's repeated report response keeps the non-combat practice boundary",
			mo_repeat_report_reply != null
			and mo_repeat_report_reply.text.contains("草人只是基础功课")
			and mo_repeat_report_reply.text.contains("不是真正交手")
			and mo_repeat_report_reply.text.contains("其他基础功课仍按师傅安排"))
		var zhang_opening: DialogueLine = await zhang_actor.interaction_session.next_dialogue_line() if zhang_actor != null and zhang_actor.interaction_session != null else null
		var practice_choice: Variant = _find_response(zhang_opening, "接下来还想怎么练")
		check("Zhang's CH0006 practice choice still parses at the dummy anchor",
			zhang_actor != null
			and zhang_actor.source_chapter_number == 6
			and practice_choice != null
			and not practice_choice.text.contains("=>"))

	var instruction_target: Dictionary = level._target_by_id("formula_instruction")
	player.global_position = level.to_global(instruction_target.position)
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	level._sync_npc_presence()
	var pre_instruction_actor := level._npc_presence_actor
	check("Mo is present at the formula-instruction anchor before E sets the lesson flag",
		not level.campaign.has_flag("frm_formula_instruction")
		and pre_instruction_actor != null
		and pre_instruction_actor.is_present()
		and pre_instruction_actor.location_id == "formula_instruction")
	var pre_instruction_reply: DialogueLine = await _ask_mo_formula(pre_instruction_actor, level) if pre_instruction_actor != null else null
	check("before E, Mo does not say the CH0006 formula lesson has already begun",
		pre_instruction_reply != null
		and pre_instruction_reply.text.contains("还没有开始教")
		and not pre_instruction_reply.text.contains("已经开始教"))
	check("Mo teaches the unnamed formula only after the completed straw practice",
		level.interact_target("formula_instruction")
		and level.campaign.has_flag("frm_formula_instruction"))
	var post_instruction_actor := level._npc_presence_actor
	var post_instruction_reply: DialogueLine = await _ask_mo_formula(post_instruction_actor, level) if post_instruction_actor != null else null
	check("after E, Mo acknowledges the lesson at the formula-instruction anchor",
		post_instruction_actor != null
		and post_instruction_actor.is_present()
		and post_instruction_actor.location_id == "formula_instruction"
		and post_instruction_reply != null
		and post_instruction_reply.text.contains("教过的那套口诀")
		and post_instruction_reply.text.contains("没有名字和来历"))
	var fresh_mo_session: FRMCharacterInteraction = InteractionScript.new()
	fresh_mo_session.ephemeral_only = true
	fresh_mo_session.context_map_id = &"frm_map_shenshou_valley"
	fresh_mo_session.context_location_id = &"formula_instruction"
	var fresh_post_instruction_reply: DialogueLine = await _read_mo_formula(fresh_mo_session, &"frm_char_mo_dafu", 6, level)
	check("a first CH0006 question after E acknowledges Mo has begun teaching",
		fresh_post_instruction_reply != null
		and fresh_post_instruction_reply.text.contains("已开始教你这套无名口诀")
		and not fresh_post_instruction_reply.text.contains("一个月前"))
	player.global_position = level.to_global(dummy_target.position)
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	level._sync_npc_presence()
	var zhang_formula_actor := level._npc_presence_actor
	var zhang_first_formula_report: Dictionary = await _read_zhang_formula_report(zhang_formula_actor.interaction_session, level) if zhang_formula_actor != null else {}
	var zhang_first_formula_reply: DialogueLine = zhang_first_formula_report.get("reply") as DialogueLine
	check("after E, Zhang receives the player's formula report at his existing Valley anchor",
		level.campaign.has_flag("frm_formula_instruction")
		and zhang_formula_actor != null
		and zhang_formula_actor.is_present()
		and zhang_formula_actor.character_id == &"frm_char_zhang_tie"
		and zhang_formula_actor.location_id == "dummy_practice"
		and _find_response(zhang_first_formula_report.get("opening") as DialogueLine, "说起墨大夫教的口诀") != null
		and zhang_first_formula_reply != null
		and zhang_first_formula_reply.text.contains("墨大夫已经开始教你口诀")
		and zhang_first_formula_reply.text.contains("草人和站桩功课练扎实"))
	var zhang_repeat_formula_report: Dictionary = await _read_zhang_formula_report(zhang_formula_actor.interaction_session, level) if zhang_formula_actor != null else {}
	var zhang_repeat_formula_reply: DialogueLine = zhang_repeat_formula_report.get("reply") as DialogueLine
	check("Zhang's repeat formula response remains practical and avoids claiming knowledge of the lesson",
		zhang_repeat_formula_reply != null
		and zhang_repeat_formula_reply.text.contains("照他的安排练")
		and zhang_repeat_formula_reply.text.contains("各练各的功课"))
	player.global_position = level.to_global(study_target.position)
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	level._sync_npc_presence()
	var after_instruction_study_actor := level._npc_presence_actor
	var after_instruction_study_reply: DialogueLine = await _ask_mo_formula(after_instruction_study_actor, level) if after_instruction_study_actor != null else null
	check("after E, returning to Mo's study anchor no longer gives the pre-lesson wait response",
		after_instruction_study_actor != null
		and after_instruction_study_actor.location_id == "medicine_study"
		and after_instruction_study_reply != null
		and after_instruction_study_reply.text.contains("教过的那套口诀")
		and not after_instruction_study_reply.text.contains("等我安排"))
	player.global_position = level.to_global(instruction_target.position)
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	var session_target: Dictionary = level._target_by_id("formula_session")
	var formula_trial := level._formula_practice_trial
	var practice_completed := formula_trial != null
	for _session in range(4):
		if not practice_completed:
			break
		player.global_position = level.to_global(session_target.position)
		player.velocity = Vector2.ZERO
		await get_tree().physics_frame
		practice_completed = level.interact_target("formula_session") and formula_trial.is_active()
		if not practice_completed:
			break
		formula_trial._begin_attempt(&"steady")
		for _beat in range(formula_trial.get_required_beats()):
			formula_trial._beat_elapsed = formula_trial.current_target_seconds
			formula_trial._register_tap()
		practice_completed = formula_trial.phase == G08FormulaPracticeTrial.Phase.RECORDED
		formula_trial._close_recorded_session()
	check("four operated formula-practice intervals unlock the single exam", practice_completed and level.campaign.formula_sessions == 4)
	var exam_target: Dictionary = level._target_by_id("formula_exam")
	player.global_position = level.to_global(exam_target.position)
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	level._sync_npc_presence()
	var pre_exam_actor := level._npc_presence_actor
	check("Mo's CH0008 exam presence stays hidden before the result is set",
		pre_exam_actor == null
		or not pre_exam_actor.is_present()
		or pre_exam_actor.location_id != "formula_exam")
	var exam_passed := level.interact_target("formula_exam")
	await get_tree().process_frame
	var exam_actor := level._npc_presence_actor
	check("unique exam completion presents Mo's CH0008 formal-disciple reaction",
		exam_passed
		and level.campaign.has_flag("frm_formula_exam_passed")
		and level.campaign.has_flag("frm_formal_disciple")
		and exam_actor != null
		and exam_actor.is_present()
		and exam_actor.character_id == &"frm_char_mo_dafu"
		and exam_actor.location_id == &"formula_exam"
		and exam_actor.source_chapter_number == 8
		and exam_actor.get_node("ReactionBubble").visible
		and exam_actor.get_node("ReactionBubble/ReactionText").text.contains("一点反应")
		and exam_actor.get_node("ReactionBubble/ReactionText").text.contains("正式弟子"))
	var exam_xp_after_success: int = DataManager.get_player_data(1).experience
	var duplicate_exam := level.interact_target("formula_exam")
	check("repeating the unique exam neither awards XP again nor retriggers the reaction",
		not duplicate_exam
		and DataManager.get_player_data(1).experience == exam_xp_after_success
		and exam_actor != null
		and exam_actor._world_reaction_text.contains("一点反应"))
	var post_exam_mo_report := await _read_mo_practice_report(_new_mo_dialogue(&"formula_exam"), level, 8)
	var post_exam_mo_reply: DialogueLine = post_exam_mo_report.get("reply") as DialogueLine
	check("Mo remembers completed dummy practice after the CH0008 exam",
		post_exam_mo_reply != null
		and post_exam_mo_reply.text.contains("草人是基础练习")
		and not post_exam_mo_reply.text.contains("还没完成"))
	var post_exam_mo_formula_session := _new_mo_dialogue(&"formula_exam")
	var post_exam_mo_formula := await _read_mo_formula(post_exam_mo_formula_session, &"frm_char_mo_dafu", 8, level)
	check("after the CH0008 exam, Mo ties the unnamed formula to the player's result",
		level.campaign.has_flag("frm_formula_instruction")
		and level.campaign.has_flag("frm_formula_exam_passed")
		and post_exam_mo_formula != null
		and post_exam_mo_formula.text.contains("一点反应")
		and post_exam_mo_formula.text.contains("正式弟子")
		and not post_exam_mo_formula.text.contains("还没开始教"))
	var post_exam_mo_formula_repeat := await _read_mo_formula(post_exam_mo_formula_session, &"frm_char_mo_dafu", 8, level)
	check("Mo's repeated CH0008 formula answer keeps the exam result in view",
		post_exam_mo_formula_repeat != null
		and post_exam_mo_formula_repeat.text.contains("考校的结果已定")
		and post_exam_mo_formula_repeat.text.contains("正式弟子")
		and not post_exam_mo_formula_repeat.text.contains("还没开始教"))
	var post_exam_zhang_practice: DialogueLine = await _read_zhang_training_drive(_new_zhang_dialogue(level, &"dummy_practice"), level, 8)
	check("Zhang remembers completed dummy practice after the CH0008 exam",
		post_exam_zhang_practice != null
		and post_exam_zhang_practice.text.contains("草人只是基础练习")
		and not post_exam_zhang_practice.text.contains("先去草人那边练"))
	var post_exam_zhang_herb := await _read_zhang_herb_report(_new_zhang_dialogue(level, &"dummy_practice"), level, 8)
	var post_exam_zhang_herb_reply: DialogueLine = post_exam_zhang_herb.get("reply") as DialogueLine
	check("Zhang remembers completed herb study after the CH0008 exam",
		post_exam_zhang_herb_reply != null
		and post_exam_zhang_herb_reply.text.contains("药草已经认过了"))
	var post_exam_zhang_formula := await _read_zhang_formula_report(_new_zhang_dialogue(level, &"dummy_practice"), level, 8)
	var post_exam_zhang_formula_reply: DialogueLine = post_exam_zhang_formula.get("reply") as DialogueLine
	check("Zhang remembers formula instruction after the CH0008 exam",
		post_exam_zhang_formula_reply != null
		and post_exam_zhang_formula_reply.text.contains("墨大夫已经开始教你口诀"))
	var first_layer_target: Dictionary = level._target_by_id("first_layer")
	player.global_position = level.to_global(first_layer_target.position)
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	var first_layer_passed := level.interact_target("first_layer")
	check("the CH0009 first-layer result still comes from the Host activity",
		first_layer_passed
		and level.campaign.has_flag("frm_first_layer_passed"))
	var post_first_layer_mo_session := _new_mo_dialogue(&"first_layer")
	var post_first_layer_mo_formula := await _read_mo_formula(post_first_layer_mo_session, &"frm_char_mo_dafu", 9, level)
	check("after the CH0009 first-layer result, Mo recognizes the new cultivation progress",
		post_first_layer_mo_formula != null
		and post_first_layer_mo_formula.text.contains("口诀第一层")
		and post_first_layer_mo_formula.text.contains("日积月累")
		and not post_first_layer_mo_formula.text.contains("考校时"))
	var post_first_layer_mo_formula_repeat := await _read_mo_formula(post_first_layer_mo_session, &"frm_char_mo_dafu", 9, level)
	check("Mo's repeated formula answer keeps the CH0009 progress in view",
		post_first_layer_mo_formula_repeat != null
		and post_first_layer_mo_formula_repeat.text.contains("第一层")
		and post_first_layer_mo_formula_repeat.text.contains("勿急于求成")
		and post_first_layer_mo_formula_repeat.text.contains("来历"))

	level.queue_free()
	await get_tree().process_frame
	_finish()


func check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("FRM_CHARACTER_REACTION_PASS ", label)
	else:
		failures.append(label)
		push_error("FRM_CHARACTER_REACTION_FAIL " + label)


func _find_response(line: DialogueLine, text_fragment: String) -> Variant:
	if line == null:
		return null
	for response in line.responses:
		if response.text.contains(text_fragment):
			return response
	return null


func _ask_mo_formula(actor: FRMNPCPresenceActor, level: FRMWorldLevel) -> DialogueLine:
	if actor == null or actor.interaction_session == null:
		return null
	return await _read_mo_formula(actor.interaction_session, actor.character_id, actor.source_chapter_number, level)


func _read_mo_formula(
	session: FRMCharacterInteraction,
	character_id: StringName,
	chapter_number: int,
	level: FRMWorldLevel
) -> DialogueLine:
	var dialogue_manager: Node = get_tree().root.get_node("DialogueManager")
	var previous_get_current_scene: Callable = dialogue_manager.get_current_scene
	dialogue_manager.get_current_scene = func() -> Node: return level
	var prepared := session.prepare_interaction(character_id, chapter_number) == OK
	var opening: DialogueLine = await session.next_dialogue_line() if prepared else null
	var response: Variant = _find_response(opening, "无名口诀")
	var reply: DialogueLine = await session.next_dialogue_line(response.next_id) if response != null else null
	dialogue_manager.get_current_scene = previous_get_current_scene
	return reply


func _new_zhang_dialogue(level: FRMWorldLevel, location_id: StringName) -> FRMCharacterInteraction:
	var session: FRMCharacterInteraction = InteractionScript.new()
	session.ephemeral_only = true
	session.context_map_id = &"frm_map_shenshou_valley"
	session.context_location_id = location_id
	return session


func _new_mo_dialogue(location_id: StringName) -> FRMCharacterInteraction:
	var session: FRMCharacterInteraction = InteractionScript.new()
	session.ephemeral_only = true
	session.context_map_id = &"frm_map_shenshou_valley"
	session.context_location_id = location_id
	return session


func _read_zhang_training_drive(session: FRMCharacterInteraction, level: FRMWorldLevel, chapter_number: int = 6) -> DialogueLine:
	var dialogue_manager: Node = get_tree().root.get_node("DialogueManager")
	var previous_get_current_scene: Callable = dialogue_manager.get_current_scene
	dialogue_manager.get_current_scene = func() -> Node: return level
	var prepared := session.prepare_interaction(&"frm_char_zhang_tie", chapter_number) == OK
	var opening: DialogueLine = await session.next_dialogue_line() if prepared else null
	var response: Variant = _find_response(opening, "接下来还想怎么练")
	var reply: DialogueLine = await session.next_dialogue_line(response.next_id) if response != null else null
	dialogue_manager.get_current_scene = previous_get_current_scene
	return reply


func _read_zhang_herb_report(session: FRMCharacterInteraction, level: FRMWorldLevel, chapter_number: int = 6) -> Dictionary:
	var dialogue_manager: Node = get_tree().root.get_node("DialogueManager")
	var previous_get_current_scene: Callable = dialogue_manager.get_current_scene
	dialogue_manager.get_current_scene = func() -> Node: return level
	var prepared := session.prepare_interaction(&"frm_char_zhang_tie", chapter_number) == OK
	var opening: DialogueLine = await session.next_dialogue_line() if prepared else null
	var report_response: Variant = _find_response(opening, "说起墨大夫安排的功课")
	var reply: DialogueLine = await session.next_dialogue_line(report_response.next_id) if report_response != null else null
	dialogue_manager.get_current_scene = previous_get_current_scene
	return {"opening": opening, "reply": reply}


func _read_zhang_formula_report(session: FRMCharacterInteraction, level: FRMWorldLevel, chapter_number: int = 6) -> Dictionary:
	var dialogue_manager: Node = get_tree().root.get_node("DialogueManager")
	var previous_get_current_scene: Callable = dialogue_manager.get_current_scene
	dialogue_manager.get_current_scene = func() -> Node: return level
	var prepared := session != null and session.prepare_interaction(&"frm_char_zhang_tie", chapter_number) == OK
	var opening: DialogueLine = await session.next_dialogue_line() if prepared else null
	var report_response: Variant = _find_response(opening, "说起墨大夫教的口诀")
	var reply: DialogueLine = await session.next_dialogue_line(report_response.next_id) if report_response != null else null
	dialogue_manager.get_current_scene = previous_get_current_scene
	return {"opening": opening, "reply": reply}


func _read_mo_practice_report(session: FRMCharacterInteraction, level: FRMWorldLevel, chapter_number: int = 6) -> Dictionary:
	var dialogue_manager: Node = get_tree().root.get_node("DialogueManager")
	var previous_get_current_scene: Callable = dialogue_manager.get_current_scene
	dialogue_manager.get_current_scene = func() -> Node: return level
	var prepared := session.prepare_interaction(&"frm_char_mo_dafu", chapter_number) == OK
	var opening: DialogueLine = await session.next_dialogue_line() if prepared else null
	var report_response: Variant = _find_response(opening, "告诉他草人基础练习已经完成")
	var reply: DialogueLine = await session.next_dialogue_line(report_response.next_id) if report_response != null else null
	dialogue_manager.get_current_scene = previous_get_current_scene
	return {"opening": opening, "reply": reply}


func _finish() -> void:
	print("FRM_CHARACTER_REACTION_RESULT passed=", passed, " failed=", failures.size())
	get_tree().quit(0 if failures.is_empty() else 1)
