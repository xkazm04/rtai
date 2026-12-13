class_name BossGaps
extends RefCounted
## n38 core: the owner's gaps 2 and 4 as feel-gauge numbers (BossMeter owns one; telemetry only,
## never hashed, flag on or off). Counted over the ticks the boss is free to act (IDLE: no tell,
## no blow, no recovery, not down, not in a phase change) with Rivet alive:
## - idle in reach: Rivet inside the band of one of the phase's attacks (BossAttack.fits) and
##   the boss neither moving (MOVE_MPS) nor turning (TURN_DPS): he stands while he could strike.
##   The share is of the free ticks with Rivet in reach.
## - lost target: Rivet outside every band and the boss not closing on him (CLOSE_MPS): Rivet is
##   getting away and nothing follows. The share is of the free ticks with Rivet out of reach.
## - longest lock: the longest run of hits on the boss, each within LOCK_GAP ticks of the last,
##   with Rivet inside one of his attacks' bands, during which he begins no tell (any state): a
##   stream of hits he cannot answer, in seconds. Rivet out of every band ends it (a kiter's rounds
##   while the boss closes are a chase, not a lock).

const MOVE_MPS: float = 0.5
const TURN_DPS: float = 30.0
const CLOSE_MPS: float = 0.5
## Hits further apart than this (ticks) are not one stream.
const LOCK_GAP: int = 30

var free_in: int = 0
var idle_in: int = 0
var free_out: int = 0
var lost_out: int = 0
var lock_longest: int = 0
var locks_over_2s: int = 0
## Why each idle-in-reach tick stood: the picker's gap after a blow not over yet (`gap`), every row
## that fits Rivet's distance still on its cooldown (`cooldown`), a row free but the pick held
## (`held`: the boss script's holds_pick, a turn or a dash of the mover), or a row free and nothing
## started (`free`: the roll gave nothing).
var idle_why: Dictionary[StringName, int] = {
	&"gap": 0, &"cooldown": 0, &"held": 0, &"free": 0, &"dazed": 0
}
var _pos: Vector2 = Vector2.INF
var _facing: Vector2 = Vector2.ZERO
var _hp: float = -1.0
var _lock_from: int = -1
var _last_hit: int = -1
var _tick: int = 0


## BossMeter.step, once per counted tick.
func step(f: BossFight, r: Fighter) -> void:
	_tick += 1
	var moved: Vector2 = f.body.pos - _pos if _pos != Vector2.INF else Vector2.ZERO
	var turned: float = (
		absf(rad_to_deg(_facing.angle_to(f.body.facing))) if _pos != Vector2.INF else 0.0
	)
	_pos = f.body.pos
	_facing = f.body.facing
	var to: Vector2 = r.pos - f.body.pos
	var near: bool = in_reach(f, to.length())
	_lock(f, near)
	if f.state != BossFight.State.IDLE:
		return
	var mps: float = moved.length() / SimClock.TICK_DT
	if near:
		free_in += 1
		var still: bool = mps < MOVE_MPS and turned / SimClock.TICK_DT < TURN_DPS
		if still:
			idle_in += 1
			idle_why[why_idle(f, to.length())] += 1
	else:
		free_out += 1
		var closing: float = (
			moved.dot(to.normalized()) / SimClock.TICK_DT if to.length() > 0.01 else 0.0
		)
		lost_out += 1 if closing < CLOSE_MPS else 0


## True when an attack of the phase `f` is in is picked for Rivet at `dist` (cooldowns aside).
static func in_reach(f: BossFight, dist: float) -> bool:
	if f.phase >= f.spec.phases.size():
		return false
	for id: StringName in f.spec.phases[f.phase].attacks:
		var a: BossAttack = f.spec.attacks.get(id)
		if a != null and a.fits(dist):
			return true
	return false


## Why a boss free to act with Rivet at `dist` started nothing (see idle_why).
static func why_idle(f: BossFight, dist: float) -> StringName:
	if f.dazed > 0:
		return &"dazed"  # n39 unify: a daze, Torque's vent, the intro's squaring up
	if f.brain != null and f.t < BossPicker.gap(f):
		return &"gap"
	for id: StringName in f.spec.phases[f.phase].attacks:
		var a: BossAttack = f.spec.attacks.get(id)
		if a != null and a.fits(dist) and f.now() >= f.ready_at.get(id, 0):
			return &"held" if held(f) else &"free"
	return &"cooldown"


## The pick is held this tick: the boss script's own hold, or the mover's turn or dash (pure reads).
static func held(f: BossFight) -> bool:
	return f.brain != null and (f.brain.mover.dashing() or f.moves.holds_pick(f, f.brain))


## A hit (his hp fell) with Rivet `near` extends or starts a lock; a tell begun, a gap past
## LOCK_GAP or Rivet out of every band ends it.
func _lock(f: BossFight, near: bool) -> void:
	var hit: bool = _hp >= 0.0 and f.body.hp < _hp - 0.0001
	_hp = f.body.hp
	var gap: bool = _last_hit >= 0 and _tick - _last_hit > LOCK_GAP
	if f.state == BossFight.State.WINDUP or gap or not near:
		_close()
	if not hit or not near:
		return
	if _lock_from < 0 and f.state != BossFight.State.WINDUP:
		_lock_from = _tick
	_last_hit = _tick


func _close() -> void:
	if _lock_from >= 0:
		var n: int = _last_hit - _lock_from
		lock_longest = maxi(lock_longest, n)
		locks_over_2s += 1 if n > 120 else 0
	_lock_from = -1
	_last_hit = -1


func telemetry() -> Dictionary:
	var open: int = _last_hit - _lock_from if _lock_from >= 0 else 0
	return {
		"idle_in_reach": snappedf(float(idle_in) / float(maxi(free_in, 1)), 0.001),
		"lost_target": snappedf(float(lost_out) / float(maxi(free_out, 1)), 0.001),
		"free_in_reach_ticks": free_in,
		"free_out_ticks": free_out,
		"longest_lock_s": snappedf(float(maxi(lock_longest, open)) / 60.0, 0.01),
		"locks_over_2s": locks_over_2s + (1 if open > 120 else 0),
		"idle_why": idle_why.duplicate(),
	}
