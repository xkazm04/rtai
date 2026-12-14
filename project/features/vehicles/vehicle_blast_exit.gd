class_name VehicleBlastExit
extends RefCounted
## Night n40 (sim, under CarsN40.on()): the car Rivet sits in blows, and the blast throws him
## clear. n39 stood him at the driver's door, 2 m from the wreck's centre, so the film showed him
## standing inside its flame and smoke for seconds, untouched. Now he lands OUT_M from the centre
## on the first open side (driver's, passenger's, behind, ahead: VehicleDoorPath.clear, so never in
## a wall or another car), is knocked down along the way out (the world's fling: the car-hit
## knockdown, slide and lying time from bodies.json, no hp) and gets up beside the wreck. Without
## the flag: VehicleService.exit(), as before. No draws: a replay reproduces it.

## From the wreck's centre to where he lands (m): the hull's half width and the blast's reach.
const OUT_M: float = 3.4
## The fling's speed (m/s, read as a car hit's: bodies.json car_hit slide_k x this).
const FLING_MPS: float = 7.0


## Rivet leaves the wrecked car `svc.driving`.
static func leave(svc: VehicleService) -> void:
	if not CarsN40.on() or svc.doors.car != null:
		@warning_ignore("return_value_discarded")
		svc.exit()
		return
	var b: VehicleBody = svc.driving
	var at: Vector2 = landing(svc, b)
	if at == Vector2.INF:
		@warning_ignore("return_value_discarded")
		svc.exit()
		return
	svc.finish_exit(b, at)
	svc.world.fling_driver(at, (at - b.pos).normalized(), FLING_MPS)


## Where the blast puts him: OUT_M out on the first side of `b` with open ground from its hull to
## there (no wall, no car between), else INF.
static func landing(svc: VehicleService, b: VehicleBody) -> Vector2:
	var left: Vector2 = Vector2(b.head.y, -b.head.x)
	var half: Vector2 = VehicleBody.PARKED_HALF
	var r: float = svc.doors.radius
	for away: Vector2 in [left, -left, -b.head, b.head]:
		var along: float = absf(away.dot(b.head))
		var edge: float = lerpf(half.y, half.x, along) + r + 0.05
		var p: Vector2 = b.pos + away * (OUT_M + (half.x - half.y) * along)
		if VehicleDoorPath.clear(svc, b.pos + away * edge, p, r):
			return p
	return Vector2.INF
