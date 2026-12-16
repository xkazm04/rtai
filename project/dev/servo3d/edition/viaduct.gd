class_name EditionViaduct
extends Node3D
## A double-sided masonry span under the curved iron railway, built once per scene.

const DISTRICT: Shader = preload("res://dev/servo3d/edition/district.gdshader")

var service: Node3D = Node3D.new()


func _ready() -> void:
	var track: District = District.new()
	var deck: District = District.new()
	var tram: District = District.new()
	var arch: ArrayMesh = _masonry()
	for i: int in 18:
		track.yaw = Basis(Vector3.UP, TAU * i / 18. - .029)
		_arch(track, i)
		var vault: MeshInstance3D = MeshInstance3D.new()
		vault.mesh = arch
		vault.basis = track.yaw
		vault.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		vault.position.y = -3.2
		add_child(vault)
		deck.yaw = track.yaw
		_sills(deck)
		if i % 3 == 2:
			var offset: float = .32 if i % 2 == 0 else -.163
			if i == 2:
				offset = .166
			elif i == 17:
				offset = .326
			deck.yaw = Basis(Vector3.UP, TAU * i / 18. - .029 + offset)
			_crate(deck, Vector3(1.7, 1., -23.8))
			_crate(deck, Vector3(-1., 1., -23.8))
			_crate(deck, Vector3(-1., 3., -23.8))
	for i: int in 4:
		tram.yaw = Basis(Vector3.UP, .115 * i)
		_carriage(tram, i)
	var girders := track.bake()
	girders.position.y = -3.2
	service.position.y = -3.2
	add_child(deck.bake())
	add_child(girders)
	add_child(service)
	service.add_child(tram.bake(true))
	_works()


func _works() -> void:
	var mills := District.new()
	mills.yaw = Basis(Vector3.UP, .437)
	for i: int in 6:
		var x: float = [-21., -17., -13., -8.7, -4.5, 15.][i]
		var y: float = [9., 7., 11.8, 9.42, 2.03, 4.7][i]
		var z: float = [-42., -46., -48., -45.4, -48., -57.][i]
		_mill(mills, Vector3(x, y, z), i)
	for i: int in 3:
		var x: float = -9.91 + i * .91
		var h: float = 6.42 - .986 * i
		mills.box(Vector3(x, h + 4.4, -47.), Vector3(.25, h, .31), .016)
		mills.box(Vector3(x, h * 1.5 + 4.36, -47.), Vector3(.36, .12, .36), .061)
	add_child(mills.bake())


func _mill(mills: District, at: Vector3, index: int) -> void:
	var width: float = 4.6 if index % 2 == 0 else 4.13
	var height: float = at.y + 3.
	mills.box(at - Vector3.UP * height * .5, Vector3(width, height, 3.8), .017)
	mills.box(at + Vector3(0, -.14, 0), Vector3(width + .22, .3, 4.), .058)
	mills.box(at + Vector3(-1., .72, 0), Vector3(1.22, 1.67, 1.76), .023)
	mills.box(at + Vector3(-1., 1.61, 0), Vector3(1.26, .15, 1.81), .14)
	for i: int in 5:
		var x: float = (i - 2.) * .57
		mills.box(at + Vector3(x, -3.3, 1.91), Vector3(.269, 4.87, .08), .53)
		mills.box(at + Vector3(x, -6.41, 1.91), Vector3(.276, .71, .08), .164)
	for i: int in 4:
		mills.box(at + Vector3(0., -1. - i * 1.14, 1.966), Vector3(width, .103, .08), .047)
	for x: float in [-1., 1.]:
		mills.box(
			at + Vector3(x * width * .432, -height * .5, 2.), Vector3(.268, height, .436), .114
		)
		mills.box(
			at + Vector3(x * width * .419, -height * .5, 2.24), Vector3(.077, height, .08), .29
		)


func _arch(track: District, i: int) -> void:
	track.box(Vector3(0, 5.64, -36), Vector3(12.8, .58, 1.9), .064)
	track.box(Vector3(0, 5.94, -35), Vector3(12.72, .103, .19), .29)
	track.box(Vector3(0, 5.17, -36), Vector3(12.72, .21, 1.79), .051)
	for y: float in [6.8, 6.34]:
		track.box(Vector3(0, y, -35.13), Vector3(12.75, .058, .068), .089)
	for n: int in 9:
		track.box(Vector3((n - 4.) * 1.41, 6.4, -35.12), Vector3(.069, .89, .069), .062)
	for s: float in [-1., 1.]:
		track.box(Vector3(s * 6.11, .41, -36), Vector3(.57, 8.52, 1.5), .069)
		track.box(Vector3(s * 6.11, 1.19, -36), Vector3(1.01, .28, 1.84), .073)
		track.box(Vector3(s * 6.11, 1.4, -36), Vector3(1.16, .15, 2.), .245)
		track.box(Vector3(s * 6.11, 3.28, -35.2), Vector3(.41, 3.53, .21), .12)
		track.box(Vector3(s * 6.11, 4.93, -35.2), Vector3(.81, .38, .32), .09)
	if i % 2 == 0 or i == 1:
		track.box(Vector3(-6.06, 7.36, -36), Vector3(.086, 3.8, .09), .056)
		track.box(Vector3(-6.06, 9.21, -36), Vector3(1.52, .42, .18), .046)
		for j: int in 4:
			track.box(Vector3(-6.56 + j * .34, 9.21, -35.89), Vector3(.26, .26, .12), .51)


