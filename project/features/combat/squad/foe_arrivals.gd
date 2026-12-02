class_name FoeArrivals
extends RefCounted
## wk 04 (07's VC-17 ask): wave code asks for foes to arrive by car; the car side (07's
## ArenaCarArrivals with VehicleArrival) drives it in and, on `arrived`, calls unload() so the
## crew spawns beside it through the squad's roster (ArenaSquad.spawn_member), as wave members.
## A car lost on the way (wrecked, VC-05) calls lost(): its crew never spawns. Nothing here
## drives a car or reads a flag; with no listener on `requested` a request just waits.
## One FoeArrivals per squad brain (ArenaSquad.arrivals).

signal requested(request: Request)

## Crew stand this far out from the car's side (m), this far apart along it.
const DOOR_OUT_M: float = 1.2
const DOOR_GAP_M: float = 1.1


class Request:
	extends RefCounted
	## Stable within a run (1, 2, ...), so a replay asks for the same cars.
	var id: int = 0
	## &"cruiser" (police) or &"van" (contractors, gangs): which car 07 brings.
	var vehicle: StringName = &"cruiser"
	## enemies.json archetype ids, in door order.
	var crew: Array[StringName] = []
	## Where the car should stop and which way it faces (world m, unit vector).
	var mark: Vector2 = Vector2.ZERO
	var head: Vector2 = Vector2.RIGHT
	## The wave that asked (GauntletRun.wave or the stage's own count).
	var wave: int = 0
	## &"driving" -> &"unloaded" | &"lost"
	var state: StringName = &"driving"
	## The spawned crew once unloaded.
	var members: Array[Fighter] = []


var _next: int = 1
var _open: Array[Request] = []


## Wave code: ask for `crew` to arrive in a `vehicle` that stops on `mark` facing `head`.
func request(
	vehicle: StringName, crew: Array[StringName], mark: Vector2, head: Vector2, wave: int
) -> Request:
	var r: Request = Request.new()
	r.id = _next
	_next += 1
	r.vehicle = vehicle
	r.crew = crew.duplicate()
	r.mark = mark
	r.head = head.normalized() if head != Vector2.ZERO else Vector2.RIGHT
	r.wave = wave
	_open.append(r)
	requested.emit(r)
	return r


## Requests still driving (in request order).
func pending() -> Array[Request]:
	return _open.duplicate()


## The car side, on VehicleArrival.arrived: the crew gets out on the car's right-hand side
## (car_head turned +90 degrees) as squad members. Returns them; a second call does nothing.
func unload(
	r: Request, squad: ArenaSquad, arena: CombatArena, car_at: Vector2, car_head: Vector2
) -> Array[Fighter]:
	if r.state != &"driving":
		return r.members
	for i: int in r.crew.size():
		var at: Vector2 = door_point(car_at, car_head, i, r.crew.size())
		var f: Fighter = squad.spawn_member(arena, at, r.crew[i])
		f.pos = at  # at the door, not the spawner's seeded spread (the stage pushes it out of walls)
		f.facing = (at - car_at).normalized()
		r.members.append(f)
	r.state = &"unloaded"
	_open.erase(r)
	return r.members


## The car side: the car never got there (wrecked or despawned). The crew is not spawned.
func lost(r: Request) -> void:
	if r.state == &"driving":
		r.state = &"lost"
		_open.erase(r)


## Where crew member `i` of `n` stands beside a car at `car_at` facing `car_head`.
static func door_point(car_at: Vector2, car_head: Vector2, i: int, n: int) -> Vector2:
	var fwd: Vector2 = car_head.normalized() if car_head != Vector2.ZERO else Vector2.RIGHT
	var side: Vector2 = fwd.orthogonal() * -1.0
	var along: float = (i - (n - 1) * 0.5) * DOOR_GAP_M
	return car_at + side * DOOR_OUT_M + fwd * along
