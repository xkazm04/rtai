class_name CruiserLooseHands
extends RefCounted
## Could any stick free this cruiser (dev, CruiserLooseProbe)? A copy of it is driven for HOLD_TICKS
## with each of CarLooseHands' six held sticks against the solid cells and copies of the service's
## other cars, which stand still. The chase itself is not touched.

const HOLD_TICKS: int = 120
const FREE_M: float = 3.0


## The furthest each stick takes `b` from where it stands, in CarLooseHands.NAMES' order.
static func far(svc: VehicleService, b: VehicleBody) -> PackedFloat32Array:
	var out: PackedFloat32Array = PackedFloat32Array()
	VehicleTuning.hold()
	for plan: int in CarLooseHands.NAMES.size():
		@warning_ignore("return_value_discarded")
		out.append(_held(svc, b, plan))
	VehicleTuning.let_go()
	return out


static func _held(svc: VehicleService, b: VehicleBody, plan: int) -> float:
	var contacts: VehicleContacts = VehicleContacts.new(svc.rules, svc.profiles)
	var me: VehicleBody = _copy(b)
	var others: Array[VehicleBody] = []
	for o: VehicleBody in svc.cars:
		if o != b and o.pos.distance_to(b.pos) < 12.0:
			others.append(_copy(o))
	# the hull a hunting cruiser has, not the one Rivet's car has
	var hull: Array[VehicleBody] = []
	if VehiclePursuitBack.on():
		hull.append(me)
	var best: float = 0.0
	for tick: int in HOLD_TICKS:
		contacts.begin(null, hull)
		me.step(SimClock.TICK_DT, 1.0 if plan < 3 else -1.0, plan % 3 - 1.0, false)
		contacts.traffic(me, svc.world)
		contacts.hull(me, svc.world)
		for o: VehicleBody in others:
			contacts.pair(me, o)
		best = maxf(best, me.pos.distance_to(b.pos))
	return best


static func _copy(b: VehicleBody) -> VehicleBody:
	var c: VehicleBody = VehicleBody.new(b.id, b.profile, b.pos, b.head)
	c.head = b.head
	c.vel = b.vel
	c.spin = b.spin
	c.wheel = b.wheel
	c.art = b.art
	return c
