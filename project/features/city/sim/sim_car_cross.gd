class_name CitySimCarCross
extends RefCounted
## n45 (--traffic-n45, CitySimBackend.set_traffic(1)): who may enter a junction (twin of native
## car_cross.cpp, op for op). The first car of a lane enters when its exit has room for it and
## nobody whose way crosses its own is inside; ways that do not cross share the junction; the
## longest waiting goes first, and one that is held outside gives its turn back. Cars use t1 (the
## side it came from), t2 (s it has waited first at the line of this junction) and sx (s its exit
## was full; let in: s it was held). Also the turn back at a dead end.

const CLEAR_M: float = 6.5  # this far past the centre its tail is off the crossing lanes
const TURN_S: float = 4.0  # a car that waited this long is let in before later ones
const REPLAN_S: float = 5.0  # its exit full this long: another way
const ROOM_M: float = 22.0  # free road past the centre: the car and its gap
const HELD_S: float = 3.0  # let in and standing before the junction this long: others may go
const NO_CAP: float = 99.0

## This step's car: it waits at the line; the m/s it may do at a dead end.
var waiting: bool = false
var cap: float = NO_CAP
var _s: CitySimState
var _h: CitySimHash
var _r: CitySimCarRoute
var _pass: CitySimCarPass
var _jam: CitySimCarJam


func _init(state: CitySimState, hash_grid: CitySimHash, route: CitySimCarRoute) -> void:
	_s = state
	_h = hash_grid
	_r = route
	_pass = CitySimCarPass.new(state, hash_grid)
	_jam = CitySimCarJam.new(state, hash_grid)


## Before the route's plan(): how far ahead it looks, and false while the car waits to turn back at
## a dead end.
func may_plan(i: int, x: float, y: float) -> bool:
	_r.ahead = _ahead(x, y)
	var t: int = _s.tile_at(x + _r.ddx * _r.ahead, y + _r.ddy * _r.ahead)
	return not CitySimCarRoute.dead_end(t) or _turn_back(i, x, y)


## The nearest junction within CAR_TIDY_AHEAD, so a car that appears close to one does not look
## past it.
func _ahead(x: float, y: float) -> float:
	var a: float = 2.0
	while a < SimConst.CAR_TIDY_AHEAD:
		if _s.tile_at(x + _r.ddx * a, y + _r.ddy * a) == SimConst.T_INTER:
			return a
		a += 8.0
	return SimConst.CAR_TIDY_AHEAD


## At a dead end: true once the other lane is free to turn back into; until then it rolls up to it.
func _turn_back(i: int, x: float, y: float) -> bool:
	var other: float = _s.lane[i] - 2.0 * CitySimState.LANE_OFF[_r.d]
	if not _pass.obst_in([x, y, other, -14.0, 8.0], _r):
		if lane_free([x, y, other, -16.0, 26.0], i):
			return true
	cap = 0.0 if _s.tile_at(x + _r.ddx * 12.0, y + _r.ddy * 12.0) == SimConst.T_VOID else 4.0
	return false


## Car i, dist metres from the centre of the junction it wants and not let in yet.
func admit(i: int, x: float, y: float, dist: float, dt: float) -> void:
	waiting = true
	if not _first(i, x, y, dist):
		return
	_s.t2[i] += dt
	if not room(i) or _jam.shut(i, _r):
		_s.sx[i] += dt
		if _s.sx[i] > REPLAN_S and not _jam.edge(i):
			_s.ndir[i] = -1
			waiting = false
		return
	_s.sx[i] = 0.0
	if taken(i):
		return
	_s.t2[i] = 0.0
	_s.res[i] = tile_of(i)
	waiting = false


## Car i is let in, dist metres before the centre: one that something holds outside the junction
## gives its turn back, or it would shut the junction for every other arm.
func give_back(i: int, dist: float, dt: float) -> void:
	var inside: bool = dist < CLEAR_M and not _jam.edge(i)  # n45 city jam: at its edge it does too
	if inside or _s.v[i] >= 0.3 or (_s.flags[i] & SimConst.F_PASSING) != 0:
		_s.sx[i] = 0.0
		return
	_s.sx[i] += dt
	if _s.sx[i] > HELD_S:
		_s.res[i] = -1
		_s.t2[i] = 0.0
		_s.sx[i] = 0.0


func tile_of(i: int) -> int:
	return floori(_s.jy[i] / 8.0) * SimConst.TW + floori(_s.jx[i] / 8.0)


## No car between this one and the junction centre that is not already let in.
func _first(i: int, x: float, y: float, dist: float) -> bool:
	var jt: int = tile_of(i)
	for j: int in _h.query(x + _r.ddx * 14.0, y + _r.ddy * 14.0, 5):
		if j == i or not is_car(j) or _s.res[j] == jt:
			continue
		var rx: float = _s.px[j] - x
		var ry: float = _s.py[j] - y
		var al: float = rx * _r.ddx + ry * _r.ddy
		var lat: float = absf(rx * _r.ddy - ry * _r.ddx)
		if al < 0.0 or al > dist or lat >= 1.8 or (al == 0.0 and j > i):
			continue
		return false
	return true


