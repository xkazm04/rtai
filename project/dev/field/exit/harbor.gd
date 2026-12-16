extends RefCounted
## Low freight barges and rough rock spurs break up the water between terminals.
const FOAM := Color("a6f6ed")
const TEAL := Color("3ec0d0")
const ICE := Color("eff6ff")
const BLUE := Color("1f4471")
const BEAM := Color("ffc132")
const RUST := Color("ee7131")
const SAGE := Color("6ba435")


func barge() -> Mesh:
	var a := ExitCast04.new()
	a.box(Vector3(0, .466, 0), Vector3(10.43, 2.218, 28.27), RUST, .95)
	a.box(Vector3(0, 2.161, 0), Vector3(11.04, 2.871, 29.03), BLUE, 1.614)
	a.box(Vector3(0, 3.664, 0), Vector3(11.12, .353, 29.25), ICE, 1.437)
	a.box(Vector3(0, 4.181, 10.971), Vector3(9.063, 4.56, 5.201), ICE, .751)
	a.box(Vector3(0, 6.937, 10.754), Vector3(8.291, 1.284, 5.346), BLUE, .471)
	a.box(Vector3(0, 7.725, 10.666), Vector3(9.401, .49, 6.01), ICE, .512)
	a.box(Vector3(2.997, 8.314, 11.021), Vector3(1.634, 2.371, 2.316), RUST, .218)
	a.drum(Vector3(-2.975, 9.212, 11.116), .106, 4.341, ICE)
	a.box(Vector3(-2.944, 10.144, 11.163), Vector3(2.569, .161, .283), ICE)
	for i: int in range(-1, 2):
		for z: int in range(-1, 2):
			var p := Vector3(i * 3.124, 4.801, z * 6.129 - 2.003)
			a.box(p, Vector3(3.022, 1.912, 5.961), RUST if i == z else BEAM)
			if (i + z) % 2 == 0:
				a.box(p + Vector3.UP * 2., Vector3(3.014, 1.912, 5.961), ICE if i == z else BLUE)
	for i: int in 18:
		var r := Basis(Vector3.UP, TAU * i / 18.)
		a.box(
			r * Vector3(0, .21, 1.) * Vector3(5.5, 1., 14.462),
			Vector3(4., .14, 3.26),
			TEAL,
			.363,
			r
		)
		a.box(
			r * Vector3(0, .264, 1.) * Vector3(5.61, 1., 14.5),
			Vector3(2.21, .074, 2.38),
			FOAM,
			.41,
			r
		)
	return a.finish()


func reef() -> Mesh:
	var a := ExitCast04.new()
	for i: int in 9:
		var angle: float = i * 2.39
		var sway: float = cos(i * 11.74)
		var rise: float = 6. + 5.37 * sway
		var r := Basis(Vector3.UP, angle)
		var p := r * Vector3(0, 0, i * 1.41)
		var k: Color = Color("bed0e5") if i % 3 == 0 else ICE
		var axes: Basis = r * Basis(Vector3.RIGHT, -.151 - .228 * sway)
		a.box(p, Vector3(6.11, rise * 2. + 3.7, 5.89), k, 1.951, axes)
		if i < 4:
			a.box(p + Vector3.UP * (rise + 1.482), Vector3(6.184, 2.17, 6.124), SAGE, 1.71, r)
			a.drum(p + Vector3.UP * (rise + 3.156), 2.156, 2.15, Color("92c941"), r)
		a.drum(p + Vector3.UP * .172, 6. + sway, .207, TEAL)
		a.drum(p + Vector3.UP * .284, 4. + sway, .184, FOAM)
	return a.finish()


func tower_base() -> Mesh:
	var a := ExitCast04.new()
	for i: int in 22:
		var angle: float = TAU * i / 22.
		var r := Basis(Vector3.UP, angle)
		var wide: float = 20. + 1.8 * cos(21.3 * i)
		var high: float = -9. + 4.126 * sin(11.7 * i)
		var p: Vector3 = r * Vector3(0, high, wide)
		var bias := Basis(Vector3.RIGHT, -.26 + .14 * sin(i * .774))
		var ink: Color = ICE if i % 4 != 3 else Color("b8c2de")
		a.box(p + Vector3.DOWN * 13., Vector3(6.7, 24., 5.73), ink, 1.331, r * bias)
		for j: int in 2:
			var top: Vector3 = p + Vector3.UP * (1.71 * sin(i * 1.39) - j * .47)
			a.box(top + Vector3.RIGHT * j * 1.1, Vector3(4.64, 2.75, 4.22), SAGE, 1.02, r)
			a.drum(top + Vector3.UP * 1.22, 1.375, 1.43, Color("93c52c"), r)
	return a.finish()
