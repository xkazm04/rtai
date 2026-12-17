extends Node3D
## The two carriageways split across the bay. A clear view of the
## exhibition wheel through the suspension cables fixes the horizon.
const SKYLINE := preload("res://dev/field/exit/skyline.gd")
const QUAY := preload("res://dev/field/exit/quay.gd")
const WHEEL := preload("res://dev/field/exit/observatory.gd")
var _shore := Node3D.new()
var _boats: Array[MeshInstance3D] = []
var _water := ShaderMaterial.new()
var _park := Node3D.new()
var _hub: MeshInstance3D
var _cabins: Array[MeshInstance3D] = []


func build(path: ExitRoad04, lamps: Material, towers: SKYLINE) -> void:
	_water.shader = preload("res://dev/field/exit/tidal.gdshader")
	_water.set_shader_parameter(&"city", preload("res://dev/field/exit/skyline_light.png"))
	_water.set_shader_parameter(&"water", preload("res://dev/field/exit/wet_street.png"))
	var ocean := PlaneMesh.new()
	ocean.size = Vector2(2200., 4200.)
	var plane := _place(self, ocean, _water)
	plane.position = path.point(1330.)
	plane.position.y = -18.
	plane.rotation.y = -ExitRoad04.heading(1330.)
	add_child(_shore)
	_shore.transform = plane.transform
	_waterfront(lamps, towers)
	_breakwater(lamps, towers)
	add_child(_park)
	_park.transform = path.frame(1399, 0, -1.8)
	_park.position.y = 18.4
	_park.rotation = Vector3(0, -.959, 0)
	_hub = _place(_park, WHEEL.new().wheel(), lamps)
	@warning_ignore("return_value_discarded")
	_place(_park, WHEEL.new().axle(), lamps)
	var carriage := WHEEL.new().carriage()
	for i: int in 24:
		var cabin := _place(_hub, carriage, lamps)
		var a: float = TAU * i / 24.
		cabin.position = Vector3(cos(a), sin(a), 0) * 30.16
		_cabins.append(cabin)


func _waterfront(lamps: Material, towers: SKYLINE) -> void:
	var dock := QUAY.new().shore()
	var crane := QUAY.new().crane()
	var hull := QUAY.new().launch()
	for side: int in [-1, 1]:
		for j: int in range(-17, 13):
			var z: float = j * 23.
			var jitter: float = cos(7.127 * j + side * 2.184)
			var quay := _place(_shore, dock, lamps)
			quay.position = Vector3(side * 115., 0, z)
			quay.rotation.y = PI if side == 1 else 0.
			if j in [-14, -11, -7, -2, -1, 4, 8]:
				var rig := _place(_shore, crane, lamps)
				rig.position = Vector3(side * 102., 2.52, z)
				rig.rotation.y = quay.rotation.y + .227 * jitter
			var office := towers.place(_shore, posmod(j + side * 2, 3), jitter)
			office.position = Vector3(side * (138. + jitter * 13.), 0., z + 2. * jitter)
			office.scale = Vector3(1., .85 + .472 * jitter, 1.)
			office.rotation.y = jitter * .37
			if j in [-12, -9, -5, -3, 1, 6]:
				var ship := _place(_shore, hull, lamps)
				ship.position = Vector3(side * (76. + jitter * 11.), 0., z)
				ship.rotation.y = quay.rotation.y + .046 * jitter
				_boats.append(ship)


func sync(s: float, age: float) -> void:
	_water.set_shader_parameter(&"time", age)
	_shore.visible = s > 852. and s < 1574.
	_park.visible = s > 990. and s < 1448.
	if _shore.visible:
		for i: int in _boats.size():
			var ship := _boats[i]
			ship.position.y = .217 * sin(age * 2.318 + i)
			ship.rotation.x = .024 * sin(age * 1.238 + i)
			ship.rotation.z = .057 * cos(age * 1.417 + i)
	if not _park.visible:
		return
	_hub.rotation.z = age * .141
	for cabin: MeshInstance3D in _cabins:
		cabin.rotation.z = -_hub.rotation.z + sin(age * 1.13 + cabin.position.x) * .028


func _place(parent: Node3D, model: Mesh, coat: Material) -> MeshInstance3D:
	var piece := ExitCast04.mount(parent, model, coat)
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return piece


func _breakwater(lamps: Material, towers: SKYLINE) -> void:
	var dock := QUAY.new().shore()
	for side: int in [-1, 1]:
		for i: int in 3:
			var x: float = side * (46. + 23. * i)
			var pos := Vector3(x, .0, -301.)
			var shore := _place(_shore, dock, lamps)
			shore.position = pos
			shore.rotation.y = -PI * .5
			var office := towers.place(_shore, i, cos(1.47 * i + side))
			office.position = pos + Vector3(.0, .0, -21.)
			office.scale = Vector3(1., .51 + sin(i * 1.9 + side) * .267, 1.)
			office.rotation.y = side * .144
