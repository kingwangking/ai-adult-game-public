class_name NPSStageMedia
extends Resource
## Authored local presentation input; never contains a Host business plan.
@export var usage_id: String = ""
@export var revision: String = "1"
@export var edition_caption: String = ""
@export var accent: Color = Color("c8ad78")
@export var texture: Texture2D
@export var expected_texture_size: Vector2i = Vector2i.ZERO
@export_enum("none", "paper_overlay") var texture_role: String = "none"
@export var sha256: String = ""
@export var source_scope: String = "technical-placeholder"

func validation_error() -> String:
	if usage_id.is_empty() or revision.is_empty():
		return "media_identity_missing"
	if source_scope != "technical-placeholder" and source_scope != "approved-content":
		return "media_scope_unknown"
	if texture_role not in ["none", "paper_overlay"]:
		return "media_role_unknown"
	if expected_texture_size.x < 0 or expected_texture_size.y < 0 \
		or ((expected_texture_size.x == 0) != (expected_texture_size.y == 0)):
		return "media_dimensions_invalid"
	if texture_role == "paper_overlay" and texture == null:
		return "media_texture_missing"
	if expected_texture_size != Vector2i.ZERO:
		if texture == null:
			return "media_texture_missing"
		if Vector2i(texture.get_size()) != expected_texture_size:
			return "media_dimensions_mismatch"
	if not sha256.is_empty():
		if texture == null or texture.resource_path.is_empty():
			return "media_hash_source_missing"
		# Imported resources may be remapped in the PCK. The input preflight
		# verifies source bytes before export; packaged assets use the frozen PCK.
		if FileAccess.file_exists(texture.resource_path) and FileAccess.get_sha256(texture.resource_path).to_lower() != sha256.to_lower():
			return "media_hash_mismatch"
	return ""
