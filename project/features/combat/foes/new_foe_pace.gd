class_name NewFoePace
extends RefCounted
## n39 foes: combined pressure that stays fair. Two of the new kinds never make their first
## attacks arrive inside gap_s of each other (each blow can be read and answered on its own; the
## close answers to a rush, rake / punch / swat, are not paced: he chose to stand there, and they
## wait the kind's reaction beat), and a
## pair of pouncers comes from two sides: one waits for its mate to stand pair_rad round Rivet
## from it (pair_wait_s at most) before it leaps of its own accord. new_foes.json pace.

## Metres from Rivet inside which another pouncer counts as a mate.
const MATE_M: float = 14.0


static func row() -> NewFoeTable.Row:
	return NewFoeTable.shipped().pace


## True when a first attack of `h` arriving at tick `lands` keeps the gap from every other new
## kind's first attack that is on its way.
static func clear(arena: CombatArena, h: Fighter, lands: int) -> bool:
	var c: SquadConductor = arena.squad_ai.pit.conductor
	if c != null:  # n43: one beat for every kind, not only these four
		return c.may_commit(arena.squad_ai.minds[h.id].agent, arena.tick, lands)
	var gap: int = row().ticks("gap_s")
	for o: Fighter in arena.hostiles:
		if o == h or not o.alive() or not NewFoes.is_kind(o.archetype):
			continue
		var b: NewFoeBrain = NewFoes.brain_for(arena, o)
		if b != null and b.lands_at >= arena.tick and absi(b.lands_at - lands) < gap:
			return false
	return true


## True when `brain` may wind up its close answer (rake, punch, swat) on a Rivet `inside` its
## close range: he has stood there for the kind's reaction beat, as with the cast's melee robots
## (the beat starts again after each of its attacks), so walking up to it is not a blow at once.
## n43: with a conductor (`arena` given) also not onto another blow's beat.
static func close_ready(
	brain: NewFoeBrain, e: EnemyAgent, tick: int, inside: bool, arena: CombatArena = null
) -> bool:
	if not inside:
		brain.close_since = -1
		return false
	if brain.close_since < 0:
		brain.close_since = tick
	if tick - brain.close_since < e.arch.reaction_ticks:
		return false
	return arena == null or answers(arena, e, tick + e.arch.alt_telegraph_ticks)


## n43: a blow he drew on himself may land then: not on another one's beat, not in the gap a
## parry earned. True with no conductor.
static func answers(arena: CombatArena, e: EnemyAgent, lands: int) -> bool:
	var c: SquadConductor = arena.squad_ai.pit.conductor
	return c == null or c.may_answer(e, lands)


## Rivet inside `reach` of a kind between its attacks: it plants and faces him (the beat a
## player reads) instead of walking off to its ring. True when it did.
static func faces(
	brain: NewFoeBrain, mind: SquadMind, h: Fighter, arena: CombatArena, reach: float
) -> bool:
	if not mind.agent.sees or h.pos.distance_to(arena.rivet.pos) > reach:
		return false
	brain.stand(mind, h, arena)
	return true


## The nearest other living pouncer near Rivet (null when `h` hunts alone).
static func mate_of(arena: CombatArena, h: Fighter) -> Fighter:
	var best: Fighter = null
	for o: Fighter in arena.hostiles:
		if o == h or not o.alive() or o.archetype != NewFoes.POUNCER:
			continue
		if o.pos.distance_to(arena.rivet.pos) > MATE_M:
			continue
		if best == null or o.pos.distance_to(h.pos) < best.pos.distance_to(h.pos):
			best = o
	return best


## Radians round Rivet from `mate` to `h` (signed: positive = `h` stands counter-clockwise).
static func apart(arena: CombatArena, h: Fighter, mate: Fighter) -> float:
	var at: Vector2 = arena.rivet.pos
	return angle_difference((mate.pos - at).angle(), (h.pos - at).angle())


## True while pouncer `h` should keep circling: it has a mate and the two stand too close round
## Rivet. Also turns its circling away from the mate, so the pair opens by itself.
static func pair_holds(brain: PouncerBrain, e: EnemyAgent, h: Fighter, arena: CombatArena) -> bool:
	var mate: Fighter = mate_of(arena, h)
	if mate == null:
		brain.pair_since = -1
		return false
	var gap: float = apart(arena, h, mate)
	if absf(gap) >= row().num("pair_rad"):
		return false
	e.strafe_sign = 1.0 if gap >= 0.0 else -1.0
	var c: SquadConductor = arena.squad_ai.pit.conductor
	if c != null and c.part_of(e) == SquadConductor.Part.LEAD:
		return false  # n43: it opens; its mate is the one that comes from another side
	if brain.pair_since < 0:
		brain.pair_since = arena.tick
	return arena.tick - brain.pair_since <= row().ticks("pair_wait_s")
