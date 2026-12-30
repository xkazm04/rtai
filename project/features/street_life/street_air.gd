class_name StreetAir
extends Node2D
## What the wind has (n43 street): old newspapers sliding along the pavement in gusts, the sheets
## people drop when they bolt, steam from the grates, and the pigeons. World canvas, so it prints
## as ink on the page and stays under every fighter. One fixed pool, seeded by index and tick.
## The grates and the pigeons are items of their own under the papers (n45).

const PX: float = SimConst.PX_PER_M
const DRIFTING: int = 7
const DROPPED: int = 26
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
var _under: Node2D = Node2D.new()
var _steam: Dictionary[StreetPlace, StreetSteam] = {}
var _birds: Dictionary[StreetPlace, Array] = {}
var _drift: Array[Scrap] = []
var _drop: Array[Scrap] = []
var _next: int = 0
var _spawned: int = 0


func _init() -> void:
	_under.show_behind_parent = true
	add_child(_under)
	for i: int in DRIFTING + DROPPED:
		var s: Scrap = Scrap.new()
		s.salt = StreetEnv.unit(i, 60)
		if i < DRIFTING:
			_drift.append(s)
		else:
			_drop.append(s)


func add_place(p: StreetPlace) -> void:
	if p.vent != StreetEnv.NOWHERE:
		_steam[p] = StreetSteam.mount(_under, p, env)
	if p.flock != null:
		var birds: Array[StreetBirdArt] = []
		for b: StreetFlock.Bird in p.flock.birds:
			birds.append(StreetBirdArt.mount(_under, b))
		_birds[p] = birds


func drop_place(p: StreetPlace) -> void:
	if _steam.has(p):
		_steam[p].queue_free()
		@warning_ignore("return_value_discarded")
		_steam.erase(p)
	if _birds.has(p):
		for art: StreetBirdArt in _birds[p]:
			art.queue_free()
		@warning_ignore("return_value_discarded")
		_birds.erase(p)


## Once a drawn tick, after `view` is set.
func refresh() -> void:
	for p: StreetPlace in _steam:
		_steam[p].refresh(view)
	for p: StreetPlace in _birds:
		var near: bool = view.grow(200.0).has_point(p.centre)
		for art: StreetBirdArt in _birds[p]:
			art.refresh(view, near)
	queue_redraw()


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
	draw_rect(Rect2(-half, half * 2.0), INK, false, 0.9)
	draw_set_transform(Vector2.ZERO)
