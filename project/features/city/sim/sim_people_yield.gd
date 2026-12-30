class_name CitySimPeopleYield
extends RefCounted
## n45 (--traffic-n45, CitySimBackend.set_traffic(1)): somebody crossing a road does not walk on the
## spot against the side of a car, nor against what stands at the far kerb (twin of native
## people_yield.cpp, op for op). He stops short of it, and when it is still there after WAIT_S he
## goes back the way he came. `stuck` is the seconds he has stood.

enum { GO, STAND, BACK }

const WAIT_S: float = 3.0
const LOOK_M: float = 0.5
const HALF_L: float = 2.75
const HALF_W: float = 1.35

var _s: CitySimState
var _h: CitySimHash
var _look: CitySimPeopleLook


func _init(state: CitySimState, hash_grid: CitySimHash, look: CitySimPeopleLook) -> void:
	_s = state
	_h = hash_grid
	_look = look


## What walker i, about to step along (dx, dy) at spd, does instead.
func step(i: int, dx: float, dy: float, spd: float, dt: float) -> int:
	var held: bool = spd <= 0.0 and _s.vmax[i] > 0.0
	if not held and _s.tier[i] == 0 and (_s.flags[i] & SimConst.F_CROSSING) != 0:
		held = _car_ahead(i, dx, dy)
		if not held and _s.city_spell:
			held = _look.car_comes(_s.px[i], _s.py[i], dx, dy)
	if not held:
		_s.stuck[i] = 0.0
		return GO
	_s.stuck[i] += dt
	if _s.stuck[i] < WAIT_S:
		return STAND
	_s.stuck[i] = 0.0
	_s.flags[i] = _s.flags[i] | SimConst.F_CROSSING
	return BACK


## A car's hull LOOK_M ahead, and he walks towards it.
func _car_ahead(i: int, dx: float, dy: float) -> bool:
	for j: int in _h.query(_s.px[i], _s.py[i], 1):
		if _s.alive[j] == 0:
			continue
		if _s.kind[j] != SimConst.K_CAR and _s.kind[j] != SimConst.K_PCAR:
			continue
		var rx: float = _s.px[i] - _s.px[j]
		var ry: float = _s.py[i] - _s.py[j]
		if rx * dx + ry * dy >= 0.0:
			continue
		rx += dx * LOOK_M
		ry += dy * LOOK_M
		var f: float = rx * _s.hx[j] + ry * _s.hy[j]
		var s: float = rx * _s.hy[j] - ry * _s.hx[j]
		if absf(f) < HALF_L and absf(s) < HALF_W:
			return true
	return false
