class_name VehiclePursuitCut
extends RefCounted
## n45 (sim, --chase-bites-n45): a hunting cruiser that has lost touch takes the parallel street.
## Before, it trailed 50 to 100 m behind him, out of his sight and of no use, until it was
## dropped. Here one that has been FAR_M or more behind for LOST_TICKS, where he cannot see it,
## comes out of a side street ahead of him instead (the d40 flank's own junctions and timing:
## VehicleHeadInSpot, 40 m off and out of view at least). The same cars as before, not one more,
## and never one in sight.

const FAR_M: float = 46.0
const LOST_TICKS: int = 150

## Cruisers that took the parallel street (evidence).
var cuts: int = 0
var _lost: Dictionary[int, int] = {}


func step(pu: VehiclePursuit, p: VehicleBody, svc: VehicleService) -> void:
	for id: int in pu.cars:
		var b: VehicleBody = VehiclePursuit.body(svc, id)
		var off: bool = b.pos.distance_to(p.pos) >= FAR_M and not pu.head_in.entering.has(id)
		_lost[id] = _lost.get(id, 0) + 1 if off and b.fire_t < 0.0 else 0
		if _lost[id] < LOST_TICKS or not pu.head_in.entering.is_empty():
			continue
		var plan: Array[Vector2] = VehicleHeadInSpot.spot(svc, p)
		if plan.is_empty():
			continue
		_lost[id] = 0
		cuts += 1
		pu.fresh(id)
		b.pos = plan[2]
		b.head = plan[3]
		b.vel = b.head * VehicleHeadInSpot.START_MPS
		b.spin = 0.0
		pu.head_in.enter(id, plan)


func forget(id: int) -> void:
	@warning_ignore("return_value_discarded")
	_lost.erase(id)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(cuts)
	for id: int in _lost:
		out.put_32(_lost[id])
