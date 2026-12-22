extends RefCounted
## n43 conductor: where everybody stood, for a plan drawing of a fight (`--beat-trace`): every
## second tick one row per foe near Rivet, relative to him: tick, id, kind, x, y, conductor part
## (-1 = none), ticks left of its tell, and Rivet's guard.

const NEAR_M: float = 12.0
const EVERY: int = 2

var rows: Array[Array] = []


func observe(arena: CombatArena) -> void:
	if arena.tick % EVERY != 0 or arena.squad_ai == null:
		return
	var c: SquadConductor = arena.squad_ai.pit.conductor
	for h: Fighter in arena.hostiles:
		var at: Vector2 = h.pos - arena.rivet.pos
		if not h.alive() or at.length() > NEAR_M or not arena.squad_ai.minds.has(h.id):
			continue
		var part: int = c.part_of(arena.squad_ai.minds[h.id].agent) if c != null else -1
		var tell: int = maxi(h.swing_left, h.tell_left)
		var up: bool = arena.guard != null and arena.guard.up()
		var spot: Array = [snappedf(at.x, 0.01), snappedf(at.y, 0.01)]
		rows.append([arena.tick, h.id, String(h.archetype)] + spot + [part, tell, int(up)])
