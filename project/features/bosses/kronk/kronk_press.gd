class_name KronkPress
extends RefCounted
## Kronk through his own blows under --boss-brain (kronk.json `press`, KronkPressTuning; the sim,
## so hashed once used). Between blows KronkStride walks him; this class keeps the giant from
## standing like a turret while a blow is told and spent:
## - The crane hunts: a slam's ring (the reach rows) follows Rivet over the floor at ring_mps, led
##   by his motion for the time left to the drop, until the row's `lock` before the drop; then it
##   stays put (the d8 rule). The view hitches the magnet up on that tick: the body's "move now".
## - The claw jab and the sweep (the other rows of `lock_s`) aim at Rivet until their own lock
##   (the shared BossTurn tracker) instead of being fixed at the pick (bosses.json's
##   aim_lock_at_windup freezes every row's aim on the tell's first tick).
## - A tell whose target got away before its lock (Rivet beyond the row's reach + cancel_m) is
##   dropped: he goes on to his walk, his lurch or his pull instead of hitting empty ground.
## - Through a tell (before its lock) he keeps walking at walk_k of his pace when Rivet is beyond
##   keep_m; in a recovery he turns his body to Rivet (turn_k of his rate) and, once the magnet is
##   out of the ground and walk_from_k of it has run, walks on too.

## The reel's stumble back (m/s): a heavy step, over about a quarter second.
const STUMBLE_MPS: float = 3.0

var tuning: KronkPressTuning
## Where the ring is now (reach rows).
var ring: Vector2 = Vector2.ZERO
## The WINDUP tick (f.t) the ring stops following on, -1 = no ring is following.
var lock_t: int = -1
var speed: float = 0.0
var cancels: int = 0
## Ticks a trigger was let go while he was busy, and parried blows that staggered him (telemetry).
var unseen: int = 0
var reels: int = 0
## The extra hp the counters in a reel took (KronkHook._counter, telemetry).
var countered: float = 0.0
var used: bool = false
## The turret meter (telemetry only).
var meter: KronkStill = KronkStill.new()
## How far this reel has stumbled him back (m).
var _stumbled: float = 0.0


func _init(p_tuning: KronkPressTuning = KronkPressTuning.shipped()) -> void:
	tuning = p_tuning


## KronkMoves.tick under the flag, every tick before the fight steps its state.
func step(f: BossFight, moves: KronkMoves, target: Vector2) -> void:
	used = true
	meter.step(f)
	if not tuning.on:
		return
	if f.state != BossFight.State.IDLE:
		_unsee(f.brain.reactions)
	match f.state:
		BossFight.State.WINDUP:
			_tell(f, moves, target)
		BossFight.State.RECOVER:
			_recover(f, moves, target)
		BossFight.State.ACTIVE:
			if f.t == 1 and f.attack.id in moves.tuning.reach_attacks:
				meter.drop(target, f.origin)
			speed = 0.0
		_:
			speed = 0.0


## A giant in the middle of a blow does not take in what Rivet's hands do: a trigger of the
## `fresh` rows seen while he is busy is let go (no miss, no cooldown), so what Rivet is doing the
## moment Kronk is free is what he answers (a swing still running as his recovery ends is jabbed).
func _unsee(r: BossReactions) -> void:
	for row: BossReactions.Row in r.rows:
		if row.seen >= 0 and row.on in tuning.fresh:
			row.seen = -1
			unseen += 1


## KronkHook: his blow was just parried and cut short. The recovery is set back by reel_s: he
## reels (the view's stagger) and the whole of it is the punish window.
func reel(f: BossFight) -> void:
	if not tuning.on or f.brain == null or f.state != BossFight.State.RECOVER:
		return
	f.t -= BossAttack.ticks(tuning.reel_s)
	reels += 1


## Ticks of a row's tell left after its ring (a reach row) or its aim stops following.
func lock_ticks(a: BossAttack) -> int:
	var s: float = tuning.lock_s.get(a.id, 0.0)
	return BossAttack.ticks(s)


