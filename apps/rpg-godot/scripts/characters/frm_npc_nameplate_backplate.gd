extends Panel
## Fits the existing presentation backplate to its sibling NPC name.

const MINIMUM_LABEL_WIDTH := 60.0
const SIDE_PADDING := 6.0

var _nameplate: Label


func _ready() -> void:
	_nameplate = get_parent().get_node_or_null("Nameplate") as Label
	if _nameplate == null:
		return
	if not _nameplate.minimum_size_changed.is_connected(_fit_to_name):
		_nameplate.minimum_size_changed.connect(_fit_to_name)
	call_deferred("_fit_to_name")


func _fit_to_name() -> void:
	if not is_instance_valid(_nameplate):
		return
	var font := _nameplate.get_theme_font("font")
	if font == null:
		return
	var font_size := _nameplate.get_theme_font_size("font_size")
	var text_width := font.get_string_size(_nameplate.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var label_width := maxf(MINIMUM_LABEL_WIDTH, ceilf(text_width))
	_nameplate.offset_left = -label_width * 0.5
	_nameplate.offset_right = label_width * 0.5
	offset_left = _nameplate.offset_left - SIDE_PADDING
	offset_right = _nameplate.offset_right + SIDE_PADDING
