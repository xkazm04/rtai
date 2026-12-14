class_name TorqueRigPose
extends RefCounted
## Straight down only. Move the existing arm joints around the shoulder
## in fractions of arm length (forward, outward). The cast solves the
## elbow. Reading the fight directly lets a pull stop on the very next tick.

const GUARD: Vector2 = Vector2(0.55, -0.21)
const STRAIGHT: Vector2 = Vector2(0.96, -0.22)
const TUCK: Vector2 = Vector2(0.17, -0.34)
const BACK: Vector2 = Vector2(-0.58, 0.41)
const OPEN: Vector2 = Vector2(0.04, 0.93)


static func pose(rig: CutRig, f: BossFight) -> void:
	if f.brain == null or rig.tilt_up != Vector2.ZERO:
		return
	var m: TorqueMoves = f.moves as TorqueMoves
	var waiting: bool = m.phrase != null and m.phrase.hold > 0
	if f.state == BossFight.State.IDLE and (waiting or m.reeling()):
		for s: int in 2:
			_arm(rig, s, TUCK if waiting else Vector2(0.21, 0.5))
		return
	if f.state not in [BossFight.State.WINDUP, BossFight.State.ACTIVE, BossFight.State.RECOVER]:
		return
	rig.rotation = TorqueCard.drawn_facing(f).angle()
	if f.attack.id == TorqueMoves.SPIN and f.state == BossFight.State.WINDUP:
		var twist: TorquePose = TorquePose.new()
		twist.read(f)
		rig.rotation += twist.turn
	for s: int in 2:
		_arm(rig, s, hand(f, s))


static func _arm(rig: CutRig, s: int, point: Vector2) -> void:
	var p: BodyPlan = rig.plan
	var length: float = p.upper_len + p.fore_len[s]
	var old: Vector3 = p.hand_ready[s]
	var offset: Vector3 = Vector3(point.x, point.y * p.side_sign(s), -0.08)
	p.hand_ready[s] = p.shoulder[s] + offset * length
	RigArm.solve(rig, s, 0.0, 0.0)
	p.hand_ready[s] = old


static func tip(rig: CutRig, fx: Node2D, id: StringName) -> Vector2:
	var s: int = BodyPlan.R if id == &"cross" else BodyPlan.L
	return fx.to_local(rig.torso.to_global(rig.sides[s].j_hand))


static func hand(f: BossFight, s: int) -> Vector2:
	var a: BossAttack = f.attack
	var extended: Vector2 = _strike(a.id, s)
	if f.state == BossFight.State.ACTIVE:
		return extended
	if f.state == BossFight.State.RECOVER:
		var t: float = float(f.t) / float(maxi(1, a.recovery))
		var low: Vector2 = extended.lerp(Vector2(0.2, 0.49), smoothstep(0.0, 0.35, t))
		return low.lerp(GUARD, smoothstep(0.55, 1.0, t))
	var load_k: float = smoothstep(0.0, float(TorquePose.SET_TICKS), float(f.t))
	var back: Vector2 = GUARD.lerp(_load(a.id, s), load_k)
	if f.locked and a.damage > 0.0:
		var age: float = float(a.lock - f.tell_left())
		back.x -= 0.1 * (1.0 - smoothstep(0.0, 5.0, age))
	var release: float = 1.0 - smoothstep(0.0, 7.0, float(f.tell_left()))
	return back.lerp(extended, release)


static func _load(id: StringName, s: int) -> Vector2:
	match id:
		&"jab":
			return TUCK if s == BodyPlan.L else GUARD
		&"cross":
			return BACK if s == BodyPlan.R else GUARD
		&"hook":
			return OPEN if s == BodyPlan.L else TUCK
		&"rivet_punch":
			return BACK
		TorqueShove.ID:  # n40 duel: both forearms pull in to the chest
			return TUCK
		&"lunge":
			return STRAIGHT if s == BodyPlan.L else BACK
		TorqueMoves.BURST:
			return STRAIGHT
		TorqueMoves.SPIN:
			return OPEN
		TorqueMoves.WALL_KICK:
			return Vector2(0.58, 0.72)
	return Vector2(0.18, 0.26)  # feint, the guard drops


static func _strike(id: StringName, s: int) -> Vector2:
	if id == &"feint":
		return GUARD
	if id == TorqueMoves.SPIN:
		return OPEN
	if id == TorqueMoves.WALL_KICK:
		return TUCK
	if id in [TorqueMoves.BURST, &"rivet_punch", TorqueShove.ID]:
		return STRAIGHT
	var lead: int = BodyPlan.R if id == &"cross" else BodyPlan.L
	return STRAIGHT if s == lead else GUARD
