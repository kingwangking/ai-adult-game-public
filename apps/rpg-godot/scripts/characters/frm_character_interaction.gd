extends RefCounted
class_name FRMCharacterInteraction

## Offline, authored interaction adapter for lane C. It reads/writes only the
## existing DataGame.npc_personal_state field; it never owns Canon or rewards.

signal private_topic_record_requested(request: FRMCharacterPrivateTopicRequest)

const PROFILE_PATHS := {
	&"frm_char_han_li": "res://content/characters/frm_han_li.tres",
	&"frm_char_zhang_tie": "res://content/characters/frm_zhang_tie.tres",
	&"frm_char_han_third_uncle": "res://content/characters/frm_han_third_uncle.tres",
	&"frm_char_mo_dafu": "res://content/characters/frm_mo_dafu.tres",
	&"frm_char_li_feiyu": "res://content/characters/frm_li_feiyu.tres",
	&"frm_char_yu_zitong": "res://content/characters/frm_yu_zitong.tres",
	&"frm_char_wu_yan": "res://content/characters/frm_wu_yan.tres",
	&"frm_char_wang_hufa": "res://content/characters/frm_wang_hufa.tres",
	&"frm_char_yue_tangzhu": "res://content/characters/frm_yue_tangzhu.tres",
	&"frm_char_zhang_jun": "res://content/characters/frm_zhang_jun.tres",
	&"frm_char_wu_mingrui": "res://content/characters/frm_wu_mingrui.tres",
	&"frm_char_jin_dongbao": "res://content/characters/frm_jin_dongbao.tres",
}

const EXPLORE_KEY := "frm_character_explore"
const EXPLORE_SCHEMA_VERSION := 1
const MAX_INTERACTION_COUNT := 9223372036854775807
const FIRST_SOURCE_CHAPTER := 1
const LI_SPY_REPORT_CHAPTER := 41
const ZHANG_PEAK_TRAINING_CHAPTER := 10
const ZHANG_STARTER_PRACTICE_CHAPTER := 6
const STARTER_PRACTICE_RECORD_NODE_NAME := "G08OptionalPracticeEncounter"
const STARTER_PRACTICE_RECORD_ID := "g08_optional_practice:starter"
const STARTER_PRACTICE_RECORD_SCHEMA_VERSION := 1
const MAX_SAVED_BEST_CLEAR_SECONDS := 86400.0
const MAX_SAVED_BEST_CLEAR_DAMAGE := 1000000

var current_profile: FRMCharacterProfile
var current_chapter: int = FIRST_SOURCE_CHAPTER
var persist_immediately: bool = true
## Situated scene instances keep response history here until an Integrator owns
## a save-state contract. The existing routed interaction keeps its prior mode.
var ephemeral_only: bool = false
var context_map_id: StringName = &""
var context_location_id: StringName = &""
var last_error: Error = OK
var _ephemeral_explore_state: Dictionary = {}
var _ephemeral_character_id: StringName = &""
var _ephemeral_chapter: int = -1
var _ephemeral_map_id: StringName = &""
var _ephemeral_location_id: StringName = &""


func character_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for key: StringName in PROFILE_PATHS.keys():
		ids.append(String(key))
	return ids


func load_profile(character_id: StringName) -> FRMCharacterProfile:
	var path: String = PROFILE_PATHS.get(character_id, "")
	if path.is_empty():
		return null
	return load(path) as FRMCharacterProfile


