class_name BossPoolView
extends Node2D
## The pools on the floor (--boss-pools): live coolant, an ink slick with amber current crawling
## over it. Told: a seeping stain in a dashed danger ring. Live: the slick with a hard danger
## edge, drawn at the very radius that bites. Drying: the edge goes first. Render only.

const SIDES: int = 40
const ARCS: int = 6
## How dark the slick is: what stands in it still shows through.
const DEPTH: float = 0.64
const SHORT_TICKS: int = 26

var pools: BossPools
var _seen: int = -1000000
var _burst: int = 0


static func of(p: BossPools) -> BossPoolView:
	var v: BossPoolView = BossPoolView.new()
	v.pools = p
	v.show_behind_parent = true  # the attacks' tells stay on top
	return v


func _process(_delta: float) -> void:
	_burst = SHORT_TICKS if pools.short_tick != _seen else maxi(_burst - 1, 0)
	_seen = pools.short_tick
	queue_redraw()


func _draw() -> void:
	for p: BossPool in pools.pools:
		_slick(p)
	for p: BossPool in pools.pools:  # every edge over every slick: overlapping pools stay readable
		_edge(p)
	if _burst > 0:
		_shorted(1.0 - float(_burst) / SHORT_TICKS)


func _slick(p: BossPool) -> void:
	var at: Vector2 = Ink.px(p.pos)
	var r: float = p.radius() * Ink.PX_PER_M
	var seep: float = clampf(float(p.age) / float(maxi(p.tuning.warn, 1)), 0.0, 1.0)
	var a: float = DEPTH * (1.0 - p.dried())
	draw_colored_polygon(
		_blob(p, at, r * (0.35 + 0.65 * seep)), Color(Ink.INK, a * (0.35 + 0.65 * seep))
	)
	var shine: PackedVector2Array = PackedVector2Array()
	for i: int in 9:
		@warning_ignore("return_value_discarded")
		shine.append(at + Vector2.from_angle(3.5 + 0.11 * i) * r * 0.74)
	draw_polyline(shine, Color(Ink.CREAM, 0.55 * a * seep), 4.0, true)
	if p.live():
		draw_colored_polygon(_blob(p, at, r * 0.72), Color(Ink.INK, 0.22))
		_current(p)


func _edge(p: BossPool) -> void:
	var at: Vector2 = Ink.px(p.pos)
	var r: float = p.radius() * Ink.PX_PER_M
	if p.told():
		for i: int in 14:
			var from: float = TAU * i / 14.0 + float(p.age) * 0.02
			draw_arc(at, r, from, from + TAU / 25.0, 5, Ink.VERMILION, 4.0, true)
	elif p.live():
		_shore(p, 10.0, Ink.INK)
		_shore(p, 5.0, Ink.VERMILION)


## A live pool's edge where it meets dry floor: joined pools show one outline.
func _shore(p: BossPool, width: float, col: Color) -> void:
	var r: float = p.radius()
	for i: int in SIDES:
		var a: float = TAU * i / float(SIDES)
		var b: float = TAU * (i + 1) / float(SIDES)
		var mid: Vector2 = p.pos + Vector2.from_angle((a + b) * 0.5) * r
		if not pools.pools.any(
			func(o: BossPool) -> bool: return o != p and o.live() and o.holds(mid)
		):
			draw_arc(Ink.px(p.pos), r * Ink.PX_PER_M, a, b, 3, col, width, true)


## The boss charged through it: the pool goes up in a ring of current, k 0..1.
func _shorted(k: float) -> void:
	var r: float = pools.tuning.full_m * (0.5 + 0.9 * k)
	draw_arc(
		Ink.px(pools.short_at), r * Ink.PX_PER_M, 0.0, TAU, SIDES, Color(Ink.INK, 1.0 - k), 12.0
	)
	for i: int in 12:
		var dir: Vector2 = Vector2.from_angle(TAU * i / 12.0)
		var from: Vector2 = pools.short_at + dir * r * 0.55
		Ink.zigzag(self, from, pools.short_at + dir * r, 4, i + _burst, Color(Ink.AMBER, 1.0 - k))


## Current crawling over the slick: a few short arcs that jump every few ticks.
func _current(p: BossPool) -> void:
	var r: float = p.radius()
	var beat: int = int(float(p.age) / 5.0)
	for i: int in ARCS:
		var h: float = _noise(beat * 7 + i * 31 + int(p.pos.x * 10.0))
		var a: Vector2 = p.pos + Vector2.from_angle(h * TAU) * r * (0.25 + 0.5 * _noise(beat + i))
		var b: Vector2 = a + Vector2.from_angle(h * 17.0) * r * 0.3
		if b.distance_to(p.pos) < r * 0.95:
			Ink.zigzag(self, a, b, 4, beat + i, Ink.AMBER)


## The slick's body: its rim wobbles inside the edge, never past it.
func _blob(p: BossPool, at: Vector2, r: float) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in SIDES:
		var a: float = TAU * i / float(SIDES)
		var k: float = 0.965 + 0.035 * sin(a * 5.0 + p.pos.x * 3.0) * cos(a * 3.0 + p.pos.y)
		@warning_ignore("return_value_discarded")
		out.append(at + Vector2.from_angle(a) * r * k)
	return out


static func _noise(i: int) -> float:
	return fposmod(sin(float(i) * 12.9898) * 43758.5453, 1.0)
