extends RefCounted
## The reticle uses the same range, armour and chime memory as the order.


func attack(h: SilentHUD06) -> void:
	var s: SilentRun06 = h.state
	var shot: SilentShot06 = s.orders.shot
	var victim: int = h.target if h.target >= 0 else shot.nearest(s)
	if victim < 0 or victim >= s.watch.guards.size():
		return
	var g: SilentWarden06 = s.watch.guards[victim]
	if g.scrapped:
		return
	var legal: bool = s.orders.can_act() and shot.viable(s, victim)
	var ink: Color = h.MINT if legal else h.WARN
	var origin := h.project(s.runner.at, 1.33)
	var target := h.project(g.at, 1.96)
	h.draw_dashed_line(origin, target, h.NIGHT, 5., 8., false, true)
	h.draw_dashed_line(origin, target, ink, 2.6, 8., false, true)
	h.draw_arc(target, 26., .0, TAU, 36, h.NIGHT, 5.3, true)
	h.draw_arc(target, 26., .0, TAU, 36, ink, 2.7, true)
	for i: int in 4:
		var dir := Vector2.from_angle(i * PI * .5)
		h.draw_line(target + dir * 16., target + dir * 34., ink, 2.9, true)
	_prediction(h, g, target, legal)


func _prediction(h: SilentHUD06, g: SilentWarden06, target: Vector2, ready: bool) -> void:
	var s: SilentRun06 = h.state
	var shot: SilentShot06 = s.orders.shot
	var box := h.note(target, Vector2(224., 65.), 52.)
	h.badge(box, h.MINT if ready else h.WARN)
	if not ready:
		var reason: StringName = &"SILENT__LOW" if not s.orders.can_act() else &"SILENT__BLOCKED"
		if s.orders.rounds == 0:
			reason = &"SILENT__DRY"
		h.label(tr(reason), box.grow(-8.), 16)
		return
	var damage: int = shot.damage(s.runner.at, g)
	var title: StringName = &"SILENT__FRONT" if damage == 1 else &"SILENT__SMART"
	if g.armour <= damage and damage == 1:
		title = &"SILENT__FINISH"
	if s.runner.at.distance_to(g.at) <= shot.GRIP:
		title = &"SILENT__CUT"
	h.title(tr(title), Rect2(box.position + Vector2(8., 9.), Vector2(204., 22.)), 18)
	var info: String = tr(&"SILENT__TARGET").format({"n": damage})
	h.label(info, Rect2(box.position + Vector2(9., 33.), Vector2(205., 26.)), 15, h.MINT)


func chime(h: SilentHUD06) -> void:
	var s: SilentRun06 = h.state
	if s.watch.charge > 0 or not s.orders.can_act():
		return
	if h.aiming and h.cursor.distance_to(s.runner.at) > s.watch.CHIME_RANGE:
		return
	var at: Vector2 = h.cursor if h.cursor.is_finite() else s.watch.suggest(s.roof, s.runner.at)
	var w: SilentWatch06 = s.watch
	var selected: int = w.dispatch.prediction(w.guards, at, w.AUDIBLE)
	var p: Vector2 = h.project(at, .168)
	var heard: int = 0
	for i: int in w.guards.size():
		var g: SilentWarden06 = w.guards[i]
		if g.scrapped or (g.mode == g.Mode.TRACK and g.sees):
			continue
		if g.at.distance_to(at) > w.AUDIBLE or (selected != -1 and selected != i):
			continue
		heard += 1
		var witness := h.project(g.at, .156)
		h.draw_dashed_line(p, witness, h.NIGHT, 5.7, 9., false, true)
		h.draw_dashed_line(p, witness, h.MINT, 2.71, 9., false, true)
		h.draw_arc(witness, 18., .0, TAU, 27, h.NIGHT, 5.4, true)
		h.draw_arc(witness, 18., .0, TAU, 27, h.MINT, 2.5, true)
	_sound(h, p, heard, selected != -1)


func _sound(h: SilentHUD06, p: Vector2, heard: int, repeat: bool) -> void:
	var tint: Color = h.MINT if heard else h.WARN
	var opacity: float = 1. if not h.moving else .5 + .5 * sin(h.state.tick * .177)
	h.draw_circle(p, 8., h.NIGHT, true, -1., true)
	h.draw_circle(p, 4., tint, true, -1., true)
	for i: int in 3:
		var radius: float = 12. + 6. * i + opacity * 4.
		for a: float in [0., PI]:
			h.draw_arc(p, radius, a - .673, a + .673, 19, h.NIGHT, 4.7, true)
			h.draw_arc(p, radius, a - .673, a + .673, 19, tint, 2.41, true)
	var r := h.note(p, Vector2(214., 38.), 43.)
	h.badge(r, tint)
	var key: StringName = &"SILENT__DECOY" if repeat and heard else &"SILENT__BAIT"
	h.label(tr(key).format({"n": heard}), r.grow(-6.), 17, tint)
