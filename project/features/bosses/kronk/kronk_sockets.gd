class_name KronkSockets
extends RefCounted
## The two arm roots in the torso sheet's 320 px squares. Only the sockets
## travel. The ends still use the existing magnet and claw poses.
const HINGE: float = 267.0
const KEYS: Array[StringName] = [
	&"", &"brace", &"reach", &"rear", &"wind", &"broken", &"struck", &"recoil"
]
## Turret ring centres, five views of each drawing.
const RINGS: Array[Vector2] = [
	# walk
	Vector2(161, 144),
	Vector2(171, 142),
	Vector2(137, 145),
	Vector2(141, 152),
	Vector2(160, 158),
	# brace
	Vector2(159, 204),
	Vector2(141, 204),
	Vector2(120, 210),
	Vector2(133, 213),
	Vector2(161, 206),
	# reach
	Vector2(162, 175),
	Vector2(167, 176),
	Vector2(186, 176),
	Vector2(182, 180),
	Vector2(164, 182),
	# rear
	Vector2(160, 138),
	Vector2(133, 139),
	Vector2(96, 156),
	Vector2(133, 152),
	Vector2(161, 148),
	# wind
	Vector2(206, 169),
	Vector2(206, 167),
	Vector2(170, 164),
	Vector2(198, 179),
	Vector2(200, 180),
	# broken
	Vector2(144, 156),
	Vector2(140, 153),
	Vector2(137, 150),
	Vector2(133, 160),
	Vector2(143, 163),
	# struck
	Vector2(160, 192),
	Vector2(188, 192),
	Vector2(197, 196),
	Vector2(199, 193),
	Vector2(157, 187),
	# recoil
	Vector2(146, 167),
	Vector2(122, 167),
	Vector2(100, 167),
	Vector2(120, 167),
	Vector2(148, 168),
]
## Claw shoulder. Row height, width of the turn, skew and depth.
## Fitted to the pins within each silhouette as seen from both sides.
const SHOULDERS: Array[Vector4] = [
	Vector4(191, 63, 0, 19),  # walk
	Vector4(241, 59, 0, 19),  # brace
	Vector4(220, 54, 4, 19),  # reach
	Vector4(189, 58, -6, 15),  # rear
	Vector4(200, 26, 4, 19),  # wind
	Vector4(205, 58, 0, 19),  # broken
	Vector4(223, 53, -9, 19),  # struck
	Vector4(213, 34, -17, 15),  # recoil
]


static func pins(trunk: KronkTrunk, key: StringName, hip: Vector2, scale_px: float) -> Vector4:
	var row: int = maxi(KEYS.find(key), 0)
	var dir: Vector2 = trunk.facing
	var arm: Vector4 = SHOULDERS[row]
	var anchor: Vector2 = Vector2(160.0 + arm.y * dir.y + arm.z * dir.x, arm.x - arm.w * dir.x)
	var jib: Vector2 = _at(_ring(row, trunk), trunk, hip, scale_px)
	var claw: Vector2 = _at(anchor, trunk, hip, scale_px)
	return Vector4(jib.x, jib.y, claw.x, claw.y)


## Follow the yaw through the seam where the body mirrors (x = -0.3).
## On a hard wind the ring tips over, so its inland edge sits lower.
static func _ring(row: int, trunk: KronkTrunk) -> Vector2:
	var base: int = row * 5
	var turn: float = clampf((1.0 - trunk.facing.y) * 2.0, 0.0, 4.0)
	var low: int = mini(floori(turn), 3)
	var centre: Vector2 = RINGS[base + low].lerp(RINGS[base + low + 1], turn - low)
	centre.x = lerpf(320.0 - centre.x, centre.x, smoothstep(-0.8, 0.2, trunk.facing.x))
	var print_x: float = RINGS[base + trunk.view].x
	if trunk.flip:
		print_x = 320.0 - print_x
	# On a locked sweep the ring tips far out over one shoulder. The
	# turn interpolation can leave the pivot a full ring away from it.
	if trunk.fixed_aim and KEYS[row] == &"wind":
		centre.x = clampf(centre.x, print_x - 10.0, print_x + 10.0)
	centre.y += maxf(0.0, absf(centre.x - print_x) - 16.0) * 0.44
	return centre


static func _at(pixel: Vector2, trunk: KronkTrunk, hip: Vector2, scale_px: float) -> Vector2:
	var lean: Vector2 = trunk.lean_px * (1.0 - pixel.y / KronkTrunk.TORSO_CELL)
	pixel.y += (pixel.y - HINGE) * trunk.rise
	return hip + (pixel - KronkTrunk.TORSO_HIP) * scale_px + lean
