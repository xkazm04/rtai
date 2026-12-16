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
		_approach(canvas, start, first)
	var from: Vector2 = first.pos * ppm
	var turning: bool = false
	for i: int in route.targets.size():
		if i == route.before:
			var corner: Vector2 = route.corner * ppm
			_leg(canvas, from, corner, false)
			from = corner
			turning = true
		var foe: Fighter = route.targets[i]
		var at: Vector2 = foe.pos * ppm
		_leg(canvas, from, at, turning)
		KerfRedirectMark.draw_brackets(
			canvas, at, (foe.radius_m + 0.12) * ppm, 0, KerfChainView.PREVIEW_ALPHA
		)
		from = at
	if turns(route):
		var next: Vector2 = route.targets[route.before].pos * ppm
		var at: Vector2 = route.corner * ppm
		RelayStroke.knot(canvas, at, 1.0)
		RelayStroke.arrow(canvas, at, next, 1.0)


## Keep Rivet clear of the line. The narrow entry points to the lock.
## Give the turn more visual weight than the already visible approach.
static func _approach(canvas: Node2D, start: Vector2, first: Fighter) -> void:
	var ppm: float = SimConst.PX_PER_M
	var dir: Vector2 = start.direction_to(first.pos)
	var gap: float = first.radius_m + 0.12
	if start.distance_to(first.pos) > 0.54 + gap:
		var a: Vector2 = (start + dir * 0.54) * ppm
		var b: Vector2 = (first.pos - dir * gap) * ppm
		canvas.draw_line(a, b, Color(KerfView.INK, 0.82), 5, true)
		canvas.draw_line(a, b, Color(KerfView.TEAL, 0.84), 2.4, true)
	KerfRedirectMark.draw_brackets(
		canvas, first.pos * ppm, gap * ppm, 0, KerfChainView.PREVIEW_ALPHA
	)


static func _leg(canvas: Node2D, a: Vector2, b: Vector2, after: bool) -> void:
	if a.is_equal_approx(b):
		return
	var width: float = 5.2 if after else 3.6
	canvas.draw_line(a, b, Color(KerfView.INK, 0.93), width + 4.0, true)
	canvas.draw_line(a, b, KerfView.TEAL, width, true)
