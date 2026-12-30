class_name VehiclePursuitCrew
extends RefCounted
## Night n39 (sim, under CarsN39.on()): a hunting cruiser that has stopped by Rivet lets its crew
## out. Stopped means under STOP_MPS for WAIT_TICKS (a second) within NEAR_M of him while he is
## pinned (his car under PIN_MPS: stopped, not crawling in a jam), or within FOOT_M once he is
## out of his car. The crew is the wanted level's own (VehicleWorld.crew_out: the city spawns
## the heat table's crew, or its squad at level 3, as the sim's dispatched cars do), on open
## ground beside the car (door(): never on another car). The cruiser then stands where it is,
## a parked car, and holds its place in the pack while Rivet is within LEASH_M of it (no third
## cruiser comes to a stop that two have made); once he is away it is let go.

const STOP_MPS: float = 0.6
const PIN_MPS: float = 2.5
const WAIT_TICKS: int = 60
const NEAR_M: float = 14.0
const FOOT_M: float = 40.0
const LEASH_M: float = 45.0
const DOOR_M: float = 2.0
const TAIL_M: float = 4.0
const HULL_L: float = 3.1
const HULL_W: float = 1.7

## Officers let out so far, and the cruisers that let them out.
var out: int = 0
var parked: Dictionary[int, bool] = {}
var _stood: Dictionary[int, int] = {}
## n45 (--free-spot-n45): they get out at the doors, one after the other; null = all at once.
var _doors: VehicleCrewDoors = VehicleCrewDoors.new() if LaunchArgs.on("--free-spot-n45") else null


func step(pu: VehiclePursuit, svc: VehicleService, rivet: Vector2) -> void:
	var p: VehicleBody = svc.driving
	var reach: float = NEAR_M if p != null else FOOT_M
	var pinned: bool = p == null or p.speed() < PIN_MPS
	for id: int in pu.cars.duplicate():
		var b: VehicleBody = VehiclePursuit.body(svc, id)
		var ready: bool = b.speed() < STOP_MPS and pinned and b.fire_t < 0.0 and not pu.stalled(id)
		var near: bool = b.pos.distance_to(rivet) <= reach
		if p == null and pu.on_foot != null:  # n45: once it has come as near as it can
			near = pu.on_foot.lets_out(b)
		if not ready or not near:
			_stood[id] = 0
			continue
		_stood[id] = _stood.get(id, 0) + 1
		if _stood[id] < WAIT_TICKS:
			continue
		if _doors != null:
			_doors.open(b, door(b, svc, rivet), svc, pu.level >= 3)
		else:
			out += svc.world.crew_out(door(b, svc, rivet), b.head, rivet, pu.level >= 3)
		pu.retire(id)
		parked[id] = true
	if _doors != null:
		out += _doors.step(svc, rivet, pu.level >= 3)


func write_state(to: StreamPeerBuffer) -> void:
	to.put_32(out)
	if _doors != null:
		_doors.write_state(to)


## Where the crew of `b` gets out: beside the car on Rivet's side, else the far side, else
## behind it: the first of the three that is open ground (no solid cell, no car's hull).
static func door(b: VehicleBody, svc: VehicleService, rivet: Vector2) -> Vector2:
	var right: Vector2 = Vector2(-b.head.y, b.head.x)
	var near: Vector2 = right * (DOOR_M if right.dot(rivet - b.pos) >= 0.0 else -DOOR_M)
	for spot: Vector2 in [b.pos + near, b.pos - near, b.pos - b.head * TAIL_M]:
		if not svc.world.solid(spot.x, spot.y) and not _on_a_car(svc, b, spot):
			return spot
	return b.pos + near


static func _on_a_car(svc: VehicleService, b: VehicleBody, spot: Vector2) -> bool:
	for o: VehicleBody in svc.cars:
		var rel: Vector2 = spot - o.pos
		var across: float = rel.dot(Vector2(-o.head.y, o.head.x))
		if o != b and absf(rel.dot(o.head)) < HULL_L and absf(across) < HULL_W:
			return true
	return false


## The parked cruisers still by Rivet (those he has left are let go).
func holding(svc: VehicleService, rivet: Vector2) -> int:
	for id: int in parked.keys():
		var b: VehicleBody = VehiclePursuit.body(svc, id)
		if b == null or b.pos.distance_to(rivet) > LEASH_M:
			@warning_ignore("return_value_discarded")
			parked.erase(id)
	return parked.size()


func forget(id: int) -> void:
	@warning_ignore("return_value_discarded")
	_stood.erase(id)
