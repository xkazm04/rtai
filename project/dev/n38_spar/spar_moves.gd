class_name SparMoves
extends BossMoves
## Latch's spring. A timed defence steals the remaining beats of a pair or triple.

const KNOCK: StringName = &"knock"
const HINGE: StringName = &"hinge"
const HOLD: StringName = &"latch"
const DRIVE: StringName = &"drive"
const BRACE_K: float = 0.15
const RETURN_TICKS: int = 72
const STREAM_TICKS: int = 36
const REPLY_TICKS: int = 18

var beat: int = 0
var side: float = 1.0
var braced: bool = false
var counter: bool = false
var last_impact: int = -1000
var counters: int = 0
var escapes: int = 0
var dodges: int = 0
var parries: int = 0
var _prev: StringName = &""
var _last_pick: int = -1000
var _run_m: float = INF  # One shove past the expected mark. Freezes with aim.


func phase_entered(f: BossFight, _phase: int) -> void:
	beat = 0
	_prev = &""
	f.body.shove_k = BRACE_K


func tick(f: BossFight, target: Vector2, target_r: float) -> float:
	var delta_m: Vector2 = target - f.body.pos
	if f.state == BossFight.State.ACTIVE and f.attack.id == DRIVE:
		if f.landed or f.origin.distance_to(f.body.pos) >= _run_m - 0.00001:
			f.cut_short()
	if f.state == BossFight.State.WINDUP and not f.locked:
		_load(f, delta_m, target_r)
		if f.attack.id == DRIVE:
			_run_m = run_length(f.attack, f.body.pos.distance_to(target), f.brain.seen.closing)
	elif f.state in [BossFight.State.RECOVER, BossFight.State.TRANSITION]:
		SparFootwork.approach(f, delta_m, side, true)
	return 0.0


## Budget the ground a runner gains while the plate is planted. No steering.
static func run_length(a: BossAttack, gap: float, closing: float) -> float:
	var drift: float = maxf(0.0, -closing) * a.lock * SimClock.TICK_DT
	return minf(a.range_m, gap + a.knock_m + drift)


func _load(f: BossFight, offset: Vector2, target_r: float) -> void:
	var a: BossAttack = f.attack
	var reach: float = a.range_m + target_r
	var travel: float = maxf(0.0, offset.length() - f.spec.keep_m)
	var step: float = f.spec.move_mps * SimClock.TICK_DT
	var remain: int = f.tell_left() - a.lock
	if offset.length() > reach + step * (remain + 1):
		# Drop a short tell that cannot connect. The next pick has a whole new wind-up.
		if f.daze(0):
			escapes += 1
			beat = 0
			f.body.pos += offset.normalized() * step
		return
	var move: Vector2 = offset.normalized() * minf(step, travel)
	if travel < step and remain > 0:
		var strafe: float = BossAttack.opt(f.spec.brain, "strafe_k", 0.0)
		move += SparFootwork.outside(offset, side) * step * strafe
	f.body.pos += move.limit_length(step)


func brain_step(f: BossFight, brain: BossBrain) -> void:
	var read: BossRead = brain.seen
	var target: Vector2 = f.body.pos + read.rel
	SparFootwork.approach(f, read.rel, side, false)
	var dist: float = f.body.pos.distance_to(target)
	var phase: BossSpec.Phase = f.spec.phases[f.phase]
	# Don't mistake our own shove for a runner. Walk the last step back into the pair.
	var pushed: bool = _prev == DRIVE and f.landed and read.closing >= -f.spec.move_mps * 0.6
	var remote: bool = dist > f.spec.attacks[HINGE if pushed else KNOCK].max_m
	if dist > f.spec.attacks[DRIVE].max_m or read.hp_frac <= 0.0:
		return
	var chain: bool = beat > 0 and beat < 2 + f.phase
	var wait: int = mini(REPLY_TICKS, phase.gap) if counter else phase.gap
	if not chain and not remote and f.t < wait:
		return
	var id: StringName = choice(f, brain, chain, remote)
	if not f.spec.attacks[id].fits(dist):
		return
	if not chain:
		beat = 0
		side *= -1.0
	brain.why = BossPicker.CHAIN if chain else brain.habits.top()
	brain.chains += int(chain)
	brain.picks[brain.why] = brain.picks.get(brain.why, 0) + 1
	brain.chain_from = &""
	beat += 1
	_prev = id
	_last_pick = f.now()
	counters += int(counter)
	counter = false
	f.begin(f.spec.attacks[id], target)


func choice(f: BossFight, brain: BossBrain, chain: bool, remote: bool) -> StringName:
	var phase: BossSpec.Phase = f.spec.phases[f.phase]
	if remote:
		return DRIVE
	if f.phase > 0 and _prev != HOLD:
		var habit: BossHabits = brain.habits
		var delayed: float = maxf(habit.level(BossHabits.TURTLE), habit.level(BossHabits.ROLL_SPAM))
		if delayed >= brain.table.level_floor or _prev == HINGE:
			return HOLD
	if chain:
		for next: StringName in f.spec.attacks[_prev].follows:
			if next in phase.attacks:
				return next
		return KNOCK
	if _prev in [HINGE, HOLD]:
		return KNOCK
	var crowd: bool = counter or brain.seen.behind or absf(brain.seen.orbit_dps) > 100.0
	return HINGE if crowd or _prev == KNOCK else phase.attacks[0]


func holds_pick(_f: BossFight, _brain: BossBrain) -> bool:
	return true  # the phrase owns the pick


func shrugs(_ticks: int) -> bool:
	return braced


func active_step(f: BossFight, target: Vector2, target_r: float) -> bool:
	if f.attack.id != DRIVE:
		return super.active_step(f, target, target_r)
	var a: BossAttack = f.attack
	var left: float = maxf(0.0, minf(a.range_m, _run_m) - f.origin.distance_to(f.body.pos))
	f.body.pos += f.aim * minf(left, a.move_mps * SimClock.TICK_DT)
	return BossZone.body_hits(f.body.pos, f.body.radius_m, a, target, target_r)


## The guard stays open through the full recovery after a string.
func settle(f: BossFight, parry: bool, dodge: bool) -> void:
	if (parry or dodge) and f.knock_down(RETURN_TICKS, 1.0):
		parries += int(parry)
		dodges += int(dodge)
		beat = 0
		counter = false
		last_impact = -1000
	var open: bool = f.state in [BossFight.State.DOWN, BossFight.State.DEFEATED]
	var free: bool = f.state in [BossFight.State.RECOVER, BossFight.State.IDLE]
	var rests: bool = free and beat >= 2 + f.phase
	var front: bool = f.body.facing.dot(f.brain.seen.rel) >= 0.0
	braced = not open and not rests and front
	f.body.damage_k = BRACE_K if braced else 1.0
	f.body.shove_k = BRACE_K if braced else 1.0


func impact(tick_at: int) -> void:
	if tick_at - last_impact <= STREAM_TICKS and last_impact >= _last_pick:
		counter = true
	last_impact = tick_at


func telemetry() -> Dictionary:
	return {
		"counters": counters,
		"escapes": escapes,
		"perfect_rolls": dodges,
		"parry_opens": parries,
	}


func write_state(out: StreamPeerBuffer) -> void:
	super.write_state(out)
	out.put_32(beat)
	out.put_float(side)
	out.put_32(int(braced))
	out.put_32(int(counter))
	out.put_32(last_impact)
	out.put_32(_last_pick)
	out.put_float(_run_m)
	out.put_utf8_string(String(_prev))
