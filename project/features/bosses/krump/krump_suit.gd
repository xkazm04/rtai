class_name KrumpSuit
extends RefCounted
## The command suit's own body under --boss-brain (n38, krump.json `stride`): its weighted,
## cutting-off walk (KrumpStride), what it does through a tell before the lock (KrumpWindup) and
## the reel that perfect defence knocks it into (KrumpReel), the medal that turns a blade at its
## front (KrumpMedal).
## KrumpMoves owns one and asks it each tick; off without the row or once he has ejected.
## Sim state: hashed through KrumpMoves.write_state.

var stride: KrumpStride = KrumpStride.new()
var windup: KrumpWindup = KrumpWindup.new()
var reel: KrumpReel = KrumpReel.new()
var medal: KrumpMedal = KrumpMedal.new()
var slam: KrumpSlam = KrumpSlam.new()
var breath_ticks: int = 0


func setup(cfg: Dictionary) -> void:
	stride.setup(cfg)
	windup.setup(BossAttack.opt_object(cfg, "windup"))
	reel.setup(BossAttack.opt_object(cfg, "reel"))
	medal.setup(BossAttack.opt_object(cfg, "medal"))
	slam.setup(BossAttack.opt_object(cfg, "slam"))


## Every tick, before the fight's own step (KrumpMoves.tick): the tell's step-in or drop. Outside
## his walk the suit's momentum is the step-in's, or spent (he planted for a blow).
func tick(f: BossFight, ejected: bool) -> void:
	if f.brain == null or ejected or not stride.on():
		return
	@warning_ignore("return_value_discarded")
	windup.step(f, f.brain.seen)
	slam.step(f, f.brain.seen)
	if f.state != BossFight.State.IDLE:
		stride.vel = windup.vel


## His IDLE walk; false = not the suit's to walk (the shared mover runs).
func walk(f: BossFight, brain: BossBrain, ejected: bool) -> bool:
	if ejected or not stride.on():
		return false
	stride.step(f, brain)
	return true


## A breath (KrumpTempo): the suit eases back and round with its weight; the general steps.
func back(f: BossFight, brain: BossBrain, tempo: KrumpTempo, ejected: bool) -> void:
	if ejected or not stride.on():
		tempo.step_back(f, brain)
		return
	var mps: float = BossAttack.opt(f.spec.brain, "move_mps", f.spec.move_mps)
	var room: Vector2 = stride.room * stride.num("room_k", 0.0) * mps
	stride.drive(f, tempo.back_vel(f, brain) + room)
	breath_ticks += 1


func telemetry() -> Dictionary:
	var out: Dictionary = stride.telemetry()
	out["breath_s"] = snappedf(breath_ticks / 60.0, 0.1)
	out.merge(windup.telemetry())
	out.merge(reel.telemetry())
	out.merge(medal.telemetry())
	out.merge(slam.telemetry())
	return out


func write_state(out: StreamPeerBuffer) -> void:
	if not stride.on():
		return
	stride.write_state(out)
	windup.write_state(out)
	reel.write_state(out)
	medal.write_state(out)
	slam.write_state(out)
