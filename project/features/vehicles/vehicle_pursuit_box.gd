class_name VehiclePursuitBox
extends RefCounted
## Night n40 (sim, under CarsN40.on()): the flank passes him only in a lane that is open. n39's
## flank passed PASS_SIDE_M to the side it was on whatever stood there, and on the city's two-lane
## streets that line is the kerb lane: props and parked cars shut it (the avoid braked) or it hit
## them, and the box never once held (0.0 s in every measured chase). Here a side counts only when a
## hull's width at PASS_SIDE_M is free of solid cells from LANE_BACK_M behind his centre to
## LANE_AHEAD_M ahead of it; with neither side open the flank shadows him SHADOW_M back on his line
## and waits for the street to open. Sums and products only: a replay reproduces it.

const LANE_BACK_M: float = 8.0
const LANE_AHEAD_M: float = 18.0
const SHADOW_M: float = 11.0


## The side (+1 his right, -1 his left) the flank passes `p` on: `prefer` if that lane is open, else
## the other, else 0 (no lane). Without the flag: `prefer`, as n39.
static func side(svc: VehicleService, p: VehicleBody, prefer: float) -> float:
	if not CarsN40.on():
		return prefer
	for s: float in [prefer, -prefer]:
		if lane_open(svc, p, s * VehiclePursuitDrive.PASS_SIDE_M):
			return s
	return 0.0


## A hull's width `across` m to `p`'s right is free of solids along his line (STEP_M a sample).
static func lane_open(svc: VehicleService, p: VehicleBody, across: float) -> bool:
	var right: Vector2 = Vector2(-p.head.y, p.head.x)
	var a: float = -LANE_BACK_M
	while a <= LANE_AHEAD_M:
		for w: float in VehiclePursuitSense.SIDES:
			var q: Vector2 = p.pos + p.head * a + right * (across + w)
			if svc.world.solid(q.x, q.y):
				return false
		a += VehiclePursuitSense.STEP_M
	return true
