extends SumpKit01
## The casino's date palms grow in repurposed bronze tubs. The arched rachis
## carries paired, individually swept leaflets, not a single flat fan.

const BLADE: Array[Color] = [
	Color("1b5747"), Color("287458"), Color("114c49"), Color("237465"), Color("2d6654")
]
const MID := Color("628049")
const LEAF := Color("365935")
const PEACH := Color("cc5f1c")
const SOIL := Color("2a1c24")


func palm(variant: float) -> Mesh:
	var p := Vector3.ZERO
	_pot()
	p.y = .445
	for i: int in 18:
		var step := Vector3(.048 * sin(i * .238 + variant), .167, .013 * cos(i * .173 + variant))
		tube(p, p + step, .186 - .0031 * i, WOOD if i % 4 else PLATE)
		p += step
		var b := Basis(Vector3.RIGHT, .072 * sin(i * .547))
		oval(p, Vector3(.196 - .003 * i, .068, .196 - .003 * i), LEATHER if i % 2 else WOOD, b, 10)
	for i: int in 14:
		var dir := Basis(Vector3.UP, 2.4 * i)
		var upper := i / 13.
		var aim := dir.z * (1.711 + .406 * sin(i * 1.058 + variant) - upper * .631)
		var height := -.873 + .247 * cos(i * 2.39 + variant) + 2.277 * upper
		_frond(p, aim, height, i)
	for i: int in 3:
		var dir := Vector3.BACK.rotated(Vector3.UP, TAU * i / 3.)
		_dates(p, dir)
		var thread := p + dir * .431
		var lamp := thread - Vector3.UP * (.498 + .148 * sin(i * 1.13 + variant))
		tube(p, thread, .029, INLAY)
		tube(thread, lamp, .016, PLATE)
		lantern(lamp, .103)
	return finish()


func _pot() -> void:
	drum(Vector3.UP * .11, .466, .21, PLATE)
	drum(Vector3.UP * .229, .406, .193, PATINA)
	oval(Vector3.UP * .391, Vector3(.492, .242, .492), BOTTLE, Basis.IDENTITY, 20)
	drum(Vector3.UP * .537, .472, .121, INLAY)
	drum(Vector3.UP * .562, .485, .068, PATINA)
	drum(Vector3.UP * .596, .382, .037, SOIL)
	for i: int in 16:
		var b := Basis(Vector3.UP, TAU * i / 16.)
		var p := b.z * .461 + Vector3.UP * .386
		oval(p, Vector3(.034, .117, .037), INLAY, b, 8)
		if i % 4:
			oval(
				p - b.z * .123 + Vector3.UP * .223,
				Vector3(.092, .036, .089),
				MINT.darkened(.72),
				b,
				8
			)


func _dates(p: Vector3, dir: Vector3) -> void:
	var center := p + dir * .193 - Vector3.UP * .174
	for j: int in 9:
		var d := dir.rotated(Vector3.UP, j * 2.4)
		var fruit := center + d * .089 - Vector3.UP * (j * .041)
		var b := Basis(Quaternion(Vector3.UP, (Vector3.UP - dir * .391).normalized()))
		oval(fruit, Vector3(.061, .108, .073), PEACH if j % 3 else HONEY, b, 8)


func _curve(p: Vector3, aim: Vector3, h: float, f: float) -> Vector3:
	return p + aim * f + Vector3.UP * ((3.417 * (1. - f) + h) * f)


func _frond(p: Vector3, aim: Vector3, h: float, seed_index: int) -> void:
	var previous := p
	var side := Vector3.UP.cross(aim.normalized())
	var green := BLADE[seed_index % BLADE.size()]
	var tip := .129 + .103 * sin(float(seed_index))
	for j: int in range(1, 18):
		var f := j / 17.
		var point_a := _curve(p, aim, h, f)
		tube(previous, point_a, .023 * (1.12 - f), LEAF if j < 8 else MID)
		var spread := (.031 + .227 * sin(f * PI)) * (1. - h * .104)
		for hand: float in [-1., 1.]:
			var shade := green.lerp(MID, .18 * absf(sin(seed_index + f * 7.)))
			var span := side * hand * spread
			var drop := Vector3.DOWN * (spread * .91 + .052 * sin(f * 15. + hand))
			var sweep := aim.normalized() * spread * (.841 + f + tip)
			_leaf(previous, point_a, span + sweep, drop, shade)
		previous = point_a


func _leaf(from: Vector3, to: Vector3, span: Vector3, drop: Vector3, tone: Color) -> void:
	var delta := to - from
	var a := from
	var b := to
	for k: int in range(1, 4):
		var q := k / 3.
		var c := to + span * q + drop * q * q
		var d := c - delta * (1. - .874 * q * q)
		var n := delta.cross(c - b).normalized()
		if n.y < 0:
			n = -n
		var m := (n + Vector3.UP * .358).normalized()
		_surface.set_color(tone.lerp(MID, q * .155).srgb_to_linear())
		if delta.cross(c - b).y < 0:
			quad(d, c, b, a, [n, n, m, m])
			quad(a, b, c, d, [-m, -m, -n, -n])
		else:
			quad(a, b, c, d, [m, m, n, n])
			quad(d, c, b, a, [-n, -n, -m, -m])
		a = d
		b = c
