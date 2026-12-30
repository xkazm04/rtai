class_name GangPuppet
extends RefCounted
## n45 (`--guard-poses-n45`, render only): lays one of GangPoses' poses on a guard's cut-out after
## the rig's own step. Everything is said on the screen and turned into the rig's space here: the
## camera squashes the ground's y (ViewMode.ground_k), so a turn on the screen is a turn between
## two squashes. The rig's own step sets all of this anew each tick, but what before() resets.

## A full crouch takes this share of his legs' height and spreads them by this much.
const CROUCH: float = 0.36
const SPREAD: float = 0.22
## Over his own head card (z 12).
const FIST_Z: int = 15
const SCALE: StringName = &"gang_scale"
const ENDON: StringName = &"gang_endon"


## A ground direction as the camera shows it.
static func on_screen(dir: Vector2) -> Vector2:
	return Vector2(dir.x, dir.y * ViewMode.shared().ground_k()).normalized()


## Where the shoulder of the fist (his left, the one with a hand) lies on the screen.
static func fist_side(facing: Vector2) -> Vector2:
	return on_screen(Vector2(facing.y, -facing.x))


## A turn by `a` on the screen, for points of the squashed ground.
static func turn(a: float) -> Transform2D:
	var k: float = ViewMode.shared().ground_k()
	return Transform2D(Vector2(cos(a), sin(a) / k), Vector2(-sin(a) * k, cos(a)), Vector2.ZERO)


## The size and the arms the rig was built with, before anybody bends it.
static func remember(rig: CutRig) -> void:
	if not rig.has_meta(SCALE):
		rig.set_meta(SCALE, rig.scale.x)
		rig.set_meta(ENDON, rig.plan.endon_below)


## `row` = the drawn legs' row (KingLegsCard), -1 = its own choice.
func before(rig: CutRig, pose: PackedFloat32Array, row: int) -> void:
	remember(rig)
	var size: float = rig.get_meta(SCALE)
	var endon: float = rig.get_meta(ENDON)
	rig.plan.endon_below = endon if pose[GangPoses.SHARE] < 0.1 else 0.0
	rig.set_meta(KingLegsCard.META_FORCE, row)
	rig.transform = Transform2D(rig.facing, Vector2.ONE * size, 0.0, rig.position)
	rig.torso.scale = Vector2.ONE  # the rig's step sets its turn and its place only
	rig.torso.skew = 0.0


## `over` = the fist is drawn over his own head: it strikes, and its shoulder is the near one.
func lay(rig: CutRig, pose: PackedFloat32Array, over: bool) -> void:
	if pose[GangPoses.SHARE] < 0.02:
		return
	_trunk(rig, pose)
	var fist: Vector2 = Vector2(pose[GangPoses.FIST_X], pose[GangPoses.FIST_Y])
	var off: Vector2 = Vector2(pose[GangPoses.OFF_X], pose[GangPoses.OFF_Y])
	_arm(rig, BodyPlan.L, fist, pose[GangPoses.SHARE])
	_arm(rig, BodyPlan.R, off, pose[GangPoses.SHARE])
	if over:
		rig.sides[BodyPlan.L].upper.z_index = FIST_Z
		rig.sides[BodyPlan.L].fore.z_index = FIST_Z + 1


## The guard's head strip is drawn looking LEFT where RigHeadCard takes every strip to look right
## (his legs do): as shipped he looks away from whoever he walks at.
static func look(rig: CutRig) -> void:
	if rig.head_card != null:
		rig.head_card.flip_h = not rig.head_card.flip_h


