class_name KronkStride
extends RefCounted
## How Kronk's body moves between blows under --boss-brain (KronkMoves.brain_step; the sim, so
## hashed): a giant with mass. His walk gets up to speed and brakes (kronk.json `weight`), it
## heads for where Rivet is going (lead_s: he cuts a circler off instead of trailing him), and
## his lurch is three beats: a crouch that holds the pick (the tell of the lurch), a push to a
## landing spot fixed when the crouch began, and a landing after which the next blow comes with
## no gap. In the storm (phase 2) the landing is a quake: a told blow of his own body.
## The row's `brain` block still says when (dash.when_m, cd_s) and how far and fast (m, mps).

enum Lurch { NONE, CROUCH, PUSH, LAND }

## A push shorter than this (m) stays a step on the ground.
const HOP_MIN_M: float = 2.0

var speed: float = 0.0
var lurch: Lurch = Lurch.NONE
## Ticks in the lurch's current beat.
var beat: int = 0
## The tick of the last landing (the view's heavy footfall), -1 before the first.
var landed_tick: int = -1
## The landing beat ended this tick: the next blow is picked now (KronkMoves reads and clears it).
var just_landed: bool = false
## Where the lurch under way will come down (fixed when the crouch begins).
var land_at: Vector2 = Vector2.ZERO
## The storm (KronkMoves.phase_entered): the landing is a quake of this radius (0 = none), and
## the lurch's cooldown is scaled by cd_k.
var quake_r: float = 0.0
var cd_k: float = 1.0
## The floor's far edge (its smallest y; KronkHook sets it): he keeps headroom_m below it, so
## the 9 m of him drawn up the screen stays under the boss bar.
var top_y: float = -INF
var lurches: int = 0
var backsteps: int = 0
## It has stepped (KronkMoves hashes it only then).
var used: bool = false
## He lurches whenever there is ground to cover (KronkMoves: the magnet is jammed).
var eager: bool = false
var _dir: Vector2 = Vector2.RIGHT
var _left_m: float = 0.0
var _push_m: float = 0.0
var _ready: int = 0
var _last: int = -10
var _back_left: float = 0.0
var _back_ready: int = 0


func step(f: BossFight, brain: BossBrain, w: KronkTuning) -> void:
	var read: BossRead = brain.seen
	var cfg: Dictionary = f.spec.brain
	var to: Vector2 = read.rel / read.dist if read.dist > 0.01 else f.body.facing
	if f.now() - _last > 1:  # a blow, a break or a daze came between: he starts from a stand
		speed = 0.0
		lurch = Lurch.NONE
		_back_left = 0.0
	_last = f.now()
	used = true
	brain.mover.face(f, brain, to)
	var keep: float = BossAttack.opt(cfg, "keep_m", f.moves.keep_m)
	if lurch == Lurch.NONE and _wants_lurch(f, brain, keep + w.lurch_min_m):
		_begin(f, brain, w, keep)
	if lurch != Lurch.NONE:
		_lurch(f, w)
	else:
		_walk(f, brain, w, keep)
	f.body.pos.y = maxf(f.body.pos.y, top_y + w.headroom_m)
	brain.mover.hold = lurch != Lurch.NONE


## The walk: toward where Rivet will be in lead_s, speeding up and braking like a mass.
func _walk(f: BossFight, brain: BossBrain, w: KronkTuning, keep: float) -> void:
	var read: BossRead = brain.seen
	var top: float = BossAttack.opt(f.spec.brain, "move_mps", f.spec.move_mps) * f.moves.speed_k
	if _back_left > 0.0 or _wants_room(f, read.dist, keep, w):
		_give_ground(f, read, w, keep)
		return
	var want: float = top if read.dist > keep else 0.0
	var rate: float = w.accel_mps2 if want > speed else w.brake_mps2
	speed = move_toward(speed, want, rate * SimClock.TICK_DT)
	var led: Vector2 = read.rel + read.vel * w.lead_s
	if led.length() > 0.01:
		_dir = led.normalized()
	f.body.pos += _dir * speed * SimClock.TICK_DT


## A Rivet glued to his feet: he is inside keep_m by back_when_m and the step is off cooldown.
func _wants_room(f: BossFight, dist: float, keep: float, w: KronkTuning) -> bool:
	return w.back_m > 0.0 and f.now() >= _back_ready and dist < keep - w.back_when_m


