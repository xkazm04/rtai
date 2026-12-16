class_name ThroneShadow
extends RefCounted
## Project the silhouette onto the road from the low footplates and leaning cabin.
## The cast direction, length per metre and shadow ink come from the painted arena.

const INK: Color = KingCarStack.SHADOW
const DECK: float = KingCarStack.ROOF_M
const P: float = Ink.PX_PER_M


static func paint(
	ci: CanvasItem, view: ViewMode, heading: float, shift: Vector2, steps: Vector2
) -> void:
	var road: PackedVector2Array = contact(steps)
	ci.draw_colored_polygon(road, INK)
	if view.cast_k > 0.0:
		var cast: Vector2 = view.cast_dir().rotated(-heading) * view.cast_k * P
		var sway: Vector2 = shift.rotated(-heading)
		# Three progressively lighter edges. The combined opacity matches the street.
		for weight: Vector2 in [Vector2(1.0, 0.1), Vector2(0.86, 0.14), Vector2(0.72, 0.20)]:
			var shape: PackedVector2Array = projection(road, cast * weight.x, sway)
			ci.draw_colored_polygon(shape, Color(INK, weight.y))


static func contact(steps: Vector2) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	_ring(pts, Vector2.ZERO, Vector2(3.54, 1.46), 0.38)
	_ring(pts, Vector2(0.15 * P, 0), Vector2(1.37, 1.95), 0.15)
	for i: int in 2:
		if steps[i] <= 0.04:
			continue
		var side: float = 1.0 if i == 0 else -1.0
		var step: Vector2 = Vector2(KingRigs.RIDERS[2].x, (1.405 + steps[i]) * side)
		_ring(pts, step * P, Vector2(0.65, 0.49), 0.1)
	return _hull(pts)


static func projection(
	road: PackedVector2Array, cast: Vector2, sway: Vector2
) -> PackedVector2Array:
	var pts: PackedVector2Array = road.duplicate()
	_ring(pts, cast * 0.33, Vector2(3.54, 1.30), 0.27)
	_ring(pts, cast * 1.10 + sway * 0.69, Vector2(3.32, 1.26), 0.25)
	var roof: Vector2 = Vector2(-0.15 * P, 0) + cast * DECK + sway
	_ring(pts, roof, Vector2(2.89, 0.99), 0.13)
	return _hull(pts)


static func _ring(pts: PackedVector2Array, at: Vector2, size: Vector2, bevel: float) -> void:
	for point: Vector3 in ThronePanels.ring(Vector3.ZERO, size.x, size.y, bevel):
		@warning_ignore("return_value_discarded")
		pts.append(at + Vector2(point.x, point.z) * P)


static func _hull(pts: PackedVector2Array) -> PackedVector2Array:
	var shape: PackedVector2Array = Geometry2D.convex_hull(pts)
	shape.remove_at(shape.size() - 1)
	return shape
