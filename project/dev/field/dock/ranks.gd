extends RefCounted
## A unit portrait is also a command target. Show its place in the battle
## and its firing radius before the player commits to narrowing a selection.


static func paint(h: DockCanvas08) -> void:
	var s: DockFront08 = h.s
	var who: int = -1 if h.pilot else h.input.picked(s, h.input.pointer)
	var count: int = 0
	for p: DockPiece08 in s.units:
		if not p.selected:
			continue
		var at: Vector2 = h.input.portrait(count)
		if p.id == who:
			h.slab(Rect2(at - Vector2(13, 30), Vector2(26, 34)), h.INK, h.GOLD, 4.)
		h.draw_texture_rect_region(
			h.sprites.MEN, Rect2(at - Vector2(14, 29), Vector2(29, 29)), h.sprites.troop(p.role, 0)
		)
		h.meter(Rect2(at + Vector2(-12, 0), Vector2(24, 2.5)), p.fraction(), h.TEAL)
		count += 1


static func tip(h: DockCanvas08, fallback: StringName) -> StringName:
	if h.pilot:
		return fallback
	if h.input.picked(h.s, h.input.pointer) >= 0:
		return &"DOCK__SQUAD_PAD" if h.input.pad else &"DOCK__SQUAD"
	if h.s.tick < h.s.until or h.input.over(h.input.pointer) >= 0:
		return fallback
	if h.s.tick % 510 > 310:
		return &"DOCK__ADD_PAD" if h.input.pad else &"DOCK__ADD"
	return fallback


static func plan(h: DockCanvas08) -> void:
	var who: int = h.input.picked(h.s, h.input.pointer)
	if who >= 0:
		var robot: DockPiece08 = h.s.units[who]
		h.ring(robot.at, robot.radius() + 10., h.GOLD, 4.)
		h.ring(robot.at, robot.RANGE[robot.role], Color(h.GOLD, .67), 1.7, 1.)
		_route(h, robot)
		return
	# Draw one representative line for a column. Each robot keeps its own
	# slot and routes around obstructions when it reaches each waypoint.
	for p: DockPiece08 in h.s.units:
		if p.selected and not p.queued.is_empty():
			_route(h, p)
			return


static func _route(h: DockCanvas08, p: DockPiece08) -> void:
	var here := p.goal
	var n := 0
	for order: Vector3 in p.queued:
		var aim := int(order.z)
		if aim >= 0 and not h.s.living(aim):
			continue
		var point := Vector2(order.x, order.y) if aim < 0 else h.s.units[aim].at
		point = point.clamp(DockLanes08.MIN, DockLanes08.MAX)
		n += 1
		var color: Color = h.GOLD if aim >= 0 else h.TEAL
		h.draw_dashed_line(here, point, h.INK, 3.9, 8.)
		h.draw_dashed_line(here, point, color, 1.8, 8.)
		here = point
		var bounds := Rect2(point - Vector2(12, 12), Vector2(24, 24))
		h.slab(bounds, h.INK, color, 6.)
		h.stamp(str(n), bounds, 16, color, true)


static func flag_tip(h: DockCanvas08, fallback: StringName) -> StringName:
	var armed: int = h.s.ops.armed
	if armed == DockOrders08.Card.RALLY:
		if h.s.banner == &"DOCK__BLOCKED" and h.s.tick < h.s.until:
			return h.s.banner
		return &"DOCK__SET_FLAG"
	if armed < 0 and h.s.ops.forge.hit(h.s, h.input.scope.ground(h.input.pointer)):
		return &"DOCK__FORGE_TIP"
	return fallback


static func flag_paint(h: DockCanvas08) -> void:
	var flag: Vector2 = h.s.ops.forge.flag
	if flag.is_finite():
		_pin(h, flag, h.TEAL)
	var pos: Vector2 = h.input.pointer
	if not h.input.FIELD.has_point(pos):
		return
	if h.input.scope.zoom > 1.08 and h.input.scope.WINDOW.has_point(pos):
		return
	var point: Vector2 = h.input.scope.ground(pos)
	var forge: Vector2 = h.s.units[0].at
	if h.s.ops.forge.hit(h.s, point) and h.s.ops.armed in [-1, DockOrders08.Card.RALLY]:
		h.ring(forge, 69., h.GOLD, 3.)
	elif h.s.ops.armed == DockOrders08.Card.RALLY:
		point = h.s.ops.forge.target(point)
		var color: Color = h.GOLD if h.s.grid.allowed(point) else h.CHERRY
		h.draw_dashed_line(forge, point, h.INK, 4., 8.)
		h.draw_dashed_line(forge, point, color, 2., 8.)
		_pin(h, point, color)


static func _pin(h: DockCanvas08, at: Vector2, color: Color) -> void:
	var top: Vector2 = at - Vector2(0, 40)
	h.ring(at, 15., h.INK, 5.)
	h.ring(at, 15., color, 2.)
	h.draw_line(at, top, h.INK, 5., true)
	h.draw_line(at, top, h.CREAM, 2., true)
	var cloth := PackedVector2Array(
		[
			top,
			top + Vector2(25, 1),
			top + Vector2(18, 8),
			top + Vector2(25, 15),
			top + Vector2(0, 15),
			top
		]
	)
	h.draw_colored_polygon(cloth, color)
	h.draw_polyline(cloth, h.INK, 2., true)
