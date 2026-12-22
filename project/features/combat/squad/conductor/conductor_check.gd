class_name ConductorCheck
extends RefCounted
## What a parry does to the bodies of the attackers it did not touch: a wind-up still going is
## let down (the raised arm drops, a folded pouncer stands up), and the ring gives ground.


## The members of `ready` that could start an attack now: a new kind keeps its own clock.
static func able(arena: CombatArena, ready: Array[EnemyAgent]) -> Array[EnemyAgent]:
	var out: Array[EnemyAgent] = []
	for e: EnemyAgent in ready:
		var brain: NewFoeBrain = NewFoes.brain_of(arena.squad_ai.minds[e.id])
		if brain == null or (not brain.attacking() and arena.tick >= brain.cooldown_until):
			out.append(e)
	return out


## Calls off the attack `h` is winding up. False when it has already left the body (a leap in the
## air, a hook or a rocket on its way): that one still arrives.
static func off(arena: CombatArena, h: Fighter) -> bool:
	if h.swing_left <= 0 and h.tell_left <= 0:
		return false
	var mind: SquadMind = arena.squad_ai.minds.get(h.id, null)
	if mind == null:
		return false
	var brain: NewFoeBrain = NewFoes.brain_of(mind)
	if brain != null:
		brain.interrupt(arena.tick, h, mind)
		return true
	h.swing_left = 0
	h.tell_left = 0
	mind.agent.token = false
	mind.agent.enter(EnemyAgent.State.ENGAGE)
	return true


## The timed parries so far; without --stance there is no timing, so a blocked blow counts.
static func parried(arena: CombatArena) -> int:
	if arena.guard == null:
		return 0
	return arena.guard.perfect.timed if DuelParry.on(arena) else arena.guard.melee_blocks


## A member's walk this tick: straight back while the ring near Rivet recoils from his parry,
## still facing him; else as it was.
static func steer(e: EnemyAgent, pit: EnemyPit, want: Vector2) -> Vector2:
	var c: SquadConductor = pit.conductor
	if c == null or not c.earned(pit.tick, c.rules.recoil):
		return want
	var out: Vector2 = e.pos - pit.rivet_pos
	if out.length() > c.rules.recoil_m or out.is_zero_approx():
		return want
	return out.normalized() * e.arch.speed_mps
