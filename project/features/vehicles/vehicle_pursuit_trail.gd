class_name VehiclePursuitTrail
extends RefCounted
## Night n39 (sim, under CarsN39.on()): how a hunting cruiser follows the trail Rivet drove. It
## heads for the furthest of the next CUT points it has a car's width of clear run at (so it
## drives his line, not his weaving, and cuts his corners where the kerb lets it), and looks for
## a bend as far ahead as it needs to brake down to BEND_MPS (BEND_BRAKE m/s2): a point more
## than BEND_CROSS (the sine of the angle) off its nose. Round 1 looked 20 m ahead whatever the
## speed and its cruisers went into the corners' walls from 30 m/s.

const REACH_M: float = 5.0
const CUT: int = 3
const RUN_HALF_M: float = 1.2
const BEND_AHEAD: int = 5
const BEND_CROSS: float = 0.3
const BEND_MPS: float = 12.0
const BEND_BRAKE: float = 12.0


## Where cruiser `b` heads on the trail: (x, y, the speed to arrive with, the reach to plan the
## braking to). Past the trail's end: Rivet's car `p` itself. Moves the cruiser's cursor.
static func next(
	pu: VehiclePursuit, b: VehicleBody, p: VehicleBody, svc: VehicleService
) -> Vector4:
	var trail: PackedVector2Array = pu.trail
	var i: int = pu.cursor[b.id] - pu.dropped
	while i < trail.size() and (i < 0 or trail[i].distance_to(b.pos) < REACH_M):
		i += 1
	for k: int in range(CUT, 0, -1):
		if i + k < trail.size() and run(svc, b.pos, trail[i + k]):
			i += k
			break
	pu.cursor[b.id] = i + pu.dropped
	if i >= trail.size():
		return Vector4(p.pos.x, p.pos.y, 99.0, REACH_M)
	var v: float = b.speed()
	var stop_m: float = maxf(v * v - BEND_MPS * BEND_MPS, 0.0) / (2.0 * BEND_BRAKE)
	var ahead: int = maxi(BEND_AHEAD, ceili(stop_m / VehiclePursuit.TRAIL_STEP_M) + 2)
	for k: int in range(BEND_AHEAD, ahead + 1):
		var far: Vector2 = trail[mini(i + k, trail.size() - 1)] - b.pos
		if far.length() > 1.0 and absf(b.head.cross(far.normalized())) > BEND_CROSS:
			var room: float = far.length() - BEND_AHEAD * VehiclePursuit.TRAIL_STEP_M
			return Vector4(trail[i].x, trail[i].y, BEND_MPS, maxf(REACH_M, room))
	return Vector4(trail[i].x, trail[i].y, 99.0, REACH_M)


## A car's width of open road from `from` to `to` (both hull sides clear of solid cells).
static func run(svc: VehicleService, from: Vector2, to: Vector2) -> bool:
	if CarsN40.on():  # n40: every metre, so a kerb's 1 m props and parked cars are seen
		return VehiclePursuitSense.run(svc, from, to)
	var along: Vector2 = to - from
	var side: Vector2 = Vector2(-along.y, along.x).normalized() * RUN_HALF_M
	return (
		VehiclePursuit.clear(svc, from + side, to + side)
		and VehiclePursuit.clear(svc, from - side, to - side)
	)
