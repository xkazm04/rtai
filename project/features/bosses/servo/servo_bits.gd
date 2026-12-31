class_name ServoBits
extends RefCounted
## n45 servo-slam (render only): the bolts and the dust Servo's slam throws off the floor
## (ServoBreak draws the cracks and slabs). Metres on the floor x `px`.

const BOLTS: int = 12
const BOLT_TICKS: float = 20.0
const BOLT_UP_M: float = 1.3
const PUFFS: int = 11
const PUFF_TICKS: float = 30.0
const STEEL: Color = Color("#c9c4b6")


static func dust(c: CanvasItem, h: ServoBreak.Hole, px: float, per_m: Vector2, gone: float) -> void:
	var u: float = gone / PUFF_TICKS
	if u >= 1.0:
		return
	for i: int in PUFFS:
		var way: Vector2 = Vector2.from_angle(
			TAU * (float(i) + ServoBreak.odd(h.at, i + 120)) / float(PUFFS)
		)
		var far: float = (
			h.reach * lerpf(0.62, 0.86, ServoBreak.odd(h.at, i + 140)) * (1.0 + 0.1 * u)
		)
		var r: float = lerpf(0.2, 0.42, ServoBreak.odd(h.at, i + 160)) * (1.0 + 0.7 * u)
		var at: Vector2 = h.at + way * far + per_m * (0.2 + 0.9 * u)
		c.draw_circle(
			at * px, r * px, Color(PaletteTokens.shared().color(&"paper"), 0.7 * (1.0 - u))
		)


## Where bolt `i` of a slam lies on the floor (from its middle) and how high it is (z), m.
static func bolt(h: ServoBreak.Hole, i: int, gone: float) -> Vector3:
	var way: float = TAU * (float(i) + 0.9 * ServoBreak.odd(h.at, i + 180)) / float(BOLTS)
	var u: float = clampf((gone + 5.0) / (BOLT_TICKS + 5.0), 0.0, 1.0)
	var at: Vector2 = (
		Vector2.from_angle(way) * h.reach * lerpf(0.8, 1.0, ServoBreak.odd(h.at, i + 200))
	)
	at *= 1.0 - (1.0 - u) * (1.0 - u)
	return Vector3(at.x, at.y, BOLT_UP_M * 4.0 * u * (1.0 - u))


static func bolts(
	c: CanvasItem, h: ServoBreak.Hole, px: float, per_m: Vector2, gone: float
) -> void:
	var fade: float = ServoBreak.fade_k(gone)
	var ink: Color = PaletteTokens.shared().color(&"ink")
	for i: int in BOLTS:
		var b: Vector3 = bolt(h, i, gone)
		var at: Vector2 = h.at + Vector2(b.x, b.y)
		var turn: float = float(i) + minf(gone, BOLT_TICKS) * 0.5
		c.draw_circle(at * px, 0.09 * px, Color(ink, 0.4 * fade))
		c.draw_set_transform((at + per_m * b.z) * px, turn)
		c.draw_rect(Rect2(-0.13 * px, -0.075 * px, 0.26 * px, 0.15 * px), Color(ink, fade))
		c.draw_rect(Rect2(-0.09 * px, -0.035 * px, 0.18 * px, 0.07 * px), Color(STEEL, fade))
	c.draw_set_transform(Vector2.ZERO)
