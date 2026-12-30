class_name VehicleStanding
extends RefCounted
## n45 (--free-spot-n45): the service's cars that stand where somebody left them (Rivet's, a parked
## one, a wreck): what the city makes solid for people. Not the car he drives, not one that still
## moves, not a hunting cruiser (its crew gets out from under its roof).

const REST_MPS: float = 0.05


## What the city is told of the service's cars, once a tick: which stand, and every hull.
static func tell(svc: VehicleService) -> void:
	svc.world.standing = of(svc)
	svc.world.set_obstacles(VehicleContacts.hull_points(svc.cars))


static func of(svc: VehicleService) -> Array[VehicleBody]:
	var out: Array[VehicleBody] = []
	for b: VehicleBody in svc.cars:
		var hunts: bool = svc.night != null and svc.night.pursuit.cursor.has(b.id)
		if b != svc.driving and b.speed() < REST_MPS and not hunts:
			out.append(b)
	return out
