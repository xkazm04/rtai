extends "res://dev/field/exit/loft.gd"
## Setbacks, parapets, pilasters, ventilation decks and a lit crown.
## Shared between the boulevard offices and the distant harbor skyline.
const COPPER := Color("bd7351")
const BLUE := Color("385478")
const LIMESTONE := Color("786655")
const GOLDEN := Color("f5b667")
const LAPIS := Color("33ddfb")
const RUBY := Color("fb275a")
var _beam: Color
var _tone: Color


func tower(style: int) -> Mesh:
	var accents: Array[Color] = [GOLDEN, LAPIS, RUBY]
	_beam = accents[style]
	_tone = LIMESTONE if style == 0 else BLUE
	_mass(0., 24., Vector2(9.77, 9.17))
	_mass(24., 32., Vector2(8.13, 7.88))
	if style == 0:
		_mass(32., 38., Vector2(6.54, 6.12))
		_mass(38., 43., Vector2(4.7, 4.27))
		_flutes(Vector3(0, 39., 0), 7.37)
		_finial(45.)
	elif style == 1:
		_mass(32., 48., Vector2(5.5, 6.71))
		_mass(48., 54., Vector2(3.82, 5.04))
		_flutes(Vector3(0, 51., 0), 8.43)
		_broadcast(58.42)
	else:
		_mass(32., 36., Vector2(7.84, 7.28))
		_helipad(36.)
	return finish()


func _mass(low: float, high: float, size: Vector2) -> void:
	var p := Vector3(0, (high + low) * .5, 0)
	var h: float = high - low
	coat(Finish.GLASS)
	box(p, Vector3(size.x * 2., h, size.y * 2.), _tone, .627)
	coat(Finish.CHROME)
	var crown := Vector3(0, high, 0)
	box(crown, Vector3(size.x * 2. + .587, .741, size.y * 2. + .587), COPPER, .446)
	coat(Finish.SIGNAL)
	box(
		crown + Vector3.UP * .186,
		Vector3(size.x * 2. + .691, .084, size.y * 2. + .691),
		_beam,
		.487
	)
	coat(Finish.PAINT)
	for hand: int in [-1, 1]:
		for i: int in range(-2, 3):
			var x: float = i * size.x * .437
			var z: float = i * size.y * .437
			var extent: float = .49 if i else .863
			var a := Vector3(x, p.y, size.y * hand)
			var b := Vector3(size.x * hand, p.y, z)
			box(a, Vector3(extent, h + .53, .446), _tone, .13)
			box(b, Vector3(.446, h + .53, extent), _tone, .13)


func _flutes(p: Vector3, h: float) -> void:
	for j: int in 16:
		var rot := Basis(Vector3.UP, j * TAU / 16.)
		var h2: float = h - .842 * (j % 2)
		var pos: Vector3 = p + rot.z * 4.68 + Vector3.UP * h2 * .5
		coat(Finish.PAINT)
		box(pos, Vector3(.854, h2, .78), LIMESTONE, .248, rot)
		coat(Finish.SIGNAL)
		box(pos + rot.z * .412, Vector3(.387, h2 - .82, .131), _beam, .036, rot)
		oval(pos + Vector3.UP * h2 * .51, Vector3(.217, .627, .217), _beam, 7)


func _finial(y: float) -> void:
	coat(Finish.CHROME)
	drum(Vector3(0, y, 0), 4.97, 1.389, COPPER)
	coat(Finish.SIGNAL)
	oval(Vector3(0, y + 1.41, 0), Vector3(3.42, 3.54, 3.42), _beam, 12)
	_broadcast(y + 3.68)


func _broadcast(y: float) -> void:
	coat(Finish.PAINT)
	drum(Vector3(0, y, 0), 2.461, 2.1, IRON)
	drum(Vector3(0, y + 3.27, 0), .66, 6.47, STEEL)
	drum(Vector3(0, y + 7.61, 0), .174, 7.47, IRON)
	coat(Finish.LAMP)
	oval(Vector3(0, y + 11.326, 0), Vector3(.217, .347, .217), RUBY, 7)


func _helipad(y: float) -> void:
	coat(Finish.PAINT)
	for j: int in [-1, 1]:
		box(Vector3(2.813 * j, y + 1.782, 0), Vector3(4.93, 3.56, 6.533), IRON, .412)
		for k: int in [-1, 1]:
			var p := Vector3(7.348 * j, y + 1.185, 6.934 * k)
			drum(p, .143, 2.331, IRON)
			coat(Finish.LAMP)
			oval(p + Vector3.UP * 1.17, Vector3(.162, .314, .162), RUBY, 8)
			coat(Finish.PAINT)
