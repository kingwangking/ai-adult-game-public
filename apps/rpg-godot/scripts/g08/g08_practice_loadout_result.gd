class_name G08PracticeLoadoutResult
extends RefCounted

var ok: bool = false
var code: StringName = &"invalid"
var loadout_id: StringName = &""
var details: Dictionary = {}

static func create(
		is_ok: bool,
		result_code: StringName,
		selected_loadout: StringName = &"",
		result_details: Dictionary = {}
	) -> G08PracticeLoadoutResult:
	var result := G08PracticeLoadoutResult.new()
	result.ok = is_ok
	result.code = result_code
	result.loadout_id = selected_loadout
	result.details = result_details.duplicate(true)
	return result
