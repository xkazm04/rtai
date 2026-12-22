class_name StreetExits
extends RefCounted
## The ways off one front's pavement (n43 street): its door steps, the corners somebody can step
## round, those its neighbours in the row lend it, and the lane by the kerb that leads to them.

var doors: Array[Rect2]
## Where the front ends and a side street or a gap begins: a step round it and gone.
var corners: Array[Vector2] = []
var ways: Array[Vector2] = []
var kerb_y: float
var _south: bool = false
var _strip: Rect2


func _init(place: StreetPlace) -> void:
	doors = place.doors
	_strip = place.strip
	kerb_y = _strip.end.y


## The pavement south of the road: out over the wall we look across, anywhere along it.
func face_away() -> void:
	_south = true
	for x: float in [_strip.position.x + 8.0, _strip.end.x - 8.0]:
		ways.append(Vector2(x, _strip.end.y + 4.0))


## Doors and corners of `other`, a front in the same row, that somebody from here could reach in
## `far` px.
func lend(other: StreetExits, far: float) -> void:
	var found: Array[Vector2] = other.corners.duplicate()
	for d: Rect2 in other.doors:
		found.append(Vector2(d.get_center().x, d.end.y + 1.0))
	for way: Vector2 in found:
		if absf(way.x - _strip.get_center().x) < far and not ways.has(way):
			ways.append(way)


func any() -> bool:
	return _south or not doors.is_empty() or not ways.is_empty()


## The nearest way out from `at`; behind the south wall, the wall itself.
func near(at: Vector2) -> Vector2:
	if _south:
		var side: float = 40.0 * (StreetEnv.unit(int(at.x), 3) - 0.5)
		return Vector2(at.x + side, _strip.end.y + 4.0)
	lend(self, INF)
	var best: Vector2 = StreetEnv.NOWHERE
	for foot: Vector2 in ways:
		if best == StreetEnv.NOWHERE or absf(foot.x - at.x) < absf(best.x - at.x):
			best = foot
	return best
