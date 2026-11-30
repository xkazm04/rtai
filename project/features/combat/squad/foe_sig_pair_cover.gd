class_name FoeSigPairCover
extends RefCounted
## n34 foes F2: the SWAT mover's flank point is a box corner (a car, a planter, a stall) on
## Rivet's side, not an open-street angle. The corner must see Rivet (the mover fires from it),
## stand off the holder's line by at least MIN_DEG round Rivet, and be a real run from the
## mover (a leg of at least MIN_LEG_M). Nothing found: INF, and the street offset is used.
## `--foe-flank=off` restores the street offset; `=cover` forces this; unset keeps the row.

const FLAG: String = "--foe-flank"
const MIN_DEG: float = 50.0
const BEST_DEG: float = 100.0
const MIN_LEG_M: float = 4.0
const MAX_LEG_M: float = 16.0
const SEARCH_M: float = 14.0
const CLEAR_M: float = 0.45


static func on(sig: FoeSigRow) -> bool:
	var m: String = LaunchArgs.value(FLAG) if LaunchArgs.has(FLAG) else ""
	if m == "off":
		return false
	return m == "cover" or sig.flank_cover


static func goal(
	holder: EnemyAgent, mover: EnemyAgent, pit: EnemyPit, map: GuardRouteMap
) -> Vector2:
	if map == null or not on(mover.arch.sig):
		return Vector2.INF
	var at: Vector2 = pit.rivet_pos
	var hold: Vector2 = at.direction_to(holder.pos)
	var bounds: Rect2 = pit.bounds.grow(-mover.radius())
	var best: Vector2 = Vector2.INF
	var best_score: float = -INF
	# A flank pick is not a cover plan: it leaves the squad's per-tick cover budget alone.
	var budget: int = map.cover_searches
	var boxes: Array[Rect2] = map.boxes_near(at, SEARCH_M)
	map.cover_searches = budget
	for box: Rect2 in boxes:
		for p: Vector2 in corners(box, mover.radius() + CLEAR_M):
			var score: float = _score(p, at, hold, mover, bounds)
			if score > best_score and map.clear_line(p, at) and map.clear_line(mover.pos, p):
				best_score = score
				best = p
	return best


## The four corners of `box`, each pushed `clear` out along its diagonal.
static func corners(box: Rect2, clear: float) -> Array[Vector2]:
	var c: Vector2 = box.get_center()
	var out: Array[Vector2] = []
	var points: Array[Vector2] = [
		box.position,
		Vector2(box.end.x, box.position.y),
		box.end,
		Vector2(box.position.x, box.end.y)
	]
	for p: Vector2 in points:
		out.append(p + c.direction_to(p) * clear)
	return out


## -INF when `p` is no flank point; else higher for a bearing near BEST_DEG off the holder and a
## shorter run.
static func _score(
	p: Vector2, at: Vector2, hold: Vector2, mover: EnemyAgent, bounds: Rect2
) -> float:
	var r: float = p.distance_to(at)
	if not bounds.has_point(p) or r < mover.arch.danger_m + 1.0 or r > mover.arch.attack_m:
		return -INF
	var leg: float = mover.pos.distance_to(p)
	if leg < MIN_LEG_M or leg > MAX_LEG_M:
		return -INF
	var deg: float = rad_to_deg(absf(hold.angle_to(at.direction_to(p))))
	if deg < MIN_DEG:
		return -INF
	return -absf(deg - BEST_DEG) - leg * 2.0
