class_name KronkWind
extends RefCounted
## n45 (`--kronk-sweep-n45`, render only): Kronk's two swings are seen coming, and what is over
## looks over. One rule for the whole crane: the magnet OFF the ground and behind him is a blow to
## come, the magnet ON the ground is a blow that was. Before the low sweep his trunk winds away from
## Rivet and drags the magnet up behind his shoulder; before the backhand the claw goes up over his
## head. Both come round in the last RELEASE ticks, so the swing starts where the sim's fan starts.
## After a blow he hangs over his feet until most of his recovery is gone. The fight reads nothing.

const FLAG: String = "--kronk-sweep-n45"
const SWEEP: StringName = &"crane_sweep"
const BACKHAND: StringName = &"claw_back"
## The wound magnet: this far round from the aim past the fan's first edge (rad), this far out and
## this high (m); `SET_K` of the tell is the way there, then it only creeps and shudders.
const PAST: float = 0.62
const OUT_M: float = 5.0
const UP_M: float = 5.6
const SET_K: float = 0.2
const CREEP: float = 0.16
const RELEASE: int = 3
## The magnet drags on the ground through the swing and lies there for LIE_K of the recovery.
const LOW_M: float = 0.45
const LIE_K: float = 0.62
const TILT: float = 0.38
## The raised claw: round from the aim (rad), out and up (m); hanging spent, and at rest as ever.
const CLAW_BACK: float = 2.25
const CLAW_OUT_M: float = 2.9
const CLAW_UP_M: float = 7.2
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

## A test or a dev scene pins the answer here: 1 on, 0 off, -1 = read the launch flags.
static var forced: int = -1


static func on() -> bool:
	return forced == 1 if forced >= 0 else LaunchArgs.on(FLAG)


## He swings now (from the tell to the end of the recovery) and the switch is on.
static func swings(f: BossFight) -> bool:
	return f.attack != null and f.attack.id in SWING_ROWS and _busy(f) and on()


static func _busy(f: BossFight) -> bool:
	return (
		f.state == BossFight.State.WINDUP
		or f.state == BossFight.State.ACTIVE
		or f.state == BossFight.State.RECOVER
	)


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


## The same with the switch: how far the magnet of a hurl or a pull has sunk to the ground.
static func sag(f: BossFight) -> float:
	return spent(f) if on() else 0.0


## A magnet that lies there has fallen over, away from him: nobody holds it ready.
static func tilt(f: BossFight) -> float:
	if not on() or f.state != BossFight.State.RECOVER or f.attack == null:
		return 0.0
	var side: float = -1.0 if KronkPoses.magnet(f).x < f.body.pos.x else 1.0
	return side * TILT * smoothstep(0.0, 8.0, float(f.t)) * spent(f)


## Where the magnet is in a swing: ground x, y and height (m).
static func magnet(f: BossFight, rest: Vector3) -> Vector3:
	if f.attack.id == BACKHAND:
		return Vector3(rest.x, rest.y, lerpf(rest.z, LOW_M, spent(f)))
	var half: float = deg_to_rad(f.attack.arc_deg) * 0.5
	var far: float = f.attack.range_m - KronkPoses.DISC_M
	match f.state:
		BossFight.State.WINDUP:
			var k: float = smoothstep(0.0, SET_K, _tell(f))
			var creep: float = CREEP * _tell(f) + sin(float(f.t) * 2.1) * 0.012 * k
			var back: Vector3 = Vector3(-(half + PAST) * k - creep * k, OUT_M, UP_M)
			back.y = lerpf(KronkPoses.REST_M, OUT_M, k)
			back.z = lerpf(KronkPoses.REST_H_M, UP_M, k)
			var at: Vector3 = _round(f, back.lerp(Vector3(-half, far, LOW_M), released(f)))
			return Vector3(at.x, at.y, at.z + _clear(f, at) * k * (1.0 - released(f)))
		BossFight.State.ACTIVE:
			var k: float = float(f.t) / float(maxi(f.attack.active, 1))
			return _round(f, Vector3(lerpf(-half, half, k), far, LOW_M))
	var over: float = spent(f)
	var lies: Vector3 = _round(f, Vector3(half, lerpf(OUT_M, far, over), LOW_M))
	return rest.lerp(lies, over)


## What is wound up toward the camera would hang in front of his own body: it goes up by as much.
static func _clear(f: BossFight, at: Vector3) -> float:
	return maxf(at.y - f.body.pos.y, 0.0)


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
	var up: Vector2 = f.aim.rotated(CLAW_BACK) * CLAW_OUT_M
	var k: float = smoothstep(0.0, CLAW_SET_K, _tell(f))
	var at: Vector2 = f.body.pos + rest.lerp(up, k)
	var from: Vector3 = Vector3(at.x, at.y, lerpf(KronkPoses.CLAW_H_M, CLAW_UP_M, k))
	from.z += _clear(f, from) * k
	var hit: Vector2 = f.body.pos + f.aim.rotated(half) * (f.attack.range_m - 0.4)
	return from.lerp(Vector3(hit.x, hit.y, KronkPoses.CLAW_H_M), released(f))


## How the trunk goes with it (KronkCarriage.of's x, y lean and z sink, px).
static func carry(f: BossFight) -> Vector3:
	var sweeps: bool = f.attack.id == SWEEP
	var side: float = -1.0 if sweeps else 1.0
	var k: float = wound(f)
	if f.state == BossFight.State.WINDUP:
		var to: Vector2 = f.aim.rotated(side * 2.2) * WIND_PX * k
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
