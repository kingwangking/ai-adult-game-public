extends RefCounted
## Creates the small, consistently laid-out controls repeated by authored NPS stages.

static func add_label(
	parent: Control,
	node_name: String,
	text: String,
	at: Vector2,
	dimensions: Vector2,
	font_size: int,
	font_color: Color
) -> Label:
	var label := Label.new()
	label.name = node_name
	label.position = at
	label.size = dimensions
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", font_color)
	parent.add_child(label)
	return label


static func add_button(
	parent: Control,
	node_name: String,
	text: String,
	at: Vector2,
	dimensions: Vector2,
	font_size: int
) -> Button:
	var button := Button.new()
	button.name = node_name
	button.position = at
	button.size = dimensions
	button.text = text
	button.add_theme_font_size_override("font_size", font_size)
	parent.add_child(button)
	return button
