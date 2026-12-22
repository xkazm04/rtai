class_name KingPoseCard
extends RefCounted
## n38 gap 1 (render only): the King's body tells his blows. His bust card was one drawing per
## facing; with the floor zones off nothing on him said a blow was coming. The attack poses
## (art/p55/king_bust_poses.png, generated: gtai-art/king-n38, provenance 2026-12.jsonl) are the
## same five facings x three poses: the wind-up (a deep squat, the collar hunched, both piston
## elbows cocked back), the strike (lunging along his facing, the pistons driven forward, the cape
## streaming) and the recovery (slumped, the crown knocked askew, steam off the shoulders). Through
## a blow of his on foot a pose card stands in for the bust card: the bust card's facing column and
## flip (so the sweep's spin turns it too), its scale x POSE_K, the cell's hem on the card's hem. A
## broken stance and the defeat's reel show the recovery. No sheet for the live pitch: the bust card
## as before. On the throne (n38, c5) the car's tells and blows show on him too (wind-up, strike).

enum Pose { NONE = -1, WINDUP, STRIKE, RECOVER, REEL }

const DIR: String = "res://features/bosses/king/art/p%d/king_bust_poses.png"
## n38 c10: the reel (dazed, thrown sideways) for his stagger and a broken stance: one row, the
## same cells; no sheet for the pitch: the recovery stands in.
const REEL_DIR: String = "res://features/bosses/king/art/p%d/king_bust_reel.png"
const NAME: StringName = &"pose_card"
## The bust card's own scale while a pose hides it (RigHeadCard places it afresh each step).
const META: StringName = &"pose_card_scale"
const COLS: int = 5
const ROWS: int = 3
## The hem's bottom centre in a pose cell (px; the art round's anchor).
const ANCHOR: Vector2 = Vector2(136.0, 300.0)
## The poses' scale over the bust card's (their crown is drawn 0.9 of the card's; their body is
## wider, so 1.0 keeps him from puffing up when a blow starts).
const POSE_K: float = 1.0
## The reel row was cut 4 % smaller (crown 87.1 px against the pose rows' 91.1): drawn up to match.
const REEL_K: float = 91.1 / 87.1
## The strike holds this many ticks into the recovery (the follow-through), then he sags.
const FOLLOW_TICKS: int = 8
## n39 r2: his card's shear under BossRecoilPose (he is half Krump's height: 1 hardly shows).
const RECOIL_GAIN: float = 1.5

static var _tex: Dictionary[String, Texture2D] = {}


## The pose the fight shows now (NONE: the bust card).
static func pose_of(f: BossFight, riding: bool) -> Pose:
	if f == null:
		return Pose.NONE
	if riding:  # n38: on the throne he hunches into the car's tell and throws it, then sits back
		return _riding(f)
	if f.state == BossFight.State.DEFEATED:
		return Pose.RECOVER
	var km: KingMoves = f.moves as KingMoves
	if f.state == BossFight.State.DOWN or km != null and km.wits.stagger.reeling():
		return Pose.REEL  # n38: a parry staggered him, or his stance broke
	if BossHurt.parried(f, null) or BossHurt.counter_age(f) >= 0:
		return Pose.REEL  # n39 r2: a turned blow shows 0.6 s on him as on the other four
	if BossHurt.guarding(f):
		return Pose.WINDUP  # n39 r2: a hit glanced off his brace (the guard row, else the coil)
	var a: BossAttack = f.attack
	if a == null or a.shape == BossAttack.Shape.NONE:
		return Pose.NONE
	match f.state:
		BossFight.State.WINDUP:
			return Pose.WINDUP
		BossFight.State.ACTIVE:
			return Pose.STRIKE
		BossFight.State.RECOVER:
			return Pose.STRIKE if f.t <= FOLLOW_TICKS else Pose.RECOVER
	return Pose.NONE


static func _riding(f: BossFight) -> Pose:
	if BossHurt.parried(f, null) or BossHurt.counter_age(f) >= 0:
		return Pose.REEL  # n39 r2: a turned swat or the counter shows on him on the throne too
	var shaped: bool = f.attack != null and f.attack.shape != BossAttack.Shape.NONE
	# n39 r2: a call with no shape (the gang's leap) has his gesture too; round 1 gave it a row
	# and this line never let the pose card show it.
	shaped = shaped or KingBlowPoses.row_of(f, true) >= 0
	if not shaped or not KingFooting.armed(f):
		return Pose.NONE
	if f.state == BossFight.State.WINDUP:
		return Pose.WINDUP
	return Pose.STRIKE if f.state == BossFight.State.ACTIVE else Pose.NONE


static func sheet(pitch: int, dir: String = DIR) -> Texture2D:
	var path: String = dir % pitch
	if not _tex.has(path):
		_tex[path] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _tex[path]


## The n38 pose of the fight's beat, or under --boss-poses the blow's own row (n39).
static func show(rig: CutRig, f: BossFight, riding: bool = false) -> void:
	var row: int = KingBlowPoses.row_of(f, riding)
	step(rig, pose_of(f, riding), row, KingBlowPoses.grow_of(row, riding))
	_recoil(rig, f, riding)


