class_name KingRiderTells
extends RefCounted
## n39 bossart round 2 (render only, --boss-poses): the four gang riders tell the car's blow with
## their bodies. They stood still at the car's corners through every tell (KingRigs placed them
## and nothing else), and the swat, THEIR blow, was told by nobody. Per family (KingCarLean):
## - the swat: the two on the running boards wind an arm back through the tell and swing it on
##   the active frames (RigClips.strike on the row's own timing), leaning out at Rivet;
## - the leap: they crouch deep on the boards (two of them are about to jump);
## - the ram: all four duck and brace back, the pushers digging in behind the tail;
## - the shunt: hands up, riding the hops (they hold on to nothing: the car bucks);
## - the spin: the two on the boards hang OUT off the sides, arms up, the pushers step back off
##   the tail (it is about to whip round);
## - the cannon's wide volley: all four duck under the barrel (a single shot they stand through).
## One instance per KingRigs: it remembers each rider's last state to start a swing once.

## How low a duck is (the rig's scale), the leap's crouch, and how far a rider leans or steps (m).
const DUCK_K: float = 0.8
const CROUCH_K: float = 0.72
const LEAN_OUT_M: float = 0.9
const STEP_BACK_M: float = 1.0
const BRACE_BACK_M: float = 0.3

var _was: Dictionary[int, int] = {}


## Rider `i` (KingRigs.RIDERS) on `rig`, placed at `at` (px) this frame; `out` = the unit vector
## from the car's middle out through his side. Nothing with the flag off.
func pose(rig: CutRig, f: BossFight, i: int, at: Vector2, out: Vector2) -> void:
	if not BossPoseFlag.on():
		return
	var riding: bool = KingRigs.RIDING[i]
	var kind: StringName = KingCarLean.family(f)
	var k: float = KingCarLean.set_k(f) if kind != &"" else 0.0
	var thrown: float = maxf(BossHurt.recoil_k(f, null), BossHurt.counter_k(f))
	if thrown > 0.3:  # a turned blow: the gang flinches with the car, hands up
		kind = &"crush"
		k = thrown
	var nose: Vector2 = KingBeats.car_dir(f)
	var crouch: float = 1.0
	var move_m: Vector2 = Vector2.ZERO
	var hands: bool = false
	match kind:
		&"ram":
			crouch = lerpf(1.0, DUCK_K, k)
			move_m = -nose * BRACE_BACK_M * k
		&"crush":
			hands = k > 0.3
		&"sweep":
			hands = k > 0.3
			move_m = out * LEAN_OUT_M * k if riding else -nose * STEP_BACK_M * k
		&"toss":  # they duck under the volley; a single shot they stand through
			crouch = lerpf(1.0, DUCK_K, k) if f.attack.id == KingCarLean.VOLLEY else 1.0
		&"decree":
			move_m = _gang(rig, f, i, riding) * k
			crouch = lerpf(1.0, CROUCH_K, k) if riding and f.attack.id == &"gang_leap" else 1.0
	_was[i] = f.state if kind == &"decree" else -1
	rig.clips.fleeing = hands
	rig.scale = Vector2.ONE * CutRig.SC * rig.plan.size_k * crouch
	rig.position = at + BossView.ink_px(move_m) + KingCarLean.body_px(f)


## The gang's own blow: a rider on the boards starts his swing with the tell and leans out
## toward Rivet (the aim); returns his lean (m).
func _gang(rig: CutRig, f: BossFight, i: int, riding: bool) -> Vector2:
	if not riding:
		return Vector2.ZERO
	var a: BossAttack = f.attack
	if f.state == BossFight.State.WINDUP and _was.get(i, -1) != BossFight.State.WINDUP:
		var dt: float = SimClock.TICK_DT
		if a.id != &"gang_leap":
			rig.clips.strike(rig, a.windup * dt, a.active * dt, a.recovery * dt, i % 2)
	rig.face_to = f.aim.angle()
	return f.aim * LEAN_OUT_M * 0.6
