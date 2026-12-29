class_name FRMWorldMapAssembly
extends Resource
## Authored placement for two retained canonical consumers, not a Host rule language.
const ACTIONS := {
	"frm_map_rural_village": ["gather_firewood", "pick_red_berries", "speak_family", "third_uncle", "frm_return_home"],
	"frm_map_qingniu_town": ["third_uncle_town", "wang_hufa"],
}
const ARRIVALS := {
	"frm_map_rural_village": ["VillageFromTown", "VillageFromSevenXuan"],
	"frm_map_qingniu_town": ["QingniuFromVillage", "QingniuFromRoute"],
}
const ROUTES := {
	"frm_map_rural_village": {
		"leave_village": {"path_key": "town", "destination": "QingniuFromVillage", "gate": "village_departure"},
	},
	"frm_map_qingniu_town": {
		"escort_to_trial": {"path_key": "route", "destination": "CaixiaFromTown", "gate": "qixuan_escort"},
		"u4_return_to_village": {"path_key": "village", "destination": "VillageFromTown", "gate": "u4_return_to_village"},
	},
}
@export var map_id := ""
@export var schema_version := 1
@export var source_chapters := ""
@export var targets: Array[Dictionary] = []
@export var arrivals: Array[Dictionary] = []
@export var routes: Array[Dictionary] = []

func validation_error() -> String:
	if schema_version != 1: return "schema_version_unsupported"
	if not ACTIONS.has(map_id): return "map_id_unsupported"
	if source_chapters.strip_edges().is_empty(): return "source_chapters_missing"
	var structure_error: String = preload("res://scripts/frm/reuse/frm_world_assembly_structure.gd").validation_error(targets + arrivals + routes)
	if not structure_error.is_empty(): return structure_error
	var ids: Dictionary = {}
	for row: Dictionary in targets + arrivals + routes:
		ids[row.id] = true
	for row: Dictionary in targets:
		if not row.get("action") is String or row.action not in ACTIONS[map_id]: return "action_unsupported:" + row.id
		if row.id != row.action: return "target_action_mismatch:" + row.id
		var label: Variant = row.get("label")
		if not row.get("color") is Color or not label is String or label.strip_edges().is_empty(): return "target_display_invalid"
	for row: Dictionary in arrivals:
		if str(row.id) not in ARRIVALS[map_id]: return "arrival_id_unsupported:" + str(row.id)
	for row: Dictionary in routes:
		if not ROUTES[map_id].has(str(row.id)): return "route_id_unsupported:" + str(row.id)
		for field: String in ["path_key", "destination", "gate"]:
			var value: Variant = row.get(field)
			if not value is String or value != ROUTES[map_id][row.id][field]: return "route_contract_invalid:" + row.id + ":" + field
		var label: Variant = row.get("label")
		if not label is String or label.strip_edges().is_empty(): return "route_contract_invalid:" + row.id + ":label"
	for id: String in ACTIONS[map_id] + ARRIVALS[map_id] + ROUTES[map_id].keys():
		if not ids.has(id): return "required_id_missing:" + id
	return ""

func mount_into(world: Node, actions: Dictionary) -> bool:
	if not validation_error().is_empty() or str(world.get("map_id")) != map_id: return false
	# Validate all callbacks before the first node or target is installed.
	for row: Dictionary in targets:
		var action: Variant = actions.get(row.action)
		if not action is Callable or not action.is_valid(): return false
	world.set("source_chapters", source_chapters)
	for row: Dictionary in targets:
		world.call("_register", row.id, row.label, row.position, row.color, actions[row.action])
	for row: Dictionary in arrivals:
		world.call("_add_arrival", row.id, row.position)
	for row: Dictionary in routes:
		world.call("_add_route", row.id, row.label, row.position, row.path_key, row.destination, row.gate)
	return true