## n39 r2: the shown pose card is thrown back off Rivet's guard and folded by the counter-strike
## (BossRecoilPose): sheared over its hem, which stays on the legs, and slid with the blow.
static func _recoil(rig: CutRig, f: BossFight, riding: bool) -> void:
	var card: Sprite2D = rig.head_card
	if card == null:
		return
	var spr: Sprite2D = card.get_parent().get_node_or_null(NodePath(NAME)) as Sprite2D
	if spr == null:
		return
	spr.skew = 0.0
	if not spr.visible or not BossRecoilPose.on(f, null):
		return
	var bend: Transform2D = BossThrow.bend(f, null, RECOIL_GAIN)
	var card_scale: Vector2 = card.get_meta(META, card.scale)
	var hem: float = (card.texture.get_height() + card.offset.y) * card_scale.y
	spr.skew = atan2(-bend.y.x, bend.y.y)
	if WeightFlag.on():  # n43: he tips over his heels as one stiff body
		spr.rotation += spr.skew
		spr.skew = 0.0
	spr.scale *= Vector2(bend.x.x, bend.y.length())
	var held: Vector2 = Vector2(-bend.y.x, 1.0 - bend.y.y) * hem  # the hem stays where it was
	var slide: Vector2 = BossView.ink_px(BossRecoilPose.shove_m(f, null))
	slide = Vector2.ZERO if riding or WeightFlag.on() else slide  # n43: his feet go with him
	var from: Node2D = rig.get_parent() as Node2D
	var into: Node2D = spr.get_parent() as Node2D
	if from != null and into != null:
		slide = from.global_transform.basis_xform(slide)
		slide = into.global_transform.affine_inverse().basis_xform(slide)
	spr.position += held + slide


## After the bust card is placed, dressed and posed (KingFooting.drive): the pose card over it.
## `blow` (n39, --boss-poses): the blow's own row of KingBlowPoses' sheet, or -1; `grow`: that
## row's scale over the n38 poses' (KingBlowPoses.grow_of).
static func step(rig: CutRig, pose: Pose, blow: int = -1, grow: float = 1.0) -> void:
	var card: Sprite2D = rig.head_card
	if card == null:
		return
	var spr: Sprite2D = card.get_parent().get_node_or_null(NodePath(NAME)) as Sprite2D
	var pitch: int = roundi(ViewMode.shared().art_pitch())
	var own: Texture2D = KingBlowPoses.sheet(pitch, blow) if blow >= 0 else null
	var reel: Texture2D = sheet(pitch, REEL_DIR) if pose == Pose.REEL and own == null else null
	pose = Pose.RECOVER if pose == Pose.REEL and reel == null else pose
	var tex: Texture2D = own if own != null else (reel if reel != null else sheet(pitch))
	var shown: bool = tex != null and pose != Pose.NONE and card.visible
	var scale: Vector2 = (
		card.scale if card.scale != Vector2.ZERO else card.get_meta(META, card.scale)
	)
	if not shown:
		card.scale = scale  # the bust card again (a frame with no placing step keeps the zero)
		if spr != null:
			spr.visible = false
		return
	card.set_meta(META, scale)
	if spr == null:
		spr = _make(card)
	spr.texture = tex
	var k: float = POSE_K * (REEL_K if reel != null else 1.0)
	if own != null:
		spr.vframes = KingBlowPoses.lines_of(blow)
		spr.frame = KingBlowPoses.line_of(blow) * COLS + card.frame % COLS
		_place(spr, card, scale, k * grow, KingBlowPoses.ANCHOR)
	else:
		spr.vframes = 1 if reel != null else ROWS
		spr.frame = (0 if reel != null else int(pose)) * COLS + card.frame % COLS
		_place(spr, card, scale, k, ANCHOR)
	card.scale = Vector2.ZERO  # hidden: its print ignores alpha, and others read its `visible`


## The pose cell's hem (`anchor`, px in its cell) on the bust card's hem, drawn at the card's
## `scale` x `k`.
static func _place(
	spr: Sprite2D, card: Sprite2D, scale: Vector2, k: float, anchor: Vector2
) -> void:
	var hem_below: float = card.texture.get_height() + card.offset.y  # under the card's origin
	spr.offset = -anchor + Vector2(0.0, hem_below / k)
	spr.position = card.position
	spr.rotation = card.rotation
	spr.scale = scale * k
	spr.flip_h = card.flip_h
	spr.material = card.material  # the print look (and the hit flash) as the card's
	spr.visible = true


static func _make(card: Sprite2D) -> Sprite2D:
	var spr: Sprite2D = Sprite2D.new()
	spr.name = NAME
	spr.centered = false
	spr.hframes = COLS
	spr.vframes = ROWS
	spr.z_index = card.z_index
	spr.z_as_relative = card.z_as_relative
	card.get_parent().add_child(spr)
	return spr
