extends RefCounted
## Cutaway panel only while the normal orders are hidden. The word, the
## contact and the change to HP or armour share one fixed simulation tick.


func draw(h: SilentHUD06) -> void:
	var s: SilentRun06 = h.state
	var shot: SilentShot06 = s.orders.shot
	var at: Vector2 = (
		h.project(s.recall.point, 1.29) if not shot.active() else h.project(shot.dest, 1.63)
	)
	var t: int = shot.age - shot.HIT if shot.active() else s.recall.age - s.recall.IMPACT
	if not h.moving:
		_caption(h, t)
		return
	_frame(h, at, t)
	if t >= -1 and t <= 25:
		_stamp(h, at, t, _word(shot))
	_caption(h, t)


func _word(shot: SilentShot06) -> String:
	if not shot.active():
		return tr(&"SILENT__CRASH")
	if shot.blade:
		return tr(&"SILENT__SLASH")
	if shot.incoming or (shot.power == 1 and not shot.finisher):
		return tr(&"SILENT__CLANK")
	return tr(&"SILENT__CRACK")


func _frame(h: SilentHUD06, focus: Vector2, tick: int) -> void:
	for y: int in [0, 800]:
		var sign_y: float = 1. if y == 0 else -1.
		var a := Vector2(-4., y + 34.)
		var b := Vector2(1284., y - 34.)
		h.draw_line(a, b, h.NIGHT, 96.)
		h.draw_line(a + Vector2.UP * sign_y * 6., b, h.PAPER, 88.)
		h.draw_line(a + Vector2.UP * sign_y * 7., b, h.NIGHT, 82.)
		for i: int in 33:
			var start: Vector2 = a.lerp(b, (i + sin(i * 5.37) * .713) / 32.)
			var d: Vector2 = start.direction_to(focus)
			var n: Vector2 = Vector2.RIGHT * (.74 + i % 4)
			var pulse: float = 1. - smoothstep(0., 14., absf(tick))
			var length: float = 46. + 76. * pulse + 54. * sin(i * 3.652)
			length = minf(length, start.distance_to(focus) * .37)
			h.draw_colored_polygon([start + n, start - n, start + d * length], h.NIGHT)


func _stamp(h: SilentHUD06, target: Vector2, tick: int, sound: String) -> void:
	var punch: float = smoothstep(-2., 2., tick) * (1. - smoothstep(4., 13., tick))
	var height: float = 57. + punch * 13. - smoothstep(19., 25., tick) * 28.
	var side: float = 1. if target.x > 640. else -1.
	var centre := Vector2(
		clampf(target.x + 82. * side, 227., 1050.),
		clampf(target.y - 182. - tick * 1.13, 144., 405.)
	)
	var rect := Rect2(centre - Vector2(178., 54.), Vector2(356., 108.))
	var points := PackedVector2Array()
	for i: int in 24:
		var step: float = TAU * i / 24.
		var m: float = .95 if i % 2 else 1.27 + .153 * sin(i * 5.78)
		var d := Vector2(cos(step) * 144., sin(step) * 61.)
		var vertex := centre + d * m + Vector2(.0, -d.x * .086)
		@warning_ignore("return_value_discarded")
		points.append(vertex)
	h.draw_colored_polygon(points, h.NIGHT)
	@warning_ignore("return_value_discarded")
	points.append(points[0])
	h.draw_polyline(points, h.PAPER, 2.71, true)
	var shadow := Rect2(rect.position + Vector2(-3., 5.), rect.size)
	h.title(sound, shadow, roundi(height), h.WARN)
	h.title(sound, rect, roundi(height), h.PAPER)


func _caption(h: SilentHUD06, tick: int) -> void:
	var shot: SilentShot06 = h.state.orders.shot
	var tag: StringName = &"SILENT__RECALL"
	var answer: String
	if shot.active():
		tag = &"SILENT__CUT" if shot.blade else &"SILENT__SHOOT"
		if shot.finisher and not shot.blade:
			tag = &"SILENT__FINISH"
		elif shot.incoming:
			tag = &"SILENT__RETALIATE"
		elif h.state.orders.patrol > 0:
			tag = &"SILENT__AMBUSH"
		elif not shot.blade and shot.power == 2:
			tag = &"SILENT__PRECISION"
		answer = tr(&"SILENT__HARM").format({"n": shot.power})
		if shot.killed:
			answer = tr(&"SILENT__FALL")
		elif shot.incoming and shot.power == 1:
			answer = tr(&"SILENT__BRACE")
	else:
		answer = tr(&"SILENT__FALL")
	var r := Rect2(409., 673., 462., 52.)
	h.badge(r, h.PAPER)
	h.title(tr(tag), Rect2(431., 682., 218., 34.), 22)
	var response := Rect2(662., 678., 200., 42.)
	h.plate(response, h.WARN if tick >= 0 else h.OPAQUE)
	if tick >= 0:
		h.label(answer, response.grow(-6.), 20, h.PAPER)
	else:
		h.plate(Rect2(674., 693., maxf(1., (1. + tick / 26.) * 167.), 11.), h.PAPER)
