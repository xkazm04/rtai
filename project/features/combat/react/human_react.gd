class_name HumanReact
extends RefCounted
## One cutout rig's running reaction or death (README.md here). The rig calls pre() after its
## springs and post() after its pose each step (CutRig.react); a family (ReactPose, DeathPose)
## writes the clip envelopes in pre and the drawn offsets below in post. A death holds its last
## frame as the corpse. Render-side only: no RNG (the jitter phase comes from the actor id),
## never sim state, never hashed.

## Part px per metre (CutRig.SC 0.1 at 32 world px per metre).
const PX_M: float = 320.0
const CHAR: Color = Color(0.34, 0.31, 0.3)

var kind: StringName = &""
var t: float = 0.0
var length: float = 0.3
var travel: float = 0.0
## The hit snap (part px): thrown this far along `dir` on the hit frame, eased back (ReactPose).
var snap_px: float = 0.0
## Light-gun flinches hand their drawn displacement to the moving rig along the original shot.
var hit_position: Vector2
var shot_dir: Vector2
var hold_s: float = 0.0
var lean_k: float = 1.0
## The hit direction in rig space (+x = the way the body faced when hit), unit length.
var dir: Vector2 = Vector2.LEFT
var side: float = 1.0
var phase: float = 0.0
var dying: bool = false
## How far the whole rig is carried along the hit this step (part px, rig space). It moves the
## rig node, so the world-planted feet follow; the host must set the rig's position every tick
## (RigInput does), else the carry accumulates.
var slide: Vector2 = Vector2.ZERO
## Scales the carry: 1 where the sim does not move the body (the board), lower where the host's
## knockback already slides it (HitLink), so the two do not add up.
var carry: float = 1.0
## n11: what the last pose step added to the rig's position (world px): CharacterRigs puts it back
## on a tick that does not pose this rig, so a corpse does not hop back to its sim point.
var last_carry: Vector2 = Vector2.ZERO
## n45: where the body already lay off its sim point when it died (world px): it dies there.
var lain: Vector2 = Vector2.ZERO
## What post() draws: body offset (part px), body turn, body scale, head turn/offset/scale.
var off: Vector2 = Vector2.ZERO
var rot: float = 0.0
## The whole rig (legs too) turned this far (rad) after the pose: a rigid corpse lands off-axis.
var turn: float = 0.0
var scl: Vector2 = Vector2.ONE
var head_rot: float = 0.0
var head_off: Vector2 = Vector2.ZERO
var head_s: float = 1.0
var tint: float = 0.0
## Wounded (0 = whole, 1 = badly hurt): between families the body limps on the gait phase.
var limp: float = 0.0
## n17: the drawn class of the wounding blow (StreetHitClass: jab, heavy, shock; &"" = none).
var blow: StringName = &""


## The rig's reaction slot (made on first use).
static func on(rig: CutRig) -> HumanReact:
	if rig.react == null:
		rig.react = HumanReact.new()
		rig.react.phase = float(rig.actor_id % 97) * 0.61
	return rig.react


## Starts family `p_kind` on `rig`, hit along `world_dir` (the way the blow travels).
func play(rig: CutRig, p_kind: StringName, world_dir: Vector2, table: ReactTable) -> void:
	if dying:
		return
	kind = p_kind
	blow = &""
	dying = p_kind.begins_with("death_")
	t = 0.0
	lain = Vector2.ZERO
	length = maxf(table.length(p_kind), 0.05)
	travel = table.travel(p_kind) * PX_M
	snap_px = table.snap(p_kind) * PX_M
	hit_position = rig.position
	shot_dir = (
		world_dir.normalized() if world_dir != Vector2.ZERO else Vector2.LEFT.rotated(rig.facing)
	)
	dir = shot_dir.rotated(-rig.facing)
	hold_s = 0.0
	lean_k = 1.0
	side = 1.0 if dir.y >= 0.0 else -1.0


