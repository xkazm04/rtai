class_name MailPort
extends Node3D
## Static landmarks share meshes. Altitude and route direction change the
## composition between the tower district, open bay and sorting yard.

const BRIDGES := MailChart.BRIDGES
const HOOKS := MailChart.HOOKS
const QUAYS: Array[int] = [0, 1, 3, 4, 7, 8, 11, 13, 16, 17, 20, 21, 23]

var _paint := MailMetal.enamel()
var _tower: ArrayMesh
var _control: ArrayMesh
var _ramps: ArrayMesh
var _arms: Array[ArrayMesh] = []
var _docks: Array[ArrayMesh] = []
var _pieces: Array[MeshInstance3D] = []
var _boats: Array[MeshInstance3D] = []
var _quay: Array[Vector3] = []
var _foam := ShaderMaterial.new()
var _wash := PlaneMesh.new()


func _ready() -> void:
	_paint.set_shader_parameter(&"grit", 1.58)
	_paint.set_shader_parameter(&"light_power", 1.1)
	_tower = MailMast.new().tower()
	_control = MailMast.new().traffic_control()
	_ramps = MailArch.new().road()
	_arms.append(MailArch.new().hook(-1.))
	_arms.append(MailArch.new().hook(1.))
	_docks.append(MailDock.new().pier(false))
	_docks.append(MailDock.new().pier(true))
	_foam.shader = preload("squall.gdshader")
	_wash.size = Vector2(27., 62.)
	var boat := MailDock.new().boat()
	var island := MailBeacon.new().island()
	var city := MailBeacon.new().city()
	for i: int in MailChart.STOPS.size():
		var p := MailChart.target(i)
		_lanes(i, p)
		_quays(i, p, boat)
		_distant(i, p, island, city)


func _lanes(i: int, p: Vector3) -> void:
	var bridge := i in BRIDGES
	var hook := i in HOOKS
	var s := MailChart.side(i)
	var width := 48. if i != 0 else 36.
	if bridge:
		var at := Vector3(p.x, MailChart.deck(i), p.z)
		@warning_ignore("return_value_discarded")
		_place(_ramps, at, Vector3.ONE, true)
	for side: float in [-1., 1.]:
		if not bridge and side != s:
			continue
		if not bridge and not hook and i % 2 == 0:
			continue
		var hanging := hook and side == s
		var tower := _tower if hanging or (i + int(side)) % 3 != 0 else _control
		var at := Vector3(p.x + side * width, 0., p.z)
		var design := (p.y + 31. + sin(i * 2.83 + side) * 15.) / 100.
		var scale_x := .79 if i == 0 else .944
		@warning_ignore("return_value_discarded")
		_place(tower, at, Vector3(scale_x, design, scale_x), true)
		if hanging:
			var height := MailChart.arm(i)
			@warning_ignore("return_value_discarded")
			_place(_arms[0 if side < 0. else 1], p + Vector3.UP * height, Vector3.ONE, true)


func _quays(i: int, p: Vector3, boat: ArrayMesh) -> void:
	var sign_x := 1. if i % 2 == 0 else -1.
	if i in QUAYS:
		var pier := Vector3(p.x + sign_x * 87., 0., p.z - 52.)
		var wharf := _place(_docks[0 if i % 3 != 1 else 1], pier, Vector3.ONE, true)
		if sign_x > 0.:
			wharf.rotation.y = PI
		var second := _place(_docks[1], pier + Vector3.RIGHT * sign_x * 56., Vector3.ONE, false)
		second.rotation.y = PI
	if i % 3 != 2:
		var at := Vector3(p.x + sign_x * 34., 0., p.z - 68.)
		var hull := _place(boat, at, Vector3(1.24, 1., 1.24), true)
		var wake := MailMetal.mount(hull, _wash, _foam, Vector3(0, .35, 22.))
		wake.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_boats.append(hull)
		_quay.append(at)
		hull.rotation.y = .217 * sin(i + .7)

	if i in [0, 4, 8, 14, 18, 22]:
		var inner := Vector3(p.x - sign_x * 26., 0., p.z - 92.)
		var tug := _place(boat, inner, Vector3(.833, .908, .917), true)
		_boats.append(tug)
		_quay.append(inner)
		tug.rotation.y = -.358 * sign_x


func _distant(i: int, p: Vector3, island: ArrayMesh, city: ArrayMesh) -> void:
	for s: float in [-1., 1.]:
		if i % 2 == 0:
			continue
		var sea := s < 0. and i > 6 and i < 17
		var far := Vector3(p.x + s * (174. if sea else 235.), 0., p.z)
		var model := island if sea or i % 3 == 1 else city
		var high := 1.33 + .46 * sin(i * 3.77 + s)
		@warning_ignore("return_value_discarded")
		_place(model, far, Vector3(1., high, 1.3), false)


func _place(model: Mesh, p: Vector3, scale_factor: Vector3, shadows: bool) -> MeshInstance3D:
	var obj := MailMetal.mount(self, model, _paint, p)
	obj.scale = scale_factor
	if not shadows:
		obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pieces.append(obj)
	return obj


func update(f: MailFlight, t: float) -> void:
	for obj: MeshInstance3D in _pieces:
		var depth := f.p.z - obj.position.z
		obj.visible = depth > -104. and depth < 698.
	_foam.set_shader_parameter(&"clock", t)
	for i: int in _boats.size():
		var hull := _boats[i]
		var phase := t + i * 6.41
		hull.position = (
			_quay[i]
			+ Vector3(
				3. * cos(phase * .19),
				.18 * sin(phase),
				clampf((_quay[i].z / -39.4 - t) * 1.84, -23., 23.)
			)
		)
		hull.rotation.z = sin(phase * 1.1) * .025
