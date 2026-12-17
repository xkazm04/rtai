extends RefCounted
## Physical objectives can be picked by touching the badge or the device.
const POSTS: Array[StringName] = [
	&"SILENT__LIFT",
	&"SILENT__VENT",
	&"SILENT__TALLY",
	&"SILENT__STRIP",
	&"SILENT__RELAY",
	&"SILENT__BOAT"
]


func draw(h: SilentHUD06) -> void:
	var s: SilentRun06 = h.state
	for i: int in s.roof.marks.size():
		var post: SilentMark06 = s.roof.marks[i]
		if post.done or not post.online or s.operating == i:
			continue
		var distance: float = post.at.distance_to(s.runner.at)
		if distance < 1.28:
			continue
		var goal: bool = i == s.objective() or i == s.runner.target
		if goal or s.survey or distance < 9.91:
			_pin(h, i, goal)
	for i: int in s.watch.guards.size():
		var unit: SilentWarden06 = s.watch.guards[i]
		if unit.scrapped:
			continue
		_vitals(h, unit, i)
		if unit.mode != unit.Mode.ROUND or unit.certainty > .038:
			_alert(h, unit)
	if s.watch.echo_age > 0:
		_ping(h, s.watch.echo)


func _pin(h: SilentHUD06, i: int, goal: bool) -> void:
	var p: Vector2 = h.markers[i]
	var colour: Color = h.MINT if goal else h.AMBER
	var size: float = 13. if goal else 10.
	_diamond(h, p, size + 4., h.NIGHT)
	_diamond(h, p, size + 1., colour)
	_diamond(h, p, size * .64, h.OPAQUE)
	if goal:
		_diamond(h, p, size * .327, h.PAPER)
	if h.state.survey or (not goal and h.target < 0 and not h.cursor.is_finite()):
		var words: String = tr(POSTS[h.state.roof.marks[i].kind])
		var box := Rect2(clampf(p.x - 81., 27., 1092.), p.y + 21., 162., 29.)
		h.plate(box, Color(h.NIGHT, .92), 6.)
		h.label(words, box.grow(-2.), 15, colour)


func _diamond(h: SilentHUD06, p: Vector2, r: float, tone: Color) -> void:
	h.draw_colored_polygon(
		PackedVector2Array(
			[p + Vector2.UP * r, p + Vector2.RIGHT * r, p + Vector2.DOWN * r, p + Vector2.LEFT * r]
		),
		tone
	)


func _vitals(h: SilentHUD06, g: SilentWarden06, i: int) -> void:
	var p: Vector2 = h.project(g.at, 2.935)
	if not Rect2(31., 98., 1218., 527.).has_point(p):
		return
	var s: SilentRun06 = h.state
	var ready: bool = s.orders.can_act() and s.orders.shot.viable(s, i)
	var shade: Color = h.MINT if ready else h.PAPER
	var r := Rect2(p - Vector2(22., 4.), Vector2(44., 9.))
	h.plate(r.grow(3.), h.NIGHT, 2.)
	for n: int in 2:
		var at := p + Vector2(-21. + n * 22., -3.)
		h.plate(Rect2(at, Vector2(20., 6.)), shade if n < g.armour else h.OPAQUE, 2.)
	if ready:
		h.draw_colored_polygon(
			[p + Vector2(-6., 8.), p + Vector2(6., 8.), p + Vector2(.0, 16.)], h.NIGHT
		)
		h.draw_colored_polygon(
			[p + Vector2(-3., 9.), p + Vector2(3., 9.), p + Vector2(.0, 13.)], h.MINT
		)


func _alert(h: SilentHUD06, g: SilentWarden06) -> void:
	var p: Vector2 = h.project(g.at, 2.935) - Vector2(35., .0)
	if not Rect2(26., 76., 1228., 608.).has_point(p):
		return
	var danger: bool = g.sees or g.certainty > .1
	var tone: Color = h.AMBER.lerp(h.WARN, g.certainty) if danger else h.BLUE
	h.draw_circle(p, 12., h.NIGHT, true, -1., true)
	h.draw_arc(p, 11., .0, TAU, 22, Color(tone, .54), 1.6, true)
	if danger:
		h.draw_arc(p, 13., -PI * .5, TAU * g.certainty - PI * .5, 25, tone, 3.3, true)
		h.draw_line(p + Vector2.UP * 6., p + Vector2.DOWN, tone, 3.3, true)
		h.draw_circle(p + Vector2.DOWN * 5., 1.66, tone, true, -1., true)
	else:
		h.draw_circle(p, 2.1, tone, true, -1., true)
		for a: int in [-1, 1]:
			h.draw_arc(p, 6.1, a * PI * .5 - .83, a * PI * .5 + .83, 11, tone, 2.2, true)


func _ping(h: SilentHUD06, point: Vector2) -> void:
	var p := h.project(point, .138)
	var tone := Color(h.MINT, minf(1., h.state.watch.echo_age / 18.))
	h.draw_circle(p, 5., h.NIGHT, true, -1., true)
	h.draw_circle(p, 3., tone, true, -1., true)
	for i: int in 2:
		var r: float = 9. + i * 5.2
		for a: float in [.0, PI]:
			h.draw_arc(p, r, a - .741, a + .741, 14, tone, 2.2, true)
