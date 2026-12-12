class_name BossTrackWalk
extends RefCounted
## Guide the step a boss already chose. Keep its length, the authored dodge, the car's
## heading and committed lurches. Route around cover only when BOTH actors are on the floor.

const ROUTE_AFTER: int = 12
const ROUTE_SPAN: int = 30
const CLEARANCE_M: float = 0.35
const AHEAD_LIMIT: float = 0.65
const CLOSE_K: float = 0.55
const MAX_ARC: float = 1.0  # radians / s

var _blind: int = 0
var _corner: Vector2 = Vector2.INF
var _walls: ArenaWalls
var _bounds: Rect2
var _side: float = 1.0


func observe(f: BossFight, walls: ArenaWalls, bounds: Rect2) -> void:
	_walls = walls
	_bounds = bounds
	var s: BossRead = f.brain.seen
	if absf(s.orbit_dps) >= f.brain.table.strafe_cut_dps:
		_side = signf(s.orbit_dps)
	var here: bool = bounds.has_point(f.body.pos + s.rel) and bounds.has_point(f.body.pos)
	if here and s.los_blocked and s.hp_frac > 0.0 and walls != null:
		_blind += 1
	else:
		_blind = 0
		_corner = Vector2.INF


## Lead across the runner's line without ever steering past him on a sudden reversal.
static func intercept(d: Vector2, vel: Vector2, seconds: float) -> Vector2:
	var advance: Vector2 = (vel * seconds).limit_length(d.length() * AHEAD_LIMIT)
	return (d + advance).normalized()


func idle(f: BossFight, before: Vector2, target: Vector2) -> void:
	var brain: BossBrain = f.brain
	if f.dazed > 0 or brain.mover.hold or BossTrackSpot.riding(f):
		return
	var d: Vector2 = target - before
	var moved: Vector2 = f.body.pos - before
	var to: Vector2 = d.normalized()
	var keep: float = BossAttack.opt(f.spec.brain, "keep_m", f.moves.keep_m)
	if _blind >= ROUTE_AFTER and not brain.mover.lunging():
		if _round(f, before, target):
			return
	if _respond(f, before, target):
		return
	if moved == Vector2.ZERO and not brain.seen.los_blocked and not brain.mover.lunging():
		_step(f, target, keep)
		return
	if brain.seen.los_blocked or d.length() <= keep or moved.dot(to) <= moved.length() * 0.6:
		return  # don't redirect a breath, a backstep or a lateral slip
	var way: Vector2 = intercept(d, brain.seen.vel, f.track.row.cut_s)
	if brain.mover.lunging():
		# Preserve a weaving dash's transverse component.
		way = moved.normalized().rotated(to.angle_to(way))
	f.body.pos = before + way * moved.length()


## His attack has finished. The punish clock still runs. Face the player again and
## start closing as soon as the boss's own skid has stopped.
func recover(f: BossFight, before: Vector2, target: Vector2) -> void:
	var s: BossRead = f.brain.seen
	if s.hp_frac <= 0.0 or f.dazed > 0:
		return
	var d: Vector2 = target - f.body.pos
	var to: Vector2 = d.normalized() if d != Vector2.ZERO else f.body.facing
	f.body.facing = BossTurn.rotate(f.body.facing, to, f.track.row.turn_dps)
	f.aim = f.body.facing
	if BossTrackSpot.riding(f):
		var drive: KingCarDrive = (f.moves as KingMoves).drive
		drive.steer(intercept(d, s.vel, f.track.row.cut_s), drive.pivot_k)
		return
	if f.body.pos == before and not s.los_blocked and not _respond(f, before, target):
		_step(f, target, BossAttack.opt(f.spec.brain, "keep_m", f.moves.keep_m))


func _respond(f: BossFight, from: Vector2, target: Vector2) -> bool:
	if not f.track.reflex.live(f) or f.brain.mover.lunging() or _busy(f):
		return false
	if from.distance_to(f.body.pos) > f.track.row.reset_mps * 2.0 * SimClock.TICK_DT:
		return false  # leave a fast scripted step alone
	var next: Vector2 = f.track.reflex.step(f, from, target)
	f.body.pos = next if _walls == null else _walls.push_out(next, f.body.radius_m)
	return true


static func _busy(f: BossFight) -> bool:
	var pilot: KrumpMoves = f.moves as KrumpMoves
	if pilot != null and (pilot.fence.covered() or pilot.fence.dodge_left > 0):
		return true
	var boxer: TorqueMoves = f.moves as TorqueMoves
	return boxer != null and (boxer.hop.hopping() or boxer.reeling())


## Spend an otherwise stationary tick. At blade distance arc around Rivet so that an
## earned punish stays in reach. Keep the line open during a planted guard or hop.
func _step(f: BossFight, target: Vector2, keep: float) -> void:
	var s: BossRead = f.brain.seen
	if s.hp_frac <= 0.0 or _busy(f):
		return
	var row: BossTrackRow = f.track.row
	var d: Vector2 = target - f.body.pos
	var dist: float = d.length()
	var step: float = row.reset_mps * SimClock.TICK_DT
	var next: Vector2
	if dist > keep + step:
		next = f.body.pos + intercept(d, s.vel, row.cut_s) * step
	elif dist > 0.01:
		var arc: float = minf(MAX_ARC * SimClock.TICK_DT, step * CLOSE_K / dist)
		next = target - d.rotated(-_side * arc)
	else:
		next = f.body.pos + f.body.facing.orthogonal() * step * CLOSE_K
	f.body.pos = next if _walls == null else _walls.push_out(next, f.body.radius_m)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(_blind)
	out.put_float(_side)
	out.put_8(int(_corner != Vector2.INF))
	if _corner != Vector2.INF:
		out.put_float(_corner.x)
		out.put_float(_corner.y)


## After the script's walk, keep the same corner for half a second (no left-right chatter).
## A stale corner or a box across the approach is a reason to plan again.
func _round(f: BossFight, before: Vector2, target: Vector2) -> bool:
	var due: bool = (_blind - ROUTE_AFTER) % ROUTE_SPAN == 0
	if _corner != Vector2.INF and _walls.blocks(before, _corner):
		_corner = Vector2.INF
	if due or before.distance_to(_corner) < CLEARANCE_M or _corner == Vector2.INF:
		_corner = corner(before, target, f.body.radius_m)
	if _corner == Vector2.INF:
		return false
	var mps: float = BossAttack.opt(f.spec.brain, "move_mps", f.spec.move_mps)
	f.body.pos = before.move_toward(_corner, mps * SimClock.TICK_DT)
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
