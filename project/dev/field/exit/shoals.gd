extends "res://dev/field/exit/cast.gd"
## Irregular limestone spurs, seams and foliage crowns in a single mesh per islet.
const CHALK := Color("fbefe0")
const ICE := Color("bdc8e0")
const SLIP := Color("7a92b1")
const LEAF := Color("94be2c")
const PINE := Color("48852c")
const SEAM := Color("29575a")
const GLINT := Color("bcdc39")
const FOAM := Color("bcfff7")


func island() -> Mesh:
	drum(Vector3(0, -14, 0), 17., 25., SLIP)
	drum(Vector3(0, -1.7, 0), 17.84, .77, NAVY)
	drum(Vector3(0, -.699, 0), 18.713, 1.379, ENAMEL)
	for i: int in 23:
		var theta: float = i * TAU / 23.
		var dir := Vector3(sin(theta), 0, cos(theta))
		var ledge: float = -2.42 + 1.24 * sin(i * 8.46)
		var p := dir * (18.65 + sin(i * 31.7) * 1.48) + Vector3.UP * ledge
		_limestone(p, 3.8, 28., i)
		var base := p + dir * 3.48 + Vector3.DOWN * (3.46 + 4.3 * absf(sin(i * 3.427)))
		_limestone(base, 2.1 + absf(cos(i * 2.9)), 22., i + 11)
		if i % 4 != 2:
			_grove(p + dir * .82, 1. + .37 * cos(i * 12.23), i)
		if i % 3 == 0:
			_grove(base + Vector3.UP * .12, .72, i + 5)
	return finish()


func reef() -> Mesh:
	for i: int in 15:
		var theta: float = i * 2.39
		var r: float = sqrt(i) * 3.164
		var rise: float = 14. + 2.45 * sin(i * 2.005) - r * 1.1
		var p := Vector3(sin(theta) * r, rise, cos(theta) * r)
		_limestone(p, 3.9 - i * .082, rise + 4.3, i + 43)
		if i % 3 != 2:
			_grove(p, 1.2 - .038 * i, i)
		var shore := Vector3(p.x, .066, p.z)
		_lens(shore, Vector3(5.36, .097, 5.64), Color("33ced3"), i + 2)
		_lens(shore + Vector3.UP * .082, Vector3(4.44, .085, 4.52), FOAM, i + 3)
	return finish()


func _limestone(p: Vector3, r: float, h: float, pattern: int) -> void:
	var upper := _ring(p + Vector3.DOWN * .49, Vector2(r * .89, r), pattern, 8)
	var root := p + Vector3.DOWN * h
	var lower := _ring(root, Vector2(r * 1.368, r * 1.563), pattern + 3, 8)
	var lip := _ring(p, Vector2(r * .693, r * .836), pattern + 5, 8)
	for i: int in upper.size():
		var ink: Color = ICE.lerp(CHALK, .5 + .5 * sin(pattern + i * 1.748))
		_face(lower[i - 1], lower[i], upper[i], ink)
		_face(lower[i - 1], upper[i], upper[i - 1], ink.darkened(.096))
		_face(upper[i - 1], upper[i], lip[i], SEAM)
		_face(upper[i - 1], lip[i], lip[i - 1], PINE)
		_face(p + Vector3.UP * .43, lip[i - 1], lip[i], LEAF)
		if (i + pattern) % 3 == 0:
			var width: Vector3 = (upper[i] - upper[i - 1]) * .423
			var seam: Vector3 = upper[i - 1].lerp(upper[i], .521)
			var tip: Vector3 = seam.lerp(lower[i], .37) + seam.direction_to(p) * -.25
			_face(seam - width, seam + width, tip, SLIP)
			_face(seam - width, tip, seam + width, SLIP)


func _grove(p: Vector3, k: float, index: int) -> void:
	var scale: float = k * (1. + .187 * sin(index * 3.897))
	var top := p + Vector3(.32, 1.423, .2) * scale
	if index % 3 == 1:
		var raised := top + Vector3(.338, 1.717, .214) * scale
		tube(p, raised, .194 * scale, Color("3d4c50"))
		top = raised
	_lens(top + Vector3.DOWN * .59 * scale, Vector3(2.07, .984, 2.18) * scale, SEAM, index)
	for j: int in 6:
		var theta: float = j * TAU / 5. + index * 4.2
		var offset := Vector3(sin(theta), sin(j * 3.4) * .367, cos(theta)) * 1.68
		if j == 5:
			offset = Vector3.UP * 1.045
		var leaf: Color = PINE.lerp(LEAF, .66 + .31 * sin(theta * 1.345))
		var size := Vector3(1.43, 1.34, 1.538) * scale * (1. + .121 * cos(3.55 * j))
		var at := top + offset * scale
		_lens(at, size, leaf, index + j)
		if j % 2 == 1:
			_lens(at + Vector3(.46, .876, -.32) * scale, size * .626, GLINT, index + j + 5)


func _lens(p: Vector3, extent: Vector3, hue: Color, pattern: int) -> void:
	var axes := Vector2(extent.x, extent.z)
	var waist := _ring(p, axes, pattern, 7)
	var crown := _ring(p + Vector3.UP * extent.y * .69, axes * .685, pattern + 1, 7)
	var top := p + Vector3.UP * extent.y
	var foot := p + Vector3.DOWN * extent.y
	var mid: Color = hue.darkened(.132)
	for i: int in waist.size():
		_face(foot, waist[i], waist[i - 1], hue.lerp(SEAM, .47))
		_face(waist[i - 1], waist[i], crown[i], mid)
		_face(waist[i - 1], crown[i], crown[i - 1], hue)
		_face(top, crown[i - 1], crown[i], hue.lightened(.094))


func _ring(p: Vector3, r: Vector2, pattern: int, n: int) -> PackedVector3Array:
	var pts := PackedVector3Array()
	for i: int in n:
		var a: float = TAU * i / n + .163 * sin(pattern * 2.13 + i * 5.1)
		var k: float = .977 + .189 * sin(i * 7.41 - pattern * 2.34)
		@warning_ignore("return_value_discarded")
		pts.append(p + Vector3(r.x * sin(a), 0, r.y * cos(a)) * k)
	return pts


func _face(a: Vector3, b: Vector3, c: Vector3, shade: Color) -> void:
	_surface.set_color(shade.srgb_to_linear())
	_triangle(a, b, c)
