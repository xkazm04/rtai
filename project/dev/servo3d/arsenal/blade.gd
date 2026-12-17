class_name ServoBlade3D
extends "res://dev/boss3d/examples/kiln_mesh.gd"
const BLUE := Color("0784b8")
const SKY := Color("63fcfc")
const BRASS := Color("fb942c")
const LINER := Color("0f1524")
const CHROME := Color("a6c1ca")


func finish_sword(moving: bool) -> ArrayMesh:
	if moving:
		_capacitor()
	else:
		_blade()
		_hilt()
	return finish()


func _hilt() -> void:
	drum(Vector3(0, 0, -.02), .073, .632, LINER, FACE)
	for i: int in 9:
		drum(Vector3(0, 0, -.307 + i * .067), .082, .031, INK, FACE)
	for i: float in [-.347, .241]:
		drum(Vector3(0, 0, i), .098, .071, GOLD, FACE)
	box(Vector3(0, 0, .298), Vector3(.174, .587, .121), LINER, .036)
	for s: float in [-1., 1.]:
		box(
			Vector3(0, .258 * s, .328),
			Vector3(.134, .107, .253),
			BRASS,
			.021,
			Basis(Vector3.RIGHT, -.41 * s)
		)
		drum(Vector3(.089 * s, 0, .295), .091, .028, CHROME, AXLE)
		drum(Vector3(.106 * s, 0, .295), .063, .026, SKY, AXLE)


func _blade() -> void:
	var spine: Array[Vector3] = [
		Vector3(.289, .173, -.111),
		Vector3(.586, .164, -.119),
		Vector3(1.54, .122, -.096),
		Vector3(1.93, .137, -.071),
		Vector3(2.24, .099, .098)
	]
	for i: int in range(1, spine.size()):
		var a: Vector3 = spine[i - 1]
		var b: Vector3 = spine[i]
		for side: float in [-1., 1.]:
			var edge: Array[Vector3] = [
				Vector3(0, .0, 1.),
				Vector3(.054 * side, .0, .77),
				Vector3(.062 * side, .0, .66),
				Vector3(.042 * side, .0, .38),
				Vector3(0, .0, 0.)
			]
			for j: int in 4:
				var tone: Color = [CHROME, SKY, BLUE, SKY][j]
				if side < 0:
					_rib(a, b, edge[j], edge[j + 1], tone)
				else:
					_rib(a, b, edge[j + 1], edge[j], tone)


func _rib(a: Vector3, b: Vector3, inner: Vector3, outer: Vector3, tone: Color) -> void:
	var points: PackedVector3Array = []
	for p: Vector3 in [a, b]:
		for strip: Vector3 in [inner, outer]:
			@warning_ignore("return_value_discarded")
			points.append(
				Vector3(strip.x * minf(1., (p.y - p.z) * 4.), lerpf(p.z, p.y, strip.z), p.x)
			)
	_surface.set_color(tone.srgb_to_linear())
	_triangle(points[0], points[1], points[3])
	_triangle(points[0], points[3], points[2])


func _capacitor() -> void:
	box(Vector3(0, .079, .657), Vector3(.128, .155, .681), LINER, .028)
	for i: int in 5:
		var tilt := Basis(Vector3.RIGHT, -.466)
		box(Vector3(0, .078, .468 + .105 * i), Vector3(.14, .104, .049), GOLD, .008, tilt)
