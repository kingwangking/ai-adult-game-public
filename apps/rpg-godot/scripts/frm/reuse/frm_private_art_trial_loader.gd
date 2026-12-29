class_name FRMPrivateArtTrialLoader
extends RefCounted
## Loads one explicitly enabled, byte-checked internal art trial.
## The caller keeps its own fallback, cue mapping, and status reporting.

const PRIVATE_ART_LOADER := preload("res://scripts/frm/frm_private_art_loader.gd")


static func load_enabled_png(
	environment_key: String,
	relative_path: String,
	expected_sha256: String,
	expected_size: Vector2i,
	root_override: String = ""
) -> Texture2D:
	if environment_key.is_empty() or OS.get_environment(environment_key) != "1":
		return null
	if relative_path.is_empty() or expected_sha256.is_empty() or expected_size.x <= 0 or expected_size.y <= 0:
		return null

	var path := _resolve_path(relative_path, root_override)
	return PRIVATE_ART_LOADER.load_png(path, expected_sha256, expected_size)


static func _resolve_path(relative_path: String, root_override: String) -> String:
	if not root_override.is_empty():
		return root_override.path_join(relative_path)
	if OS.has_feature("editor"):
		return "res://" + relative_path
	return OS.get_executable_path().get_base_dir().path_join(relative_path)
