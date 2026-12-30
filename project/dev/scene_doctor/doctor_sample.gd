class_name DoctorSample
extends RefCounted
## Everything the picture held on one tick, and the solid ground under it.

var tick: int = 0
var cars: Array[DoctorThing] = []
var people: Array[DoctorThing] = []
## The ground on screen (m); a thing outside it is nobody's fault to see.
var seen: Rect2 = Rect2()
## (point, reach) -> how deep (m) the point is in a building or a wall, 0 outside.
var wall_depth: Callable = Callable()
## The drawn footprints (m) of solid props near the picture, and their names.
var props: Array[Rect2] = []
var prop_names: PackedStringArray = []


func in_picture(at: Vector2, inside_by: float = 0.0) -> bool:
	return seen.grow(-inside_by).has_point(at)


func depth_in_wall(at: Vector2) -> float:
	var d: float = wall_depth.call(at) if wall_depth.is_valid() else 0.0
	return d
