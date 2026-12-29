extends Control
## Small local samples of the route strokes drawn by FRMExplorationMap.

enum PathKind { PRIMARY, ALTERNATE, APPROACH, INTERACTION }

@export var path_kind: PathKind = PathKind.PRIMARY


func _draw() -> void:
	var start := Vector2(2.0, size.y * 0.5)
	var finish := Vector2(size.x - 2.0, size.y * 0.5)
	match path_kind:
		PathKind.PRIMARY:
			draw_line(start, finish, Color(0.08, 0.12, 0.10, 0.88), 8.0, true)
			draw_line(start, finish, Color("9e8965"), 5.0, true)
			draw_line(start, finish, Color("d7bd82"), 1.5, true)
		PathKind.ALTERNATE:
			draw_line(start, finish, Color(0.08, 0.12, 0.10, 0.88), 8.0, true)
			draw_line(start, finish, Color("798b79"), 5.0, true)
			draw_line(start, finish, Color("a5c1ac"), 1.25, true)
			draw_dashed_line(start, finish, Color("e5e5c8", 0.74), 1.0, 3.0)
		PathKind.APPROACH:
			draw_line(start, finish, Color(0.11, 0.16, 0.13, 0.78), 6.0, true)
			draw_dashed_line(start, finish, Color("c4b58e", 0.82), 3.5, 3.5)
		PathKind.INTERACTION:
			var center := size * 0.5
			draw_circle(center, 5.5, Color("dfbb70"))
			draw_arc(center, 5.5, 0.0, TAU, 24, Color("ffe4a4"), 1.0, true)
			draw_string_outline(ThemeDB.fallback_font, center + Vector2(-2.4, 2.8), "E", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 6, 1, Color("172019"))
			draw_string(ThemeDB.fallback_font, center + Vector2(-2.4, 2.8), "E", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 6, Color("fff4dc"))
