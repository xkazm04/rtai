class_name RelaySight
extends RefCounted
## Only the targets that a release could reach from the previous cut. The queue
## sorts rays from each leg's start. The cut itself travels from body to body.


static func turns(route: KerfRoute) -> bool:
	return route != null and route.before >= 0 and route.before < route.targets.size()


## Given a view's own trace, cut away any leg an obstacle would block at this instant.
## Keep the queue's original cap. A skipped target never promotes a fourth body.
static func trim(route: KerfRoute, ghost: GhostDeploy, first: Fighter) -> void:
	if route == null or first == null or route.before < 0:
		return
	var last: Vector2 = first.pos
	var pending: int = route.before
	var keep: Array[Fighter] = []
	route.before = 0
	for foe: Fighter in route.targets:
		var turning: bool = pending == 0
		var incoming: bool = pending > 0
		if incoming:
			pending -= 1
		if not route.clear_leg(ghost, last, foe.pos, turning):
			continue
		if turning:
			pending = -1
		if incoming:
			route.before += 1
		keep.append(foe)
		last = foe.pos
	route.targets = keep


static func draw_turn(
	canvas: Node2D, route: KerfRoute, first: Fighter, start: Vector2, idle: bool
) -> void:
	var ppm: float = SimConst.PX_PER_M
	if idle:
		KerfRedirectMark.draw_brackets(
			canvas, first.pos * ppm, (first.radius_m + 0.12) * ppm, 0, KerfChainView.PREVIEW_ALPHA
		)
	var points: PackedVector2Array = PackedVector2Array([start * ppm])
	if idle:
		@warning_ignore("return_value_discarded")
		points.push_back(first.pos * ppm)
	for i: int in route.targets.size():
		if i == route.before:
			@warning_ignore("return_value_discarded")
			points.push_back(route.corner * ppm)
		var foe: Fighter = route.targets[i]
		@warning_ignore("return_value_discarded")
		points.push_back(foe.pos * ppm)
		KerfRedirectMark.draw_brackets(
			canvas, foe.pos * ppm, (foe.radius_m + 0.12) * ppm, 0, KerfChainView.PREVIEW_ALPHA
		)
	canvas.draw_polyline(points, Color(KerfView.INK, 0.90), 7.0, true)
	canvas.draw_polyline(points, Color(KerfView.TEAL, 0.95), 3.5, true)
	if turns(route):
		var next: Vector2 = route.targets[route.before].pos * ppm
		var corner: Vector2 = route.corner * ppm
		var along: Vector2 = corner.direction_to(next)
		var pin: Vector2 = corner + along * minf(0.94 * ppm, corner.distance_to(next) * 0.63)
		var legs: PackedVector2Array = KerfRedirectMark.chevron(pin, along, 0.42 * ppm)
		canvas.draw_polyline(legs, KerfView.INK, 7, true)
		canvas.draw_polyline(legs, KerfView.WHITE, 3.8, true)
