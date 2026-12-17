extends Node3D
## Distinct blocks follow the banked deck. Cull the full street section
## rather than updating the geometry or lights of distant scenery.
const SITES := preload("res://dev/field/exit/procession.gd")
const CARNIVAL := preload("res://dev/field/exit/carnival.gd")
const METRO := preload("res://dev/field/exit/metro.gd")
const MARQUEE := preload("res://dev/field/exit/marquee.gd")
var _lights := preload("res://dev/field/exit/lamplighter.gd").new()
var _path: ExitRoad04
var _skyline := preload("res://dev/field/exit/skyline.gd").new()
var _gold := ShaderMaterial.new()
var _paper := ShaderMaterial.new()
var _bridge: Mesh
var _bus: Mesh
var _gondola: Mesh
var _airships: Array[Node3D] = []
var _truss: Mesh
var _pier: Mesh
var _trams: Array[MeshInstance3D] = []
var _harbor := preload("res://dev/field/exit/harbor.gd").new()
var _span: Mesh
var _lanterns: Mesh
var _palace: Mesh
var _arch: Mesh
var _rays: Mesh
var _flags: Mesh
var _face := SphereMesh.new()
var _mask: Mesh
var _blocks: Array[Node3D] = []
var _distances: Array[float] = []
var _suns: Array[Node3D] = []
var _active: int = 0


func build(path: ExitRoad04) -> void:
	_path = path
	_gold.shader = preload("res://dev/field/exit/coast.gdshader")
	_lights.prepare(_gold)
	_bridge = METRO.new().viaduct()
	_bus = METRO.new().car()
	_gondola = METRO.new().gondola()
	_truss = METRO.new().truss()
	_pier = METRO.new().support()
	_paper.shader = preload("res://dev/field/exit/face.gdshader")
	_paper.set_shader_parameter(&"face", preload("res://dev/field/exit/sun.png"))
	_span = CARNIVAL.new().span()
	_lanterns = CARNIVAL.new().lanterns()
	_palace = CARNIVAL.new().fan()
	_arch = MARQUEE.new().gate()
	_mask = preload("res://dev/field/exit/solar.gd").new().float_mask()
	_rays = MARQUEE.new().rays()
	_flags = MARQUEE.new().flags()
	_face.radius = 1.
	_face.height = 2.
	_face.radial_segments = 48
	_face.rings = 24
	_street(-12, 1120, 0)
	_street(1120, 1540, -1)
	_street(1120, 1540, 1)
	_street(1540, 2980, 0)
	_signs()
	add_child(_harbor)
	_harbor.build(path, _gold, _skyline)


func sync(chase: ExitChase04) -> void:
	var age: float = chase.tick * SimClock.TICK_DT
	_gold.set_shader_parameter(&"time", age)
	_skyline.sync(age)
	_harbor.sync(chase.s, age)
	for i: int in _trams.size():
		var bus: MeshInstance3D = _trams[i]
		var side: float = -1. if i % 4 > 1 else 1.
		bus.position.x = (
			side * (fposmod(age * 7.54 + (i % 2) * 13.92 + floorf(i * .5) * 9.7, 44.) - 22.)
		)
	for i: int in _airships.size():
		var ship := _airships[i]
		if ship.is_visible_in_tree():
			ship.position = Vector3(
				sin(age * .377 + i - 1.414) * 7.794, 19.436 + cos(age * .92 + i) * .94, 0
			)
			ship.rotation.z = .086 * cos(age * .711 + i)
	if chase.tick == 0 or chase.s > _active:
		_active = int(chase.s) + 10
		for i: int in _blocks.size():
			var d: float = _distances[i] - chase.s
			_blocks[i].visible = d > -31. and d < 198.
	for i: int in _suns.size():
		var sun := _suns[i]
		if sun.is_visible_in_tree():
			sun.rotation.z = .179 * sin(age * 1.98 + i)
			sun.position.y = 7.19 + .423 * sin(age * 2.7 + i)


