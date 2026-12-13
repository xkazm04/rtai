class_name ClashKind
extends RefCounted
## n39 impact: which row a stance break or a finisher answers with, by the struck body (a boss, a
## street robot, a human: humans bleed, they never spark), and where a boss's rows sit on him.

## How far up a boss's body (in radii) his rows lift on top of their own lift_m.
const BODY_UP: float = 0.6


## A boss's contact point for a row that lifts from the feet: a big body's chest is higher than
## a row's fixed lift (Krump's counter-strike flare sat at his shins). Street bodies: their feet.
static func chest(foe: Fighter) -> Vector2:
	var up: float = foe.radius_m * BODY_UP if foe.kind == Fighter.Kind.BOSS else 0.0
	return foe.pos - Vector2(0.0, up)


## What a stance broken by ordinary parries and hits gives: the boss's is the duel's big beat when
## perfect answers are not in play; a street enemy's is small (the finisher is the big one).
static func of_break(foe: Fighter) -> StringName:
	if foe.kind == Fighter.Kind.BOSS:
		return ClashWatch.BREAK_BOSS
	return ClashWatch.BREAK_ROBOT if foe.machine else ClashWatch.BREAK_HUMAN


## A boss's opening answered is the counter-strike (the long held frame). A street finisher can
## chain every few ticks, so it gets a shorter answer inside the camera's own caps: sparks and
## plating off a robot, a flare and a ring only off a human (humans bleed, they do not spark).
static func of_finish(foe: Fighter) -> StringName:
	if foe.kind == Fighter.Kind.BOSS:
		return ClashWatch.RIPOSTE
	return ClashWatch.FINISHER_ROBOT if foe.machine else ClashWatch.FINISHER_HUMAN
