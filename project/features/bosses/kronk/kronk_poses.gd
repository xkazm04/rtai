class_name KronkPoses
extends RefCounted
## Where Kronk's drawn magnet and claw are this tick (KronkDraw), from the fight's own state and
## tick counters: the magnet follows each attack's tell (over the slam's ring and down on it,
## low across the sweep's fan, held out for the hurl and the pull), the claw is drawn back in a
## quick blow's tell and thrown out in its active window. Render only.

## The magnet at rest: this far ahead of his centre, this high (m); its disc's radius.
const REST_M: float = 3.9
const REST_H_M: float = 4.4
const DISC_M: float = 1.5
## The claw arm's rest reach and side angle.
const CLAW_REST_M: float = 2.8
const CLAW_SIDE: float = 0.9
const CLAW_H_M: float = 1.2
## The hunting magnet (KronkPress): how high it hangs over the ring while it follows Rivet, how
## far its cable hitches it up at the lock and over how many ticks, and its shudder (m).
const HUNT_H_M: float = 3.4
const HITCH_M: float = 3.2
const HITCH_TICKS: float = 6.0
const SHUDDER_M: float = 0.12
## The stomp hoists the magnet this far up (m) out of the way of his feet.
const STOMP_HOIST_M: float = 2.4
## The backhand's wind-up: the claw goes across his body to the far side, behind his shoulder
## (radians off the aim, toward the side it swings from) and this far out (m).
const BACKHAND_WIND: float = 2.1
const BACKHAND_M: float = 2.6


## Where the magnet hangs now: ground x, y (m) and its height (m), from the attack's tell.
static func magnet(f: BossFight) -> Vector3:
	var rest: Vector2 = f.body.pos + f.body.facing * REST_M
	var a: BossAttack = f.attack
	var s: BossFight.State = f.state
	if s == BossFight.State.DOWN or s == BossFight.State.DEFEATED:
		return Vector3(rest.x, rest.y, 0.0)
	if s == BossFight.State.TRANSITION:  # the storm rises: the magnet goes up over him
		var up: float = sin(clampf(float(f.t) / KronkCarriage.ROAR_TICKS, 0.0, 1.0) * PI)
		var over: Vector2 = rest.lerp(f.body.pos, 0.6 * up)
		return Vector3(over.x, over.y, REST_H_M + 2.2 * up)
	if a == null or s == BossFight.State.IDLE:
		return Vector3(rest.x, rest.y, REST_H_M)
	if KronkWind.swings(f):  # n45: wound up behind him, through, down
		return KronkWind.magnet(f, Vector3(rest.x, rest.y, REST_H_M))
	var k: float = clampf(float(f.t) / float(maxi(a.windup, 1)), 0.0, 1.0)
	var back: float = clampf(float(f.t) / float(maxi(a.recovery, 1)), 0.0, 1.0)
	if a.shape == BossAttack.Shape.CIRCLE and f.origin.distance_to(f.body.pos) < 0.5:
		return _stomp(rest, k, s)  # the stomp: his feet do it, the magnet goes up out of the way
	if a.shape == BossAttack.Shape.CIRCLE:  # the slam: over the ring, then down on it
		if s == BossFight.State.WINDUP and hitch_at(f) > 0:
			return _hunt(f, rest, k, hitch_at(f))
		if s == BossFight.State.WINDUP:
			var over: Vector2 = rest.lerp(f.origin, smoothstep(0.0, 0.6, k))
			return Vector3(over.x, over.y, REST_H_M + 1.2 * k)
		if s == BossFight.State.ACTIVE:
			return Vector3(f.origin.x, f.origin.y, 0.0)
		var up: Vector2 = f.origin.lerp(rest, smoothstep(0.55, 1.0, back))
		return Vector3(up.x, up.y, REST_H_M * smoothstep(0.55, 1.0, back))
	if a.shape == BossAttack.Shape.CONE and a.melee:  # the sweep: low, across the fan
		var half: float = deg_to_rad(a.arc_deg) * 0.5
		var ang: float = -half
		if s == BossFight.State.ACTIVE:
			ang = lerpf(-half, half, float(f.t) / float(maxi(a.active, 1)))
		elif s == BossFight.State.RECOVER:
			ang = half * (1.0 - back)
		var out: Vector2 = f.body.pos + f.aim.rotated(ang) * lerpf(REST_M, a.range_m - DISC_M, k)
		return Vector3(out.x, out.y, lerpf(REST_H_M, 0.5, k))
	var fwd: Vector2 = f.body.pos + f.aim * (REST_M + 1.2)  # hurl and pull: held out at Rivet
	var held: Vector3 = Vector3(fwd.x, fwd.y, REST_H_M)
	return KronkWind.at_feet(f, held) if KronkWind.on() else held


