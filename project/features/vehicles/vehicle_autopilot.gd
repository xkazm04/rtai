class_name VehicleAutopilot
extends RefCounted
## A deterministic driver for one VehicleBody (w07 VC-10): waypoints with an entry speed each, to
## the stick a player would hold. Steer from the cross and dot of the heading and the way to the
## next point (no trig: replays stay bit-stable), throttle toward the speed that still brakes to
## the next point's entry speed. Used by the drive course, 08's bench route and car arrivals.
## Car-relative output (the shipped controls): move_y < 0 is throttle, move_x the steer; with
## `screen` (VehicleControls' --car-steer=screen) the stick points where to go, or straight back
## to brake.

## Night n39: above this much wheel the throttle stays under CORNER_GAS (the n39 preset slides
## a car that is floored at full lock; arrivals and cruisers should not).
const CORNER_STEER: float = 0.6
const CORNER_GAS: float = 0.85

## A point counts as passed this close (m).
var reach_m: float = 5.0
## The braking the planner assumes (m/s2; under every profile's brake, so it arrives slow enough).
var plan_brake: float = 9.0
var steer_gain: float = 3.0
var throttle_gain: float = 1.0
var cruise_mps: float = 40.0
var points: PackedVector2Array = PackedVector2Array()
## Entry speed at each point (m/s).
var speeds: PackedFloat64Array = PackedFloat64Array()
var index: int = 0
var screen: bool = false
var laps: int = 0
## The forward speed when each point was passed this lap (-1 = not yet).
var passed_at: PackedFloat64Array = PackedFloat64Array()


func add(at: Vector2, entry_mps: float) -> void:
	@warning_ignore("return_value_discarded")
	points.append(at)
	@warning_ignore("return_value_discarded")
	speeds.append(entry_mps)
	@warning_ignore("return_value_discarded")
	passed_at.append(-1.0)


## The stick for `car` this tick (advances past a reached point first).
func input_for(car: VehicleBody) -> TickInput:
	var to: Vector2 = points[index] - car.pos
	if to.length() < reach_m:
		passed_at[index] = car.vel.dot(car.head)
		index = (index + 1) % points.size()
		laps += 1 if index == 0 else 0
		to = points[index] - car.pos
	var s: Vector2 = steer_throttle(car, to, speeds[index])
	var stick: Vector2 = Vector2(s.x, -s.y)
	if screen:
		var dir: Vector2 = to.normalized() if to.length() > 1e-6 else car.head
		stick = dir * s.y if s.y >= 0.0 else -car.head * -s.y
	return TickInput.new(0, _axis(stick.x), _axis(stick.y))


static func _axis(v: float) -> int:
	return clampi(roundi(v * TickInput.AXIS_MAX), -TickInput.AXIS_MAX, TickInput.AXIS_MAX)


## (steer, throttle) in -1..1 toward a point `to` (relative) to be entered at `entry_mps`.
func steer_throttle(car: VehicleBody, to: Vector2, entry_mps: float) -> Vector2:
	var dist: float = to.length()
	var dir: Vector2 = to / dist if dist > 1e-6 else car.head
	var cross: float = car.head.cross(dir)
	var steer: float = clampf(cross * steer_gain, -1.0, 1.0)
	if car.head.dot(dir) < 0.0:
		steer = 1.0 if cross >= 0.0 else -1.0
	var room: float = maxf(dist - reach_m, 0.0)  # the point counts as passed reach_m early
	var want: float = minf(cruise_mps, sqrt(entry_mps * entry_mps + 2.0 * plan_brake * room))
	var vf: float = car.vel.dot(car.head)
	var gas: float = clampf((want - vf) * throttle_gain, -1.0, 1.0)
	if absf(steer) > CORNER_STEER and CarsN39.on():
		gas = minf(gas, CORNER_GAS)  # n39: a scripted driver lifts in a corner (no power slide)
	return Vector2(steer, gas)
