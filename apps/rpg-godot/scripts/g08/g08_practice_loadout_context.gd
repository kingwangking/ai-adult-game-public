class_name G08PracticeLoadoutContext
extends RefCounted
## Read-only-at-use snapshot supplied by Integrator from the authoritative
## story/cultivation state. This DTO does not own or persist progression.

const MIN_RUNTIME_CHAPTER := 1
const MAX_RUNTIME_CHAPTER := 99
const MIN_PRACTICE_LAYER := 0
const MAX_PRACTICE_LAYER := 12
const FIREBALL: StringName = &"fireball"
const WIND_ART: StringName = &"wind_art"
const RO_YAN_STEP: StringName = &"ro_yan_step"
const ALLOWED_TECHNIQUES: Array[StringName] = [WIND_ART, RO_YAN_STEP, FIREBALL]

var source_timepoint_id: StringName = &""
var runtime_chapter_index: int = 0
var cultivation_layer: int = 0
var unlocked_techniques: Array[StringName] = []

func configure(
		source_id: StringName,
		chapter_index: int,
		host_cultivation_layer: int,
		host_unlocked_techniques: Array[StringName]
	) -> G08PracticeLoadoutContext:
	source_timepoint_id = source_id
	runtime_chapter_index = chapter_index
	cultivation_layer = host_cultivation_layer
	unlocked_techniques = host_unlocked_techniques.duplicate()
	return self

func is_valid() -> bool:
	if source_timepoint_id.is_empty():
		return false
	if runtime_chapter_index < MIN_RUNTIME_CHAPTER or runtime_chapter_index > MAX_RUNTIME_CHAPTER:
		return false
	if cultivation_layer < MIN_PRACTICE_LAYER or cultivation_layer > MAX_PRACTICE_LAYER:
		return false
	if runtime_chapter_index < 74 and not unlocked_techniques.is_empty():
		return false
	for index in unlocked_techniques.size():
		var technique := unlocked_techniques[index]
		if technique not in ALLOWED_TECHNIQUES:
			return false
		if unlocked_techniques.find(technique) != index:
			return false
		if cultivation_layer < 8:
			return false
	return true

func host_allows(technique_id: StringName) -> bool:
	return is_valid() and unlocked_techniques.has(technique_id)
