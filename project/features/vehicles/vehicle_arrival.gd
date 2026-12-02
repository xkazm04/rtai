class_name VehicleArrival
extends RefCounted
## A car arriving at a fight (w07 VC-17, the mechanism only): it drives a path on
## VehicleAutopilot's steering, lines up on a straight run-in along its mark's heading, brakes so
## it stops on the mark (the handbrake for the last metre) and reports `arrived` once. Then it
## holds the handbrake: a parked car, cover (VC-02) for the crew 04's wave code spawns beside it.
## Pure sim: no RNG, no trig, steps on the caller's dt (SimClock.TICK_DT).

signal arrived(car_id: int)

## The straight run-in before the mark (m) and the speed the car enters it at (m/s).
const RUN_IN_M: float = 18.0
const RUN_IN_MPS: float = 9.0
## The braking the stop plans with (m/s2; under the sedan's brake so it never overshoots).
const PLAN_BRAKE: float = 5.0
## Pure pursuit along the run-in line: aim this far ahead of the car's foot on the line (m).
const LOOK_M: float = 5.0
const HANDBRAKE_M: float = 1.0
const STOPPED_MPS: float = 0.2

var car: VehicleBody
var mark: Vector2
var mark_head: Vector2
var done: bool = false
var _pilot: VehicleAutopilot = VehicleAutopilot.new()
var _path: PackedVector2Array = PackedVector2Array()
var _index: int = 0


## `path`: the way in (world m), then the run-in to `p_mark`, stopping facing `p_head`.
func _init(p_car: VehicleBody, path: PackedVector2Array, p_mark: Vector2, p_head: Vector2) -> void:
	car = p_car
	mark = p_mark
	mark_head = p_head.normalized()
	_path = path.duplicate()
	@warning_ignore("return_value_discarded")
	_path.append(mark - mark_head * RUN_IN_M)
	_pilot.cruise_mps = 16.0


## One tick of driving.
func step(dt: float) -> void:
	if done:
		car.step(dt, 0.0, 0.0, true)
		return
	if _index < _path.size() and car.pos.distance_to(_path[_index]) < _pilot.reach_m:
		_index += 1
	if _index < _path.size():
		var entry: float = RUN_IN_MPS if _index == _path.size() - 1 else _pilot.cruise_mps * 0.6
		var s: Vector2 = _pilot.steer_throttle(car, _path[_index] - car.pos, entry)
		car.step(dt, s.y, s.x, false)
		return
	_run_in(dt)


## The last leg: pursue the run-in line, brake to stop on the mark, handbrake the last metre.
func _run_in(dt: float) -> void:
	var left: float = (mark - car.pos).dot(mark_head)  # metres still to go along the heading
	var foot: Vector2 = mark - mark_head * left
	var aim: Vector2 = foot + mark_head * minf(LOOK_M, maxf(left, 0.5))
	var dir: Vector2 = (aim - car.pos).normalized()
	var steer: float = clampf(car.head.cross(dir) * _pilot.steer_gain, -1.0, 1.0)
	var vf: float = car.vel.dot(car.head)
	var want: float = sqrt(2.0 * PLAN_BRAKE * maxf(left - HANDBRAKE_M * 0.5, 0.0))
	var throttle: float = clampf((want - vf) * _pilot.throttle_gain, -1.0, 1.0)
	var hand: bool = left < HANDBRAKE_M
	car.step(dt, 0.0 if hand else throttle, steer, hand)
	if hand and car.speed() < STOPPED_MPS:
		done = true
		arrived.emit(car.id)


## How far the car stands from its mark (m) and its heading's error (degrees).
func miss() -> Vector2:
	var cosv: float = clampf(car.head.dot(mark_head), -1.0, 1.0)
	return Vector2(car.pos.distance_to(mark), rad_to_deg(acos(cosv)))
