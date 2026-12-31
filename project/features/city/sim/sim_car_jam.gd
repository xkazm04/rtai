class_name CitySimCarJam
extends RefCounted
## n45 city jam (--city-spell-n45, CitySimBackend.set_city_spell(1)): who stands in a junction and
## cannot leave shuts no more of it than he stands on, and nobody waits for a turn that cannot come
## (twin of native car_jam.cpp, op for op). Two queues, nose to nose beside a parked car, each held
## the other's junction shut for ever: a car on its way to the left behind one that stood still, one
## half out of the junction with its whole way still its own, and one that had waited longest and
## could not go.

const CLEAR_M: float = 6.5  # CitySimCarCross: this far past the centre it is off the crossing lanes
const NOSE_M: float = 2.8  # nearer to the centre its nose is out of the quarter it came in by
const TAIL_M: float = 2.0  # this far past the centre it stands in its last quarter only
const TURN_S: float = 4.0  # CitySimCarCross: waited this long, it is let in before later ones
const AHEAD_M: float = 8.0  # a car standing this close ahead holds this one
const STILL: float = 0.3  # m/s: it stands
const LANE_HALF_M: float = 1.8

var _s: CitySimState
var _h: CitySimHash


func _init(state: CitySimState, hash_grid: CitySimHash) -> void:
	_s = state
	_h = hash_grid


## Metres from car i to the centre of its junction, along its direction.
func _dist(i: int) -> float:
	var d: int = _s.dir[i]
	var dx: float = (_s.jx[i] - _s.px[i]) * CitySimState.DX[d]
	return dx + (_s.jy[i] - _s.py[i]) * CitySimState.DY[d]


## Car i is in the junction, but no farther than in the quarter it came in by.
func edge(i: int) -> bool:
	if not _s.city_spell or _s.dir[i] != int(_s.t1[i]):
		return false
	var dist: float = _dist(i)
	return dist < CLEAR_M and dist > NOSE_M


## The quarters (CitySimCarCross.quarters) car j keeps from others: its way while it is let in, the
## last quarter once its tail is there, the first while it stands at the edge without a turn.
func way(j: int) -> int:
	var d: int = _s.dir[j]
	var nd: int = _s.ndir[j]
	var out: float = (_s.px[j] - _s.jx[j]) * CitySimState.DX[d]
	out += (_s.py[j] - _s.jy[j]) * CitySimState.DY[d]
	if d == nd and out > CLEAR_M:
		return 0
	if _s.res[j] < 0:
		return 1 << ((4 - d) % 4) if edge(j) else 0
	if d == nd and out > TAIL_M:
		return 1 << ((5 - nd) % 4)
	return CitySimCarCross.quarters(int(_s.t1[j]), nd)


func _is_car(j: int) -> bool:
	return _s.alive[j] != 0 and (_s.kind[j] == SimConst.K_CAR or _s.kind[j] == SimConst.K_PCAR)


## Car j is a car on its way over car i's junction.
func _same(i: int, j: int) -> bool:
	if j == i or not _is_car(j):
		return false
	return _s.ndir[j] >= 0 and _s.jx[j] == _s.jx[i] and _s.jy[j] == _s.jy[i]


## This car cannot go whoever lets it: at the edge one stands right ahead of it, outside one stands
## in the junction across its way. Like a full exit: nobody waits for its turn, and from outside it
## takes another way in time.
func shut(i: int, r: CitySimCarRoute) -> bool:
	if not _s.city_spell:
		return false
	if edge(i):
		return _behind(i, r)
	var mine: int = CitySimCarCross.quarters(r.d, _s.ndir[i])
	for j: int in _h.query(_s.jx[i], _s.jy[i], 2):
		if not _same(i, j) or _s.v[j] >= STILL or int(_s.t1[j]) == r.d:
			continue
		if _dist(j) < CLEAR_M and (way(j) & mine) != 0:
			return true
	return false


## A car stands right ahead of this one.
func _behind(i: int, r: CitySimCarRoute) -> bool:
	for j: int in _h.query(_s.px[i], _s.py[i], 2):
		if j == i or not _is_car(j):
			continue
		var rx: float = _s.px[j] - _s.px[i]
		var ry: float = _s.py[j] - _s.py[i]
		var al: float = rx * r.ddx + ry * r.ddy
		var lat: float = absf(rx * r.ddy - ry * r.ddx)
		if al > 0.0 and al < AHEAD_M and lat < LANE_HALF_M and _s.v[j] < STILL:
			return true
	return false


## CitySimCarCross.taken with the switch on.
func taken(i: int, r: CitySimCarRoute) -> bool:
	var at_edge: bool = edge(i)
	var mine: int = CitySimCarCross.quarters(r.d, _s.ndir[i])
	for j: int in _h.query(_s.jx[i], _s.jy[i], 7):
		if not _same(i, j) or int(_s.t1[j]) == r.d:
			continue
		if (way(j) & mine) != 0:
			return true
		if at_edge or _s.res[j] >= 0:  # who is in it goes before those who wait outside
			continue
		if _s.sx[j] != 0.0 or _s.t2[j] <= maxf(_s.t2[i], TURN_S):
			continue
		if (CitySimCarCross.quarters(int(_s.t1[j]), _s.ndir[j]) & mine) != 0:
			return true
	return false
