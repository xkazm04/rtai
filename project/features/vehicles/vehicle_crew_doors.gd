class_name VehicleCrewDoors
extends RefCounted
## n45 (--free-spot-n45, sim): the crew of a hunting cruiser that has stopped gets out at its doors,
## one officer every GAP_TICKS, instead of standing beside it from one tick to the next. The sim's
## own police cars do the same (CitySimCarCrew). VehiclePursuitCrew says which car, where and when.

const GAP_TICKS: int = 11

## Car id -> its officers still inside: Vector3i(out so far, how many in all, ticks to the next).
var _inside: Dictionary[int, Vector3i] = {}
## Car id -> where they get out (VehiclePursuitCrew.door).
var _door: Dictionary[int, Vector2] = {}


## Cruiser `b` opens its doors: the first officer is out this tick.
func open(b: VehicleBody, door: Vector2, svc: VehicleService, squad: bool) -> void:
	_inside[b.id] = Vector3i(0, svc.world.crew.size(squad), 0)
	_door[b.id] = door


## One tick of every open cruiser. Returns the officers who got out.
func step(svc: VehicleService, toward: Vector2, squad: bool) -> int:
	var made: int = 0
	for id: int in _inside.keys():
		var b: VehicleBody = VehiclePursuit.body(svc, id)
		var c: Vector3i = _inside[id]
		if b == null or b.state == VehicleBody.State.WRECK or c.x >= c.y:
			_shut(id)
		elif c.z > 0:
			_inside[id] = c - Vector3i(0, 0, 1)
		else:
			made += 1 if svc.world.crew.out(b, _door[id], toward, squad, c.x) else 0
			_inside[id] = Vector3i(c.x + 1, c.y, GAP_TICKS - 1)
	return made


func write_state(out: StreamPeerBuffer) -> void:
	for id: int in _inside:
		out.put_32(id)
		for n: int in [_inside[id].x, _inside[id].y, _inside[id].z]:
			out.put_32(n)


func _shut(id: int) -> void:
	@warning_ignore("return_value_discarded")
	_inside.erase(id)
	@warning_ignore("return_value_discarded")
	_door.erase(id)
