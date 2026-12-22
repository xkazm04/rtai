class_name BossFight
extends RefCounted
## The boss state machine on the 60 Hz tick (lane n7-king framework, shared with servo):
## IDLE (walk, gap) -> WINDUP (the tell: aim tracks, then locks `lock` ticks before) -> ACTIVE
## (the zone or the charge lands, at most once per attack) -> RECOVER (the first `punish` ticks
## take punish_k) -> IDLE. Phases are entered by hp fraction, one at a time: damage past the next
## threshold is held there until that phase begins (no skipped phase). A phase change cuts a
## tell, never an active attack or its recovery, then plays TRANSITION (invulnerable). Hits never
## cancel an attack. Attack picks come from the boss's named RNG stream (replay-safe).

signal phase_changed(index: int, id: StringName)
signal attack_windup(attack: StringName)
signal attack_active(attack: StringName)
signal attack_recovered(attack: StringName)
signal adds_wanted(archetype: StringName, count: int)
signal defeated

enum State { IDLE, WINDUP, ACTIVE, RECOVER, TRANSITION, DEFEATED, DOWN, CHECK }

## A stun dazes a boss this many ticks at most (0.6 s: a read, never a lock-down).
const DAZE_MAX: int = 36

var spec: BossSpec
var body: Fighter
var moves: BossMoves
var state: State = State.IDLE
var phase: int = 0
## Ticks spent in the current state.
var t: int = 0
var attack: BossAttack = null
## The aim (unit) and origin; frozen at the lock.
var aim: Vector2 = Vector2.RIGHT
var origin: Vector2 = Vector2.ZERO
## Scripted moves can ask for a first-tick lock. With tracking, only the plant commits.
var locked: bool = false:
	get:
		return track.planted if track != null and track.owns_windup() else locked
var track: BossTrack = null
## Fault plant for the tests: the aim never locks (it tracks through the whole tell).
var plant_no_lock: bool = false
## Ticks of daze left (a stun: the boss stands, no walk, no new attack).
var dazed: int = 0
## The stance break running now (State.DOWN): its ticks, and what a hit on him is worth in it.
var down_ticks: int = 0
var down_k: float = 1.0
var hits: int = 0
var landed: bool = false
## I-frame contact this window and its first tick (BossBlow).
var was_met: bool = false
var met: bool = false
## The boss script's late hits in this step's return (parcels, coins): credited to the boss.
var late_hit: float = 0.0
## --boss-brain: the reactive picker and movement (BossBrain); null = the picker and walk below.
var brain: BossBrain = null
## The tick each attack is off cooldown.
var ready_at: Dictionary[StringName, int] = {}
var _rng: RandomNumberGenerator
var _pending: int = -1
var _tick: int = 0
var _adds: BossCall = BossCall.new()


func _init(p_spec: BossSpec, rng: RandomNumberGenerator, at: Vector2) -> void:
	spec = p_spec
	_rng = rng
	body = Fighter.make(Fighter.Kind.BOSS, 900, at, spec.hp)
	body.radius_m = spec.radius_m
	body.body_class = spec.body_class
	moves = BossMoves.make(spec.script_path)
	if spec.keep_m >= 0.0:
		moves.keep_m = spec.keep_m


## Starts the fight in phase `index` (0-based; --phase=N is N-1) at that phase's hp.
func start(index: int = 0) -> void:
	phase = clampi(index, 0, spec.phases.size() - 1)
	body.hp = spec.hp * spec.phases[phase].hp_below
	_enter(State.IDLE)
	_begin_phase()


## `open`: the target can be hit this tick. A blow that reaches him while he cannot be (a roll's
## i-frames) is not spent: it lands the first tick of its active window he is open again.
func step(tick: int, target: Vector2, target_r: float, open: bool = true) -> float:
	_tick = tick
	if state == State.DEFEATED:
		return 0.0
	t += 1
	if state != State.TRANSITION:
		_call(_adds.step(spec.phases[phase]))
	var extra: float = BossTrack.moves_tick(self, target, target_r)
	late_hit = extra
	if brain != null and brain.mind != null:
		brain.mind.step(self, target, target_r)  # n43: his read of the player, played on this blow
	if dazed > 0:
		dazed -= 1
		return extra
	match state:
		State.IDLE:
			if brain != null:
				brain.idle(self, target)
			else:
				moves.idle_step(self, target)
				if t >= spec.phases[phase].gap:
					_try_attack(target)
		State.WINDUP:
			_step_windup(target)
		State.ACTIVE:
			return _step_active(target, target_r, open) + extra
		State.RECOVER:
			if t >= attack.recovery or BossDefence.rebuffed(self):
				attack_recovered.emit(attack.id)
				_after_attack()
		State.DOWN, State.CHECK:
			if t >= (down_ticks if state == State.DOWN else track.row.check_ticks):
				_after_attack()
		State.TRANSITION:
			if t >= spec.phases[_pending].transition:
				phase = _pending
				_pending = -1
				_enter(State.IDLE)
				_begin_phase()
	return extra


