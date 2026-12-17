extends RefCounted
## Set a destination before the first purchase or redirect the next batch
## during assembly. A rally never pulls the active raid into a new group.
var flag := Vector2.INF


func hit(s: DockFront08, point: Vector2) -> bool:
	var relative: Vector2 = point - s.units[0].at
	return Rect2(-57, -161, 114, 178).has_point(relative)


func target(point: Vector2) -> Vector2:
	# The pump itself is solid. Assemble on the friendly edge of its zone.
	for pump: Vector2 in DockLanes08.PUMPS:
		if Rect2(pump - Vector2(30, 43), Vector2(60, 67)).has_point(point):
			return pump - Vector2(48, 0)
	return point


func set_flag(s: DockFront08, point: Vector2) -> void:
	if hit(s, point):
		flag = Vector2.INF
		s.notice(&"DOCK__GARRISON")
	elif s.grid.allowed(target(point)):
		flag = target(point)
		s.notice(&"DOCK__RELAY")
	else:
		s.notice(&"DOCK__BLOCKED")
		return
	s.ops.armed = -1


func deploy(s: DockFront08, robot: DockPiece08, pair: bool) -> void:
	robot.selected = not flag.is_finite()
	if robot.selected:
		s.grid.order(robot, Vector2(265, DockLanes08.ROUTES[s.recruits % 3]))
	else:
		var y: float = (1. if s.recruits % 2 else -1.) * 17. if pair else 0.
		s.grid.order(robot, flag + Vector2(0, y))
