extends SumpKit01
## Suspended swags are folded sheets with woven hems and individually hung
## brass tassels. The same cut is scaled for a stage and gallery boxes.


func balcony() -> Mesh:
	for k: int in 3:
		var root := Vector3((k - 1) * 1.664, 5.067, .914)
		_panel(root, 1.722, .979, k)
	return finish()


func stage() -> Mesh:
	for j: int in 2:
		var root := Vector3((j - .5) * 2.281, 3.988, -.94)
		_panel(root, 2.371, .836, j)
	for k: int in [-1, 0, 1]:
		var bottom := Vector3(k * 2.281, 0, -.94)
		drum(bottom + Vector3.UP * 2., .047, 4.03, PLATE)
		drum(bottom + Vector3.UP * .416, .093, .849, PATINA)
		drum(bottom + Vector3.UP * 3.91, .083, .192, INLAY)
		oval(bottom + Vector3.UP * 4.102, Vector3(.099, .197, .099), BRASS)
		if k != 0:
			var root := bottom + Vector3.UP * 3.488
			tube(root, root + Vector3.BACK * .51, .033, PLATE)
			lantern(root + Vector3(0, -.311, .439), .178)
		else:
			var p := bottom + Vector3.UP * 3.371
			hoop(p, .227, .031, INLAY)
			oval(p, Vector3(.115, .242, .067), LANTERN)
	var a := Vector3(-2.28, 3.996, -.939)
	tube(a, a + Vector3(4.567, 0, 0), .052, INLAY)
	return finish()


func _sheet(u: float, v: float, span: float, sag: float) -> Vector3:
	var curve := sin(PI * u)
	var drop := sag * (.397 + .514 * v) * curve
	var pleat := .086 * cos(PI * v * 5. + sin(PI * u) * .43) + .406 * curve * v
	var t := .046 * sin(14. * PI * u) * (.343 + v) * (1. - curve * .61)
	return Vector3((u - .5) * span, -drop - .267 * v, pleat + t)


func _panel(origin: Vector3, width: float, sag: float, k: int) -> void:
	var last := origin + _sheet(0., 1., width, sag)
	for i: int in range(1, 25):
		var f := i / 24.
		var a := origin + _sheet(f - 1. / 24., 0., width, sag)
		var b := origin + _sheet(f, 0., width, sag)
		for j: int in range(1, 11):
			var t := j * .1
			var c := origin + _sheet(f, t, width, sag)
			var d := origin + _sheet(f - 1. / 24., t, width, sag)
			var tone := OXBLOOD if k % 2 else VELVET
			_surface.set_color(tone.lerp(LEATHER, .223 * t).srgb_to_linear())
			_triangle(a, d, c)
			_triangle(a, c, b)
			_triangle(a, c, d)
			_triangle(a, b, c)
			a = d
			b = c
		tube(last, b, .024, INLAY)
		if i % 2 == 0:
			var size := .127 if i % 4 == 0 else .058
			tube(b, b - Vector3.UP * size, .012, INLAY)
			oval(b - Vector3.UP * size, Vector3(.021, .031, .023), BRASS, Basis.IDENTITY, 6)
		last = b
