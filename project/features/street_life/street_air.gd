class_name StreetAir
extends Node2D
## What the wind has (n43 street): old newspapers sliding along the pavement in gusts, the sheets
## people drop when they bolt, steam from the grates, and the pigeons. World canvas, so it prints
## as ink on the page and stays under every fighter. One fixed pool, seeded by index and tick.

const PX: float = SimConst.PX_PER_M
const DRIFTING: int = 7
const DROPPED: int = 26
const PUFFS: int = 8
const PUFF_TICKS: float = 190.0
const LIE_TICKS: int = 60 * 9
const PAPER: Color = Color("#F2E8D5")
const INK: Color = Color("#1B1517")
const SHADE: Color = Color("#A89C8E")


class Scrap:
	extends RefCounted
	var pos: Vector2
	var vel: Vector2 = Vector2.ZERO
	## Height over the ground, px, and its speed.
	var z: float = 0.0
	var vz: float = 0.0
	var spin: float = 0.0
	var salt: float
	var born: int = -100000
	var live: bool = false


var places: Array[StreetPlace] = []
var view: Rect2 = Rect2()
var env: StreetEnv
var _drift: Array[Scrap] = []
var _drop: Array[Scrap] = []
var _next: int = 0
var _spawned: int = 0


func _init() -> void:
	for i: int in DRIFTING + DROPPED:
		var s: Scrap = Scrap.new()
		s.salt = StreetEnv.unit(i, 60)
		if i < DRIFTING:
			_drift.append(s)
		else:
			_drop.append(s)


## The wind along the street now, -1..1 of its strength, in slow breaths with a sharp gust on top.
static func gust(tick: int) -> float:
	var t: float = tick / 60.0
	return maxf(0.0, 0.45 * sin(t * 0.55) + 0.35 * sin(t * 1.37 + 1.0) + 0.3 * sin(t * 0.23))


func step() -> void:
	var wind: float = gust(env.tick) * (1.0 - 0.85 * env.rain)
	for place: StreetPlace in places:
		if place.struck:
			_burst(place)
	for s: Scrap in _drift:
		if not s.live or not view.grow(70.0).has_point(s.pos):
			_respawn(s)
		_blow(s, wind)
	for s: Scrap in _drop:
		if s.live:
			_blow(s, wind * 0.5)
			s.live = env.tick - s.born < LIE_TICKS


func _respawn(s: Scrap) -> void:
	s.live = false
	if places.is_empty():
		return
	_spawned += 1
	var place: StreetPlace = places[int(StreetEnv.unit(_spawned, 61) * places.size())]
	var f: Vector2 = Vector2(StreetEnv.unit(_spawned, 62), StreetEnv.unit(_spawned, 63))
	s.pos = place.strip.position + place.strip.size * f
	s.live = view.grow(60.0).has_point(s.pos)
	s.vel = Vector2.ZERO
	s.z = 0.0


func _blow(s: Scrap, wind: float) -> void:
	var push: float = maxf(0.0, wind - 0.25 - 0.3 * s.salt)
	s.vel.x = lerpf(s.vel.x, push * 150.0, 0.03 if s.z <= 0.0 else 0.012)
	s.vel.y = lerpf(s.vel.y, 0.0, 0.05)
	if s.z <= 0.0 and push > 0.12 and StreetEnv.unit(env.tick + int(s.salt * 999.0), 64) < 0.02:
		s.vz = 30.0 + 40.0 * push
	s.vz -= 70.0 * SimClock.TICK_DT
	s.z = maxf(s.z + s.vz * SimClock.TICK_DT, 0.0)
	s.vz = maxf(s.vz, -26.0) if s.z > 0.0 else 0.0  # a page falls at a page's pace
	s.pos += s.vel * SimClock.TICK_DT
	s.spin += s.vel.length() * 0.0009 + (0.05 if s.z > 0.0 else 0.0)


