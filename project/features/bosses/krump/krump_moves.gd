class_name KrumpMoves
extends BossMoves
## General Krump's own moves (docs/bosses/krump.md). The SUIT (phases 1-2): the shared brain's
## dash and strafe, the medal shield (KrumpShield), and an airstrike whose ring is placed where
## Rivet is heading instead of on the suit (plus extra shells in phase 2, KrumpStrikes). The LAST
## STAND (the phase named `last_stand`): he ejects behind the suit, which stays as a solid wreck;
## on foot he is small and fast, and when Rivet starts a swing in reach he hops back out of it,
## so the swing whiffs and his lunge punishes it.

const LAST_STAND: StringName = &"last_stand"
const AIRSTRIKE: StringName = &"airstrike"

var table: KrumpTable = KrumpTable.shipped()
var shield: KrumpShield = KrumpShield.new(table)
var strikes: KrumpStrikes = KrumpStrikes.new(table)
var echo: KrumpEcho = KrumpEcho.new(table)
var ejected: bool = false
## Where the empty suit stands once he has ejected, and the way it faces.
var wreck_at: Vector2 = Vector2.INF
var wreck_facing: Vector2 = Vector2.RIGHT
var dodges: int = 0
## The dodge hop running now: ticks left and its step per tick.
var dodge_left: int = 0
var _dodge_step: Vector2 = Vector2.ZERO
var _dodge_ready: int = 0
var _dodge_side: float = 1.0
var _swinging: bool = false
## The airstrike's ring this attack (INF = not placed yet).
var _strike_at: Vector2 = Vector2.INF
var _vel: Vector2 = Vector2.ZERO
var _last_target: Vector2 = Vector2.INF


func phase_entered(f: BossFight, phase: int) -> void:
	if f.spec.phases[phase].id != LAST_STAND or ejected:
		return
	ejected = true
	wreck_at = f.body.pos
	wreck_facing = f.body.facing
	f.body.radius_m = table.general_radius_m
	f.body.pos = wreck_at - wreck_facing * table.eject_m
	f.spec.brain = table.general_brain
	keep_m = BossAttack.opt(table.general_brain, "keep_m", keep_m)
	speed_k = table.general_walk_k
	strikes.shells.clear()


func tick(f: BossFight, target: Vector2, target_r: float) -> float:
	_vel = _velocity(f, target)
	_place_strike(f, target)
	if dodge_left > 0:
		dodge_left -= 1
		f.body.pos += _dodge_step
	return strikes.step(target, target_r, _vel)


func brain_step(f: BossFight, brain: BossBrain) -> void:
	var swung: bool = brain.seen.swinging and not _swinging
	_swinging = brain.seen.swinging
	if dodge_left > 0:
		return
	if ejected and swung and f.now() >= _dodge_ready and brain.seen.dist <= table.dodge_reach_m:
		_dodge(f, brain.seen)
		return
	super.brain_step(f, brain)
	if brain.seen.los_blocked and not brain.mover.dashing():  # round the cover, not into it
		var side: Vector2 = f.body.facing.orthogonal() * _dodge_side
		f.body.pos += side * f.spec.move_mps * SimClock.TICK_DT


func solids() -> Array[Rect2]:
	var out: Array[Rect2] = []
	if wreck_at != Vector2.INF:
		var half: Vector2 = Vector2.ONE * table.wreck_m * 0.5
		out.append(Rect2(wreck_at - half, half * 2.0))
	return out


func threat_away(at: Vector2, r: float) -> Vector2:
	return strikes.threat_away(at, r)


func telemetry() -> Dictionary:
	return {
		"reflected": shield.reflected,
		"strikes_called": strikes.called,
		"strikes_landed": strikes.landed,
		"dodges": dodges,
		"echo_landed": echo.landed,
		"echo_blocked": echo.blocked,
		"echo_rolled": echo.rolled,
		"ejected": ejected,
	}


func write_state(out: StreamPeerBuffer) -> void:
	super.write_state(out)
	shield.write_state(out)
	strikes.write_state(out)
	echo.write_state(out)
	out.put_32(dodge_left)
	out.put_32(_dodge_ready)
	out.put_32(dodges)
	out.put_8(int(ejected))


## Rivet's velocity (m/s): the brain's read under --boss-brain, else from his last position.
func _velocity(f: BossFight, target: Vector2) -> Vector2:
	var v: Vector2 = Vector2.ZERO
	if f.brain != null:
		v = f.brain.seen.vel
	elif _last_target != Vector2.INF:
		v = (target - _last_target) / SimClock.TICK_DT
	_last_target = target
	return v if v.length() <= BossBrain.SANE_MPS else Vector2.ZERO


## The airstrike's ring stands where Rivet was heading when the tell began, not on the suit; it
## is fixed for the whole tell (a step out dodges). Phase 2 calls the extra shells with it.
func _place_strike(f: BossFight, target: Vector2) -> void:
	var live: bool = f.state == BossFight.State.WINDUP or f.state == BossFight.State.ACTIVE
	if not live or f.attack == null or f.attack.id != AIRSTRIKE:
		_strike_at = Vector2.INF
		return
	if _strike_at == Vector2.INF:
		_strike_at = target + _vel * (f.attack.lead * SimClock.TICK_DT)
		var extra: int = table.strike_extra[mini(f.phase, table.strike_extra.size() - 1)]
		strikes.call_in(extra)
	f.origin = _strike_at
	f.locked = true


## The hop out of Rivet's swing: back and to a side; no attack starts until it ends.
func _dodge(f: BossFight, seen: BossRead) -> void:
	var away: Vector2 = -seen.rel.normalized() if seen.dist > 0.01 else -f.body.facing
	_dodge_side = -_dodge_side
	var dir: Vector2 = (away + away.orthogonal() * 0.5 * _dodge_side).normalized()
	dodge_left = table.dodge_ticks
	_dodge_step = dir * table.dodge_m / float(table.dodge_ticks)
	_dodge_ready = f.now() + table.dodge_ticks + table.dodge_cd
	dodges += 1
	for id: StringName in f.spec.phases[f.phase].attacks:
		var was: int = f.ready_at.get(id, 0)
		f.ready_at[id] = maxi(was, f.now() + table.dodge_ticks)
