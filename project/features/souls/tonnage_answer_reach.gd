class_name TonnageAnswerReach
extends RefCounted
## n40 souls: Tonnage's answer to a perfect defence reaches the attacker. n39's Tonnage stamps
## the small ring round Rivet; a dodged round comes from a shooter metres away, so the ring
## held nobody, nothing was hit and no soul was drawn (the paid dodge showed only the closing
## ring). With the flag on, when Rivet's ring holds no hostile, the stamp lands on the attacker
## instead (the same ring, damage, shove and hold there), as Kerf, Ohm and Dent already answer
## the attacker. A blow from beside him still gets the stamp round Rivet. Nothing with the
## flag off.


## Where Tonnage stamps for an answer on `foe`: Rivet's spot, or the attacker's when the flag
## is on and Rivet's ring of `ring_m` holds no live exposed hostile (no boss).
static func centre(arena: CombatArena, foe: Fighter, ring_m: float) -> Vector2:
	var at: Vector2 = arena.rivet.pos
	if not SoulsN40.on() or foe == null:
		return at
	for body: Fighter in TonnageDump.victims(arena.hostiles, at, ring_m):
		if body.exposed and body != arena.boss:
			return at
	return foe.pos


## True when the answer's struck spots lie away from Rivet (the stamp went to the attacker).
static func remote(from: Vector2, to: Vector2, ring_m: float) -> bool:
	return from.distance_to(to) > ring_m + 1.0
