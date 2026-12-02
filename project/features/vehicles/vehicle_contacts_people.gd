class_name VehicleContactsPeople
extends RefCounted
## A service car against the city crowd (split out of VehicleContacts, w07 VC-01): people inside
## the footprint of a moving car, and people standing in a burning wreck's fire. Each returns the
## [slot, killed 0/1] pairs it struck, in record order; VehicleContacts appends them to `struck`.


## People inside the footprint of a moving car: killed above kill_at, else knocked aside.
static func people(b: VehicleBody, world: VehicleWorld, kill_at: float) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	var v: float = b.speed()
	if v < 1.0:
		return out
	var recs: PackedFloat64Array = world.people_near(b.pos, 4.0)
	for r: int in range(0, recs.size(), VehicleWorld.PERSON_STRIDE):
		if recs[r + 3] > 0.5:
			continue
		var rel: Vector2 = Vector2(recs[r + 1], recs[r + 2]) - b.pos
		var f: float = rel.dot(b.head)
		var s: float = rel.dot(Vector2(-b.head.y, b.head.x))
		if absf(f) >= VehicleContacts.HALF_L + 0.3 or absf(s) >= VehicleContacts.HALF_W + 0.3:
			continue
		var slot: int = int(recs[r])
		var killed: bool = world.strike_person(slot, b.vel, v > kill_at)
		@warning_ignore("return_value_discarded")
		out.append_array([slot, 1 if killed else 0])
		b.vel *= 0.93
	return out


## People standing in a burning wreck's fire die in it (struck at zero speed, killed).
static func burn(b: VehicleBody, world: VehicleWorld) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	if b.state != VehicleBody.State.WRECK or b.wreck_t >= VehicleContacts.BURN_S:
		return out
	var at: Vector2 = b.pos + b.head * VehicleContacts.NOSE_M
	var recs: PackedFloat64Array = world.people_near(at, VehicleContacts.FIRE_R)
	for r: int in range(0, recs.size(), VehicleWorld.PERSON_STRIDE):
		if recs[r + 3] > 0.5:
			continue
		if Vector2(recs[r + 1], recs[r + 2]).distance_to(at) >= VehicleContacts.FIRE_R:
			continue
		var slot: int = int(recs[r])
		if world.strike_person(slot, Vector2.ZERO, true):
			@warning_ignore("return_value_discarded")
			out.append_array([slot, 1])
	return out
