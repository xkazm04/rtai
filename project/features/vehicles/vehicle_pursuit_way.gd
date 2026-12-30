class_name VehiclePursuitWay
extends RefCounted
## n45 (sim, --they-come-n45): the way by road from a police car to a place. The lanes lie on a 4 m
## grid (an 8 m road tile holds one each way), so a way is a row of lane centres. The cheapest is
## taken: a metre against the traffic counts WRONG times, a car that stands in the lane as BLOCK
## cells, and a start against the car's nose TURN cells, so it goes round a block rather than turn
## on the spot. Whole numbers only: a replay reproduces it.

const CELL_M: float = 4.0
const HALF: int = 30  ## the window: so many cells each way from the car
const SIDE: int = HALF * 2 + 1
const RIGHT_WAY: int = 2
const WRONG: int = 5
const BLOCK: int = 16
const TURN: int = 24
const SIDEWAYS: int = 4
const GOAL_M: float = 24.0  ## no lane this near the place: there is no way to it
const STEPS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]

var _svc: VehicleService = null
var _from: Vector2i = Vector2i.ZERO
var _blocked: Dictionary[Vector2i, bool] = {}
var _open: Dictionary[Vector2i, bool] = {}


## The lane centres from `b` to the lane nearest to `to`; empty: no way.
static func find(svc: VehicleService, b: VehicleBody, to: Vector2) -> PackedVector2Array:
	var w: VehiclePursuitWay = VehiclePursuitWay.new()
	w._svc = svc
	var start: Vector2i = w._nearest(b.pos)
	var goal: Vector2i = w._nearest(to)
	if start == Vector2i.MAX or goal == Vector2i.MAX:
		return PackedVector2Array()
	w._from = start
	for o: VehicleBody in svc.cars:
		if o != b and o.speed() < 1.0:
			w._blocked[cell(o.pos)] = true
	return w._search(b, start, goal)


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


func _search(b: VehicleBody, start: Vector2i, goal: Vector2i) -> PackedVector2Array:
	var cost: Dictionary[Vector2i, int] = {start: 0}
	var back: Dictionary[Vector2i, Vector2i] = {}
	var rows: Array[Array] = [[start]]
	var k: int = 0
	while k < rows.size():
		for c: Vector2i in rows[k]:
			if cost[c] != k:
				continue
			if c == goal:
				return _path(back, start, goal)
			for d: int in STEPS.size():
				var n: Vector2i = c + STEPS[d]
				if maxi(absi(n.x - _from.x), absi(n.y - _from.y)) > HALF or not _lane(n):
					continue
				var sum: int = k + _step(b, c, n, d)
				if sum < cost.get(n, 1 << 30):
					cost[n] = sum
					back[n] = c
					while rows.size() <= sum:
						rows.append([])
					rows[sum].append(n)
		k += 1
	return PackedVector2Array()


func _step(b: VehicleBody, c: Vector2i, n: Vector2i, d: int) -> int:
	var sum: int = RIGHT_WAY if with_traffic(n, d) else WRONG
	sum += BLOCK if _blocked.has(n) else 0
	if c == _from:
		var ahead: float = b.head.dot(Vector2(STEPS[d]))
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