## The trunk sinks with the knees, leans over the hips and shifts along the way he looks; the
## head's card goes with it, the drawn legs stay on their ground, bent and spread.
static func _trunk(rig: CutRig, pose: PackedFloat32Array) -> void:
	var card: Sprite2D = rig.head_card
	if card == null:
		return
	var legs: Sprite2D = card.get_parent().get_node_or_null(NodePath(KingLegsCard.NAME)) as Sprite2D
	if legs == null:
		return
	var share: float = pose[GangPoses.SHARE]
	var low: float = pose[GangPoses.LOW] * share
	var size: Vector2 = card.global_scale.abs()  # read before the trunk leans
	var high: float = legs.get_rect().size.y * KingLegsCard.SOLE_Y * size.y
	var hip: Vector2 = rig.global_position - Vector2(0.0, high)
	var push: Vector2 = rig.fwd() * pose[GangPoses.PUSH] * share * BossView.INK_PX_PER_M
	push = push * absf(rig.global_scale.x / rig.scale.x) + Vector2(0.0, high * CROUCH * low)
	var lean: Transform2D = turn(pose[GangPoses.LEAN] * share)
	var about: Transform2D = Transform2D(0.0, hip + push) * lean * Transform2D(0.0, -hip)
	rig.torso.global_transform = about * rig.torso.global_transform
	_stand(card, card.global_position, size, (pose[GangPoses.LEAN] + pose[GangPoses.NOD]) * share)
	_stand(legs, rig.global_position, size * Vector2(1.0 + SPREAD * low, 1.0 - CROUCH * low), 0.0)


## A card upright at `at`, `size` big, turned by `a` on the screen.
static func _stand(card: Sprite2D, at: Vector2, size: Vector2, a: float) -> void:
	var upright: Transform2D = Transform2D(0.0, size, 0.0, Vector2.ZERO)
	card.global_transform = Transform2D(0.0, at) * turn(a) * upright


## One arm to `hand` (screen, arm lengths from the shoulder), `share` of the way from where the
## rig's own step put it.
static func _arm(rig: CutRig, s: int, hand: Vector2, share: float) -> void:
	var p: BodyPlan = rig.plan
	var side: RigLimbs = rig.sides[s]
	var k: float = ViewMode.shared().ground_k()
	var size: float = absf(rig.global_scale.x)
	var into: Transform2D = rig.torso.global_transform.affine_inverse()
	var from: Vector2 = rig.torso.global_transform * side.j_shoulder
	var l1: float = p.upper_len * size
	var l2: float = p.fore_len[s] * size
	var to: Vector2 = hand.limit_length(1.3) * (l1 + l2)
	var bend: Vector2 = _elbow(to, l1, l2, signf(side.j_shoulder.y) * signf(rig.fwd().x + 0.01))
	var elbow: Vector2 = into * (from + Vector2(bend.x, bend.y / k))
	var wrist: Vector2 = into * (from + Vector2(to.x, to.y / k))
	side.j_elbow = side.j_elbow.lerp(elbow, share)
	side.j_hand = side.j_hand.lerp(wrist, share)
	RigGait.place(side.upper, side.j_shoulder, side.j_elbow, p.upper_draw)
	RigGait.place(side.fore, side.j_elbow, side.j_hand, p.fore_draw[s])
	side.upper.scale.y = p.arm_w
	side.fore.scale.y = p.arm_w
	if side.hand != null:
		side.hand.scale = Vector2(1.0 / maxf(side.fore.scale.x, 0.01), 1.0 / p.arm_w) * p.hand_k


## The elbow of a two-bone arm that ends at `to`, bent to the side `way` says; a hand beyond his
## reach straightens (and stretches) it.
static func _elbow(to: Vector2, l1: float, l2: float, way: float) -> Vector2:
	var d: float = maxf(to.length(), 1.0)
	if d >= l1 + l2:
		return to * l1 / (l1 + l2)
	var a: float = (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var h: float = sqrt(maxf(l1 * l1 - a * a, 0.0))
	return to / d * a + to.orthogonal() / d * h * way


## Over by `a` on the screen about the ground he stands on.
static func topple(rig: CutRig, a: float) -> void:
	var stood: Transform2D = Transform2D(rig.rotation, rig.scale, 0.0, Vector2.ZERO)
	rig.transform = Transform2D(0.0, rig.position) * turn(a) * stood
