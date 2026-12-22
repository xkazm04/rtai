class_name BossThrow
extends RefCounted
## n43 weight (render only, --weight-n43): a parry throws a heavy body, and the throw has a course.
## BossRecoilPose is full on the tick of the parry and only fades, so through his stagger he slid
## back TOWARDS Rivet. Here he is caught off balance on the contact (the frame the impact layer
## holds), his feet are carried back under him, a heel catches and what is over it goes on, he hangs
## there, and then he steps home. It lasts exactly as long as BossHurt's reads do, and a tell ends
## it at once: nothing in the fight is asked for more than its ticks.

## How far the feet go, and the least of it in metres (body radii): a perfect parry, the counter.
const SHOVE: float = 0.45
const SHOVE_MIN_M: float = 0.75
const BLOW_SHOVE: float = 0.4
const BLOW_SHOVE_MIN_M: float = 0.6
const MOST_M: float = 1.1
const LEAN: float = 0.17
const BLOW_LEAN: float = 0.2
const LEAN_MOST: float = 0.27
## The course as [share of the read's length, how much]: the feet, and what stands on them.
const FEET: Array[Vector2] = [
	Vector2(0.0, 0.2),
	Vector2(0.12, 0.72),
	Vector2(0.28, 1.0),
	Vector2(0.62, 1.0),
	Vector2(1.0, 0.0)
]
const TOP: Array[Vector2] = [
	Vector2(0.0, 1.0),
	Vector2(0.17, 0.6),
	Vector2(0.36, 1.5),
	Vector2(0.48, 1.15),
	Vector2(0.62, 1.3),
	Vector2(1.0, 0.0)
]
## Within this share of the read his feet are still going back; then the heel catches.
const CATCH: float = 0.28
## Ticks to a foot while he staggers back.
const FOOT_TICKS: int = 4
## A tell that begins while he is off his place has him back on it within this many ticks.
const TELL_TICKS: int = 5


## The value of course `keys` at `k` (0..1), eased between its keys.
static func along(keys: Array[Vector2], k: float) -> float:
	if k < 0.0 or k >= 1.0:
		return 0.0
	for i: int in range(1, keys.size()):
		if k <= keys[i].x:
			return lerpf(
				keys[i - 1].y,
				keys[i].y,
				smoothstep(0.0, 1.0, inverse_lerp(keys[i - 1].x, keys[i].x, k))
			)
	return 0.0


## Metres the drawn body stands off the sim's body right now (the sim's axes).
static func shove_m(f: BossFight, stance: BossStance) -> Vector2:
	if not WeightFlag.on():
		return BossRecoilPose.shove_m(f, stance)
	var r: float = f.body.radius_m
	var turned: Vector2 = _guard(f, stance) * maxf(SHOVE * r, SHOVE_MIN_M)
	var struck: Vector2 = _blow(f) * maxf(BLOW_SHOVE * r, BLOW_SHOVE_MIN_M)
	var out: Vector2 = turned * along(FEET, _parry(f, stance)) * _share(f)
	out += struck * along(FEET, _counter(f))
	return out.limit_length(MOST_M) * _left(f)


## The same for what goes with his feet (his legs, his shadow): nothing while the flag is off.
static func feet_m(f: BossFight, stance: BossStance) -> Vector2:
	return shove_m(f, stance) if WeightFlag.on() else Vector2.ZERO


## The shear and squash of an upright card about its feet (BossRecoilPose.bend's axes). A bust that
## stands on legs of its own (the King's) turns by that angle instead: a shear smears so tall a one.
static func bend(f: BossFight, stance: BossStance, gain: float = 1.0) -> Transform2D:
	if not WeightFlag.on():
		return BossRecoilPose.bend(f, stance, gain)
	var rk: float = along(TOP, _parry(f, stance)) * _share(f) * _left(f)
	var ck: float = along(TOP, _counter(f)) * _left(f)
	if rk <= 0.0 and ck <= 0.0:
		return Transform2D.IDENTITY
	var over: Vector2 = _guard(f, stance) * LEAN * rk + _blow(f) * BLOW_LEAN * ck
	var fold: float = BossRecoilPose.BLOW_SQUASH * BossHurt.counter_k(f) * _left(f)
	var lean: float = clampf(over.x, -LEAN_MOST, LEAN_MOST) * gain
	var tall: float = 1.0 + clampf(over.y, -LEAN_MOST, LEAN_MOST) * 0.6 - fold
	return Transform2D(Vector2(1.0 + fold * 0.5, 0.0), Vector2(-lean, tall), Vector2.ZERO)


## The foot he staggers back on (0, 1, 0, ..), or -1: his feet stand, or nothing throws him.
static func foot(f: BossFight, stance: BossStance) -> int:
	if not WeightFlag.on():
		return -1
	var c: float = _counter(f)
	var k: float = c if c >= 0.0 else _parry(f, stance)
	if k < 0.0 or k >= CATCH:
		return -1
	var over: int = BossHurt.COUNTER_TICKS if c >= 0.0 else BossHurt.PARRY_TICKS
	return (roundi(k * over) / FOOT_TICKS) % 2


## Is this the tick a heel catches?
static func catches(f: BossFight, stance: BossStance) -> bool:
	if not WeightFlag.on():
		return false
	var c: int = BossHurt.counter_age(f)
	if c >= 0:
		return c == ceili(CATCH * BossHurt.COUNTER_TICKS)
	return BossHurt.parry_age(f, stance) == ceili(CATCH * BossHurt.PARRY_TICKS)


## How far each read has run (0..1), or -1.
static func _parry(f: BossFight, stance: BossStance) -> float:
	var age: int = maxi(BossHurt.perfect_age(f), BossHurt.parry_age(f, stance))
	return float(age) / BossHurt.PARRY_TICKS if age >= 0 else -1.0


static func _counter(f: BossFight) -> float:
	var age: int = BossHurt.counter_age(f)
	return float(age) / BossHurt.COUNTER_TICKS if age >= 0 else -1.0


## A plain timed parry throws him as much less as it always has.
static func _share(f: BossFight) -> float:
	return 1.0 if BossHurt.perfect_age(f) >= 0 else BossHurt.PLAIN_K


## What a tell leaves of the throw: his wind-ups are read where he stands.
static func _left(f: BossFight) -> float:
	match f.state:
		BossFight.State.WINDUP:
			return maxf(1.0 - float(f.t) / TELL_TICKS, 0.0)
		BossFight.State.ACTIVE:
			return 0.0
	return 1.0


static func _guard(f: BossFight, stance: BossStance) -> Vector2:
	stance = stance if stance != null else BossHurt.mark(f).stance
	if stance == null or stance.parry_at == Vector2.ZERO:
		return Vector2.ZERO
	return stance.parry_at.direction_to(f.body.pos)


static func _blow(f: BossFight) -> Vector2:
	return f.body.hurt_dir.normalized()
