extends SumpKit01
## The Don's stole has a dense dark nap and longer guard hairs. Clusters of
## cream, ochre and rust trace the curve from his lapel over each shoulder.
const DARK_FUR := Color("75412e")
const GOLD_FUR := Color("d18a53")
const CREST := Color("f6c995")
const TIP := Color("fff3dc")


func stole() -> Mesh:
	for s: float in [-1., 1.]:
		for i: int in 18:
			var f := i / 17.
			var p := Vector3(
				s * (.571 + sin(f * 2.236) * .527),
				1.847 + .464 * sin(f * PI),
				1.072 - f * 1.651 + .031 * sin(i * 5.717)
			)
			var b := Basis(Vector3.BACK, s * (.311 + f * .391))
			oval(p, Vector3(.162, .143, .163), DARK_FUR if i % 2 else GOLD_FUR, b, 10)
			_locks(p, s, i)
	return finish()


func _locks(p: Vector3, s: float, i: int) -> void:
	for j: int in 21:
		var azimuth: float = (j / 20. - .403 + .061 * sin(i * 5.851 + j)) * PI
		var orientation := Vector3(s * sin(azimuth), cos(azimuth), .312)
		var hash_a := sin(i * 72.631 + j * 3.761 + s * 3.931)
		var hash_b := cos(i * 32.156 + j * 2.623 + s * 7.921)
		orientation += Vector3(.195 * hash_a, .136 * hash_b, .073 * hash_b)
		var root := p + orientation * .107
		var flow := (
			orientation * (.187 + .052 * hash_b) + Vector3(s * .064, -.239 + .103 * hash_a, .147)
		)
		var hue := GOLD_FUR.lerp(CREST, .473 + .452 * hash_b)
		if hash_a > .469:
			hue = hue.lerp(TIP, .58)
		elif hash_b < -.765:
			hue = hue.lerp(DARK_FUR, .716)
		_tuft(root, flow, .042 + .011 * hash_b, hue)
		_fringe(root, flow, hue, hash_a)


func _tuft(p: Vector3, flow: Vector3, r: float, hue: Color) -> void:
	var turn := Basis(Quaternion(Vector3.UP, flow.normalized()))
	var middle := p + flow * .458 + Vector3.UP * .041
	var last := turn.z
	for k: int in range(1, 6):
		var t: float = k * TAU / 5.
		var dir := turn.z * cos(t) + turn.x * sin(t)
		var a := p + last * r
		var b := p + dir * r
		var c := middle + dir * r * .541
		var d := middle + last * r * .541
		var n := (last + turn.y * .231).normalized()
		var m := (dir + turn.y * .231).normalized()
		_surface.set_color(hue.darkened(.171).srgb_to_linear())
		quad(a, b, c, d, [last, dir, m, n])
		_surface.set_color(hue.srgb_to_linear())
		point(d, n)
		point(p + flow, turn.y)
		point(c, m)
		last = dir


# Loose guard hairs have a brighter convex edge than the underlying dense coat.
func _fringe(root: Vector3, flow: Vector3, hue: Color, phase: float) -> void:
	var turn := Basis(Quaternion(Vector3.UP, flow.normalized()))
	for k: int in 6:
		var az := k * TAU / 6. + phase * .431
		var n := turn.x * sin(az) + turn.z * cos(az)
		var x := turn.y.cross(n) * .014
		var p := root + n * .035
		var bend := x * (1.971 * cos(phase + k * 1.713))
		var a := p + flow * .485 + n * .023 + Vector3.UP * .053 + bend
		var v := p + flow * (1.031 + .091 * sin(phase + k)) + bend * 1.317
		var normal := (n + turn.y * .274).normalized()
		_surface.set_color(hue.darkened(.213).srgb_to_linear())
		quad(p - x, p + x, a + .6 * x, a - .6 * x, [n, n, normal, normal])
		_surface.set_color(hue.lerp(TIP, .361).srgb_to_linear())
		point(a - .6 * x, normal)
		point(v, normal)
		point(a + .6 * x, normal)
