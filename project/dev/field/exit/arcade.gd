extends "res://dev/field/exit/loft.gd"
## Reusable street modules. Each storefront, balconies, windows, columns
## and canopy share one surface, with materials selected by UV2.
enum Fabric { BRASS, BRICK, BULB, SHOP, WINDOW, NEON, CANVAS }
const BRONZE := Color("92664e")
const TILE := Color("425073")
const SHADE := Color("23233d")
const LIGHT := Color("ffe6af")
const COPPER := Color("e9ab65")

var _sign: Color
var _rim: Color
var _style: int


func assemble(style: int, floors: int) -> ArrayMesh:
	_style = style
	var lamps: Array[Color] = [Color("ff613b"), Color("51dae9"), Color("ffbf5b"), Color("fc3177")]
	_sign = lamps[style]
	_rim = COPPER if style % 2 == 0 else TILE.lightened(.31)
	var peak: float = floors * 3.64 + 5.79
	_part(
		Vector3(0, peak * .5 - 2., -5.), Vector3(14.05, peak + 4., 10.), Color.WHITE, Fabric.BRICK
	)
	_part(Vector3(0, peak, .219), Vector3(14.37, .78, 1.35), SHADE)
	_neon(peak + .17, .922, .093, _sign)
	_shops()
	for i: int in floors:
		_terrace(i)
	if style == 0 or style == 2 and floors > 1:
		_porch()
	else:
		_ribs(peak)
	return finish()


func _shops() -> void:
	var count: int = 2 if _style == 3 else 3
	var width: float = 13.76 / count
	for j: int in count:
		var x: float = width * (j - (count - 1.) * .5)
		_pane(Vector3(x, 2.4, .08), Vector2(width - .075, 5.02), Fabric.SHOP, _style)
		for hand: int in [-1, 1]:
			var post := Vector3(x + hand * (width * .5 - .144), 2.29, .374)
			_part(post, Vector3(.32, 5.42, .746), SHADE)
			_part(post + Vector3.BACK * .391, Vector3(.069, 5.4, .072), _rim)
			_part(Vector3(x + hand * width * .235, 2.39, .154), Vector3(.069, 4.92, .133), BRONZE)
		_part(Vector3(x, 3.54, .257), Vector3(width, .103, .154), _rim)
		if _style != 1:
			_arch(Vector3(x, 3.32, .37), width * .474, 1.47, _rim)
	_part(Vector3(0, 4.98, .51), Vector3(14., .45, 1.176), SHADE)
	_neon(4.84, 1.11, .064, LIGHT)
	_neon(5.2, .776, .156, _sign)


func _arch(pos: Vector3, radius: float, h: float, hue: Color) -> void:
	var path := PackedVector3Array()
	for i: int in 15:
		var a: float = PI * i / 14.
		@warning_ignore("return_value_discarded")
		path.append(pos + Vector3(cos(a) * radius, sin(a) * h, 0.))
	_material(Fabric.BRASS)
	pipe(path, .091, hue, 5)


func _ribs(peak: float) -> void:
	for i: int in 4:
		var x: float = 4.56 * (i - 1.5)
		var relief: float = .25 if i % 3 else .85
		var p := Vector3(x, peak * .5, .53 + relief)
		_part(p, Vector3(.39, peak, .645), SHADE)
		_part(p + Vector3.BACK * .308, Vector3(.142, peak + .47, .141), _rim)
		_part(p + Vector3.BACK * .416, Vector3(.081, peak - .55, .082), _sign, Fabric.NEON)
		_part(Vector3(x, 4.16, 2.04), Vector3(.067, 1.58, .067), BRONZE)
		_material(Fabric.BULB)
		oval(Vector3(x, 3.34, 2.06), Vector3(.214, .334, .214), LIGHT, 8)
	_part(Vector3(0, 5.17, 1.41), Vector3(14., .41, 2.57), SHADE)
	_neon(5.29, 2.71, .076, _sign)
	_neon(5.035, 2.71, .061, LIGHT)


