class_name TorqueLot
extends RefCounted
## The parked cars of Torque's lot (the arena record's `parked`, torque.json `cars`): solid cover
## for Rivet and the kick-off points of his wall-kick.

var cars: Array[Rect2] = []


## Once: a box per parked car of `arena`, whose origin sits at `origin` (m).
func park(arena: BossSpec.Arena, origin: Vector2, tuning: TorqueTuning) -> void:
	for pk: BossSpec.Parked in arena.parked:
		var size: Vector2 = tuning.cars.get(pk.kind, Vector2.ZERO)
		if size == Vector2.ZERO:
			continue
		var along: bool = absf(pk.head.x) >= absf(pk.head.y)
		var box: Vector2 = size if along else Vector2(size.y, size.x)
		cars.append(Rect2(origin + pk.at - box * 0.5, box))


## The nearest point just off a car's side within the kick's reach of `from`, or INF.
func car_point(from: Vector2, r: float, tuning: TorqueTuning) -> Vector2:
	var best: Vector2 = Vector2.INF
	for c: Rect2 in cars:
		var grown: Rect2 = c.grow(r + tuning.kick_skin_m)
		var on: Vector2 = from.clamp(grown.position, grown.end)
		if grown.has_point(from):
			continue  # he is against this car already
		if (
			from.distance_to(on) <= tuning.kick_reach_m
			and from.distance_to(on) < from.distance_to(best)
		):
			best = on
	return best
