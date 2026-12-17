extends RefCounted
## Command highlights, health strips and tactical selection.
const Ranks = preload("res://dev/field/dock/ranks.gd")
const R = DockPiece08.Role


func flags(h: DockCanvas08) -> void:
	for p: DockPiece08 in h.s.units:
		if p.hp <= 0:
			continue
		var bar: float = 30. if p.role <= R.MARINE else 48.
		var top: Vector2 = p.at - Vector2(0, p.height() * .94 + 6)
		var tone: Color = h.CHERRY if p.hostile() else h.TEAL
		if p.role in [R.FORGE, R.RADIO]:
			var visible: Vector2 = h.input.scope.project(top)
			top = h.input.scope.ground(visible.clamp(Vector2(82, 148), Vector2(1187, 598)))
			if visible.x < -24. or visible.x > 1304.:
				continue
			bar = 105.
			var key: StringName = &"DOCK__FORGE" if p.role == R.FORGE else &"DOCK__RADIO"
			if p.role == R.RADIO:
				_armor(h, top)
			h.slab(Rect2(top - Vector2(45, 28), Vector2(90, 24)), h.INK, tone)
			h.stamp(
				TranslationServer.translate(key),
				Rect2(top - Vector2(43, 27), Vector2(86, 22)),
				14,
				h.CREAM,
				true
			)
		if p.selected or p.hp < DockPiece08.HEALTH[p.role] or p.hostile() or not p.mobile():
			h.meter(Rect2(top - Vector2(bar * .5, 0), Vector2(bar, 4)), p.fraction(), tone)
		if p.stun > h.s.tick:
			var arc: float = h.s.tick * .08
			h.draw_arc(p.center(), p.radius() + 7, arc, arc + 4., 24, h.SKY, 3., true)
			h.draw_line(top + Vector2(-2, -15), top + Vector2(1, -6), h.SKY, 3.5, true)
	for i: int in 2:
		_flag(h, i)


func _armor(h: DockCanvas08, top: Vector2) -> void:
	var battery: int = h.s.battery.active(h.s)
	if battery == 0:
		return
	var level := Rect2(top - Vector2(57, 57), Vector2(114, 24))
	h.slab(level, Color("3c1723"), h.GOLD, 5.)
	var percent := roundi(h.s.battery.REDUCTION * 100. * battery)
	var word := TranslationServer.translate(&"DOCK__ARMOR").format({"n": percent})
	h.stamp(word, level, 14, h.GOLD)
	for i: int in 2:
		var p := top + Vector2(-54 + 108 * i, -16)
		h.dot(p, 8., h.INK)
		h.dot(p, 5., h.GOLD if h.s.battery.live(h.s, i) else Color("4a3831"))


func _flag(h: DockCanvas08, index: int) -> void:
	var owner: int = h.s.pumps[index]
	var col: Color = h.GOLD if not owner else h.TEAL if owner > 0 else h.CHERRY
	var base: Vector2 = DockLanes08.PUMPS[index] + Vector2(-36, -77 if not index else 58)
	var title: StringName = &"DOCK__POWER" if owner > 0 else &"DOCK__PUMP"
	h.slab(Rect2(base, Vector2(72, 23)), h.INK, col)
	h.stamp(TranslationServer.translate(title), Rect2(base, Vector2(72, 23)), 14, col, true)


func target(h: DockCanvas08) -> void:
	var s: DockFront08 = h.s
	var pos: Vector2 = h.input.scope.ground(h.input.pointer)
	var ago: int = s.tick - s.issued
	if ago >= 0 and ago < 66:
		_orders(h, ago)
	if ago < 40:
		h.ring(s.placed, 11. + ago * .59, Color(h.TEAL, 1. - ago / 40.), 4.)
		h.draw_line(s.placed - Vector2(0, 24), s.placed, h.TEAL, 2.)
	if h.pilot:
		return
	Ranks.plan(h)
	Ranks.flag_paint(h)
	if s.ops.armed == DockOrders08.Card.RALLY:
		return
	if h.input.drag.is_finite():
		var selection := Rect2(h.input.drag, pos - h.input.drag).abs()
		h.draw_rect(selection, Color(h.TEAL, .16))
		h.draw_rect(selection, h.TEAL, false, 1.5)
	if h.input.scope.zoom > 1.08 and h.input.scope.WINDOW.has_point(h.input.pointer):
		return
	if not h.input.FIELD.has_point(h.input.pointer):
		return
	var point: Vector2 = pos.clamp(DockLanes08.MIN, DockLanes08.MAX)
	if s.ops.armed == DockOrders08.Card.GUN:
		var color: Color = h.TEAL if s.ops.buildable(s, pos) else h.CHERRY
		h.ring(pos, 255., color, 1.4, 1.)
		h.sprites.draw(h, 2, pos, 73, Color(color, .82))
	elif s.ops.armed == DockOrders08.Card.EMP:
		h.dot(pos, 124., Color(h.SKY, .24))
		h.ring(pos, 124., h.SKY, 2., 1.)
	else:
		var who: int = s.ops.pick(s, point, false)
		if who >= 0:
			h.ring(s.units[who].at, s.units[who].radius() + 5, h.CHERRY, 3.)


func _orders(h: DockCanvas08, age: int) -> void:
	for p: DockPiece08 in h.s.units:
		if not p.selected or p.path.is_empty():
			continue
		var point: Vector2 = p.at
		var color: Color = h.TEAL if p.focus < 0 else h.GOLD
		for i: int in range(0, p.path.size(), 4):
			var next: Vector2 = p.path[i]
			h.draw_line(point, next, Color(h.INK, .58 * (1. - age / 66.)), 2.8, true)
			h.draw_line(point, next, Color(color, 1. - age / 66.), 1.45, true)
			point = next
		h.ring(p.goal, 10., Color(color, 1. - age / 66.), 2.5)
