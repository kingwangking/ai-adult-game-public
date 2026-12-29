class_name FRMArtSurface
extends Node2D
## Scene-local presentation input. No collision, Host, Save, or registration ownership.
@export var source: FRMArtSource
@export var display_rect := Rect2(0, 0, 1024, 576)
var _texture: Texture2D
var _usable := false

static func mount_presentation(parent: Node, packed: PackedScene) -> Node2D:
	if packed == null or not ClassDB.is_parent_class(SceneContractRead.node_type(packed, NodePath(".")), &"Node2D"):
		return null
	var presentation := packed.instantiate() as Node2D
	if presentation == null: return null
	presentation.name = "OpeningMapPresentation"
	parent.add_child(presentation)
	return presentation

static func input_error(input: FRMArtSource, rect: Rect2) -> String:
	if not rect.position.is_finite() or not rect.size.is_finite() or rect.size.x <= 0 or rect.size.y <= 0:
		return "display_rect_invalid"
	if input == null: return "source_missing"
	return input.validation_error()

func _ready() -> void:
	var error := input_error(source, display_rect)
	_usable = error.is_empty()
	if _usable: _texture = source.load_enabled_texture()
	else: print("FRM_ART_SURFACE_FALLBACK field=%s hint=repair_source_or_display_rect" % error)
	queue_redraw()

func _draw() -> void:
	if not _usable: return
	if _texture != null: draw_texture_rect(_texture, display_rect, false)
	else: draw_rect(display_rect, Color("75836b"))

func _exit_tree() -> void:
	_texture = null
