class_name NewFoeGround
extends RefCounted
## n39 foes: the ground the winch and the lobber choose, so each stands where its question
## matters. The winch stands behind the wave's melee line as Rivet sees it: the reel drags him
## into the batons that are walking at him. The lobber stands behind a prop that hides it from
## him, inside its range: the arc needs no sight, so cover is no answer to it and he has to come
## round. Neither takes a slot from the squad (NewFoes.takes_slot).

## A melee mate closer to Rivet than this is on him already: no line to stand behind.
const LINE_NEAR_M: float = 2.5
## The winch stands this far behind the line's middle.
const LINE_BACK_M: float = 1.6
## A lobber looks this far for a prop, and a prop is no longer than this (a building is no den).
const DEN_SEARCH_M: float = 14.0
const DEN_SIDE_M: float = 6.0
## How hard a kind walks the arc to a bearing (its full walk from half a radian off).
const ARC_GAIN: float = 2.0


## Where the winch wants to stand: on the bearing of the melee mates still walking at Rivet,
## behind them, between its ring and a metre inside its longest throw. INF with no such line,
## or while it does not see him.
static func behind_line(e: EnemyAgent, pit: EnemyPit, row: NewFoeTable.Row) -> Vector2:
	if not e.sees:
		return Vector2.INF
	var sum: Vector2 = Vector2.ZERO
	var n: int = 0
	for o: EnemyAgent in pit.agents:
		if o == e or not o.alive() or not o.melee() or NewFoes.is_kind(o.arch.id):
			continue
		if o.pos.distance_to(pit.rivet_pos) > LINE_NEAR_M:
			sum += o.pos
			n += 1
	if n == 0:
		return Vector2.INF
	var to: Vector2 = sum / n - pit.rivet_pos
	if to.length() < 0.5:
		return Vector2.INF
	var far: float = row.num("throw_max_m") - 1.0
	return (
		pit.rivet_pos + to.normalized() * clampf(to.length() + LINE_BACK_M, row.num("ring_m"), far)
	)


## The velocity that takes `e` to `spot` round Rivet: along the ring to the spot's bearing and in
## or out to its distance (a smooth arc, never through him).
static func to_spot(e: EnemyAgent, pit: EnemyPit, spot: Vector2) -> Vector2:
	var from: Vector2 = e.pos - pit.rivet_pos
	var want: Vector2 = spot - pit.rivet_pos
	if from.length() < 0.01:
		return Vector2.ZERO
	var out: Vector2 = from.normalized()
	var radial: float = clampf(want.length() - from.length(), -1.0, 1.0)
	var turn: float = angle_difference(from.angle(), want.angle())
	var along: float = clampf(turn * ARC_GAIN, -1.0, 1.0)
	return (out * radial + Vector2(-out.y, out.x) * along).limit_length(1.0) * e.arch.speed_mps


## The props near `e` a lobber could hide behind: the route map's raw faces, a prop's size (a
## building is no den). The read is handed back to the squad's cover-search count.
static func props(e: EnemyAgent, map: GuardRouteMap) -> Array[Rect2]:
	var spent: int = map.cover_searches
	var out: Array[Rect2] = []
	for box: Rect2 in map.boxes_near(e.pos, DEN_SEARCH_M):
		if maxf(box.size.x, box.size.y) <= DEN_SIDE_M:
			out.append(box)
	map.cover_searches = spent
	return out


## The spot behind `box` that hides a lobber from Rivet, `lo`..`hi` metres from him and inside
## the street (INF when the box does not hide it or stands outside that band).
static func den_spot(
	box: Rect2, e: EnemyAgent, pit: EnemyPit, band: Vector2, near: Array[Rect2]
) -> Vector2:
	var spot: Vector2 = EnemySenses.cover_spot(box, pit.rivet_pos, e.radius())
	if not spot.is_finite() or not pit.bounds.has_point(spot):
		return Vector2.INF
	if not EnemySenses.covers(spot, pit.rivet_pos, box, near):
		return Vector2.INF
	var range_m: float = spot.distance_to(pit.rivet_pos)
	return spot if range_m >= band.x and range_m <= band.y else Vector2.INF


## The lobber's den: the prop of `near` with the nearest such spot that no mate stands on. An
## empty Rect2 when the street offers none.
static func den_box(e: EnemyAgent, pit: EnemyPit, band: Vector2, near: Array[Rect2]) -> Rect2:
	var best: Rect2 = Rect2()
	var best_d: float = INF
	var taken: Array[Vector2] = pit.claims(e)
	for o: EnemyAgent in pit.agents:
		if o != e and o.alive():
			taken.append(o.pos)
	for box: Rect2 in near:
		var spot: Vector2 = den_spot(box, e, pit, band, near)
		var d: float = e.pos.distance_to(spot) if spot.is_finite() else INF
		if d < best_d and not _claimed(spot, taken):
			best = box
			best_d = d
	return best


static func _claimed(spot: Vector2, taken: Array[Vector2]) -> bool:
	for t: Vector2 in taken:
		if t.distance_to(spot) < 1.0:
			return true
	return false