func prepare_interaction(character_id: StringName, chapter_number: int) -> Error:
	var same_ephemeral_context := ephemeral_only \
		and current_profile != null \
		and current_profile.character_id == character_id \
		and current_chapter == chapter_number \
		and _ephemeral_character_id == character_id \
		and _ephemeral_chapter == chapter_number \
		and _ephemeral_map_id == context_map_id \
		and _ephemeral_location_id == context_location_id
	current_profile = null
	last_error = OK
	if ephemeral_only and not same_ephemeral_context:
		_ephemeral_explore_state = _empty_explore_state()
	if chapter_number < FIRST_SOURCE_CHAPTER:
		last_error = ERR_INVALID_PARAMETER
		return last_error
	var profile := load_profile(character_id)
	if profile == null:
		last_error = ERR_DOES_NOT_EXIST
		return last_error
	if not profile.is_available_at(chapter_number):
		last_error = ERR_UNAVAILABLE
		return last_error
	if profile.dialogue_path.is_empty() or not ResourceLoader.exists(profile.dialogue_path):
		last_error = ERR_FILE_NOT_FOUND
		return last_error
	current_profile = profile
	current_chapter = chapter_number
	if ephemeral_only:
		_ephemeral_character_id = character_id
		_ephemeral_chapter = chapter_number
		_ephemeral_map_id = context_map_id
		_ephemeral_location_id = context_location_id
	return OK


func start_dialogue(character_id: StringName, chapter_number: int) -> Node:
	if prepare_interaction(character_id, chapter_number) != OK:
		return null
	var dialogue := load(current_profile.dialogue_path) as DialogueResource
	if dialogue == null:
		last_error = ERR_FILE_CORRUPT
		return null
	var manager := _dialogue_manager()
	if manager == null:
		last_error = ERR_UNCONFIGURED
		return null
	return manager.call("show_dialogue_balloon", dialogue, dialogue.first_title, [self]) as Node


func next_dialogue_line(line_id: String = "") -> DialogueLine:
	if current_profile == null:
		last_error = ERR_UNCONFIGURED
		return null
	var dialogue := load(current_profile.dialogue_path) as DialogueResource
	if dialogue == null:
		last_error = ERR_FILE_CORRUPT
		return null
	var manager := _dialogue_manager()
	if manager == null:
		last_error = ERR_UNCONFIGURED
		return null
	var line: Variant = await manager.call("get_next_dialogue_line", dialogue, line_id, [self])
	return line as DialogueLine


func can_answer(fact_id: String) -> bool:
	return current_profile != null and current_profile.has_knowledge(StringName(fact_id), current_chapter)


## Dialogue conditions read the current Host-owned campaign only. A detached
## character preview has no world facts and therefore cannot claim completion.
func host_has_flag(flag_id: String) -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	var level: Node = tree.get_first_node_in_group("frm_world") if tree != null else null
	if level == null:
		return false
	var campaign: Node = level.get_node_or_null("FRMCampaignState")
	return campaign != null and campaign.has_method("has_flag") and bool(campaign.call("has_flag", flag_id))


func host_bottle_nights_observed() -> int:
	var tree := Engine.get_main_loop() as SceneTree
	var level: Node = tree.get_first_node_in_group("frm_world") if tree != null else null
	var campaign: Node = level.get_node_or_null("FRMCampaignState") if level != null else null
	return int(campaign.get("bottle_nights_observed")) if campaign != null else -1


## Only enables Zhang's Peak follow-up after the Host opens the route, records
## Mo's refusal and the witnessed practice at Zhang's actual CH0010 presence.
func host_can_ask_zhang_about_elephant_armor() -> bool:
	return current_profile != null \
		and current_profile.character_id == &"frm_char_zhang_tie" \
		and current_chapter == ZHANG_PEAK_TRAINING_CHAPTER \
		and context_map_id == &"frm_map_red_water_peak" \
		and not current_profile.presence_route_at(context_map_id, context_location_id, current_chapter).is_empty() \
		and can_answer("zhang_tie.elephant_armor") \
		and host_has_flag("frm_first_layer_passed") \
		and host_has_flag("frm_formula_instruction") \
		and host_has_flag("frm_mo_refused_weapon_lessons") \
		and host_has_flag("frm_zhang_tie_observed_bout")


