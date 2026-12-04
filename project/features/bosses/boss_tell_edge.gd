class_name BossTellEdge
extends RefCounted
## The saw-toothed edge of a tell no parry takes (--stance): the zone itself is unchanged, the teeth
## stand outside it, so the shape alone says "dodge" without the colour.

const TOOTH_PX: float = 30.0
const HEIGHT_PX: float = 13.0


## `pts` (a closed outline, px) with a tooth every TOOTH_PX along it, pointing out.
static func saw(pts: PackedVector2Array) -> PackedVector2Array:
	var mid: Vector2 = Vector2.ZERO
	for p: Vector2 in pts:
		mid += p / float(pts.size())
	var out: PackedVector2Array = PackedVector2Array()
	var left: float = TOOTH_PX * 0.5
	var up: bool = true
	for i: int in pts.size():
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % pts.size()]
		var dir: Vector2 = (b - a).normalized()
		var off: Vector2 = dir.orthogonal()
		off = off if off.dot((a + b) * 0.5 - mid) >= 0.0 else -off
		var along: float = left
		while along <= a.distance_to(b):
			@warning_ignore("return_value_discarded")
			out.append(a + dir * along + off * (HEIGHT_PX if up else 0.0))
			up = not up
			along += TOOTH_PX * 0.5
		left = along - a.distance_to(b)
	return out
