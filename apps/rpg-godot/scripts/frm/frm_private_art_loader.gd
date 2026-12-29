class_name FRMPrivateArtLoader
extends RefCounted
## Byte-checked PNG loader for explicit internal art trials. Consumers own
## their enable flags, layer placement, and fallback behavior.

static func load_png(path: String, expected_sha256: String, expected_size: Vector2i) -> Texture2D:
	return load_png_checked(path, expected_sha256, expected_size).texture

static func load_png_checked(path: String, expected_sha256: String, expected_size: Vector2i) -> Dictionary:
	var checked := inspect_png(path, expected_sha256, expected_size)
	return {"texture": ImageTexture.create_from_image(checked.image) if checked.image != null else null, "field": checked.field, "error": checked.error}

static func inspect_png(path: String, expected_sha256: String, expected_size: Vector2i) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"image": null, "field": "file_name", "error": "file_missing", "sha256": "", "source_size": []}
	# Hash and decode one immutable byte buffer, rather than checking A and
	# reopening a path that an upstream producer could replace with B.
	var bytes := FileAccess.get_file_as_bytes(path)
	var hashing := HashingContext.new()
	if bytes.is_empty() or hashing.start(HashingContext.HASH_SHA256) != OK:
		return {"image": null, "field": "file_name", "error": "file_unreadable", "sha256": "", "source_size": []}
	hashing.update(bytes)
	var digest := hashing.finish().hex_encode()
	var checked := {"image": null, "field": "", "error": "", "sha256": digest, "source_size": [], "bytes": bytes.size()}
	if digest != expected_sha256.to_lower():
		checked.field = "sha256"
		checked.error = "hash_mismatch"
		return checked
	var image := Image.new()
	if image.load_png_from_buffer(bytes) != OK:
		checked.field = "file_name"
		checked.error = "png_decode_failed"
		return checked
	checked.source_size = [image.get_width(), image.get_height()]
	if image.get_size() != expected_size:
		checked.field = "source_size"
		checked.error = "dimensions_mismatch"
		return checked
	checked.image = image
	return checked