## The claw's tip on the floor (m): at rest by his side, drawn back in a quick blow's tell,
## thrown out along it in the active window.
static func claw_at(f: BossFight) -> Vector2:
	var rest: Vector2 = f.body.pos + f.body.facing.rotated(-CLAW_SIDE) * CLAW_REST_M
	var a: BossAttack = f.attack
	if a == null or a.tier != &"quick" or f.state == BossFight.State.IDLE:
		return rest
	var out: Vector2 = f.body.pos + f.aim * (a.range_m - 0.4)
	var back: bool = a.shape == BossAttack.Shape.CONE  # the backhand: wound across, swung back
	var half: float = deg_to_rad(a.arc_deg) * 0.5
	if back and f.state == BossFight.State.ACTIVE:
		var swing: float = lerpf(half, -half, float(f.t) / float(maxi(a.active, 1)))
		out = f.body.pos + f.aim.rotated(swing) * (a.range_m - 0.4)
	elif back:
		out = f.body.pos + f.aim.rotated(-half) * (a.range_m - 0.4)
	if f.state == BossFight.State.WINDUP:  # the jab draws straight back, the backhand across him
		var wind: Vector2 = f.body.pos - f.aim * 0.8
		if back:
			wind = f.body.pos + f.aim.rotated(BACKHAND_WIND) * BACKHAND_M
		return rest.lerp(wind, smoothstep(0.0, 0.8, float(f.t) / float(maxi(a.windup, 1))))
	if f.state == BossFight.State.ACTIVE:
		return out
	return out.lerp(rest, clampf(float(f.t) / float(maxi(a.recovery, 1)), 0.0, 1.0))


## The claw's tip with its height (m): KronkWind lifts it over his head for the backhand.
static func claw(f: BossFight) -> Vector3:
	var at: Vector2 = claw_at(f)
	return KronkWind.claw(f, at) if KronkWind.on() else Vector3(at.x, at.y, CLAW_H_M)


## The stomp (n38): the magnet is hoisted up over his shoulder through the tell and swings
## down to its rest as his feet come down; it never marks the ground (it did: the stomp read as the
## magnet dropped on his own feet).
static func _stomp(rest: Vector2, k: float, s: BossFight.State) -> Vector3:
	var up: float = k if s == BossFight.State.WINDUP else 1.0
	if s == BossFight.State.RECOVER:
		up = 0.0
	return Vector3(rest.x, rest.y, REST_H_M + STOMP_HOIST_M * up)


## The tell tick (f.t) a hunting ring stops following Rivet on (KronkPress), -1 = it does not
## hunt (the flag off, or press off: the magnet swings straight to its ring as before).
static func hitch_at(f: BossFight) -> int:
	var m: KronkMoves = f.moves as KronkMoves
	if f.brain == null or m == null or not m.press.tuning.on:
		return -1
	return m.press.lock_t


## The crane hunts: the magnet swings out low over the ring and hangs over it while it follows
## Rivet; on the lock it hitches up its cable (HITCH_M over HITCH_TICKS) and shudders there until
## it drops. The rise is the "move now".
static func _hunt(f: BossFight, rest: Vector2, k: float, lock: int) -> Vector3:
	var over: Vector2 = rest.lerp(f.origin, smoothstep(0.0, 0.3, k))
	var up: float = smoothstep(float(lock), float(lock + HITCH_TICKS), float(f.t))
	var shake: float = sin(float(f.t) * 2.3) * SHUDDER_M * up
	return Vector3(over.x + shake, over.y, HUNT_H_M + HITCH_M * up)


## The jammed magnet: dead on its cable, low in front of him.
static func limp(f: BossFight) -> Vector3:
	var at: Vector2 = f.body.pos + f.body.facing * (REST_M - 0.6)
	return Vector3(at.x, at.y, 0.7)


## The cocked arm's elbow: x = the side of the screen it stands out to, y = how far it is bent.
static func bend(f: BossFight) -> Vector2:
	if not KronkWind.swings(f) or f.attack.id != KronkWind.BACKHAND:
		return Vector2.ZERO
	return Vector2(signf(claw(f).x - f.body.pos.x), KronkWind.wound(f))


## How far the claw's fingers are spread: wide in a quick blow's tell, shut as it lands.
static func claw_open(f: BossFight) -> float:
	var a: BossAttack = f.attack
	if a == null or a.tier != &"quick":
		return 0.35
	if f.state == BossFight.State.WINDUP:
		return lerpf(0.35, 1.0, clampf(float(f.t) / float(maxi(a.windup, 1)) * 2.0, 0.0, 1.0))
	return 0.0 if f.state == BossFight.State.ACTIVE else 0.35
