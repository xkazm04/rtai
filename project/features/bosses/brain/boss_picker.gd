class_name BossPicker
extends RefCounted
## The attack pick under --boss-brain. Three pools, first one that holds a row wins: a chain (a
## row the attack that just recovered lists in `follows`, inside its within_s: no gap), an opening
## (a row that `punishes` what Rivet just did: no gap), then, once the gap is over, every row of
## the phase. Each pool keeps today's rules (the distance band, the cooldown) and rolls by
## weight x (1 + sum of answers k x that habit's level), from the boss's named RNG stream.

const CHAIN: StringName = &"chain"
const OPENING: StringName = &"opening"
const NONE: StringName = &"none"
## An instant reaction (BossReactions): Rivet's hands this tick, answered now, no gap.
const REACTION: StringName = &"reaction"


## The row to start now, or null. Says why on fight.brain.why (CHAIN, OPENING, a habit id, NONE).
static func pick(
	fight: BossFight, read: BossRead, habits: BossHabits, rng: RandomNumberGenerator
) -> BossAttack:
	var brain: BossBrain = fight.brain
	var react: BossAttack = brain.reactions.take(fight, read) if brain != null else null
	if react != null:
		brain.why = REACTION
		return react
	var why: StringName = CHAIN
	var pool: Array[BossAttack] = _chain(fight, read.dist)
	if pool.is_empty() and read.opening != &"":
		why = OPENING
		for a: BossAttack in _ready(fight, read.dist):
			if read.opening in a.punishes:
				pool.append(a)
	if pool.is_empty():
		why = NONE
		if fight.t >= gap(fight):
			pool = _ready(fight, read.dist)
	var a: BossAttack = _roll(pool, habits, rng, fight.moves, BossMind.of(fight))
	if a != null and brain != null:
		brain.why = credit(a, habits) if why == NONE else why
	return a


## The gap between attacks: the boss row's brain.gap_s, else the phase's.
static func gap(fight: BossFight) -> int:
	var own: float = BossAttack.opt(fight.spec.brain, "gap_s", -1.0)
	return BossAttack.ticks(own) if own >= 0.0 else fight.spec.phases[fight.phase].gap


static func weight(a: BossAttack, habits: BossHabits) -> float:
	var k: float = 1.0
	for id: StringName in a.answers:
		k += a.answers[id] * habits.level(id)
	return maxf(a.weight * k, 0.0)


## The habit that did most to raise `a`'s weight, or NONE.
static func credit(a: BossAttack, habits: BossHabits) -> StringName:
	var best: StringName = NONE
	var most: float = 0.0
	for id: StringName in a.answers:
		var gain: float = a.answers[id] * habits.level(id)
		if gain > most and habits.level(id) >= habits.table.level_floor:
			best = id
			most = gain
	return best


## The phase's rows whose band holds Rivet and whose cooldown is over.
static func _ready(fight: BossFight, dist: float) -> Array[BossAttack]:
	var out: Array[BossAttack] = []
	for id: StringName in fight.spec.phases[fight.phase].attacks:
		var a: BossAttack = fight.spec.attacks.get(id)
		if (
			a != null
			and BossTrackCheck.fits(fight, a, dist)
			and fight.now() >= fight.ready_at.get(id, 0)
		):
			out.append(a)
	return out


## The rows the attack that just recovered chains into, still inside their within_s.
static func _chain(fight: BossFight, dist: float) -> Array[BossAttack]:
	var out: Array[BossAttack] = []
	var from: BossAttack = fight.spec.attacks.get(fight.brain.chain_from) if fight.brain else null
	if from == null:
		return out
	for a: BossAttack in _ready(fight, dist):
		if from.follows.has(a.id) and fight.t <= maxi(from.follows[a.id], 1):
			out.append(a)
	return out


## `moves` (may be null) scales each row by its pick_k (1 for every boss but one that learns).
static func _roll(
	pool: Array[BossAttack],
	habits: BossHabits,
	rng: RandomNumberGenerator,
	moves: BossMoves = null,
	mind: BossMind = null
) -> BossAttack:
	var total: float = 0.0
	for a: BossAttack in pool:
		total += weight(a, habits) * _own_k(a, moves, mind)
	if total <= 0.0:
		return null
	var roll: float = rng.randf() * total
	for a: BossAttack in pool:
		roll -= weight(a, habits) * _own_k(a, moves, mind)
		if roll <= 0.0:
			return a
	return pool.back()


## The boss script's own factor on a row and, under n43, the record's: what works on this Rivet.
static func _own_k(a: BossAttack, moves: BossMoves, mind: BossMind) -> float:
	var k: float = moves.pick_k(a.id) if moves != null else 1.0
	return k * mind.sees.row_k(a) if mind != null else k
