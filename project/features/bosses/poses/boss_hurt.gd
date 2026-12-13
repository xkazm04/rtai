class_name BossHurt
extends RefCounted
## n39 bossart (render only): when Rivet's defence pays, the boss must LOOK it. This reads the
## fight state the duel already keeps and says how hard the body should reel right now; each
## boss's own view draws it (a pose cell, a lean, a sagging rig). It never writes to the fight.
## Three reads, weakest to strongest, the same lengths on all five bosses:
## - a timed parry turned his blow (BossStance.parry_tick): he looks parried for PARRY_TICKS;
## - that parry, or a roll, was PERFECT (perfect_age): the recoil, thrown back from the guard;
## - the counter-strike landed (counter_age): the first hit on him while the opening a perfect
##   answer or a broken stance bought is still open. The heaviest: folded round the hit.
## And the opposite read, when it is HIS defence that paid: guarding (a hit glanced off).

## A parry shows on the body this long (0.6 s: longer than the flash, shorter than the free
## beat it buys), whether it was perfect or not: one length for all five bosses.
const PARRY_TICKS: int = 36
## The counter-strike shows this long (0.7 s).
const COUNTER_TICKS: int = 42
## How long after a perfect answer a hit still counts as its counter-strike (his longest reel
## with the perfect hold is under this).
const OPEN_TICKS: int = 90
## He stays covered up this long after a hit glanced off his brace, or after it came up.
const GUARD_TICKS: int = 14
## How much of a perfect parry's recoil a plain timed parry gets.
const PLAIN_K: float = 0.45
const NEVER: int = -1000000

## One mark per fight a view has asked about (render only; dead fights are swept).
static var _marks: Dictionary[int, BossHurtMark] = {}


## Ticks since Rivet's last timed parry of this boss, or -1 when there is none to show.
static func parry_age(f: BossFight, stance: BossStance) -> int:
	if f == null or not BossPoseFlag.on():
		return -1
	stance = stance if stance != null else mark(f).stance
	if stance == null:
		return -1
	var age: int = f.now() - stance.parry_tick
	return age if age >= 0 and age < PARRY_TICKS else -1


## He was just parried: his blow was turned and he is open.
static func parried(f: BossFight, stance: BossStance) -> bool:
	return parry_age(f, stance) >= 0


## 1 at the parry easing to 0 as it wears off (a recoil: fast out, slow back); 0 = none.
static func parry_k(f: BossFight, stance: BossStance) -> float:
	return _ease(parry_age(f, stance), PARRY_TICKS)


## Ticks since the last PERFECT parry or roll that paid, or -1. The one place this lane asks
## "was it perfect": the answer is the duel's own (BossDuelState.perfect_age), so the single
## definition of perfect reaches every boss body through this line.
static func perfect_age(f: BossFight) -> int:
	if f == null or not BossPoseFlag.on():
		return -1
	var age: int = BossDuelState.perfect_age(f)
	return age if age >= 0 and age < PARRY_TICKS else -1


## Ticks since the perfect answer while it still holds him open (unify's BossDuelState.opened:
## his own reel with the window still open, or the shared riposte), else -1. Keyed on the duel's
## own state, so a longer reel shows for as long as it lasts (round 4).
static func opened_age(f: BossFight) -> int:
	if f == null or not BossPoseFlag.on() or not BossDuelState.opened(f):
		return -1
	return maxi(BossDuelState.perfect_age(f), 0)


## Ticks since a timed parry turned his blow, perfect or not (the duel's own read,
## BossDuelState.parried_age; with no duel layer the stance's), or -1 (round 4).
static func turned_age(f: BossFight) -> int:
	if f == null or not BossPoseFlag.on():
		return -1
	var age: int = BossDuelState.parried_age(f)
	return age if age >= 0 else parry_age(f, null)


## How hard the body is thrown back from Rivet's guard now, 0..1: a perfect answer 1 at its
## tick, a plain timed parry PLAIN_K, both easing home over PARRY_TICKS.
static func recoil_k(f: BossFight, stance: BossStance) -> float:
	return maxf(_ease(perfect_age(f), PARRY_TICKS), PLAIN_K * parry_k(f, stance))


## Ticks since the counter-strike landed on him, or -1. Views call this every frame: the mark
## it keeps sees the hit on the frame it lands (the finisher lifts him out of DOWN at once).
static func counter_age(f: BossFight) -> int:
	if f == null or not BossPoseFlag.on():
		return -1
	var age: int = f.now() - mark(f).watch(f)
	return age if age >= 0 and age < COUNTER_TICKS else -1


## 1 on the tick the counter-strike lands, easing to 0; 0 = none.
static func counter_k(f: BossFight) -> float:
	return _ease(counter_age(f), COUNTER_TICKS)


## The tick the opening he is in began (a broken stance, or a perfect answer not yet followed
## by his next tell), or NEVER while he is not open.
static func opening(f: BossFight) -> int:
	if f.state == BossFight.State.DOWN:
		return f.now() - f.t
	var open: bool = (
		f.state in [BossFight.State.RECOVER, BossFight.State.IDLE, BossFight.State.CHECK]
	)
	var age: int = BossDuelState.perfect_age(f)
	return f.now() - age if open and age >= 0 and age <= OPEN_TICKS else NEVER


## A hit has just glanced off his brace (the duel stack's poise), or it has just come up: he
## covers up, and the player sees why the hit did not count. Between his blows and through a
## blow's recovery (braced, that recovery is no opening, and its spent pose would lie); never
## through a tell or a live blow: those poses are the fight's information. Traced against the
## pressing bot on Torque: the brace is up in all four states, a glance every 3-9 ticks.
static func guarding(f: BossFight) -> bool:
	if f == null or f.brain == null or not BossPoseFlag.on():
		return false
	if f.state != BossFight.State.IDLE and f.state != BossFight.State.RECOVER:
		return false
	var d: BossDefence = f.brain.defence
	return d != null and d.braced and f.now() - maxi(d.glanced, d.raised) < GUARD_TICKS


## Which way he is thrown (unit, the sim's axes): along the counter-strike while it shows, else
## away from the guard that turned his blow; ZERO when neither is known.
static func away(f: BossFight, stance: BossStance) -> Vector2:
	if counter_age(f) >= 0 and f.body.hurt_dir != Vector2.ZERO:
		return f.body.hurt_dir.normalized()
	stance = stance if stance != null else mark(f).stance
	if stance == null or stance.parry_at == Vector2.ZERO:
		return Vector2.ZERO
	return stance.parry_at.direction_to(f.body.pos)


## A body view hands over its stance once, so a drawer that only has the fight (a pose card
## placed by the footing, a sheet's cell picker) can pass null and still be answered.
static func note(f: BossFight, stance: BossStance) -> void:
	if f != null and stance != null:
		mark(f).stance = stance


static func mark(f: BossFight) -> BossHurtMark:
	var id: int = f.get_instance_id()
	if not _marks.has(id):
		if _marks.size() >= 8:
			for key: int in _marks.keys():
				if not is_instance_id_valid(key):
					@warning_ignore("return_value_discarded")
					_marks.erase(key)
		_marks[id] = BossHurtMark.new()
	return _marks[id]


static func _ease(age: int, over: int) -> float:
	if age < 0:
		return 0.0
	var k: float = 1.0 - float(age) / float(over)
	return k * k
