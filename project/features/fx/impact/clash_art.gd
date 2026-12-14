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
	if age < b.row.ring_ticks and not (b.ring_cut or ImpactN40.quiet_ring(b.row.id)):  # n40
		_ring(ci, b, px, float(age) / b.row.ring_ticks)
	if age < b.row.lines_ticks:
		_lines(ci, b, px, float(age) / b.row.lines_ticks)
	if age < b.row.spark_ticks:
		_sparks(ci, b, px, age)
	if age < b.row.flash_ticks and (b.cut_tick < 0 or tick < b.cut_tick):  # n40: handed over
		_flare(ci, b, px, float(age) / b.row.flash_ticks)


## Resting plating lies on the street: over the bodies' cast shadows, under every body (on film
## the pieces of a long duel were drawn on top of the boss and of Rivet as they walked over them).
static func under_bodies(ground: Node2D) -> void:
	ground.z_as_relative = false
	ground.z_index = RenderLayers.z(&"actors") - 1 + RigDepthSort.ground_dz()


## One flat shape of three or four corners (no triangulation, no antialiasing: a frame can hold
## hundreds; draw_colored_polygon and an antialiased polyline cost 5 ms for 28 bursts).
static func shape(ci: CanvasItem, pts: PackedVector2Array, col: Color) -> void:
	var cols: PackedColorArray = PackedColorArray()
	@warning_ignore("return_value_discarded")
	cols.resize(pts.size())
	cols.fill(col)
	ci.draw_primitive(pts, cols, PackedVector2Array())


## `pts` pushed out from their centre by `by` px: the ink edge under a cream or steel shape.
static func grown(pts: PackedVector2Array, by: float) -> PackedVector2Array:
	var mid: Vector2 = Vector2.ZERO
	for p: Vector2 in pts:
		mid += p / pts.size()
	var out: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in pts:
		@warning_ignore("return_value_discarded")
		out.append(p + (p - mid).normalized() * by)
	return out


## The clash flare: a four-point star (two crossed diamonds), long across the blow, short along
## it, full on the contact frame (the frame the stop holds) and closing after.
static func _flare(ci: CanvasItem, b: ClashBurst, px: float, t: float) -> void:
	var size: float = b.row.flash_m * px * (1.0 - 0.75 * t * t)
	var c: Vector2 = b.at * px
	var long: Vector2 = b.dir.orthogonal() * size
	var short: Vector2 = b.dir * size
	var wide: PackedVector2Array = PackedVector2Array(
		[c + long, c + short * 0.17, c - long, c - short * 0.17]
	)
	var tall: PackedVector2Array = PackedVector2Array(
		[c + short * 0.45, c + long * 0.15, c - short * 0.45, c - long * 0.15]
	)
	shape(ci, grown(wide, 3.5), ink)
	shape(ci, grown(tall, 3.5), ink)
	shape(ci, wide, cream)
	shape(ci, tall, cream)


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
## cream over ink reads as a grey smear on the asphalt). A row with ring_arc under a whole turn
## draws only the front that leaves along the blow, and only for a contact moved to the body's
## far side (the attacker is next to it: a whole ring there circled Rivet and read as his).
static func _ring(ci: CanvasItem, b: ClashBurst, px: float, t: float) -> void:
	var r: float = b.row.ring_m * px * (0.3 + 0.7 * (1.0 - pow(1.0 - t, 3.0)))
	var w: float = 4.5 * (1.0 - t)
	var arc: float = b.row.ring_arc if b.shift != Vector2.ZERO else TAU
	var from: float = b.shift.angle() - arc * 0.5
	var to: float = from + arc
	var steps: int = maxi(roundi(40.0 * arc / TAU), 6)
	ci.draw_arc(b.ground * px, r, from, to, steps, ink, w + 3.0 * (1.0 - t * t))
	ci.draw_arc(b.ground * px, r, from, to, steps, cream, w)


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
		shape(ci, grown(tri, 2.5), ink)
		shape(ci, tri, cream)


## Plating: steel quads with an ink edge that hop out along the blow, land and stay. Drawn by the
## ground node (ImpactChips), which redraws only while a chip flies or fades.
static func chips(ci: CanvasItem, b: ClashBurst, px: float, age: int) -> void:
	var alpha: float = b.chip_alpha(age, FADE_TICKS)
	if alpha <= 0.0 or age < 0:
		return
	for i: int in b.row.chips:
		var c: Vector4 = b.chip(i, age)
		var mid: Vector2 = Vector2(c.x, c.y - c.z) * px
		var size: float = (0.16 + 0.18 * b.rnd(i, 12)) * px * b.row.chip_size_k
		var squash: Vector2 = Vector2(1.0, 0.62 + 0.3 * b.rnd(i, 14))
		var pts: PackedVector2Array = PackedVector2Array()
		for corner: int in 4:
			var a: float = c.w + TAU * corner / 4.0 + 0.7 * b.rnd(i * 4 + corner, 13)
			var r: float = size * (0.45 + 0.55 * b.rnd(i * 4 + corner, 16))
			@warning_ignore("return_value_discarded")
			pts.append(mid + Vector2.from_angle(a) * r * squash)
		if c.z > 0.02:  # in the air: its shadow on the ground
			var under: Vector2 = Vector2(0.0, c.z * px)
			shape(ci, PackedVector2Array([pts[0] + under, pts[1] + under, pts[2] + under]), ink)
		shape(ci, grown(pts, 2.5), Color(ink, alpha))
		shape(ci, pts, Color(steel.lerp(ink, 0.35 * b.rnd(i, 15)), alpha))
