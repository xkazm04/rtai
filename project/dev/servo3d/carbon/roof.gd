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
		if i % 9 == 3:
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
	for j: int in 3:
		var last: Vector3 = Vector3(0, top - 1.6 - j * .24, -24)
		for k: int in range(1, 21):
			var u: float = k * .05
			var h: float = lerpf(top, 9.2 + sin(i + 9) * 1.31, u) - 1.6 - j * .24
			var p: Vector3 = Vector3(-16.97 * u, h - sin(PI * u) * (2.1 + j * .43), -24 + 7.03 * u)
			_wire(last, p, .041 + j * .014)
			last = p
