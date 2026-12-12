class_name ClashArt
extends RefCounted
## n39 impact: draws a ClashBurst in cream, ink and steel (colour law: no red, vermilion or teal;
## amber only as the heat at a spark's head). `px` is the canvas's px per metre.

const FADE_TICKS: int = 120
const LINE_IN_M: float = 2.6

static var cream: Color = PaletteTokens.shared().color(&"paper")
static var ink: Color = PaletteTokens.shared().color(&"ink")
static var steel: Color = PaletteTokens.shared().color(&"steel")
static var amber: Color = PaletteTokens.shared().color(&"amber")


static func draw(ci: CanvasItem, b: ClashBurst, px: float, tick: int) -> void:
	var age: int = tick - b.tick
	if age < 0:
		return
	if b.row.chips > 0:
		_chips(ci, b, px, age)
	if age < b.row.ring_ticks:
		_ring(ci, b, px, float(age) / b.row.ring_ticks)
	if age < b.row.lines_ticks:
		_lines(ci, b, px, float(age) / b.row.lines_ticks)
	if age < b.row.spark_ticks:
		_sparks(ci, b, px, age)
	if age < b.row.flash_ticks:
		_flare(ci, b, px, float(age) / b.row.flash_ticks)


## The clash flare: a four-point star, long across the blow, short along it, full on the contact
## frame (the frame the stop holds) and closing after.
static func _flare(ci: CanvasItem, b: ClashBurst, px: float, t: float) -> void:
	var size: float = b.row.flash_m * px * (1.0 - 0.75 * t * t)
	var across: Vector2 = b.dir.orthogonal()
	for pass_i: int in 2:
		var k: float = 1.0 if pass_i == 1 else 1.0 + 5.0 / maxf(size, 1.0)
		var pts: PackedVector2Array = PackedVector2Array()
		for i: int in 8:
			var a: float = TAU * i / 8.0
			var reach: float = 0.13 if i % 2 == 1 else (1.0 if i % 4 == 0 else 0.42)
			var v: Vector2 = across * cos(a) + b.dir * sin(a)
			@warning_ignore("return_value_discarded")
			pts.append(b.at * px + v * reach * size * k + v * (0.0 if pass_i == 1 else 2.5))
		ci.draw_colored_polygon(pts, ink if pass_i == 0 else cream)
	ci.draw_circle(b.at * px, size * 0.16, cream)


static func _sparks(ci: CanvasItem, b: ClashBurst, px: float, age: int) -> void:
	for i: int in b.row.sparks:
		var s: Vector4 = b.spark(i, age)
		if not is_finite(s.x):
			continue
		var tail: Vector2 = Vector2(s.x, s.y) * px
		var head: Vector2 = Vector2(s.z, s.w) * px
		var w: float = lerpf(5.0, 1.8, clampf(float(age) / b.row.spark_ticks, 0.0, 1.0))
		ci.draw_line(tail, head, ink, w + 3.5)
		ci.draw_line(tail, head, cream, w)
		if i % 3 == 0 and age * 2 < b.row.spark_ticks:
			ci.draw_line(head.lerp(tail, 0.35), head, amber, w)


## An ink ring leaving the contact on the ground: it thins to nothing instead of fading (a faded
## cream over ink reads as a grey smear on the asphalt).
static func _ring(ci: CanvasItem, b: ClashBurst, px: float, t: float) -> void:
	var r: float = b.row.ring_m * px * (1.0 - pow(1.0 - t, 3.0))
	var w: float = 6.0 * (1.0 - t)
	ci.draw_arc(b.ground * px, r, 0.0, TAU, 48, ink, w + 3.0 * (1.0 - t * t), true)
	ci.draw_arc(b.ground * px, r, 0.0, TAU, 48, cream, w, true)


## Focus lines: wedges pointing at the contact from outside the bodies (LINE_IN_M and out), for
## the held frame and a few ticks, so no pose or tell is under them. They pull back out, opaque.
static func _lines(ci: CanvasItem, b: ClashBurst, px: float, t: float) -> void:
	var c: Vector2 = b.at * px
	for i: int in b.row.lines:
		var u: Vector2 = Vector2.from_angle(TAU * (i + 0.6 * b.rnd(i, 8)) / b.row.lines)
		var r1: float = (LINE_IN_M + 1.3 + 1.5 * b.rnd(i, 10)) * px
		var r0: float = lerpf((LINE_IN_M + 0.5 * b.rnd(i, 9)) * px, r1, t)
		var half: Vector2 = u.orthogonal() * (3.0 + 4.0 * b.rnd(i, 11))
		var tri: PackedVector2Array = PackedVector2Array(
			[c + u * r0, c + u * r1 + half, c + u * r1 - half]
		)
		var edge: PackedVector2Array = PackedVector2Array([tri[1], tri[0], tri[2]])
		ci.draw_polyline(edge, ink, 4.0, true)
		ci.draw_colored_polygon(tri, cream)


## Plating: steel quads with an ink edge that hop out along the blow, land and stay.
static func _chips(ci: CanvasItem, b: ClashBurst, px: float, age: int) -> void:
	var alpha: float = b.chip_alpha(age, FADE_TICKS)
	if alpha <= 0.0:
		return
	for i: int in b.row.chips:
		var c: Vector4 = b.chip(i, age)
		var ground: Vector2 = Vector2(c.x, c.y) * px
		var size: float = (0.13 + 0.16 * b.rnd(i, 12)) * px
		if c.z > 0.02:
			ci.draw_circle(ground, size * 0.7, Color(ink, 0.3 * alpha))
		var mid: Vector2 = ground - Vector2(0.0, c.z * px)
		var pts: PackedVector2Array = PackedVector2Array()
		for corner: int in 4:
			var a: float = c.w + TAU * corner / 4.0 + 0.5 * b.rnd(i * 4 + corner, 13)
			var squash: Vector2 = Vector2(1.0, 0.62 + 0.3 * b.rnd(i, 14))
			@warning_ignore("return_value_discarded")
			pts.append(mid + Vector2.from_angle(a) * size * squash)
		ci.draw_colored_polygon(pts, Color(steel.lerp(cream, 0.25 * b.rnd(i, 15)), alpha))
		@warning_ignore("return_value_discarded")
		pts.append(pts[0])
		ci.draw_polyline(pts, Color(ink, alpha), 2.5, true)
