class_name PerfectRead
extends RefCounted
## n39 impact: the ONE place this layer asks "was that answer perfectly timed?". Everything it
## gives a perfect parry or roll (the held frame, the flare, the drip, the answering hit) hangs
## off at(): re-point that one function to change the definition (round 2: the rivet lane's
## single source, which also opens a perfect window in the street). Read only.

const NEVER: int = -1000000


## The tick of the last perfectly timed parry or roll that paid; NEVER when there is none.
## Today: the boss defence's shared opening (BossDefence.earned), or under --duel-stack the
## boss's own answer (BossDefenceOwn.perfect_at; a roll is dated when the blow has missed).
static func at(arena: CombatArena) -> int:
	var d: BossDefence = defence(arena)
	if d == null:
		return NEVER
	return maxi(d.earned, d.own.perfect_at if d.own != null else NEVER)


## The boss defence the duel asks before a contact (Duel.brace is its absorb), or null.
static func defence(arena: CombatArena) -> BossDefence:
	var duel: Duel = arena.duel
	if duel == null or not duel.brace.is_valid():
		return null
	return duel.brace.get_object() as BossDefence


## The boss answers a perfect parry or roll himself (--duel-stack): there is no shared
## knock-down and no finisher after it, his own reel is held open instead.
static func own_answer(arena: CombatArena) -> bool:
	return BossDefenceOwn.answers(defence(arena))


## The window a perfect answer earned on `foe` is still open: the shared opening, his own reel
## held open (the stack), or his stance lying broken.
static func open(arena: CombatArena, foe: Fighter) -> bool:
	var d: BossDefence = defence(arena)
	var book: StanceBook = arena.duel.stance if arena.duel != null else null
	if book != null and book.broken(foe.id):
		return true
	if d == null or foe.kind != Fighter.Kind.BOSS:
		return false
	return d.riposte or (d.own != null and (d.own.won or d.own.reeling()))
