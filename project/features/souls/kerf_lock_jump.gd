class_name KerfLockJump
extends RefCounted
## n32 ghost 02 (view only, no sim state): when Kerf's drop lock breaks in the wind-up (the target
## died, walked out of range or behind a wall) the cut tick re-picks. This drawn state carries the
## lock brackets from the lost body to the pick the cut WILL make over TRAVEL_TICKS (ease-out), so
## the swap shows before the cut; on arrival they flash once (FLASH_SCALE down to 1 over
## FLASH_TICKS). With no pick they shrink to nothing over the same ticks (the cut will whiff).

const TRAVEL_TICKS: int = 7
const FLASH_TICKS: int = 4
const FLASH_SCALE: float = 1.3

## Where the brackets are (m), their radius (m) and their scale (0 = gone).
var center: Vector2 = Vector2.ZERO
var radius: float = 0.0
var scale: float = 1.0

var _since: int = -1
var _from: Vector2 = Vector2.ZERO
var _from_radius: float = 0.0


func active() -> bool:
	return _since >= 0


## Where the lock broke (the lost body's spot, m): the redirect streak's start.
func lost_spot() -> Vector2:
	return _from


func clear() -> void:
	_since = -1
	scale = 1.0


## The lock broke on `tick` with the old body at `from`; a second call while jumping keeps it.
func begin(tick: int, from: Vector2, from_radius: float) -> void:
	if _since >= 0:
		return
	_since = tick
	_from = from
	_from_radius = from_radius


## Place the brackets for `tick` toward the pick (`has_to` false = nothing to cut).
func step(tick: int, to: Vector2, to_radius: float, has_to: bool) -> void:
	var t: int = tick - _since
	if not has_to:
		center = _from
		radius = _from_radius
		scale = shrink(t)
		return
	center = jump_center(_from, to, t)
	radius = lerpf(_from_radius, to_radius, travel_k(t))
	scale = arrival_scale(t)


## 0..1 ease-out share of the travel after `t` ticks.
static func travel_k(t: int) -> float:
	var u: float = clampf(float(t) / float(TRAVEL_TICKS), 0.0, 1.0)
	return 1.0 - (1.0 - u) * (1.0 - u)


static func jump_center(from: Vector2, to: Vector2, t: int) -> Vector2:
	return from.lerp(to, travel_k(t))


## 1 while travelling, then the arrival flash FLASH_SCALE -> 1 over FLASH_TICKS.
static func arrival_scale(t: int) -> float:
	var over: int = t - TRAVEL_TICKS
	if over < 0 or over >= FLASH_TICKS:
		return 1.0
	return lerpf(FLASH_SCALE, 1.0, float(over) / float(FLASH_TICKS))


## The no-pick cue: 1 -> 0 over TRAVEL_TICKS, gone after.
static func shrink(t: int) -> float:
	return 1.0 - clampf(float(t) / float(TRAVEL_TICKS), 0.0, 1.0)
