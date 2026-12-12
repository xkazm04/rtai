class_name TorqueDust
extends Node2D
## What Torque's feet leave on the lot (render only, the cast's px): a kick of dust where he
## pushes off, a puff under each footfall of a bound, a ring where he lands, pale scuffs where a
## blow shoves him or a charge skids. Dust is the lot's own grit (cream and grey; no red, no
## amber: the colour law). Fed TorqueGait's marks each tick; everything fades on the sim tick.

const GRIT: Color = Color(0.86, 0.82, 0.74)
const SCUFF: Color = Color(0.09, 0.07, 0.1)
const PUFF_TICKS: int = 22
const SCUFF_TICKS: int = 150
const MOST: int = 48
## Radius of a full-strength landing ring against his body radius.
const RING_K: float = 2.2

var radius_px: float = 16.0
var _now: int = 0
var _live: Array[TorqueGait.Event] = []
var _zones: bool = true


func _ready() -> void:
	_zones = BossTellView.zones_shown()


## The gait's new marks (drained) on tick `now`.
func feed(gait: TorqueGait, now: int) -> void:
	_now = now
	for e: TorqueGait.Event in gait.marks:
		e.born = now
		_live.append(e)
	gait.marks.clear()
	while _live.size() > MOST:
		_live.remove_at(0)
	var keep: Array[TorqueGait.Event] = []
	for e: TorqueGait.Event in _live:
		if now - e.born < life(e.mark):
			keep.append(e)
	_live = keep
	queue_redraw()


static func life(mark: TorqueGait.Mark) -> int:
	return SCUFF_TICKS if mark == TorqueGait.Mark.SKID else PUFF_TICKS


func _draw() -> void:
	for e: TorqueGait.Event in _live:
		var age: float = float(_now - e.born) / float(life(e.mark))
		var at: Vector2 = e.at * SimConst.PX_PER_M
		match e.mark:
			TorqueGait.Mark.SKID:
				var side: Vector2 = e.dir.orthogonal() * radius_px * 0.45
				for s: float in [-1.0, 1.0]:
					var from: Vector2 = at + side * s
					var to: Vector2 = from - e.dir * radius_px * 0.9
					draw_line(from, to, Color(SCUFF, 0.34 * (1.0 - age)), 2.5)
			TorqueGait.Mark.LAND:
				if _zones:
					var r: float = radius_px * RING_K * e.k * (0.45 + 0.55 * age)
					_ring(at, r, 0.55 * (1.0 - age))
				_puffs(at, e.dir, e.k, age, 5)
			TorqueGait.Mark.PUSH:
				_puffs(at - e.dir * radius_px * 0.5, -e.dir, e.k, age, 4)
			_:
				_puffs(at, -e.dir, e.k * 0.7, age, 3)


## A ring on the ground (the view's own tilt squashes it).
func _ring(at: Vector2, r: float, alpha: float) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 25:
		var a: float = TAU * float(i) / 24.0
		@warning_ignore("return_value_discarded")
		pts.append(at + Vector2(cos(a), sin(a)) * r)
	draw_polyline(pts, Color(GRIT, alpha), 2.0)


## Grit thrown along `dir`: a fan of small discs that drift, grow and fade.
func _puffs(at: Vector2, dir: Vector2, k: float, age: float, n: int) -> void:
	for i: int in n:
		var spread: float = (float(i) / float(maxi(n - 1, 1)) - 0.5) * 1.6
		var way: Vector2 = dir.rotated(spread)
		var p: Vector2 = at + way * radius_px * (0.3 + 1.5 * age) * k
		p.y -= radius_px * 0.5 * age
		draw_circle(
			p, radius_px * (0.16 + 0.3 * age) * (0.6 + 0.4 * k), Color(GRIT, 0.6 * (1.0 - age))
		)