func active() -> bool:
	return kind != &""


## 0..1 through the family (a death stays at 1).
func progress() -> float:
	return clampf(t / length, 0.0, 1.0)


## Jumps to the family's last frame (a corpse redrawn on a fresh rig).
func settle() -> void:
	t = length


func clear() -> void:
	kind = &""
	blow = &""
	dying = false
	t = 0.0
	last_carry = Vector2.ZERO
	lain = Vector2.ZERO
	_rest()


func pre(rig: CutRig, dt: float) -> void:
	if kind == &"":
		_limp(rig)
		return
	t += dt
	if not dying and t >= length:
		clear()
		rig.modulate = Color.WHITE
		return
	_rest()
	if dying:
		DeathPose.pre(self, rig)
	else:
		ReactPose.pre(self, rig)
	last_carry = (
		rig.transform.basis_xform(slide * carry) / StreetWalkerFall.sink_of(rig)
		if slide != Vector2.ZERO
		else Vector2.ZERO
	)
	last_carry += lain
	rig.position += last_carry


func post(rig: CutRig) -> void:
	if kind == &"" and limp <= 0.0:
		return
	# A whole-figure wound already has its scale, lean and shove about the boot.
	# The socket below animates the separate head and would apply that motion a second time.
	var card: Sprite2D = rig.head_card
	var bracing: bool = kind == &"shield" and StreetWalkerCards.hides_parts(rig)
	var keep_pose: bool = (
		bracing
		or StreetCower.keeps(rig, kind)
		or (kind == &"flinch" and hold_s > 0.0 and StreetWalkerCards.hides_parts(rig))
		or (
			kind in [&"flinch", &"stagger"]
			and card != null
			and StreetWalkerHit.is_grid(str(card.get_meta(StreetWalkerCards.ON, "")))
		)
	)
	var placed: Transform2D = card.global_transform if keep_pose else Transform2D.IDENTITY
	if bracing:
		placed = StreetWalkerHit.shield_pose(rig, placed.get_scale())
	elif kind == &"flinch" and hold_s > 0.0 and card != null:
		placed = GunKnock.place_card(rig, placed)
	elif StreetCower.KINDS.has(kind) and keep_pose:
		placed = StreetCower.ducked(self, rig, placed)
	var b: Transform2D = Transform2D(rot, scl, 0.0, off)
	rig.body.transform = b * rig.body.transform
	var h: Transform2D = (
		rig.head.transform * Transform2D(head_rot, Vector2(head_s, head_s), 0.0, Vector2.ZERO)
	)
	h.origin += head_off
	rig.head.transform = h
	rig.modulate = Color.WHITE.lerp(CHAR, tint)
	rig.rotation += turn
	if keep_pose:
		card.global_transform = placed


func _rest() -> void:
	slide = Vector2.ZERO
	off = Vector2.ZERO
	rot = 0.0
	turn = 0.0
	scl = Vector2.ONE
	head_rot = 0.0
	head_off = Vector2.ZERO
	head_s = 1.0
	tint = 0.0


## A hurt body between families: hunched, and on the bad leg's step (once a stride) it drops,
## tips toward that side and the head bobs; standing, only the hunch. Sized to read at 32 px/m
## (part px: the step drops the body 6 world px, about the flinch's head snap).
func _limp(rig: CutRig) -> void:
	_rest()
	if limp <= 0.0:
		return
	var step: float = maxf(0.0, sin(rig.phase * TAU)) if rig.vel_in.length_squared() > 1.0 else 0.0
	var a: float = clampf(limp, 0.0, 1.0)
	scl = Vector2.ONE * (1.0 - 0.06 * a - 0.14 * a * step)
	rot = 0.1 * a + 0.34 * a * step
	off = Vector2(-24.0 * a, 60.0 * a * step)
	head_off = Vector2(30.0 * a, 48.0 * a * step)
	head_rot = 0.4 * a * step
