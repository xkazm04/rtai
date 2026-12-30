class_name CitySimPeopleAside
extends RefCounted
## n45 (--city-spell-n45, CitySimBackend.set_city_spell(1)): a walker makes way before he touches
## (twin of native people_aside.cpp, op for op). The crowd only pushes two people straight apart, so
## two who met on one line walked on the spot against each other. Now who walks at another steps to
## his own right, or away from one who is not on his line, and goes on; round one who stands, or who
## is slower, and round Rivet when he stands. It is a sidestep: his way and his pace stay.

const LOOK_M: float = 2.6
const WIDE_M: float = 0.75  # across: nobody touches (the crowd parts at 0.7)
const LINE_M: float = 0.15  # nearer than this to his line two are head-on
const SIDE_V: float = 0.7
const FEEL_M: float = 0.6  # the ground this far to the side has to be free
const WALK_V: float = 2.0  # who is faster runs: he shoves
const STANDS_V: float = 0.5
const CLOSING_V: float = 0.05

var _s: CitySimState
var _h: CitySimHash
var _body: CitySimBody
var _al: float = 0.0  # the nearest one in the way: how far on, across (+ = right), how he comes
var _la: float = 0.0
var _who: int = -1
var _meets: bool = false


func _init(state: CitySimState, hash_grid: CitySimHash, body: CitySimBody) -> void:
	_s = state
	_h = hash_grid
	_body = body


## How fast (m/s, + = his right) walker i steps aside; p = [x, y, his way x, his way y, his pace].
func side(i: int, p: PackedFloat64Array) -> float:
	if not _s.city_spell or p[4] <= 0.0 or p[4] > WALK_V or _s.mode[i] != SimConst.M_WALK:
		return 0.0
	_al = LOOK_M
	_who = -1
	_people(i, p)
	_rivet(p[0], p[1], p[2], p[3])
	return SIDE_V * _way(p[0], p[1], p[2], p[3]) if _who != -1 else 0.0


## 1 to his right, -1 to his left, 0 straight on.
func _way(x: float, y: float, dx: float, dy: float) -> float:
	var right: bool = _free(x, y, dx, dy)
	var left: bool = _free(x, y, -dx, -dy)
	if _la > LINE_M:
		return -1.0 if left else 0.0
	if _la < -LINE_M or right:
		return 1.0 if right else 0.0
	if _meets and _free(_s.px[_who], _s.py[_who], -dx, -dy):
		return 0.0  # he has room on his right and steps there
	return -1.0 if left else 0.0


func _people(i: int, p: PackedFloat64Array) -> void:
	var dx: float = p[2]
	var dy: float = p[3]
	for j: int in _h.query(p[0] + dx * 1.3, p[1] + dy * 1.3, 1):
		if j == i or _s.alive[j] == 0 or _s.mode[j] == SimConst.M_DEAD:
			continue
		if _s.kind[j] != SimConst.K_PED and _s.kind[j] != SimConst.K_COP:
			continue
		var rx: float = _s.px[j] - p[0]
		var ry: float = _s.py[j] - p[1]
		var al: float = rx * dx + ry * dy
		var la: float = ry * dx - rx * dy
		if al <= 0.0 or al >= _al or absf(la) >= WIDE_M:
			continue
		var his: float = (_s.hx[j] * dx + _s.hy[j] * dy) * _s.v[j]
		if p[4] - his <= CLOSING_V:
			continue
		_al = al
		_la = la
		_who = j
		_meets = his < -STANDS_V


func _rivet(x: float, y: float, dx: float, dy: float) -> void:
	var b: PackedFloat64Array = _body.spec
	var vx: float = b[SimConst.BD_VX]
	var vy: float = b[SimConst.BD_VY]
	if b[SimConst.BD_ON] == 0.0 or vx * vx + vy * vy > STANDS_V * STANDS_V:
		return
	var rx: float = b[SimConst.BD_X] - x
	var ry: float = b[SimConst.BD_Y] - y
	var al: float = rx * dx + ry * dy
	var la: float = ry * dx - rx * dy
	if al <= 0.0 or al >= _al or absf(la) >= b[SimConst.BD_R] + b[SimConst.BD_RP] + 0.05:
		return
	_al = al
	_la = la
	_who = SimConst.CAP
	_meets = false


## The ground to the right of (x, y), for one who goes along (dx, dy), and a step further on: the
## pavement for who is on it, whatever is not solid for who crosses.
func _free(x: float, y: float, dx: float, dy: float) -> bool:
	var on_walk: bool = _s.cell_at(x, y) == SimConst.C_WALK
	var ax: float = x - dy * FEEL_M
	var ay: float = y + dx * FEEL_M
	var a: int = _s.cell_at(ax, ay)
	var b: int = _s.cell_at(ax + dx * FEEL_M, ay + dy * FEEL_M)
	if b < SimConst.C_LANE or b > SimConst.C_WALK:
		return false
	return a == SimConst.C_WALK if on_walk else a >= SimConst.C_LANE and a <= SimConst.C_WALK
