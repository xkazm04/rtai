extends "lathe.gd"
## Lofts padded and armoured sections between wrist, palm and knuckles.
## Each row describes its position along X, half-width, depth and offset
## from the middle surface. The two sides of the glove share these seams.

const RAYS := 24


func glove(outline: Array[Vector4], paint: Color, curve: float) -> void:
	_surface.set_color(paint.srgb_to_linear())
	var prev: PackedVector3Array
	var normals: PackedVector3Array
	for j: int in outline.size():
		var a := outline[j]
		var d := outline[mini(j + 1, outline.size() - 1)] - outline[maxi(j - 1, 0)]
		var ring := PackedVector3Array()
		var out := PackedVector3Array()
		for i: int in RAYS:
			var u := _super(i * TAU / RAYS, curve)
			var tangent := Vector3(d.x, u.x * d.y, u.y * d.z + d.w)
			var across := _super((i + 1) * TAU / RAYS, curve) - _super((i - 1) * TAU / RAYS, curve)
			var side := Vector3(.0, across.x * a.y, across.y * a.z)
			@warning_ignore("return_value_discarded")
			out.append(tangent.cross(side).normalized())
			@warning_ignore("return_value_discarded")
			ring.append(Vector3(a.x, u.x * a.y, u.y * a.z + a.w))
		if j > 0:
			_strip(prev, ring, normals, out)
		prev = ring
		normals = out


func _super(theta: float, curve: float) -> Vector2:
	var pair := Vector2(sin(theta), cos(theta))
	return pair.sign() * Vector2(pow(absf(pair.x), curve), pow(absf(pair.y), curve))


func _strip(
	a: PackedVector3Array, b: PackedVector3Array, n: PackedVector3Array, m: PackedVector3Array
) -> void:
	for i: int in RAYS:
		_surface.set_normal(n[i - 1])
		_surface.add_vertex(a[i - 1])
		_surface.set_normal(m[i])
		_surface.add_vertex(b[i])
		_surface.set_normal(m[i - 1])
		_surface.add_vertex(b[i - 1])
		_surface.set_normal(n[i - 1])
		_surface.add_vertex(a[i - 1])
		_surface.set_normal(n[i])
		_surface.add_vertex(a[i])
		_surface.set_normal(m[i])
		_surface.add_vertex(b[i])
