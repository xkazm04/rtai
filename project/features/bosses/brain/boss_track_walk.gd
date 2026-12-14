class_name BossTrackWalk
extends RefCounted
## Guide the step a boss already chose. Keep its length, the authored dodge, the car's
## heading and committed lurches. Route around cover only when BOTH actors are on the floor.

const AHEAD_LIMIT: float = 0.65
const CLOSE_K: float = 0.55
const MAX_ARC: float = 1.0  # radians / s

var _route: BossTrackRoute = BossTrackRoute.new()
var _side: float = 1.0


## The floor and the walls as last observed (n40 duel: a boss script's own steps ask it for room).
func route() -> BossTrackRoute:
	return _route


func observe(f: BossFight, walls: ArenaWalls, bounds: Rect2) -> void:
	_route.observe(f, walls, bounds)
	var s: BossRead = f.brain.seen
	if absf(s.orbit_dps) >= f.brain.table.strafe_cut_dps:
		_side = signf(s.orbit_dps)


## Lead across the runner's line without ever steering past him on a sudden reversal.
static func intercept(d: Vector2, vel: Vector2, seconds: float) -> Vector2:
	var advance: Vector2 = (vel * seconds).limit_length(d.length() * AHEAD_LIMIT)
	return (d + advance).normalized()


## The mounted mover normally brakes through the entire recovery. Keep the ram's
## skid. At walking speed with room ahead, replace only that braking displacement
## with one driven step from the same velocity. The attack script still ticks once.
static func moves_tick(f: BossFight, target: Vector2, radius: float) -> float:
	if (
		f.state not in [BossFight.State.RECOVER, BossFight.State.CHECK]
		or not BossTrackSpot.riding(f)
	):
		return f.moves.tick(f, target, radius)
	var car: KingCarDrive = (f.moves as KingMoves).drive
	var s: BossRead = f.brain.seen
	var top: float = f.track.row.reset_mps
	var keep: float = BossAttack.opt(f.spec.brain, "keep_m", f.moves.keep_m)
	var d: Vector2 = target - f.body.pos
	var room: float = d.length() - maxf(keep, f.body.radius_m + radius)
	var to: Vector2 = intercept(d, s.vel, f.track.row.cut_s)
	var nose: float = car.heading.dot(to)
	var coast: bool = room <= 0.0 or nose <= 0.0 or car.speed < 0.0 or car.speed > top
	if coast or BossTrackReflex.disabled(f):
		return f.moves.tick(f, target, radius)
	var from: Vector2 = f.body.pos
	var speed: float = car.speed
	var vel: Vector2 = car.vel
	var late: float = f.moves.tick(f, target, radius)
	car.speed = speed
	car.vel = vel
	var mps: float = minf(top * nose * nose, room / SimClock.TICK_DT)
	f.body.pos = car.roll(from, mps, 1.0)
	return late


func idle(f: BossFight, before: Vector2, target: Vector2) -> void:
	var brain: BossBrain = f.brain
	if f.dazed > 0 or brain.mover.hold or BossTrackSpot.riding(f):
		return
	var d: Vector2 = target - before
	var moved: Vector2 = f.body.pos - before
	var to: Vector2 = d.normalized()
	var keep: float = BossAttack.opt(f.spec.brain, "keep_m", f.moves.keep_m)
	if _route.blind >= BossTrackRoute.ROUTE_AFTER and not brain.mover.lunging():
		if _route.detour(f, before, target):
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
	if f.body.pos != before or _busy(f):
		return
	if s.los_blocked:
		_route.seek(f, before, target)
	elif not _respond(f, before, target):
		_step(f, target, BossAttack.opt(f.spec.brain, "keep_m", f.moves.keep_m))


func _respond(f: BossFight, from: Vector2, target: Vector2) -> bool:
	if not f.track.reflex.live(f) or f.brain.mover.lunging() or _busy(f):
		return false
	if from.distance_to(f.body.pos) > f.track.row.reset_mps * 2.0 * SimClock.TICK_DT:
		return false  # leave a fast scripted step alone
	var next: Vector2 = f.track.reflex.step(f, from, target)
	f.body.pos = _route.legal(f, from, next)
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
	f.body.pos = _route.legal(f, f.body.pos, next)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_float(_side)
	_route.write_state(out)
