class_name PerfectStreet
extends RefCounted
## n39 rivet (`--rivet-feel`): the street's perfect parry pays. Until tonight only a boss paid
## for one (BossDefence). PlayerGuard and DuelParry call here for every round or blow the guard
## turned; when Perfect says the guard was fresh, the attacker is opened: with --stance his
## stance breaks outright (the finisher is on), without it he is held for
## perfect.json street_stagger_ticks, his swing, tell and burst ended: one free heavy strike.
## A boss, a boss's add and anybody farther than street_reach_m pay nothing here. One raise
## pays once (PerfectTiming), so holding, mashing and tapping the guard earn nothing.


## The guard turned a round or a blow of `attacker_id` (not through the timed parry, which
## DuelParry reports itself). Counts the contact with the flag on or off; pays under the flag.
static func turned(arena: CombatArena, t: PerfectTiming, attacker_id: int) -> void:
	if t.land():
		@warning_ignore("return_value_discarded")
		pay(arena, t, attacker_id)


## True: this turned contact was perfect and opened its attacker (the caller owes him no more).
static func pay(arena: CombatArena, t: PerfectTiming, attacker_id: int) -> bool:
	if not RivetBeats.strikes() or not Perfect.parry(t.asked()):
		return false
	var foe: Fighter = _foe(arena, attacker_id)
	if foe == null or foe.pos.distance_to(arena.rivet.pos) > Perfect.row().street_reach_m:
		return false
	t.foe_id = foe.id
	t.paid += 1
	var row: StanceTable.Foe = StanceBreak.row_of(foe) if DuelParry.on(arena) else null
	if row == null or not StanceBreak.take(arena, foe, row.size):
		StanceBreak.hold(arena, foe, Perfect.row().street_stagger_ticks)
	return true


## A boss stands in this arena (--rivet-feel): the souls' answering STRIKE stays out of a duel;
## its refund and its ring still pay. Filmed under --n39=on (Kronk, t426-447): the answer to a
## perfect parry was Tonnage's whole body stamped on an add beside Rivet, over him and over the
## boss for the 22 ticks the parry had opened, the reel and the counter unseen. The street keeps
## the strike: there it IS the picture.
static func duelling(arena: CombatArena) -> bool:
	if not RivetBeats.strikes():
		return false
	for h: Fighter in arena.hostiles:
		if h.kind == Fighter.Kind.BOSS and h.alive():
			return true
	return false


## A living street enemy (no boss, no body a boss's script owns).
static func _foe(arena: CombatArena, id: int) -> Fighter:
	for h: Fighter in arena.hostiles:
		if h.id == id:
			return h if h.alive() and h.kind == Fighter.Kind.GUARD and not h.brain_owned else null
	return null
