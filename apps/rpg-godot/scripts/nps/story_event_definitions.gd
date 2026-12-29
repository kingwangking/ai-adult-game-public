class_name NPSStoryEventDefinitions
extends Resource
## Host-owned, reviewed event data, never supplied by a presentation or save.
## This schema supports only the existing one-shot story-flag outcome.
@export var story_flags: Dictionary[String, String] = {}

func validation_error() -> String:
	var flags: Dictionary = {}
	for event_id: String in story_flags:
		var flag: String = story_flags[event_id]
		if not event_id.is_valid_identifier() or not event_id.begins_with("frm_event_") \
				or not flag.begins_with("frm.story.") or flag.length() > 256:
			return "story_event_identity_invalid:" + event_id
		for segment in flag.split("."):
			if not segment.is_valid_identifier():
				return "story_flag_invalid:" + event_id
		if flags.has(flag):
			return "story_flag_duplicate:" + flag
		flags[flag] = true
	return ""

func flag_for(event_id: String) -> String:
	if not validation_error().is_empty():
		return ""
	return story_flags.get(event_id, "")