## Zhang can discuss his failed bottle attempt only after the Host commits the
## CH0011 sealed-bottle scene, before the first night observation begins.
func host_can_ask_zhang_about_bottle() -> bool:
	return current_profile != null \
		and current_profile.character_id == &"frm_char_zhang_tie" \
		and current_chapter == 11 \
		and context_map_id == &"frm_map_shenshou_valley" \
		and context_location_id == &"bottle_night" \
		and not current_profile.presence_route_at(context_map_id, context_location_id, current_chapter).is_empty() \
		and host_has_flag("frm_green_bottle_found") \
		and host_has_flag("frm_bottle_sealed_examined") \
		and host_bottle_nights_observed() == 0 \
		and not host_has_flag("frm_bottle_green_drop_seen")


## Li's response is available only after the existing Host report, at the
## CH0041 route point where Han is about to enter the ravine.
func host_can_ask_li_about_spy_report() -> bool:
	return current_profile != null \
		and current_profile.character_id == &"frm_char_li_feiyu" \
		and current_chapter == LI_SPY_REPORT_CHAPTER \
		and context_map_id == &"u3_frm_map_hidden_pool" \
		and context_location_id == &"enter_hidden_ravine" \
		and not current_profile.presence_route_at(context_map_id, context_location_id, current_chapter).is_empty() \
		and host_has_flag("frm_spies_reported_to_li") \
		and not host_has_flag("frm_sixth_layer_reached")


## Reads the Host's saved CH0006 optional sparring summary for Zhang's current
## Valley presence. The practice record is presentation-only, not a Canon fact.
func host_has_zhang_starter_practice_record() -> bool:
	return not _host_zhang_starter_practice_record().is_empty()


func host_zhang_starter_practice_record_summary() -> String:
	var record := _host_zhang_starter_practice_record()
	if record.is_empty():
		return "我还没听说你在练习场的成绩。"
	return "你这次的最佳用时是 %.1f 秒，受伤 %d 点。这只是练习场成绩，不算修为增长、学会招式或主线进度。" % [
		float(record["best_clear_elapsed_seconds"]),
		int(record["best_clear_damage_taken"]),
	]


func _host_zhang_starter_practice_record() -> Dictionary:
	if current_profile == null \
		or current_profile.character_id != &"frm_char_zhang_tie" \
		or current_chapter != ZHANG_STARTER_PRACTICE_CHAPTER \
		or context_map_id != &"frm_map_shenshou_valley" \
		or current_profile.presence_route_at(context_map_id, context_location_id, current_chapter).is_empty() \
		or not host_has_flag("frm_basic_dummy_practice"):
		return {}
	var tree := Engine.get_main_loop() as SceneTree
	var level: Node = tree.get_first_node_in_group("frm_world") if tree != null else null
	if level == null:
		return {}
	var entities := level.get_node_or_null("Entities")
	var manager := _data_manager()
	if entities == null or manager == null or not manager.has_method("get_node_data"):
		return {}
	var record_path := String(entities.get_path()) + "/" + STARTER_PRACTICE_RECORD_NODE_NAME
	var snapshot: Variant = manager.call("get_node_data", record_path)
	if not snapshot is Dictionary \
		or typeof(snapshot.get("schema_version", null)) != TYPE_INT \
		or int(snapshot["schema_version"]) != STARTER_PRACTICE_RECORD_SCHEMA_VERSION:
		return {}
	var records: Variant = snapshot.get("records", null)
	if not records is Dictionary:
		return {}
	var raw_record: Variant = records.get(STARTER_PRACTICE_RECORD_ID, null)
	if not raw_record is Dictionary:
		return {}
	var elapsed_value: Variant = raw_record.get("best_clear_elapsed_seconds", null)
	var damage_value: Variant = raw_record.get("best_clear_damage_taken", null)
	if typeof(elapsed_value) not in [TYPE_INT, TYPE_FLOAT] or typeof(damage_value) != TYPE_INT:
		return {}
	var elapsed := float(elapsed_value)
	var damage := int(damage_value)
	if not is_finite(elapsed) or elapsed < 0.0 or elapsed > MAX_SAVED_BEST_CLEAR_SECONDS \
		or damage < 0 or damage > MAX_SAVED_BEST_CLEAR_DAMAGE:
		return {}
	return {
		"best_clear_elapsed_seconds": elapsed,
		"best_clear_damage_taken": damage,
	}


