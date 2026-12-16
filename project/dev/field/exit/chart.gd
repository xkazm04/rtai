extends RefCounted
## Route map from the actual centre lines. Rotate with the road rather than the drift.
const INK := Color("161f38")
const MILK := Color("fff3d4")
const CHART := Color("203253")
const SEA := Color("2a589b")
const GOLD := Color("ffb226")
const MINT := Color("65ffd3")
const MAP := Vector2(123, 676)
const ORIGIN := MAP + Vector2(0, 39)
const UNIT := .724
var _screen: Control
var _sim: ExitChase04
var _road: ExitRoad04
var _anchor: Vector3
var _axes: Basis
var _shores: Array[PackedVector2Array] = []


func _init() -> void:
	for dir: float in [-1., 1.]:
		var points := PackedVector2Array()
		for i: int in range(-10, 11):
			var angle: float = i * .131 + (0. if dir > 0 else PI)
			@warning_ignore("return_value_discarded")
			points.append(MAP + Vector2.from_angle(angle) * 90.)
		for i: int in range(28, -29, -1):
			var y: float = i * 3.1 * dir
			var edge: float = (
				63. + sin(i * .274) * 14. + cos(i * .55 + dir) * 8. + sin(i * 3.57) * 5.7
			)
			var x: float = minf(edge, sqrt(89. * 89. - y * y))
			@warning_ignore("return_value_discarded")
			points.append(MAP + Vector2(dir * x, y))
		_shores.append(points)


func draw(screen: Control, race: ExitChase04, path: ExitRoad04) -> void:
	_screen = screen
	_sim = race
	_road = path
	_anchor = _road.point(race.s, race.route, race.x)
	_axes = Basis(Vector3.UP, ExitRoad04.angle(race.s, race.route))
	_dial()
	var side: int = race.route if race.route else -1
	if race.s > ExitRoad04.FORK - 185. and race.s < ExitRoad04.JOIN:
		_road_line(-side, GOLD, 8.)
	_road_line(side, MILK, 14.2)
	_points()
	_courier()
	var p: PackedVector2Array = [Vector2(-13, 10), Vector2(0, -16), Vector2(13, 10), Vector2(0, 4)]
	p = Transform2D(race.grip.yaw, ORIGIN) * p
	_screen.draw_colored_polygon(p, GOLD)
	_screen.draw_colored_polygon([p[1], p[2], p[3]], Color("fc7018"))
	@warning_ignore("return_value_discarded")
	p.append(p[0])
	_screen.draw_polyline(p, INK, 2.4, true)


func _dial() -> void:
	_screen.draw_circle(MAP + Vector2(0, 4), 108., Color(.073, .082, .211, .432), true, -1., true)
	_screen.draw_circle(MAP, 105., INK, true, -1., true)
	_screen.draw_circle(MAP, 101., Color("7689a1"), false, 1.79, true)
	_screen.draw_circle(MAP, 94., MILK, false, 3., true)
	_screen.draw_circle(MAP, 90., CHART, true, -1., true)
	for shape: PackedVector2Array in _shores:
		_screen.draw_colored_polygon(shape, SEA)
		_screen.draw_polyline(shape, Color(.337, .557, .881, .28), 1.6, true)
	var end: float = 1.72 + TAU * clampf(_sim.s / ExitRoad04.FINISH, 0., 1.)
	_screen.draw_arc(MAP, 101., 1.72, 5.08, 72, Color("d46713"), 5.9, true)
	_screen.draw_arc(MAP, 101., 1.72, 5.08, 72, GOLD, 4.1, true)
	_screen.draw_arc(MAP, 101., 1.72, end, 96, MINT, 5., true)
	_screen.draw_arc(MAP, 90., .57, 2.12, 45, INK, 3., true)
	for i: int in 16:
		var ray := Vector2.from_angle(i * PI / 8.)
		_screen.draw_line(MAP + ray * 97., MAP + ray * 104., INK, 2., true)
	for x: float in [-49., 0., 49.]:
		var y: float = sqrt(7900. - x * x)
		var grid := Color(.54, .65, .945, .14)
		_screen.draw_line(MAP + Vector2(x, -y), MAP + Vector2(x, y), grid, 1., true)
		_screen.draw_line(MAP + Vector2(-y, x), MAP + Vector2(y, x), grid, 1., true)


func _chart(s: float, side: int, x: float) -> Vector2:
	var offset: Vector3 = _axes * (_road.point(s, side, x) - _anchor)
	return ORIGIN + Vector2(offset.x, offset.z) * UNIT


func _road_line(side: int, color: Color, w: float) -> void:
	var line := PackedVector2Array()
	for d: int in range(-105, 298, 5):
		var s: float = _sim.s + d
		var point: Vector2 = _chart(s, side, 0.)
		if point.distance_to(MAP) > 85.:
			if not line.is_empty():
				break
			continue
		@warning_ignore("return_value_discarded")
		line.append(point)
		if s >= ExitRoad04.FINISH:
			break
	if line.size() < 2:
		return
	_screen.draw_polyline(line, INK, w + 5.4, true)
	_screen.draw_polyline(line, color, w, true)
	_screen.draw_polyline(line, Color(.333, .254, .513, .088), 1.4, true)
	if _sim.s > ExitRoad04.FINISH - 151.:
		_flag(line[-1])


func _points() -> void:
	for i: int in range(_sim.freight.next, _sim.freight.items.size()):
		var d: ExitFreight04.Drop = _sim.freight.items[i]
		if d.s - _sim.s > 168.:
			break
		if d.kind in [ExitFreight04.Kind.BLOCK, ExitFreight04.Kind.TUG]:
			continue
		var p := _chart(d.s, d.side, d.x)
		if p.distance_to(MAP) > 81.:
			continue
		var k: Color = GOLD if d.kind == ExitFreight04.Kind.PARCEL else MINT
		_screen.draw_circle(p, 4.7, INK, true, -1., true)
		_screen.draw_circle(p, 3.2, k, true, -1., true)


func _courier() -> void:
	var side: int = -1 if ExitRoad04.split(_sim.truck) else 0
	var p := _chart(_sim.truck, side, _sim.truck_x())
	if p.distance_to(MAP) > 80.:
		return
	_screen.draw_rect(Rect2(p - Vector2(4, 7), Vector2(8, 14)), INK)
	_screen.draw_rect(Rect2(p - Vector2(2.5, 5), Vector2(5, 9)), MINT)
	_screen.draw_rect(Rect2(p - Vector2(2.5, 3), Vector2(5, 2)), INK)


func _flag(p: Vector2) -> void:
	var q: Vector2 = p + Vector2.DOWN * 3.
	_screen.draw_line(q, q + Vector2.UP * 29., INK, 4., true)
	for i: int in 4:
		for j: int in 3:
			var ink: Color = MILK if (i + j) % 2 == 0 else INK
			_screen.draw_rect(Rect2(q + Vector2(i * 5., j * 5. - 28.), Vector2(5., 5.)), ink)
