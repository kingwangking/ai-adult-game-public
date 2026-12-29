extends RefCounted
## Read-only destination checks shared by authored world routes.

static func validation_message(route: Transfer, check_loading := true) -> String:
	if check_loading and SceneManager._loading_in_progress:
		return "另一条地图路线仍在切换；请留在当前地点，等画面恢复后再试。"
	if route.level_path.is_empty() or not route.level_path.begins_with("res://") \
		or not ResourceLoader.exists(route.level_path) or route.destination_name.strip_edges().is_empty():
		return "这条地图路线暂不可用；韩立仍留在当前地点，本次进度未改写。请沿当前路标继续。"
	var packed_scene := ResourceLoader.load(route.level_path) as PackedScene
	if packed_scene == null:
		return "这条地图路线暂不可用；韩立仍留在当前地点，本次进度未改写。请沿当前路标继续。"
	var candidate: Node = packed_scene.instantiate()
	var destination_level := candidate as FRMWorldLevel
	if destination_level == null:
		if candidate != null:
			candidate.free()
		return "这条地图路线暂不可用；韩立仍留在当前地点，本次进度未改写。请沿当前路标继续。"
	if not destination_level.scene_transition_error().is_empty():
		destination_level.free()
		return "这条地图路线暂不可用；韩立仍留在当前地点，本次进度未改写。请沿当前路标继续。"
	destination_level.map_art = destination_level.get_node_or_null("Layers/FRMMapArt") as FRMMapArt
	destination_level.transfers = destination_level.get_node_or_null("Transfers") as Node2D
	destination_level.entities = destination_level.get_node_or_null("Entities") as Node2D
	if destination_level.map_art == null or destination_level.transfers == null or destination_level.entities == null:
		destination_level.free()
		return "这条地图路线暂不可用；韩立仍留在当前地点，本次进度未改写。请沿当前路标继续。"
	destination_level._build_map()
	var arrival := destination_level.transfers.find_child(route.destination_name, true, false)
	var destination_is_authored := arrival != null and arrival.is_in_group("destination")
	destination_level.free()
	if not destination_is_authored:
		return "这条地图路线的到达点暂不可用；韩立仍留在当前地点，本次进度未改写。请沿当前路标继续。"
	return ""