## Everyone here just dropped what they were holding.
func _burst(place: StreetPlace) -> void:
	var stand: bool = not place.props.is_empty()
	for p: StreetPerson in place.people:
		if not view.has_point(p.pos):
			continue
		var n: int = 4 if stand else (2 if p.item == &"read" or p.item == &"paper" else 0)
		for i: int in n:
			var s: Scrap = _drop[_next]
			var far: float = StreetEnv.unit(_next * 7 + env.tick, 66)
			_next = (_next + 1) % _drop.size()
			var a: float = TAU * StreetEnv.unit(place.key + i * 13 + int(p.pos.x), env.tick)
			s.pos = p.pos + Vector2(0.0, -2.0)
			s.vel = Vector2(cos(a), sin(a) * 0.35) * (30.0 + 95.0 * far)
			s.z = 22.0
			s.vz = 30.0 + 44.0 * far
			s.born = env.tick
			s.live = true


func _draw() -> void:
	for place: StreetPlace in places:
		if place.vent != StreetEnv.NOWHERE and view.grow(60.0).has_point(place.vent):
			_steam(place.vent, StreetEnv.unit(place.key, 65))
		if place.flock != null and view.grow(200.0).has_point(place.centre):
			for b: StreetFlock.Bird in place.flock.birds:
				StreetFlock.draw(self, b, PAPER, INK, SHADE)
			draw_set_transform(Vector2.ZERO)
	for s: Scrap in _drift:
		_scrap(s, 1.0)
	for s: Scrap in _drop:
		_scrap(s, clampf((LIE_TICKS - env.tick + s.born) / 90.0, 0.0, 1.0))


func _scrap(s: Scrap, k: float) -> void:
	if not s.live or k <= 0.0:
		return
	var half: Vector2 = Vector2(8.0, 5.6) * k
	if s.z > 0.0:  # tumbling: it turns its edge to us
		half.y *= maxf(absf(cos(s.spin * 5.0)), 0.25)
		draw_set_transform(s.pos, s.spin)
		draw_rect(Rect2(-half * 0.8, half * 1.6), Color(INK, 0.35))
	draw_set_transform(s.pos - Vector2(0.0, s.z), s.spin + s.salt * TAU)
	draw_rect(Rect2(-half, half * 2.0), PAPER)
	draw_rect(Rect2(-half * 0.7, Vector2(half.x * 1.4, 1.2)), SHADE)
	var edge: PackedVector2Array = [Vector2(half.x, -half.y), half, Vector2(-half.x, half.y)]
	draw_polyline(edge, INK, 1.0)  # lit from one side: no box round it
	if s.z > 0.0:
		draw_rect(Rect2(-half, half * 2.0), INK, false, 0.9)
	draw_set_transform(Vector2.ZERO)


## A grate and its plume: paper puffs that thin out as they climb and lean with the wind.
func _steam(at: Vector2, salt: float) -> void:
	draw_rect(Rect2(at - Vector2(13.0, 5.0), Vector2(26.0, 10.0)), INK)
	for i: int in 5:
		draw_rect(Rect2(at + Vector2(-11.0 + i * 5.0, -3.5), Vector2(2.0, 7.0)), SHADE)
	var lean: float = 10.0 + 34.0 * gust(env.tick)
	var puffs: Array[Vector3] = []
	for i: int in range(PUFFS, 0, -1):
		var t: float = fposmod(env.tick / PUFF_TICKS + float(i) / PUFFS + salt, 1.0)
		var r: float = (2.5 + 9.5 * sqrt(t)) * (1.0 - smoothstep(0.62, 1.0, t))
		var sway: float = sin(t * 8.0 + salt * 30.0 + i) * 5.0 * t
		if r >= 1.0:
			puffs.append(Vector3(at.x + lean * t * t + sway, at.y - 74.0 * t, r))
	for p: Vector3 in puffs:  # one ink line round the whole plume, not round each puff
		draw_circle(Vector2(p.x, p.y), p.z + 1.3, INK)
	for p: Vector3 in puffs:
		draw_circle(Vector2(p.x, p.y), p.z, PAPER)
	for p: Vector3 in puffs:
		draw_arc(Vector2(p.x, p.y), p.z * 0.6, 0.4, 2.3, 8, SHADE, 1.3, true)
