class_name YardPaint
extends Node2D
## Atlas regions are in source pixels. All placement and joint coordinates
## are in the same 1280 x 800 side view as the course.

const PARTS: Texture2D = preload("rivet.png")
const PLANT: Texture2D = preload("props.png")
const TRANSIT: Texture2D = preload("transit.png")
const CRANE := Rect2(28, 38, 786, 545)
const PLANE := Rect2(842, 180, 656, 328)
const SHIP := Rect2(27, 650, 752, 284)
const ENGINE := Rect2(814, 653, 698, 294)
const STEEL: Texture2D = preload("steel.png")
const BUMPER := Rect2(94, 123, 459, 404)
const CRATE := Rect2(702, 101, 454, 430)
const BLOCK := Rect2(35, 660, 564, 539)
const CELL := Rect2(820, 694, 236, 423)
const DECK := Rect2(21, 42, 1734, 138)
const BEAM := Rect2(17, 245, 1743, 167)
const PIER := Rect2(408, 452, 295, 402)
const BRACE := Rect2(906, 450, 476, 404)
const INK := Color("101c3b")
const NAVY := Color("243355")
const SIDE := Color("3c537e")
const TIN := Color("7c96b5")
const MILK := Color("fff1cf")
const LEMON := Color("ffb711")
const OJ := Color("ed6621")
const RED := Color("ed4523")
const JADE := Color("49f6df")
const WHITE := Color("fcfffe")


func art(
	atlas: Texture2D, source: Rect2, center: Vector2, s: Vector2, tint: Color = Color.WHITE
) -> void:
	draw_texture_rect_region(atlas, Rect2(center - s * .5, s), source, tint)


func poly(p: PackedVector2Array, c: Color) -> void:
	draw_colored_polygon(p, c)


func rule(a: Vector2, b: Vector2, c: Color, w: float) -> void:
	draw_line(a, b, c, w)


func beam(a: Vector2, b: Vector2, c: Color, w: float) -> void:
	var n := (a - b).normalized().orthogonal()
	rule(a, b, INK, w + 3.)
	rule(a, b, c, w)
	if w >= 5.:
		var shine := n * signf(n.y) * w * .36
		rule(a - shine, b - shine, c.lightened(.47), w * .178)
		rule(a + shine, b + shine, c.darkened(.32), w * .18)


func bolt(p: Vector2, r: float) -> void:
	draw_circle(p, r + 1.6, INK)
	draw_circle(p, r, SIDE)
	draw_circle(p - Vector2.ONE * r * .21, r * .79, TIN)
	draw_arc(p, r * .75, PI * 1.14, PI * 1.78, 8, MILK, 1.35)


func block(r: Rect2, k: float, c: Color) -> void:
	k = minf(k, minf(r.size.x, r.size.y) * .46)
	var a := r.position
	var b := r.end
	var corners := PackedVector2Array(
		[
			a + Vector2(k, 0),
			Vector2(b.x - k, a.y),
			Vector2(b.x, a.y + k),
			b - Vector2(0, k),
			b - Vector2(k, 0),
			Vector2(a.x + k, b.y),
			Vector2(a.x, b.y - k),
			a + Vector2(0, k)
		]
	)
	poly(corners, c)
	@warning_ignore("return_value_discarded")
	corners.append(corners[0])
	draw_polyline(corners, INK, 2.)
	rule(corners[0] + Vector2.DOWN * 2., corners[1] + Vector2.DOWN * 2., c.lightened(.38), 2.)


func lamp(p: Vector2, r: float, c: Color) -> void:
	for j: int in 4:
		draw_circle(p, r * (3.46 - .61 * j), Color(c, .051 + .027 * j))
	draw_circle(p, r, c)
	draw_circle(p, r * .66, WHITE)


func seal(p: Vector2, size: float, lit: bool) -> void:
	draw_set_transform(p, -.085, Vector2.ONE * size)
	if lit:
		draw_circle(Vector2.ZERO, 19., Color(LEMON, .26))
	block(Rect2(-13., -9., 26., 18.), 2.5, LEMON if lit else SIDE)
	for s: float in [-1., 1.]:
		rule(Vector2(s * 12., -7.), Vector2(0., 2.), INK, 2.8)
		rule(Vector2(s * 12., -8.), Vector2(0., 1.), MILK if lit else TIN, 1.65)
	draw_set_transform(Vector2.ZERO)


func cable(a: Vector2, b: Vector2, sag: float, w: float) -> void:
	var points := PackedVector2Array()
	for i: int in 17:
		var t := i / 16.
		@warning_ignore("return_value_discarded")
		points.append(a.lerp(b, t) + Vector2.DOWN * (sag * 4. * t * (1. - t)))
	draw_polyline(points, INK, w + 2.)
	draw_polyline(points, NAVY, w)
