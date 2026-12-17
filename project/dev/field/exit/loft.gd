extends "res://dev/boss3d/examples/kiln_mesh.gd"
## Sweep cross sections into a smooth indexed skin. The first UV set runs
## along the surface. UV2 selects a finish within one draw per moving part.

enum Finish { PAINT, RUBBER, CHROME, GLASS, SIGNAL, ENAMEL, LIVERY, LEATHER, LAMP, FELT, TRIM }


func coat(kind: Finish) -> void:
	_surface.set_uv2(Vector2(float(kind), 0.))
	_surface.set_uv(Vector2.ZERO)


func skin(
	rows: Array[PackedVector3Array], tint: Color, loop: bool = false, flip: bool = false
) -> void:
	_surface.set_color(tint.srgb_to_linear())
	var count: int = rows.size()
	var previous := PackedVector3Array()
	for i: int in count:
		var normals: PackedVector3Array = _normals(rows, i, loop, flip)
		if i > 0:
			_strip(
				rows[i - 1],
				rows[i],
				previous,
				normals,
				Vector4((i - 1.) / (count - 1.), i / (count - 1.), float(loop), float(flip))
			)
		previous = normals
	_surface.set_uv(Vector2.ZERO)


func _normals(
	rows: Array[PackedVector3Array], i: int, loop: bool, flip: bool
) -> PackedVector3Array:
	var ring: PackedVector3Array = rows[i]
	var n: int = ring.size()
	var low: PackedVector3Array = rows[maxi(0, i - 1)]
	var high: PackedVector3Array = rows[mini(rows.size() - 1, i + 1)]
	var normals := PackedVector3Array()
	for j: int in n:
		var before: int = (j + n - 1) % n if loop else maxi(0, j - 1)
		var after: int = (j + 1) % n if loop else mini(n - 1, j + 1)
		var normal: Vector3 = (ring[after] - ring[before]).cross(high[j] - low[j]).normalized()
		@warning_ignore("return_value_discarded")
		normals.append(-normal if flip else normal)
	return normals


func _strip(
	a: PackedVector3Array,
	b: PackedVector3Array,
	low: PackedVector3Array,
	high: PackedVector3Array,
	uv: Vector4
) -> void:
	var n: int = a.size()
	var steps: int = n if uv.z else n - 1
	for j: int in steps:
		var k: int = (j + 1) % n
		var u: float = float(j) / steps
		var v: float = float(j + 1) / steps
		_vertex(a[j], low[j], u, uv.x)
		if uv.w:
			_vertex(a[k], low[k], v, uv.x)
			_vertex(b[j], high[j], u, uv.y)
		else:
			_vertex(b[j], high[j], u, uv.y)
			_vertex(a[k], low[k], v, uv.x)
		_vertex(b[k], high[k], v, uv.y)
		if uv.w:
			_vertex(b[j], high[j], u, uv.y)
			_vertex(a[k], low[k], v, uv.x)
		else:
			_vertex(a[k], low[k], v, uv.x)
			_vertex(b[j], high[j], u, uv.y)


func _vertex(pos: Vector3, normal: Vector3, u: float, v: float) -> void:
	_surface.set_normal(normal)
	_surface.set_uv(Vector2(u, v))
	_surface.add_vertex(pos)


func pipe(path: PackedVector3Array, radius: float, tint: Color, detail: int = 6) -> void:
	var rows: Array[PackedVector3Array] = []
	var heading: Vector3 = path[0].direction_to(path[1])
	var ref: Vector3 = Vector3.UP if absf(heading.y) < .83 else Vector3.RIGHT
	for j: int in path.size():
		var a: Vector3 = path[maxi(0, j - 1)]
		var b: Vector3 = path[mini(path.size() - 1, j + 1)]
		heading = a.direction_to(b)
		var right: Vector3 = ref.cross(heading).normalized()
		ref = heading.cross(right)
		var ring := PackedVector3Array()
		for i: int in detail:
			var angle: float = i * TAU / detail
			@warning_ignore("return_value_discarded")
			ring.append(path[j] + radius * (cos(angle) * right + sin(angle) * ref))
		rows.append(ring)
	skin(rows, tint, true)


func oval(
	p: Vector3, radius: Vector3, tint: Color, detail: int = 10, basis: Basis = Basis.IDENTITY
) -> void:
	var rows: Array[PackedVector3Array] = []
	var count: int = maxi(4, ceili(detail * .625))
	for j: int in count + 1:
		var latitude: float = (float(j) / count - .5) * 3.121
		var rim := PackedVector3Array()
		for i: int in detail:
			var a: float = i * TAU / detail
			var n := Vector3(sin(a) * cos(latitude), sin(latitude), cos(a) * cos(latitude))
			@warning_ignore("return_value_discarded")
			rim.append(p + basis * (radius * n))
		rows.append(rim)
	skin(rows, tint, true)
