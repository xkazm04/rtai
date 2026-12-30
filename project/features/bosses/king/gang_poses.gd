class_name GangPoses
extends RefCounted
## n45 (`--guard-poses-n45`, render only): what a King's guard's body says, from his fight alone.
## The tell is the longest outline he has: the gold fist drawn up and back, away from Rivet, the
## body coiled under it. The blow is one line at Rivet. After it he is spent: small, low, arms
## hanging. Beaten he goes over at once, along the blow that felled him. Walking stays the rig's.
## GangPuppet lays the numbers on his cut-out. The hands are on the SCREEN (x right, y down), in
## arm lengths from the shoulder, so a tell reads the same from every side.

## What a pose is made of (an index into its numbers).
enum { FIST_X, FIST_Y, OFF_X, OFF_Y, LOW, LEAN, PUSH, NOD, SHARE, COUNT }

const FLAG: String = "--guard-poses-n45"
## Ticks before the window in which the fist already leaves (RigClips.JAB_TICKS: out on the hit).
const JAB: int = 2
## This long before the blow the tell goes from cocked to full. BossBeat holds a guard at 24 ticks
## and gives him those to strike once he may: so who waits is never drawn as who strikes. The jerk
## of it lasts LOCK_JERK; the blow's line holds HANG ticks into the recovery; in its last RISE ticks
## he comes back up.
const SET: int = 22
const LOCK_JERK: int = 7
const HANG: int = 5
const RISE: int = 12
## The share of the way to the wanted pose a body goes each tick.
const PACE: Dictionary[StringName, float] = {
	&"tell": 0.24, &"blow": 0.62, &"spent": 0.3, &"walk": 0.16, &"down": 0.4
}
## The drawn legs' row for a body that stands still: the wide stride under the tell, one knee up for
## the beaten. The rest walk or stand as the card itself decides.
const LEGS: Dictionary[StringName, int] = {&"tell": 1, &"down": 4}
## Ticks from standing to the ground, and the small bounce after.
const FALL: int = 13
const BOUNCE: int = 9
const BOUNCE_RAD: float = 0.13
## A body lies at most this far off the screen's level: pointing up or down it reads as standing.
const LIE_RAD: float = 0.38

var _puppet: GangPuppet = GangPuppet.new()
var _now: Dictionary[int, PackedFloat32Array] = {}
var _fell_at: Dictionary[int, int] = {}


## Null with the flag off, and straight down (the cut-out has no height to pose there).
static func enrol() -> GangPoses:
	return GangPoses.new() if LaunchArgs.on(FLAG) and not ViewMode.shared().is_flat() else null


## Before the rig's own step: his legs for this pose, and what a fall left undone.
func before(rig: CutRig, f: BossFight) -> void:
	var row: int = LEGS.get(mood(f), -1)
	_puppet.before(rig, _pose(f), row)


## After the rig's own step: `steps` ticks nearer to what his fight says, laid on his body.
func lay(rig: CutRig, f: BossFight, now: int, steps: int) -> void:
	var pose: PackedFloat32Array = _pose(f)
	var way: Vector2 = GangPuppet.on_screen(f.body.facing)
	var goal: PackedFloat32Array = want(f, now, way, GangPuppet.fist_side(f.body.facing))
	var pace: float = PACE[mood(f)]
	for _k: int in steps:
		for i: int in COUNT:
			pose[i] = lerpf(pose[i], goal[i], pace)
	_now[f.body.id] = pose
	var near: bool = GangPuppet.fist_side(f.body.facing).y > -0.1
	GangPuppet.look(rig)
	_puppet.lay(rig, pose, near and mood(f) in [&"tell", &"blow"])
	rig.dead = f.state == BossFight.State.DEFEATED
	if rig.dead:
		var since: int = now - _fell_at.get_or_add(f.body.id, now)
		_puppet.topple(rig, fall(f.body, since))


func _pose(f: BossFight) -> PackedFloat32Array:
	if not _now.has(f.body.id):
		_now[f.body.id] = _of([0.0, 0.6, 0.0, 0.6, 0.0, 0.0, 0.0, 0.0, 0.0])
	return _now[f.body.id]


