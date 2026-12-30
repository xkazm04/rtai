class_name GauntletRest
extends RefCounted
## A prone body occupies a square footprint. Project its centre into the road and outside the
## grown solid rectangles. The closest free centre lies on a projected face or two faces' corner.

## A body this far into a prop still stands clear of it to the eye.
const SLACK_M: float = 0.1

## How far place() moves a body in one call. INF: a man shot at a wall is where he will lie (up to
## 4.5 m away) on the tick he falls; --hunt-n43 lets him fall there.
var ease_m: float = INF
var _road: Rect2
var _boxes: Array[Rect2]


func _init(road: Rect2, boxes: Array[Rect2]) -> void:
	_road = road
	_boxes = boxes


## Solids that are none of the street's props (StreetCarSolids).
func add_solids(boxes: Array[Rect2]) -> void:
	_boxes = _boxes + boxes


func solid_px(px: Vector2) -> bool:
	return _outside(px / SimConst.PX_PER_M, 0.0)


## The rig's neighbour separation tests a pelvis point. Reserve the half-width of the lying
## pose around that point so a separated body's hands cannot cross the kerb or a cover face.
func pose_solid_px(px: Vector2) -> bool:
	return _outside(px / SimConst.PX_PER_M, 0.9)


func _outside(point: Vector2, margin: float) -> bool:
	if not _road.grow(-margin).has_point(point):
		return true
	for box: Rect2 in _boxes:
		if box.grow(margin).has_point(point):
			return true
	return false


func place(foe: Fighter) -> void:
	foe.pos = foe.pos.move_toward(body_position(foe), ease_m)


func body_position(foe: Fighter) -> Vector2:
	return body_at(foe, foe.pos)


func body_at(foe: Fighter, at: Vector2) -> Vector2:
	# Leave room for a recumbent human or the larger powered-down robot silhouette.
	var radius: float = maxf(foe.radius_m, 2.35 if foe.machine else 1.65)
	return nearest(at, radius)


## `at` taken back over the kerb (not along the street: the road behind and ahead is not laid).
func kerbed(at: Vector2, radius: float) -> Vector2:
	return Vector2(at.x, clampf(at.y, _road.position.y + radius, _road.end.y - radius))


## Is a round body at `at` out of the props? One that touches a face or rounds a corner is.
func open_at(at: Vector2, radius: float) -> bool:
	var far: float = radius + ArenaWalls.REACH_M
	for box: Rect2 in _boxes:
		if (  # clear of it to one side: eject_circle would hand `at` back
			at.x < box.position.x - far
			or at.x > box.end.x + far
			or at.y < box.position.y - far
			or at.y > box.end.y + far
		):
			continue
		if ArenaWalls.eject_circle(at, box, radius).distance_to(at) > SLACK_M:
			return false
	return true


## The same way toward the middle of the street.
func inward(at: Vector2, by: float) -> Vector2:
	return Vector2(at.x, move_toward(at.y, _road.get_center().y, by))


func nearest(at: Vector2, radius: float) -> Vector2:
	var road: Rect2 = _road.grow(-radius)
	var p: Vector2 = at.clamp(road.position, road.end)
	if _free(p, radius):
		return p
	var xs: Array[float] = [p.x]
	var ys: Array[float] = [p.y]
	for box: Rect2 in _boxes:
		var edge: Rect2 = box.grow(radius)
		xs.append(clampf(edge.position.x, road.position.x, road.end.x))
		xs.append(clampf(edge.end.x, road.position.x, road.end.x))
		ys.append(clampf(edge.position.y, road.position.y, road.end.y))
		ys.append(clampf(edge.end.y, road.position.y, road.end.y))
	var best: Vector2 = p
	var distance: float = INF
	for x: float in xs:
		for y: float in ys:
			var candidate: Vector2 = Vector2(x, y)
			var d: float = candidate.distance_squared_to(at)
			if d < distance and _free(candidate, radius):
				best = candidate
				distance = d
	return best


func _free(p: Vector2, radius: float) -> bool:
	for box: Rect2 in _boxes:
		var edge: Rect2 = box.grow(radius)
		if (
			p.x > edge.position.x
			and p.x < edge.end.x
			and p.y > edge.position.y
			and p.y < edge.end.y
		):
			return false
	return true
