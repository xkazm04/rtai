class_name KronkCultFeet
extends RefCounted
## n45 (`--cult-walk-n45`, render only): a cultist's two boots, stepped on sim ticks. One boot
## stands on its spot while he passes over it, the other is carried ahead of him; the way he covers
## drives it, never a clock, so a boot on the ground does not slide at any pace. He hobbles: on the
## bad leg he falls short and sinks, and that boot is hauled along close to the ground.

## The bad leg (his right); the other is the good one.
const BAD: int = 0
const GOOD: int = 1
## The way he covers while he stands on each leg (m) at FULL_MPS; slower steps are shorter.
const ADVANCE_M: Array[float] = [0.6, 0.98]
const FULL_MPS: float = 3.4
const SHORTEST: float = 0.4
## The lunge of his blow is one long tread.
const LUNGE_M: float = 1.7
## How high each boot is carried (m).
const LIFT_M: Array[float] = [0.05, 0.16]
## Half the width he stands on (m), and a boot this far from its place is put right (m).
const TRACK_M: float = 0.19
const OFF_M: float = 0.14
## Ticks a step takes at most, so he does not stand on one leg.
const STEP_TICKS: int = 16
## Slower than this (m a tick) is standing; farther than this in a tick he was put somewhere else.
const STILL_M: float = 0.006
const JUMP_M: float = 1.2

## Where the two boots are (m, on the ground) and how high (m).
var at: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var high: Array[float] = [0.0, 0.0]
## The boot in the air (-1 = both stand) and how far through its step it is (0..1).
var swing: int = -1
var k: float = 0.0
var steps: int = 0
var vel: Vector2 = Vector2.ZERO
var _last: Vector2 = Vector2.INF
var _from: Vector2 = Vector2.ZERO


## The body is at `pos` (m), facing `facing`, `ticks` sim ticks after the step before.
func step(pos: Vector2, facing: Vector2, ticks: int, lunge: bool = false) -> void:
	if _last == Vector2.INF or pos.distance_to(_last) > JUMP_M * float(ticks):
		_stand(pos, facing)
	var d: Vector2 = pos - _last
	_last = pos
	vel = vel.lerp(d / (SimClock.TICK_DT * float(ticks)), 1.0 - pow(0.7, float(ticks)))
	var moving: bool = d.length() > STILL_M * float(ticks)
	if swing < 0:
		_lift(pos, facing, moving)
	if swing < 0:
		return
	var way: float = LUNGE_M if lunge else advance(1 - swing)
	k = minf(k + maxf(d.length() / way, float(ticks) / STEP_TICKS), 1.0)
	var ahead: Vector2 = vel.normalized() * way * 0.5 if moving else Vector2.ZERO
	var goal: Vector2 = home(pos, facing, swing) + ahead
	at[swing] = _from.lerp(goal, k * (2.0 - k))  # torn off the ground, set down
	high[swing] = LIFT_M[swing] * sin(k * PI)
	if k >= 1.0:
		high[swing] = 0.0
		steps += 1
		swing = 1 - swing if moving else -1
		_from = at[maxi(swing, 0)]
		k = 0.0


## The way he covers on leg `i` at his pace now (m).
func advance(i: int) -> float:
	return ADVANCE_M[i] * clampf(vel.length() / FULL_MPS, SHORTEST, 1.2)


## Where boot `i` stands when he stands.
static func home(pos: Vector2, facing: Vector2, i: int) -> Vector2:
	var side: float = 1.0 if i == BAD else -1.0
	return pos + Vector2(-facing.y, facing.x) * TRACK_M * side


## -1..1: which leg carries him (-1 the bad one, 1 the good one), 0 = both.
func weight() -> float:
	if swing < 0:
		return 0.0
	return sin(k * PI) * (1.0 if swing == BAD else -1.0)


func _stand(pos: Vector2, facing: Vector2) -> void:
	_last = pos
	vel = Vector2.ZERO
	swing = -1
	for i: int in 2:
		at[i] = home(pos, facing, i)
		high[i] = 0.0


## The boot farthest from its place goes first; standing, only one that is well out of place.
func _lift(pos: Vector2, facing: Vector2, moving: bool) -> void:
	var off: Array[float] = [0.0, 0.0]
	for i: int in 2:
		off[i] = at[i].distance_to(home(pos, facing, i))
	var worst: int = GOOD if off[GOOD] > off[BAD] else BAD
	if off[worst] > (0.02 if moving else OFF_M):
		swing = worst
		_from = at[worst]
		k = 0.0
