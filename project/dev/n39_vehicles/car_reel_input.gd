class_name CarReelInput
extends InputSource
## The drive reel's scripted stick: a list of steps, each held until its `until` is met. A step
## aims at a point (`aim`: the autopilot's steer, no braking) or forces the wheel (`lock` -1..1),
## with `gas` (default 1; `mps` holds that speed instead) and `hb` (the handbrake).
## `until`: ["x_lt" | "x_gt" | "y_lt" | "y_gt",
## metres], ["head", unit vector, cos] (the nose within that angle of the vector), ["mps_lt",
## m/s], ["ticks", n] or ["never"]. Collects the take's numbers: top speed, peak slip angle, hp
## lost, the tick each step ended, the corner's widest point.

## Seconds the car waits before pulling away (the film's first frames settle).
const HOLD_TICKS: int = 45

var service: VehicleService
var steps: Array
var index: int = 0
var top_mps: float = 0.0
var peak_slip: float = 0.0
var ended_at: Array[int] = []
var hp_at: Array[float] = []
var min_x: float = INF
var max_y: float = -INF
## Called once at its tick (the chase take raises the heat with it).
var at_tick: Dictionary[int, Callable] = {}
var _pilot: VehicleAutopilot = VehicleAutopilot.new()
var _looping: bool = false
var _step_ticks: int = 0


func _init(p_service: VehicleService, p_steps: Array) -> void:
	service = p_service
	steps = p_steps


## Drives a loop of [point, entry m/s] rows with the autopilot instead of the steps.
func loop_route(rows: Array[Array]) -> void:
	_looping = true
	for row: Array in rows:
		var at: Vector2 = row[0]
		var entry: float = row[1]
		_pilot.add(at, entry)


func sample(tick: int) -> TickInput:
	if at_tick.has(tick):
		at_tick[tick].call()
	var car: VehicleBody = service.driving
	if car == null or tick < HOLD_TICKS:
		return TickInput.new()
	if _looping:
		top_mps = maxf(top_mps, car.speed())
		peak_slip = maxf(peak_slip, car.slip_angle_deg())
		return _pilot.input_for(car)
	top_mps = maxf(top_mps, car.speed())
	peak_slip = maxf(peak_slip, car.slip_angle_deg())
	min_x = minf(min_x, car.pos.x)
	max_y = maxf(max_y, car.pos.y)
	var step: Dictionary = steps[index]
	_step_ticks += 1
	var until: Array = step["until"]
	if index < steps.size() - 1 and _met(until, car):
		ended_at.append(tick)
		hp_at.append(snappedf(car.hp_lost, 0.1))
		index += 1
		_step_ticks = 0
		step = steps[index]
	var steer: float = step.get("lock", 0.0)
	if step.has("aim"):
		var aim: Vector2 = step["aim"]
		steer = _pilot.steer_throttle(car, aim - car.pos, 99.0).x
	var gas: float = step.get("gas", 1.0)
	if step.has("mps"):  # hold a speed instead of a pedal
		var hold: float = step["mps"]
		gas = clampf(hold - car.vel.dot(car.head), 0.0, 1.0)
	var buttons: int = (1 << VehicleService.BIT_HANDBRAKE) if step.get("hb", false) else 0
	return TickInput.new(buttons, _axis(steer), _axis(-gas))


func summary() -> Dictionary:
	var car: VehicleBody = service.driving
	var night: VehicleNight = service.night
	return {
		"cruisers_sent": night.pursuit.sent if night != null else 0,
		"fuses_blown": night.fuse.blown if night != null else 0,
		"pits": night.pursuit.drive_by.pits if night != null else 0,
		"crew_out": night.pursuit.crew.out if night != null else 0,
		"top_mps": snappedf(top_mps, 0.1),
		"peak_slip_deg": snappedf(peak_slip, 0.1),
		"hp_lost": snappedf(car.hp_lost if car != null else -1.0, 0.1),
		"step_end_ticks": ended_at,
		"step_end_hp_lost": hp_at,
		"min_x": snappedf(min_x, 0.1),
		"max_y": snappedf(max_y, 0.1),
		"end_mps": snappedf(car.speed() if car != null else 0.0, 0.1),
	}


func _met(until: Array, car: VehicleBody) -> bool:
	var kind: String = until[0]
	if kind == "never":
		return false
	if kind == "head":
		var dir: Vector2 = until[1]
		var cos_min: float = until[2]
		return car.head.dot(dir) >= cos_min
	var v: float = until[1]
	var met: Dictionary[String, bool] = {
		"x_lt": car.pos.x < v,
		"x_gt": car.pos.x > v,
		"y_lt": car.pos.y < v,
		"y_gt": car.pos.y > v,
		"mps_lt": car.speed() < v,
		"ticks": _step_ticks >= roundi(v),
	}
	return met.get(kind, false)


static func _axis(v: float) -> int:
	return clampi(roundi(v * TickInput.AXIS_MAX), -TickInput.AXIS_MAX, TickInput.AXIS_MAX)
