extends Node
## Focused atomic-load checks against both existing hidden-map art definitions.

const MAP_ART_SCRIPT := preload("res://scripts/frm/frm_map_art.gd")
const BUNDLE_LOADER := preload("res://scripts/frm/reuse/frm_private_art_bundle_loader.gd")
const MAP_IDS := ["u3_frm_map_hidden_pool", "u3_frm_map_hidden_ravine", "u3_frm_map_caixia_gate_cliff"]

var _passed := 0
var _failed: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	_check_valley_modular_trial()
	var root := "user://frm-private-art-bundle-test-%d" % Time.get_ticks_usec()
	var definitions_by_map: Dictionary = MAP_ART_SCRIPT.POOL_RAVINE_MATERIAL_TRIAL_ASSETS.duplicate(true)
	definitions_by_map["u3_frm_map_caixia_gate_cliff"] = MAP_ART_SCRIPT.GATE_CLIFF_TRIAL_ASSETS
	var fixtures_by_map: Dictionary = {}
	for map_id in MAP_IDS:
		fixtures_by_map[map_id] = _make_fixture_definitions(map_id, definitions_by_map[map_id], root)

	for map_id in MAP_IDS:
		var loaded: Dictionary = BUNDLE_LOADER.load_bundle(fixtures_by_map[map_id], root)
		var expected_layers: Dictionary = definitions_by_map[map_id]
		_check("%s loads all configured layers" % map_id, loaded.size() == expected_layers.size())
		for layer_name in expected_layers:
			var expected_size: Vector2i = expected_layers[layer_name][2]
			var texture: Texture2D = loaded.get(layer_name)
			_check(
				"%s preserves %s dimensions %s" % [map_id, layer_name, expected_size],
				texture != null and texture.get_size() == Vector2(expected_size)
			)

	var pool_definitions: Dictionary = definitions_by_map["u3_frm_map_hidden_pool"]
	_check("pool water source remains 416x160", pool_definitions["water"][2] == Vector2i(416, 160))
	var loaded_pool: Dictionary = BUNDLE_LOADER.load_bundle(fixtures_by_map["u3_frm_map_hidden_pool"], root)
	_check("pool water texture remains 416x160", loaded_pool.has("water") and loaded_pool["water"].get_size() == Vector2(416, 160))

	_check(
		"disabled art trial returns empty fallback bundle",
		BUNDLE_LOADER.load_bundle(fixtures_by_map["u3_frm_map_hidden_pool"], root, false).is_empty()
	)
	_check(
		"empty map definition returns empty fallback bundle",
		BUNDLE_LOADER.load_bundle({}, root).is_empty()
	)

	var bad_sha_fixtures := fixtures_by_map.duplicate(true)
	var bad_sha_definitions: Dictionary = bad_sha_fixtures["u3_frm_map_hidden_pool"].duplicate(true)
	var bad_sha_entry: Array = bad_sha_definitions["ground"]
	bad_sha_entry[1] = "0".repeat(64)
	bad_sha_definitions["ground"] = bad_sha_entry
	bad_sha_fixtures["u3_frm_map_hidden_pool"] = bad_sha_definitions
	_check(
		"bad SHA rejects whole map bundle",
		BUNDLE_LOADER.load_bundle(bad_sha_fixtures["u3_frm_map_hidden_pool"], root).is_empty()
	)

	var bad_size_fixtures := fixtures_by_map.duplicate(true)
	var bad_size_definitions: Dictionary = bad_size_fixtures["u3_frm_map_hidden_pool"].duplicate(true)
	var bad_size_entry: Array = bad_size_definitions["water"]
	bad_size_entry[2] = Vector2i(1024, 576)
	bad_size_definitions["water"] = bad_size_entry
	bad_size_fixtures["u3_frm_map_hidden_pool"] = bad_size_definitions
	_check(
		"wrong expected size rejects whole map bundle",
		BUNDLE_LOADER.load_bundle(bad_size_fixtures["u3_frm_map_hidden_pool"], root).is_empty()
	)

	var missing_layer_fixtures := fixtures_by_map.duplicate(true)
	var missing_layer_definitions: Dictionary = missing_layer_fixtures["u3_frm_map_hidden_ravine"].duplicate(true)
	var missing_layer_entry: Array = missing_layer_definitions["paths"]
	var missing_layer_path := root.path_join(str(missing_layer_entry[0]))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(missing_layer_path))
	missing_layer_fixtures["u3_frm_map_hidden_ravine"] = missing_layer_definitions
	_check(
		"missing layer rejects whole map bundle",
		BUNDLE_LOADER.load_bundle(missing_layer_fixtures["u3_frm_map_hidden_ravine"], root).is_empty()
	)

	_cleanup_fixtures(root, fixtures_by_map)
	await _check_gate_cliff_consumer()
	print("FRM_ART_BUNDLE_RESULT passed=%d failed=%d" % [_passed, _failed.size()])
	for failure in _failed:
		push_error(failure)
	get_tree().quit(0 if _failed.is_empty() else 1)


