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
				s * (.571 + sin(f * 2.236) * .527), 1.847 + .464 * sin(f * PI), 1.072 - f * 1.651
			)
			var b := Basis(Vector3.BACK, s * (.311 + f * .391))
			oval(p, Vector3(.162, .143, .163), DARK_FUR if i % 2 else GOLD_FUR, b, 10)
			_locks(p, s, i)
	return finish()


func _locks(p: Vector3, s: float, i: int) -> void:
	for j: int in 14:
		var azimuth: float = (j / 13. - .39) * PI
		var orientation := Vector3(s * sin(azimuth), cos(azimuth), .312)
		var hash_a := sin(i * 72.631 + j * 3.761 + s * 3.931)
		var hash_b := cos(i * 32.156 + j * 2.623 + s * 7.921)
		orientation += Vector3(.195 * hash_a, .136 * hash_b, .073 * hash_b)
		var root := p + orientation * .117
		var flow := orientation * .221 + Vector3(s * .078, -.246 + .078 * hash_a, .103)
		var hue := GOLD_FUR.lerp(CREST, .473 + .452 * hash_b)
		if hash_a > .469:
			hue = hue.lerp(TIP, .58)
		elif hash_b < -.765:
			hue = hue.lerp(DARK_FUR, .716)
		_tuft(root, flow, .051 + .018 * hash_b, hue)


func _tuft(p: Vector3, flow: Vector3, r: float, hue: Color) -> void:
	var turn := Basis(Quaternion(Vector3.UP, flow.normalized()))
	var middle := p + flow * .443 + Vector3.UP * .049
	var last := turn.z
	for k: int in range(1, 6):
		var t: float = k * TAU / 5.
		var dir := turn.z * cos(t) + turn.x * sin(t)
		var a := p + last * r
		var b := p + dir * r
		var c := middle + dir * r * .681
		var d := middle + last * r * .681
		var n := (last + turn.y * .231).normalized()
		var m := (dir + turn.y * .231).normalized()
		_surface.set_color(hue.darkened(.171).srgb_to_linear())
		quad(a, b, c, d, [last, dir, m, n])
		_surface.set_color(hue.srgb_to_linear())
		point(d, n)
		point(p + flow, turn.y)
		point(c, m)
		last = dir
