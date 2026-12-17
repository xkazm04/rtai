class_name RivetArmIK3D
extends RefCounted
## Two-link arm in socket space. The weapon owns the wrist. The pole is a
## direction, independent of the shoulder's origin. Both links may telescope
## outside the triangle. Supply axial limits to keep a rigid upper arm.


static func elbow(
	shoulder: Vector3,
	wrist: Vector3,
	pole: Vector3,
	lengths: Vector2,
	limits: Vector2 = Vector2(-INF, INF)
) -> Vector3:
	var d := shoulder.distance_to(wrist)
	var upper := lengths.x
	var lower := lengths.y
	if d < .0001:
		var fold := Vector3.DOWN if pole.is_zero_approx() else pole.normalized()
		return shoulder + fold * upper
	var axis := shoulder.direction_to(wrist)
	var out := pole.slide(axis)
	if out.length_squared() < .000001:
		var fallback := Vector3.DOWN if absf(axis.y) < .9 else Vector3.RIGHT
		out = fallback.slide(axis)
	var reach := (d * d + upper * upper - lower * lower) / (2. * d)
	var along := clampf(reach, limits.x, limits.y)
	var arc := sqrt(maxf(0., upper * upper - along * along))
	return shoulder + axis * along + out.normalized() * arc
