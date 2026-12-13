class_name SoulFoes
extends RefCounted
## n39 ghosts, round 2: where the souls meet the foes lane's three new street kinds. A soul
## that holds one of them (a shove's stagger, a short circuit) ends its attack on that tick: a
## pouncer drops out of its leap, a winch lets its cable go. Left alone the held kind kept its
## attack until the hold ran out (a shorted winch stood with its cable still taut on Rivet).
## And a roll through a pounce or a canister's landing counts as a blow that crossed Rivet.


## Ends the attack a new kind is in the middle of; every other body is left as it is.
static func drop(arena: CombatArena, foe: Fighter) -> void:
	if not SoulsN39.on() or arena.squad_ai == null or not foe.alive():
		return
	var brain: NewFoeBrain = NewFoes.brain_for(arena, foe)
	if brain != null and brain.attacking():
		brain.interrupt(arena.tick, foe, arena.squad_ai.minds[foe.id])


## The new kind whose blow crosses Rivet on the tick about to be stepped (0 = none): a pouncer
## whose leap reaches him now, a lobber whose canister lands on him now. SoulAnswer.dodged asks
## it, so a roll through either at the right moment is a perfect dodge like any other blow.
static func crossing(arena: CombatArena) -> int:
	if arena.squad_ai == null:
		return 0
	var r: Fighter = arena.rivet
	for h: Fighter in arena.hostiles:
		var brain: NewFoeBrain = NewFoes.brain_for(arena, h) if h.alive() else null
		var lobber: LobberBrain = brain as LobberBrain
		var pouncer: PouncerBrain = brain as PouncerBrain
		if pouncer != null and pouncer.phase == PouncerBrain.P_LEAP:
			# still coming at him, nothing landed yet, and it reaches him on this tick's step
			var step_m: float = brain.row.num("leap_mps") * SimClock.TICK_DT
			var reach: float = brain.row.num("contact_m") + r.radius_m + step_m
			var coming: bool = (r.pos - h.pos).dot(brain.aim) > 0.0
			var fresh: bool = pouncer.landed == NewFoeStrike.Result.MISS
			if coming and fresh and h.pos.distance_to(r.pos) <= reach:
				return h.id
		elif lobber != null and not lobber.shell_back and lobber.shell_lands >= 0:
			var splash: float = arena.squad_ai.minds[h.id].agent.arch.weapon.splash_radius_m
			var due: bool = lobber.shell_lands - arena.tick <= 1
			if due and lobber.shell_to.distance_to(r.pos) <= splash + r.radius_m:
				return h.id
	return 0


## Ohm's short circuit on `foe` (true when it took), and the attack it was in ends with it.
static func short(arena: CombatArena, foe: Fighter, tick: int) -> bool:
	var took: bool = OhmShortCircuit.short_machine(arena, foe, tick)
	if took:
		drop(arena, foe)
	return took
