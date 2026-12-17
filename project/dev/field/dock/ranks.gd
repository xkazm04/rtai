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
