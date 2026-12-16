class_name ThroneTyres
extends RefCounted
## Roll from visible travel along each tyre. A slide across the car leaves a skid,
## a turn carries the outside wheel farther, and a camera pan never spins a hub.

const LIMIT: float = 0.24  # rad, inside the wheel well
const RATE: float = 2.4 * SimClock.TICK_DT
const RADIUS: float = KingCarStack.TYRE_M.x

var roll: PackedFloat64Array = PackedFloat64Array([0.0, 0.0, 0.0, 0.0])
var steer: PackedFloat64Array = PackedFloat64Array([0.0, 0.0, 0.0, 0.0])
var _at: Vector2 = Vector2.INF
var _heading: float = 0.0
var _tick: int = -1


func stop() -> void:
	_at = Vector2.INF
	steer.fill(0.0)


func track(at: Vector2, heading: float, tick: int) -> void:
	if _at != Vector2.INF and tick == _tick:
		return
	var change: float = angle_difference(_heading, heading)
	var frames: int = tick - _tick
	if _at != Vector2.INF and frames > 0 and frames <= KingRigs.MAX_STEPS:
		var step: Vector2 = (at - _at).rotated(-(_heading + change * 0.5))
		if step.length() <= KingCarSway.MARK_MAX_M and absf(change) < PI * 0.5:
			_advance(step, change, frames)
		else:
			stop()
	else:
		stop()
	_at = at
	_heading = heading
	_tick = tick


func _advance(step: Vector2, turn: float, frames: int) -> void:
	for i: int in 4:
		var hub: Vector2 = KingCarSway.wheel(Vector2.ZERO, Vector2.RIGHT, i)
		var arc: Vector2 = step + Vector2(-hub.y, hub.x) * turn
		# Steer the fronts into the turn, without snapping sideways during a skid or spin.
		var target: float = 0.0
		if i >= 2 and absf(step.x) > SimClock.TICK_DT * float(frames):
			var bend: float = atan2(hub.x * turn * signf(step.x), absf(arc.x))
			target = clampf(bend, -LIMIT, LIMIT)
		steer[i] = move_toward(steer[i], target, RATE * float(frames))
		var travel: float = arc.dot(Vector2.from_angle(steer[i]))
		roll[i] = wrapf(roll[i] - travel / RADIUS, -PI, PI)
