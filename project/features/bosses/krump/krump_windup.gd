class_name KrumpWindup
extends RefCounted
## The suit through a tell, before the aim locks (krump.json `stride.windup`, --boss-brain, n38
## gap 2). He used to plant at the tell's first tick and throw the blow at the spot Rivet had
## left. Now, for the blows in `ids` (unled ones: the fists and the stomp), until the lock: he
## TRACKS (the fight's own aim follows Rivet; the rows' aim_lock_s are shorter in duel_rows) and
## STEPS IN, a heavy shuffle of step_mps toward a Rivet beyond in_k of the blow's reach, so one
## step back is not a free dodge; and a Rivet who gets clear (beyond the blow's max_m + leave_m,
## moving away) makes him DROP the blow: back to his walk at once (the row waits cancel_cd_s),
## never a whiff he stands through. After the lock nothing moves: the d8 rule holds. The LED
## blows in `led` (the backhand, the megaphone: the brain locks a led blow at its first tick) are
## unlocked on their first tick and turn with Rivet until their own later lock too, no step-in.
## Sim state: hashed through KrumpMoves.write_state.

var cancels: int = 0
var step_ticks: int = 0
var unlocked: int = 0
## The velocity the step-in gave him this tick (KrumpStride carries it on), m/s.
var vel: Vector2 = Vector2.ZERO
var _cfg: Dictionary = {}
var _ids: Array[StringName] = []
var _led: Array[StringName] = []


func setup(cfg: Dictionary) -> void:
	_cfg = cfg
	_ids = _names(cfg, "ids")
	_led = _names(cfg, "led")


## Every tick before the fight's own step: true when he dropped the blow this tick.
func step(f: BossFight, read: BossRead) -> bool:
	vel = Vector2.ZERO
	unlock(f)
	if not tracks(f):
		return false
	var a: BossAttack = f.attack
	var gone: float = a.max_m + BossAttack.opt(_cfg, "leave_m", 1.0)
	if read.dist > gone and read.closing < 0.0:
		drop(f)
		return true
	if read.dist > reach(a) * BossAttack.opt(_cfg, "in_k", 0.8):
		vel = read.rel / read.dist * BossAttack.opt(_cfg, "step_mps", 0.0)
		f.body.pos += vel * SimClock.TICK_DT
		step_ticks += 1
	return false


## The tell of a tracked blow is running and its aim has not locked.
func tracks(f: BossFight) -> bool:
	if f.state != BossFight.State.WINDUP or f.locked or f.attack == null:
		return false
	return f.attack.id in _ids


## A led blow in `led` on its first tell tick, locked by the brain at the pick but with a later
## lock of its own: it tracks until that lock (BossFight turns its aim with BossTurn).
func unlock(f: BossFight) -> void:
	var a: BossAttack = f.attack
	if f.state != BossFight.State.WINDUP or f.t != 1 or not f.locked or a == null:
		return
	if a.id in _led and a.lock < a.windup:
		f.locked = false
		unlocked += 1


static func _names(cfg: Dictionary, key: String) -> Array[StringName]:
	var out: Array[StringName] = []
	var ids: Array = cfg.get(key, [])
	for id: Variant in ids:
		out.append(StringName(str(id)))
	return out


## He drops the tell: back to IDLE (his walk), the row ready again after cancel_cd_s.
func drop(f: BossFight) -> void:
	var cd: int = BossAttack.ticks(BossAttack.opt(_cfg, "cancel_cd_s", 0.5))
	f.ready_at[f.attack.id] = f.now() + cd
	f.state = BossFight.State.IDLE
	f.t = 0
	cancels += 1


## How far the blow reaches from his centre (m): a ring's radius, else its range.
static func reach(a: BossAttack) -> float:
	return a.radius_m if a.shape == BossAttack.Shape.CIRCLE else a.range_m


func telemetry() -> Dictionary:
	return {"cancels": cancels, "step_s": snappedf(step_ticks / 60.0, 0.1), "unlocked": unlocked}


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(cancels)
	out.put_32(step_ticks)
	out.put_32(unlocked)
