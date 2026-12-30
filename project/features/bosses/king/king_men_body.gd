class_name KingMenBody
extends RefCounted
## n45 (`--kings-men-n45`, render only): what the bodies of King's men do between the car and the
## street, laid on the cut-out by GangPuppet. The ground point of the rig stays on the ground, the
## figure is lifted off it, so his shadow stays below him.

const HOP_M: float = 1.9
const LAND: int = 16
## The knees give this many ticks, then he comes up.
const DEEP: int = 5
## A thrown man flies this long, this far and this high; then he lies like any beaten guard.
const FLY: int = 18
const FLY_M: float = 2.2
const FLY_UP_M: float = 0.9
const BUCKLE_ROW: int = 4
const STRIDE_ROW: int = 1

var _puppet: GangPuppet = GangPuppet.new()


## Before the rig's own step: what the last pose left on him; `row` = his legs, -1 = as he walks.
func before(rig: CutRig, row: int = -1) -> void:
	_puppet.before(rig, _pose(Vector2.ZERO, Vector2.ZERO, Vector3.ZERO), row)


## On the car: his head card is drawn looking left (GangPuppet.look). Who pushes keeps his legs on
## the car's way, forwards or backwards, while he looks at Rivet.
func stand(rig: CutRig, rides: bool, nose: Vector2, steps: int) -> void:
	if steps <= 0:
		return
	_grounded(rig)
	GangPuppet.look(rig)
	var legs: Sprite2D = legs_of(rig)
	if rides or legs == null or legs.frame < KingLegsCard.COLS:
		return
	var way: Vector2 = nose if nose.dot(Vector2.from_angle(rig.face_to)) >= 0.0 else -nose
	var side: Vector2i = RigHeadCard.frame_of(way.angle())
	legs.frame = (legs.frame / KingLegsCard.COLS) * KingLegsCard.COLS + side.x
	legs.flip_h = side.y == 1


static func legs_of(rig: CutRig) -> Sprite2D:
	if rig.head_card == null:
		return null
	var beside: Node = rig.head_card.get_parent()
	return beside.get_node_or_null(NodePath(KingLegsCard.NAME)) as Sprite2D


## `u` = his way through the air (0 = he still coils on the board, by `coil`), `right` = the side of
## the screen he goes to.
func jump(rig: CutRig, u: float, coil: float, right: float) -> void:
	var x: float = clampf(right / BossView.INK_PX_PER_M, -1.0, 1.0)
	if u <= 0.0:  # deep in the knees, both arms swung back
		var back: Vector2 = Vector2(-x * 0.4, 0.45)
		_lay(
			rig, back + Vector2(0.45, 0.0), back - Vector2(0.45, 0.0), Vector3(coil, x * 0.3, coil)
		)
		return
	var up: float = sin(PI * u)
	var wide: float = lerpf(0.55, 0.8, up)
	var high: float = lerpf(-0.75, -0.35, u)
	_lay(
		rig,
		Vector2(wide, high),
		Vector2(-wide, high),
		Vector3(0.55 * up, x * lerpf(0.35, -0.1, u), 1.0)
	)
	_lift(rig, HOP_M * 4.0 * u * (1.0 - u))


## The street takes his weight: he goes deep, one fist down, and comes up.
func land(rig: CutRig, age: int) -> void:
	_grounded(rig)
	var k: float = 1.0 - smoothstep(float(DEEP), float(LAND), float(age))
	if k > 0.0:
		_lay(rig, Vector2(0.35, 0.95), Vector2(-0.8, 0.1), Vector3(1.25 * k, 0.0, k))


func fall(rig: CutRig, since: int, from: Vector2, out: Vector2) -> void:
	var u: float = clampf(float(since) / FLY, 0.0, 1.0)
	before(rig, BUCKLE_ROW)
	rig.position = from + BossView.ink_px(out * FLY_M * u)
	rig.vel_in = Vector2.ZERO
	rig.drive(SimClock.TICK_DT)
	rig.dead = u >= 1.0  # after the step: his clips set it anew
	KingArt.dress(rig)
	GangPuppet.look(rig)
	var right: Vector2 = Vector2(0.7, -0.4).lerp(Vector2(0.05, 0.92), u)  # flung up, then beside him
	var left: Vector2 = Vector2(-0.7, -0.4).lerp(Vector2(-0.08, 0.88), u)
	_lay(rig, right, left, Vector3(0.2, 0.0, 1.0))
	_lift(rig, FLY_UP_M * 4.0 * u * (1.0 - u))
	var side: float = 1.0 if GangPuppet.on_screen(out).x >= 0.0 else -1.0
	GangPuppet.topple(rig, side * PI * 0.5 * smoothstep(0.1, 1.0, u))
	GangFade.sink(rig, since - FLY)


## The pose with one hand at `a` and the other at `b` (screen, arm lengths from the shoulder); how
## he stands is `set_to`: how low, how far over, and the share of the way to all this.
func _lay(rig: CutRig, a: Vector2, b: Vector2, set_to: Vector3) -> void:
	var near: Vector2 = GangPuppet.fist_side(Vector2.from_angle(rig.facing))
	var swap: bool = (near.x >= 0.0) != (a.x >= b.x)
	_puppet.lay(rig, _pose(b if swap else a, a if swap else b, set_to), false)


static func _pose(fist: Vector2, off: Vector2, set_to: Vector3) -> PackedFloat32Array:
	var lean: float = set_to.y
	return PackedFloat32Array(
		[fist.x, fist.y, off.x, off.y, set_to.x, lean, 0.0, lean * 0.3, set_to.z]
	)


## The figure `h_m` over its ground point; the shadow shrinks with it (RigCastShadows).
func _lift(rig: CutRig, h_m: float) -> void:
	var up: Vector2 = ViewMode.shared().lift_at(rig.global_position, h_m)
	var host: Node2D = rig.get_parent() as Node2D
	up = host.global_transform.basis_xform(up) if host != null else up
	rig.torso.global_position += up
	rig.set_meta(RigCastShadows.CAST_HIP, RigTilt.hip_h(rig) * absf(rig.global_scale.x))
	rig.set_meta(RigCastShadows.CAST_LIFT, up.length())


static func _grounded(rig: CutRig) -> void:
	if rig.has_meta(RigCastShadows.CAST_LIFT):
		rig.remove_meta(RigCastShadows.CAST_LIFT)
		rig.remove_meta(RigCastShadows.CAST_HIP)
