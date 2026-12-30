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
const RISE_PX: float = 50.0  # n38: was 26, the stomp's rear-up did not read at 32 px/m
const DROP_PX: float = 44.0
const TWIST_PX: float = 22.0
const HURT_PX: float = 12.0
## A parried blow's stagger (KronkPress.reel): he rocks back this far and sinks this much (px).
const REEL_PX: float = 40.0
const REEL_SINK_PX: float = 24.0
## The magnet stuck in the ground after a slam: he leans after it and strains on the cable (px).
const TUG_PX: float = 22.0
const TUG_SINK_PX: float = 10.0
const HURT_TICKS: int = 9
const KNEEL_PX: float = 62.0
const KNEEL_LEAN_PX: float = 34.0
const KNEEL_TICKS: int = 14
const RISE_TICKS: int = 24
const SAG_PX: float = 96.0
const SAG_TICKS: int = 50
## The phase change's roar: he draws himself up over this many ticks.
const ROAR_TICKS: float = 110.0
## A Rivet behind the body (within this half-width and this far up the floor, m) shows through
## it: the body is drawn this much lighter.
const BEHIND_M: Vector2 = Vector2(2.8, 8.0)
const SEE_THROUGH: float = 0.25  # n38: was 0.55; KronkXray draws Rivet over him
const HURT_FLASH: int = 5
## A hit lights him cream, not warm: a warm gain on his rust read as an orange (fire) glow that
## stayed on under steady fire.
const FLASH: Color = Color(1.32, 1.3, 1.26)
## Through a lurch's crouch he leans this far (px) toward where he will land (n38: with the floor
## zones off the bound is told by his body).
const CROUCH_LEAN_PX: float = 34.0
## He saw what Rivet did (a reaction pick): the trunk snaps this far (px) at Rivet and comes back
## over NOTICE_TICKS, before the tell draws it back into the blow.
const NOTICE_PX: float = 26.0
const NOTICE_TICKS: float = 12.0
## n39 r2 (--boss-poses): a perfect parry throws the trunk back off Rivet's guard this far (a
## plain parry BossHurt.PLAIN_K of it) and the counter-strike folds it further, shuddering (px).
const RECOIL_PX: float = 40.0  # was 70 before his recoil trunk: the row leans by itself
const RECOIL_SINK_PX: float = 18.0
const BLOW_PX: float = 56.0
const BLOW_SINK_PX: float = 46.0
const BLOW_SHAKE_PX: float = 12.0


## The trunk's lean (x, y) and sink (z) for `f` now; `from_rivet` is the unit vector Rivet -> him.
static func of(f: BossFight, from_rivet: Vector2) -> Vector3:
	var out: Vector3 = _state(f) + _crouch(f) + _notice(f)
	var since: int = f.now() - f.body.hurt_tick
	if since >= 0 and since < HURT_TICKS and f.state != BossFight.State.DEFEATED:
		var k: float = 1.0 - float(since) / float(HURT_TICKS)
		out += Vector3(from_rivet.x, from_rivet.y, 0.0) * HURT_PX * k
	return out


## n39 r2: what Rivet's defence does to the trunk on top of his own reel (BossHurt): thrown back
## from the guard, then driven down and along the counter-strike. ZERO with the flag off.
static func recoil(f: BossFight, stance: BossStance) -> Vector3:
	var rk: float = BossHurt.recoil_k(f, stance)
	var ck: float = BossHurt.counter_k(f)
	if rk <= 0.0 and ck <= 0.0:
		return Vector3.ZERO
	var dir: Vector2 = BossHurt.away(f, stance)
	var shake: float = sin(float(BossHurt.counter_age(f)) * BossRecoilPose.SHUDDER_RATE) * ck
	var lean: Vector2 = dir * (RECOIL_PX * rk + BLOW_PX * ck)
	lean += dir.orthogonal() * shake * BLOW_SHAKE_PX
	return _v(lean, RECOIL_SINK_PX * rk + BLOW_SINK_PX * ck)


