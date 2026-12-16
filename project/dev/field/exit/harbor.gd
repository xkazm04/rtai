extends RefCounted
## Cargo stacks and wake form one silhouette under the viaduct.
const FOAM := Color("a6f6ed")
const TEAL := Color("3ec0d0")
const ICE := Color("eff6ff")
const BLUE := Color("1f4471")
const BEAM := Color("ffc132")
const RUST := Color("ee7131")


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
