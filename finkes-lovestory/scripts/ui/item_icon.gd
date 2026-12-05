class_name ItemIcon
extends Control
## Vektor-Icons für Inventargegenstände (prozedural gezeichnet, keine Fremdgrafiken).

var item_id := ""


func _draw() -> void:
	var s := size
	var c := s / 2.0
	var u := minf(s.x, s.y) / 64.0
	match item_id:
		"water_bottle":
			draw_rect(Rect2(c + Vector2(-9, -16) * u, Vector2(18, 34) * u), Color("#4aa3c9"))
			draw_rect(Rect2(c + Vector2(-6, -22) * u, Vector2(12, 7) * u), Color("#2b2f33"))
			draw_rect(Rect2(c + Vector2(-9, -4) * u, Vector2(18, 8) * u), Color("#d8eef6"))
		"leash":
			draw_arc(c + Vector2(0, -12) * u, 9 * u, 0, TAU, 24, Color("#c0392b"), 4 * u)
			draw_line(c + Vector2(0, -3) * u, c + Vector2(0, 18) * u, Color("#c0392b"), 4 * u)
			draw_rect(Rect2(c + Vector2(-4, 16) * u, Vector2(8, 7) * u), Color("#b0b3b8"))
		"long_leash":
			for i in 3:
				draw_arc(c, (8 + i * 6) * u, 0.3, TAU - 0.3, 24, Color("#e67e22"), 3 * u)
		"sunglasses":
			draw_circle(c + Vector2(-11, 0) * u, 8 * u, Color("#1d2a2a"))
			draw_circle(c + Vector2(11, 0) * u, 8 * u, Color("#1d2a2a"))
			draw_line(c + Vector2(-3, -2) * u, c + Vector2(3, -2) * u, Color("#18181a"), 3 * u)
			draw_circle(c + Vector2(-14, -3) * u, 2 * u, Color("#ffffff55"))
		"car_key":
			draw_arc(c + Vector2(-8, 0) * u, 8 * u, 0, TAU, 20, Color("#c9c9c9"), 4 * u)
			draw_rect(Rect2(c + Vector2(-2, -3) * u, Vector2(22, 6) * u), Color("#c9c9c9"))
			draw_rect(Rect2(c + Vector2(12, 3) * u, Vector2(3, 5) * u), Color("#c9c9c9"))
			draw_rect(Rect2(c + Vector2(17, 3) * u, Vector2(3, 4) * u), Color("#c9c9c9"))
		"treats", "memory_treat":
			draw_rect(Rect2(c + Vector2(-12, -14) * u, Vector2(24, 30) * u), Color("#b5835a"))
			draw_rect(Rect2(c + Vector2(-12, -18) * u, Vector2(24, 6) * u), Color("#8c5f3b"))
			_bone(c + Vector2(0, 2) * u, u, Color("#f3e2c0"))
			if item_id == "memory_treat":
				_star(c + Vector2(15, -15) * u, u)
		"memory_map":
			var pts := PackedVector2Array([c + Vector2(-20, -14) * u, c + Vector2(-6, -18) * u, c + Vector2(6, -14) * u, c + Vector2(20, -18) * u,
				c + Vector2(20, 16) * u, c + Vector2(6, 20) * u, c + Vector2(-6, 16) * u, c + Vector2(-20, 20) * u])
			draw_colored_polygon(pts, Color("#e9dcb8"))
			draw_circle(c + Vector2(-8, 0) * u, 6 * u, Color("#6f8f4a"))
			draw_circle(c + Vector2(4, 6) * u, 5 * u, Color("#6f8f4a"))
			draw_line(c + Vector2(-18, 10) * u, c + Vector2(16, -8) * u, Color("#a0522d"), 2 * u)
			draw_circle(c + Vector2(10, -5) * u, 3 * u, Color("#c0392b"))
			_star(c + Vector2(15, -15) * u, u)
		"memory_chat":
			draw_circle(c + Vector2(-4, -2) * u, 15 * u, Color("#7fbf8f"))
			draw_colored_polygon(PackedVector2Array([c + Vector2(-14, 8) * u, c + Vector2(-20, 18) * u, c + Vector2(-6, 12) * u]), Color("#7fbf8f"))
			draw_circle(c + Vector2(-10, -2) * u, 2.4 * u, Color.WHITE)
			draw_circle(c + Vector2(-4, -2) * u, 2.4 * u, Color.WHITE)
			draw_circle(c + Vector2(2, -2) * u, 2.4 * u, Color.WHITE)
			_star(c + Vector2(15, -15) * u, u)
		_:
			draw_circle(c, 14 * u, Color("#cccccc"))


func _bone(p: Vector2, u: float, col: Color) -> void:
	draw_rect(Rect2(p + Vector2(-8, -2.5) * u, Vector2(16, 5) * u), col)
	for sx: int in [-1, 1]:
		draw_circle(p + Vector2(8 * sx, -2.5) * u, 3 * u, col)
		draw_circle(p + Vector2(8 * sx, 2.5) * u, 3 * u, col)


func _star(p: Vector2, u: float) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var r := (6.0 if i % 2 == 0 else 2.6) * u
		var a := -PI / 2 + i * PI / 5
		pts.append(p + Vector2(cos(a), sin(a)) * r)
	draw_colored_polygon(pts, Color("#f2b35b"))
