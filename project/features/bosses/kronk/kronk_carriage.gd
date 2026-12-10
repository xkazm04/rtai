class_name KronkCarriage
extends RefCounted
## How Kronk carries his trunk through the fight (render only; KronkTrunk draws it): each blow
## is told on the body, not only by the boom. He rears back through a slam's tell and throws
## his weight after the magnet; he rises for the stomp and drops; he draws the claw's side back
## and leans into the jab; he twists into the sweep. A hit rocks him away from Rivet, a broken
## stance drops him onto his knees, and beaten he sags. From the fight's own state and tick
## counters: x, y = the trunk's lean (px), z = how far it sinks onto the legs (px, + = down).

const REAR_PX: float = 20.0
const THROW_PX: float = 30.0
const RISE_PX: float = 26.0
const DROP_PX: float = 34.0
const TWIST_PX: float = 22.0
const HURT_PX: float = 12.0
const HURT_TICKS: int = 9
const KNEEL_PX: float = 62.0
const KNEEL_LEAN_PX: float = 34.0
const KNEEL_TICKS: int = 14
const RISE_TICKS: int = 24
const SAG_PX: float = 96.0
const SAG_TICKS: int = 50


## The trunk's lean (x, y) and sink (z) for `f` now; `from_rivet` is the unit vector Rivet -> him.
static func of(f: BossFight, from_rivet: Vector2) -> Vector3:
	var out: Vector3 = _state(f)
	var since: int = f.now() - f.body.hurt_tick
	if since >= 0 and since < HURT_TICKS and f.state != BossFight.State.DEFEATED:
		var k: float = 1.0 - float(since) / float(HURT_TICKS)
		out += Vector3(from_rivet.x, from_rivet.y, 0.0) * HURT_PX * k
	return out


static func _state(f: BossFight) -> Vector3:
	var face: Vector2 = f.body.facing
	match f.state:
		BossFight.State.DOWN:
			var k: float = kneel(f.t, f.down_ticks)
			return _v(face * KNEEL_LEAN_PX * k, KNEEL_PX * k)
		BossFight.State.DEFEATED:
			var k: float = smoothstep(0.0, 1.0, float(f.t) / float(SAG_TICKS))
			return _v(face * KNEEL_LEAN_PX * 1.6 * k, SAG_PX * k)
	var a: BossAttack = f.attack
	if a == null or f.state in [BossFight.State.IDLE, BossFight.State.TRANSITION]:
		return Vector3.ZERO
	var tell: float = clampf(float(f.t) / float(maxi(a.windup, 1)), 0.0, 1.0)
	var back: float = 1.0 - clampf(float(f.t) / float(maxi(a.recovery, 1)) * 2.5, 0.0, 1.0)
	if a.shape == BossAttack.Shape.CIRCLE and f.origin.distance_to(f.body.pos) < 0.5:
		return _beat(f.state, _v(Vector2.ZERO, -RISE_PX * tell), _v(Vector2.ZERO, DROP_PX), back)
	if a.shape == BossAttack.Shape.CONE and a.melee and a.tier != &"quick":
		var side: Vector2 = f.aim.orthogonal() * TWIST_PX
		return _beat(f.state, _v(-side * tell, 0.0), _v(side, 0.0), back)
	return _beat(f.state, _v(-f.aim * REAR_PX * tell, 0.0), _v(f.aim * THROW_PX, 0.0), back)


## How far down a stance break has him (0..1) `t` ticks into a break of `ticks`: down fast,
## held, up over the last RISE_TICKS.
static func kneel(t: int, ticks: int) -> float:
	var down: float = smoothstep(0.0, 1.0, float(t) / float(KNEEL_TICKS))
	var up: float = smoothstep(0.0, 1.0, float(ticks - t) / float(RISE_TICKS))
	return minf(down, up)


## The tell's pose through the wind-up, the blow's through the active window, easing out of it
## over the first part of the recovery (`back` 1 -> 0).
static func _beat(s: BossFight.State, tell: Vector3, blow: Vector3, back: float) -> Vector3:
	if s == BossFight.State.WINDUP:
		return tell
	return blow if s == BossFight.State.ACTIVE else blow * back


static func _v(lean: Vector2, sink: float) -> Vector3:
	return Vector3(lean.x, lean.y, sink)
