extends RefCounted
## Shared syntactic and placement checks; map-specific identities remain elsewhere.

static func validation_error(rows: Array[Dictionary]) -> String:
	var ids: Dictionary = {}
	for row: Dictionary in rows:
		if not row.get("id") is String: return "id_type_invalid"
		var id: String = row.id
		if not id.is_valid_identifier() or ids.has(id): return "id_invalid_or_duplicate:" + id
		ids[id] = true
		var position: Variant = row.get("position")
		if not position is Vector2 or not position.is_finite() \
			or not FRMWorldGeometry.PLAYABLE_BOUNDS.has_point(position): return "position_invalid:" + id
	return ""
