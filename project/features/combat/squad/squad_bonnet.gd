class_name SquadBonnet
extends RefCounted
## n40 squad: firing over the bonnet. A member that hugs a parked car (within HUG_M of its box)
## sees Rivet over it when the line crosses that car, Rivet stands at least NEAR_M off it and the
## rest of the line is clear. The rounds it fires then pass over that one car (ArenaDodges asks
## `passes`); every other prop still stops them, and Rivet's rounds at him still stop at the car.
## Pure geometry; the car boxes come from SquadCars.

const HUG_M: float = 1.2
const NEAR_M: float = 2.0
## Past the car's box by the route map's body slab, so the clear-line test starts outside it.
const PAST_M: float = 0.6
## Set on a round the first time it passes over a car (the count is per round).
const META: StringName = &"n40_over_car"


## The car box `at` fires over toward `target`, or an empty Rect2 when none.
static func car_for(at: Vector2, target: Vector2, cars: Array[Rect2], map: GuardRouteMap) -> Rect2:
	for box: Rect2 in cars:
		if not box.grow(HUG_M).has_point(at) or box.has_point(at):
			continue
		if target.distance_to(target.clamp(box.position, box.end)) < NEAR_M:
			continue
		var span: Vector2 = clip(at, target, box.grow(PAST_M))
		if span.x > span.y or span.y >= 1.0:
			continue
		if map.clear_line(at.lerp(target, span.y), target):
			return box
	return Rect2()


## Sight for a squad member at `at`: the route map's line, or over its car when n40 is on.
static func sees(map: GuardRouteMap, pit: EnemyPit, at: Vector2) -> bool:
	if map.sight_line(at, pit.rivet_pos):
		return true
	if pit.tactics == null or pit.tactics.n40 == null:
		return false
	return car_for(at, pit.rivet_pos, pit.tactics.n40.cars.boxes, map).has_area()


## True when the enemy round `s`, whose step a-b `walls` would stop, was fired by a man hugging a
## parked car and only crosses that car: it flies on over it. False with n40 off, for Rivet's
## rounds, and for every round that also crosses another prop.
static func passes(arena: CombatArena, s: Shot, walls: ArenaWalls, a: Vector2, b: Vector2) -> bool:
	if s.from_rivet or arena.squad_ai == null:
		return false
	var tactics: SquadTactics = arena.squad_ai.pit.tactics
	if tactics == null or tactics.n40 == null:
		return false
	var car: Rect2 = Rect2()
	for box: Rect2 in tactics.n40.cars.boxes:
		if box.grow(HUG_M).has_point(s.origin) and crosses(a, b, box):
			car = box
	if not car.has_area():
		return false
	for box: Rect2 in walls.boxes:
		if box != car and crosses(a, b, box):
			return false
	if not (walls.moving.is_empty() or walls.moving.hit(a, b) < 0):
		return false
	if not s.has_meta(META):
		s.set_meta(META, true)
		tactics.n40.cars.over_rounds += 1
	return true


static func crosses(a: Vector2, b: Vector2, box: Rect2) -> bool:
	var span: Vector2 = clip(a, b, box)
	return span.x <= span.y


## The part of the segment a-b inside `box` as (t in, t out) in 0..1; t in > t out: it misses.
static func clip(a: Vector2, b: Vector2, box: Rect2) -> Vector2:
	var t0: float = 0.0
	var t1: float = 1.0
	var d: Vector2 = b - a
	for axis: int in 2:
		var lo: float = box.position[axis]
		var hi: float = box.end[axis]
		if is_zero_approx(d[axis]):
			if a[axis] < lo or a[axis] > hi:
				return Vector2(1.0, 0.0)
			continue
		var ta: float = (lo - a[axis]) / d[axis]
		var tb: float = (hi - a[axis]) / d[axis]
		t0 = maxf(t0, minf(ta, tb))
		t1 = minf(t1, maxf(ta, tb))
	return Vector2(t0, t1)
