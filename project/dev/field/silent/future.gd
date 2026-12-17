extends RefCounted
## Simulate only the consequence of End Turn. Deck geometry is shared read-only.
## The patrol gets its own suspicion, navigation and dispatch state.
var paths: Array[PackedVector2Array] = []
var gun: int = -1
var source := Vector2.ZERO
var harm: int
var spotted: bool
var lost: bool
var report: bool
var escaped: bool
var _stamp: Array[int] = []


func draw(h: SilentHUD06) -> void:
	var s: SilentRun06 = h.state
	if h.slot == 2 or (not s.survey and h.slot != 4):
		return
	if s.orders.busy() or s.operating >= 0 or s.runner.speed > .0:
		return
	if not s.runner.route.is_empty() or s.orders.available <= .0:
		return
	var key: Array[int] = [s.sector, s.orders.turn, s.watch.steps, s.orders.shots, s.orders.strikes]
	if key != _stamp:
		_stamp = key
		wait_here(s)
	for i: int in paths.size():
		if not s.watch.guards[i].scrapped:
			_route(h, paths[i], h.WARN if gun == i else h.PAPER)
	if gun >= 0:
		_line(h, s.runner.at)
	_receipt(h)


func wait_here(s: SilentRun06) -> void:
	var copy := SilentRun06.new(s.roofs)
	copy.roof = s.roof
	copy.watch = s.watch.projection()
	copy.runner.spawn(s.runner.at)
	copy.runner.tucked = s.runner.tucked
	copy.orders.hp = s.orders.hp
	copy.orders.rounds = s.orders.rounds
	paths.clear()
	for g: SilentWarden06 in copy.watch.guards:
		paths.append(PackedVector2Array([g.at]))
	gun = -1
	var cmd := SilentIntent06.new()
	cmd.end_turn = true
	copy.advance(cmd)
	cmd.end_turn = false
	while copy.orders.patrol > 0 and copy.outcome.is_empty():
		copy.advance(cmd)
		if copy.orders.shot.active():
			gun = copy.orders.shot.aim
			source = copy.orders.shot.origin
		elif copy.orders.patrol % 10 == 0:
			for i: int in paths.size():
				@warning_ignore("return_value_discarded")
				paths[i].append(copy.watch.guards[i].at)
	harm = s.orders.hp - copy.orders.hp
	spotted = copy.scanned > 0
	lost = copy.outcome == &"loss"
	report = copy.watch.reports > s.watch.reports
	escaped = copy.watch.escapes > 0


func _route(h: SilentHUD06, path: PackedVector2Array, colour: Color) -> void:
	if path[0].distance_to(path[-1]) < .16:
		return
	var node: Vector2 = h.project(path[0], .087)
	for i: int in range(1, path.size()):
		var end: Vector2 = h.project(path[i], .087)
		if node.distance_squared_to(end) < 12.:
			continue
		var forward: Vector2 = node.direction_to(end)
		var bar: Vector2 = forward.orthogonal() * 5.
		if i % 3 == 1 or i == path.size() - 1:
			var base: Vector2 = end - forward * 5.
			h.draw_polyline([base + bar, end, base - bar], h.NIGHT, 6., true)
			h.draw_polyline([base + bar, end, base - bar], colour, 2.4, true)
		else:
			h.draw_circle(end, 2.84, h.NIGHT, true, -1., true)
			h.draw_circle(end, 1.55, colour, true, -1., true)
		node = end


func _line(h: SilentHUD06, at: Vector2) -> void:
	var a: Vector2 = h.project(source, 1.65)
	var b: Vector2 = h.project(at, 1.245)
	h.draw_dashed_line(a, b, h.NIGHT, 6., 12., false, true)
	h.draw_dashed_line(a, b, h.WARN, 3.1, 12., false, true)
	h.draw_arc(b, 23., .0, TAU, 28, h.NIGHT, 6., true)
	h.draw_arc(b, 23., .0, TAU, 28, h.WARN, 3., true)


func _receipt(h: SilentHUD06) -> void:
	var key: StringName = &"SILENT__END_SAFE"
	if lost:
		key = &"SILENT__END_LOSS"
	elif report:
		key = &"SILENT__END_ALARM"
	elif harm:
		key = &"SILENT__END_DAMAGE"
	elif escaped:
		key = &"SILENT__END_ESCAPE"
	elif spotted:
		key = &"SILENT__END_EYE"
	var words: String = tr(key).format({"n": harm})
	var tint: Color = h.WARN if lost or report or harm or spotted else h.MINT
	var r := Rect2(486., 91., 308., 34.)
	h.badge(r, tint)
	h.label(words, r.grow(-5.), 16, h.PAPER)
