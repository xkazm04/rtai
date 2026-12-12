class_name AttentionMeter
extends ArenaHook
## End-of-tick observations. Only live pairs count. A recovery in which the boss is
## motionless still counts even if it is deliberate. Keep its ticks separate from IDLE.

const NEAR_M: float = 6.0
const STEP_M: float = 0.5 * SimClock.TICK_DT
const TURN: float = PI / 180.0
const CAP: int = 180

var boss: BossHook
var counts: Dictionary[String, int] = {}
var _pos: Vector2 = Vector2.INF
var _face: Vector2 = Vector2.ZERO
var _dist: float = INF
var _state: BossFight.State = BossFight.State.IDLE
var _left: int = -1
var _answered: bool = false
var _lock_at: Vector2 = Vector2.INF
var _aim: Vector2 = Vector2.ZERO
var _drift: bool = false
var _bad: bool = false
var _wind: bool = false
var _swing: bool = false
var _move: Vector2 = Vector2.ZERO
var _shots: int = 0


func step(stage: ArenaStage, tick: int) -> void:
	var f: BossFight = boss.fight
	var r: Fighter = stage.arena.rivet
	var s: BossRead = f.brain.seen
	var hand: bool = s.winding and not _wind or s.swinging and not _swing
	var shot: bool = stage.shots_fired > _shots or s.shooting
	_shots = stage.shots_fired
	_wind = s.winding
	_swing = s.swinging
	if (
		not r.alive()
		or f.state in [BossFight.State.DOWN, BossFight.State.DEFEATED, BossFight.State.TRANSITION]
	):
		_pos = Vector2.INF
		_dist = INF
		_left = -1
		_lock_at = Vector2.INF
		_state = f.state
		return
	var d: Vector2 = r.pos - f.body.pos
	if _pos != Vector2.INF:
		_action(f, hand, shot)
		_wait(f, d.length(), r.pos)
		_flight(f, d, tick)
	_move = f.body.pos - _pos if _pos != Vector2.INF else Vector2.ZERO
	_blow(f, r)
	_dist = d.length()
	_pos = f.body.pos
	_face = f.body.facing
	_state = f.state


func telemetry() -> Dictionary:
	return {"schema": "gtai.attention/1", "counts": counts}


## A sudden change of step on the action tick while free. Includes natural acceleration
## and shoves. Count all the cues the brain actually received separately.
func _action(f: BossFight, hand: bool, shot: bool) -> void:
	var s: BossRead = f.brain.seen
	if not (hand or s.rolled or shot) or s.los_blocked or f.dazed > 0:
		return
	var key: String = "roll" if s.rolled else ("hand" if hand else "shot")
	_add(key)
	if f.track != null and f.track.reflex.at == f.now():
		_add("seen_" + key)
		if f.track.reflex.stepped == f.now():
			_add("step_" + key)
	if _state in BossMeter.BETWEEN:
		_add("free")
		if (f.body.pos - _pos - _move).length() >= SimClock.TICK_DT * 1.5:
			_add("quick")


func _wait(f: BossFight, dist: float, at: Vector2) -> void:
	if f.dazed > 0 or f.state not in BossMeter.BETWEEN:
		return
	for id: StringName in f.spec.phases[f.phase].attacks:
		var a: BossAttack = f.spec.attacks[id]
		if a.damage > 0.0 and a.fits(dist):
			var kind: String = "idle" if f.state == BossFight.State.IDLE else "recovery"
			_add(kind)
			if f.body.pos.distance_to(_pos) < STEP_M and absf(_face.angle_to(f.body.facing)) < TURN:
				_add(kind + "_still")
				if f.brain.seen.los_blocked:
					_add("blind_floor" if boss.bounds.has_point(at) else "blind_outside")
				elif f.brain.mover.hold:
					_add("held_still")
				elif BossTrackSpot.riding(f):
					_add("car_still")
			return


## First inward step or turn that takes at least one degree off the current bearing error.
## Measure reacquisition independently as physical return to the six-metre band.
func _flight(f: BossFight, d: Vector2, tick: int) -> void:
	if _dist <= NEAR_M and d.length() > NEAR_M and f.brain.seen.closing < -1.0:
		_left = tick
		_answered = false
		_add("departures")
	if _left < 0:
		return
	var age: int = tick - _left
	var inward: float = (f.body.pos - _pos).dot(d.normalized())
	var turn: float = absf(_face.angle_to(d)) - absf(f.body.facing.angle_to(d))
	if not _answered and (inward >= STEP_M or turn >= TURN):
		_answered = true
		_add("answered")
		_add("answer_ticks", age)
		if age <= 3:
			_add("prompt")
	if d.length() <= NEAR_M:
		_add("returns")
		_add("return_ticks", age)
	if d.length() <= NEAR_M or age >= CAP:
		_left = -1


func _blow(f: BossFight, r: Fighter) -> void:
	var a: BossAttack = f.attack
	if a == null or a.damage <= 0.0 or a.shape == BossAttack.Shape.NONE:
		return
	if f.state == BossFight.State.WINDUP:
		if _state != f.state:
			_lock_at = Vector2.INF
			_bad = false
			_drift = false
		if f.locked and _lock_at == Vector2.INF:
			_lock_at = f.origin
			_aim = f.aim
			_add("locks")
			if f.t <= 1:
				_add("early")
		if f.tell_left() == mini(18, a.lock):
			_bad = not _covers(f, r)
	if f.state in [BossFight.State.ACTIVE, BossFight.State.WINDUP]:
		if _lock_at != Vector2.INF and not _drift and (f.origin != _lock_at or f.aim != _aim):
			_drift = true
			_add("drift")
	if f.state == BossFight.State.ACTIVE and f.t == 0:
		_add("active")
		if _bad:
			_add("outside")
		if not _covers(f, r):
			_add("empty")
	if f.state == BossFight.State.CHECK and f.t == 0:
		_add("cancel")
	if f.state == BossFight.State.RECOVER and f.t == 0:
		if not f.landed and not f.was_met:
			_add("whiff")
			if _bad:
				_add("lost_whiff")
				_add("lost_" + String(a.id))


func _covers(f: BossFight, r: Fighter) -> bool:
	var a: BossAttack = f.attack
	if a.shape != BossAttack.Shape.CHARGE:
		return BossZone.hits(a, f.origin, f.aim, r.pos, r.radius_m)
	var reach: float = minf(a.range_m, a.move_mps * a.active * SimClock.TICK_DT)
	var u: float = clampf((r.pos - f.origin).dot(f.aim), 0.0, reach)
	return BossZone.body_hits(f.origin + f.aim * u, f.body.radius_m, a, r.pos, r.radius_m)


func _add(key: String, n: int = 1) -> void:
	counts[key] = counts.get(key, 0) + n
