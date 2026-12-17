class_name YardPaint
extends Node2D
## Atlas regions are in source pixels. All placement and joint coordinates
## are in the same 1280 x 800 side view as the course.

const PARTS: Texture2D = preload("foreman.png")
const PLANT: Texture2D = preload("evac.png")
const ENGINE := Rect2(14, 4, 1016, 496)
const BUMPER := Rect2(1023, 566, 436, 403)
const CRATE := Rect2(1096, 71, 414, 422)
const CELL := Rect2(424, 677, 533, 217)
const TAG := Rect2(51, 514, 319, 491)
const STEEL: Texture2D = preload("works.png")
const DECK := Rect2(24, 27, 1727, 126)
const BEAM := Rect2(25, 187, 1722, 183)
const PIER := Rect2(102, 409, 502, 452)
const KILN := Rect2(644, 373, 330, 485)
const PIPE := Rect2(1040, 427, 684, 421)
const CREW: Texture2D = preload("evacuees.png")
const WELDER := Rect2(769, 0, 367, 595)
const FITTER := Rect2(65, 0, 418, 595)
const FLASH := Rect2(1, 604, 658, 639)
const SHUTTER := Rect2(687, 619, 520, 612)
const SCENE: Texture2D = preload("witness.png")
const DOOR := Rect2(19, 3, 475, 509)
const RUN := Rect2(513, 25, 465, 480)
const PUSH := Rect2(1029, 69, 466, 434)
const HAND := Rect2(12, 585, 505, 393)
const TRIGGER := Rect2(520, 643, 500, 207)
const HOOK := Rect2(1186, 507, 180, 504)
const INK := Color("0d0e14")
const NAVY := Color("172729")
const SIDE := Color("4a5050")
const TIN := Color("a48670")
const MILK := Color("fff1cf")
const LEMON := Color("ffaf1a")
const OJ := Color("ef481c")
const RED := Color("ff261b")
const JADE := Color("57ffb4")
const WHITE := Color("fcfffe")

static var _light: GradientTexture2D


## Soft falloff shared by inspection lights, slag flares and Rivet's eye lamps.
func glow(p: Vector2, radius: Vector2, color: Color) -> void:
	if not _light:
		_light = GradientTexture2D.new()
		_light.width = 224
		_light.height = 224
		_light.fill = GradientTexture2D.FILL_RADIAL
		_light.fill_from = Vector2.ONE * .5
		_light.fill_to = Vector2(1., .5)
		var ramp := Gradient.new()
		ramp.offsets = PackedFloat32Array([0., .3, .61, 1.])
		ramp.colors = PackedColorArray(
			[WHITE, Color(WHITE, .56), Color(WHITE, .16), Color(WHITE, 0.)]
		)
		_light.gradient = ramp
	draw_texture_rect(_light, Rect2(p - radius, radius * 2.), false, color)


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
	glow(p, Vector2.ONE * r * 5., Color(c, .62))
	draw_circle(p, r, c)
	draw_circle(p, r * .66, WHITE)


func cable(a: Vector2, b: Vector2, sag: float, w: float) -> void:
	var points := PackedVector2Array()
	for i: int in 17:
		var t := i / 16.
		@warning_ignore("return_value_discarded")
		points.append(a.lerp(b, t) + Vector2.DOWN * (sag * 4. * t * (1. - t)))
	draw_polyline(points, INK, w + 2.)
	draw_polyline(points, NAVY, w)
