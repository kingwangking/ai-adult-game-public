extends "res://scripts/frm/frm_map_art.gd"
## Scene-local art consumer for the CH0002–CH0003 private town composition.
## The candidate stays opt-in and byte checked; absent/invalid art keeps the
## existing procedural map and its softened road treatment.

const TOWN_ART_LOADER := preload("res://scripts/frm/reuse/frm_private_art_trial_loader.gd")
const TOWN_ART_ENV := "OPENING_ART_TRIAL"
const TOWN_ART_ROOT_ENV := "OPENING_ART_ROOT"
const TOWN_ART_FILE := "20261029-GCH-OPEN-01-town-street-candidate-B-ART-PROVISIONAL.png"
const TOWN_ART_REPO_PATH := "docs/product/game-design/art/candidates/" + TOWN_ART_FILE
const TOWN_ART_SHA256 := "6d9e428e9c368b29921e4515c33b3d7f71e59adddca48685a6036bef2c123c90"
const TOWN_ART_SOURCE_SIZE := Vector2i(1672, 941)
const TOWN_ART_WORLD_SIZE := Vector2(1024.0, 576.0)

var _town_art_texture: Texture2D
var _town_art_attempted := false


func _load_four_map_trial() -> void:
	super._load_four_map_trial()
	_load_town_art_trial()


func _load_town_art_trial() -> void:
	if _town_art_attempted or map_id != "frm_map_qingniu_town":
		return
	_town_art_attempted = true
	if not OS.is_debug_build():
		return
	var root_override := OS.get_environment(TOWN_ART_ROOT_ENV).strip_edges()
	var relative_path := TOWN_ART_FILE if not root_override.is_empty() else TOWN_ART_REPO_PATH
	_town_art_texture = TOWN_ART_LOADER.load_enabled_png(
		TOWN_ART_ENV, relative_path, TOWN_ART_SHA256, TOWN_ART_SOURCE_SIZE, root_override
	)
	if _town_art_texture != null:
		print("FRM_OPENING_TOWN_ART_TRIAL_ACTIVE sha256=%s source=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % [
			TOWN_ART_SHA256, TOWN_ART_SOURCE_SIZE
		])
	else:
		print("FRM_OPENING_TOWN_ART_TRIAL_FALLBACK enabled=%s reason=missing_or_invalid_candidate" % (OS.get_environment(TOWN_ART_ENV) == "1"))
	queue_redraw()


func has_provisional_town_art() -> bool:
	return map_id == "frm_map_qingniu_town" and _town_art_texture != null


func _draw() -> void:
	if map_id == "frm_map_qingniu_town" and _town_art_texture != null:
		# Preserve the source image's aspect ratio (1024 / 1672); the 0.31-unit
		# vertical overscan is clipped by the map bounds instead of stretched.
		var draw_height := float(TOWN_ART_SOURCE_SIZE.y) * TOWN_ART_WORLD_SIZE.x / float(TOWN_ART_SOURCE_SIZE.x)
		var overscan := (draw_height - TOWN_ART_WORLD_SIZE.y) * 0.5
		draw_texture_rect(
			_town_art_texture,
			Rect2(Vector2(0.0, -overscan), Vector2(TOWN_ART_WORLD_SIZE.x, draw_height)),
			false
		)
		return
	super._draw()

func _draw_path(points: PackedVector2Array, color := Color("a9956b"), width := 46.0) -> void:
	if map_id != "frm_map_qingniu_town":
		super._draw_path(points, color, width)
		return
	if points.size() < 2:
		return
	var soft_edge := Color("443b30", 0.2)
	var worn_earth := Color("a89570", 0.8)
	var warm_center := Color("d1c19a", 0.2)
	draw_polyline(points, soft_edge, width + 3.0, true)
	draw_polyline(points, worn_earth, width, true)
	draw_polyline(points, warm_center, width * 0.42, true)
