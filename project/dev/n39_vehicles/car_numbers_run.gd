extends RefCounted
## The measurements behind car_numbers.gd: scripted sticks on one VehicleBody, fixed tick, no world.

const DT: float = SimClock.TICK_DT
const TURN_SPEEDS: Array[float] = [12.0, 20.0, 28.0]


static func measure(cars: String, preset: String, profile: String) -> Dictionary:
	CarsN39.override = cars
	VehicleTuning.override = preset
	var p: VehicleProfile = VehicleProfile.load_all().get(StringName(profile))
	var turns: Array[Dictionary] = []
	for v: float in TURN_SPEEDS:
		turns.append(_turn(p, minf(v, p.vmax)))
	var doc: Dictionary = {
		"schema": "gtai.car-numbers/1",
		"cars": cars,
		"preset": VehicleTuning.active().id,
		"profile": profile,
		"vmax": p.vmax,
		"zero_to_20_s": _sprint(p, 20.0),
		"zero_to_top_s": _sprint(p, 0.95 * p.vmax),
		"brake_from_top_m": _brake(p),
		"turns": turns,
		"flat_out_turn": _turn(p, 20.0, true),
		"handbrake_tap": _handbrake(p, 20.0, 0.35),
		"handbrake_hold": _handbrake(p, 20.0, 0.8),
	}
	CarsN39.override = ""
	VehicleTuning.override = ""
	return doc


static func _car(p: VehicleProfile, v: float) -> VehicleBody:
	var b: VehicleBody = VehicleBody.new(1, p, Vector2.ZERO, Vector2.RIGHT)
	b.vel = Vector2.RIGHT * v
	return b


static func _sprint(p: VehicleProfile, to: float) -> float:
	var b: VehicleBody = _car(p, 0.0)
	var t: int = 0
	while b.vel.dot(b.head) < to and t < 3600:
		b.step(DT, 1.0, 0.0, false)
		t += 1
	return snappedf(t * DT, 0.01)


static func _brake(p: VehicleProfile) -> float:
	var b: VehicleBody = _car(p, p.vmax)
	var t: int = 0
	while b.speed() > 0.05 and t < 3600:
		b.step(DT, -1.0, 0.0, false)
		t += 1
	return snappedf(b.pos.x, 0.1)


## Full lock right for 3 s at a held speed `v` (the throttle keeps it; flat_out = the throttle
## floored instead): the radius (speed over yaw
## rate) and slip angle averaged over the last second, the peak slip, the speed kept.
static func _turn(p: VehicleProfile, v: float, flat_out: bool = false) -> Dictionary:
	var b: VehicleBody = _car(p, v)
	var peak: float = 0.0
	var yaw: float = 0.0
	var speed: float = 0.0
	var slip: float = 0.0
	var turned: float = 0.0
	var trace: Array[Array] = []  # every quarter second: slip deg, degrees turned, m/s
	for t: int in 180:
		var was: Vector2 = b.head
		b.step(DT, 1.0 if flat_out else clampf(v - b.vel.dot(b.head), 0.0, 1.0), 1.0, false)
		peak = maxf(peak, b.slip_angle_deg())
		turned += rad_to_deg(absf(was.angle_to(b.head)))
		if t % 15 == 14:
			trace.append([snappedf(b.slip_angle_deg(), 0.1), roundi(turned), roundi(b.speed())])
		if t >= 120:
			yaw += absf(was.angle_to(b.head))
			speed += b.speed()
			slip += b.slip_angle_deg()
	var rate: float = yaw / (60.0 * DT)
	return {
		"entry_mps": v,
		"radius_m": snappedf((speed / 60.0) / maxf(rate, 1e-6), 0.1),
		"slip_deg": snappedf(slip / 60.0, 0.1),
		"peak_slip_deg": snappedf(peak, 0.1),
		"speed_kept_mps": snappedf(speed / 60.0, 0.1),
		"quarters": trace,
	}


## A handbrake turn from `v`: the handbrake and full right lock held for `hold_s`, then released:
## full throttle, wheel centred, for 2.5 s. swing = the nose's turn at the release, end_heading =
## where it points when the slide is over (a snap back shows as end < swing).
static func _handbrake(p: VehicleProfile, v: float, hold_s: float) -> Dictionary:
	var b: VehicleBody = _car(p, v)
	var turned: float = 0.0
	var peak: float = 0.0
	for t: int in roundi(hold_s / DT):
		var was: Vector2 = b.head
		b.step(DT, 0.0, 1.0, true)
		turned += rad_to_deg(was.angle_to(b.head))
		peak = maxf(peak, b.slip_angle_deg())
	var swing: float = turned
	var carried: Vector2 = b.pos
	var release_mps: float = b.speed()
	var settle: int = -1
	for t: int in 150:
		var was: Vector2 = b.head
		b.step(DT, 1.0, 0.0, false)
		turned += rad_to_deg(was.angle_to(b.head))
		peak = maxf(peak, b.slip_angle_deg())
		if settle < 0 and b.slip_angle_deg() < 5.0:
			settle = t
	return {
		"hold_s": hold_s,
		"swing_deg": snappedf(swing, 0.1),
		"peak_slip_deg": snappedf(peak, 0.1),
		"release_mps": snappedf(release_mps, 0.1),
		"carried_m": [snappedf(carried.x, 0.1), snappedf(carried.y, 0.1)],
		"slide_after_s": snappedf(maxi(settle, 0) * DT, 0.01),
		"end_heading_deg": snappedf(turned, 0.1),
		"end_mps": snappedf(b.speed(), 0.1),
	}