func _masonry() -> ArrayMesh:
	# Two faces with a darker soffit, using identical elliptical control points.
	var curve: SurfaceTool = SurfaceTool.new()
	curve.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = DISTRICT
	mat.set_shader_parameter(&"masonry", true)
	curve.set_material(mat)
	var a: Vector3 = Vector3(5.85, 1.33, -35.22)
	var depth: Vector3 = Vector3.FORWARD * 1.56
	for i: int in range(1, 37):
		var theta: float = PI * i / 36.
		var b: Vector3 = Vector3(5.85 * cos(theta), 1.33 + 3.54 * sin(theta), a.z)
		var u: Vector3 = Vector3(a.x, 5.34, a.z)
		var v: Vector3 = Vector3(b.x, 5.34, a.z)
		curve.set_color(Color(.09, .09, .09))
		for p: Vector3 in [a, b, v, a, v, u]:
			curve.add_vertex(p)
		curve.set_color(Color(.033, .033, .033))
		for p: Vector3 in [a, b, b + depth, a, b + depth, a + depth]:
			curve.add_vertex(p)
		a = b
	return curve.commit()


func _crate(track: District, at: Vector3) -> void:
	track.box(at, Vector3(2.62, 1.99, 2.4), .016)
	for k: int in 7:
		track.box(at + Vector3((k - 3) * .338, 0, 1.22), Vector3(.32, 1.73, .074), .197)
	for y: float in [-.82, .82]:
		track.box(at + Vector3(0, y, 1.271), Vector3(2.5, .091, .065), .018)
	for x: float in [-.84, .84]:
		track.box(at + Vector3(x, 0, 1.27), Vector3(.146, 1.92, .093), .009)
		track.box(at + Vector3(x, -.58, 1.35), Vector3(.223, .207, .115), .245)
	track.box(at + Vector3(-.311, -.389, 1.29), Vector3(.67, .46, .06), .38)
	track.box(at + Vector3(.25, .32, 1.3), Vector3(.64, .38, .108), .62)
	for i: int in 5:
		track.box(at + Vector3(i * .093, .31, 1.37), Vector3(.05, .182, .036), .01)


func _sills(track: District) -> void:
	for y: float in [.29, .73, 1.15]:
		track.box(Vector3(0, y, -22), Vector3(7.81, .062, .1), .012)
	for j: int in 3:
		track.box(Vector3((j - 1) * 2.59, .567, -22), Vector3(.087, 1.22, .16), .017)
		track.box(Vector3((j - 1) * 2.59, .211, -22), Vector3(.255, .461, .38), .052)


func _carriage(tram: District, i: int) -> void:
	tram.box(Vector3(0, 6.67, -36), Vector3(3.91, 1.31, 1.25), .061)
	tram.box(Vector3(0, 7.36, -36), Vector3(4., .106, 1.28), .035)
	for j: int in 6:
		var x: float = (j - 2.5) * .58
		tram.box(Vector3(x, 6.87, -35.355), Vector3(.47, .51, .095), .29 if i % 2 else .56)
	tram.box(Vector3(0, 6.33, -35.355), Vector3(3.91, .083, .086), .22)
	tram.box(Vector3(.72, 7.47, -36), Vector3(1.41, .123, .88), .012)
	for x: float in [-1.24, 1.24]:
		tram.box(Vector3(x, 6.02, -36), Vector3(.66, .32, 1.14), .012)
		tram.box(Vector3(x, 7.17, -35.334), Vector3(1.24, .093, .078), .017)


class District:
	var yaw: Basis = Basis.IDENTITY
	var frames: Array[Transform3D] = []
	var paint: Array[Color] = []

	func box(pos: Vector3, size: Vector3, tone: float) -> void:
		frames.append(Transform3D(yaw * Basis.from_scale(size), yaw * pos))
		paint.append(Color(tone, tone, tone))

	func bake(train: bool = false) -> MultiMeshInstance3D:
		var parts: MultiMeshInstance3D = MultiMeshInstance3D.new()
		parts.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var batch: MultiMesh = MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.use_colors = true
		var cube: BoxMesh = BoxMesh.new()
		var mat: ShaderMaterial = ShaderMaterial.new()
		mat.shader = DISTRICT
		mat.set_shader_parameter(&"train", train)
		cube.material = mat
		batch.mesh = cube
		batch.instance_count = frames.size()
		for i: int in frames.size():
			batch.set_instance_transform(i, frames[i])
			batch.set_instance_color(i, paint[i])
		parts.multimesh = batch
		return parts