## Which of his five bodies his fight asks for.
static func mood(f: BossFight) -> StringName:
	match f.state:
		BossFight.State.WINDUP:
			return &"tell" if f.tell_left() > JAB else &"blow"
		BossFight.State.ACTIVE:
			return &"blow"
		BossFight.State.RECOVER:
			if f.t <= HANG:
				return &"blow"
			return &"spent" if f.t < f.attack.recovery - RISE else &"walk"
		BossFight.State.DEFEATED:
			return &"down"
		BossFight.State.DOWN, BossFight.State.CHECK:
			return &"spent"
	return &"walk"


## The pose he goes to; `way` = Rivet's direction on the screen, `side` = where his fist's shoulder
## is (screen).
static func want(f: BossFight, now: int, way: Vector2, side: Vector2) -> PackedFloat32Array:
	var x: float = way.x
	var beat: float = float(now)
	match mood(f):
		&"tell":
			return _tell(f, beat, way, side)
		&"blow":
			var line: Vector2 = way * 1.05
			return _of(
				[line.x, line.y, -x * 0.5, 0.35 - way.y * 0.2, 0.45, x * 0.42, 0.3, x * 0.1, 1.0]
			)
		&"spent":
			var heave: float = sin(beat * 0.16) * 0.03
			return _of([x * 0.2, 0.6, x * 0.25, 0.56, 0.75 + heave, x * 0.4, 0.1, x * 0.35, 1.0])
		&"down":
			return _of([0.05, 0.92, -0.08, 0.88, 0.1, 0.0, 0.0, 0.15, 1.0])
	return _of([0.0, 0.7, 0.0, 0.7, 0.0, 0.0, 0.0, 0.0, 0.0])


## First the fist is cocked beside his head and the body sinks; while he waits for his turn
## (BossBeat) it trembles there and his weight goes from foot to foot. SET ticks before the blow it
## whips up and back as far as it goes, clear of his own head, the free arm shoots out at Rivet, he
## drops into the crouch and stands dead still.
static func _tell(f: BossFight, beat: float, way: Vector2, side: Vector2) -> PackedFloat32Array:
	var x: float = way.x
	var fist: Vector2 = Vector2(clampf(side.x * 1.4 - x * 0.72, -0.8, 0.8), -0.78)
	if f.tell_left() > SET:
		fist = fist * 0.55 + Vector2(sin(beat * 1.9), cos(beat * 2.3)) * 0.04
		var off: Vector2 = side * 0.42 + Vector2(0.0, 0.12)  # across his chest
		var sway: float = sin(beat * 0.15) * 0.05 - x * 0.12
		return _of(
			[fist.x, fist.y, off.x, off.y, 0.4 + sin(beat * 0.3) * 0.08, sway, 0.0, x * 0.1, 1.0]
		)
	var jerk: float = 1.0 - clampf(float(SET - f.tell_left()) / LOCK_JERK, 0.0, 1.0)
	fist *= 1.14 + 0.18 * jerk
	return _of(
		[
			fist.x,
			fist.y,
			x * 0.95,
			way.y * 0.95,
			0.85 + 0.15 * jerk,
			-x * 0.35,
			-0.12,
			x * 0.12,
			1.0
		]
	)


## How far over he is, `since` ticks after he was beaten (radians on the screen, clockwise), with a
## small bounce as he meets the ground.
static func fall(body: Fighter, since: int) -> float:
	var away: Vector2 = body.hurt_dir if body.hurt_dir != Vector2.ZERO else -body.facing
	away = GangPuppet.on_screen(away)
	var right: float = 1.0 if away.x >= 0.0 else -1.0
	var over: float = PI * 0.5 + clampf(asin(clampf(away.y, -1.0, 1.0)), -LIE_RAD, LIE_RAD)
	var k: float = clampf(float(since) / FALL, 0.0, 1.0)
	var up: float = clampf(float(since - FALL) / BOUNCE, 0.0, 1.0)
	return right * (over * k * k - sin(up * PI) * BOUNCE_RAD)


static func _of(numbers: Array[float]) -> PackedFloat32Array:
	return PackedFloat32Array(numbers)
