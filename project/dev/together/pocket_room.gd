class_name PocketRoom
extends RefCounted
## Is there a way out? A flood fill from Rivet in the game's own steps, REACH_M round
## him: OPEN when it reaches the rim, HELD when only a robot's body shuts it, SHUT when walls
## and cars alone do.

enum Way { OPEN, HELD, SHUT }

const REACH_M: float = 7.0
const CELL_M: float = 0.25
## He gets there when the game's own step ends this near the next cell.
const FIT_M: float = 0.12
const NEXT: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]


static func way(arena: CombatArena) -> Way:
	if _reaches(arena, []):
		var robots: Array[Fighter] = arena.hostiles.filter(
			func(h: Fighter) -> bool: return h.alive() and _reach(h) > 0.85
		)
		return Way.OPEN if _reaches(arena, robots) else Way.HELD
	return Way.SHUT


static func _reaches(arena: CombatArena, bodies: Array[Fighter]) -> bool:
	var from: Vector2 = arena.rivet.pos
	var seen: Dictionary[Vector2i, bool] = {Vector2i.ZERO: true}
	var open: Array[Vector2i] = [Vector2i.ZERO]
	while not open.is_empty():
		var cell: Vector2i = open.pop_back()
		if Vector2(cell).length() * CELL_M > REACH_M:
			return true
		for step: Vector2i in NEXT:
			var to: Vector2i = cell + step
			if seen.has(to):
				continue
			seen[to] = true
			var at: Vector2 = from + Vector2(to) * CELL_M
			if _steps(arena, from + Vector2(cell) * CELL_M, at, bodies):
				open.append(to)
	return false


static func _steps(arena: CombatArena, from: Vector2, at: Vector2, bodies: Array[Fighter]) -> bool:
	var r: float = arena.rivet.radius_m
	if BodySettle.step_of(from, at, r, arena.walls).distance_to(at) > FIT_M:
		return false
	for h: Fighter in bodies:
		if at.distance_to(h.pos) < _reach(h):
			return false
	return true


## How far apart their centres are when he and Rivet touch: a boss by the body table, others by
## the street's own sizes.
static func _reach(h: Fighter) -> float:
	if SolidBodies.covers(h):
		return SolidRules.shared().reach(h)
	var t: BodyTable = ArenaBodies.table()
	return t.radius(RivetBody.CLASS) + t.radius(ArenaBodies.class_of(h))
