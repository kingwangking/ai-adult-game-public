class_name NPSVideoStageMedia
extends NPSStageMedia
## A replaceable video payload for an NPS stage. The scene owns presentation;
## this resource owns only media identity and player-facing fallback copy.

@export var stream: VideoStream
@export_file("*.ogv", "*.tres", "*.res") var source_path: String = ""
@export_range(0.0, 3600.0, 0.1, "or_greater") var expected_duration_seconds: float = 0.0
@export_multiline var caption: String = ""
@export_multiline var fallback_copy: String = "这段演出暂时无法播放。你可以继续游戏。"
@export_multiline var reduced_motion_copy: String = "动态画面已停用。你可以继续游戏。"
@export var audio_bus: StringName = &"Master"
@export var audio_enabled: bool = true

func resolve_stream() -> VideoStream:
	if stream != null:
		return stream
	if source_path.is_empty():
		return null

	var source_file_path := _normalize_media_path(source_path)
	if not FileAccess.file_exists(source_file_path):
		return null
	if source_path.begins_with("res://") or source_path.get_extension().to_lower() in ["tres", "res"]:
		var loaded := ResourceLoader.load(source_path)
		if loaded is VideoStream:
			return loaded as VideoStream

	var file_path := _normalize_media_path(source_path)
	if not FileAccess.file_exists(file_path) or source_path.get_extension().to_lower() != "ogv":
		return null

	var theora := VideoStreamTheora.new()
	theora.file = file_path
	return theora

func resolved_source_path(resolved_stream: VideoStream) -> String:
	if not source_path.is_empty():
		return _normalize_media_path(source_path)
	if resolved_stream is VideoStreamTheora:
		var theora := resolved_stream as VideoStreamTheora
		if not theora.file.is_empty():
			return _normalize_media_path(theora.file)
	if not resolved_stream.resource_path.is_empty():
		return _normalize_media_path(resolved_stream.resource_path)
	return ""

func validation_error() -> String:
	return validation_error_for_stream(resolve_stream())

func validation_error_for_stream(resolved_stream: VideoStream) -> String:
	if usage_id.is_empty() or revision.is_empty():
		return "media_identity_missing"
	if source_scope not in ["technical-placeholder", "approved-content"]:
		return "media_scope_unknown"
	if resolved_stream == null:
		return "media_stream_missing"
	var path := resolved_source_path(resolved_stream)
	if path.is_empty():
		return "media_hash_source_missing" if not sha256.is_empty() else ""
	if not FileAccess.file_exists(path):
		return "media_file_missing"
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return "media_file_unreadable"
	var file_length := file.get_length()
	var header := file.get_buffer(4)
	file.close()
	if file_length < 128:
		return "media_file_corrupt"
	if path.get_extension().to_lower() == "ogv" and header.get_string_from_ascii() != "OggS":
		return "media_file_corrupt"
	if not sha256.is_empty():
		var actual_sha256 := FileAccess.get_sha256(path).to_lower()
		if actual_sha256.is_empty() or actual_sha256 != sha256.to_lower():
			return "media_hash_mismatch"
	return ""

static func _normalize_media_path(path: String) -> String:
	# Keep Godot URI paths virtual so the same binding resolves from an exported PCK.
	return path
