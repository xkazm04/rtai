class_name VehiclePursuitSense
extends RefCounted
## Night n40 (sim, under CarsN40.on()): what a hunting cruiser sees of the kerb. The city's solid
## cells are 1 m, and the kerb is lined with 1 m props and 5 m parked cars (C_PROP). The n39
## cruiser looked for them every 2.5 m and only on a swerve's centre line, never straight ahead
## ("walls are the trail's business"), so at the speed of a thinned street it drove its own
## line into parked cars: two thirds of its own losses. Here the hull's width (both sides and
## the middle) is walked in STEP_M steps. Sums and products only: a replay reproduces it.

const STEP_M: float = 1.0
## Half the hull's width and the nose's reach from the centre (VehicleContacts' hull).
const HALF_W: float = 0.95
const NOSE_M: float = 2.3
const SIDES: Array[float] = [0.0, HALF_W, -HALF_W]
## The trail's cut keeps this much room each side (VehiclePursuitTrail.RUN_HALF_M).
const RUN_SIDES: Array[float] = [0.0, 1.2, -1.2]
## A cruiser steering harder than this is turning on its trail: the wall ahead of its nose is
## not where it is going.
const STRAIGHT_STEER: float = 0.5


## Metres of open road straight ahead of `b`'s nose on the line `off` m to its right, up to
## `reach` (reach = open).
static func open_m(b: VehicleBody, svc: VehicleService, off: float, reach: float) -> float:
	var right: Vector2 = Vector2(-b.head.y, b.head.x)
	var s: float = NOSE_M
	while s < reach:
		for side: float in SIDES:
			var q: Vector2 = b.pos + b.head * s + right * (off + side)
			if svc.world.solid(q.x, q.y):
				return maxf(s - NOSE_M, 0.0)
		s += STEP_M
	return reach


## A hull's width and a margin of open road from `from` to `to` (both sides and the middle,
## every STEP_M).
static func run(svc: VehicleService, from: Vector2, to: Vector2) -> bool:
	var along: Vector2 = to - from
	var d: float = along.length()
	if d < 0.01:
		return true
	var u: Vector2 = along / d
	var right: Vector2 = Vector2(-u.y, u.x)
	var s: float = 1.0
	while s < d:
		for side: float in RUN_SIDES:
			var q: Vector2 = from + u * s + right * side
			if svc.world.solid(q.x, q.y):
				return false
		s += STEP_M
	return true


## Whether a cruiser at `from` may leave the trail for his car at `to`: n39's thin sight line, or
## with the flag the hull's width (a corner it would clip keeps it on the trail he drove).
static func open_to(svc: VehicleService, from: Vector2, to: Vector2) -> bool:
	if CarsN40.on():  # up to his car's tail, as n39's line stops 2 m short of its end
		return run(svc, from, to - (to - from).limit_length(2.0))
	return VehiclePursuit.clear(svc, from, to)
