extends "res://dev/field/exit/loft.gd"
## Thirty-metre-radius observation wheel. Each gondola stays upright
## while the rim rotates about the axle.
const BONE := Color("a08776")
const ROSE := Color("ffbc7a")
const JADE := Color("8efef9")


func wheel() -> Mesh:
	coat(Finish.PAINT)
	for side: int in [-1, 1]:
		var z: float = side * 1.47
		_ring(Vector3(0, 0, z), 30.16, .306, BONE)
		_ring(Vector3(0, 0, z), 27.63, .213, STEEL)
		_ring(Vector3(0, 0, z * 1.19), 30.16, .171, ROSE)
		_ring(Vector3(0, 0, z * 1.13), 27.63, .141, JADE)
		_ring(Vector3(0, 0, z * 1.13), 8.17, .094, GLOW)
		for j: int in 24:
			var a: float = TAU * j / 24.
			var p := Vector3(cos(a), sin(a), 0.)
			var offset := Vector3(0, 0, z)
			pipe(PackedVector3Array([p * 2.7 + offset, p * 30.16 + offset]), .17, IRON)
			pipe(
				PackedVector3Array([p * 8.15 + offset * 1.13, p * 27.4 + offset * 1.13]),
				.154,
				JADE if j % 2 else ROSE
			)
			var q: Vector3 = p.rotated(Vector3.BACK, PI / 24.)
			pipe(PackedVector3Array([p * 27.63 + offset, q * 30.16 + offset]), .098, STEEL)
			oval(q * 27.63 + offset * 1.149, Vector3.ONE * .313, GLOW, 7)
			oval(p * 30.13 + offset * 1.149, Vector3.ONE * .394, GLOW, 7)
			if side == 1:
				pipe(PackedVector3Array([p * 30.16 + offset, p * 30.16 - offset]), .171, IRON)
	drum(Vector3.ZERO, 3.54, 8.81, INK, FACE)
	for side: int in [-1, 1]:
		drum(Vector3(0, 0, 4.27 * side), 2.947, .621, JADE, FACE)
		drum(Vector3(0, 0, 4.58 * side), 2.124, .71, INK, FACE)
		drum(Vector3(0, 0, 4.992 * side), 1.476, .311, ROSE, FACE)
	return finish()


func _ring(center: Vector3, r: float, width: float, tint: Color) -> void:
	var line := PackedVector3Array()
	for i: int in 97:
		var theta: float = TAU * i / 96.
		@warning_ignore("return_value_discarded")
		line.append(center + Vector3(cos(theta), sin(theta), 0.) * r)
	pipe(line, width, tint)


func carriage() -> Mesh:
	coat(Finish.PAINT)
	oval(Vector3(0, -2.636, 0), Vector3(1.63, 1.882, 1.15), DARK, 10)
	for side: int in [-1, 1]:
		var y: float = -2.626 + side * .902
		oval(Vector3(0, y, 0), Vector3(1.837, .722, 1.326), ROSE, 10)
		drum(Vector3(0, y, 0), 1.765, .127, GOLD)
		for j: int in [-1, 0, 1]:
			var p := Vector3(1.01 * j, -2.603, side * (1.133 - .253 * absf(j)))
			oval(p, Vector3(.442, .664, .13), GLOW if j else JADE, 7)
		pipe(PackedVector3Array([Vector3.ZERO, Vector3(side, -1.876, 0)]), .137, BONE)
	return finish()


func axle() -> Mesh:
	coat(Finish.PAINT)
	for z: int in [-3, 3]:
		for side: int in [-1, 1]:
			var top := Vector3(0, 0, z)
			var base := Vector3(side * 14.77, -41., z * 1.63)
			pipe(PackedVector3Array([top, base]), 1.227, INK)
			var offset := Vector3(.81 * side, 0, z * .358)
			pipe(PackedVector3Array([top + offset, base + offset]), .158, JADE)
			for i: int in 11:
				var p: Vector3 = top.lerp(base, (i + 1.) / 12.)
				oval(p + offset, Vector3.ONE * .311, GLOW, 7)
	box(Vector3(0, -37., 0), Vector3(37.24, 2.4, 19.36), IRON, .311)
	box(Vector3(0, -36., 0), Vector3(37.46, .267, 19.71), ROSE)
	return finish()
