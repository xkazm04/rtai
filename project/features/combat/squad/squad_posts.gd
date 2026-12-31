class_name SquadPosts
extends RefCounted
## A member going back after a peek needs a new check. Someone may have taken its
## old place while it was away. A moving car order or escape also occupies a spot.

const GAP_M: float = 1.0
const W := SquadDecision.Why


static func best(m: SquadMind, pit: EnemyPit, boxes: Array[Rect2]) -> Vector2:
	var bounds: Rect2 = pit.bounds if m.decision != null else Rect2()
	var spot: Vector2 = EnemySenses.best_cover(
		m.agent, pit.rivet_pos, boxes, claims(m, pit), bounds
	)
	return Vector2.INF if SquadInPicture.hides(pit, spot) else spot  # n45: in the picture


static func claims(m: SquadMind, pit: EnemyPit) -> Array[Vector2]:
	var e: EnemyAgent = m.agent
	var spots: Array[Vector2] = pit.claims(e)
	if m.decision == null or pit.tactics == null or pit.tactics.n40 == null:
		return spots
	var cars: SquadCars = pit.tactics.n40.cars
	for id: int in cars.held:
		if id != e.id:
			spots.append(cars.held[id])
	if cars.scatter != null:
		for id: int in cars.scatter.exits:
			var goal: Vector2 = cars.scatter.exits[id].goal
			if id != e.id and goal.is_finite():
				spots.append(goal)
	return spots


static func occupied(m: SquadMind, pit: EnemyPit, at: Vector2) -> bool:
	if m.decision != null:
		for spot: Vector2 in claims(m, pit):
			if spot.distance_to(at) < GAP_M:
				m.decision.note(W.TAKEN, pit.tick, at)
				return true
	return false


static func returning(m: SquadMind, pit: EnemyPit, hide: Vector2, until: int) -> bool:
	if pit.tick >= until or SquadInPicture.hides(pit, hide):
		return false
	if not SquadCoverHold.walks_back(pit.roster.cover_sticky, m.agent, hide):
		return false
	if m.decision == null:
		return true
	if hide != hide.clamp(pit.bounds.position, pit.bounds.end):
		m.decision.note(W.LOST, pit.tick, hide)
		return false
	return not occupied(m, pit, hide)


static func accepts(m: SquadMind, pit: EnemyPit, at: Vector2) -> bool:
	return (
		at.is_finite()
		and not occupied(m, pit, at)
		and (m.decision == null or not m.decision.prefers(m, pit, at))
	)


static func removed(m: SquadMind, pit: EnemyPit, at: Vector2) -> void:
	if m.decision != null:
		m.decision.cancel(W.REMOVED, pit.tick)
		m.decision.note(W.REMOVED, pit.tick, at)
		m.plan_pending = true


## The route grid includes the next block and padding beyond the kerbs. Rebuilding
## the map after losing a car must not make that space available to the squad.
static func rebuilt(arena: CombatArena, limit: float) -> void:
	if not is_finite(limit) or not GauntletCombat.regular_wave(arena):
		return
	var squad: ArenaSquad = arena.squad_ai
	if squad.pit.tactics == null or not squad.pit.tactics.reconsider:
		return
	squad.pit.bounds.end.x = minf(limit, squad.pit.bounds.end.x)
	for m: SquadMind in squad.minds.values():
		if m.decision != null:
			m.decision.bounds = squad.pit.bounds
			if m.decision.turn.bend.is_finite():
				m.decision.cancel(W.NEW_MAP, squad.pit.tick)
				m.decision.turn.clear()
				m.plan_pending = true