## Room on the exit's lane for one more car: nothing standing within ROOM_M of the centre.
func room(i: int) -> bool:
	var nd: int = _s.ndir[i]
	var horiz: bool = nd == 0 or nd == 2
	var nx: float = CitySimState.DX[nd]
	var ny: float = CitySimState.DY[nd]
	for k: int in range(0, _s.obst.size(), 2):
		var eo: float = (_s.obst[k] - _s.jx[i]) * nx + (_s.obst[k + 1] - _s.jy[i]) * ny
		var lo: float = absf((_s.obst[k + 1] if horiz else _s.obst[k]) - _s.nlane[i])
		if eo > -4.0 and eo < 18.0 and lo < 1.8:
			return false
	for j: int in _h.query(_s.jx[i] + nx * 9.0, _s.jy[i] + ny * 9.0, 5):
		if j == i or not is_car(j):
			continue
		var e: float = (_s.px[j] - _s.jx[i]) * nx + (_s.py[j] - _s.jy[i]) * ny
		var lat: float = absf((_s.py[j] if horiz else _s.px[j]) - _s.nlane[i])
		if _coming(i, j) and (_s.dir[j] != nd or (e < 5.0 and _s.v[j] < 4.0)):
			return false
		if lat >= 1.8 or e <= -4.0 or e >= ROOM_M:
			continue
		if e > 5.0 if _s.dir[j] != nd else _s.v[j] < (4.0 if e < 13.0 else 3.0):
			return false
	return true


## Car j is let in for car i's exit: until it is there it takes the room.
func _coming(i: int, j: int) -> bool:
	var here: bool = _s.jx[j] == _s.jx[i] and _s.jy[j] == _s.jy[i]
	return here and _s.res[j] >= 0 and _s.ndir[j] == _s.ndir[i]


## The street in direction dir ends at the city's edge before the next junction: few turn into it.
static func blind(s: CitySimState, icx: float, icy: float, dir: int) -> bool:
	for k: int in range(2, 18):
		var dx: float = CitySimState.DX[dir] * 8.0 * k
		var t: int = s.tile_at(icx + dx, icy + CitySimState.DY[dir] * 8.0 * k)
		if t == SimConst.T_INTER:
			return false
		if t == SimConst.T_VOID:
			return true
	return false


## A car whose way crosses this one's is in the junction, or has waited longer for it and has room.
func taken(i: int) -> bool:
	if _s.city_spell:
		return _jam.taken(i, _r)
	var jt: int = tile_of(i)
	for j: int in _h.query(_s.jx[i], _s.jy[i], 7):
		if j == i or not is_car(j) or _s.ndir[j] < 0:
			continue
		if _s.jx[j] != _s.jx[i] or _s.jy[j] != _s.jy[i]:
			continue
		if apart(_r.d, _s.ndir[i], int(_s.t1[j]), _s.ndir[j]):
			continue
		var dj: int = _s.dir[j]
		var out_x: float = (_s.px[j] - _s.jx[j]) * CitySimState.DX[dj]
		var out: float = out_x + (_s.py[j] - _s.jy[j]) * CitySimState.DY[dj]
		if dj == _s.ndir[j] and out > CLEAR_M:
			continue
		if _s.res[j] == jt:
			return true
		var could_go: bool = _s.res[j] < 0 and _s.sx[j] == 0.0
		if could_go and _s.t2[j] > maxf(_s.t2[i], TURN_S):
			return true
	return false


## No car on a lane line, or steering for it. p = [x, y, the line, a, b]: within (a, b) metres along
## the car's direction.
func lane_free(p: Array[float], i: int) -> bool:
	var horiz: bool = _r.d == 0 or _r.d == 2
	var ln: float = p[2]
	var m: float = (p[3] + p[4]) * 0.5
	var r: int = floori((p[4] - m) / SimConst.HC) + 1
	var qx: float = p[0] + _r.ddx * m if horiz else ln
	var qy: float = ln if horiz else p[1] + _r.ddy * m
	for j: int in _h.query(qx, qy, r):
		if j == i or not is_car(j):
			continue
		var al: float = (_s.px[j] - p[0]) * _r.ddx + (_s.py[j] - p[1]) * _r.ddy
		var lat: float = absf((_s.py[j] if horiz else _s.px[j]) - ln)
		if not (al > p[3] and al < p[4]):
			continue
		if lat < 1.8 or (_s.lane[j] == ln and lat < 6.0 and _s.dir[j] % 2 == _r.d % 2):
			return false
	return true


func is_car(j: int) -> bool:
	return _s.alive[j] != 0 and (_s.kind[j] == SimConst.K_CAR or _s.kind[j] == SimConst.K_PCAR)


## The quarters of the junction a way uses, as bits round it (south-west, south-east, north-east,
## north-west): the first it enters, then one more each for straight, left and back.
static func quarters(a: int, n: int) -> int:
	var count: int = [2, 1, 4, 3][(n - a + 4) % 4]
	var bits: int = 0
	for k: int in count:
		bits |= 1 << ((4 - a + k) % 4)
	return bits


## Ways (from a to n) and (from b to m) never cross: the same lane, or no quarter shared.
static func apart(a: int, n: int, b: int, m: int) -> bool:
	return a == b or (quarters(a, n) & quarters(b, m)) == 0
