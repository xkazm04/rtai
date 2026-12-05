class_name MeleeStep
extends RefCounted
## --duel-kit: a swing's step-in. When a hit starts, the nearest exposed enemy inside the table's
## step cone, within step_reach_m of Rivet's edge and not behind a wall becomes its target; through
## the wind-up Rivet slides toward where that enemy is NOW (so a chain stays on a moving body), at
## most the hit's step_m in all, and stops step_keep_k of the hit's reach short of the body's edge.
## Returns a displacement only: the stage collides it like any walk, so a wall still stops it.

var foe: Fighter = null
## Metres of this swing's step not yet spent.
var left_m: float = 0.0
var steps: int = 0
var _swing: int = -1


## The target a swing along `facing` steps toward, or null.
static func pick(arena: CombatArena, table: MeleeTable, facing: Vector2) -> Fighter:
	var at: Vector2 = arena.rivet.pos
	var best: Fighter = null
	for f: Fighter in arena.hostiles:
		if not f.alive() or not f.exposed:
			continue
		var gap: float = at.distance_to(f.pos) - f.radius_m - arena.rivet.radius_m
		if gap > table.step_reach_m or at.direction_to(f.pos).dot(facing) < table.step_cone_dot:
			continue
		if arena.walls != null and arena.walls.blocks(at, f.pos):
			continue
		if best == null or at.distance_squared_to(f.pos) < at.distance_squared_to(best.pos):
			best = f
	return best


## Once per tick after the pilot's motion stepped: `moved` is true on the tick a roll or a dash
## started. A duel swing in its recovery ends there; a dash keeps the chain's place for the combo
## window (dash in, next hit), a roll outlasts it.
static func cancel_into(combo: MeleeCombo, moved: bool) -> void:
	if moved and combo.table.duel:
		@warning_ignore("return_value_discarded")
		combo.cut_recovery()


## One tick, after the combo advanced: this tick's slide (m).
func step(arena: CombatArena, combo: MeleeCombo, facing: Vector2) -> Vector2:
	var h: MeleeHit = combo.current()
	if h == null:
		foe = null
		left_m = 0.0
		return Vector2.ZERO
	var table: MeleeTable = combo.table
	var total: float = h.step_m if h.step_m >= 0.0 else table.step_m
	if combo.starts != _swing:
		_swing = combo.starts
		foe = pick(arena, table, facing)
		left_m = total
		steps += 1 if foe != null else 0
	if foe == null or not foe.alive() or combo.tick_in >= h.windup or left_m <= 0.0:
		return Vector2.ZERO
	var to: Vector2 = foe.pos - arena.rivet.pos
	var keep: float = foe.radius_m + h.reach_m * table.step_keep_k
	var d: float = minf(minf(to.length() - keep, left_m), total / float(maxi(h.windup - 1, 1)))
	if d <= 0.0:
		return Vector2.ZERO
	left_m -= d
	return to.normalized() * d


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(foe.id if foe != null else -1)
	out.put_float(left_m)