func answer_text(fact_id: String) -> String:
	if current_profile == null:
		return "I cannot answer that."
	var fact := current_profile.fact_for(StringName(fact_id), current_chapter)
	if fact.is_empty():
		return "I do not know that."
	return String(fact.get("summary", "I do not know that."))


func has_explored(topic_id: String) -> bool:
	if current_profile == null or not topic_id in current_profile.explore_topics:
		return false
	var snapshot := explore_state_snapshot()
	var first_seen: Variant = snapshot.get("topic_first_seen_at", {})
	if not first_seen is Dictionary or not first_seen.has(topic_id):
		return false
	return int(first_seen[topic_id]) <= current_chapter


## Dialogue Manager calls this for a selected authored response. Only a small
## topic ID is stored; it cannot change chapter Canon, quest state, or economy.
func record_explore(topic_id: String) -> bool:
	last_error = OK
	if current_profile == null or not topic_id in current_profile.explore_topics:
		last_error = ERR_INVALID_PARAMETER
		return false
	if ephemeral_only:
		return _record_ephemeral_topic(topic_id)
	var manager := _data_manager()
	if manager == null:
		last_error = ERR_UNCONFIGURED
		return false
	var save_file: SaveFileManager = manager.get_file_data()
	if save_file == null:
		last_error = ERR_UNCONFIGURED
		return false
	if save_file.game_data == null:
		save_file.game_data = DataGame.new()
	var all_personal_state: Dictionary = save_file.game_data.npc_personal_state
	var character_key := String(current_profile.character_id)
	var entry_value: Variant = all_personal_state.get(character_key, {})
	if not entry_value is Dictionary:
		last_error = ERR_INVALID_DATA
		return false
	var entry: Dictionary = entry_value
	var explore_value: Variant = entry.get(EXPLORE_KEY, _empty_explore_state())
	if not explore_value is Dictionary:
		last_error = ERR_INVALID_DATA
		return false
	var explore: Dictionary = explore_value
	if int(explore.get("schema_version", EXPLORE_SCHEMA_VERSION)) != EXPLORE_SCHEMA_VERSION:
		last_error = ERR_INVALID_DATA
		return false
	var topics_value: Variant = explore.get("topics_seen", [])
	var memories_value: Variant = explore.get("private_memories", [])
	var first_seen: Variant = explore.get("topic_first_seen_at", {})
	if not topics_value is Array or not memories_value is Array or not first_seen is Dictionary:
		last_error = ERR_INVALID_DATA
		return false
	var interaction_count_value: Variant = explore.get("interaction_count", 0)
	if not interaction_count_value is int:
		last_error = ERR_INVALID_DATA
		return false
	var interaction_count: int = interaction_count_value
	if interaction_count < 0 or interaction_count >= MAX_INTERACTION_COUNT:
		last_error = ERR_INVALID_DATA
		return false
	var topics: Array = topics_value
	var memories: Array = memories_value
	if not topic_id in topics:
		topics.append(topic_id)
	var memory_id := "%s.%s" % [character_key, topic_id]
	if not memory_id in memories:
		memories.append(memory_id)
	if not first_seen.has(topic_id):
		first_seen[topic_id] = current_chapter
	explore["schema_version"] = EXPLORE_SCHEMA_VERSION
	explore["interaction_count"] = interaction_count + 1
	explore["topics_seen"] = topics
	explore["private_memories"] = memories
	explore["topic_first_seen_at"] = first_seen
	explore["last_topic_id"] = topic_id
	entry[EXPLORE_KEY] = explore
	all_personal_state[character_key] = entry
	save_file.game_data.npc_personal_state = all_personal_state
	if persist_immediately:
		last_error = manager.save_game()
		return last_error == OK
	return true


