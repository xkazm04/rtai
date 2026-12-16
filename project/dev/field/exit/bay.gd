extends Node3D
## Alternate exposed water with the freight line and the terminal islands.
const SHOALS := preload("res://dev/field/exit/shoals.gd")
var _skyway := preload("res://dev/field/exit/skyway.gd").new()
var _path: ExitRoad04
var _art := preload("res://dev/field/exit/terminal.gd").new()
var _coat := ShaderMaterial.new()
var _water := ShaderMaterial.new()
var _tower: Mesh
var _hall: Mesh
var _stone: Mesh
var _reef: Mesh
var _pier: Mesh
var _crane: Mesh
var _stack: Mesh


func build(path: ExitRoad04) -> void:
	_path = path
	_coat.shader = preload("res://dev/field/exit/coast.gdshader")
	add_child(_skyway)
	_skyway.build(path, _coat)
	_ocean()
	_tower = _art.tower()
	_hall = _art.terminal()
	_stone = SHOALS.new().island()
	_reef = SHOALS.new().reef()
	_pier = _art.pier()
	_crane = _art.crane()
	_stack = _art.stack()
	_coast()
	_pylons()
	_gates()
	for s: float in [
		27., 198., 397., 609., 738., 965., 1054., 1642., 1842., 2085., 2326., 2550., 2640.
	]:
		_wharf(s)
	for s: float in [118., 306., 540., 851., 1593., 1813., 2000., 2259., 2464., 2773., 2926.]:
		_port(s, -1)
	for s: float in [132., 427., 682., 926., 1091., 1691., 1876., 2146., 2422., 2672., 2894.]:
		_port(s, 1)
	_fork()


func sync(chase: ExitChase04) -> void:
	_skyway.sync(chase)
	_water.set_shader_parameter(&"time", chase.tick * SimClock.TICK_DT)


func _ocean() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(1800, 3900)
	_water.shader = preload("res://dev/field/exit/sea.gdshader")
	var water := ExitCast04.mount(self, plane, _water)
	water.position = Vector3(0, -19.8, -1340.)
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _pylons() -> void:
	var support: Mesh = _art.support()
	for dist: int in range(10, 3000, 26):
		if not ExitRoad04.split(dist):
			var pillar := ExitCast04.mount(self, support, _coat)
			pillar.position = _path.point(dist) + Vector3.DOWN * 1.13
			pillar.rotation.y = -ExitRoad04.heading(dist)
		elif ExitRoad04.width(dist) > 7.3:
			for side: int in [-1, 1]:
				var column := ExitCast04.mount(self, support, _coat)
				column.position = _path.point(dist, side) + Vector3.DOWN * 1.13
				column.rotation.y = -ExitRoad04.angle(dist, side)


func _port(s: float, side: int) -> void:
	var offset: float = side * (45.4 + 8.6 * sin(s * .239))
	var p: Vector3 = _path.point(s, 0, offset)
	p.y = -3.4 + 3.46 * sin(s * .071)
	# Reject a candidate under a different bend. Islands should never rise through the deck.
	for against: int in range(int(s) - 150, int(s) + 150, 7):
		if _path.point(against).distance_to(p) < 32.:
			return
	var angle: float = -ExitRoad04.heading(s) + side * .16
	var tower_scale: float = 1.666 if s < 130. else .818 + .49 * absf(sin(s * 1.442))
	_place(_stone, p, angle, 1.)
	_place(_tower, p + Basis(Vector3.UP, angle) * Vector3(4., 0, -5.64), angle, tower_scale)
	_place(_hall, p + Basis(Vector3.UP, angle) * Vector3(0, 0, 5.6), angle, 1.)


func _wharf(s: float) -> void:
	var p: Vector3 = _path.point(s, 0, -22.6)
	var angle: float = -ExitRoad04.heading(s)
	p.y -= 2.
	_place(_pier, p, angle, 1.)
	_place(_crane, p, angle, 1.)
	_place(_stack, p + Basis(Vector3.UP, angle) * Vector3(0, 0, 4.14), angle, 1.)


func _fork() -> void:
	for dist: int in range(1176, 1513, 60):
		for side: int in [-1, 1]:
			var p: Vector3 = _path.point(dist, side, 21. * side)
			p.y -= 2.
			_place(_pier, p, 0., 1.)
			_place(_stack, p, 0., 1.)
			if side == 1:
				_place(_crane, p + Vector3.FORWARD * 4.6, 0., 1.)
	for z: float in [1306., 1354.]:
		var focus: Vector3 = _path.point(z)
		_place(_stone, focus, 0., .86)
		_place(_tower, focus, 0., .84)
		_place(_hall, focus + Vector3.BACK * 6.41, 0., .84)


func _place(mesh: Mesh, p: Vector3, angle: float, k: float) -> void:
	var item := ExitCast04.mount(self, mesh, _coat)
	item.position = p
	item.rotation.y = angle
	item.scale *= k


func _gates() -> void:
	var gestures := preload("res://dev/field/exit/gates.gd").new()
	var board := ExitCast04.mount(self, gestures.sign(false), _coat)
	board.transform = _path.frame(ExitRoad04.FORK - 8.)
	var median := ExitCast04.mount(self, gestures.fork(), _coat)
	median.transform = _path.frame(ExitRoad04.FORK + 21.)
	var finish := ExitCast04.mount(self, gestures.sign(true), _coat)
	finish.transform = _path.frame(ExitRoad04.FINISH)


func _coast() -> void:
	var docks := preload("res://dev/field/exit/harbor.gd").new()
	var ship: Mesh = docks.barge()
	for s: float in [42., 182., 492., 810., 1146., 1364., 1733., 2052., 2429., 2689.]:
		var p: Vector3 = _path.point(s, 0, 83. * signf(cos(s * .0304)))
		p.y = -19.8
		if _waterway(p, s, 26.):
			_place(ship, p, s * .018, .928)
	for i: int in range(1, 38):
		var s: float = i * 77.
		var side: float = 1. if i % 2 == 0 else -1.
		var p: Vector3 = _path.point(s, 0, side * (93. + 26. * sin(i * 13.4)))
		p.y = -19.81
		if _waterway(p, s, 42.):
			_place(_reef, p, 1.19 * i, .76 + absf(sin(i * 3.412)))


func _waterway(pos: Vector3, s: float, clearance: float) -> bool:
	for test: int in range(int(s) - 150, int(s) + 150, 8):
		var radius: float = clearance + 36. if ExitRoad04.split(test) else clearance
		var point: Vector3 = _path.point(test)
		point.y = pos.y
		if point.distance_to(pos) < radius:
			return false
	return true
