extends RefCounted
## wk 04 AI-07: Rivet's scripted route for dev/sim/police_run.gd. It runs the 8 m road-tile graph
## from the road tile nearest the start: tile centre to tile centre, at a junction a draw from the
## run's own stream among the exits that do not lead back toward the start (any exit when none
## does), never a U-turn unless the road ends. A car rides the lane right of the centre line; a
## man on foot walks the first sidewalk cell to the right of the road (searched per tile, the
## offset eased at his own pace so he never jumps).

const DX: Array[int] = [1, 0, -1, 0]
const DY: Array[int] = [0, 1, 0, -1]
const TILE_M: float = 8.0
const CAR_LANE_M: float = 2.0
const WALK_SCAN_M: Array[float] = [3.5, 4.5, 5.5, 6.5, 7.5, 8.5, 9.5, 10.5, 11.5]
const SEARCH_TILES: int = 6

var pos: Vector2 = Vector2.ZERO
var head: Vector2 = Vector2.RIGHT
var ok: bool = false
var _sim: CitySimBackend
var _rng: RandomNumberGenerator
var _car: bool = false
var _start: Vector2 = Vector2.ZERO
var _tile: Vector2i = Vector2i.ZERO
var _dir: int = 0
var _along: float = 0.0
var _off: float = 0.0
var _off_want: float = 0.0


func _init(sim: CitySimBackend, rng: RandomNumberGenerator, car: bool) -> void:
	_sim = sim
	_rng = rng
	_car = car


## Finds the road tile nearest `start` (after the first sim step has loaded the chunks there).
func begin(start: Vector2) -> bool:
	_start = start
	var t0: Vector2i = Vector2i(floori(start.x / TILE_M), floori(start.y / TILE_M))
	for r: int in SEARCH_TILES:
		for dy: int in range(-r, r + 1):
			for dx: int in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) == r and _road(t0 + Vector2i(dx, dy)):
					_tile = t0 + Vector2i(dx, dy)
					_dir = _pick(true)
					ok = _dir >= 0
					_retarget()
					pos = _point()
					return ok
	return false


## Moves `metres` along the route; returns the new position.
func advance(metres: float) -> Vector2:
	if not ok:
		return pos
	_along += metres
	while _along >= TILE_M:
		_along -= TILE_M
		_tile += Vector2i(DX[_dir], DY[_dir])
		var d: int = _pick(false)
		if d < 0:
			d = (_dir + 2) % 4
		_dir = d
		_retarget()
	_off = move_toward(_off, _off_want, metres)
	pos = _point()
	return pos


func _point() -> Vector2:
	var c: Vector2 = (Vector2(_tile) + Vector2(0.5, 0.5)) * TILE_M
	head = Vector2(DX[_dir], DY[_dir])
	var right: Vector2 = Vector2(-head.y, head.x)
	return c + head * _along + right * _off


func _retarget() -> void:
	if _car:
		_off_want = CAR_LANE_M
		_off = CAR_LANE_M
		return
	var c: Vector2 = (Vector2(_tile) + Vector2(0.5, 0.5)) * TILE_M
	var right: Vector2 = Vector2(-DY[_dir], DX[_dir])
	for m: float in WALK_SCAN_M:
		var p: Vector2 = c + right * m
		if _sim.cell_at(p.x, p.y) == SimConst.C_WALK:
			_off_want = m
			return


## The next direction out of `_tile`: -1 when no road leaves it (but back).
func _pick(any: bool) -> int:
	var here: float = _centre(_tile).distance_to(_start)
	var away: Array[int] = []
	var open: Array[int] = []
	for k: int in 4:
		if not any and k == (_dir + 2) % 4:
			continue
		var next: Vector2i = _tile + Vector2i(DX[k], DY[k])
		if not _road_along(next, k):
			continue
		open.append(k)
		if _centre(next).distance_to(_start) >= here:
			away.append(k)
	var pool: Array[int] = away if not away.is_empty() else open
	if pool.is_empty():
		return -1
	if pool.has(_dir) and _rng.randf() < 0.5:
		return _dir
	return pool[_rng.randi_range(0, pool.size() - 1)]


func _centre(t: Vector2i) -> Vector2:
	return (Vector2(t) + Vector2(0.5, 0.5)) * TILE_M


func _road(t: Vector2i) -> bool:
	var code: int = _sim.tile_at(_centre(t).x, _centre(t).y)
	return code == SimConst.T_ROAD_H or code == SimConst.T_ROAD_V or code == SimConst.T_INTER


## A road tile a car can enter heading `k` (a straight road only along its own axis).
func _road_along(t: Vector2i, k: int) -> bool:
	var code: int = _sim.tile_at(_centre(t).x, _centre(t).y)
	if code == SimConst.T_INTER:
		return true
	if code == SimConst.T_ROAD_H:
		return k == 0 or k == 2
	return code == SimConst.T_ROAD_V and (k == 1 or k == 3)
