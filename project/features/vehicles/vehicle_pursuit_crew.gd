class_name VehiclePursuitCrew
extends RefCounted
## Night n39 (sim, under CarsN39.on()): a hunting cruiser that has stopped by Rivet lets its crew
## out. Stopped means under STOP_MPS for WAIT_TICKS (a second) within NEAR_M of him while he is
## pinned (his car under PIN_MPS: stopped, not crawling in a jam), or within FOOT_M once he is
## out of his car. The crew is the wanted level's own (VehicleWorld.crew_out: the city spawns
## the heat table's crew, or its squad at level 3, beside the car on Rivet's side, as the sim's
## dispatched cars do). The cruiser then stands where it is, a parked car, and holds its place
## in the pack while Rivet is within LEASH_M of it (no third cruiser comes to a stop that two
## have made); once he is away it is let go.

const STOP_MPS: float = 0.6
const PIN_MPS: float = 2.5
const WAIT_TICKS: int = 60
const NEAR_M: float = 14.0
const FOOT_M: float = 40.0
const LEASH_M: float = 45.0

## Officers let out so far, and the cruisers that let them out.
var out: int = 0
var parked: Dictionary[int, bool] = {}
var _stood: Dictionary[int, int] = {}


func step(pu: VehiclePursuit, svc: VehicleService, rivet: Vector2) -> void:
	var p: VehicleBody = svc.driving
	var reach: float = NEAR_M if p != null else FOOT_M
	var pinned: bool = p == null or p.speed() < PIN_MPS
	for id: int in pu.cars.duplicate():
		var b: VehicleBody = VehiclePursuit.body(svc, id)
		var ready: bool = b.speed() < STOP_MPS and pinned and b.fire_t < 0.0 and not pu.stalled(id)
		if not ready or b.pos.distance_to(rivet) > reach:
			_stood[id] = 0
			continue
		_stood[id] = _stood.get(id, 0) + 1
		if _stood[id] < WAIT_TICKS:
			continue
		out += svc.world.crew_out(b.pos, b.head, rivet, pu.level >= 3)
		pu.retire(id)
		parked[id] = true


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