func explore_state_snapshot() -> Dictionary:
	if current_profile == null:
		return _empty_explore_state()
	if ephemeral_only:
		return _ephemeral_explore_state.duplicate(true)
	var manager := _data_manager()
	if manager == null:
		return _empty_explore_state()
	var save_file: SaveFileManager = manager.get_file_data()
	if save_file == null or save_file.game_data == null:
		return _empty_explore_state()
	var entry: Variant = save_file.game_data.npc_personal_state.get(String(current_profile.character_id), {})
	if not entry is Dictionary:
		return _empty_explore_state()
	var explore: Variant = entry.get(EXPLORE_KEY, _empty_explore_state())
	if not explore is Dictionary or int(explore.get("schema_version", EXPLORE_SCHEMA_VERSION)) != EXPLORE_SCHEMA_VERSION:
		return _empty_explore_state()
	return explore.duplicate(true)


## Hydrates the actor-local dialogue view from a Host-validated save snapshot.
## This method never reads or writes DataManager and accepts only the current
## actor, source chapter, map and location binding.
func restore_ephemeral_explore_state(state: Dictionary) -> bool:
	if not ephemeral_only or current_profile == null:
		return false
	if _ephemeral_character_id != current_profile.character_id \
		or _ephemeral_chapter != current_chapter \
		or _ephemeral_map_id != context_map_id \
		or _ephemeral_location_id != context_location_id:
		return false
	if int(state.get("schema_version", -1)) != EXPLORE_SCHEMA_VERSION:
		return false
	var topics: Variant = state.get("topics_seen", [])
	var memories: Variant = state.get("private_memories", [])
	var first_seen: Variant = state.get("topic_first_seen_at", {})
	if not topics is Array or not memories is Array or not first_seen is Dictionary:
		return false
	_ephemeral_explore_state = {
		"schema_version": EXPLORE_SCHEMA_VERSION,
		"interaction_count": maxi(0, int(state.get("interaction_count", 0))),
		"topics_seen": topics.duplicate(true),
		"private_memories": memories.duplicate(true),
		"topic_first_seen_at": first_seen.duplicate(true),
		"last_topic_id": str(state.get("last_topic_id", "")),
	}
	return true


func offline_only() -> bool:
	return true


func _empty_explore_state() -> Dictionary:
	return {
		"schema_version": EXPLORE_SCHEMA_VERSION,
		"interaction_count": 0,
		"topics_seen": [],
		"private_memories": [],
		"topic_first_seen_at": {},
		"last_topic_id": "",
	}


func _record_ephemeral_topic(topic_id: String) -> bool:
	var topics: Array = _ephemeral_explore_state.get("topics_seen", [])
	var memories: Array = _ephemeral_explore_state.get("private_memories", [])
	var first_seen: Dictionary = _ephemeral_explore_state.get("topic_first_seen_at", {})
	if not topic_id in topics:
		topics.append(topic_id)
	var memory_id := "%s.%s" % [String(current_profile.character_id), topic_id]
	if not memory_id in memories:
		memories.append(memory_id)
	if not first_seen.has(topic_id):
		first_seen[topic_id] = current_chapter
	_ephemeral_explore_state["interaction_count"] = int(_ephemeral_explore_state.get("interaction_count", 0)) + 1
	_ephemeral_explore_state["topics_seen"] = topics
	_ephemeral_explore_state["private_memories"] = memories
	_ephemeral_explore_state["topic_first_seen_at"] = first_seen
	_ephemeral_explore_state["last_topic_id"] = topic_id
	private_topic_record_requested.emit(FRMCharacterPrivateTopicRequest.new(
		current_profile.character_id,
		StringName(topic_id),
		current_chapter,
		context_map_id,
		context_location_id
	))
	return true


func _data_manager() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	return tree.root.get_node_or_null("DataManager") if tree != null else null


func _dialogue_manager() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	return tree.root.get_node_or_null("DialogueManager") if tree != null else null
