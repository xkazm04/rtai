class_name BossRecoilPose
extends RefCounted
## n39 bossart round 2 (render only): what a boss's BODY does with BossHurt's reads, so the
## answer to a perfect parry is in him and not only round him (the impact lane's flare, ring and
## sparks sit at the contact). One motion on all five, scaled by his size, full on the very
## tick it happens (that tick is the frame the impact layer holds for 150 ms):
## - a parry throws him back off Rivet's guard: the drawn body slides back (shove_m) and an
##   upright card shears over its planted feet (bend), a plain parry PLAIN_K as far as a perfect;
## - the counter-strike folds him: a longer slide along the blow, a harder shear that shudders
##   as it settles, and a squash (he is driven down into his knees and springs back).
## Each view adds its own pose on top (a cell of its sheet, a rig's limbs).

## The slide at a perfect parry / at the counter-strike, in body radii, and the least it is (m:
## a boss of Rivet's size has a radius too small to be seen thrown by its share).
const SHOVE: float = 0.3
const BLOW_SHOVE: float = 0.42
const SHOVE_MIN_M: float = 0.5
const BLOW_SHOVE_MIN_M: float = 0.75
## The shear of an upright card (its top's travel over its height) at each.
const LEAN: float = 0.16
const BLOW_LEAN: float = 0.22
## Thrown up or down the screen a card cannot shear: it shortens (tipping away) or stretches.
const TIP: float = 0.1
## The counter-strike's squash, its shudder (shear) and the shudder's rate (rad per tick).
const BLOW_SQUASH: float = 0.16
const SHUDDER: float = 0.07
const SHUDDER_RATE: float = 1.5


## True while either read shows on him.
static func on(f: BossFight, stance: BossStance) -> bool:
	return BossHurt.recoil_k(f, stance) > 0.0 or BossHurt.counter_k(f) > 0.0


## Metres the drawn body stands off the sim's body right now (the sim's axes).
static func shove_m(f: BossFight, stance: BossStance) -> Vector2:
	var rk: float = BossHurt.recoil_k(f, stance)
	var ck: float = BossHurt.counter_k(f)
	if rk <= 0.0 and ck <= 0.0:
		return Vector2.ZERO
	var r: float = f.body.radius_m
	var back: float = maxf(SHOVE * r, SHOVE_MIN_M) * rk
	return BossHurt.away(f, stance) * maxf(back, maxf(BLOW_SHOVE * r, BLOW_SHOVE_MIN_M) * ck)


## The shear and squash of an upright card about its feet (the card's local axes, y down, before
## any flip): the top goes the way he is thrown. `gain` scales the shear: a tall card is
## smeared by a shear a small one needs to be seen at all (Krump 1, King 1.5, Torque 2).
static func bend(f: BossFight, stance: BossStance, gain: float = 1.0) -> Transform2D:
	var rk: float = BossHurt.recoil_k(f, stance)
	var ck: float = BossHurt.counter_k(f)
	if rk <= 0.0 and ck <= 0.0:
		return Transform2D.IDENTITY
	var dir: Vector2 = BossHurt.away(f, stance)
	var lean: float = dir.x * maxf(LEAN * rk, BLOW_LEAN * ck) * gain  # the stronger, never both
	var age: int = BossHurt.counter_age(f)
	if age >= 0:
		lean += SHUDDER * sin(float(age) * SHUDDER_RATE) * ck * gain
	var tall: float = 1.0 + dir.y * TIP * maxf(rk, ck) - BLOW_SQUASH * ck
	var wide: float = 1.0 + BLOW_SQUASH * 0.5 * ck
	return Transform2D(Vector2(wide, 0.0), Vector2(-lean, tall), Vector2.ZERO)


## How far a top-down rig's body is twisted by the counter-strike (rad): struck off its centre
## it turns with the blow, and shudders back.
static func twist(f: BossFight) -> float:
	var ck: float = BossHurt.counter_k(f)
	var age: int = BossHurt.counter_age(f)
	if age < 0:
		return 0.0
	var side: float = signf(f.body.facing.cross(f.body.hurt_dir))
	side = side if side != 0.0 else 1.0
	return side * 0.5 * ck + SHUDDER * 2.0 * sin(float(age) * SHUDDER_RATE) * ck
