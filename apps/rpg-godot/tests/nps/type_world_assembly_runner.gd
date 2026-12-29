extends Node
var passed := 0
var failed := 0

func check(label: String, condition: bool) -> void:
	if condition: passed += 1
	else:
		failed += 1
		push_error("WORLD_ASSEMBLY_FAIL " + label)

func _ready() -> void:
	call_deferred("_run")

func _unused_action() -> void:
	pass

func _reject(label: String, assembly: FRMWorldMapAssembly, scene_path: String) -> void:
	var error := assembly.validation_error()
	check("contract rejects " + label, not error.is_empty())
	var world := (load(scene_path) as PackedScene).instantiate() as FRMWorldLevel
	world.map_assembly = assembly
	check("scene transition rejects " + label, not world.scene_transition_error().is_empty())
	world.transfers = world.get_node("Transfers")
	world.entities = world.get_node("Entities")
	var chapters := world.source_chapters
	var transfers := world.transfers.get_child_count()
	var entities := world.entities.get_child_count()
	var actions: Dictionary = {}
	for action: String in FRMWorldMapAssembly.ACTIONS[assembly.map_id]:
		actions[action] = _unused_action
	check("runtime rejects before registration " + label, not assembly.mount_into(world, actions)
		and world.targets.is_empty() and world.source_chapters == chapters
		and world.transfers.get_child_count() == transfers and world.entities.get_child_count() == entities)
	world.free()
	# Inspect an embedded Scene property through the same preflight traversal.
	# Keep this packaged test in memory so it also runs from a read-only PCK.
	var batch := ContentProductionBatch.new()
	batch.batch_id = "world_assembly_validation"
	batch.roots = ["res://resources/maps/frm/frm_opening_home_space.tres"]
	var validator := ContentProductionPreflight.new()
	var report := validator.validate(batch)
	validator._scan_value(assembly, scene_path)
	var found := false
	for diagnostic: Dictionary in report.errors:
		if diagnostic.code == "contract_invalid" and diagnostic.resource_path == scene_path and diagnostic.related_id == error:
			found = true
	check("preflight rejects with resource diagnostic " + label, found)

func _negative_contracts(original: FRMWorldMapAssembly, consumer: String, scene_path: String) -> void:
	for section: String in ["targets", "arrivals", "routes"]:
		var string_fields: Array[String] = ["id"]
		if section == "targets": string_fields.append_array(["action", "label"])
		if section == "routes": string_fields.append_array(["path_key", "destination", "gate", "label"])
		for field: String in string_fields:
			var absent := original.duplicate(true) as FRMWorldMapAssembly
			absent.get(section)[0].erase(field)
			_reject(consumer + "_absent_" + section + "_" + field, absent, scene_path)
			var wrong_types: Array = [123, 1.5, true, null, [], {}, Vector2.ZERO, &"string_name"]
			for index in range(wrong_types.size()):
				var mistyped := original.duplicate(true) as FRMWorldMapAssembly
				mistyped.get(section)[0][field] = wrong_types[index]
				_reject(consumer + "_type_" + section + "_" + field + "_" + str(index), mistyped, scene_path)
	var empty := original.duplicate(true) as FRMWorldMapAssembly
	empty.targets.clear()
	empty.arrivals.clear()
	empty.routes.clear()
	_reject(consumer + "_empty", empty, scene_path)
	for field: String in ["targets", "arrivals", "routes"]:
		var missing := original.duplicate(true) as FRMWorldMapAssembly
		missing.get(field).remove_at(0)
		_reject(consumer + "_missing_" + field, missing, scene_path)
		var renamed := original.duplicate(true) as FRMWorldMapAssembly
		renamed.get(field)[0].id = "UnknownIdentity"
		_reject(consumer + "_renamed_" + field, renamed, scene_path)
	var action := original.duplicate(true) as FRMWorldMapAssembly
	action.targets[0].action = action.targets[1].action
	_reject(consumer + "_swapped_action", action, scene_path)
	for field: String in ["path_key", "destination", "gate"]:
		var route := original.duplicate(true) as FRMWorldMapAssembly
		route.routes[0][field] = {"path_key": "village", "destination": "MissingArrival", "gate": "u4_return_to_village"}[field]
		_reject(consumer + "_wrong_route_" + field, route, scene_path)
	var crossed := original.duplicate(true) as FRMWorldMapAssembly
	crossed.routes[0].destination = "VillageFromTown" # A real arrival on the wrong map.
	_reject(consumer + "_crossed_arrival", crossed, scene_path)
	var duplicate := original.duplicate(true) as FRMWorldMapAssembly
	duplicate.targets.append(duplicate.targets[0].duplicate())
	_reject(consumer + "_duplicate", duplicate, scene_path)
	if consumer == "town":
		var swapped := original.duplicate(true) as FRMWorldMapAssembly
		for field: String in ["path_key", "destination", "gate"]:
			swapped.routes[0][field] = swapped.routes[1][field]
		_reject(consumer + "_swapped_route_contract", swapped, scene_path)

