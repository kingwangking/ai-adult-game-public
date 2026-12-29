extends Resource
class_name FRMCharacterProfile

## A source-bounded character record for the FRM playable timepoints.
## Explicit packed defaults preserve authored values during Godot 4.7.2 binary export (#124452).
## Voice directions are authored presentation choices; they do not add canon facts.

@export var character_id: StringName
@export var display_name: String
@export var source_chapters: PackedStringArray = PackedStringArray()
@export var timepoint_ids: PackedStringArray = PackedStringArray()
@export var first_available_chapter: int = 1
@export var last_available_chapter: int = 10
@export var age_certainty: StringName = &"unknown"
@export var age_exact: int = -1
@export var age_minimum: int = -1
@export var age_maximum: int = -1
@export var adult_status: StringName = &"unknown"
@export var age_evidence_chapter: StringName = &""
## Exact or explicitly uncertain age observations at named source cutoffs.
## Do not interpolate across a time skip unless the source gives an age.
@export var age_timepoints: Array[Dictionary] = []
@export var identity_summary: String
@export var voice_direction: String
@export var knowledge_scope: String
@export var knowledge_facts: Array[Dictionary] = []
@export var explore_topics: PackedStringArray = PackedStringArray()
@export var dialogue_path: String
@export var asset_rights: StringName = &"local_internal_unlicensed"
@export var adult_content_authorized: bool = false
@export var consent_scope_confirmed: bool = false
## A character may leave and later return within one source-chapter range.
@export var unavailable_chapters: PackedInt32Array = PackedInt32Array()
## Optional disjoint source windows for characters who appear only in selected scenes.
@export var availability_windows: Array[Dictionary] = []
## Exact map/target anchors where this person is physically present at an existing source cutoff.
## These rows stage already-authored locations; they do not add events or dialogue facts.
@export var presence_routes: Array[Dictionary] = []
## Static, authored NPC responses to nearby player activity. Each row is bound
## to an exact route/timepoint and an existing bounded Explore topic.
@export var world_reactions: Array[Dictionary] = []


func is_available_at(chapter_number: int) -> bool:
	if chapter_number < first_available_chapter or chapter_number > last_available_chapter:
		return false
	if not availability_windows.is_empty():
		for window: Dictionary in availability_windows:
			var first_chapter := int(window.get("from_chapter", first_available_chapter))
			var last_chapter := int(window.get("through_chapter", first_chapter))
			if chapter_number >= first_chapter and chapter_number <= last_chapter:
				return true
		return false
	return chapter_number not in unavailable_chapters


func presence_route_at(map_id: StringName, location_id: StringName, chapter_number: int) -> Dictionary:
	if not is_available_at(chapter_number):
		return {}
	for route: Dictionary in presence_routes:
		if StringName(route.get("map_id", "")) != map_id:
			continue
		if StringName(route.get("location_id", "")) != location_id:
			continue
		var first_chapter := int(route.get("from_chapter", 1))
		var last_chapter := int(route.get("through_chapter", first_chapter))
		if chapter_number >= first_chapter and chapter_number <= last_chapter:
			return route.duplicate(true)
	return {}


func world_reaction_for(
	activity_id: StringName,
	map_id: StringName,
	location_id: StringName,
	chapter_number: int
) -> Dictionary:
	if activity_id.is_empty() or presence_route_at(map_id, location_id, chapter_number).is_empty():
		return {}
	for reaction: Dictionary in world_reactions:
		if StringName(reaction.get("activity_id", "")) != activity_id \
			or StringName(reaction.get("map_id", "")) != map_id \
			or StringName(reaction.get("location_id", "")) != location_id:
			continue
		var first_chapter := int(reaction.get("from_chapter", -1))
		var last_chapter := int(reaction.get("through_chapter", -1))
		if first_chapter < 1 or last_chapter < first_chapter \
			or chapter_number < first_chapter or chapter_number > last_chapter:
			continue
		var topic_id := StringName(reaction.get("topic_id", ""))
		if topic_id.is_empty() or String(topic_id) not in explore_topics:
			continue
		if String(reaction.get("text", "")).strip_edges().is_empty() \
			or String(reaction.get("repeat_text", "")).strip_edges().is_empty():
			continue
		return reaction.duplicate(true)
	return {}


func age_record_at(chapter_number: int) -> Dictionary:
	for record: Dictionary in age_timepoints:
		var first_chapter := int(record.get("from_chapter", record.get("available_at", 1)))
		var last_chapter := int(record.get("through_chapter", first_chapter))
		if chapter_number >= first_chapter and chapter_number <= last_chapter:
			return record.duplicate(true)
	return {}


func has_knowledge(fact_id: StringName, chapter_number: int) -> bool:
	return fact_for(fact_id, chapter_number).size() > 0


func fact_for(fact_id: StringName, chapter_number: int) -> Dictionary:
	for fact: Dictionary in knowledge_facts:
		if StringName(fact.get("id", "")) == fact_id and int(fact.get("available_at", 99)) <= chapter_number:
			return fact.duplicate(true)
	return {}


func confirmed_adult() -> bool:
	return adult_status == &"confirmed"


## Adult content is outside this opening slice. This guard also requires later
## time, explicit authorization, confirmed adulthood, and a confirmed consent scope.
func adult_relationship_content_allowed(chapter_number: int) -> bool:
	return chapter_number > 10 and confirmed_adult() and adult_content_authorized and consent_scope_confirmed
