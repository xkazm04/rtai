class_name NewFoes
extends RefCounted
## n39 foes: the two new street kinds behind --new-foes (also on under the night's umbrella
## --n39; an explicit --new-foes=off wins). ArenaSquad hands each of their fighters to its own
## brain here; with the flag off nothing spawns them, so nothing here runs.

const FLAG: String = "--new-foes"
const UMBRELLA: String = "--n39"
const POUNCER: StringName = &"pouncer"
const WINCH: StringName = &"winch"
const KINDS: Array[StringName] = [POUNCER, WINCH]
const BRAIN: StringName = &"new_foe_brain"


static func on() -> bool:
	if LaunchArgs.has(FLAG):
		return LaunchArgs.on(FLAG)
	return LaunchArgs.on(UMBRELLA)


static func is_kind(id: StringName) -> bool:
	return id == POUNCER or id == WINCH


## The brain of squad member `mind` (made on first use; null for every other kind).
static func brain_of(mind: SquadMind) -> NewFoeBrain:
	if mind == null or not is_kind(mind.agent.arch.id):
		return null
	if not mind.has_meta(BRAIN):
		var brain: NewFoeBrain = (
			PouncerBrain.new() if mind.agent.arch.id == POUNCER else WinchBrain.new()
		)
		brain.row = NewFoeTable.shipped().row(mind.agent.arch.id)
		mind.set_meta(BRAIN, brain)
	return mind.get_meta(BRAIN)


## The brain of fighter `h` in `arena` as the views read it (null when it has none yet).
static func brain_for(arena: CombatArena, h: Fighter) -> NewFoeBrain:
	if arena == null or arena.squad_ai == null or not is_kind(h.archetype):
		return null
	var mind: SquadMind = arena.squad_ai.minds.get(h.id, null)
	return brain_of(mind)


## One tick of a new kind in ArenaSquad.step's place. They never fire a round.
static func step(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> Shot:
	var brain: NewFoeBrain = brain_of(mind)
	brain.resync(arena.tick, h, mind)
	brain.step(mind, h, arena, map)
	return null
