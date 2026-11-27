class_name FoeSigPeekSite
extends RefCounted
## The two places a cop can stand behind and beside the same box.

var cover_box: Rect2
var hide_spot: Vector2
var peek_spot: Vector2 = Vector2.INF


func _init(box: Rect2, hide: Vector2) -> void:
	cover_box = box
	hide_spot = hide


func sides(id: int, clearance: float, rivet: Vector2) -> PackedVector2Array:
	var center: Vector2 = cover_box.get_center()
	var corners: Array[Vector2] = [
		cover_box.position,
		Vector2(cover_box.end.x, cover_box.position.y),
		cover_box.end,
		Vector2(cover_box.position.x, cover_box.end.y)
	]
	corners.sort_custom(
		func(a: Vector2, b: Vector2) -> bool:
			var da: float = a.distance_squared_to(rivet)
			var db: float = b.distance_squared_to(rivet)
			return a < b if da == db else da < db
	)
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in 2:
		var corner: Vector2 = corners[(id + i) % 2]
		@warning_ignore("return_value_discarded")
		points.append(corner + center.direction_to(corner) * clearance)
	return points


## The held spot is tucked along a side face, one body radius behind the Rivet-facing edge.
func hold_spots(id: int, radius: float, cover_gap: float, rivet: Vector2) -> PackedVector2Array:
	var points: PackedVector2Array = sides(id, 0.0, rivet)
	var face: Vector2 = (points[0] + points[1]) * 0.5
	var inset: Vector2 = (cover_box.get_center() - face).limit_length(radius)
	for i: int in points.size():
		var outward: Vector2 = face.direction_to(points[i])
		points[i] += inset + outward * (radius + cover_gap)
	return points
