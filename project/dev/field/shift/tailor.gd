extends SumpKit01
## Elliptical sections describe the rolled linen, neck and jaw of the staff.
## Radii are local to the section axis. Offset follows the bend of the spine.
const BOOT := Color("38222b")
const HAIR := Color("301820")
const GLOSS := Color("603129")
const LINEN := Color("e4c198")
const CUFF := Color("fff0cc")
const SHIRT := Color("bea18b")
const APRON := Color("184445")
const SEAM := Color("4a8573")
const SKIN := Color("c47756")
const LIGHT := Color("e4a77a")


# Vector4 holds height, side radius, front radius and forward offset.
func loft(
	base: Vector3, axes: Basis, profile: Array[Vector4], tone: Color, pleat: float = 0.
) -> void:
	var shape: Array[PackedVector3Array] = []
	var normal: Array[PackedVector3Array] = []
	for row: int in profile.size():
		var ring := PackedVector3Array()
		var section := profile[row]
		for k: int in 24:
			var t: float = k * TAU / 24.
			var wrinkle := 1. + pleat * sin(t * 8. + section.x * 4.74)
			var pos := Vector3(
				sin(t) * section.y * wrinkle, section.x, cos(t) * section.z * wrinkle + section.w
			)
			@warning_ignore("return_value_discarded")
			ring.append(base + axes * pos)
		shape.append(ring)
	for row: int in profile.size():
		var gradients := PackedVector3Array()
		var prev := shape[maxi(0, row - 1)]
		var next := shape[mini(shape.size() - 1, row + 1)]
		for k: int in 24:
			var edge := shape[row][(k + 1) % 24] - shape[row][(k + 23) % 24]
			@warning_ignore("return_value_discarded")
			gradients.append(edge.cross(next[k] - prev[k]).normalized())
		normal.append(gradients)
	_surface.set_color(tone.srgb_to_linear())
	for row: int in range(1, profile.size()):
		_band(shape[row - 1], shape[row], normal[row - 1], normal[row])
	for k: int in 24:
		var j := (k + 1) % 24
		_triangle(base + axes * Vector3(0, profile[0].x, profile[0].w), shape[0][j], shape[0][k])
		_triangle(
			base + axes * Vector3(0, profile[-1].x, profile[-1].w), shape[-1][k], shape[-1][j]
		)


func _band(
	a: PackedVector3Array, b: PackedVector3Array, n: PackedVector3Array, m: PackedVector3Array
) -> void:
	for k: int in 24:
		var j := (k + 1) % 24
		quad(a[k], a[j], b[j], b[k], [n[k], n[j], m[j], m[k]])


func sleeve(a: Vector3, b: Vector3, tone: Color, widths: Array[float]) -> void:
	var axis := Basis(Quaternion(Vector3.UP, a.direction_to(b)))
	var profile: Array[Vector4] = []
	for i: int in widths.size():
		var f := float(i) / (widths.size() - 1)
		profile.append(Vector4(a.distance_to(b) * f, widths[i], widths[i] * .917, 0))
	loft(a, axis, profile, tone, .022)
