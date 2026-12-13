class_name VehicleTwist
extends RefCounted
## Night n39 (sim, under CarsN39.on()): the PIT. A car doing MIN_MPS or more that is struck on
## its tail circle from the side (the contact normal within about 53 degrees of its own side
## axis) is turned GAIN times as far as the impulse alone turns it: the back steps out and the
## car comes round. It works both ways: a cruiser that turns in on Rivet's rear quarter spins
## him, and Rivet's nose into a cruiser's rear quarter spins the cruiser. No hp of its own: the
## damage is the contact's.

const MIN_MPS: float = 9.0
const SIDE_COS: float = 0.6
const GAIN: float = 2.4


## After VehicleContacts.pair turned `a` and `b` (levers: where along each the contact was; n
## from a to b; dv: their speed changes): the PIT's extra turn for either. Nothing off the flag.
static func pair(a: VehicleBody, b: VehicleBody, levers: Vector2, n: Vector2, dv: Vector2) -> void:
	if CarsN39.on():
		@warning_ignore("return_value_discarded")
		struck(a, levers.x, n, dv.x)
		@warning_ignore("return_value_discarded")
		struck(b, levers.y, -n, dv.y)


## After a pair contact turned `car` (kick(lever, n, dv)): the extra turn when it was a PIT.
static func struck(car: VehicleBody, lever: float, n: Vector2, dv: float) -> bool:
	if lever >= 0.0 or dv <= 0.0 or car.speed() < MIN_MPS:
		return false
	var right: Vector2 = Vector2(-car.head.y, car.head.x)
	if absf(n.dot(right)) < SIDE_COS:
		return false
	car.kick(lever, n, dv * (GAIN - 1.0))
	return true
