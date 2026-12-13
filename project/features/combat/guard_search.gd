class_name GuardSearch
extends RefCounted
## n39 squad, round 2 (`--squad-tactics`): a guard that loses sight of Rivet does not know where
## he is. Before, every station guard (quest 1's dock, the arena's posts) walked the route to
## his TRUE position the moment a wall came between them, so breaking the line of sight bought
## nothing. Now, after LOST_TICKS without a line, the guard goes to the spot where it last saw
## him and looks: LOOKS more spots, LOOK_M on along the way he was heading and to either side
## (by its id). Seeing him at any point ends the search; after GIVE_UP_TICKS it hears him and
## walks at him again as before, so no fight can stall on a guard that never finds him.
## It fires at nothing while it searches. State rides on the fighter (one guard, one memory).

const KEY: StringName = &"guard_search"
const LOST_TICKS: int = 45
const GIVE_UP_TICKS: int = 8 * SimClock.TICK_RATE
const LOOKS: int = 2
const LOOK_M: float = 5.0
const ARRIVED_M: float = 1.2


class Memory:
	extends RefCounted
	var last: Vector2 = Vector2.INF
	var heading: Vector2 = Vector2.ZERO
	var blind: int = 0
	var leg: int = 0
	var spot: Vector2 = Vector2.INF


static func memory(g: Fighter) -> Memory:
	if not g.has_meta(KEY):
		g.set_meta(KEY, Memory.new())
	return g.get_meta(KEY)


static func searching(g: Fighter) -> bool:
	return g.has_meta(KEY) and memory(g).spot.is_finite()


## Once a tick per guard, before it moves: where it believes Rivet is. `rivet` itself while it
## sees him, for LOST_TICKS after, and once it has given up; a search spot in between.
static func target(g: Fighter, rivet: Vector2) -> Vector2:
	var m: Memory = memory(g)
	if _sees(g, rivet) or g.burst_left > 0:
		if m.last.is_finite() and rivet != m.last:
			m.heading = m.last.direction_to(rivet)
		m.last = rivet
		m.blind = 0
		m.leg = 0
		m.spot = Vector2.INF
		return rivet
	m.blind += 1
	if not m.last.is_finite() or m.blind <= LOST_TICKS or m.blind > GIVE_UP_TICKS:
		m.spot = Vector2.INF
		return rivet
	if not m.spot.is_finite():
		m.spot = m.last
	elif g.pos.distance_to(m.spot) <= ARRIVED_M:
		m.leg += 1
		if m.leg > LOOKS:
			m.blind = GIVE_UP_TICKS
			m.spot = Vector2.INF
			return rivet
		m.spot = _look(g, m)
	return m.spot


## One tick of walking to a search spot (the route round cover is the pursuit's, as in a chase).
static func walk(g: Fighter, spot: Vector2, tuning: CombatTuning) -> void:
	var speed: float = tuning.human["walk_mps"]
	if g.pursuit != null and g.pursuit.advance(g, spot, speed):
		return
	var to: Vector2 = spot - g.pos
	if to.length() > 0.05:
		g.facing = to.normalized()
		g.pos += g.facing * minf(speed * SimClock.TICK_DT, to.length())


## The next spot to look at: the first on along his heading, the next to this guard's side.
## Only a spot in the open as seen from where he was last seen: a guard does not walk round a
## wall to look at ground it has no reason to suspect (that was the old chase).
static func _look(g: Fighter, m: Memory) -> Vector2:
	var on: Vector2 = m.heading if m.heading != Vector2.ZERO else g.pos.direction_to(m.last)
	if m.leg >= 2:
		on = on.orthogonal() * (1.0 if g.id % 2 == 0 else -1.0)
	var spot: Vector2 = m.last + on * LOOK_M
	var map: GuardRouteMap = g.pursuit.route_map() if g.pursuit != null else null
	if map != null and (not map.region().has_point(spot) or not map.clear_line(m.last, spot)):
		return m.last
	return spot


static func _sees(g: Fighter, rivet: Vector2) -> bool:
	if g.pursuit == null:
		return true
	return g.pursuit.route_map().clear_line(g.pos, rivet) and GuardCellSight.clear(g, rivet)