func _porch() -> void:
	var roll := Basis(Vector3.RIGHT, .394)
	var tone := Color("7d122e") if _style == 0 else Color("192944")
	_part(Vector3(0, 4.06, 1.398), Vector3(13.71, .123, 2.38), tone, Fabric.CANVAS, roll)
	_part(Vector3(0, 3.43, 2.44), Vector3(13.71, .396, .13), tone, Fabric.CANVAS)
	_neon(3.21, 2.46, .049, LIGHT)
	for side: int in [-1, 1]:
		for i: int in 2:
			var x: float = side * (2.246 + i * 4.324)
			_part(Vector3(x, 1.561, 2.402), Vector3(.104, 3.22, .104), BRONZE)
			_material(Fabric.BULB)
			oval(Vector3(x, 2.34, 2.41), Vector3(.184, .338, .186), _sign, 8)


func _terrace(index: int) -> void:
	var count: int = 4 if _style % 2 == 0 else 3
	var width: float = 13.76 / count
	var y: float = 5.17 + index * 3.64
	for j: int in count:
		var x: float = width * (j - (count - 1.) * .5)
		var p := Vector3(x, y + 1.91, .068)
		var size := Vector2(width * .633, 2.792)
		_part(p, Vector3(size.x + .312, size.y + .26, .277), SHADE)
		p.z = .212
		_pane(p, size, Fabric.WINDOW, (index + j + _style) % 4)
		_part(p + Vector3.BACK * .069, Vector3(.113, size.y, .092), BRONZE)
		_part(p + Vector3(0, .66, .054), Vector3(size.x, .077, .088), BRONZE)
		_part(p + Vector3(0, -1.376, .138), Vector3(size.x + .329, .147, .372), _rim)
	if index % 2 and _style != 3:
		return
	_part(Vector3(0, y + .23, .803), Vector3(13.986, .327, 1.63), SHADE)
	_part(Vector3(0, y + 1.357, 1.546), Vector3(13.99, .105, .127), _rim)
	for j: int in 35:
		var x: float = (j - 17) * .41
		_part(Vector3(x, y + .84, 1.55), Vector3(.068, .919, .077), BRONZE)
		if not j % 2:
			_part(Vector3(x, y + .257, 1.659), Vector3(.099, .106, .064), LIGHT, Fabric.BULB)
	_neon(y + .39, 1.611, .05, _sign)


func _neon(y: float, z: float, width: float, tone: Color) -> void:
	_part(Vector3(0, y, z), Vector3(13.92, width, width), tone, Fabric.NEON)


func _material(kind: Fabric, panel: int = 0) -> void:
	_surface.set_uv(Vector2.ZERO)
	_surface.set_uv2(Vector2(float(kind), float(panel)))


func _pane(p: Vector3, size: Vector2, kind: Fabric, panel: int) -> void:
	_material(kind, panel)
	_surface.set_color(Color.WHITE)
	for k: int in [0, 2, 1, 1, 2, 3]:
		var uv := Vector2(float(k % 2), float(k >= 2))
		var pos: Vector2 = (uv - Vector2(.5, .5)) * size
		_vertex(p + Vector3(pos.x, pos.y, 0), Vector3.BACK, uv.x, 1. - uv.y)


func _part(
	p: Vector3,
	size: Vector3,
	tone: Color,
	kind: Fabric = Fabric.BRASS,
	axes: Basis = Basis.IDENTITY
) -> void:
	_material(kind)
	_surface.set_color(tone.srgb_to_linear())
	var corners := PackedVector3Array()
	for i: int in 8:
		var point := Vector3(1 if i & 1 else -1, 1 if i & 2 else -1, 1 if i & 4 else -1)
		@warning_ignore("return_value_discarded")
		corners.append(p + axes * (point * size * .5))
	for side: Vector4i in [
		Vector4i(4, 5, 7, 6),
		Vector4i(0, 2, 3, 1),
		Vector4i(2, 6, 7, 3),
		Vector4i(0, 1, 5, 4),
		Vector4i(1, 3, 7, 5),
		Vector4i(0, 4, 6, 2)
	]:
		_triangle(corners[side.x], corners[side.y], corners[side.z])
		_triangle(corners[side.x], corners[side.z], corners[side.w])
