class_name CarbonRoof
extends MultiMeshInstance3D
## A single batch of freight rails, dock lamps, tension cables and cargo stacks.
const IRON: Color = Color("372939")
const STEEL: Color = Color("675060")
const EDGE: Color = Color("bd8863")
const YELLOW: Color = Color("f8992b")
const LAMP: Color = Color("ffffa1")

var _frames: Array[Transform3D] = []
var _colors: Array[Color] = []
var _yaw: Basis = Basis.IDENTITY


func build(mat: ShaderMaterial) -> void:
	for i: int in 72:
		_yaw = Basis(Vector3.UP, TAU * i / 72.)
		_rail(i)
		if i in [13, 37, 61]:
			_lift()
		if i % 9 == 3 and i != 3:
			_mast(i)
		if i % 9 == 4 or i % 11 == 6:
			_cargo(i)
	var batch: MultiMesh = MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.mesh = BoxMesh.new()
	batch.instance_count = _frames.size()
	for i: int in _frames.size():
		batch.set_instance_transform(i, _frames[i])
		batch.set_instance_color(i, _colors[i].srgb_to_linear())
	multimesh = batch
	material_override = mat
	_frames.clear()
	_colors.clear()


func _bar(p: Vector3, size: Vector3, color: Color, rot: Basis = Basis.IDENTITY) -> void:
	_frames.append(Transform3D(_yaw * rot * Basis.from_scale(size), _yaw * p))
	_colors.append(color)


func _wire(a: Vector3, b: Vector3, width: float) -> void:
	_bar((a + b) * .5, Vector3(width, width, a.distance_to(b)), IRON, Basis.looking_at(b - a))


func _rail(i: int) -> void:
	_bar(Vector3(0, .15, -21), Vector3(1.86, .3, .53), STEEL)
	_bar(Vector3(0, .8, -21), Vector3(.09, 1.34, .12), IRON)
	for y: float in [.68, 1.46]:
		_bar(Vector3(0, y, -21), Vector3(1.87, .07, .07), IRON)
	if i % 3 == 0:
		_bar(Vector3(0, .55, -20.71), Vector3(.28, 1.08, .42), YELLOW)
		_bar(Vector3(0, .97, -20.49), Vector3(.23, .13, .04), LAMP)
	for j: int in 3:
		_bar(Vector3(.56 * j - .56, .014, -13.8), Vector3(.32, .021, 1.19), IRON)
		_bar(Vector3(.56 * j - .56, .023, -13.46), Vector3(.21, .02, .28), EDGE)


func _cargo(i: int) -> void:
	for j: int in 1 + i % 2:
		var y: float = 1.01 + 2.01 * j
		var z: float = -22.9 - i % 4
		var x: float = sin(i + j) * .47
		_bar(Vector3(x, y, z), Vector3(4.81, 2, 2.4), IRON)
		_bar(Vector3(x, y, z + .08), Vector3(4.61, 1.84, 2.4), STEEL if i % 2 else EDGE)
		for k: int in 15:
			_bar(Vector3(x - 2.1 + k * .3, y, z + 1.29), Vector3(.068, 1.71, .053), IRON)
		_bar(Vector3(x + 1.52, y + .24, z + 1.36), Vector3(.74, .52, .06), YELLOW)
		_bar(Vector3(x + 1.52, y + .24, z + 1.41), Vector3(.42, .12, .05), IRON)