func _check_gate_cliff_consumer() -> void:
	var trial_flag := OS.get_environment("FRM_GATE_CLIFF_ART_TRIAL")
	var art := MAP_ART_SCRIPT.new() as Node2D
	art.set("map_id", "u3_frm_map_caixia_gate_cliff")
	add_child(art)
	await get_tree().process_frame
	var layers: Dictionary = art.get("_gate_cliff_trial_textures")
	_check("cliff consumer requires opt-in and every pinned private layer",
		layers.size() == (3 if trial_flag == "1" else 0))
	_check("cliff painted navigation follows the verified bundle",
		bool(art.call("has_internal_painted_navigation")) == (trial_flag == "1"))
	OS.set_environment("FRM_GATE_CLIFF_ART_TRIAL", "0")
	art.call("_load_gate_cliff_trial")
	_check("disabling cliff art clears layers and restores procedural navigation",
		(art.get("_gate_cliff_trial_textures") as Dictionary).is_empty()
		and not bool(art.call("has_internal_painted_navigation")))
	OS.set_environment("FRM_GATE_CLIFF_ART_TRIAL", "1")
	art.set("map_id", "frm_map_rural_village")
	_check("cliff textures never activate on another map",
		(art.get("_gate_cliff_trial_textures") as Dictionary).is_empty())
	art.queue_free()
	await get_tree().process_frame
	OS.set_environment("FRM_GATE_CLIFF_ART_TRIAL", trial_flag)
