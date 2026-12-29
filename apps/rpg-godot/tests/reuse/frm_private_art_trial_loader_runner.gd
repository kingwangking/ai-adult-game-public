extends Node
## Focused opt-in and fallback checks for two existing independent NPS stages.

const TRIAL_LOADER := preload("res://scripts/frm/reuse/frm_private_art_trial_loader.gd")
const MO_STAGE := preload("res://scripts/nps/stages/frm_mo_transfer_aftermath.gd")
const RETURN_HOME_STAGE := preload("res://scripts/nps/stages/frm_return_home.gd")

const MO_ENV := "FRM_NPS_MOA01_ROOM_ART_TRIAL"
const RH02_ENV := "FRM_NPS_RETURN_HOME_RH02_TRIAL"
const RH04_ENV := "FRM_NPS_RETURN_HOME_RH04_TRIAL"

var _passed := 0
var _failed: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var root := "user://frm-private-art-trial-test-%d" % Time.get_ticks_usec()
	var fixtures := [
		{
			"label": "MO aftermath room",
			"environment": MO_ENV,
			"source_path": str(MO_STAGE.PRIVATE_ROOM_PATH),
			"source_sha256": str(MO_STAGE.PRIVATE_ROOM_SHA256),
			"size": Vector2i(286, 218)
		},
		{
			"label": "Return Home RH02",
			"environment": RH02_ENV,
			"source_path": str(RETURN_HOME_STAGE.RH02_FALLBACK_TRIAL_PATH),
			"source_sha256": str(RETURN_HOME_STAGE.RH02_FALLBACK_TRIAL_SHA256),
			"size": Vector2i(306, 178)
		},
		{
			"label": "Return Home RH04",
			"environment": RH04_ENV,
			"source_path": str(RETURN_HOME_STAGE.RH04_FALLBACK_TRIAL_PATH),
			"source_sha256": str(RETURN_HOME_STAGE.RH04_FALLBACK_TRIAL_SHA256),
			"size": Vector2i(306, 178)
		}
	]
	var fixture_shas: Dictionary = {}
	for fixture in fixtures:
		var fixture_sha := _write_fixture(root, str(fixture["source_path"]), fixture["size"])
		fixture_shas[fixture["environment"]] = fixture_sha
		_check("%s fixture created" % fixture["label"], not fixture_sha.is_empty())
		_check("%s declares source hash" % fixture["label"], str(fixture["source_sha256"]).length() == 64)

	OS.set_environment(MO_ENV, "1")
	OS.set_environment(RH02_ENV, "1")
	OS.set_environment(RH04_ENV, "1")
	for fixture in fixtures:
		var texture: Texture2D = TRIAL_LOADER.load_enabled_png(
			str(fixture["environment"]),
			str(fixture["source_path"]),
			str(fixture_shas[fixture["environment"]]),
			fixture["size"],
			root
		)
		_check(
			"%s loads its configured size" % fixture["label"],
			texture != null and texture.get_size() == Vector2(fixture["size"])
		)

	OS.set_environment(MO_ENV, "0")
	var disabled_texture: Texture2D = TRIAL_LOADER.load_enabled_png(
		MO_ENV, str(fixtures[0]["source_path"]), str(fixture_shas[MO_ENV]), fixtures[0]["size"], root
	)
	_check("disabled MO trial retains procedural fallback", disabled_texture == null)

	OS.set_environment(RH02_ENV, "1")
	var rejected_texture: Texture2D = TRIAL_LOADER.load_enabled_png(
		RH02_ENV, str(fixtures[1]["source_path"]), "0".repeat(64), fixtures[1]["size"], root
	)
	_check("bad SHA retains Return Home procedural fallback", rejected_texture == null)

	var wrong_size_texture: Texture2D = TRIAL_LOADER.load_enabled_png(
		RH04_ENV, str(fixtures[2]["source_path"]), str(fixture_shas[RH04_ENV]), Vector2i(1024, 576), root
	)
	_check("wrong dimensions retain Return Home procedural fallback", wrong_size_texture == null)

	var missing_texture: Texture2D = TRIAL_LOADER.load_enabled_png(
		RH04_ENV, "missing.png", str(fixture_shas[RH04_ENV]), fixtures[2]["size"], root
	)
	_check("missing file retains Return Home procedural fallback", missing_texture == null)

	_cleanup(root, fixtures)
	print("FRM_PRIVATE_ART_TRIAL_RESULT passed=%d failed=%d" % [_passed, _failed.size()])
	for failure in _failed:
		push_error(failure)
	get_tree().quit(0 if _failed.is_empty() else 1)


func _write_fixture(root: String, relative_path: String, expected_size: Vector2i) -> String:
	var path := root.path_join(relative_path)
	var parent := ProjectSettings.globalize_path(path.get_base_dir())
	if DirAccess.make_dir_recursive_absolute(parent) != OK:
		return ""
	var image := Image.create(expected_size.x, expected_size.y, false, Image.FORMAT_RGBA8)
	if image == null or image.is_empty():
		return ""
	image.fill(Color(0.24, 0.31, 0.27, 1.0))
	image.set_pixel(0, 0, Color(0.71, 0.52, 0.33, 1.0))
	if image.save_png(path) != OK:
		return ""
	return FileAccess.get_sha256(path).to_lower()


func _cleanup(root: String, fixtures: Array) -> void:
	var directories: Array[String] = []
	for fixture in fixtures:
		var path := root.path_join(str(fixture["source_path"]))
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		var parent := path.get_base_dir()
		while parent != root and not directories.has(parent):
			directories.append(parent)
			parent = parent.get_base_dir()
	directories.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())
	for directory in directories:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(directory))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(root))


func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
	else:
		_failed.append(label)
