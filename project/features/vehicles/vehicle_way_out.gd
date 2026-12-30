class_name VehicleWayOut
extends RefCounted
## n45 (sim, --cruiser-loose-n45): the way out for a cruiser that stands against something
## (VehiclePursuitBack). It looks where the six sticks (reverse or gas, the wheel left, straight or
## right) would take the hull, STEP_M at a time, and how far the road is open before it at each
## place; the best is an open line nearest to where it wants to go, for the shortest drive. Solid
## cells and the cars round it count. First it looks from up to a car's length straight behind it
## (BACK_M), with the wheel only part of the way round: a driver's arc. Where there is no room for
## that, from where it stands, at full lock. Asked once a crash. Sums, products and roots.

const STEP_M: float = 0.5
const STEPS: int = 11
## Straight back first: the longest of these it has room for.
const BACK_M: PackedFloat64Array = [4.6, 3.0, 1.5]
const EASY: float = 0.45  ## the wheel it turns with from there
## The wheel comes round over some tenths of a second: the arc is wider than the full lock's.
const LAG: float = 1.25
const SIDE: float = 0.9  ## half the width and half the length it looks with: a finger less than
const LONG: float = 2.2  ## the hull's own, or the thing it touches would shut every way
## Under a metre apart, so that no single post stands between two of them: along the sides, across
## the bumpers, and across the line ahead.
const ALONG: PackedFloat64Array = [LONG, 1.4, 0.5, -0.5, -1.4, -LONG]
const ACROSS: PackedFloat64Array = [-SIDE, 0.0, SIDE]
const LANE: PackedFloat64Array = [-1.2, -0.4, 0.4, 1.2]
const AHEAD_M: float = 0.9
const FAR_COST: float = 0.05  ## what a metre of manoeuvre counts against the heading's cosine
const CAR_M: float = 2.2
const CLEAR_M: float = 2.9  ## after a way straight back: past a car's corner with air between
const GOES_MPS: float = 3.0  ## a car faster than this is gone by then: it shuts no line
const LEAST_M: float = 2.0  ## what it drives when every stick is shut at once
const SHORT: float = 0.6  ## no line that long: a line of this share of it will do

var back: float = 0.0  ## metres straight back before that
var gear: float = -1.0  ## 1 gas, -1 reverse
var wheel: float = 0.0
var length: float = 0.0  ## metres to drive with this stick
var line: Vector2 = Vector2.ZERO  ## the open heading then
var room_m: float = 0.0  ## how far that line is open at least
## Metres it has gone back by then: the line must reach past what it hit, so it is that much longer.
var over_m: float = 0.0
var found: bool = false  ## false: no open line; this is only the stick that gets furthest
var _svc: VehicleService = null
var _cars: PackedVector2Array = PackedVector2Array()


## The way out for `b`, which wants to go along `aim` (unit), onto a line open for `room` m.
static func plan(b: VehicleBody, svc: VehicleService, aim: Vector2, room: float) -> VehicleWayOut:
	var out: VehicleWayOut = VehicleWayOut.new()
	out._svc = svc
	out._cars = VehiclePursuitAvoid._others(b, svc, room + 6.0)
	out.line = b.head
	for m: float in BACK_M:
		if not out.found and out._straight(b, m):
			out.back = m
			out.room_m = room
			var best: float = out._all(b, aim, Vector2(-1.0, EASY), -INF)
			best = out._all(b, aim, Vector2(1.0, EASY), best)
	if not out.found:
		out.back = 0.0
		out.length = 0.0
	for g: float in [-1.0, 1.0]:  # its nose stands against something: gas only if no reverse helps
		for share: float in [1.0, SHORT]:
			if not out.found:
				out.room_m = room * share
				@warning_ignore("return_value_discarded")
				out._all(b, aim, Vector2(g, 1.0), -INF)
	if out.length == 0.0:
		out.length = LEAST_M
	out._svc = null
	return out


