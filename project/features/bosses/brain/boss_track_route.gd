class_name BossTrackRoute
extends RefCounted
## Keep short steps legal. Round cover only when both actors are on the floor.

const ROUTE_AFTER: int = 12
const ROUTE_SPAN: int = 30
const CLEARANCE_M: float = 0.35

var blind: int = 0
var _corner: Vector2 = Vector2.INF
var _walls: ArenaWalls
var _bounds: Rect2


func observe(f: BossFight, walls: ArenaWalls, bounds: Rect2) -> void:
	_walls = walls
	_bounds = bounds
	var s: BossRead = f.brain.seen
	var here: bool = bounds.has_point(f.body.pos + s.rel) and bounds.has_point(f.body.pos)
	if here and s.los_blocked and s.hp_frac > 0.0 and walls != null:
		blind += 1
	else:
		blind = 0
		_corner = Vector2.INF


## A recovery is long enough to round a crate. If Rivet is outside the floor,
## give him an entrance by easing back toward the middle instead of following him.
func seek(f: BossFight, before: Vector2, target: Vector2) -> void:
	if not _bounds.has_area():
		return
	if blind > 0 and detour(f, before, target):
		return
	var home: Vector2 = _bounds.get_center()
	var step: float = f.track.row.reset_mps * SimClock.TICK_DT
	f.body.pos = legal(f, before, before.move_toward(home, step))


## A committed charge or vault can leave the actor inside a box. Even then the
## correction must never be longer than the step. The arena enforces its edges.
func legal(f: BossFight, from: Vector2, next: Vector2) -> Vector2:
	if _walls == null:
		return next
	var free: Vector2 = _walls.push_out(next, f.body.radius_m)
	return from.move_toward(free, from.distance_to(next))


## n40 duel: a body of `radius` stands at `p` on the floor and clear of every wall (no floor seen
## yet: anywhere is room).
func has_room(p: Vector2, radius: float) -> bool:
	if _bounds.has_area() and not _bounds.grow(-radius).has_point(p):
		return false
	return _walls == null or _walls.push_out(p, radius).is_equal_approx(p)


## n45: the walls (null before any) and the floor as last observed, for a boss script that plans.
func solid_walls() -> ArenaWalls:
	return _walls


func floor_rect() -> Rect2:
	return _bounds


## The middle of the floor as last observed (`fallback` before it was).
func middle(fallback: Vector2) -> Vector2:
	return _bounds.get_center() if _bounds.has_area() else fallback


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(blind)
	out.put_8(int(_corner != Vector2.INF))
	if _corner != Vector2.INF:
		out.put_float(_corner.x)
		out.put_float(_corner.y)


## After the script's walk, keep the same corner for half a second (no left-right chatter).
## A stale corner or a box across the approach is a reason to plan again.
func detour(f: BossFight, before: Vector2, target: Vector2) -> bool:
	var mps: float = BossAttack.opt(f.spec.brain, "move_mps", f.spec.move_mps)
	if f.state == BossFight.State.RECOVER:
		mps = f.track.row.reset_mps
	var step: float = mps * SimClock.TICK_DT
	var clear: Vector2 = _walls.push_out(before, f.body.radius_m)
	if not before.is_equal_approx(clear):
		f.body.pos = before.move_toward(clear, step)
		return true
	var due: bool = (blind - ROUTE_AFTER) % ROUTE_SPAN == 0
	if _corner != Vector2.INF and _walls.blocks(before, _corner):
		_corner = Vector2.INF
	if due or before.distance_to(_corner) < CLEARANCE_M or _corner == Vector2.INF:
		_corner = corner(before, target, f.body.radius_m)
	if _corner == Vector2.INF:
		return false
	f.body.pos = legal(f, before, before.move_toward(_corner, step))
	return true


## Closest clear path via a corner. If it takes two turns, prefer a reachable first corner.
func corner(from: Vector2, target: Vector2, radius: float) -> Vector2:
	var best: Vector2 = Vector2.INF
	var score: float = INF
	var room: Rect2 = _bounds.grow(-radius)
	for box: Rect2 in _walls.solids():
		if not room.intersects(box):
			continue
		var b: Rect2 = box.grow(radius + CLEARANCE_M)
		for p: Vector2 in [
			b.position, b.end, Vector2(b.end.x, b.position.y), Vector2(b.position.x, b.end.y)
		]:
			var length: float = from.distance_to(p)
			if not room.has_point(p) or length <= CLEARANCE_M:
				continue
			length += p.distance_to(target)
			if length >= score or _walls.blocks(from, p):
				continue
			if not _walls.push_out(p, radius).is_equal_approx(p):
				continue
			if _walls.blocks(p, target):
				length += room.size.length()
			if length < score:
				score = length
				best = p
	return best
