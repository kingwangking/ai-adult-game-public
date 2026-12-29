class_name FRMPrivateArtBundleLoader
extends RefCounted
## Loads an opt-in map art layer set as one all-or-nothing bundle.
##
## Call with one selected map's existing layer definitions (for example,
## FRMMapArt.POOL_RAVINE_MATERIAL_TRIAL_ASSETS[map_id]), the caller's asset
## root, and its opt-in flag. An empty result means the caller should keep its
## current procedural/previous-art fallback. The caller still owns asset roots,
## environment flags, draw order, world rectangles, collision, and fallback.
## FRMMapArt migration examples:
## var map_layers := load_bundle(POOL_RAVINE_MATERIAL_TRIAL_ASSETS[map_id], root, enabled)
## var village_layers := load_bundle(VILLAGE_MATERIAL_TRIAL_ASSETS, root, enabled)
## Each definition entry keeps FRMPrivateArtLoader's [path, sha256, size]
## contract; no second byte/hash decoder lives here.

const PRIVATE_ART_LOADER := preload("res://scripts/frm/frm_private_art_loader.gd")


static func load_bundle(entries: Dictionary, root: String, enabled: bool = true) -> Dictionary:
	if not enabled or entries.is_empty():
		return {}

	var textures: Dictionary = {}
	for layer_name in entries:
		var definition: Variant = entries[layer_name]
		if not definition is Array or definition.size() != 3 or not definition[2] is Vector2i:
			return {}
		var relative_path := str(definition[0])
		var expected_sha256 := str(definition[1]).to_lower()
		var expected_size: Vector2i = definition[2]
		if relative_path.is_empty() or expected_sha256.is_empty():
			return {}
		var texture: Texture2D = PRIVATE_ART_LOADER.load_png(
			root.path_join(relative_path), expected_sha256, expected_size
		)
		if texture == null:
			return {}
		textures[str(layer_name)] = texture
	return textures
