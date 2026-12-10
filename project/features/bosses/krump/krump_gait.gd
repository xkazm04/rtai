class_name KrumpGait
extends RefCounted
## How one of Krump's two bodies meets the ground (n37 grounding). Stepped once per sim tick from
## the body's position; never writes the sim, never hashed (a meter, like BossMeter): the view
## draws from it, the telemetry measures it. The leg cycle advances by the METRES covered over
## the sheet's drawn stride, so a planted foot stays put; a jet dash, hop or lunge is AIR (no leg
## cycle: he lifts and leans, the shadow stays down), then a SKID (the plant). A stop brings the
## lifted foot down. Footfalls, take-offs and landings are events (the view's dust and marks).

enum Pose { STAND, STEP, AIR, SKID }
enum Event { FOOT, TAKEOFF, LAND }

## A step farther than this in one tick is a teleport (the eject, a respawn), not travel.
const TELEPORT_M: float = 1.2
const MOVE_EPS: float = 0.004  # slower than this (m per tick) he stands
## Walk frames in the cycle (two contact poses, 0 and 2, and two passing poses).
const FRAMES: int = 4
## Above this many walk frames a second the four frames blur (counted as sliding).
const BLUR_FPS: float = 12.5
## A walk whose cycle covers this much more or less ground than its drawn stride slides.
const STRIDE_TOL: float = 0.25
## Ticks a stopped body takes to bring a lifted foot down.
const SETTLE_TICKS: int = 5
## The lean eases this much toward its target each tick; a full lean is ACC_FULL m/s^2.
const LEAN_EASE: float = 0.22
const ACC_FULL: float = 60.0

## Metres of travel per walk frame the view cycles at, and what the sheet draws at this scale.
var stride_m: float = 1.0
var drawn_m: float = 1.0
var side_k: float = 1.0  # sideways and backwards he takes shorter steps
## Ticks to full lift after take-off, the plant after a landing, the foot track's half width (m).
var rise_ticks: int = 4
var skid_ticks: int = 10
var track_m: float = 0.5
## False: the body has no air pose (the old view: every metre is walked).
var airs: bool = true

var pose: Pose = Pose.STAND
## The walk cycle in frames (0..FRAMES).
var phase: float = 0.0
## -1..1: back on his heels .. into the push; the unit direction he travels in.
var lean: float = 0.0
var heading: Vector2 = Vector2.RIGHT
## 0..1 off the ground (AIR), and 0..1 through the plant (SKID: 1 at the landing tick).
var lift: float = 0.0
var plant: float = 0.0
var speed: float = 0.0
## This tick's events and where each happened.
var events: Array[Event] = []
var events_at: Array[Vector2] = []
## The meter: ticks moving, those whose pose explains the travel, metres walked.
var moving: int = 0
var grounded: int = 0
var walked_m: float = 0.0
var cycles: float = 0.0
var feet: int = 0
var airs_n: int = 0  # footfalls and take-offs so far
var _last: Vector2 = Vector2.INF
var _skid: int = 0
var _still: int = 0
var _side: float = 1.0


func setup(cfg: Dictionary) -> KrumpGait:
	stride_m = maxf(BossAttack.opt(cfg, "stride_m", stride_m), 0.05)
	drawn_m = maxf(BossAttack.opt(cfg, "drawn_m", stride_m), 0.05)
	side_k = BossAttack.opt(cfg, "side_k", side_k)
	rise_ticks = maxi(BossAttack.ticks(BossAttack.opt(cfg, "rise_s", 0.07)), 1)
	skid_ticks = maxi(BossAttack.ticks(BossAttack.opt(cfg, "skid_s", 0.17)), 1)
	track_m = BossAttack.opt(cfg, "track_m", track_m)
	return self


