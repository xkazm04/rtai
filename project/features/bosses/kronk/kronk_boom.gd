class_name KronkBoom
extends RefCounted
## Kronk's crane arm and claw arm as drawn machinery (render only; KronkDraw places them from
## KronkPoses): a two-part lattice jib from the shoulder over a raised elbow to a tip above the
## magnet, a cable down to the magnet, the magnet as a thick disc seen from above (its rim in
## hazard stripes, a live ring under it while it is on, dark while it is jammed), and a
## two-part claw arm with three fingers. All in the caller's px; colours are the caller's.

const STEEL: Color = Color("#8E8B86")
const STEEL_DARK: Color = Color("#5A5853")
const RUST: Color = Color("#8A5A32")
const RUST_DARK: Color = Color("#4F3320")
const HAZARD: Color = Color("#E8962A")
## The pivots' iron (the painted parts' own dark brown).
const PIN: Color = Color("#5B4330")
const ARM: Color = Color("#7A5A3C")
## The disc is seen from above: its height on screen over its width.
const FLAT: float = 0.58
## The magnet disc's radius (m): KronkPoses.DISC_M.
const DISC_R: float = KronkPoses.DISC_M
## The painted magnet's width over the disc's radius, and the painted hand's length (m).
const ART_W: float = 2.3
## The painted magnet's centre sits this far (in disc radii) above the disc's centre (its ring
## and chains rise over the disc), and its lifting ring this far above it.
const ART_UP: float = 0.14
const RING_UP: float = 1.05
const HAND_M: float = 1.9

var ink: Color = Color.BLACK
## The code-drawn iron (n45 seen darkens it with the painted parts).
var arm: Color = ARM
var pin: Color = PIN
## The magnet lies: tipped over by x (rad) and darker by y (KronkWind.fallen).
var fallen: Vector2 = Vector2.ZERO
## The claw's elbow is cocked: to this side of the screen (x), this far of the way (y).
var bend: Vector2 = Vector2.ZERO
## Px per metre.
var p: float = 48.0


## The jib from the shoulder `root` to the tip above the magnet at `disc` (all screen px).
func jib(ci: CanvasItem, root: Vector2, disc: Vector2, cable_m: float) -> void:
	var tip: Vector2 = disc + Vector2(0.0, -cable_m * p)
	var span: Vector2 = tip - root
	var rise: float = clampf(2.4 - span.length() / p * 0.12, 0.6, 2.4) * p
	var elbow: Vector2 = root + span * 0.45 + Vector2(0.0, -rise)
	var truss: Texture2D = KronkArt.tex(&"jib")
	if truss != null:  # the painted truss, and one chain down to the magnet's lifting ring
		var ring: Vector2 = disc + Vector2(0.0, -DISC_R * RING_UP * p)
		ci.draw_line(tip, ring, ink, 7.0)
		ci.draw_dashed_line(tip, ring, RUST.lightened(0.15), 3.5, 7.0)
		truss_beam(ci, truss, Vector4(elbow.x, elbow.y, root.x, root.y), Vector2(1.0, 1.25) * p)
		truss_beam(ci, truss, Vector4(elbow.x, elbow.y, tip.x, tip.y), Vector2(0.95, 0.7) * p)
	else:  # no art in the build: plain beams and a cable
		ci.draw_line(tip, disc, ink, 4.0)
		beam(ci, root, elbow, Vector2(0.95, 0.7) * p, RUST)
		beam(ci, elbow, tip, Vector2(0.62, 0.4) * p, RUST)
	joint(ci, root, 0.52 * p)
	joint(ci, elbow, 0.4 * p)
	joint(ci, tip, 0.26 * p)


