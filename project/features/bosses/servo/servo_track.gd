class_name ServoTrack
extends RefCounted
## n38 gap 2 (--boss-brain only, servo.json `duel.track`): his close blows follow Rivet until the
## lock. bosses.json `aim_lock_at_windup` freezes every tell on its first tick, so Servo swung at
## where Rivet had stood and stood through the whole wind-up. For the rows listed here the lock
## comes `lock_s` before the blow: until then the engine turns his aim and body after Rivet each
## tick (BossFight._step_windup -> BossTurn.track), a lunging row walks him in toward its
## standoff (stalk_mps, a walk his legs carry), and a Rivet who leaves the row's band drops the
## tell: he lets the blow go and goes after him. From the lock nothing moves the blow (d8).
## No `track` block: every row locks as before.

## Row id -> ticks before the blow its aim locks.
var lock: Dictionary[StringName, int] = {}
var stalk_mps: float = 0.0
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
	k.stalk_mps = BossAttack.opt(row, "stalk_mps", 0.0)
	return k


## `f`'s tell is one of these rows and its aim still follows Rivet.
func tracking(f: BossFight) -> bool:
	if f.state != BossFight.State.WINDUP or f.attack == null or not lock.has(f.attack.id):
		return false
	return f.t < f.attack.windup - lock[f.attack.id]


## Every tick, first thing in ServoDuel.step (before the lunge and the kit read the lock).
## `standoff_m` > 0: the row lunges, and he walks in to stand that far short of Rivet.
func step(f: BossFight, target: Vector2, standoff_m: float) -> void:
	if not tracking(f):
		return
	tracked += 1 if f.t == 1 else 0
	f.locked = false  # the engine tracks him once more this tick
	var rel: Vector2 = target - f.body.pos
	if not f.attack.fits(rel.length()):
		_drop(f)
		return
	var ahead: float = rel.length() - standoff_m
	if standoff_m > 0.0 and ahead > 0.0:
		var move: Vector2 = rel.normalized() * minf(ahead, stalk_mps * SimClock.TICK_DT)
		f.body.pos += move
		stalked_m += move.length()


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
	return {"tracked": tracked, "dropped": dropped, "stalked_m": snappedf(stalked_m, 0.1)}
