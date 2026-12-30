class_name VehiclePursuitHeadIn
extends RefCounted
## d40 (sim, under CarsN40.on(); owner call 2 of n40): the flank comes in from a side street ahead
## of him. n39/n40 sent every cruiser 44 m back on his trail, and a flank that has to pass a sedan
## at its top speed never got in front (the box held 0.0 s in every measured chase). Here the
## second cruiser is placed 30 m down a side street at the first junction 40-120 m ahead of him
## whose timing works (VehicleHeadInSpot): it reaches the junction first at his speed now, takes the
## turn into his street at TURN_MPS and from there runs the n39 box (VehiclePursuitDrive._box).
## No junction fits for WAIT_TICKS: the trail spawn, as before. He turns off or passes the junction
## first: a cruiser still out of view is taken back (the episode keeps the car), one in view hunts
## on as a flank. No cruiser is faster than before; no RNG: a replay reproduces it.

## send(): no side street this tick, look again (WAIT); the trail spawn instead (PASS).
const WAIT: int = -2
const PASS: int = -1
const TURN_MPS: float = 7.0
## It starts its turn this far from his street's centre line: a right turn (from his right) into
## the near lane, a left turn across the far one (a car turns on about 8 m at TURN_MPS).
const TURN_RIGHT_M: float = 10.0
const TURN_LEFT_M: float = 6.0
const WAIT_TICKS: int = 240
const MERGE_COS: float = 0.85
const TILE_M: float = 8.0

## Dev A/B (chase_probe --chase-head-in=off): true sends every cruiser on the trail, as n40.
static var off: bool = false

## Cruisers on their way in: id -> (junction x, y, his street's axis x, y).
var entering: Dictionary[int, Vector4] = {}
## Cruisers this sent (they keep the box's reach while they hunt), and the evidence counts.
var ours: Dictionary[int, bool] = {}
var sent: int = 0
var merged: int = 0
var taken_back: int = 0
## Every cruiser this sent (evidence for the chase probe; not sim state).
var ids: Array[int] = []
var _waited: int = 0


## Sends the flank in from a side street: its car id, else WAIT or PASS. Only for the second
## cruiser, under the n40 cars.
func send(pu: VehiclePursuit, svc: VehicleService, p: VehicleBody) -> int:
	if off or not CarsN40.on() or pu.cars.size() != 1:
		return PASS
	var plan: Array[Vector2] = VehicleHeadInSpot.spot(svc, p)
	if plan.is_empty():
		_waited += 1
		if _waited > WAIT_TICKS:
			_waited = 0
			return PASS
		return WAIT
	_waited = 0
	var b: VehicleBody = svc.spawn_parked(VehiclePursuit.KIND, plan[2], plan[3], VehiclePursuit.ART)
	b.vel = b.head * VehicleHeadInSpot.START_MPS
	enter(b.id, plan)
	ids.append(b.id)
	sent += 1
	return b.id


## Cruiser `id` is on its way in by `plan` (VehicleHeadInSpot.spot).
func enter(id: int, plan: Array[Vector2]) -> void:
	entering[id] = Vector4(plan[0].x, plan[0].y, plan[1].x, plan[1].y)
	ours[id] = true


## The point a cruiser on its way in steers at, with the speed to take it at (z); z < 0: none.
func aim(b: VehicleBody) -> Vector3:
	if not entering.has(b.id):
		return Vector3(0.0, 0.0, -1.0)
	var e: Vector4 = entering[b.id]
	var j: Vector2 = Vector2(e.x, e.y)
	var u: Vector2 = Vector2(e.z, e.w)
	var n: Vector2 = Vector2(-u.y, u.x)
	var lat: float = (b.pos - j).dot(n)
	var k: float = 1.0 if lat >= 0.0 else -1.0
	var turn_m: float = TURN_RIGHT_M if k > 0.0 else TURN_LEFT_M
	var lane_m: float = VehicleHeadInSpot.LANE_M
	var to: Vector2 = j + n * lane_m + u * 12.0  # through the turn, into his near lane
	if absf(lat) > turn_m:
		to = j + u * (k * lane_m) + n * (k * turn_m)  # down its own lane to where the turn starts
	return Vector3(to.x, to.y, TURN_MPS)


## The reach a cruiser of ours has to start its box (any distance on his street ahead of him).
func reach(id: int) -> float:
	return 1000.0 if ours.has(id) else 0.0


## After the cars stepped: a cruiser in his street's line is in; one he turned away from or passed
## goes back (out of view) or hunts on. Returns the cars taken back this tick.
func step(pu: VehiclePursuit, svc: VehicleService, p: VehicleBody) -> int:
	var back: int = 0
	for id: int in entering.keys():
		var b: VehicleBody = VehiclePursuit.body(svc, id)
		var e: Vector4 = entering[id]
		var u: Vector2 = Vector2(e.z, e.w)
		if b == null or b.head.dot(u) >= MERGE_COS:
			merged += 1 if b != null else 0
			_in(pu, id)
			continue
		var passed: bool = (Vector2(e.x, e.y) - p.pos).dot(u) < -TILE_M * 0.5
		if p.head.dot(u) > 0.5 and not passed:
			continue
		_in(pu, id)
		if b.pos.distance_to(p.pos) > VehicleHeadInSpot.VIEW_M:
			svc.cars.erase(b)
			pu.retire(id)
			taken_back += 1
			back += 1
	return back


func forget(id: int) -> void:
	@warning_ignore("return_value_discarded")
	entering.erase(id)
	@warning_ignore("return_value_discarded")
	ours.erase(id)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(_waited)
	out.put_32(sent)
	for id: int in entering:
		out.put_32(id)


func _in(pu: VehiclePursuit, id: int) -> void:
	@warning_ignore("return_value_discarded")
	entering.erase(id)
	pu.cursor[id] = pu.trail_end()