func _mast(i: int) -> void:
	var top: float = 9.2 + sin(i) * 1.31
	for s: float in [-1., 1.]:
		_bar(Vector3(s * .43, top / 2, -24), Vector3(.22, top, .33), IRON)
		_bar(Vector3(s * .43, top / 2, -23.8), Vector3(.09, top, .05), STEEL)
	for j: int in 8:
		_bar(
			Vector3(0, j * 1., -24),
			Vector3(.12, 1.27, .14),
			IRON,
			Basis(Vector3.BACK, .7 if j % 2 else -.7)
		)
	_bar(Vector3(0, top - .7, -24), Vector3(3.35, 1.46, .57), IRON)
	for k: int in 5:
		for j: int in 2:
			_bar(Vector3((k - 2) * .61, top - .43 - j * .57, -23.66), Vector3(.51, .42, .09), LAMP)
	_bar(Vector3(0, top - 1.6, -24), Vector3(3.84, .19, .79), IRON)
	_bar(Vector3(0, top - 1.6, -23.57), Vector3(3.21, .08, .1), EDGE)
	for s: float in [-1., 1.]:
		_bar(Vector3(s * 1.78, top - .8, -24), Vector3(.13, 1.41, .82), STEEL)
	var next: int = 12 if i == 66 else (i + 9) % 72
	var gap: float = TAU * posmod(next - i, 72) / 72.
	var end: Vector3 = Basis(Vector3.UP, gap) * Vector3(0., 9.2 + sin(next) * 1.31, -24.)
	for j: int in 2:
		var last: Vector3 = Vector3(0, top - 1.6 - j * .39, -24)
		for k: int in range(1, 21):
			var u: float = k * .05
			var p: Vector3 = Vector3(0, top, -24).lerp(end, u)
			p.y -= 1.6 + j * .39 + sin(PI * u) * (1.75 + j * .53)
			if i == 66:
				p.y += sin(PI * u) * .8
			_wire(last, p, .041 + j * .014)
			last = p


## Offset loading towers break the repeating perimeter. The bridge and braces use the rail batch.
func _lift() -> void:
	for s: float in [-1., 1.]:
		var x: float = s * 3.14
		_bar(Vector3(x, 6, -26), Vector3(1.05, 14., 1.28), IRON)
		_bar(Vector3(x, 6, -25.31), Vector3(.78, 13., .15), STEEL)
		_bar(Vector3(x + .25, 6, -25.2), Vector3(.11, 12.7, .07), EDGE)
		for j: int in 4:
			_bar(
				Vector3(x, 5.3 + j * .48, -25.15),
				Vector3(.68, .24, .14),
				YELLOW,
				Basis(Vector3.BACK, .29)
			)
		_wire(Vector3(x, 4.91, -25.), Vector3(x, 7.23, -21.5), .34)
		_bar(Vector3(x, 12.7, -26), Vector3(1.42, .51, 1.67), IRON)
		_bar(Vector3(x, 13.07, -26), Vector3(.32, .23, .32), YELLOW)
	for j: int in 3:
		var span: float = 8.86 - j * .4
		var h: float = 7.6 + j * .4
		_bar(Vector3(0, h, -24.), Vector3(span, .53, 5.), IRON)
		_bar(Vector3(0, h, -21.4), Vector3(span - .2, .28, .14), STEEL if j == 1 else EDGE)
	for j: int in 7:
		var x: float = (j - 3) * 1.12
		_bar(Vector3(x, 9.12, -21.53), Vector3(.075, 1.24, .15), IRON)
		_bar(Vector3(x, 7.22, -22.68), Vector3(.34, .28, 2.52), STEEL)
		_bar(Vector3(x, 7.05, -22.5), Vector3(.18, .09, 1.45), LAMP)
	for h: float in [9., 9.67]:
		_bar(Vector3(0, h, -21.53), Vector3(8.27, .1, .17), IRON)
	_bar(Vector3(0, 11, -26.7), Vector3(4.66, 4.96, 2.17), IRON)
	_bar(Vector3(0, 11.44, -25.48), Vector3(4.64, .77, .24), STEEL)
	for j: int in 4:
		_bar(Vector3(j * 1.04 - 1.56, 11.44, -25.24), Vector3(.84, .5, .34), YELLOW)
	_bar(Vector3(0, 13.78, -26.58), Vector3(7.84, .49, 3.8), IRON)
	_bar(Vector3(0, 13.82, -24.62), Vector3(7.88, .18, .12), EDGE)