## A stun can interrupt a tell, never an active attack, a recovery, a transition or a brace.
func daze(ticks: int) -> bool:
	if BossDefenceOwn.shrugs(self, ticks):
		return false
	if state != State.IDLE and state != State.WINDUP:
		return false
	if state == State.WINDUP:
		_enter(State.IDLE)
	dazed = maxi(dazed, mini(ticks, DAZE_MAX))
	return true


## The stance broke (BossStance): whatever he was doing is cut and he lies open for `ticks`.
func knock_down(ticks: int, k: float) -> bool:
	if state in [State.TRANSITION, State.DEFEATED, State.DOWN]:
		return false
	down_ticks = ticks
	down_k = k
	dazed = 0
	_enter(State.DOWN)
	return true


## A parried blow ends there: the active window is over and the punish window begins.
func cut_short() -> void:
	if state == State.ACTIVE:
		_enter(State.RECOVER)


## A hit on the boss; returns the hp it took (0 in a transition or once defeated).
func hurt(amount: float) -> float:
	if state == State.TRANSITION or state == State.DEFEATED or amount <= 0.0:
		return 0.0
	if state in [State.RECOVER, State.CHECK] and t <= attack.punish:
		amount *= attack.punish_k
	elif state == State.DOWN:
		amount *= down_k
	var line_hp: float = _line_hp(0.0)
	var floor_hp: float = _line_hp(0.5) if state == State.DOWN else line_hp
	var before: float = body.hp
	body.hp = maxf(body.hp - amount, floor_hp)
	body.hurt_tick = _tick
	if body.hp <= 0.0:
		_enter(State.DEFEATED)
		defeated.emit()
	elif body.hp <= line_hp and _pending < 0 and phase + 1 < spec.phases.size():
		_pending = phase + 1
		if state == State.IDLE or state == State.WINDUP:
			_enter(State.TRANSITION)
	return before - body.hp


## What a hit landed this tick is credited to: the active attack, else the boss itself (a late
## hit from BossMoves.tick, outside any active window).
func hit_id() -> StringName:
	return attack.id if attack != null and state == State.ACTIVE else spec.id


## The sim tick of the last step (views pose rigs on it, never on the frame delta).
func now() -> int:
	return _tick


func hp_frac() -> float:
	return body.hp / spec.hp


## Ticks left in the tell (0 outside WINDUP): views grow the telegraph with it.
func tell_left() -> int:
	return attack.windup - t if state == State.WINDUP else 0


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(state)
	out.put_32(phase)
	out.put_32(t)
	out.put_float(body.pos.x)
	out.put_float(body.pos.y)
	out.put_float(body.hp)
	out.put_32(hits)
	out.put_32(_adds.asked)
	moves.write_state(out)
	if track != null:
		track.write_state(out)


## The hp the next phase begins at; `past` (0-1) is how far into that phase a blow may bite.
func _line_hp(past: float) -> float:
	var next: int = _pending if _pending >= 0 else phase + 1
	var p: Array[BossSpec.Phase] = spec.phases
	var at: float = p[next].hp_below if next < p.size() else 0.0
	return spec.hp * lerpf(at, p[next + 1].hp_below if next + 1 < p.size() else 0.0, past)


func _try_attack(target: Vector2) -> void:
	var a: BossAttack = BossPool.roll(self, body.pos.distance_to(target), _tick, _rng)
	if a != null:
		begin(a, target)


## Starts `a`'s tell on `target` (the pick above, or BossBrain's).
func begin(a: BossAttack, target: Vector2) -> void:
	attack = a
	locked = false
	landed = false
	was_met = false
	ready_at[attack.id] = _tick + attack.length() + attack.cooldown
	_enter(State.WINDUP)
	BossTurn.track(self, target)
	attack_windup.emit(attack.id)


func _step_windup(target: Vector2) -> void:
	if track != null and track.lost:
		_enter(State.CHECK)
		return
	if not locked and (track == null or not track.owns_windup()):
		moves.track_windup(self, target)
		locked = t >= attack.windup - attack.lock and not plant_no_lock
	elif locked and attack.leap_m > 0.0:  # hop onto the planted ring
		body.pos += (origin - body.pos) / float(maxi(attack.windup - t, 1))
	if t >= attack.windup:
		if plant_no_lock:
			BossTurn.track(self, target)
		_enter(State.ACTIVE)
		if attack.adds_count > 0:
			adds_wanted.emit(attack.adds_archetype, attack.adds_count)
		attack_active.emit(attack.id)


func _step_active(target: Vector2, target_r: float, open: bool) -> float:
	var dealt: float = BossBlow.step(self, target, target_r, open)
	if t >= attack.active:
		_enter(State.RECOVER)
	return dealt


func _after_attack() -> void:
	_enter(State.TRANSITION if _pending >= 0 else State.IDLE)


func _begin_phase() -> void:
	moves.phase_entered(self, phase)
	phase_changed.emit(phase, spec.phases[phase].id)
	_call(_adds.begin(spec.phases[phase]))


func _call(n: int) -> void:
	if n > 0:
		adds_wanted.emit(spec.phases[phase].adds_archetype, n)


func _enter(s: State) -> void:
	state = s
	t = 0
