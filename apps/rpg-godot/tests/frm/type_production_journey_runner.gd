extends "res://tests/frm/content_map_identity_runner.gd"
## Reuses normal movement/E/Transfer/Save helpers against the actual new B1 batch.
const TYPE_A := "res://content/production/type-engine/map-a.tscn"
const TYPE_B := "res://content/production/type-engine/map-b.tscn"

func _run() -> void:
	_original_save_path = SaveFileManager.test_save_file_path
	SaveFileManager.test_save_file_path = "user://type-production-journey.tres"
	var phase := "writer"
	var map_a := TYPE_A
	var map_b := TYPE_B
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("phase="): phase = argument.trim_prefix("phase=")
		if argument.begins_with("map_a="): map_a = argument.trim_prefix("map_a=")
		if argument.begins_with("map_b="): map_b = argument.trim_prefix("map_b=")
	var destination := load(map_b) as PackedScene
	var destination_profile: Variant = SceneContractRead.root_property(destination, "map_profile") if destination != null else null
	if not destination_profile is FRMContentMapProfile:
		_check(false, "destination production contract required")
		get_tree().quit(1)
		return
	if phase == "reader":
		_check(SaveFileManager.save_file_exists(), "fresh process finds B1 save")
		DataManager.load_file_data()
		var file: SaveFileManager = DataManager.get_file_data()
		_check(file.game_data != null and file.game_data.level == map_b, "fresh process chooses authored B1 map B")
		_world = await _attach_map(map_b)
		_check(_world != null and _world.get_node_or_null("Layers/ContentPresentation/River") != null, "Continue uses second independent expression")
	else:
		DataManager.reset_file_data()
		DataManager.get_file_data().game_data = DataGame.new()
		_world = await _attach_map(map_a)
		if _world != null:
			_check(_world.get_node_or_null("Layers/ContentPresentation/CourtyardPath") != null, "first independent expression mounted")
			await _walk_to_profile_anchor(_world, &"message")
			await _press_e()
			_check(_world.message_time > 0, "new map message reached by physical movement and E")
			await _walk_to_profile_anchor(_world, &"return")
			await _press_e()
			_world = await _wait_for_map(destination_profile.map_id)
			if _world != null:
				_check(_world.get_node_or_null("Layers/ContentPresentation/River") != null, "Transfer selects distinct Scene layout")
				await _verify_saved_scene_path(map_b, "type B")
	_check(DataManager.get_file_data().nps_activations.is_empty(), "map production never invents Canon receipts")
	await _destroy_level()
	SaveFileManager.test_save_file_path = _original_save_path
	print("TYPE_PRODUCTION_JOURNEY_RESULT phase=", phase, " passed=", passed, " failed=", failed.size())
	get_tree().quit(0 if failed.is_empty() else 1)
