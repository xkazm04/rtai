class_name TorqueWaysOut
extends RefCounted
## The ways that walls, props and cars leave Rivet from a spot to the middle of the street
## (TorquePin): a straight leg off the spot, then one on toward the middle. Each is three points.

const RAYS: int = 16
## The first leg's lengths, and how far on toward the middle the second is looked at.
const LEGS_M: Array[float] = [1.4, 2.6]
const ON_M: float = 3.0
## Pressed into a corner he touches a wall whichever way he looks: then from a small step aside.
const ASIDE_M: Array[float] = [0.15, 0.35]
const ASIDES: int = 8


## The ways off `at` for a body of radius `r`. None beside nothing: on the open street there is
## nothing for Torque to shut.
static func of(
	walls: ArenaWalls, ground: Rect2, at: Vector2, r: float
) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var wide: float = LEGS_M[-1] + ON_M + r
	var near: Array[Rect2] = walls.solids().filter(
		func(b: Rect2) -> bool: return b.grow(wide).has_point(at)
	)
	if not near.any(func(b: Rect2) -> bool: return b.grow(LEGS_M[-1]).has_point(at)):
		return out
	out = _from(near, ground, at, r)
	for i: int in ASIDES * ASIDE_M.size():
		if not out.is_empty():
			break
		var by: Vector2 = (
			at + Vector2.from_angle(TAU * i / ASIDES) * ASIDE_M[floori(float(i) / ASIDES)]
		)
		if not _walled(near, by, by, r):
			out = _from(near, ground, by, r)
	return out


## Is one of `ways` clear of a body at `at` by `room`? One that touches him already does not bar
## the way off it.
static func any_clear(ways: Array[PackedVector2Array], at: Vector2, room: float) -> bool:
	for way: PackedVector2Array in ways:
		var near: Vector2 = Geometry2D.get_closest_point_to_segment(at, way[0], way[1])
		if near != way[0] and near.distance_to(at) < room:
			continue
		if Geometry2D.get_closest_point_to_segment(at, way[1], way[2]).distance_to(at) >= room:
			return true
	return false


static func _from(
	near: Array[Rect2], ground: Rect2, at: Vector2, r: float
) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for i: int in RAYS:
		for m: float in LEGS_M:
			var off: Vector2 = at + Vector2.from_angle(TAU * i / RAYS) * m
			if _walled(near, at, off, r):
				break
			var mid: Vector2 = off.move_toward(_middle(ground, off), ON_M)
			if not _walled(near, off, mid, r):
				out.append(PackedVector2Array([at, off, mid]))
	return out


static func _walled(near: Array[Rect2], from: Vector2, to: Vector2, r: float) -> bool:
	for b: Rect2 in near:
		if TorqueGround.touches(b, from, to, r - TorqueGround.GRAZE_M):
			return true
	return false


## The floor's middle line, abreast of `at`.
static func _middle(ground: Rect2, at: Vector2) -> Vector2:
	var mid: Vector2 = ground.get_center()
	return Vector2(at.x, mid.y) if ground.size.x >= ground.size.y else Vector2(mid.x, at.y)