## The magnet at `disc` (its top face's centre), radius `r` px. `live` 0..1 lights the ring
## under it; `state.x` > 0.5 darkens it (jammed); `state.y` 0..1 is a hit's flash.
func magnet(ci: CanvasItem, disc: Vector2, r: float, live: float, state: Vector2) -> void:
	var dead: bool = state.x > 0.5
	var wall: float = 0.42 * p
	var face: Color = STEEL_DARK if dead else STEEL
	face = face.lerp(Color.WHITE, state.y * 0.7)
	ci.draw_set_transform(disc + Vector2(0.0, wall), 0.0, Vector2(1.0, FLAT))
	if live > 0.0 and not dead:
		ci.draw_arc(Vector2.ZERO, r * (1.06 + 0.1 * live), 0.0, TAU, 40, Color(HAZARD, live), 9.0)
	var which: StringName = &"magnet_live" if live > 0.3 else &"magnet"
	var art: Texture2D = KronkArt.tex(&"magnet_dead" if dead else which)
	if art != null:  # the painted magnet over its live ring
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		KronkArt.stamp(
			ci, art, disc + Vector2(0.0, -r * ART_UP), r * ART_W, Vector2(fallen.x, 1.0), fallen.y
		)
		if state.y > 0.0:  # a hit on it: a white flash over the paint
			ci.draw_set_transform(disc + Vector2(0.0, wall * 0.5), 0.0, Vector2(1.0, FLAT))
			ci.draw_circle(Vector2.ZERO, r, Color(1.0, 1.0, 1.0, 0.45 * state.y))
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	ci.draw_circle(Vector2.ZERO, r, ink)
	ci.draw_set_transform(disc, 0.0, Vector2(1.0, FLAT))
	ci.draw_circle(Vector2.ZERO, r, ink)
	ci.draw_circle(Vector2.ZERO, r - 4.0, face)
	ci.draw_arc(Vector2.ZERO, r * 0.74, 0.0, TAU, 36, RUST_DARK if dead else HAZARD, 7.0)
	ci.draw_circle(Vector2.ZERO, r * 0.4, ink)
	ci.draw_circle(Vector2.ZERO, r * 0.4 - 4.0, RUST_DARK)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for i: int in 7:  # the rim's hazard stripes, on the wall that faces the camera
		var a: float = PI * (float(i) + 0.5) / 7.0
		var at: Vector2 = disc + Vector2(cos(a) * r, sin(a) * r * FLAT)
		var col: Color = (RUST_DARK if dead else HAZARD) if i % 2 == 0 else ink
		ci.draw_line(at + Vector2(0.0, 3.0), at + Vector2(0.0, wall - 3.0), col, r * 0.2)


## The claw arm from `shoulder` to the claw's `tip`; `open` 0..1 spreads the fingers.
func claw(ci: CanvasItem, shoulder: Vector2, tip: Vector2, open: float) -> void:
	var span: Vector2 = tip - shoulder
	var side: Vector2 = span.orthogonal().normalized()
	if side.y > 0.0:
		side = -side  # the elbow rides up the screen
	var out: Vector2 = side * 0.9
	if bend.y > 0.0:
		var cocked: Vector2 = side if side.x * bend.x >= 0.0 else -side
		out = out.lerp(cocked * KronkWind.CLAW_BEND_M, bend.y)
	var elbow: Vector2 = shoulder + span * 0.5 + out * p
	beam(ci, shoulder, elbow, Vector2(0.62, 0.5) * p, arm)
	beam(ci, elbow, tip, Vector2(0.48, 0.34) * p, arm.darkened(0.18))
	joint(ci, shoulder, 0.44 * p)
	joint(ci, elbow, 0.36 * p)
	var grip: Vector2 = (tip - elbow).normalized()
	var hand: Texture2D = KronkArt.tex(&"claw_open" if open > 0.5 else &"claw_closed")
	if hand != null:  # the painted hand, its wrist on the arm's end
		var mid: Vector2 = tip + grip * HAND_M * 0.35 * p
		KronkArt.stamp(ci, hand, mid, HAND_M * p, Vector2(grip.angle(), 1.0))
		return
	for s: float in [-1.0, 0.0, 1.0]:
		var dir: Vector2 = grip.rotated(s * lerpf(0.28, 0.85, open))
		var knuckle: Vector2 = tip + dir * 0.55 * p
		var nail: Vector2 = knuckle + dir.rotated(-s * 0.7) * 0.6 * p
		ci.draw_polyline(PackedVector2Array([tip, knuckle, nail]), ink, 0.26 * p)
		ci.draw_polyline(PackedVector2Array([tip, knuckle, nail]), STEEL, 0.26 * p - 5.0)
	joint(ci, tip, 0.3 * p)


