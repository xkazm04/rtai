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
	if d == null or not ClashKind.act_boss(foe):  # not his add: the window is the boss's
		return false
	var booked: Variant = _own(arena, &"opened")
	if booked != null:
		var is_open: bool = booked
		return d.riposte or is_open
	return d.riposte or (d.own != null and (d.own.won or d.own.reeling()))


## The tick Rivet's counter landed by the duel's own book: his first hit in the window a perfect
## answer opened. NEVER when none has, or when the duel keeps no such book (books_counter).
static func counter_at(arena: CombatArena) -> int:
	var booked: Variant = _own(arena, &"counter_at")
	if booked == null:
		return NEVER
	var tick: int = booked
	return tick


## True when the duel books the counter itself: the layer then answers on that tick (the tick the
## boss's recoil pose starts from), not on its own reading of the first hit.
static func books_counter(arena: CombatArena) -> bool:
	return _own(arena, &"counter_at") != null


## A field of the boss's own defence read by NAME. Round 2 of the unify lane books the two
## states this layer answers there (BossDefenceOwn.opened: a perfect answer holds him open right
## now; counter_at: the tick of Rivet's counter) and the boss lanes draw his recoil from them.
## This file has to parse on either side of the night's merge: null = no such book yet, and the
## layer falls back to its own reading (won / reeling; the first spray on the opened boss).
static func _own(arena: CombatArena, field: StringName) -> Variant:
	var d: BossDefence = defence(arena)
	return d.own.get(field) if d != null and d.own != null else null
