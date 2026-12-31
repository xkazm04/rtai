class_name ServoBreak
extends RefCounted
## n45 servo-slam (render only): Servo's pad slam breaks the floor. Each pad beats a dent into it,
## cracks run out from between them and fork, crooked and each its own length, as far as the slam
## hits, and torn slabs, bolts and dust (ServoBits) jump off the floor along them. It lies under the
## fighters, starts on the tick the blow lands and is gone two seconds later; it is no ring and has
## no edge. Metres on the floor x `px`.

const STAY: int = 70
const GONE: int = 120
const CRACKS: int = 13
const BENDS: int = 4
## The shortest crack, as a share of the reach (the longest is all of it).
const LEAST_K: float = 0.92
## The slabs: how many, how wide (m), how high they jump (m) and for how long.
const SLABS: int = 22
const SLAB_M: Vector2 = Vector2(0.22, 0.62)
const JUMP_M: float = 0.9
const JUMP_TICKS: float = 15.0
const DENT_M: float = 0.95
const STONE: Array[Color] = [Color("#7f7579"), Color("#8f8587"), Color("#6f666c")]
const EDGE: Color = Color("#d8cbb2")


## One slam, all from its middle (m).
class Hole:
	extends RefCounted
	var at: Vector2
	var tick: int
	var reach: float
	var cracks: Array[PackedVector2Array] = []
	var dents: Array[PackedVector2Array] = []
	var slabs: Array[PackedVector2Array] = []  # each round its own middle
	var spots: PackedVector2Array = []  # the slabs' middles


var holes: Array[Hole] = []
var _pal: PaletteTokens = PaletteTokens.shared()


static func odd(at: Vector2, i: int) -> float:
	return WeaponFxDebris.hash01(at.x * 1.37 + at.y * 0.71, i)


## The pads came down `apart` (m, a vector) either side of `at`.
func slam(at: Vector2, reach: float, apart: Vector2, tick: int) -> void:
	var h: Hole = Hole.new()
	h.at = at
	h.tick = tick
	h.reach = reach
	for i: int in CRACKS:
		var way: float = TAU * (float(i) + 0.25 * odd(at, i)) / float(CRACKS)
		h.cracks.append(_crack(at, i, way, reach))
	for i: int in CRACKS:
		h.cracks.append(_fork(at, i, h.cracks[i], reach))
	for s: float in [-1.0, 1.0]:
		var dent: PackedVector2Array = []
		for i: int in 11:
			var r: float = DENT_M * lerpf(0.6, 1.0, odd(at, i + 60 + int(s) * 12))
			dent.append_array([apart * s + Vector2.from_angle(TAU * i / 11.0) * r])
		h.dents.append(dent)
	for i: int in SLABS:
		_slab(h, i)
	holes.append(h)


## A crooked line from near the middle out: it swings to and fro and ends on its own bearing.
static func _crack(at: Vector2, i: int, way: float, reach: float) -> PackedVector2Array:
	var far: float = reach * lerpf(LEAST_K, 1.0, odd(at, i + 100))
	var pts: PackedVector2Array = []
	for j: int in BENDS + 1:
		var u: float = float(j) / float(BENDS)
		var off: float = (odd(at, i * 7 + j + 120) - 0.5) * 0.3 * (1.0 - u * 0.6)
		pts.append_array([Vector2.from_angle(way + off) * far * lerpf(0.12, 1.0, u)])
	return pts


## A thinner crack that leaves crack `i` half way out and ends between it and the next.
static func _fork(
	at: Vector2, i: int, line: PackedVector2Array, reach: float
) -> PackedVector2Array:
	var part: float = float(i) + 0.55 + 0.25 * (odd(at, i + 800) - 0.5) + 0.25 * odd(at, i)
	var far: float = reach * lerpf(LEAST_K, 1.0, odd(at, i + 830))
	var end: Vector2 = Vector2.from_angle(TAU * part / float(CRACKS)) * far
	var bend: Vector2 = Vector2(odd(at, i + 860) - 0.5, odd(at, i + 890) - 0.5) * 0.3
	return [line[2], (line[2] + end) * 0.5 + bend, end]