## One heavy step back from Rivet, facing him (up to back_m, at back_mps): he makes room for his own
## blows instead of standing over a hugger. A blow may start in the middle of it.
func _give_ground(f: BossFight, read: BossRead, w: KronkTuning, keep: float) -> void:
	if _back_left <= 0.0:
		_back_left = minf(w.back_m, keep - read.dist)  # never past keep_m: he does not walk back in
		_back_ready = f.now() + w.back_cd_ticks
		backsteps += 1
	var away: Vector2 = -read.rel / read.dist if read.dist > 0.01 else -f.body.facing
	var m: float = minf(w.back_mps * SimClock.TICK_DT, _back_left)
	f.body.pos += away * m
	_back_left -= m
	speed = 0.0


func _lurch(f: BossFight, w: KronkTuning) -> void:
	var dash: Dictionary = BossAttack.opt_object(f.spec.brain, "dash")
	beat += 1
	match lurch:
		Lurch.CROUCH:
			speed = move_toward(speed, 0.0, w.brake_mps2 * SimClock.TICK_DT)
			f.body.pos += _dir * speed * SimClock.TICK_DT
			if beat >= w.crouch_ticks:
				_dir = (land_at - f.body.pos).normalized()
				_left_m = land_at.distance_to(f.body.pos)
				_push_m = _left_m
				_enter(Lurch.PUSH)
		Lurch.PUSH:
			speed = BossAttack.opt(dash, "mps", 0.0)
			var m: float = minf(speed * SimClock.TICK_DT, _left_m)
			f.body.pos += _dir * m
			_left_m -= m
			if _left_m <= 0.0:
				speed = 0.0
				landed_tick = f.now()
				var cd: float = BossAttack.opt(dash, "cd_s", 0.0) * cd_k
				_ready = f.now() + BossAttack.ticks(cd * (w.jam_lurch_cd_k if eager else 1.0))
				_enter(Lurch.LAND)
		Lurch.LAND:
			if beat >= w.land_ticks:
				_enter(Lurch.NONE)
				just_landed = true
				f.t = maxi(f.t, BossPicker.gap(f))  # the landing sets up a blow: no gap


## The crouch begins: where he will land is fixed now, keep_m short of where Rivet is going
## and no farther than the lurch reaches, so the landing is told for the whole crouch and push.
func _begin(f: BossFight, brain: BossBrain, w: KronkTuning, keep: float) -> void:
	var led: Vector2 = brain.seen.rel + brain.seen.vel * w.lead_s
	var reach: float = BossAttack.opt(BossAttack.opt_object(f.spec.brain, "dash"), "m", 0.0)
	var dir: Vector2 = led.normalized() if led.length() > 0.01 else f.body.facing
	land_at = f.body.pos + dir * clampf(led.length() - keep, 0.0, reach)
	land_at.y = maxf(land_at.y, top_y + w.headroom_m)
	_enter(Lurch.CROUCH)
	lurches += 1
	brain.mover.dashes += 1


## The landing of a storm lurch shakes the ground round it: true on the tick after he lands
## for a body of radius `r` at `at` inside quake_r of his feet.
func quake_hits(now: int, feet: Vector2, at: Vector2, r: float) -> bool:
	return quake_r > 0.0 and now == landed_tick + 1 and feet.distance_to(at) <= quake_r + r


## The way out of the coming landing's quake for a body at `at` (radius `r`), or zero.
func quake_away(at: Vector2, r: float) -> Vector2:
	var coming: bool = lurch == Lurch.CROUCH or lurch == Lurch.PUSH
	if quake_r <= 0.0 or not coming or land_at.distance_to(at) > quake_r + r:
		return Vector2.ZERO
	return (at - land_at).normalized() if at.distance_to(land_at) > 0.05 else Vector2.UP


## 0..1..0 through the push of a lurch long enough to leave the ground (the view's hop: the
## sim's body stays on the floor), else 0.
func airborne() -> float:
	if lurch != Lurch.PUSH or _push_m < HOP_MIN_M:
		return 0.0
	return sin(PI * clampf(1.0 - _left_m / _push_m, 0.0, 1.0))


## A lurch is due: off cooldown, Rivet beyond `beyond` m, and far (dash.when_m) or a kiter.
func _wants_lurch(f: BossFight, brain: BossBrain, beyond: float) -> bool:
	var dash: Dictionary = BossAttack.opt_object(f.spec.brain, "dash")
	if dash.is_empty() or f.now() < _ready or brain.seen.dist <= beyond:
		return false
	var kiting: bool = brain.habits.level(BossHabits.KITE) >= brain.table.level_floor
	return eager or kiting or brain.seen.dist > BossAttack.opt(dash, "when_m", INF)


func _enter(to: Lurch) -> void:
	lurch = to
	beat = 0


func write_state(out: StreamPeerBuffer) -> void:
	out.put_float(speed)
	out.put_32(lurch)
	out.put_32(beat)
	out.put_32(_ready)
	out.put_float(_left_m)
	out.put_float(quake_r)
	out.put_float(_back_left)
	out.put_32(_back_ready)