## The painted truss from `ab.xy` to `ab.zw` (its plain end at a, its striped end at b),
## `w.x` high at a and `w.y` at b.
func truss_beam(ci: CanvasItem, t: Texture2D, ab: Vector4, w: Vector2) -> void:
	var a: Vector2 = Vector2(ab.x, ab.y)
	var b: Vector2 = Vector2(ab.z, ab.w)
	var n: Vector2 = (b - a).orthogonal().normalized()
	var white: PackedColorArray = PackedColorArray(
		[Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE]
	)
	ci.draw_polygon(
		PackedVector2Array(
			[a + n * w.x * 0.5, b + n * w.y * 0.5, b - n * w.y * 0.5, a - n * w.x * 0.5]
		),
		white,
		PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]),
		t
	)


## A tapered box beam from `a` to `b`, `w.x` wide at a and `w.y` at b, inked.
func beam(ci: CanvasItem, a: Vector2, b: Vector2, w: Vector2, fill: Color) -> void:
	var n: Vector2 = (b - a).orthogonal().normalized()
	for grow: float in [3.0, 0.0]:
		var ha: Vector2 = n * (w.x * 0.5 + grow)
		var hb: Vector2 = n * (w.y * 0.5 + grow)
		ci.draw_colored_polygon(
			PackedVector2Array([a + ha, b + hb, b - hb, a - ha]), ink if grow > 0.0 else fill
		)
	ci.draw_line(a + n * w.x * 0.2, b + n * w.y * 0.2, fill.lightened(0.22), 3.0)


## A pivot: an inked steel pin.
func joint(ci: CanvasItem, at: Vector2, r: float) -> void:
	ci.draw_circle(at, r, ink)
	ci.draw_circle(at, r - 3.5, pin)
	ci.draw_arc(at, r * 0.62, 0.0, TAU, 20, pin.lightened(0.25), 2.5)
	ci.draw_circle(at, r * 0.3, ink)


## The stuck magnet can be hit: a ring round it that runs out with the time left (`k.x`), and
## five pips that fill as the jam nears (`k.y`).
func open_ring(ci: CanvasItem, at: Vector2, r: float, k: Vector2, col: Color) -> void:
	ci.draw_set_transform(at + Vector2(0.0, 0.2 * p), 0.0, Vector2(1.0, FLAT))
	ci.draw_arc(Vector2.ZERO, r, -PI * 0.5, -PI * 0.5 + TAU * k.x, 40, ink, 8.0)
	ci.draw_arc(Vector2.ZERO, r, -PI * 0.5, -PI * 0.5 + TAU * k.x, 40, col, 4.0)
	for i: int in 5:
		var pip: Vector2 = Vector2.from_angle(PI * (0.3 + 0.1 * float(i))) * (r + 0.42 * p)
		ci.draw_circle(pip, 0.17 * p, ink)
		ci.draw_circle(pip, 0.17 * p - 3.0, HAZARD if k.y * 5.0 > float(i) + 0.01 else STEEL_DARK)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Electric sparks round `at` (a jammed or struck magnet); `tick` makes them crackle.
func sparks(ci: CanvasItem, at: Vector2, tick: int, col: Color) -> void:
	for i: int in 5:
		var h: int = hash(Vector2i(tick / 3, i))
		var ang: float = float(h % 628) * 0.01
		var from: Vector2 = at + Vector2(cos(ang), sin(ang) * FLAT) * 0.9 * p
		var mid: Vector2 = from + Vector2.from_angle(ang + 0.6) * 0.45 * p
		var to: Vector2 = mid + Vector2.from_angle(ang - 0.5) * 0.4 * p
		ci.draw_polyline(PackedVector2Array([from, mid, to]), col, 3.0)
