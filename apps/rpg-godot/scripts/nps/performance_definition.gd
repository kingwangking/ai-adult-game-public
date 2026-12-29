class_name NPSPerformanceDefinition
extends Resource
## One locally authored edition. Host effects stay in NPSApprovedEventCatalog.
@export var event_id: String = ""
@export var edition_id: String = ""
@export var contract_version: int = 1
@export var approved_scope_ref: String = ""
@export var stage_ids: Array[String] = []
@export var stages: Array[PackedScene] = []
@export var media: Array[Resource] = []
@export var fallback_stages: Array[PackedScene] = []
@export var return_marker_id: String = ""
@export_enum("preserve_world", "marker") var return_policy: String = "preserve_world"
@export_range(0.1, 60.0, 0.1) var prepare_timeout_seconds: float = 8.0
@export var resume_at_checkpoints: bool = true

func validation_error(candidate_definitions: NPSStoryEventDefinitions = null) -> String:
	if NPSApprovedEventCatalog.get_definition(event_id).is_empty() \
		and not NPSApprovedEventCatalog.allows_unrewarded(event_id) \
		and (candidate_definitions == null or not candidate_definitions.story_flags.has(event_id)):
		return "event_not_approved"
	if edition_id.is_empty() or approved_scope_ref.is_empty() or contract_version != 1:
		return "edition_contract_invalid"
	if stages.is_empty() or stage_ids.size() != stages.size():
		return "stage_identity_missing"
	var seen: Dictionary = {}
	for index in range(stages.size()):
		if stages[index] == null or stage_ids[index].is_empty() or seen.has(stage_ids[index]):
			return "stage_identity_invalid"
		seen[stage_ids[index]] = true
	if not media.is_empty() and media.size() != stages.size():
		return "media_count_mismatch"
	if not fallback_stages.is_empty() and fallback_stages.size() != stages.size():
		return "fallback_count_mismatch"
	if not return_marker_id.is_empty() and not return_marker_id.is_valid_identifier():
		return "return_marker_invalid"
	if return_policy not in ["preserve_world", "marker"] or (return_policy == "marker" and return_marker_id.is_empty()):
		return "return_policy_invalid"
	return ""

func stage_index_for_id(id: String) -> int:
	return stage_ids.find(id)