## A tell picked as an instant reaction (BossBrain.why): the "I saw that" snap at its start.
static func _notice(f: BossFight) -> Vector3:
	var react: bool = f.brain != null and f.brain.why == BossPicker.REACTION
	if not react or f.state != BossFight.State.WINDUP:
		return Vector3.ZERO
	var k: float = 1.0 - clampf(float(f.t) / NOTICE_TICKS, 0.0, 1.0)
	return _v(f.aim * NOTICE_PX * k, -NOTICE_PX * 0.4 * k)


## The lurch's crouch (KronkStride): his weight goes toward the landing spot.
static func _crouch(f: BossFight) -> Vector3:
	var m: KronkMoves = f.moves as KronkMoves
	if m == null or m.stride.lurch != KronkStride.Lurch.CROUCH:
		return Vector3.ZERO
	var k: float = float(m.stride.beat) / float(maxi(m.stride.crouch_for(m.tuning), 1))
	var to: Vector2 = (m.stride.land_at - f.body.pos).normalized()
	return _v(to * CROUCH_LEAN_PX * clampf(k, 0.0, 1.0), 0.0)


static func _state(f: BossFight) -> Vector3:
	var face: Vector2 = f.body.facing
	match f.state:
		BossFight.State.DOWN:
			var k: float = kneel(f.t, f.down_ticks)
			return _v(face * KNEEL_LEAN_PX * k, KNEEL_PX * k)
		BossFight.State.DEFEATED:
			var k: float = smoothstep(0.0, 1.0, float(f.t) / float(SAG_TICKS))
			return _v(face * KNEEL_LEAN_PX * 1.6 * k, SAG_PX * k)
		BossFight.State.TRANSITION:  # the storm rises: he draws himself up and shakes
			var up: float = sin(clampf(float(f.t) / ROAR_TICKS, 0.0, 1.0) * PI)
			return Vector3(sin(float(f.t) * 1.9) * 4.0 * up, 0.0, -RISE_PX * 1.3 * up)
	var a: BossAttack = f.attack
	if a == null or f.state == BossFight.State.IDLE:
		return Vector3.ZERO
	var m: KronkMoves = f.moves as KronkMoves
	if m != null and m.magnet.stuck and f.brain != null:  # he tugs at the magnet in the ground
		var to: Vector2 = (f.origin - f.body.pos).normalized()
		var strain: float = 0.6 + 0.4 * sin(float(f.t) * 0.9)
		return _v(to * TUG_PX * strain, TUG_SINK_PX * strain)
	if f.state == BossFight.State.RECOVER and f.t < 0:  # parried: he reels back off his blow
		var shake: float = sin(float(f.t) * 1.7) * 9.0
		return _v(-f.aim * REEL_PX + f.aim.orthogonal() * shake, REEL_SINK_PX)
	if KronkWind.swings(f):
		return KronkWind.carry(f)
	if f.state == BossFight.State.RECOVER and KronkWind.on():
		return KronkWind.hang(f)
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


## 0..1: Rivet at `rivet` stands behind the drawn body (farther up the floor, inside its width
## and height), so the giant is drawn see-through and the player never loses him.
static func hides(f: BossFight, rivet: Vector2) -> float:
	var d: Vector2 = rivet - f.body.pos
	var side: float = 1.0 - smoothstep(BEHIND_M.x * 0.6, BEHIND_M.x, absf(d.x))
	var far: float = 1.0 - smoothstep(BEHIND_M.y * 0.8, BEHIND_M.y, -d.y)
	return side * smoothstep(0.2, 1.2, -d.y) * far


## The body's shade: darker on his knees and beaten, a flash on a hit, `see` (hides) of
## SEE_THROUGH lighter.
static func shade(f: BossFight, see: float) -> Color:
	var c: Color = Color.WHITE
	if f.state == BossFight.State.DEFEATED:
		c = c.darkened(0.45)
	elif f.state == BossFight.State.DOWN:
		c = c.darkened(0.2)
	if f.now() - f.body.hurt_tick < HURT_FLASH:
		c = FLASH
	c.a = 1.0 - SEE_THROUGH * see
	return c