func _street(start: int, end: int, route: int) -> void:
	for s: int in range(start, end, 14):
		var section := Node3D.new()
		add_child(section)
		section.transform = _path.frame(s, route)
		_blocks.append(section)
		_distances.append(s)
		var k: int = roundi((s - start) / 14.)
		for side: int in [-1, 1]:
			var edge: bool = route == 0 or side == route
			if edge or (s > 1165 and s < 1493):
				_skyline.build(section, side, k, s, edge)
		if route:
			_elevated(section, k, s)
		if s in SITES.TRAM:
			_overhead(section)
		_festival(section, s, k, route)
		_lights.block(section, s, k, route)


func _festival(section: Node3D, s: int, k: int, route: int) -> void:
	var model: Mesh
	if s in SITES.GATE:
		model = _arch
	if s in SITES.MARKET:
		model = _lanterns
	if s in SITES.PALACE:
		model = _palace
	if s in SITES.BRIDGE:
		model = _span
	if not route and ((s < 128 or s > 2490) and k % 3 == 1 or s in [1932, 2394]):
		model = _flags if model == null else model
	if model:
		var piece := _show(section, model, _gold)
		piece.set_instance_shader_parameter(&"mint", float(s > 1394 and s < 2344))
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	if s in SITES.AIRSHIP and route >= 0:
		_airship(section)
	if s in SITES.SOLAR:
		_float(section, 1 if s < 300 or s > 2260 else -1, s)


func _elevated(section: Node3D, k: int, s: int) -> void:
	for dir: int in [-1, 1]:
		var beam := _show(section, _truss, _gold)
		beam.position = Vector3((ExitRoad04.width(s) - .3) * dir, -.57, 0)
		beam.rotation.y = PI if dir == -1 else 0.
	if k % 2 == 0:
		@warning_ignore("return_value_discarded")
		_show(section, _pier, _gold)


func _overhead(section: Node3D) -> void:
	var bridge := _show(section, _bridge, _gold)
	bridge.rotation.y = .157
	for i: int in 2:
		var car := _show(bridge, _bus, _gold)
		car.position.y = 8.996
		_trams.append(car)


func _airship(section: Node3D) -> void:
	var ship := Node3D.new()
	section.add_child(ship)
	ship.rotation.y = .341
	var skin := _show(ship, _face, _paper)
	skin.scale = Vector3(8.51, 3.36, 3.36)
	skin.set_instance_shader_parameter(&"airship", true)
	@warning_ignore("return_value_discarded")
	_show(ship, _gondola, _gold)
	_airships.append(ship)


func _float(section: Node3D, dir: int, s: int) -> void:
	var sun := Node3D.new()
	section.add_child(sun)
	sun.position = Vector3((9.54 if s < 300 else 11.49) * dir, 7.19, -1.89)
	sun.rotation.y = -.629 * dir
	var disk := _show(sun, _mask, _paper)
	disk.set_instance_shader_parameter(&"finish", .724 if s == 870 or s > 2300 else .0)
	disk.scale = Vector3(5.24, 5.24, 3.98)
	var rays := _show(sun, _rays, _gold)
	rays.scale = Vector3.ONE * 4.93
	rays.set_instance_shader_parameter(&"mint", float(s == 870 or s > 2300))
	_suns.append(sun)


func _show(parent: Node3D, model: Mesh, coat: Material) -> MeshInstance3D:
	var piece := ExitCast04.mount(parent, model, coat)
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return piece


func _signs() -> void:
	var signs := preload("res://dev/field/exit/gates.gd").new()
	var board := _show(self, signs.sign(false), _gold)
	board.transform = _path.frame(ExitRoad04.FORK - 8.)
	var median := _show(self, signs.fork(), _gold)
	median.transform = _path.frame(ExitRoad04.FORK + 21.)
	var finish := _show(self, signs.sign(true), _gold)
	finish.transform = _path.frame(ExitRoad04.FINISH)
