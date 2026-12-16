extends RefCounted
## The four bars show the runner's noise. The outer ring is the reusable chime.


func draw(h: SilentHUD06) -> void:
	var origin := Vector2(18., 717.)
	var p := PackedVector2Array(
		[
			Vector2(0., 13.),
			Vector2(14., 0.),
			Vector2(167., 0.),
			Vector2(167., 36.),
			Vector2(138., 58.),
			Vector2(14., 58.),
			Vector2(0., 45.)
		]
	)
	var inks := PackedColorArray()
	for i: int in p.size():
		@warning_ignore("return_value_discarded")
		inks.append(Color(h.NIGHT, .957 - .00354 * p[i].x))
		p[i] += origin
	h.draw_polygon(p, inks)
	@warning_ignore("return_value_discarded")
	p.append(p[0])
	var edge := PackedColorArray()
	for pt: Vector2 in p:
		@warning_ignore("return_value_discarded")
		edge.append(Color(h.BLUE, clampf(1.2 - .0067 * (pt.x - origin.x), .044, .93)))
	h.draw_polyline_colors(p, edge, 2.1, true)
	_ear(h, origin + Vector2(34., 27.))
	_bars(h, origin)


func _bars(h: SilentHUD06, origin: Vector2) -> void:
	var s: SilentRun06 = h.state
	var n: int = 4 if s.runner.loud else (1 if s.runner.speed < .085 and s.tick > 78 else 2)
	var fill: Color = h.AMBER if s.runner.loud else h.BLUE.lerp(h.MINT, .54)
	for i: int in 4:
		var key := origin + Vector2(67. + i * 17.64, 38.)
		var tone: Color = fill if i < n else Color("4a5f80")
		h.draw_line(key + Vector2(1., 3.), key + Vector2(4., -16.), Color(h.NIGHT, .661), 10., true)
		h.draw_line(key, key + Vector2(3., -17.), tone, 9.1, true)
		h.draw_circle(key, 4.52, tone, true, -1., true)
		h.draw_circle(key + Vector2(3., -17.), 4.52, tone, true, -1., true)
	if s.watch.charge > 0:
		var start: float = -PI * .5
		h.draw_arc(
			origin + Vector2(34., 28.),
			23.,
			start,
			start + TAU * (1. - s.watch.charge / 434.),
			32,
			h.MINT,
			2.8,
			true
		)


func _ear(h: SilentHUD06, c: Vector2) -> void:
	var p := PackedVector2Array()
	for i: int in 21:
		var a: float = lerpf(-2.87, .635, i / 20.)
		@warning_ignore("return_value_discarded")
		p.append(c + Vector2(0., -4.) + Vector2.from_angle(a) * 13.)
	for end: Vector2 in [
		Vector2(4., 10.), Vector2(.0, 16.), Vector2(-3., 18.), Vector2(-7., 17.), Vector2(-10., 14.)
	]:
		@warning_ignore("return_value_discarded")
		p.append(c + end)
	h.draw_polyline(p, h.PAPER, 3.8, true)
	var fold := PackedVector2Array()
	for point: Vector2 in [
		Vector2(5., -6.),
		Vector2(3., -9.),
		Vector2(-1., -10.),
		Vector2(-6., -7.),
		Vector2(-7., -4.),
		Vector2(-4., -3.),
		Vector2(-3., .0),
		Vector2(-4., 3.),
		Vector2(-8., 4.)
	]:
		@warning_ignore("return_value_discarded")
		fold.append(c + point)
	h.draw_polyline(fold, h.PAPER, 3.6, true)
