class_name NewFoes
extends RefCounted
## n39 foes: the new street kinds behind --new-foes (also on under the night's umbrella
## --n39; an explicit --new-foes=off wins). ArenaSquad hands each of their fighters to its own
## brain here; with the flag off nothing spawns them, so nothing here runs.

const FLAG: String = "--new-foes"
const UMBRELLA: String = "--n39"
const POUNCER: StringName = &"pouncer"
const WINCH: StringName = &"winch"
const LOBBER: StringName = &"lobber"
const SNAPPER: StringName = &"snapper"
const KINDS: Array[StringName] = [POUNCER, WINCH, LOBBER, SNAPPER]
const BRAIN: StringName = &"new_foe_brain"


static func on() -> bool:
	if LaunchArgs.has(FLAG):
		return LaunchArgs.on(FLAG)
	return LaunchArgs.on(UMBRELLA)


static func is_kind(id: StringName) -> bool:
	return id == POUNCER or id == WINCH or id == LOBBER or id == SNAPPER


## True for a kind that walks to the squad's slot round Rivet (--squad-tactics): the pouncer, so
## a pair comes from two sides. The winch and the lobber choose their own ground and take no
## bearing from the cops.
static func takes_slot(id: StringName) -> bool:
	return id == POUNCER


## The brain of squad member `mind` (made on first use; null for every other kind).
static func brain_of(mind: SquadMind) -> NewFoeBrain:
	if mind == null or not is_kind(mind.agent.arch.id):
		return null
	if not mind.has_meta(BRAIN):
		var brain: NewFoeBrain = _make(mind.agent.arch.id)
		brain.row = NewFoeTable.shipped().row(mind.agent.arch.id)
		mind.set_meta(BRAIN, brain)
	return mind.get_meta(BRAIN)


static func _make(id: StringName) -> NewFoeBrain:
	match id:
		POUNCER:
			return PouncerBrain.new()
		WINCH:
			return WinchBrain.new()
		SNAPPER:
			return SnapperBrain.new()
	return LobberBrain.new()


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
