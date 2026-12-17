extends RefCounted
## Hover uses the path that a click would actually follow. Breakpoints show
## where the last action becomes unavailable and where enemies take over.
var _target := preload("res://dev/field/silent/targeting.gd").new()
var _path := PackedVector2Array()
var _goal := Vector2.INF
var _source := Vector2.INF
var _floor: int = -1
var _budget: float = -1.
var _quick: bool
var _beyond: bool
var _threat: bool
var _cost: float
var _mark := Vector2.INF
var _line := PackedVector2Array()
var _risk := PackedByteArray()


func draw(h: SilentHUD06) -> void:
	var s: SilentRun06 = h.state
	if s.orders.busy() or s.operating >= 0:
		return
	if h.target >= 0 or h.slot == 0:
		_target.attack(h)
	elif h.slot == 2:
		_target.chime(h)
	elif h.cursor.is_finite() and s.runner.speed < .04 and h.cursor.distance_to(s.runner.at) > .613:
		_preview(h)
	elif not s.runner.route.is_empty():
		_limit(h)


func _limit(h: SilentHUD06) -> void:
	var s: SilentRun06 = h.state
	var point: Vector2 = s.runner.at
	var walk: float = s.orders.available * s.orders.pace(h.quick)
	for p: Vector2 in s.runner.route:
		var len: float = p.distance_to(point)
		if len > walk:
			var at := h.project(point.move_toward(p, walk), .07)
			if Rect2(31., 122., 1218., 463.).has_point(at):
				_brake(h, at)
			return
		walk -= len
		point = p


func _preview(h: SilentHUD06) -> void:
	var s: SilentRun06 = h.state
	var changed: bool = (
		_goal != h.cursor or _floor != s.orders.turn or _budget != s.orders.available
	)
	if changed or _source != s.runner.at or h.quick != _quick:
		_budget = s.orders.available
		_floor = s.orders.turn
		_goal = h.cursor
		_source = s.runner.at
		_quick = h.quick
		_path = s.roof.path(_source, _goal)
		_measure(s)
	if _path.is_empty():
		return
	var before := h.project(_source, .095)
	for i: int in _line.size():
		var p := h.project(_line[i], .094)
		var ink: Color = h.PAPER if _risk[i] == 2 else (h.WARN if _risk[i] == 1 else h.MINT)
		h.draw_line(before, p, h.NIGHT, 5.2, true)
		h.draw_line(before, p, ink, 2.71, true)
		before = p
	if _mark.is_finite():
		_brake(h, h.project(_mark, .07))
	_destination(h, before)


func _measure(s: SilentRun06) -> void:
	_line.clear()
	_risk.clear()
	_cost = .0
	_mark = Vector2.INF
	_threat = false
	var step: float = s.orders.pace(_quick)
	var before := _source
	for point: Vector2 in _path:
		var dist: float = before.distance_to(point)
		var n: int = maxi(1, ceili(dist / .34))
		for i: int in n:
			var v: Vector2 = before.lerp(point, (i + 1.) / n)
			_cost += dist / n / step
			var risk: int = _danger(s, v)
			if _cost > s.orders.available:
				risk = 2
				if not _mark.is_finite():
					_mark = v.move_toward(before, (_cost - s.orders.available) * step)
			_threat = _threat or risk == 1
			@warning_ignore("return_value_discarded")
			_line.append(v)
			@warning_ignore("return_value_discarded")
			_risk.append(risk)
		before = point
	_beyond = _cost > s.orders.available + .01


func _danger(s: SilentRun06, point: Vector2) -> int:
	for g: SilentWarden06 in s.watch.guards:
		if not g.scrapped and g.visible_from(s.roof, point, s.watch.disabled > 0):
			return 1
	return 0


func _brake(h: SilentHUD06, centre: Vector2) -> void:
	h.draw_circle(centre, 11., h.NIGHT, true, -1., true)
	h.draw_arc(centre, 11., .0, TAU, 17, h.PAPER, 2., true)
	for side: int in [-1, 1]:
		var edge := centre + Vector2(3.3 * side, 0.)
		h.draw_line(edge + Vector2.UP * 5., edge + Vector2.DOWN * 5., h.PAPER, 2.8, true)


func _destination(h: SilentHUD06, point: Vector2) -> void:
	var s: SilentRun06 = h.state
	var ink: Color = h.WARN if _threat else h.MINT
	h.draw_circle(point, 11., h.NIGHT, true, -1., true)
	h.draw_arc(point, 10., .0, TAU, 24, ink, 2.7, true)
	h.draw_circle(point, 3.8, ink, true, -1., true)
	var box := h.note(point, Vector2(222., 41.), 37.)
	var metric: String = tr(&"SILENT__AP").format(
		{"n": String.num(_cost * s.orders.pace(_quick), 1)}
	)
	var reserve: float = s.orders.available - _cost
	var status: StringName = &"SILENT__RESERVE" if reserve >= s.orders.STEP else &"SILENT__SPENT"
	if _beyond:
		status = &"SILENT__LONG"
	if _threat:
		status = &"SILENT__IN_VIEW"
	h.badge(box, ink)
	h.label(metric, Rect2(box.position + Vector2(8., 1.), Vector2(68., 37.)), 16)
	var extra: int = ceili(maxf(0., -reserve) / (s.orders.STEP * 2.))
	var info: String = tr(status).format({"n": s.orders.turn + extra})
	h.label(info, Rect2(box.position + Vector2(83., 1.), Vector2(123., 37.)), 16, ink)
	if s.roof.screened(_goal) and not _quick:
		_shield(h, point - Vector2(.0, 29.))


func _shield(h: SilentHUD06, p: Vector2) -> void:
	var shape := PackedVector2Array(
		[
			p + Vector2(-9., -9.),
			p + Vector2(9., -9.),
			p + Vector2(9., .0),
			p + Vector2(6., 6.),
			p + Vector2(.0, 11.),
			p + Vector2(-7., 6.),
			p + Vector2(-9., .0)
		]
	)
	h.draw_colored_polygon(shape, h.NIGHT)
	@warning_ignore("return_value_discarded")
	shape.append(shape[0])
	h.draw_polyline(shape, h.MINT, 2.6, true)
	h.draw_line(p + Vector2(-.0, -6.), p + Vector2(.0, 6.), h.MINT, 3.2, true)
