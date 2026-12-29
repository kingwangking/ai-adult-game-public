extends RefCounted
class_name FRMCharacterDialogueRequest

## Request from a situated NPC actor to open its existing authored dialogue.

var character_id: StringName
var map_id: StringName
var location_id: StringName
var chapter_number: int


func _init(
	requested_character_id: StringName,
	requested_map_id: StringName,
	requested_location_id: StringName,
	requested_chapter_number: int
) -> void:
	character_id = requested_character_id
	map_id = requested_map_id
	location_id = requested_location_id
	chapter_number = requested_chapter_number
