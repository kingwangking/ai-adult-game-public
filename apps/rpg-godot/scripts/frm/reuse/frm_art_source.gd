class_name FRMArtSource
extends Resource
## Declarative byte identity only. It cannot authorize private art or Host work.
const PNG_LOADER := preload("res://scripts/frm/frm_private_art_loader.gd")
enum RootKind { OPENING, WALK, PROJECT_LOCAL }

@export var source_id: StringName = &""
@export var schema_version := 1
@export var source_scope := "ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL"
@export var file_name := ""
@export var sha256 := ""
@export var source_size := Vector2i.ZERO
@export var root_kind: RootKind = RootKind.OPENING

func validation_error() -> String:
	if schema_version != 1: return "schema_version_unsupported"
	if String(source_id).strip_edges().is_empty(): return "source_id_missing"
	if source_scope != "ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL": return "source_scope_unsupported"
	if file_name.is_empty() or file_name != file_name.strip_edges() or file_name.contains(":") \
		or file_name.contains("\\") or file_name.begins_with("/"):
		return "file_name_unsafe"
	for segment in file_name.split("/"):
		if segment in ["", ".", ".."] or segment != segment.strip_edges() or segment.ends_with("."):
			return "file_name_unsafe"
		for character in segment:
			if character.unicode_at(0) < 32 or character.unicode_at(0) == 127: return "file_name_unsafe"
	if not file_name.to_lower().ends_with(".png"): return "file_name_requires_png"
	var pattern := RegEx.new()
	pattern.compile("^[a-fA-F0-9]{64}$")
	if pattern.search(sha256) == null: return "sha256_invalid"
	if source_size.x <= 0 or source_size.y <= 0: return "source_size_invalid"
	if root_kind not in RootKind.values(): return "root_kind_unsupported"
	return ""

func resolved_path() -> String:
	if not validation_error().is_empty(): return ""
	if root_kind == RootKind.PROJECT_LOCAL:
		var local := "res://local/art_trials/" + file_name
		return local if OS.has_feature("editor") or FileAccess.file_exists(local) else OS.get_executable_path().get_base_dir().path_join("local/art_trials").path_join(file_name)
	var root := OS.get_environment("OPENING_ART_ROOT")
	if root_kind == RootKind.WALK:
		var explicit := OS.get_environment("OPENING_WALK_ART_ROOT")
		if not explicit.is_empty(): return explicit.path_join(file_name)
		if root.is_empty() or not FileAccess.file_exists(root.path_join(file_name)):
			root = ProjectSettings.globalize_path("res://local/art_trials") if OS.has_feature("editor") \
				else OS.get_executable_path().get_base_dir().path_join("local/art_trials")
	return root.path_join(file_name) if not root.is_empty() else ""

static func sha_matches(path: String, expected: String) -> bool:
	return not path.is_empty() and not expected.is_empty() and FileAccess.file_exists(path) \
		and FileAccess.get_sha256(path).to_lower() == expected.to_lower()

func load_enabled_texture() -> Texture2D:
	# Consumers cannot turn a Resource's scope string into approval or a release flag.
	if not OS.is_debug_build() or OS.get_environment("OPENING_ART_TRIAL") != "1": return null
	var error := validation_error()
	if not error.is_empty():
		print("FRM_ART_SOURCE_FALLBACK id=%s field=%s hint=repair_source_contract" % [source_id, error])
		return null
	var checked := PNG_LOADER.load_png_checked(resolved_path(), sha256.to_lower(), source_size)
	if not String(checked.error).is_empty():
		print("FRM_ART_SOURCE_FALLBACK id=%s field=%s reason=%s hint=restore_verified_input" % [source_id, checked.field, checked.error])
	return checked.texture