## `b` can go `m` metres straight back.
func _straight(b: VehicleBody, m: float) -> bool:
	var now: float = _to_cars(b.pos, b.head)
	var gone: float = 0.0
	while gone < m:
		gone += STEP_M
		var at: Vector2 = b.pos - b.head * gone
		var left: float = _to_cars(at, b.head)
		if _in_solid(at, b.head) or (left < 0.0 and left <= now):
			return false
	return true


## The three sticks of gear `with`.x and wheel `with`.y; the best value of these and `best`.
func _all(b: VehicleBody, aim: Vector2, with: Vector2, best: float) -> float:
	for w: float in [0.0, -with.y, with.y]:
		best = _try(b, Vector2(with.x, w), aim, best)
	return best


## One stick (x gear, y wheel): keeps it if it is better than `best`; the better value of the two.
func _try(b: VehicleBody, stick: Vector2, aim: Vector2, best: float) -> float:
	var at: Vector2 = b.pos - b.head * back
	var head: Vector2 = b.head
	var arc: float = VehicleTuning.active().steer_full_v / b.profile.steer_rate * LAG
	var turn: float = STEP_M / arc * stick.x * stick.y
	var room: float = _to_cars(at, head)
	for i: int in range(1, STEPS + 1):
		head = (head + head.orthogonal() * -turn).normalized()
		at += head * STEP_M * stick.x
		var left: float = _to_cars(at, head)
		if _in_solid(at, head) or (left < 0.0 and left <= room):
			break  # in something; out of a car it already stands in is a way too
		room = left
		var gone: float = i * STEP_M
		if not found and gone > length:
			_keep(stick, gone, head, 0.0)
		var value: float = head.dot(aim) - gone * FAR_COST
		var over: float = back + (gone if stick.x < 0.0 else 0.0) if back > 0.0 else 0.0
		if (value > best or not found) and _open(at, head, room_m + over):
			_keep(stick, gone, head, over)
			found = true
			best = value
	return best


func _keep(stick: Vector2, gone: float, head: Vector2, over: float) -> void:
	over_m = over
	gear = stick.x
	wheel = stick.y
	length = gone
	line = head


## A side of the hull at `at` is on solid ground.
func _in_solid(at: Vector2, head: Vector2) -> bool:
	var right: Vector2 = Vector2(-head.y, head.x)
	for a: float in ALONG:
		for s: float in ACROSS:
			var q: Vector2 = at + head * a + right * s
			if _svc.world.solid(q.x, q.y):
				return true
	return false


## Metres between the hull at `at` and the nearest car (under 0: in it).
func _to_cars(at: Vector2, head: Vector2) -> float:
	var least: float = 100.0
	for k: int in range(0, _cars.size(), 3):
		for i: int in 3:
			least = minf(least, _near(at + head * VehicleContacts.CIRCLE_OFF * (1 - i), k))
	return least - VehicleContacts.CIRCLE_R * 2.0 + 0.15


## The road before the nose is free for `room` m at the hull's width.
func _open(at: Vector2, head: Vector2, room: float) -> bool:
	var right: Vector2 = Vector2(-head.y, head.x)
	var a: float = VehiclePursuitSense.NOSE_M + 0.5
	var clear: float = CLEAR_M if back > 0.0 else CAR_M
	while a < room:
		for s: float in LANE:
			var q: Vector2 = at + head * a + right * s
			if _svc.world.solid(q.x, q.y):
				return false
		for k: int in range(0, _cars.size(), 3):
			var goes: bool = _cars[k + 1].length() > GOES_MPS
			if not goes and _near(at + head * a, k) < clear:
				return false
		a += AHEAD_M
	return true


## Metres from `q` to the nearest of the three circles of the car at `k` in the list.
func _near(q: Vector2, k: int) -> float:
	var d: Vector2 = q - _cars[k]
	var off: float = VehicleContacts.CIRCLE_OFF
	return (d - _cars[k + 2] * clampf(d.dot(_cars[k + 2]), -off, off)).length()
