class_name ServoLegs
extends RefCounted
## Servo's two walker legs, planted (n37 grounding; render only, reads the body each tick). The
## old gait swung each foot on a sine of the metres walked, in the body's own frame: a turn, a
## strafe, a lunge or a stop dragged both feet over the floor (the owner's "flying on the floor").
## Now a foot holds its spot on the WORLD's floor until its rest point under the body has left it
## by STEP_AT_M, then it lifts, swings ahead of where the body is going and plants again, one
## foot at a time (two only when he is dragged past FORCE_AT_M). With the rotors carrying him
## (ServoHover.level past AIR) both feet leave the floor and tuck; they plant again on landing.

## A foot's rest point from the body's centre (m): out to its side, and ahead.
const HOME_OUT_M: float = 0.85
const HOME_AHEAD_M: float = 1.9
## Tucked under him in the air.
const TUCK_OUT_M: float = 0.7
const TUCK_AHEAD_M: float = 1.1
const STEP_AT_M: float = 0.5
const FORCE_AT_M: float = 1.05
## A step lands this far past the rest point, the way the rest point is moving.
const LEAD_M: float = 0.45
## A step's ticks: slow feet, and the quickest he makes when the floor runs under him.
const SWING_TICKS: int = 9
const SWING_FAST: int = 5
## Standing still this long, a foot left off its rest point comes home.
const SETTLE_TICKS: int = 8
const SETTLE_M: float = 0.18
const AIR: float = 0.5
## A swinging foot's height at mid-step (m).
const STEP_UP_M: float = 0.35
const PLANTED: int = -1
const FLYING: int = -2

## The feet on the world's floor (m); [0] his left (side -1), [1] his right.
var pos: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
## PLANTED, FLYING, or the ticks into a step.
var t: Array[int] = [PLANTED, PLANTED]
## Footfalls for the dust and the meter: Vector3(x, y, tick), z < 0 marks a landing from the air.
var falls: Array[Vector3] = []
var steps: int = 0
var _from: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var _home: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var _dur: Array[int] = [SWING_TICKS, SWING_TICKS]
var _still: int = 0
var _set: bool = false


## A foot's rest point for a body at `at` facing `fwd` (unit); s = -1 / +1.
static func home(at: Vector2, fwd: Vector2, s: float) -> Vector2:
	return at + fwd.orthogonal() * s * HOME_OUT_M + fwd * HOME_AHEAD_M


## One tick: `at` and `fwd` the body's, `fly` the rotors' lift 0..1 (ServoHover.level).
func step(at: Vector2, fwd: Vector2, fly: float, tick: int) -> void:
	var drift: float = 0.0
	for i: int in 2:
		var h: Vector2 = home(at, fwd, -1.0 if i == 0 else 1.0)
		var hv: Vector2 = h - _home[i] if _set else Vector2.ZERO
		_home[i] = h
		drift = maxf(drift, hv.length())
		if not _set:
			pos[i] = h
		elif fly >= AIR:
			_fly(i, at, fwd, hv)
		else:
			_walk(i, h, hv, tick)
	_set = true
	_still = _still + 1 if drift < 0.004 else 0
	while not falls.is_empty() and tick - int(absf(falls[0].z)) > 40:
		falls.remove_at(0)


## 0..1 through foot `i`'s step (0 planted or flying).
func swing(i: int) -> float:
	return clampf(float(t[i]) / float(_dur[i]), 0.0, 1.0) if t[i] >= 0 else 0.0


## Foot `i`'s height over the floor (m): the arc of a step.
func height(i: int) -> float:
	return STEP_UP_M * sin(PI * swing(i)) if t[i] >= 0 else 0.0


## -1..1: which foot is in the air (his left -1, his right +1): the body rocks onto the other.
func rock() -> float:
	return (height(1) - height(0)) / STEP_UP_M


## 1 the tick a step came down, easing to 0 over `ticks`: the body dips onto the planted foot.
func thud(tick: int, ticks: int) -> float:
	if falls.is_empty():
		return 0.0
	var since: int = tick - int(absf(falls[falls.size() - 1].z))
	return clampf(1.0 - float(since) / float(ticks), 0.0, 1.0) if since >= 0 else 0.0


func on_floor(i: int) -> bool:
	return t[i] == PLANTED


## Off the floor: the foot rides with the body and folds in to its tuck.
func _fly(i: int, at: Vector2, fwd: Vector2, hv: Vector2) -> void:
	var s: float = -1.0 if i == 0 else 1.0
	var tuck: Vector2 = at + fwd.orthogonal() * s * TUCK_OUT_M + fwd * TUCK_AHEAD_M
	pos[i] = tuck if t[i] == FLYING else (pos[i] + hv).lerp(tuck, 0.4)
	if ServoSwing.on():
		_from[i] = pos[i]  # n45: down again before it is tucked, it steps from here, not from the start
	if pos[i].distance_to(tuck) < 0.05:
		pos[i] = tuck
		t[i] = FLYING
	elif t[i] == PLANTED:
		_from[i] = pos[i]
		t[i] = 0  # leaving the floor: not planted, not yet tucked


func _walk(i: int, h: Vector2, hv: Vector2, tick: int) -> void:
	if t[i] == FLYING:  # the landing: both feet come down on their rest points
		pos[i] = h
		t[i] = PLANTED
		falls.append(Vector3(h.x, h.y, -float(maxi(tick, 1))))
		return
	if t[i] >= 0:
		_swing(i, h, hv, tick)
		return
	var off: float = pos[i].distance_to(h)
	var other_up: bool = t[1 - i] != PLANTED
	var settle: bool = _still >= SETTLE_TICKS and off > SETTLE_M
	if off > FORCE_AT_M or ((off > STEP_AT_M or settle) and not other_up):
		_from[i] = pos[i]
		_dur[i] = SWING_FAST if hv.length() / SimClock.TICK_DT > 3.5 else SWING_TICKS
		t[i] = 0
		steps += 1


func _swing(i: int, h: Vector2, hv: Vector2, tick: int) -> void:
	t[i] += 1
	var mps: float = hv.length() / SimClock.TICK_DT
	var dur: int = _dur[i]
	var lead: Vector2 = hv.normalized() * minf(LEAD_M, mps * 0.12) if mps > 0.3 else Vector2.ZERO
	var u: float = clampf(float(t[i]) / float(dur), 0.0, 1.0)
	pos[i] = _from[i].lerp(h + lead, u * u * (3.0 - 2.0 * u))
	if t[i] >= dur:
		t[i] = PLANTED
		falls.append(Vector3(pos[i].x, pos[i].y, float(maxi(tick, 1))))
