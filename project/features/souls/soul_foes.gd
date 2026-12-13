class_name SoulFoes
extends RefCounted
## n39 ghosts, round 2: where the souls meet the foes lane's three new street kinds. A soul
## that holds one of them (a shove's stagger, a short circuit) ends its attack on that tick: a
## pouncer drops out of its leap, a winch lets its cable go. Left alone the held kind kept its
## attack until the hold ran out (a shorted winch stood with its cable still taut on Rivet).


## Ends the attack a new kind is in the middle of; every other body is left as it is.
static func drop(arena: CombatArena, foe: Fighter) -> void:
	if not SoulsN39.on() or arena.squad_ai == null or not foe.alive():
		return
	var brain: NewFoeBrain = NewFoes.brain_for(arena, foe)
	if brain != null and brain.attacking():
		brain.interrupt(arena.tick, foe, arena.squad_ai.minds[foe.id])


## Ohm's short circuit on `foe` (true when it took), and the attack it was in ends with it.
static func short(arena: CombatArena, foe: Fighter, tick: int) -> bool:
	var took: bool = OhmShortCircuit.short_machine(arena, foe, tick)
	if took:
		drop(arena, foe)
	return took
