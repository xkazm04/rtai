class_name CitySimCarTidy
extends RefCounted
## n45 (--traffic-n45, CitySimBackend.set_traffic(1)): speed and passing of a tidy car (twin of
## native car_tidy.cpp, op for op). Every tier keeps a gap to the car ahead in its lane, yields to
## what crosses its nose and only pulls round an obstacle when it can get back in. The junction is
## CitySimCarCross.

const GAP_M: float = 7.0  # centre to centre behind a standing car (a van is 5.8 m long)
const OBST_GAP_M: float = 7.5  # from an obstacle point: room to swing out
const LANE_HALF_M: float = 1.8  # a car this near a lane line is on it
const PASS_WAIT_S: float = 2.5
const PASS_BACK_M: float = 7.0
const PASS_V: float = 8.0
const PASS_CLEAR_M: float = 56.0  # free oncoming road before it pulls out
const TURNED: float = 0.7  # heading along the lane: under it the car is still turning
const TURN_BACK_V: float = 3.5  # a U-turn at a dead end
const NOSE_M: float = 2.6  # who stands beside the car, not before its nose, does not hold it

## This step's car: stands behind another one (the stuck clock waits); its place and heading.
var queued: bool = false
var cross: CitySimCarCross
var swing: CitySimCarBack  # n45: set_swing_back(1)
var _s: CitySimState
var _h: CitySimHash
var _r: CitySimCarRoute
var _x: float = 0.0
var _y: float = 0.0
var _hx: float = 0.0
var _hy: float = 0.0
var _straight: bool = true


func _init(state: CitySimState, hash_grid: CitySimHash, route: CitySimCarRoute) -> void:
	_s = state
	_h = hash_grid
	_r = route
	cross = CitySimCarCross.new(state, hash_grid, route)
	swing = CitySimCarBack.new(state, cross, route)


## True when car i drives by these rules: all but a pursuing police car.
func begin(i: int) -> bool:
	queued = false
	cross.waiting = false
	cross.cap = CitySimCarCross.NO_CAP
	return _s.tidy and not CitySimPoliceCars.pursuer(_s, i)


func speed(i: int, x: float, y: float, hx: float, hy: float) -> float:
	_x = x
	_y = y
	_hx = hx
	_hy = hy
	_straight = hx * _r.ddx + hy * _r.ddy >= TURNED
	var vdes: float = _own_speed(i)
	swing.begin(i, PackedFloat64Array([x, y, hx, hy]))
	for j: int in _h.query(x + hx * 8.0, y + hy * 8.0, swing.cells()):
		if j == i or _s.alive[j] == 0:
			continue
		if cross.is_car(j):
			vdes = minf(vdes, _behind(i, j))
		elif _s.mode[j] != SimConst.M_DEAD:
			var rx: float = _s.px[j] - x
			var ry: float = _s.py[j] - y
			var f: float = rx * hx + ry * hy
			if f > NOSE_M and f < 7.0 and absf(rx * hy - ry * hx) < 1.6:
				vdes = minf(vdes, maxf(0.0, f - 3.0) * 1.5)
	for k: int in range(0, _s.obst.size(), 2):
		var ox: float = _s.obst[k] - x
		var oy: float = _s.obst[k + 1] - y
		var of: float = ox * hx + oy * hy
		if of > 0.0 and of < 14.0 and absf(ox * hy - oy * hx) < 2.1:
			vdes = minf(vdes, maxf(0.0, of - OBST_GAP_M) * 1.4)
	return vdes


## The speed with nobody about: turning, passing, rolling up to the junction's line.
func _own_speed(i: int) -> float:
	var vdes: float = minf(_s.vmax[i], cross.cap)
	if not _straight:
		vdes = minf(vdes, TURN_BACK_V if _s.ndir[i] < 0 else 7.0)
	if _s.ndir[i] >= 0 and _s.ndir[i] != _r.d:
		vdes = minf(vdes, 7.0)
	if (_s.flags[i] & SimConst.F_PASSING) != 0:
		vdes = minf(vdes, PASS_V)
	if cross.waiting:
		var dist: float = (_s.jx[i] - _x) * _r.ddx + (_s.jy[i] - _y) * _r.ddy - 14.0
		vdes = minf(vdes, maxf(0.0, dist))
	return vdes


## The speed car j allows: behind it in the lane its speed and the gap, facing it a long brake,
## across the nose a stop (of two that block each other the lower slot goes first).
func _behind(i: int, j: int) -> float:
	var free: float = _s.vmax[i]
	var rx: float = _s.px[j] - _x
	var ry: float = _s.py[j] - _y
	var al: float = rx * _r.ddx + ry * _r.ddy
	var lat: float = absf(rx * _r.ddy - ry * _r.ddx)
	var turn: float = _s.hx[j] * _r.ddx + _s.hy[j] * _r.ddy
	if _straight and lat < LANE_HALF_M and turn > 0.5:
		if al < 0.0 or al > 20.0 or (al == 0.0 and j > i):
			return free
		if al < 9.0 and (_s.flags[j] & SimConst.F_PARKED) == 0:
			queued = true
		return maxf(0.0, maxf(0.0, _s.v[j] * turn) + (al - GAP_M) * 1.4)
	if _straight and _joins(i, j) and lat < 6.0 and al > 0.0 and al < 20.0:
		return maxf(0.0, maxf(0.0, _s.v[j] * turn) + (al - GAP_M) * 1.4)
	if _straight and turn > -0.97 and _turns_back(j) and lat >= LANE_HALF_M and lat < 4.5:
		if al > 0.0 and al < 14.0:
			return maxf(0.0, al - 9.0) * 1.4
	var faces: bool = turn < -0.5 and al > 0.0 and al < swing.see(j)
	if faces and (swing.on or (_straight and lat < swing.lat_of(j, LANE_HALF_M))):
		return swing.meet(j, al) if swing.on else _facing(i, j, al)
	return _across(i, j, rx, ry)