## One sim tick: the body is at `pos` facing `facing`; `air` = a dash, hop or lunge runs.
func step(pos: Vector2, facing: Vector2, air: bool) -> void:
	events.clear()
	events_at.clear()
	var d: Vector2 = pos - _last if _last != Vector2.INF else Vector2.ZERO
	_last = pos
	if d.length() > TELEPORT_M:
		d = Vector2.ZERO
		pose = Pose.STAND
		lift = 0.0
	var dist: float = d.length()
	var was: float = speed
	speed = dist / SimClock.TICK_DT
	if dist > MOVE_EPS:
		heading = d / dist
	var target: float = clampf((speed - was) / SimClock.TICK_DT / ACC_FULL, -1.0, 1.0)
	if air and airs:
		_air(pos)
		target = 1.0
	elif pose == Pose.AIR:
		_land(pos)
	elif _skid > 0:
		_skid -= 1
		plant = float(_skid) / float(skid_ticks)
		lift = move_toward(lift, 0.0, 0.5)
		pose = Pose.SKID if _skid > 0 else Pose.STAND
		target = -plant
	elif dist > MOVE_EPS:
		_walk(pos, d, facing)
	else:
		_stand(pos, facing)
	lean = lerpf(lean, target, LEAN_EASE)
	_meter(dist)


## The walk frame to draw (0..FRAMES-1).
func frame() -> int:
	return posmod(floori(phase), FRAMES)


## 0..1: how high the body rides in its step (0 on a contact pose, 1 mid-pass).
func bob() -> float:
	return 0.5 - 0.5 * cos(phase * PI) if pose == Pose.STEP or pose == Pose.STAND else 0.0


## Metres of ground per drawn leg cycle walked so far (the sheet's own is drawn_m x FRAMES).
func metres_per_cycle() -> float:
	return walked_m / cycles if cycles > 0.0 else 0.0


func telemetry() -> Dictionary:
	var slide: float = 1.0 - float(grounded) / float(maxi(moving, 1))
	var drawn: float = drawn_m * float(FRAMES)
	var out: Dictionary = {"moving": moving, "grounded": grounded, "slide_share": slide}
	out.merge({"m_per_cycle": metres_per_cycle(), "drawn_m_per_cycle": drawn, "airs": airs_n})
	return out


func _air(pos: Vector2) -> void:
	if pose != Pose.AIR:
		_event(Event.TAKEOFF, pos)
		airs_n += 1
	pose = Pose.AIR
	lift = move_toward(lift, 1.0, 1.0 / float(rise_ticks))
	_skid = 0
	plant = 0.0


func _land(pos: Vector2) -> void:
	pose = Pose.SKID
	_skid = skid_ticks
	plant = 1.0
	phase = float(posmod(roundi(phase / 2.0) * 2, FRAMES))  # both feet down
	_event(Event.LAND, pos)


func _walk(pos: Vector2, d: Vector2, facing: Vector2) -> void:
	pose = Pose.STEP
	_still = 0
	var along: float = d.normalized().dot(facing)
	var per: float = stride_m * (1.0 if along > 0.5 else side_k)
	var before: int = floori(phase)
	var turn: float = d.length() / per
	phase += -turn if along < -0.5 else turn  # backing off: the cycle runs backwards
	walked_m += d.length()
	cycles += turn / float(FRAMES)
	if floori(phase) != before and posmod(floori(phase), 2) == 0:
		_foot(pos, facing)
	phase = fposmod(phase, float(FRAMES))


func _stand(pos: Vector2, facing: Vector2) -> void:
	pose = Pose.STAND
	_still += 1
	var f: float = fposmod(phase, 2.0)
	if f < 0.02:
		return
	var before: int = floori(phase)
	phase += (2.0 - f) / float(maxi(SETTLE_TICKS - _still + 1, 1))  # the lifted foot comes down
	if floori(phase) != before and posmod(floori(phase), 2) == 0:
		phase = float(posmod(floori(phase), FRAMES))
		_foot(pos, facing)


func _foot(pos: Vector2, facing: Vector2) -> void:
	_side = -_side
	feet += 1
	_event(Event.FOOT, pos + facing.orthogonal() * _side * track_m)


func _event(kind: Event, at: Vector2) -> void:
	events.append(kind)
	events_at.append(at)


## Grounded: in the air, planting, or walking at the drawn stride and a cadence the eye follows.
func _meter(dist: float) -> void:
	if dist <= MOVE_EPS:
		return
	moving += 1
	if pose == Pose.AIR or pose == Pose.SKID:
		grounded += 1
		return
	var fits: bool = absf(stride_m / drawn_m - 1.0) <= STRIDE_TOL
	var fps: float = speed / stride_m
	grounded += 1 if pose == Pose.STEP and fits and fps <= BLUR_FPS else 0
