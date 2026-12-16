class_name GuardCellSight
extends GuardRouteMap
## wk 04 AI-16: quest 1's guards see the city's building line the way its rounds do. Under 07's
## `--city-cover` (StageCover), install() gives the stage's CombatArena this route map over the
## fight region, built from StageCells; its line tests also ask StageCells.first_solid, so a guard,
## a round and StageCover's cull agree cell for cell. A guard whose line first_solid blocks
## starts no tell and no burst (clear(), one check at that moment in GuardBrain and GuardTell);
## GuardPursuit routes it round the building instead. The arena's own city block keeps
## GuardRouteMap as it is.

## Metres of street kept around the stage's spawn points and Rivet's start.
const MARGIN_M: float = 32.0
## The region's side is capped (the walk grid is one A* cell per metre).
const MAX_SIDE_M: float = 320.0

var _cells: StageCells


func _init(bounds: Rect2, cells: StageCells, radius: float) -> void:
	super(bounds, [], cells, radius)
	_cells = cells


## Gives `arena` this map over the box around `points` (before the first guard spawns).
static func install(arena: CombatArena, cells: StageCells, points: Array[Vector2]) -> void:
	if arena.guard_map != null or cells == null or points.is_empty():
		return
	arena.guard_map = GuardCellSight.new(region_of(points), cells, arena.tuning.human["radius_m"])


static func region_of(points: Array[Vector2]) -> Rect2:
	var box: Rect2 = Rect2(points[0], Vector2.ZERO)
	for p: Vector2 in points:
		box = box.expand(p)
	box = box.grow(MARGIN_M)
	var side: Vector2 = box.size.min(Vector2.ONE * MAX_SIDE_M)
	return Rect2(box.get_center() - side * 0.5, side)


## True when nothing solid stands on the segment a-b (StageCells.first_solid).
func sees(a: Vector2, b: Vector2) -> bool:
	return _cells.first_solid(a, b) == Vector2.INF


## Navigation keeps the body clearance and also yields to first_solid, so a guard the cull would
## stop is a blocked guard (it routes) and never one that stands at range holding fire.
func clear_line(a: Vector2, b: Vector2) -> bool:
	return super(a, b) and sees(a, b)


## No walk-grid path (a body-wide gap the 1 m grid calls shut, or a target outside the region):
## walk straight at it as the guard did before, pushed out of the cells, still holding fire.
func route(from: Vector2, to: Vector2, preview: bool = false) -> PackedVector2Array:
	var path: PackedVector2Array = super(from, to, preview)
	return path if not path.is_empty() else PackedVector2Array([to])


## May `g` start a tell or a burst at `target` now? Always on a map that is not this one.
static func clear(g: Fighter, target: Vector2) -> bool:
	if g.pursuit == null:
		return true
	var map: GuardCellSight = g.pursuit.route_map() as GuardCellSight
	return map == null or map.sees(g.pos, target)
