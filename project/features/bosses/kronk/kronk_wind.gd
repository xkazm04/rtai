class_name KronkWind
extends RefCounted
## n45 (`--kronk-sweep-n45`, render only): Kronk's two swings are seen coming, and what is over
## looks over. One rule for the whole crane: lit, lifted and out beside him is a blow to come, dark,
## tipped and down at his feet is a blow that was. Before the low sweep his trunk winds away from
## Rivet and drags the magnet up behind him; before the backhand he cocks the claw up high.
## Both come round in the last RELEASE ticks, so the swing starts where the sim's fan starts.

const FLAG: String = "--kronk-sweep-n45"
const SWEEP: StringName = &"crane_sweep"
const BACKHAND: StringName = &"claw_back"
## The wound magnet: this far round from the aim past the fan's first edge (rad) and out (m), at
## least SIDE_M beside him, UP_M over his soles on the screen; `SET_K` of the tell is the way there,
## then it only creeps and shudders.
const PAST: float = 0.62
const OUT_M: float = 5.0
const SIDE_M: float = 4.4
const UP_M: float = 5.2
const SET_K: float = 0.2
const CREEP: float = 0.16
const RELEASE: int = 3
## The magnet drags on the ground through the swing and lies there for LIE_K of the recovery.
const LOW_M: float = 0.45
const LIE_K: float = 0.62
const TILT: float = 0.38
const DARK: float = 0.45
## He hauls it to his feet, this far before him (m), over HAUL ticks; a rim lights over LIT_K.
const FEET_M: float = 2.9
const HAUL: float = 14.0
const LIT_K: float = 0.2
## The cocked claw: round from the aim (rad), out, beside him and up (m), its elbow this far out
## (m; a straight arm reads as a blow already struck); hanging spent, and at rest as ever.
const CLAW_BACK: float = 1.8
const CLAW_OUT_M: float = 2.8
const CLAW_SIDE_M: float = 2.6
const CLAW_UP_M: float = 8.0
const CLAW_BEND_M: float = 2.0
## While the claw is up the magnet sinks to this share of its carrying height, out of its way.
const CLAW_DROP_K: float = 0.4
const CLAW_SET_K: float = 0.3
const CLAW_SPENT_H_M: float = 0.35
## The trunk: thrown this far (px) toward what he has wound up, down into his knees for the sweep
## and up on them for the claw; through the blow after it; spent he sinks and hangs forward.
const WIND_PX: float = 52.0
const COIL_PX: float = 20.0
const REACH_UP_PX: float = 18.0
const THROW_PX: float = 46.0
const SPENT_PX: float = 26.0
const SPENT_SINK_PX: float = 40.0
const SWING_ROWS: Array[StringName] = [SWEEP, BACKHAND]
const BUSY: Array[BossFight.State] = [
	BossFight.State.WINDUP, BossFight.State.ACTIVE, BossFight.State.RECOVER
]

## A test or a dev scene pins the answer here: 1 on, 0 off, -1 = read the launch flags.
static var forced: int = -1


static func on() -> bool:
	return forced == 1 if forced >= 0 else LaunchArgs.on(FLAG)


## He swings now (from the tell to the end of the recovery) and the switch is on.
static func swings(f: BossFight) -> bool:
	return f.attack != null and f.attack.id in SWING_ROWS and f.state in BUSY and on()


## 0 upright .. 1 wound up as far as he goes, and back to 0 as the swing is let go.
static func wound(f: BossFight) -> float:
	if f.state != BossFight.State.WINDUP:
		return 0.0
	var set_k: float = SET_K if f.attack.id == SWEEP else CLAW_SET_K
	return smoothstep(0.0, set_k, _tell(f)) * (1.0 - released(f))


## 0 .. 1 over the last RELEASE ticks of the tell.
static func released(f: BossFight) -> float:
	return clampf(1.0 - float(f.attack.windup - f.t) / float(RELEASE), 0.0, 1.0)


## The magnet comes round by force, not on its cable's own time.
static func rigid(f: BossFight) -> bool:
	return swings(f) and f.state == BossFight.State.WINDUP and released(f) > 0.0


static func _tell(f: BossFight) -> float:
	return clampf(float(f.t) / float(maxi(f.attack.windup, 1)), 0.0, 1.0)


## How far a recovery has him spent: 1, then up again over what is left of it.
static func spent(f: BossFight) -> float:
	if f.state != BossFight.State.RECOVER or f.attack == null or f.t < 0:
		return 0.0
	var gone: float = float(f.t) / float(maxi(f.attack.recovery, 1))
	return 1.0 - smoothstep(LIE_K, 1.0, gone)


## A magnet that lies there has fallen over and gone dark: nobody holds it ready. x = how far it is
## tipped (rad), y = how dark it is.
static func fallen(f: BossFight) -> Vector2:
	if not on() or f.state != BossFight.State.RECOVER or f.attack == null:
		return Vector2.ZERO
	var k: float = smoothstep(0.0, 8.0, float(f.t)) * spent(f)
	return Vector2(TILT if KronkPoses.magnet(f).x > f.body.pos.x else -TILT, DARK) * k


