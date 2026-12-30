class_name FoeWay
extends RefCounted
## n45 (--small-faults-n45, sim): the walk along a route does not end against a prop. Three things
## held a foe there with his legs going: a line between two bends that clips a prop's corner by a
## hair (the war machine takes a whole step or none, a runner pushed straight on), a bend that lies
## past the street's end, where the street does not let him go, and a goal inside a prop, to which
## no route leads at all. One per foe that walks (SquadMind.way), null = off.

const PACE_MPS: float = 0.3
## How far ahead of him a prop turns him aside.
const PROBE_M: float = 0.25
const EDGE_M: float = 0.05
const PASSED_M: float = 0.4
## Where he goes instead of a goal nobody can reach: beside it, then the middle of the street.
const BESIDE_M: Array[float] = [-1.5, 1.5, -3.0, 3.0]

var street: Rect2 = Rect2()
var map: GuardRouteMap = null
## The spot he walks to instead of his goal; INF = the goal itself.
var instead: Vector2 = Vector2.INF
## Along the prop's face, kept until the way ahead is free: he does not dither before it.
var _side: Vector2 = Vector2.ZERO


static func make(arch: EnemyRoster.Archetype) -> FoeWay:
	return FoeWay.new() if arch.speed_mps > 0.0 and LaunchArgs.on(FoeFallen.FLAG) else null


static func know(mind: SquadMind, bounds: Rect2, routes: GuardRouteMap) -> void:
	if mind.way != null:
		mind.way.street = bounds
		mind.way.map = routes


## The walk of a man who sees Rivet and steers without a route (SquadMind._walk asks for the rest).
static func past(mind: SquadMind, want: Vector2) -> Vector2:
	if mind.way == null or not mind.agent.sees:
		return want
	return mind.way.aside(mind.agent.pos, want)


## Where a kind that takes a whole step or none ends this tick: held, his legs stand too.
static func step(mind: SquadMind, from: Vector2, routes: GuardRouteMap) -> Vector2:
	if routes.clear_line(from, mind.agent.pos):
		return mind.agent.pos
	if mind.way != null:
		mind.agent.vel = Vector2.ZERO
	return from


## The first bend of `bends` from `next` on that he has not come to yet.
func passed(at: Vector2, bends: PackedVector2Array, next: int) -> int:
	while next < bends.size() and at.distance_to(within(bends[next])) < PASSED_M:
		next += 1
	return next


## SquadMind._walk with its bends inside the street and a spot he can reach at the end of it.
func along(e: EnemyAgent, bends: PackedVector2Array, next: int) -> Vector2:
	if next < bends.size():
		return aside(e.pos, e.pos.direction_to(within(bends[next])) * e.arch.speed_mps)
	var to: Vector2 = instead if instead.is_finite() else e.goal
	return aside(e.pos, EnemyMotor.arrive(e, to, e.arch.speed_mps))


## `bend` of a route, no farther out than the street lets him walk.
func within(bend: Vector2) -> Vector2:
	if not street.has_area():
		return bend
	var held: Rect2 = street.grow(-EDGE_M)
	return bend.clamp(held.position, held.end)


## `want`, or along the face of the prop that is right before him, at the same pace.
func aside(at: Vector2, want: Vector2) -> Vector2:
	if map == null or want.length() < PACE_MPS or _free(at, want.normalized()):
		_side = Vector2.ZERO
		return want
	if _side == Vector2.ZERO:
		_side = _face(at, want)
	elif not _free(at, _side):
		_side = -_side
	return _side * want.length() if _free(at, _side) else want


## The two ways along the faces, the one that brings him on more first.
func _face(at: Vector2, want: Vector2) -> Vector2:
	var along_x: Vector2 = Vector2(1.0 if want.x >= 0.0 else -1.0, 0.0)
	var along_y: Vector2 = Vector2(0.0, 1.0 if want.y >= 0.0 else -1.0)
	var tries: Array[Vector2] = [along_x, along_y]
	if absf(want.x) < absf(want.y):
		tries.reverse()
	tries.append_array([-tries[1], -tries[0]])
	for side: Vector2 in tries:
		if _free(at, side):
			return side
	return tries[1]


func _free(at: Vector2, dir: Vector2) -> bool:
	var to: Vector2 = at + dir * PROBE_M
	if street.has_area() and street.has_point(at) and not street.has_point(to):
		return false
	return map.clear_line(at, to)


## The route to `goal`; when none leads there, the route to the nearest spot beside it.
func route(from: Vector2, goal: Vector2, found: PackedVector2Array) -> PackedVector2Array:
	instead = Vector2.INF
	if not found.is_empty() or map == null or not street.has_area():
		return found
	var spots: Array[Vector2] = []
	for off: float in BESIDE_M:
		spots.append(within(goal + Vector2(0.0, off)))
		spots.append(within(goal + Vector2(off, 0.0)))
	spots.append(within(Vector2(goal.x, street.get_center().y)))
	for spot: Vector2 in spots:
		var way: PackedVector2Array = map.route(from, spot, true)
		if not way.is_empty():
			instead = spot
			return way
	return found
