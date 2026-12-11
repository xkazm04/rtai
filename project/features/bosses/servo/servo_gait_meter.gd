class_name ServoGaitMeter
extends RefCounted
## The grounding number (n37; telemetry of the render side, never hashed, never read by the
## fight): metres a foot DRAWN ON THE FLOOR slides over it. `now` is ServoLegs (planted feet); `was`
## is the gait this replaced, recomputed on the same motion: each foot on a sine of the metres
## walked, 0.7 m either way round a point 1.9 m ahead of the body, one stride per 2.2 m, a foot
## counted on the floor while that sine carries it backwards (or the body does not translate).
## Also the ticks he moved faster than legs can carry him and was still drawn on them.
## ServoRig logs line() every LOG_TICKS and when he falls; tools read it from the run's log.

const LOG_TICKS: int = 600
const WAS_STRIDE_M: float = 2.2
const WAS_SWING_M: float = 0.7

var ticks: int = 0
## Ticks the body moved or turned at all.
var moving: int = 0
var now_slide_m: float = 0.0
var was_slide_m: float = 0.0
## Ticks at or past ServoHover.FLY_MPS drawn standing on legs.
var now_fast_on_legs: int = 0
var was_fast_on_legs: int = 0
var _walk: float = 0.0
var _at: Vector2 = Vector2.ZERO
var _fwd: Vector2 = Vector2.RIGHT
var _now_feet: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var _was_feet: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var _on: Array[bool] = [false, false]
var _set: bool = false


## One sim tick: the body, and the legs and lift as they will be drawn.
func step(at: Vector2, fwd: Vector2, legs: ServoLegs, hover: ServoHover) -> void:
	var moved: float = at.distance_to(_at) if _set else 0.0
	var turned: bool = _set and absf(fwd.angle_to(_fwd)) > 0.0005
	var walk: float = fmod(_walk + moved / WAS_STRIDE_M * TAU, TAU)
	ticks += 1
	moving += 1 if moved > 0.001 or turned else 0
	var fast: bool = moved / SimClock.TICK_DT >= ServoHover.FLY_MPS
	was_fast_on_legs += 1 if fast else 0
	now_fast_on_legs += 1 if fast and hover.level < ServoLegs.AIR else 0
	for i: int in 2:
		var s: float = -1.0 if i == 0 else 1.0
		var phase: float = walk + (PI if s > 0.0 else 0.0)
		var foot: Vector2 = at + fwd.orthogonal() * s * ServoLegs.HOME_OUT_M
		foot += fwd * (ServoLegs.HOME_AHEAD_M + WAS_SWING_M * sin(phase))
		var back: bool = moved <= 0.001 or cos(phase) <= 0.0  # the sine runs the foot backwards
		if _set and back:
			was_slide_m += foot.distance_to(_was_feet[i])
		_was_feet[i] = foot
		if _set and legs.on_floor(i) and _on[i]:
			now_slide_m += legs.pos[i].distance_to(_now_feet[i])
		_now_feet[i] = legs.pos[i]
		_on[i] = legs.on_floor(i)
	_walk = walk
	_at = at
	_fwd = fwd
	_set = true


## Metres slid per second of fight, per foot.
func rate(slide_m: float) -> float:
	return slide_m / maxf(float(ticks) * SimClock.TICK_DT * 2.0, 0.001)


func line(legs: ServoLegs, hover: ServoHover) -> String:
	var text: String = "servo ground: ticks %d moving %d slide_mps was %.3f now %.3f"
	text += " fast_on_legs was %d now %d steps %d flown %d"
	return (
		text
		% [
			ticks,
			moving,
			rate(was_slide_m),
			rate(now_slide_m),
			was_fast_on_legs,
			now_fast_on_legs,
			legs.steps,
			hover.flown
		]
	)
