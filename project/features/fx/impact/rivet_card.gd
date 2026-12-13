class_name RivetCard
extends RefCounted
## n39 impact: where Rivet's own card is on screen, for placing a contact's answer: a mark that
## is not his own never sits on it. The sim's contact points are ground points; in the tilted
## view his card stands 2.3 m (street) to 2.8 m (boss pitch) above his feet and covers whatever
## is north of him within reach. View only.

## Rivet's card as drawn (m; about 2.3 m tall in the street view, 2.8 in the boss pitch): its
## middle above his feet and its half extents plus a margin. A parry's flare sits on its edge
## toward the attacker (guard_edge), not on his chest.
const MID_M: float = 1.15
const EDGE_M: Vector2 = Vector2(0.9, 1.5)
## The half extents of the card itself (no margin): on_rivet.
const HALF_M: Vector2 = Vector2(0.6, 1.3)
## In a boss arena he is drawn on the boss-pitch sheet, this much taller (2.8 m against 2.3 m).
const BOSS_PITCH_K: float = 1.22


## Where a parry's flare is drawn: the edge of Rivet's card toward the attacker (`toward`, unit).
## The guard point itself is a ground point half a body from his feet: lifted to chest height
## it is ON his card whenever the attacker stands north of him in the tilted view. `tall`: the
## boss pitch (on the King's car the flare still crossed his head at the street's size).
static func guard_edge(rivet: Fighter, toward: Vector2, tall: bool = false) -> Vector2:
	var k: float = BOSS_PITCH_K if tall else 1.0
	return rivet.pos - Vector2(0.0, MID_M * k) + toward * EDGE_M * k


## True when `point` (m, as drawn) lies on Rivet's card: a mark that is not his own does not
## belong there (a wreck he is standing on shorts under his boots, not on his chest).
static func on_rivet(rivet: Fighter, point: Vector2) -> bool:
	var off: Vector2 = (point - rivet.pos + Vector2(0.0, MID_M)).abs()
	return off.x < HALF_M.x and off.y < HALF_M.y


## The contact is met at Rivet's guard (a parry of any timing): its flare goes to guard_edge.
static func at_guard(kind: StringName) -> bool:
	return kind in [ClashWatch.PARRY, ClashWatch.PERFECT, ClashWatch.PERFECT_STREET]
