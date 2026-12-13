class_name NewFoePace
extends RefCounted
## n39 foes: combined pressure that stays fair. Two of the new kinds never make their first
## attacks arrive inside gap_s of each other (each blow can be read and answered on its own; the
## close answers to a rush, rake / punch / swat, are not paced: he chose to stand there), and a
## pair of pouncers comes from two sides: one waits for its mate to stand pair_rad round Rivet
## from it (pair_wait_s at most) before it leaps of its own accord. new_foes.json pace.

## Metres from Rivet inside which another pouncer counts as a mate.
const MATE_M: float = 14.0


static func row() -> NewFoeTable.Row:
	return NewFoeTable.shipped().pace


## True when a first attack of `h` arriving at tick `lands` keeps the gap from every other new
## kind's first attack that is on its way.
static func clear(arena: CombatArena, h: Fighter, lands: int) -> bool:
	var gap: int = row().ticks("gap_s")
	for o: Fighter in arena.hostiles:
		if o == h or not o.alive() or not NewFoes.is_kind(o.archetype):
			continue
		var b: NewFoeBrain = NewFoes.brain_for(arena, o)
		if b != null and b.lands_at >= arena.tick and absi(b.lands_at - lands) < gap:
			return false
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
	if brain.pair_since < 0:
		brain.pair_since = arena.tick
	return arena.tick - brain.pair_since <= row().ticks("pair_wait_s")
