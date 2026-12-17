extends "res://dev/field/exit/loft.gd"
## Printed silk hangs between two bronze rails, with a shallow curve
## and weighted corners. The sign of a panel number selects the street side.
const SITES := {
	16: -1,
	58: 2,
	128: -4,
	254: 1,
	352: -3,
	450: 4,
	534: -2,
	674: 3,
	772: -4,
	912: 2,
	1024: -1,
	1596: 2,
	1694: -3,
	1778: 1,
	1918: -4,
	2044: 3,
	2142: 1,
	2254: -2,
	2380: 4,
	2520: -1,
	2618: 3,
	2702: -4
}


func silk() -> Mesh:
	var rows: Array[PackedVector3Array] = []
	coat(Finish.FELT)
	for i: int in 25:
		var v: float = i / 24.
		var row := PackedVector3Array()
		for j: int in 19:
			var u: float = j / 18.
			var bulge: float = sin(v * PI) * (.613 + .11 * sin(u * 11.74))
			var point := Vector3(5.36 * (u - .5), 12.8 * (v - .5), bulge)
			@warning_ignore("return_value_discarded")
			row.append(point)
		rows.append(row)
	skin(rows, Color.WHITE)
	coat(Finish.CHROME)
	for side: int in [-1, 1]:
		var y: float = side * 6.41
		var p := Vector3(0, y, -.04)
		drum(p, .147, 6.17, IRON, AXLE)
		for edge: int in [-1, 1]:
			var x: float = 2.921 * edge
			oval(p + Vector3.RIGHT * x, Vector3(.171, .287, .217), GOLD, 9)
			pipe([Vector3(x, y, -.097), Vector3(x, y, -4.47)], .096, IRON)
			drum(Vector3(x, y, .129), .092, .261, GLOW, FACE)
	coat(Finish.PAINT)
	for i: int in range(-9, 10):
		var x: float = i * .276
		var a := Vector3(x, -6.47, 0)
		var b := Vector3(x + .123, -7.176 + .239 * absf(x), .094)
		var c := Vector3(x - .161, -6.47, 0)
		_surface.set_color((GOLD if i % 2 else RUST).srgb_to_linear())
		_triangle(a, c, b)
	return finish()


static func hang(section: Node3D, s: int, side: int, mesh: Mesh, art: Material) -> void:
	var face: int = SITES.get(s, 0)
	if not face or signi(face) != side:
		return
	var piece := ExitCast04.mount(section, mesh, art)
	var index: int = absi(face) - 1
	piece.position = Vector3(side * 10.966, 10.43, 1.58)
	piece.rotation.y = -side * (.946 + .09 * cos(s * 3.1))
	piece.set_instance_shader_parameter(&"panel", float(index))
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
