class_name ServoTrack
extends RefCounted
## n38 gap 2 (--boss-brain only, servo.json `duel.track`): his close blows follow Rivet until the
## lock. bosses.json `aim_lock_at_windup` freezes every tell on its first tick, so Servo swung at
## where Rivet had stood and stood through the whole wind-up. For the rows listed here the lock
## comes `lock_s` before the blow: until then the engine turns his aim and body after Rivet each
## tick (BossFight._step_windup -> BossTurn.track) and he walks (stalk_mps, a walk his legs
## carry): in to the row's `stand_m`, and across with a Rivet circling faster than cut_dps. A
## Rivet who gets `drop_m` past the row's band drops the tell: he lets the blow go and goes after
## him (inside that margin the lunge still reaches). From the lock nothing moves the blow (d8).
## No `track` block: every row locks as before.

## The most the lock's lead turns the aim (degrees): LEAD_DEG, or HUG_DEG with Rivet inside HUG_M.
## n38 c7: 30 everywhere threw his blows past a hugger running round his legs (the hug bot won);
## c8: 10 everywhere gave the circler, met at 4-6 m, its win back.
const LEAD_DEG: float = 30.0
const HUG_DEG: float = 10.0
const HUG_M: float = 3.5

## Row id -> ticks before the blow its aim locks, and how close he walks in meanwhile (m).
var lock: Dictionary[StringName, int] = {}
var stand: Dictionary[StringName, float] = {}
var stalk_mps: float = 0.0
var cut_dps: float = 0.0
var drop_m: float = 0.0
## Locks that led Rivet's motion (telemetry).
var leads: int = 0
## Telemetry: tells that tracked, tells he dropped, metres he stalked in.
var tracked: int = 0
var dropped: int = 0
var stalked_m: float = 0.0


static func from_row(duel: Dictionary) -> ServoTrack:
	var k: ServoTrack = ServoTrack.new()
	var row: Dictionary = BossAttack.opt_object(duel, "track")
	var locks: Dictionary = BossAttack.opt_object(row, "lock_s")
	for id: Variant in locks.keys():
		k.lock[StringName(str(id))] = BossAttack.ticks(BossAttack.opt(locks, str(id), 0.0))
	var near: Dictionary = BossAttack.opt_object(row, "stand_m")
	for id: Variant in near.keys():
		k.stand[StringName(str(id))] = BossAttack.opt(near, str(id), 0.0)
	k.stalk_mps = BossAttack.opt(row, "stalk_mps", 0.0)
	k.cut_dps = BossAttack.opt(row, "cut_dps", 0.0)
	k.drop_m = BossAttack.opt(row, "drop_m", 0.0)
	return k


## `f`'s tell is one of these rows and its aim still follows Rivet.
func tracking(f: BossFight) -> bool:
	if f.state != BossFight.State.WINDUP or f.attack == null or not lock.has(f.attack.id):
		return false
	return f.t < f.attack.windup - lock[f.attack.id]


## Every tick, first thing in ServoDuel.step (before the lunge and the kit read the lock).
func step(f: BossFight, target: Vector2) -> void:
	if not tracking(f):
		_lead(f, target)
		return
	tracked += 1 if f.t == 1 else 0
	f.locked = false  # the engine tracks him once more this tick
	var rel: Vector2 = target - f.body.pos
	var d: float = rel.length()
	if d < f.attack.min_m - drop_m or d > f.attack.max_m + drop_m:
		_drop(f)
		return
	var move: Vector2 = stalk(f, rel)
	f.body.pos += move
	stalked_m += move.length()


## This tick's walk through the tracked part: in to stand_m, across with a circling Rivet.
func stalk(f: BossFight, rel: Vector2) -> Vector2:
	var dist: float = rel.length()
	if dist <= 0.01:
		return Vector2.ZERO
	var to: Vector2 = rel / dist
	var most: float = stalk_mps * SimClock.TICK_DT
	var move: Vector2 = Vector2.ZERO
	var near: float = stand.get(f.attack.id, -1.0)
	if near >= 0.0 and dist > near:
		move += to * minf(dist - near, most)
	var orbit: float = f.brain.seen.orbit_dps if f.brain != null else 0.0
	if cut_dps > 0.0 and absf(orbit) >= cut_dps:
		move += to.orthogonal() * signf(orbit) * most
	return move.limit_length(most)


## On the lock tick the aim leads Rivet's motion by the row's own `lead_s` (as the first-tick lock
## did, so a circling Rivet is still met), turned at most LEAD_DEG; from then on it never moves.
func _lead(f: BossFight, target: Vector2) -> void:
	var a: BossAttack = f.attack
	if a == null or not lock.has(a.id) or f.state != BossFight.State.WINDUP:
		return
	if f.t != a.windup - lock[a.id] or a.lead <= 0 or f.brain == null:
		return
	var led: Vector2 = target + f.brain.seen.vel * (a.lead * SimClock.TICK_DT) - f.body.pos
	if led.length() <= 0.01:
		return
	var cap: float = deg_to_rad(HUG_DEG if (target - f.body.pos).length() < HUG_M else LEAD_DEG)
	var turn: float = clampf(f.aim.angle_to(led), -cap, cap)
	f.aim = f.aim.rotated(turn)
	f.body.facing = f.aim
	leads += 1


## The aim of `f`'s tell is fixed (render: the visor flares at the lock, ServoRig).
static func locked(f: BossFight) -> bool:
	var m: ServoMoves = f.moves as ServoMoves
	if m == null or m.duel == null:
		return f.locked
	return f.locked and not m.duel.answer.track.tracking(f)


## The tell ends unthrown (BossFight.daze cancels a tell, never a blow; 0 ticks = no daze) and
## the row may come back once a tell's length has passed.
func _drop(f: BossFight) -> void:
	var a: BossAttack = f.attack
	@warning_ignore("return_value_discarded")
	f.daze(0)
	f.ready_at[a.id] = f.now() + a.windup
	dropped += 1


func telemetry() -> Dictionary:
	var out: Dictionary = {"tracked": tracked, "dropped": dropped, "leads": leads}
	out["stalked_m"] = snappedf(stalked_m, 0.1)
	return out
