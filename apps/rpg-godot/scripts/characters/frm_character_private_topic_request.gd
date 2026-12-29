extends RefCounted
class_name FRMCharacterPrivateTopicRequest

## Typed handoff for a private conversation response. The request carries no
## mutation method; a listening Integrator decides whether any state is saved.

var character_id: StringName
var topic_id: StringName
var chapter_number: int
var map_id: StringName
var location_id: StringName


func _init(
	requested_character_id: StringName,
	requested_topic_id: StringName,
	requested_chapter_number: int,
	requested_map_id: StringName = &"",
	requested_location_id: StringName = &""
) -> void:
	character_id = requested_character_id
	topic_id = requested_topic_id
	chapter_number = requested_chapter_number
	map_id = requested_map_id
	location_id = requested_location_id
