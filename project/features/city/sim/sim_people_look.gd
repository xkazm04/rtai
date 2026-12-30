class_name CitySimPeopleLook
extends RefCounted
## n45 (--city-spell-n45, CitySimBackend.set_city_spell(1)): a walker looks where he goes (twin of
## native people_look.cpp, op for op). At the kerb he turns to where the pavement goes on, not round
## and round in a corner; he starts over the road when no car comes, and on the road he lets one by
## that would be on him, instead of stepping before its nose.

const RUN_CELLS: int = 5  # as far along a pavement he looks
const ROAD_M: float = 18.0  # a car this near, coming, and he does not start
const SIDE_M: float = 9.0
const MOVES_V: float = 1.0
const HALF_L: float = 2.75  # a car's hull with room, as CitySimPeopleYield
const HALF_W: float = 1.35
const KEEP_M: float = 0.25
const STEP_M: float = 1.4  # a second of his way
const LOOK_S: float = 1.1

var _s: CitySimState
var _h: CitySimHash


func _init(state: CitySimState, hash_grid: CitySimHash) -> void:
	_s = state
	_h = hash_grid


## Of the two sides [ax, ay, bx, by] the walker at (x, y), going (dx, dy), may turn to: the same,
## first the one where the pavement is longer, or his way back when both end at once.
func turn(x: float, y: float, dx: float, dy: float, p: Array[float]) -> Array[float]:
	var a: int = _run(x, y, p[0], p[1])
	var b: int = _run(x, y, p[2], p[3])
	var out: Array[float] = p
	if b > a:
		out = [p[2], p[3], p[0], p[1]]
		a = b
	if a < 2 and _run(x, y, -dx, -dy) > a:
		out = [-dx, -dy, out[0], out[1]]
	return out


func _run(x: float, y: float, dx: float, dy: float) -> int:
	for k: int in range(1, RUN_CELLS + 1):
		if _s.cell_at(x + dx * k, y + dy * k) != SimConst.C_WALK:
			return k - 1
	return RUN_CELLS


## No car comes at (x, y) on the road he is about to cross.
func may_cross(x: float, y: float) -> bool:
	for j: int in _h.query(x, y, 5):
		if not _drives(j):
			continue
		var rx: float = x - _s.px[j]
		var ry: float = y - _s.py[j]
		var f: float = rx * _s.hx[j] + ry * _s.hy[j]
		if f > 0.0 and f < ROAD_M and absf(rx * _s.hy[j] - ry * _s.hx[j]) < SIDE_M:
			return false
	return true


## On the road at (x, y), going (dx, dy): his next step is before a car that would be on him. Not
## when he is in its way already: then he goes on.
func car_comes(x: float, y: float, dx: float, dy: float) -> bool:
	for j: int in _h.query(x, y, 4):
		if not _drives(j):
			continue
		var rx: float = x - _s.px[j]
		var ry: float = y - _s.py[j]
		var f: float = rx * _s.hx[j] + ry * _s.hy[j]
		var s: float = rx * _s.hy[j] - ry * _s.hx[j]
		if absf(s) < HALF_W or f < -HALF_L or f > HALF_L + _s.v[j] * LOOK_S:
			continue
		var to: float = s + (dx * _s.hy[j] - dy * _s.hx[j]) * STEP_M
		if absf(to) < HALF_W + KEEP_M or to * s < 0.0:
			return true
	return false


func _drives(j: int) -> bool:
	if _s.alive[j] == 0 or _s.v[j] <= MOVES_V:
		return false
	return _s.kind[j] == SimConst.K_CAR or _s.kind[j] == SimConst.K_PCAR
