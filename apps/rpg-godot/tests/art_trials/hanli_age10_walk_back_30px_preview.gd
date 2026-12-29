extends Node2D

const WALK: SpriteFrames = preload("res://resources/art_trials/hanli-age10-walk-back-candidate-a-ART-PROVISIONAL.tres")
const FRAME_CANVAS := Vector2(318.0, 699.0)
const DISPLAY_HEIGHT := 30.0
const PREVIEW_SIZE := Vector2(640.0, 360.0)
const FOOT_ANCHOR_OFFSET := Vector2(0.0, -FRAME_CANVAS.y / 2.0)

var _loop: AnimatedSprite2D


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, PREVIEW_SIZE), Color("777d78"), true)
	draw_line(Vector2(32.0, 150.0), Vector2(608.0, 150.0), Color("e8e4d8"), 1.0, true)
	draw_line(Vector2(32.0, 285.0), Vector2(608.0, 285.0), Color("d9c87c"), 1.0, true)


func _ready() -> void:
	var display_scale := DISPLAY_HEIGHT / FRAME_CANVAS.y
	for frame_index in range(WALK.get_frame_count(&"walk_back")):
		var still_frame := Sprite2D.new()
		still_frame.texture = WALK.get_frame_texture(&"walk_back", frame_index)
		still_frame.centered = true
		still_frame.offset = FOOT_ANCHOR_OFFSET
		still_frame.scale = Vector2.ONE * display_scale
		still_frame.position = Vector2(80.0 + frame_index * 160.0, 150.0)
		add_child(still_frame)

		var frame_label := Label.new()
		frame_label.text = "f%d" % frame_index
		frame_label.position = Vector2(72.0 + frame_index * 160.0, 95.0)
		frame_label.add_theme_color_override("font_color", Color("f7f3e8"))
		frame_label.add_theme_font_size_override("font_size", 12)
		add_child(frame_label)

	var title := Label.new()
	title.text = "30px LOGICAL FRAME CHECK / ATLAS + MARGIN"
	title.position = Vector2(160.0, 50.0)
	title.add_theme_color_override("font_color", Color("f7f3e8"))
	title.add_theme_font_size_override("font_size", 14)
	add_child(title)

	var loop_title := Label.new()
	loop_title.text = "ANIMATEDSPRITE2D LOOP: 4 FRAMES @ 6 FPS"
	loop_title.position = Vector2(175.0, 200.0)
	loop_title.add_theme_color_override("font_color", Color("f7f3e8"))
	loop_title.add_theme_font_size_override("font_size", 12)
	add_child(loop_title)

	_loop = AnimatedSprite2D.new()
	_loop.name = "AnimatedWalkBack30px"
	_loop.sprite_frames = WALK
	_loop.animation = &"walk_back"
	_loop.centered = true
	_loop.offset = FOOT_ANCHOR_OFFSET
	_loop.scale = Vector2.ONE * display_scale
	_loop.position = Vector2(320.0, 285.0)
	add_child(_loop)
	_loop.play()
