extends Resource
class_name DataGame

@export var level = ""
## Game-owned authored quest state; NOT a presentation state or AI output.
@export var quest_state: Dictionary = {}
## Individual NPC personal response memory; does not alter fixed chapter Canon.
@export var npc_personal_state: Dictionary = {}
## Player-discovered map notes are gameplay state, separate from source Canon and quest receipts.
@export var map_exploration_state: Dictionary = {}
## Stable player preference for optional G08 practice; the active tuning and
## encounter state are ephemeral and never serialized. Empty is the legacy-save default.
@export var practice_loadout_id: String = ""

const ALLOWED_PRACTICE_LOADOUT_IDS := ["impact_drill", "fireball_breath", "step_conditioning"]


func set_practice_loadout_id(value: StringName) -> bool:
	var value_text := String(value)
	if not value_text.is_empty() and value_text not in ALLOWED_PRACTICE_LOADOUT_IDS:
		return false
	practice_loadout_id = value_text
	return true


func get_valid_practice_loadout_id() -> StringName:
	if practice_loadout_id.is_empty() or practice_loadout_id in ALLOWED_PRACTICE_LOADOUT_IDS:
		return StringName(practice_loadout_id)
	# Legacy or externally edited resources cannot grant an unknown profile.
	practice_loadout_id = ""
	return &""
