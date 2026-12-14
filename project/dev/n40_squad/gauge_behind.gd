extends RefCounted
## n40 squad gauge: who stands behind a turtle. Each tick Rivet turtles (the n39 gauge's
## TurtlePilot), the armed foes within NEAR_M that see him are split by his guard's arc: in front
## (their rounds go into the guard) or behind it (they reach him). Read-only.

const NEAR_M: float = 14.0

var ticks: int = 0
var behind_ticks: int = 0
var front_foe_ticks: int = 0
var behind_foe_ticks: int = 0


func observe(arena: CombatArena) -> void:
	var squad: ArenaSquad = arena.squad_ai
	if squad == null or arena.guard == null or arena.rivet == null:
		return
	var rivet: Fighter = arena.rivet
	var half: float = deg_to_rad(arena.guard.tuning.arc_deg * 0.5)
	var behind: int = 0
	for h: Fighter in arena.hostiles:
		if not h.alive() or not squad.minds.has(h.id):
			continue
		var e: EnemyAgent = squad.minds[h.id].agent
		if e.melee() or not e.sees or h.pos.distance_to(rivet.pos) > NEAR_M:
			continue
		var out: bool = absf(rivet.facing.angle_to(h.pos - rivet.pos)) > half
		behind += int(out)
		front_foe_ticks += int(not out)
	ticks += 1
	behind_foe_ticks += behind
	behind_ticks += int(behind > 0)


func to_dict() -> Dictionary:
	var seen: int = front_foe_ticks + behind_foe_ticks
	return {
		"ticks": ticks,
		"behind_share": float(behind_ticks) / ticks if ticks > 0 else 0.0,
		"behind_foe_share": float(behind_foe_ticks) / seen if seen > 0 else 0.0,
		"front_foe_ticks": front_foe_ticks,
		"behind_foe_ticks": behind_foe_ticks,
	}
