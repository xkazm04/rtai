class_name BossHurt
extends RefCounted
## n39 bossart (render only): when Rivet's defence pays, the boss must LOOK it. This reads the
## fight state the duel already keeps (BossStance's last perfect parry, a daze, a broken stance)
## and says how hard the body should reel right now; each boss's own view draws it (a pose cell,
## a lean, a sagging rig). It never writes to the fight.

## A perfect parry shows on the body this long (0.6 s: longer than the flash, shorter than the
## free beat it buys).
const PARRY_TICKS: int = 36


## Ticks since Rivet's last perfect parry of this boss, or -1 when there is none to show.
static func parry_age(f: BossFight, stance: BossStance) -> int:
	if f == null or stance == null or not BossPoseFlag.on():
		return -1
	var age: int = f.now() - stance.parry_tick
	return age if age >= 0 and age < PARRY_TICKS else -1


## He was just parried: his blow was turned and he is open.
static func parried(f: BossFight, stance: BossStance) -> bool:
	return parry_age(f, stance) >= 0


## 1 at the parry easing to 0 as it wears off (a recoil: fast out, slow back); 0 = none.
static func parry_k(f: BossFight, stance: BossStance) -> float:
	var age: int = parry_age(f, stance)
	if age < 0:
		return 0.0
	var k: float = 1.0 - float(age) / float(PARRY_TICKS)
	return k * k
