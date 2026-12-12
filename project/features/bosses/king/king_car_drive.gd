class_name KingCarDrive
extends RefCounted
## n37: the throne-car drives like a car (--boss-brain; king.json `car`). Before, the engine's
## mover slid it straight at Rivet whatever way its nose pointed, and every tell snapped the nose
## round. Now it has a heading of its own: it goes where the nose points, steers toward Rivet at
## its turn rate (slower when it is nearly standing: it cannot pivot like a man), slows for a
## corner, backs off when he is under its bumper, and its tyres only hold `grip_mps2` sideways, so
## a hard turn at the burst's speed slides. A ram's tell turns the nose onto the locked lane; the
## cannon swivels for the coin rows (KingBodyView), so those need no turn at all.
## Sim state: hashed by KingMoves.write_state when the duel is armed.

## The speed at which it steers at its full rate.
const TURN_FULL_MPS: float = 5.0
## It backs off when Rivet is this far inside its keep distance.
const BACK_M: float = 1.5
## The skid after a ram brakes this much harder than a rolling stop.
const SKID_K: float = 1.6
## No tell starts while it rolls faster than this (KingMoves holds the pick): it brakes first.
const TELL_MPS: float = 9.0

var accel: float = 0.0
var brake: float = 0.0
var reverse_mps: float = 0.0
var grip: float = 0.0
## Its steering standing still, as a share of the full rate.
var pivot_k: float = 1.0
## Radians per tick at speed.
var turn: float = 0.0
var heading: Vector2 = Vector2.RIGHT
## Along the nose, + forward (m/s).
var speed: float = 0.0
## Over the ground (m/s): off the nose while it slides.
var vel: Vector2 = Vector2.ZERO
## This tick's push along the nose (m/s2), for the view's squat and dive.
var gain: float = 0.0


func _init(cfg: Dictionary = {}, turn_per_tick: float = 0.0) -> void:
	accel = BossAttack.opt(cfg, "accel_mps2", 0.0)
	brake = BossAttack.opt(cfg, "brake_mps2", 0.0)
	reverse_mps = BossAttack.opt(cfg, "reverse_mps", 0.0)
	grip = BossAttack.opt(cfg, "grip_mps2", 0.0)
	pivot_k = BossAttack.opt(cfg, "pivot_k", 1.0)
	turn = turn_per_tick


func on() -> bool:
	return accel > 0.0 and brake > 0.0 and grip > 0.0


## One tick between blows: `to` (unit) is the way to Rivet, `want_mps` the speed the mover asks
## for, `room` the metres left to its keep distance. Returns where the car is now.
func drive(pos: Vector2, to: Vector2, want_mps: float, room: float) -> Vector2:
	steer(to, lerpf(pivot_k, 1.0, clampf(absf(speed) / TURN_FULL_MPS, 0.0, 1.0)))
	var nose: float = maxf(heading.dot(to), 0.0)
	var target: float = want_mps * nose * nose  # it slows for the corner
	if room < -BACK_M:
		target = -reverse_mps
	return roll(pos, target, 1.0)


## Turns the nose toward `to` by one tick of its rate times `k`.
func steer(to: Vector2, k: float = 1.0) -> void:
	heading = heading.rotated(clampf(heading.angle_to(to), -turn * k, turn * k))


## One tick of rolling toward `target` m/s along the nose; the tyres hold `grip` sideways.
func roll(pos: Vector2, target: float, brake_k: float) -> Vector2:
	var dt: float = SimClock.TICK_DT
	var slowing: bool = absf(target) < absf(speed) or target * speed < 0.0
	var before: float = speed
	speed = move_toward(speed, target, (brake * brake_k if slowing else accel) * dt)
	gain = (speed - before) / dt
	vel = vel.move_toward(heading * speed, grip * dt)
	return pos + vel * dt


## Sideways over the ground (m/s, + = to its left): the slide.
func slide() -> float:
	return vel.dot(heading.orthogonal())


## The ram carries the car: its speed and heading are the lane's. `tail`: a shunt may go tail
## first when the lane lies behind it (it does not swap ends to bump somebody).
func rammed(aim: Vector2, mps: float, tail: bool = false) -> void:
	var back: bool = tail and heading.dot(aim) < 0.0
	heading = -aim if back else aim
	speed = -mps if back else mps
	vel = aim * mps
	gain = 0.0


## Turns the car's long axis onto `aim`, nose or tail, whichever is nearer.
func steer_axis(aim: Vector2) -> void:
	steer(aim if heading.dot(aim) >= 0.0 else -aim)


## It stands (a locked tell, a blow): no speed is carried.
func halt() -> void:
	gain = -speed / SimClock.TICK_DT if absf(speed) > 0.01 else 0.0
	speed = 0.0
	vel = Vector2.ZERO


func write_state(out: StreamPeerBuffer) -> void:
	out.put_float(heading.x)
	out.put_float(heading.y)
	out.put_float(speed)
	out.put_float(vel.x)
	out.put_float(vel.y)


## n37, the car through a blow: it rolls to a stop (hard: under a metre from TELL_MPS), a ram's
## tell turns the nose onto its lane (`shunt`: either end), the ram ends in a skid past its end.
func through_blow(f: BossFight, charged: bool, skid: bool, shunt: StringName) -> void:
	if skid or f.state != BossFight.State.ACTIVE:
		f.body.pos = roll(f.body.pos, 0.0, SKID_K)  # it rolls to a stop
	if charged and f.state == BossFight.State.WINDUP and f.attack.id == shunt:
		steer_axis(f.aim)
	elif charged and f.state == BossFight.State.WINDUP:
		steer(f.aim)
