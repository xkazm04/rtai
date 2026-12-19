class_name RelayStroke
extends RefCounted
## The actual clipped cursor, then the short interval between the first cut and the bend.
## None of these marks pick a target or steer a press.

var short: bool = false
var pending: bool = false
var from: Vector2
var to: Vector2
var turn: Vector2
var built: float


func reset() -> void:
	short = false
	pending = false


## A near miss stops short of the contact. Leave the gap in the street.
func miss(relay: OhmRelay, origin: Vector2, cursor: Vector2) -> void:
	if origin.distance_to(cursor) < 0.8:
		return
	var near: Vector2 = Geometry2D.get_closest_point_to_segment(relay.at, origin, cursor)
	var radius: float = SoulsN39.shipped().circuit_half_m
	if near.distance_to(relay.at) > radius * 2.5 or near.is_equal_approx(origin):
		return
	var axis: Vector2 = origin.direction_to(cursor)
	from = origin + axis * 0.52
	to = cursor
	short = true


## The turn is pending for one gap. Follow only the first reachable body still queued.
## The outgoing stroke and slash belong to the hit itself.
func wait_for(ghost: GhostDeploy, reduced: bool) -> void:
	var chain: KerfChain = ghost.dump.kerf.chain
	if not chain.pending() or chain.route.before != 0:
		return
	if ghost.phase != GhostDeploy.Phase.ACTIVE or not ghost.dump.stage_now.arena.rivet.alive():
		return
	for foe: Fighter in chain.queue:
		if not foe.alive() or not foe.exposed:
			continue
		if not chain.route.clear_leg(ghost, chain.last, foe.pos, true):
			continue
		from = chain.last
		turn = chain.route.corner
		to = foe.pos
		pending = true
		var gap: int = chain.tuning.chain_gap_ticks
		built = 1.0 if reduced else 1.0 - float(chain.ticks_left - 1) / maxi(1, gap)
		return


func draw(ci: Node2D) -> void:
	if short:
		_miss(ci)
	elif pending:
		var ppm: float = SimConst.PX_PER_M
		var a: Vector2 = from * ppm
		var b: Vector2 = turn * ppm
		var end: Vector2 = a.lerp(b, built)
		ci.draw_line(a, end, KerfView.INK, 7, true)
		ci.draw_line(a, end, KerfView.TEAL, 4, true)
		knot(ci, b, 1.0)
		arrow(ci, b, to * ppm, 1.0)


func _miss(ci: Node2D) -> void:
	var ppm: float = SimConst.PX_PER_M
	var a: Vector2 = from * ppm
	var b: Vector2 = to * ppm
	var side: Vector2 = a.direction_to(b).orthogonal() * 0.3 * ppm
	ci.draw_dashed_line(a, b, KerfView.INK, 7, 11)
	ci.draw_dashed_line(a, b, KerfView.TEAL, 3.5, 11)
	ci.draw_line(b - side, b + side, KerfView.INK, 9, true)
	ci.draw_line(b - side, b + side, KerfView.TEAL, 5, true)


## Carry the signpost through the confirmed turn and fade with the cut.
static func landed(ci: Node2D, at: Vector2, next: Vector2, age: int) -> void:
	var alpha: float = KerfRedirectMark.fade(age)
	if alpha > 0.0:
		knot(ci, at, alpha)
		arrow(ci, at, next, alpha)


static func knot(ci: Node2D, at: Vector2, alpha: float) -> void:
	ci.draw_circle(at, 10, Color(KerfView.INK, alpha))
	ci.draw_circle(at, 7, Color(KerfView.WHITE, alpha))
	ci.draw_circle(at, 3, Color(KerfView.INK, alpha))


static func arrow(ci: Node2D, at: Vector2, next: Vector2, alpha: float) -> void:
	var ppm: float = SimConst.PX_PER_M
	var axis: Vector2 = at.direction_to(next)
	var distance: float = at.distance_to(next)
	var n: float = minf(0.99 * ppm, distance - 0.08 * ppm)
	if n < 0.58 * ppm:
		return
	var size: float = minf(0.44 * ppm, n - 0.32 * ppm)
	var legs: PackedVector2Array = KerfRedirectMark.chevron(at + axis * n, axis, size)
	ci.draw_polyline(legs, Color(KerfView.INK, alpha), 7, true)
	ci.draw_polyline(legs, Color(KerfView.WHITE, alpha), 3.8, true)