func _tell(f: BossFight, moves: KronkMoves, target: Vector2) -> void:
	var a: BossAttack = f.attack
	var reach: bool = a.id in moves.tuning.reach_attacks
	if f.t == 1:
		_begin(f, moves, target, reach)
	var free: bool = f.t < lock_t if reach else (tuning.lock_s.has(a.id) and not f.locked)
	if not free:  # locked; the far blows (`advance`) still come on while the magnet charges
		if a.id in tuning.advance:
			_walk(f, moves, target)
		else:
			_brake(moves.tuning)
		return
	var reach_m: float = maxf(moves.tuning.reach_max_m, a.max_m) if reach else a.range_m
	if f.body.pos.distance_to(target) > reach_m + tuning.cancel_m:
		_cancel(f)
		return
	_walk(f, moves, target)
	if reach:
		var lead: int = mini(a.lead, a.windup - f.t)
		var want: Vector2 = moves.reach_spot(f, target, lead)
		ring = moves.clamp_reach(f, ring.move_toward(want, tuning.ring_mps * SimClock.TICK_DT))
		f.origin = ring
		var to: Vector2 = ring - f.body.pos
		if to.length() > 0.01:
			f.body.facing = BossTurn.rotate(f.body.facing, to.normalized(), BossTurn.dps(f))
			f.aim = f.body.facing


## The tell's first tick: a reach row's ring starts where the boom first swings (the shared
## tracker keeps its hands off it: this class moves it); a track row's aim is let free.
func _begin(f: BossFight, moves: KronkMoves, target: Vector2, reach: bool) -> void:
	speed = moves.stride.speed
	lock_t = -1
	if reach:
		lock_t = maxi(f.attack.windup - lock_ticks(f.attack), 1)
		ring = moves.reach_spot(f, target)
		f.origin = ring
		f.locked = true
	elif tuning.lock_s.has(f.attack.id):
		f.attack.lock = mini(lock_ticks(f.attack), f.attack.windup)
		f.locked = f.attack.lock >= f.attack.windup


func _recover(f: BossFight, moves: KronkMoves, target: Vector2) -> void:
	if f.t < 0:  # reeling from a parry: he stumbles a step back off Rivet, no turn, no walk
		_brake(moves.tuning)
		var away: Vector2 = (f.body.pos - target).normalized()
		var left: float = tuning.stumble_m - _stumbled
		if left > 0.0 and away != Vector2.ZERO:
			var m: float = minf(STUMBLE_MPS * SimClock.TICK_DT, left)
			f.body.pos += away * m
			_stumbled += m
		return
	_stumbled = 0.0
	var to: Vector2 = target - f.body.pos
	if to.length() > 0.01:
		var rate: float = BossTurn.dps(f) * tuning.turn_k
		f.body.facing = BossTurn.rotate(f.body.facing, to.normalized(), rate)
	if moves.magnet.stuck or f.t < roundi(f.attack.recovery * tuning.walk_from_k):
		_brake(moves.tuning)
		return
	_walk(f, moves, target)


## He walks on toward Rivet at walk_k of his pace while Rivet is beyond keep_m (a mass: it
## speeds up and brakes as KronkStride's walk does).
func _walk(f: BossFight, moves: KronkMoves, target: Vector2) -> void:
	var w: KronkTuning = moves.tuning
	var keep: float = BossAttack.opt(f.spec.brain, "keep_m", f.moves.keep_m)
	var top: float = BossAttack.opt(f.spec.brain, "move_mps", f.spec.move_mps) * f.moves.speed_k
	var d: Vector2 = target - f.body.pos
	var want: float = top * tuning.walk_k if d.length() > keep else 0.0
	var rate: float = w.accel_mps2 if want > speed else w.brake_mps2
	speed = move_toward(speed, want, rate * SimClock.TICK_DT)
	if d.length() > 0.01:
		f.body.pos += d.normalized() * speed * SimClock.TICK_DT
	f.body.pos.y = maxf(f.body.pos.y, moves.stride.top_y + w.headroom_m)


func _brake(w: KronkTuning) -> void:
	speed = move_toward(speed, 0.0, w.brake_mps2 * SimClock.TICK_DT)


## The target got away before the lock: the tell is dropped (BossFight.daze(0) cancels a tell
## and dazes nobody) and the row may come back after cancel_cd.
func _cancel(f: BossFight) -> void:
	f.ready_at[f.attack.id] = f.now() + BossAttack.ticks(tuning.cancel_cd_s)
	@warning_ignore("return_value_discarded")
	f.daze(0)
	lock_t = -1
	cancels += 1


func telemetry() -> Dictionary:
	var out: Dictionary = meter.telemetry()
	out["cancels"] = cancels
	out["unseen"] = unseen
	out["reels"] = reels
	out["countered"] = snappedf(countered, 0.1)
	return out


func write_state(out: StreamPeerBuffer) -> void:
	out.put_float(ring.x)
	out.put_float(ring.y)
	out.put_32(lock_t)
	out.put_float(speed)
	out.put_32(cancels)
	out.put_float(_stumbled)
