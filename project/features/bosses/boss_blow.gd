class_name BossBlow
extends RefCounted
## One tick of an ACTIVE window (BossFight): the move's own strike, then what it deals and whether
## it was met by i-frames (a blow met by them keeps its window, `was_met` on the fight).


## Returns the damage dealt this tick.
static func step(f: BossFight, target: Vector2, target_r: float, open: bool) -> float:
	var struck: bool = f.moves.active_step(f, target, target_r)
	var dealt: float = 0.0
	f.met = false
	if struck and not f.landed and f.attack.damage > 0.0:
		f.met = not (open or f.was_met)
		if f.met and f.brain != null and f.brain.defence != null:
			f.brain.defence.evaded(f)
		f.was_met = f.was_met or not open
		f.landed = open
		f.hits += int(open)
		dealt = f.attack.damage if open else 0.0
	return dealt