## The one passing has the way until it is back in its lane.
func _facing(i: int, j: int, al: float) -> float:
	var at: float = _y if _r.d == 0 or _r.d == 2 else _x
	return maxf(0.0, al - (8.0 if absf(at - _s.lane[i]) > 1.0 else swing.hold(j))) * 0.8


## Car j swings into car i's lane from the side (a U-turn, a turn at the junction).
func _joins(i: int, j: int) -> bool:
	var passing: bool = (_s.flags[j] & SimConst.F_PASSING) != 0
	return _s.dir[j] == _r.d and _s.lane[j] == _s.lane[i] and not passing


## Car j turns back at the dead end ahead: its tail still swings through this lane.
func _turns_back(j: int) -> bool:
	return _s.dir[j] == (_r.d + 2) % 4 and _s.ndir[j] < 0


func _across(i: int, j: int, rx: float, ry: float) -> float:
	var f: float = rx * _hx + ry * _hy
	var s: float = absf(rx * _hy - ry * _hx)
	if not (f > 0.0 and f < 9.0 and s < 1.9):
		return _s.vmax[i]
	var g: float = -(rx * _s.hx[j] + ry * _s.hy[j])
	var t: float = absf(rx * _s.hy[j] - ry * _s.hx[j])
	if g > 0.0 and g < 9.0 and t < 1.9 and j > i:
		return _s.vmax[i]
	return maxf(0.0, f - 5.5) * 1.4


## How fast the nose comes round (1/s): a tidy car turns as it rolls, not on the spot (its tail
## swept the kerb), and a U-turn is tight; one that is wedged or pulls out may turn on the spot.
func turn_rate(i: int, tidy: bool, hx: float, hy: float) -> float:
	if not tidy or (_s.flags[i] & SimConst.F_PASSING) != 0 or _s.stuck[i] >= 1.0:
		return 1.5 + _s.v[i] * 0.25
	var back: bool = _s.ndir[i] < 0 and hx * _r.ddx + hy * _r.ddy < TURNED
	return 0.6 + _s.v[i] * (0.9 if back else 0.5)


## This step's junction and lane: may it enter, and the lane line it steers to.
func steer_line(i: int, x: float, y: float, pass_by: CitySimCarPass, dt: float) -> float:
	var dist: float = (_s.jx[i] - x) * _r.ddx + (_s.jy[i] - y) * _r.ddy
	if _s.ndir[i] >= 0 and _s.res[i] >= 0:
		cross.give_back(i, dist, dt)
	elif _s.ndir[i] >= 0:
		if not pass_by.obst_in([x, y, _s.lane[i], 0.0, dist - 6.0], _r):  # else _lane_line passes it
			cross.admit(i, x, y, dist, dt)
		else:
			_s.t2[i] = 0.0  # nobody waits for one that is not at the line
	return _lane_line(i, x, y, pass_by)


## The lane line car i steers to: the other lane while it goes round an obstacle in its own. As
## CitySimCarPass, plus room to come back in, and near a junction only once it is this car's.
func _lane_line(i: int, x: float, y: float, pass_by: CitySimCarPass) -> float:
	var own: float = _s.lane[i]
	var other: float = own - 2.0 * CitySimState.LANE_OFF[_r.d]
	var passing: bool = (_s.flags[i] & SimConst.F_PASSING) != 0
	if _s.tier[i] != 0:
		passing = false
	elif passing:
		passing = (
			pass_by.obst_in([x, y, own, -swing.past(PASS_BACK_M), 14.0], _r)
			or not cross.lane_free([x, y, own, -7.0, 9.0], i)
		)
		passing = passing and not swing.yields(i, x, y, other)
	elif (
		_s.stuck[i] > PASS_WAIT_S
		and pass_by.obst_in([x, y, own, 0.0, 12.0], _r)
		and not pass_by.obst_in([x, y, other, -6.0, 22.0], _r)
		and cross.lane_free([x, y, other, -8.0, PASS_CLEAR_M], i)
		and cross.lane_free([x, y, own, 2.0, 36.0], i)
	):
		passing = _s.ndir[i] < 0 or _s.res[i] >= 0 or (cross.room(i) and not cross.taken(i))
		if passing and _s.ndir[i] >= 0:
			_s.res[i] = cross.tile_of(i)
	if passing:
		_s.flags[i] = _s.flags[i] | SimConst.F_PASSING
		return other
	_s.flags[i] = _s.flags[i] & ~SimConst.F_PASSING
	return own
