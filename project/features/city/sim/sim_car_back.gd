class_name CitySimCarBack
extends RefCounted
## n45 (--swing-back-n45, CitySimBackend.set_swing_back(1), over the tidy traffic): the car on its
## way back into its lane from round an obstacle meets one that comes (twin of native car_back.cpp,
## op for op). It rolls on while its next metre stays clear of that car and its own lane is free;
## the other waits until it is out of its way.

const OFF_M: float = 1.0  # this far off its lane line a car is still on its way back
const PAST_M: float = 18.0  # the obstacle it went round is this near behind it
const LANES_M: float = 6.0  # across both lanes
const AWAY_M: float = 2.6  # across: hulls this far apart go by each other
const AIM_M: float = 4.0  # it steers for a point this far ahead (6 m otherwise)
const BACK_M: float = 5.0  # the obstacle this far behind: it turns in (7 m otherwise)
const HOLD_M: float = 24.0  # one that comes leaves this much to one still out (16 m otherwise)
const SEE_M: float = 36.0  # and sees it this far off (26 m otherwise)
const YIELD_M: float = 34.0  # hardly out and one comes this near: it lets that one by
const ROLL_V: float = 4.0
const ROLL_M: float = 1.2  # its next metre, longer than it needs to stop
const LOOK_S: float = 0.5  # and where the other one is by then
const KEEP_M: float = 0.4  # air between the hulls
const HALF_L: float = 2.9  # a van
const HALF_W: float = 1.08

## This step's car is on its way back and its own lane is free for it.
var on: bool = false
var _s: CitySimState
var _r: CitySimCarRoute
var _cross: CitySimCarCross
var _p: PackedFloat64Array  # its x, y, heading


func _init(state: CitySimState, cross: CitySimCarCross, route: CitySimCarRoute) -> void:
	_s = state
	_r = route
	_cross = cross


## Car i, driving in direction d, is off its lane line and an obstacle stands in that lane behind
## it: it comes back from round it (a car that turns into a street is off its line too).
func _out(i: int, d: int) -> bool:
	var horiz: bool = d == 0 or d == 2
	if absf((_s.py[i] if horiz else _s.px[i]) - _s.lane[i]) <= OFF_M:
		return false
	for k: int in range(0, _s.obst.size(), 2):
		var ox: float = _s.obst[k]
		var oy: float = _s.obst[k + 1]
		var al: float = (ox - _s.px[i]) * CitySimState.DX[d] + (oy - _s.py[i]) * CitySimState.DY[d]
		if al < 0.0 and al > -PAST_M and absf((oy if horiz else ox) - _s.lane[i]) < 1.8:
			return true
	return false


## p = [x, y, heading x, heading y] of car i after it steered.
func begin(i: int, p: PackedFloat64Array) -> void:
	_p = p
	on = false
	if not _s.swing_back or (_s.flags[i] & SimConst.F_PASSING) != 0:
		return
	if not _out(i, _r.d) or p[2] * _r.ddx + p[3] * _r.ddy < 0.7:
		return
	on = _cross.lane_free([p[0], p[1], _s.lane[i], -7.0, 9.0], i)


func aim(i: int) -> float:
	var out: bool = _s.swing_back and (_s.flags[i] & SimConst.F_PASSING) == 0
	return AIM_M if out and _out(i, _r.d) else 6.0


func past(was: float) -> float:
	return BACK_M if _s.swing_back else was


## Car j comes round an obstacle on this car's side of the road.
func _comes(j: int) -> bool:
	var opposite: bool = _s.dir[j] == (_r.d + 2) % 4
	return _s.swing_back and opposite and (_s.flags[j] & SimConst.F_PASSING) != 0


func hold(j: int) -> float:
	return HOLD_M if _comes(j) else 16.0


func see(j: int) -> float:
	return SEE_M if _comes(j) else 26.0


## Cells round this car's nose it looks at.
func cells() -> int:
	return 7 if _s.swing_back else 4


## Car i has just begun to pull out and one comes on line `other`: that one has the way.
func yields(i: int, x: float, y: float, other: float) -> bool:
	if not _s.swing_back:
		return false
	var at: float = y if _r.d == 0 or _r.d == 2 else x
	return absf(at - _s.lane[i]) <= OFF_M and not _cross.lane_free([x, y, other, 0.0, YIELD_M], i)


## The speed car j, al metres ahead and facing it, allows the one on its way back.
func meet(j: int, al: float) -> float:
	var was: float = maxf(0.0, al - 8.0) * 0.8
	var dx: float = _s.px[j] + _s.hx[j] * _s.v[j] * LOOK_S - (_p[0] + _p[2] * ROLL_M)
	var dy: float = _s.py[j] + _s.hy[j] * _s.v[j] * LOOK_S - (_p[1] + _p[3] * ROLL_M)
	return maxf(was, ROLL_V) if _apart(dx, dy, j) else 0.0


## How far across this car's way car j counts as in it: one on its way back until it is clear.
func lat_of(j: int, lane_half: float) -> float:
	if _comes(j):
		return LANES_M
	if not _s.swing_back or _s.dir[j] != (_r.d + 2) % 4 or not _out(j, _s.dir[j]):
		return lane_half
	return AWAY_M


## The two hulls, (dx, dy) between their middles, keep KEEP_M of air on one of their four axes.
func _apart(dx: float, dy: float, j: int) -> bool:
	var ax: float = _p[2]
	var ay: float = _p[3]
	var bx: float = _s.hx[j]
	var by: float = _s.hy[j]
	var c: float = absf(ax * bx + ay * by)
	var s: float = absf(ax * by - ay * bx)
	var along: float = HALF_L + HALF_L * c + HALF_W * s + KEEP_M
	var beside: float = HALF_W + HALF_L * s + HALF_W * c + KEEP_M
	if absf(dx * ax + dy * ay) >= along or absf(dx * ay - dy * ax) >= beside:
		return true
	return absf(dx * bx + dy * by) >= along or absf(dx * by - dy * bx) >= beside
