class_name KingHull
extends RefCounted
## Two turned boxes, or a box and a wall: how far one stands in the other. The throne-car against
## the parked cars (KingCars, and the count of dev/boss_beat). A pose is a frame: x along the nose.

const CAR: Vector2 = Vector2(KingBodyView.CAR_LEN_M, KingBodyView.CAR_W_M) * 0.5
const PARKED: Vector2 = Vector2(VehicleContacts.HALF_L, VehicleContacts.HALF_W)


static func pose(at: Vector2, head: Vector2) -> Transform2D:
	var x: Vector2 = head.normalized()
	return Transform2D(x, x.orthogonal(), at)


## The shortest way `b` must go to stand free of `a`; ZERO when they do not overlap.
static func out_of(a: Transform2D, a_half: Vector2, b: Transform2D, b_half: Vector2) -> Vector2:
	var between: Vector2 = b.origin - a.origin
	var least: float = INF
	var way: Vector2 = Vector2.ZERO
	for n: Vector2 in [a.x, a.y, b.x, b.y] as Array[Vector2]:
		var gap: float = between.dot(n)
		var deep: float = _reach(a, a_half, n) + _reach(b, b_half, n) - absf(gap)
		if deep <= 0.0:
			return Vector2.ZERO
		if deep < least:
			least = deep
			way = n * deep * (1.0 if gap >= 0.0 else -1.0)
	return way


static func out_of_box(box: Rect2, b: Transform2D, b_half: Vector2) -> Vector2:
	return out_of(Transform2D(0.0, box.get_center()), box.size * 0.5, b, b_half)


static func _reach(frame: Transform2D, half: Vector2, n: Vector2) -> float:
	return absf(frame.x.dot(n)) * half.x + absf(frame.y.dot(n)) * half.y
