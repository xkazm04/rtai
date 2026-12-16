extends YardPaint
## A swept crescent grows out of the trailing boot. The edge follows
## the angle of the cable. Width and spark speed are bounded in screen pixels.

const BRASS := Color("ff9e1d")
const FLARE := Color("fff3bc")


func crescent(f: YardRunner) -> void:
	var age := smoothstep(0., 15., f.line.frames)
	if age < .015:
		return
	var angle := clampf(-f.line.angle * .38 - .09, -.35, .29)
	var shoe := f.p + Vector2(-14., -10.)
	draw_set_transform(shoe, angle, Vector2.ONE * age)
	var palette := JADE if f.line.angle >= f.line.SNAP else LEMON
	_stroke(26., 0., Color(OJ, .155))
	_stroke(15., 0., Color(OJ, .55))
	_stroke(10., 0., palette)
	_stroke(6., 0., FLARE)
	_stroke(2.6, -.5, WHITE)
	_stroke(2.5, -9., Color(palette, .84))
	_stroke(1.3, 9., Color(WHITE, .74))
	for i: int in 18:
		var u := fposmod(i * .262 + f.tick * .026, 1.)
		var target := _edge(u)
		var drift := Vector2(-6., (7. + 34. * u) * sin(i * 11.74))
		var at := target + drift
		var span := 3.2 + 5.4 * cos(i * 5.37)
		var dir := Vector2(-1., .51 - 2.1 * u)
		var color := MILK if i % 2 else palette
		rule(at, at + dir * span, Color(color, 1. - u * .49), 1.2 + (1. - u))
		if i % 6 == 0:
			rule(at + Vector2.UP * 4., at + Vector2.DOWN * 4., WHITE, 1.3)
			rule(at + Vector2.LEFT * 4., at + Vector2.RIGHT * 4., WHITE, 1.3)
	draw_set_transform(Vector2.ZERO)


func _stroke(width: float, shift: float, c: Color) -> void:
	var out := PackedVector2Array()
	for sign_y: float in [-1., 1.]:
		for i: int in 14:
			var u := (i / 14.) if sign_y < 0. else (1. - i / 14.)
			var amount := sin(u * PI)
			var p := _edge(u)
			p.y += amount * (shift + sign_y * width * (1. - .6 * u))
			@warning_ignore("return_value_discarded")
			out.append(p)
	poly(out, c)


func _edge(u: float) -> Vector2:
	return Vector2(-153. * u, 22. * sin(PI * u) - 76. * u * u * u)


func shock(point: Vector2, u: float, c: Color) -> void:
	draw_set_transform(point, 0., Vector2(1., .69))
	draw_arc(Vector2.ZERO, 19. + u * 93., 0., TAU, 32, Color(c, (1. - u) * .5), 14. - 10. * u)
	draw_arc(Vector2.ZERO, 19. + u * 93., 0., TAU, 32, Color(MILK, 1. - u), 5. - 4. * u)
	for i: int in 7:
		var d := Vector2.RIGHT.rotated((i + .28) * TAU / 7.)
		var p := d * (41. + u * 94.)
		rule(p, p + d * 24. * (1. - u), Color(c, 1. - u), 3.)
	draw_set_transform(Vector2.ZERO)