func _check_valley_modular_trial() -> void:
	const VALLEY_MAP_ID := "frm_map_shenshou_valley"
	const FOUR_MAP_ENV := "FRM_FOUR_MAP_ART_TRIAL"
	const MODULAR_ENV := "FRM_VALLEY_MODULAR_ART_TRIAL"
	var previous_four_map := OS.get_environment(FOUR_MAP_ENV)
	var previous_modular := OS.get_environment(MODULAR_ENV)
	var passed_before := _passed
	var failed_before := _failed.size()
	var map_art := MAP_ART_SCRIPT.new() as Node2D
	map_art.set("map_id", VALLEY_MAP_ID)
	var placeholder := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	placeholder.fill(Color("6b5c49"))
	map_art.set_internal_valley_trial_texture(ImageTexture.create_from_image(placeholder))
	OS.set_environment(FOUR_MAP_ENV, "1")
	OS.set_environment(MODULAR_ENV, "0")
	map_art.call("_load_four_map_trial")
	_check(
		"Valley keeps its whole-ink fallback unless the modular trial has its own opt-in",
		(map_art.get("_four_map_trial_textures") as Array).is_empty()
		and map_art.call("has_internal_valley_trial_texture")
	)
	OS.set_environment(FOUR_MAP_ENV, "0")
	OS.set_environment(MODULAR_ENV, "1")
	map_art.call("_load_four_map_trial")
	_check(
		"Valley modular art also requires the existing four-map trial gate",
		(map_art.get("_four_map_trial_textures") as Array).is_empty()
		and map_art.call("has_internal_valley_trial_texture")
	)

	var asset_root := OS.get_executable_path().get_base_dir().path_join(str(MAP_ART_SCRIPT.FOUR_MAP_TRIAL_ROOT))
	if OS.has_feature("editor"):
		asset_root = "res://" + str(MAP_ART_SCRIPT.FOUR_MAP_TRIAL_ROOT)
	var definitions: Array = MAP_ART_SCRIPT.FOUR_MAP_TRIAL_ASSETS[VALLEY_MAP_ID]
	_check("Valley map uses seven pinned static modules", definitions.size() == 7)
	_check(
		"Valley ground and navigation retain the 1024x576 map origin",
		definitions.size() >= 2
		and definitions[0][2] == Vector2i(1024, 576) and definitions[0][3] == Vector2.ZERO
		and definitions[1][2] == Vector2i(1024, 576) and definitions[1][3] == Vector2.ZERO
	)
	_check(
		"Valley props retain their supplied map positions",
		definitions.size() == 7
		and definitions[2][3] == Vector2(200, 104)
		and definitions[4][3] == Vector2(536, 294)
		and definitions[5][3] == Vector2(444, 488)
		and definitions[6][3] == Vector2(552, 164)
	)
	_check(
		"one pinned rim-tree image is reused at the four supplied top-left positions",
		definitions.size() == 7
		and definitions[3][2] == Vector2i(64, 64)
		and MAP_ART_SCRIPT.VALLEY_MODULAR_TREE_TOP_LEFTS == [
			Vector2(50, 300), Vector2(116, 271), Vector2(894, 280), Vector2(947, 322),
		]
	)
	var all_pins_available := true
	for entry: Array in definitions:
		var path := asset_root.path_join(str(entry[0]))
		if not FileAccess.file_exists(path) or FileAccess.get_sha256(path).to_lower() != str(entry[1]):
			all_pins_available = false
			break
		var image := Image.new()
		if image.load(path) != OK or image.get_size() != entry[2]:
			all_pins_available = false
			break
	OS.set_environment(FOUR_MAP_ENV, "1")
	OS.set_environment(MODULAR_ENV, "1")
	map_art.call("_load_four_map_trial")
	var loaded: Array = map_art.get("_four_map_trial_textures")
	if all_pins_available:
		_check("all seven pinned Valley layers load atomically when both opt-ins are set", loaded.size() == 7)
		for index in range(mini(loaded.size(), definitions.size())):
			var texture := loaded[index] as Texture2D
			_check(
				"Valley layer %d keeps its pinned dimensions" % index,
				texture != null and texture.get_size() == Vector2(definitions[index][2])
			)
	else:
		_check(
			"missing or invalid Valley pin leaves the whole-ink fallback available",
			loaded.is_empty() and map_art.call("has_internal_valley_trial_texture")
		)
	OS.set_environment(FOUR_MAP_ENV, previous_four_map)
	OS.set_environment(MODULAR_ENV, previous_modular)
	map_art.free()
	print(
		"FRM_VALLEY_MODULAR_ART_RESULT passed=%d failed=%d pinned_sidecar=%s" % [
			_passed - passed_before,
			_failed.size() - failed_before,
			"verified" if all_pins_available else "unavailable_or_invalid",
		]
	)


func _make_fixture_definitions(map_id: String, source_definitions: Dictionary, root: String) -> Dictionary:
	var definitions: Dictionary = source_definitions.duplicate(true)
	for layer_name in definitions:
		var entry: Array = definitions[layer_name]
		var expected_size: Vector2i = entry[2]
		var filename := "%s-%s.png" % [map_id, layer_name]
		var path := root.path_join(filename)
		var absolute_root := ProjectSettings.globalize_path(root)
		DirAccess.make_dir_recursive_absolute(absolute_root)
		var image := Image.create(expected_size.x, expected_size.y, false, Image.FORMAT_RGBA8)
		_check("fixture image creates %s/%s" % [map_id, layer_name], image != null and not image.is_empty())
		image.fill(Color(0.18, 0.32, 0.24, 1.0))
		for sample_y in range(16):
			for sample_x in range(16):
				var seed := hash("%s|%s|%d|%d" % [map_id, layer_name, sample_x, sample_y])
				var x := sample_x * expected_size.x / 16
				var y := sample_y * expected_size.y / 16
				image.set_pixel(
					x,
					y,
					Color8(seed & 255, (seed >> 8) & 255, (seed >> 16) & 255, 255)
				)
		var save_error := image.save_png(path)
		_check("fixture writes %s/%s" % [map_id, layer_name], save_error == OK)
		entry[0] = filename
		entry[1] = FileAccess.get_sha256(path).to_lower()
		definitions[layer_name] = entry
	return definitions


func _cleanup_fixtures(root: String, fixtures_by_map: Dictionary) -> void:
	for map_id in fixtures_by_map:
		var definitions: Dictionary = fixtures_by_map[map_id]
		for layer_name in definitions:
			var entry: Array = definitions[layer_name]
			var path := root.path_join(str(entry[0]))
			if FileAccess.file_exists(path):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(root))


func _check(label: String, passed: bool) -> void:
	if passed:
		_passed += 1
	else:
		_failed.append(label)
