class_name KingBeats
extends RefCounted
## King's phase beats (render only, posed on the fight's own ticks, no RNG): the throne-car
## stalls into the court with smoke from the hood; at the court's end King steps down off the
## car's right side (the step starts STEP_FROM_K into the transition) and the car stays where it
## stalled, steaming, for the rest of the fight; on the defeat his crown falls off and rolls.

const STEP_FROM_K: float = 0.45
## n37, the duel: he sits through the stall and jumps late: the leap takes 0.7 s, not 1.4.
const STEP_FROM_DUEL: float = 0.72
const PUFFS: int = 7
const SMOKE: Color = Color("#EFE6D2")
const CROWN_FALL_S: float = 0.8
const CROWN_ROLL_M: float = 1.4
## n37: the hood's smoke when the car's stance breaks, and at the end of its health in phase 1.
const STALL_SMOKE: float = 0.9
const WORN_SMOKE: float = 0.55
const STEP_HOP_M: float = 2.4  # drawn height (his card stands ~7 m tall on the lift scale)
## The share of phase 1's health gone at which each running-board rider is shaken off the car.
const RIDER_OFF: Dictionary[int, float] = {2: 0.35, 3: 0.7}


## Where King's body is drawn (cast px): the throne on the car, the step-down, then on foot.
static func king_px(f: BossFight, windup_px: Vector2) -> Vector2:
	var b: Fighter = f.body
	var at: Vector2 = Ink.px(b.pos) + windup_px
	if f.phase >= foot(f):
		return at + Ink.px(BossThrow.feet_m(f, null))  # n43: thrown, he goes with his feet
	var dir: Vector2 = car_dir(f)
	var throne: Vector2 = at + dir * KingRigs.THRONE_M * Ink.PX_PER_M
	var s: float = step_k(f)
	return throne.lerp(Ink.px(b.pos + KingMoves.step_down(dir)), s) if s > 0.0 else throne


## Where his feet are drawn on foot, in metres: a throw carries them off the sim's place (n43).
static func stands_m(f: BossFight) -> Vector2:
	return f.body.pos + (BossThrow.feet_m(f, null) if f.phase >= foot(f) else Vector2.ZERO)


## The car's heading: the body's while it drives, the stall's once it stops (the court); n39
## r4: slewed broadside through the swat (KingCarLean.slew, render only).
static func car_dir(f: BossFight) -> Vector2:
	var km: KingMoves = f.moves as KingMoves
	if f.phase >= 1 and km != null and km.stall_facing != Vector2.INF:
		return KingCarLean.slew(f, km.stall_facing)
	return KingCarLean.slew(f, km.drive.heading if km != null and km.drive.on() else f.body.facing)


## The phase King is on foot from: 2, or the court under --boss-brain (KingMoves.foot_phase).
static func foot(f: BossFight) -> int:
	var km: KingMoves = f.moves as KingMoves
	return km.foot_phase if km != null else 2


## King is still on the throne-car (rolling or stalled).
static func riding(f: BossFight) -> bool:
	return f.phase < foot(f)


## The way the drawn body points: the car's heading while he rides it, then his own facing.
static func heading(f: BossFight) -> Vector2:
	return car_dir(f) if riding(f) else f.body.facing


## 0..1 through the step-down (court -> on foot); 0 outside it.
static func step_k(f: BossFight) -> float:
	var to: int = foot(f)
	if f.phase != to - 1 or f.state != BossFight.State.TRANSITION or f.spec.phases.size() <= to:
		return 0.0
	var k: float = float(f.t) / float(maxi(f.spec.phases[to].transition, 1))
	var km: KingMoves = f.moves as KingMoves
	var from: float = STEP_FROM_DUEL if km != null and km.duel != null else STEP_FROM_K
	return smoothstep(from, 1.0, k)


## How hard the car smokes: building through the stall, steady in the court, low as a wreck.
static func smoke_amount(f: BossFight) -> float:
	if f.phase == 0 and f.state == BossFight.State.TRANSITION:
		return clampf(float(f.t) / float(maxi(f.spec.phases[1].transition, 1)) * 1.5, 0.0, 1.0)
	if f.phase == 0:  # n37: the car shows what Rivet has done to it, and a broken stance stalls it
		if f.state == BossFight.State.DOWN:
			return STALL_SMOKE
		var w: float = worn(f)
		return WORN_SMOKE * w * w if (f.moves as KingMoves).duel != null else 0.0
	return 0.7 if f.phase < foot(f) else 0.4


## n37: how far phase 1's health is gone (0 whole .. 1 the stall), armed or not.
static func worn(f: BossFight) -> float:
	var next: float = f.spec.phases[1].hp_below if f.spec.phases.size() > 1 else 0.0
	return 1.0 - clampf((f.hp_frac() - next) / maxf(1.0 - next, 0.01), 0.0, 1.0)


## n37: rider `i` (KingRigs.RIDERS) is still on the car. In the duel the two on the running
## boards are shaken off as the car is worn down (RIDER_OFF: the entourage Rivet strips from
## him); the two who push stay to the stall.
static func rider_on(f: BossFight, i: int) -> bool:
	if f.phase != 0:
		return false
	var off: float = RIDER_OFF.get(i, 2.0)
	return (f.moves as KingMoves).duel == null or worn(f) < off


## The riders the car still carries.
static func riders(f: BossFight) -> int:
	var n: int = 0
	for i: int in KingRigs.RIDERS.size():
		n += int(rider_on(f, i))
	return n


## n37: where the King's rig stands over its ground point `at_global` while he rides: on the
## roof, and through the step-down a leap off it (an arc STEP_HOP_M high over the falling line).
static func step_lift(f: BossFight, at_global: Vector2) -> Vector2:
	var s: float = step_k(f)
	var roof: Vector2 = KingCarWalls.roof_lift(at_global) * (1.0 - s)
	return roof + ViewMode.shared().lift_px(STEP_HOP_M * 4.0 * s * (1.0 - s))


## Smoke puffs rising off `at` (cast px), drifting along `drift`; `now` the sim tick.
static func smoke(ci: CanvasItem, at: Vector2, drift: Vector2, now: int, amount: float) -> void:
	if amount <= 0.0:
		return
	var discs: KingDiscs = KingDiscs.new()
	for i: int in PUFFS:
		var life: float = fposmod(float(now) * 0.012 + float(i) / float(PUFFS), 1.0)
		var side: float = (fposmod(float(i) * 0.618034, 1.0) - 0.5) * 18.0
		var c: Vector2 = at + drift * life * 46.0 + drift.orthogonal() * side * (0.4 + life)
		var r: float = (5.0 + 13.0 * life) * (0.6 + 0.4 * amount)
		var a: float = (1.0 - life) * amount
		discs.add(c, r + 1.5, Color(Ink.INK, a * 0.8))
		discs.add(c, r, Color(SMOKE, a))
	discs.draw(ci)


## The crown's fall on the defeat: offset (px) and spin from the head over CROWN_FALL_S.
static func crown_fall(f: BossFight, defeated_at: int) -> Vector3:
	var s: float = clampf(float(f.now() - defeated_at) * SimClock.TICK_DT / CROWN_FALL_S, 0.0, 1.0)
	var ease_out: float = 1.0 - (1.0 - s) * (1.0 - s)
	var off: Vector2 = f.body.facing.orthogonal() * CROWN_ROLL_M * Ink.PX_PER_M * ease_out
	return Vector3(off.x, off.y, ease_out * TAU * 1.5)
