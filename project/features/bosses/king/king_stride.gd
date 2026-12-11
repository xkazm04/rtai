class_name KingStride
extends RefCounted
## n37: the King on foot moves like a body with mass (--boss-brain only; king.json `stride`). The
## engine's mover sets a position each tick (a dash is 16 m/s from its first tick to its last, a
## walk stops dead when a tell starts); this keeps his velocity between ticks: he gets up to speed
## at `accel_mps2`, brakes at `brake_mps2`, and slows as he arrives so he does not have to stop
## dead at his keep distance. When a tell starts he carries what speed he has into a short
## planting step while its aim still tracks (never after the lock: a locked tell's zone is fixed,
## the d8 rule). Sim state: hashed by KingMoves.write_state when the duel is armed.

## A tell that starts while he runs faster than this plants at this speed (a locked tell cannot
## be carried along, so the rest is shed at once).
const PLANT_MPS: float = 4.0
## No tell starts while he runs faster than this (KingMoves holds the pick): he slows first.
const RUN_MPS: float = 8.0
## The stumble after a charge brakes this much harder than a walk (he digs in).
const STUMBLE_K: float = 2.0

var accel: float = 0.0
var brake: float = 0.0
## He may always move this fast, however near his keep distance (the strafe, a last step).
var floor_mps: float = 0.0
var vel: Vector2 = Vector2.ZERO


func _init(cfg: Dictionary = {}) -> void:
	accel = BossAttack.opt(cfg, "accel_mps2", 0.0)
	brake = BossAttack.opt(cfg, "brake_mps2", 0.0)
	floor_mps = BossAttack.opt(cfg, "arrive_floor_mps", 0.0)


func on() -> bool:
	return accel > 0.0 and brake > 0.0


## The mover wanted to step `before` -> `after` this tick with `room` metres left to his keep
## distance: where he ends up, his speed changing no faster than the body allows.
func carry(before: Vector2, after: Vector2, room: float) -> Vector2:
	if not on():
		return after
	var dt: float = SimClock.TICK_DT
	var want: Vector2 = (after - before) / dt
	want = want.limit_length(maxf(arrive_mps(room), floor_mps))
	var rate: float = brake if want.length() < vel.length() else accel
	vel = vel.move_toward(want, rate * dt)
	return before + vel * dt


## The fastest he may still be going `room` metres short of where he stops (v^2 = 2 a d).
func arrive_mps(room: float) -> float:
	return sqrt(2.0 * brake * maxf(room, 0.0))


## A tick he is not walking (a tell, a blow, a recovery): he sheds speed; the step it leaves
## this tick, taken only while `free` (a tell whose aim still tracks, the stumble after his
## charge), from at most `cap` m/s.
func coast(free: bool, cap: float = PLANT_MPS) -> Vector2:
	if not on() or vel == Vector2.ZERO:
		return Vector2.ZERO
	if not free:
		vel = Vector2.ZERO
		return Vector2.ZERO
	vel = vel.limit_length(cap).move_toward(Vector2.ZERO, brake * SimClock.TICK_DT)
	return vel * SimClock.TICK_DT


func write_state(out: StreamPeerBuffer) -> void:
	out.put_float(vel.x)
	out.put_float(vel.y)