## A slab torn off beside a crack: four or five crooked corners, bigger near the middle.
static func _slab(h: Hole, i: int) -> void:
	var line: PackedVector2Array = h.cracks[i % CRACKS]
	var u: float = lerpf(0.35, 0.97, odd(h.at, i + 300))
	var at: Vector2 = line[0].lerp(line[BENDS], u)
	at += at.orthogonal().normalized() * (odd(h.at, i + 330) - 0.5) * 0.7
	var size: float = lerpf(SLAB_M.y, SLAB_M.x, u * lerpf(0.5, 1.0, odd(h.at, i + 360)))
	var pts: PackedVector2Array = []
	var n: int = 4 + i % 2
	for j: int in n:
		var way: float = TAU * (float(j) + 0.6 * odd(h.at, i * 5 + j + 400)) / float(n)
		var r: float = size * lerpf(0.7, 1.15, odd(h.at, i * 5 + j + 520))
		pts.append_array([Vector2.from_angle(way + float(i)) * r])
	h.slabs.append(pts)
	h.spots.append_array([at.limit_length(h.reach - size * 0.5)])


func age(tick: int) -> void:
	while not holes.is_empty() and tick - holes[0].tick > GONE:
		holes.remove_at(0)


## `per_m`: what a metre of height is on the canvas (metres; zero straight down).
func draw(c: CanvasItem, px: float, per_m: Vector2, tick: int) -> void:
	for h: Hole in holes:
		var gone: float = float(tick - h.tick)
		_floor(c, h, px, fade_k(gone))
		_slabs(c, h, px, per_m, gone)
		ServoBits.dust(c, h, px, per_m, gone)
		ServoBits.bolts(c, h, px, per_m, gone)


static func fade_k(gone: float) -> float:
	return 1.0 - smoothstep(float(STAY), float(GONE), gone)


func _floor(c: CanvasItem, h: Hole, px: float, fade: float) -> void:
	var ink: Color = Color(_pal.color(&"ink"), fade)
	for line: PackedVector2Array in h.cracks:
		var n: int = line.size() - 1
		for j: int in n:
			var wide: float = lerpf(13.0 if n == BENDS else 7.0, 4.0, float(j) / float(n - 1))
			var a: Vector2 = (h.at + line[j]) * px
			var b: Vector2 = (h.at + line[j + 1]) * px
			c.draw_line(a + Vector2(2.0, 3.0), b + Vector2(2.0, 3.0), Color(EDGE, 0.7 * fade), wide)
			c.draw_line(a, b, ink, wide)
	for dent: PackedVector2Array in h.dents:
		var pts: PackedVector2Array = []
		for p: Vector2 in dent:
			pts.append_array([(h.at + p) * px])
		c.draw_colored_polygon(pts, Color(ink, 0.85 * fade))
		pts.append_array([pts[0]])
		c.draw_polyline(pts, Color(EDGE, 0.8 * fade), 3.0)


## How high slab `i` is `gone` ticks after the slam (m): up at once, down one after the other.
static func jump_m(h: Hole, i: int, gone: float) -> float:
	var last: float = JUMP_TICKS * lerpf(0.7, 1.3, odd(h.at, i + 700))
	var u: float = clampf((gone + 4.0) / (last + 4.0), 0.0, 1.0)
	return JUMP_M * lerpf(0.4, 1.0, odd(h.at, i + 730)) * 4.0 * u * (1.0 - u)


func _slabs(c: CanvasItem, h: Hole, px: float, per_m: Vector2, gone: float) -> void:
	var fade: float = fade_k(gone)
	var ink: Color = Color(_pal.color(&"ink"), fade)
	for i: int in h.slabs.size():
		var up: float = jump_m(h, i, gone)
		var at: Vector2 = h.at + h.spots[i]
		var turn: float = (odd(h.at, i + 760) - 0.5) * minf(gone, JUMP_TICKS) * 0.12
		var top: PackedVector2Array = []
		var side: PackedVector2Array = []
		var shade: PackedVector2Array = []
		for p: Vector2 in h.slabs[i]:
			var q: Vector2 = at + p.rotated(turn)
			shade.append_array([(q + Vector2(0.06, 0.08) * (1.0 + up)) * px])
			side.append_array([(q + per_m * up + Vector2(0.0, 0.11)) * px])
			top.append_array([(q + per_m * up) * px])
		c.draw_colored_polygon(shade, Color(ink, 0.45 * fade))
		c.draw_colored_polygon(side, Color(EDGE, fade))
		side.append_array([side[0]])
		c.draw_polyline(side, ink, 3.0)
		c.draw_colored_polygon(top, Color(STONE[i % STONE.size()], fade))
		top.append_array([top[0]])
		c.draw_polyline(top, ink, 3.0)
