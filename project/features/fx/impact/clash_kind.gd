class_name ClashKind
extends RefCounted
## n39 impact: which row a stance break or a finisher answers with, by the struck body (a boss, a
## street robot, a human: humans bleed, they never spark), and where a boss's rows sit on him.

## How far up a boss's body (in radii) his rows lift on top of their own lift_m.
const BODY_UP: float = 0.6


## An act boss: a robot run by its own script (BossHook: Torque, Krump, the King, Servo, Kronk).
## Quest 1's quartermaster is Kind.BOSS too and a HUMAN: he bleeds, he never sparks, and his
## death is not a boss's defeat.
## A boss's add (the King's gang, Kronk's cultists: bosses.json rows with body_class `robot`, run
## on a BossFight of their own) is not: its death is a robot's, not a boss's defeat.
static func act_boss(v: Fighter) -> bool:
	return v != null and v.kind == Fighter.Kind.BOSS and v.brain_owned and not add(v)


## A boss's add: a one-phase BossFight body that names itself a robot (BossAdds).
static func add(v: Fighter) -> bool:
	return v != null and v.kind == Fighter.Kind.BOSS and v.body_class == &"robot"


## A machine, an act boss or a boss's add: it sparks and sheds plating, it never bleeds.
static func robot(v: Fighter) -> bool:
	return v.machine or act_boss(v) or add(v)


## The living act boss of this fight, or null (CombatArena.boss is only the quest's human one).
static func boss_of(arena: CombatArena) -> Fighter:
	for h: Fighter in arena.hostiles:
		if act_boss(h) and h.alive():
			return h
	return null


## A boss's contact point for a row that lifts from the feet: a big body's chest is higher than
## a row's fixed lift (Krump's counter-strike flare sat at his shins). Street bodies: their feet.
static func chest(foe: Fighter) -> Vector2:
	var up: float = foe.radius_m * BODY_UP if act_boss(foe) else 0.0
	return foe.pos - Vector2(0.0, up)


## What a stance broken by ordinary parries and hits gives: the boss's is the duel's big beat when
## perfect answers are not in play; a street enemy's is small (the finisher is the big one).
static func of_break(foe: Fighter) -> StringName:
	if act_boss(foe):
		return ClashWatch.BREAK_BOSS
	return ClashWatch.BREAK_ROBOT if robot(foe) else ClashWatch.BREAK_HUMAN


## A boss's opening answered is the counter-strike (the long held frame). A street finisher can
## chain every few ticks, so it gets a shorter answer inside the camera's own caps: sparks and
## plating off a robot, a flare and a ring only off a human (humans bleed, they do not spark).
static func of_finish(foe: Fighter) -> StringName:
	if act_boss(foe):
		return ClashWatch.RIPOSTE
	return ClashWatch.FINISHER_ROBOT if robot(foe) else ClashWatch.FINISHER_HUMAN
