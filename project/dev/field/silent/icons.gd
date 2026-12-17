extends RefCounted
## Brush signs in a 36px box. The command label always accompanies the sign.


static func draw(h: SilentHUD06, p: Vector2, i: int, c: Color) -> void:
	match i:
		0:
			h.draw_arc(p, 12., .0, TAU, 22, c, 2.7, true)
			for k: int in 4:
				var aim: Vector2 = Vector2.from_angle(k * PI * .5)
				h.draw_line(p + aim * 7., p + aim * 17., c, 2.7, true)
			h.draw_circle(p, 2.7, c, true, -1., true)
		1:
			_eye(h, p, c)
		2:
			for n: int in 3:
				var r: float = n * 5.2 + 5.9
				for axis: float in [0., PI]:
					h.draw_arc(p, r, axis - .672, axis + .672, 8, c, 2.2, true)
			h.draw_circle(p, 2.71, c, true, -1., true)
		3:
			_screen(h, p, c)
		4:
			for x: int in [-8, 6]:
				h.draw_polyline(
					[p + Vector2(x - 5, -12), p + Vector2(x + 4, .0), p + Vector2(x - 6, 12.)],
					c,
					5.,
					true
				)


static func _eye(h: SilentHUD06, p: Vector2, c: Color) -> void:
	var eye := PackedVector2Array()
	for i: int in 19:
		var t: float = (i % 9) / 9.
		var sign_y: float = -1. if i < 9 or i == 18 else 1.
		@warning_ignore("return_value_discarded")
		eye.append(p + Vector2(sign_y * (17. - t * 34.), sin(PI * t) * 10.1 * sign_y))
	h.draw_polyline(eye, c, 2.4, true)
	h.draw_circle(p, 6., c, true, -1., true)
	h.draw_circle(p + Vector2(-1., -2.), 2.34, h.NIGHT, true, -1., true)


static func _screen(h: SilentHUD06, p: Vector2, c: Color) -> void:
	var rect := Rect2(p + Vector2(-14., -11.), Vector2(28., 21.))
	h.draw_rect(rect, c, false, 2.5, true)
	h.draw_polyline(
		[p + Vector2(-8., -6.), p + Vector2(-3., -.9), p + Vector2(-8., 4.)], c, 2.8, true
	)
	h.draw_line(p + Vector2(0., 4.), p + Vector2(8., 4.), c, 2., true)
	h.draw_line(p + Vector2(-10., 14.), p + Vector2(8., 14.), c, 2.5, true)
