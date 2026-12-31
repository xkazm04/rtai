class_name VehiclePursuitWay
extends RefCounted
## n45 (sim, --they-come-n45): the way by road from a police car to a place. The lanes lie on a 4 m
## grid (an 8 m road tile holds one each way), so a way is a row of lane centres. The cheapest is
## taken: a metre against the traffic counts WRONG times, a car that stands in the lane as BLOCK
## cells, and a start against the car's nose TURN cells, so it goes round a block rather than turn
## on the spot. Whole numbers only: a replay reproduces it.
## A whole search looks at up to 3,700 cells (4 ms at worst), so it is spread over ticks: `ask`,
## then `go` with so many cells a tick until it is `done`. `find` does it in one go.

const CELL_M: float = 4.0
const HALF: int = 30  ## the window: so many cells each way from the car
const SIDE: int = HALF * 2 + 1
const RIGHT_WAY: int = 2
const WRONG: int = 5
const BLOCK: int = 16
const TURN: int = 24
const SIDEWAYS: int = 4
const PASSED_M: float = 4.5
const GOAL_M: float = 24.0  ## no lane this near the place: there is no way to it
const STEPS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]

var done: bool = false
var found: PackedVector2Array = PackedVector2Array()  ## once done; empty: there is none
var to: Vector2 = Vector2.INF
var _svc: VehicleService = null
var _from: Vector2i = Vector2i.ZERO
var _goal: Vector2i = Vector2i.ZERO
var _head: Vector2 = Vector2.RIGHT
var _cost: Dictionary[Vector2i, int] = {}
var _back: Dictionary[Vector2i, Vector2i] = {}
var _rows: Array[Array] = []
var _row: int = 0
var _next: int = 0
var _blocked: Dictionary[Vector2i, bool] = {}
var _open: Dictionary[Vector2i, bool] = {}


## The lane centres from `b` to the lane nearest to `to`; empty: no way.
static func find(svc: VehicleService, b: VehicleBody, p_to: Vector2) -> PackedVector2Array:
	var w: VehiclePursuitWay = ask(svc, b, p_to)
	w.go(SIDE * SIDE * STEPS.size())
	return w.found


## A search from where `b` is now, not yet begun. `line`: the cars it stops behind (their ids), not
## goes round.
static func ask(
	svc: VehicleService, b: VehicleBody, p_to: Vector2, line: Array[int] = []
) -> VehiclePursuitWay:
	var w: VehiclePursuitWay = VehiclePursuitWay.new()
	w._svc = svc
	w.to = p_to
	w._from = w._nearest(b.pos)
	w._goal = w._nearest(p_to)
	w._head = b.head
	w.done = w._from == Vector2i.MAX or w._goal == Vector2i.MAX
	w._cost[w._from] = 0
	w._rows.append([w._from])
	for o: VehicleBody in svc.cars:
		if o != b and o.speed() < 1.0 and not line.has(o.id):
			w._blocked[cell(o.pos)] = true
	return w


static func cell(at: Vector2) -> Vector2i:
	return Vector2i((at / CELL_M).floor())


static func centre(c: Vector2i) -> Vector2:
	return (Vector2(c) + Vector2(0.5, 0.5)) * CELL_M


## Traffic goes `d` (an index of STEPS) in cell `c`: right-hand lanes, two cells to a road.
static func with_traffic(c: Vector2i, d: int) -> bool:
	match d:
		0:
			return posmod(c.y, 2) == 1
		1:
			return posmod(c.x, 2) == 0
		2:
			return posmod(c.y, 2) == 0
	return posmod(c.x, 2) == 1


## `b` has the first place of its `way` behind it.
static func passed(b: VehicleBody, way: PackedVector2Array) -> bool:
	var on: Vector2 = way[1] - way[0]
	return b.pos.distance_to(way[0]) < PASSED_M or (b.pos - way[0]).dot(on) > 0.0


## Metres of road to where the `way` ends.
static func left(b: VehicleBody, way: PackedVector2Array) -> float:
	return b.pos.distance_to(way[0]) + (way.size() - 1) * CELL_M


## Metres until its nose has to come round.
static func to_bend(b: VehicleBody, way: PackedVector2Array) -> float:
	for k: int in range(1, way.size()):
		var on: Vector2 = (way[k] - way[k - 1]) / CELL_M
		if b.head.dot(on) < 0.7:
			return maxf(b.pos.distance_to(way[k - 1]) - CELL_M, 0.0)
	return 100.0


func _lane(c: Vector2i) -> bool:
	if not _open.has(c):
		var q: Vector2 = centre(c)
		_open[c] = _svc.world.surface(q.x, q.y) == SimConst.C_LANE
	return _open[c]


func _nearest(at: Vector2) -> Vector2i:
	var best: Vector2i = Vector2i.MAX
	var least: float = GOAL_M
	var mid: Vector2i = cell(at)
	var reach: int = ceili(GOAL_M / CELL_M)
	for y: int in range(-reach, reach + 1):
		for x: int in range(-reach, reach + 1):
			var c: Vector2i = mid + Vector2i(x, y)
			var d: float = centre(c).distance_to(at)
			if d < least and _lane(c):
				least = d
				best = c
	return best


## Looks at `cells` more cells at the most.
func go(cells: int) -> void:
	while not done and cells > 0:
		if _next >= _rows[_row].size():
			_row += 1
			_next = 0
			done = _row >= _rows.size()
			continue
		var c: Vector2i = _rows[_row][_next]
		_next += 1
		if _cost[c] != _row:
			continue
		if c == _goal:
			found = _path(_back, _from, _goal)
			done = true
			return
		_spread(c)
		cells -= 1


func _spread(c: Vector2i) -> void:
	for d: int in STEPS.size():
		var n: Vector2i = c + STEPS[d]
		if maxi(absi(n.x - _from.x), absi(n.y - _from.y)) > HALF or not _lane(n):
			continue
		var sum: int = _row + _step(c, n, d)
		if sum < _cost.get(n, 1 << 30):
			_cost[n] = sum
			_back[n] = c
			while _rows.size() <= sum:
				_rows.append([])
			_rows[sum].append(n)


func _step(c: Vector2i, n: Vector2i, d: int) -> int:
	var sum: int = RIGHT_WAY if with_traffic(n, d) else WRONG
	sum += BLOCK if _blocked.has(n) else 0
	if c == _from:
		var ahead: float = _head.dot(Vector2(STEPS[d]))
		sum += TURN if ahead < -0.5 else (SIDEWAYS if ahead < 0.5 else 0)
	return sum


static func _path(
	back: Dictionary[Vector2i, Vector2i], start: Vector2i, goal: Vector2i
) -> PackedVector2Array:
	var out: PackedVector2Array = [centre(goal)]
	var c: Vector2i = goal
	while c != start:
		c = back[c]
		@warning_ignore("return_value_discarded")
		out.append(centre(c))
	out.reverse()
	return out
