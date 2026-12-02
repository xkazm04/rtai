class_name VehicleCover
extends RefCounted
## A car as cover that stops rounds both ways (w07 VC-02): one box on the drawn hull (HALF_L x
## HALF_W, turned with the car), what the arena's moving solids hold per car. A car Dent has
## seized (soul-hijacked, not a wreck) is no cover: DentStage owns its hits and Dent rides it.

const HALF: Vector2 = Vector2(VehicleContacts.HALF_L, VehicleContacts.HALF_W)


## Is `b` cover at all (not a seized car)?
static func covers(b: VehicleBody) -> bool:
	return not (b.soul_hijacked and b.state != VehicleBody.State.WRECK)


## The covering cars of `cars`, in car order.
static func of(cars: Array[VehicleBody]) -> Array[VehicleBody]:
	return cars.filter(covers)