## Where the magnet is in a swing: ground x, y and height (m).
static func magnet(f: BossFight, rest: Vector3) -> Vector3:
	if f.attack.id == BACKHAND:
		var low: Vector3 = Vector3(rest.x, rest.y, rest.z * CLAW_DROP_K)
		return rest.lerp(low, wound(f)) if spent(f) <= 0.0 else at_feet(f, rest)
	var half: float = deg_to_rad(f.attack.arc_deg) * 0.5
	var far: float = f.attack.range_m - KronkPoses.DISC_M
	match f.state:
		BossFight.State.WINDUP:
			var k: float = smoothstep(0.0, SET_K, _tell(f))
			var creep: float = CREEP * _tell(f) + sin(float(f.t) * 2.1) * 0.012
			var back: Vector3 = _aside(f, -(half + PAST) - creep, Vector3(OUT_M, SIDE_M, UP_M))
			var first: Vector3 = _round(f, Vector3(-half, far, LOW_M))
			return rest.lerp(back, k).lerp(first, released(f))
		BossFight.State.ACTIVE:
			var k: float = float(f.t) / float(maxi(f.attack.active, 1))
			return _round(f, Vector3(lerpf(-half, half, k), far, LOW_M))
	var end: Vector3 = _round(f, Vector3(half, far, LOW_M))
	return end.lerp(at_feet(f, rest), smoothstep(0.0, HAUL, float(f.t)))


## Spent, whatever he threw: the magnet lies before his feet, dragged there, and is picked up late.
static func at_feet(f: BossFight, rest: Vector3) -> Vector3:
	var p: Vector2 = f.body.pos + f.body.facing * FEET_M
	return rest.lerp(Vector3(p.x, p.y, LOW_M), spent(f))


## With the switch the rim of a magnet that is about to strike lights at once and stays lit, the
## sweep's too: lit and lifted it comes, dark and down it is over. `plain` = the slow ramp.
static func lit(f: BossFight, plain: float, dead: bool) -> float:
	if dead or f.attack == null or not on():
		return plain
	if f.attack.id == SWEEP and f.state == BossFight.State.ACTIVE:
		return 1.0
	if f.state != BossFight.State.WINDUP or (plain <= 0.0 and f.attack.id != SWEEP):
		return plain
	return smoothstep(0.0, LIT_K, _tell(f))


## A wound-up arm, seen from any side: round from the aim (rad) and `how.x` out (m), but at least
## `how.y` beside him on the side away from Rivet, and drawn `how.z` over his soles on the screen:
## behind his back it would hide, over his head the top of the picture cuts it off.
static func _aside(f: BossFight, ang: float, how: Vector3) -> Vector3:
	var d: Vector2 = f.aim.rotated(ang) * how.x
	var away: float = -signf(f.aim.x) if absf(f.aim.x) > 0.3 else signf(d.x)
	if d.x * away < how.y:
		d.x = away * how.y
	return Vector3(f.body.pos.x + d.x, f.body.pos.y + d.y, maxf(how.z + d.y, 1.0))


## `at`: round from the aim (rad), out from him and up (m).
static func _round(f: BossFight, at: Vector3) -> Vector3:
	var p: Vector2 = f.body.pos + f.aim.rotated(at.x) * at.y
	return Vector3(p.x, p.y, at.z)


## The claw's tip, ground x, y and height (m); `plain` = where KronkPoses has it.
static func claw(f: BossFight, plain: Vector2) -> Vector3:
	var h: float = lerpf(KronkPoses.CLAW_H_M, CLAW_SPENT_H_M, spent(f))
	if f.attack == null or f.attack.id != BACKHAND or f.state != BossFight.State.WINDUP:
		return Vector3(plain.x, plain.y, h)
	var half: float = deg_to_rad(f.attack.arc_deg) * 0.5
	var rest: Vector2 = f.body.facing.rotated(-KronkPoses.CLAW_SIDE) * KronkPoses.CLAW_REST_M
	var k: float = smoothstep(0.0, CLAW_SET_K, _tell(f))
	var hangs: Vector2 = f.body.pos + rest
	var up: Vector3 = _aside(f, CLAW_BACK, Vector3(CLAW_OUT_M, CLAW_SIDE_M, CLAW_UP_M))
	var from: Vector3 = Vector3(hangs.x, hangs.y, KronkPoses.CLAW_H_M).lerp(up, k)
	var hit: Vector2 = f.body.pos + f.aim.rotated(half) * (f.attack.range_m - 0.4)
	return from.lerp(Vector3(hit.x, hit.y, KronkPoses.CLAW_H_M), released(f))


## How the trunk goes with it (KronkCarriage.of's x, y lean and z sink, px).
static func carry(f: BossFight) -> Vector3:
	var sweeps: bool = f.attack.id == SWEEP
	var side: float = -1.0 if sweeps else 1.0
	var k: float = wound(f)
	if f.state == BossFight.State.WINDUP:
		var what: Vector3 = claw(f, f.body.pos)
		if sweeps:
			what = magnet(f, Vector3(f.body.pos.x, f.body.pos.y, KronkPoses.REST_H_M))
		var to: Vector2 = (Vector2(what.x, what.y) - f.body.pos).normalized() * WIND_PX * k
		return Vector3(to.x, to.y, (COIL_PX if sweeps else -REACH_UP_PX) * k)
	if f.state == BossFight.State.ACTIVE:
		var at: float = float(f.t) / float(maxi(f.attack.active, 1))
		var after: Vector2 = f.aim.rotated(side * lerpf(1.0, -1.0, at)) * THROW_PX
		return Vector3(after.x, after.y, COIL_PX * at)
	return hang(f)


## Spent: he hangs forward over his feet, breathing.
static func hang(f: BossFight) -> Vector3:
	var over: float = spent(f)
	var lean: Vector2 = f.body.facing * SPENT_PX * over
	return Vector3(lean.x, lean.y, (SPENT_SINK_PX + sin(float(f.t) * 0.2) * 3.0) * over)