func _run() -> void:
	SaveFileManager.test_save_file_path = "user://type-world-assembly.tres"
	# Reuse the same structural checker on a third retained authored map without
	# creating a new event or changing that map's production contract.
	var third := (load("res://scenes/levels/frm_caixia_intake_route.tscn") as PackedScene).instantiate() as FRMWorldLevel
	third.map_art = third.get_node("Layers/FRMMapArt") as FRMMapArt
	third.transfers = third.get_node("Transfers") as Node2D
	third.entities = third.get_node("Entities") as Node2D
	third.campaign = third.get_node("FRMCampaignState") as FRMCampaignState
	third._build_map()
	var third_rows: Array[Dictionary] = []
	for target: Dictionary in third.targets:
		third_rows.append({"id": target.id, "position": target.position})
	var structure := preload("res://scripts/frm/reuse/frm_world_assembly_structure.gd")
	check("third retained map supplies real interaction rows", not third_rows.is_empty())
	check("third retained map structural validation", structure.validation_error(third_rows).is_empty())
	var duplicate_rows := third_rows.duplicate(true)
	duplicate_rows.append(duplicate_rows[0].duplicate())
	check("third map duplicate rejected", structure.validation_error(duplicate_rows).begins_with("id_invalid_or_duplicate"))
	third.free()
	var save_before := SaveFileManager.save_file_exists()
	var direct := (load("res://scenes/levels/frm_han_village.tscn") as PackedScene).instantiate() as FRMWorldLevel
	var invalid := (load("res://resources/maps/frm/village-assembly.tres") as FRMWorldMapAssembly).duplicate(true) as FRMWorldMapAssembly
	invalid.targets.clear()
	direct.map_assembly = invalid
	get_tree().root.add_child(direct)
	await get_tree().process_frame
	await get_tree().process_frame
	var recovery := direct.get_node_or_null("AssemblyRecovery")
	check("direct invalid entry exposes recovery", direct.is_in_group("frm_invalid_world") and recovery != null and recovery.find_child("ReturnToTitle", true, false) is Button)
	check("direct invalid entry rejects save", DataManager.save_game() == ERR_UNAVAILABLE and SaveFileManager.save_file_exists() == save_before)
	direct.queue_free()
	await get_tree().process_frame
	var outgoing := Node.new()
	get_tree().root.add_child(outgoing)
	var rejected := (load("res://scenes/levels/frm_qingniu_town.tscn") as PackedScene).instantiate() as FRMWorldLevel
	var invalid_town := (load("res://resources/maps/frm/town-assembly.tres") as FRMWorldMapAssembly).duplicate(true) as FRMWorldMapAssembly
	invalid_town.routes.clear()
	rejected.map_assembly = invalid_town
	SceneManager._load_scene_into = get_tree().root
	SceneManager._scene_to_unload = outgoing
	SceneManager._content_path = "res://invalid-town-fixture.tscn"
	SceneManager._loading_in_progress = true
	SceneManager._on_content_finished_loading(rejected)
	await get_tree().process_frame
	await get_tree().process_frame
	check("invalid asynchronous scene preserves outgoing", is_instance_valid(outgoing) and not outgoing.is_queued_for_deletion() and not SceneManager._loading_in_progress)
	check("invalid asynchronous scene cannot register world", get_tree().get_nodes_in_group("frm_invalid_world").is_empty())
	outgoing.queue_free()
	await get_tree().process_frame
	for consumer: String in ["village", "town"]:
		var original := load("res://resources/maps/frm/%s-assembly.tres" % consumer) as FRMWorldMapAssembly
		var scene_path := "res://scenes/levels/frm_han_village.tscn" if consumer == "village" else "res://scenes/levels/frm_qingniu_town.tscn"
		check("retained descriptor valid " + consumer, original.validation_error().is_empty())
		var route_probe := Transfer.new()
		route_probe.level_path = scene_path
		route_probe.destination_name = str(original.arrivals[0].id)
		var validate_route := preload("res://scripts/frm/reuse/frm_route_transfer_validation.gd")
		check("route destination exists " + consumer, validate_route.validation_message(route_probe).is_empty())
		route_probe.destination_name = "MissingArrival"
		check("route missing arrival rejected " + consumer, not validate_route.validation_message(route_probe).is_empty())
		route_probe.level_path = "res://missing-route-fixture.tscn"
		check("route missing scene rejected " + consumer, not validate_route.validation_message(route_probe).is_empty())
		SceneManager._loading_in_progress = true
		check("route busy rejected " + consumer, not validate_route.validation_message(route_probe).is_empty())
		SceneManager._loading_in_progress = false
		route_probe.free()
		var initial_world := (load(scene_path) as PackedScene).instantiate() as FRMWorldLevel
		check("scene transition accepts valid default " + consumer, initial_world.scene_transition_error().is_empty())
		var wrong_map := original.duplicate(true) as FRMWorldMapAssembly
		wrong_map.map_id = "frm_map_qingniu_town" if consumer == "village" else "frm_map_rural_village"
		initial_world.map_assembly = wrong_map
		check("scene transition rejects wrong map " + consumer, initial_world.scene_transition_error() == "map_id_mismatch")
		initial_world.free()
		_negative_contracts(original, consumer, scene_path)
		var unknown := original.duplicate(true) as FRMWorldMapAssembly
		unknown.schema_version = 999
		check("unknown assembly version rejects", unknown.validation_error() == "schema_version_unsupported")
		var changed := original.duplicate(true) as FRMWorldMapAssembly
		changed.targets[0].position += Vector2(4, 0)
		changed.targets[0].label += " · resource variant"
		changed.targets[0].color = Color.CORNFLOWER_BLUE
		changed.arrivals[0].position += Vector2(4, 0)
		changed.routes[0].position += Vector2(-4, 0)
		changed.routes[0].label += " · resource variant"
		changed.arrivals.reverse()
		changed.routes.reverse()
		check("legal layout and presentation variants accepted " + consumer, changed.validation_error().is_empty())
		var valid_batch := ContentProductionBatch.new()
		valid_batch.batch_id = "world_assembly_valid"
		valid_batch.roots = [original.resource_path]
		var validator := ContentProductionPreflight.new()
		var valid_report := validator.validate(valid_batch)
		validator._scan_value(changed, scene_path)
		check("preflight accepts legal variant " + consumer, valid_report.errors.is_empty())
		var first: Dictionary = changed.targets[0]
		DataManager.reset_file_data()
		DataManager.get_file_data().game_data = DataGame.new()
		var world := (load(scene_path) as PackedScene).instantiate() as FRMWorldLevel
		world.map_assembly = changed
		get_tree().root.add_child(world)
		for frame in range(12): await get_tree().process_frame
		var actual := world._target_by_id(first.id)
		check("actual consumer uses new descriptor " + consumer, actual.get("label") == first.label and actual.get("position") == first.position)
		check("existing Host callback still valid " + consumer, actual.get("action") is Callable and actual.action.is_valid())
		for row: Dictionary in changed.arrivals:
			var marker := world.transfers.get_node_or_null(NodePath(row.id)) as Marker2D
			check("stable arrival " + row.id, marker != null and marker.position == row.position)
		for row: Dictionary in changed.routes:
			check("stable route node " + row.id, world.transfers.get_node_or_null(NodePath("Route_" + row.id)) is Transfer)
		check("player control retained " + consumer, Globals.get_player(1) != null and Globals.get_player(1).input_enabled)
		world.queue_free()
		for frame in range(6): await get_tree().process_frame
		changed.targets[0].action = "_complete_unapproved_story"
		check("arbitrary callback rejected " + consumer, changed.validation_error().begins_with("action_unsupported"))
		changed.map_id = "frm_map_content_not_canonical"
		check("canonical descriptor cannot widen content ID scope", changed.validation_error() == "map_id_unsupported")
	SaveFileManager.test_save_file_path = ""
	print("TYPE_WORLD_ASSEMBLY_RESULT passed=%d failed=%d" % [passed, failed])
	get_tree().quit(0 if failed == 0 else 1)
