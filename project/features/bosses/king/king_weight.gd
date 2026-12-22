class_name KingWeight
extends RefCounted
## n43 weight (render only, --weight-n43): the King's bust card and his pose cards as one body:
## his crown, both press arms, the collar, the hem and the cape travel from one to the next
## (PoseCarry). Called after KingPoseCard has chosen and placed the card of this tick.

var _body: WeightedCard = null


## He goes back on his feet, a boot at a time, until a heel catches and his weight comes down.
static func _stagger(rig: CutRig, f: BossFight) -> void:
	var on: Node = rig.head_card.get_parent()
	var legs: Sprite2D = on.get_node_or_null(NodePath(KingLegsCard.NAME)) as Sprite2D
	var foot: int = BossThrow.foot(f, null)
	if legs != null and foot >= 0:
		legs.frame = (1 + 2 * foot) * KingLegsCard.COLS + rig.head_card.frame
	var motion: KingMotion = rig.get_meta(KingFooting.META, null)
	if motion != null and BossThrow.catches(f, null):
		motion.land(f.body.pos + BossThrow.shove_m(f, null))


func follow(rig: CutRig, f: BossFight, riding: bool) -> void:
	if not WeightFlag.on() or rig.head_card == null or not rig.head_card.visible:
		return
	if not riding:
		_stagger(rig, f)
	if _body == null:
		_body = WeightedCard.new(&"king")
	var bust: Sprite2D = rig.head_card
	var pose: Sprite2D = bust.get_parent().get_node_or_null(NodePath(KingPoseCard.NAME)) as Sprite2D
	var posed: bool = pose != null and pose.visible
	var card: Sprite2D = pose if posed else bust
	var ground: Vector2 = rig.global_position
	var hurt: bool = BossHurt.parried(f, null) or BossHurt.counter_age(f) >= 0
	hurt = hurt and posed
	var next: PoseDrawing = ahead(pose, f, riding, ground) if posed else null
	var d: PoseDrawing = PoseDrawing.of_sprite(card, ground)
	_body.step(card, d, f.now(), PoseBeat.of(f, hurt), next)


## The strike's drawing on the last ticks of its tell, where the wind-up's stands now.
static func ahead(pose: Sprite2D, f: BossFight, riding: bool, ground: Vector2) -> PoseDrawing:
	if not PoseBeat.sets_out(f):
		return null
	var row: int = KingBlowPoses.strike_row(f, riding)
	var tex: Texture2D = null
	if row >= 0:
		tex = KingBlowPoses.sheet(roundi(ViewMode.shared().art_pitch()), row)
	if tex == null or tex.get_width() != pose.texture.get_width():
		return null
	var cell: Vector2i = Vector2i(pose.frame_coords.x, KingBlowPoses.line_of(row))
	return PoseDrawing.of_sprite(pose, ground).other(cell, tex)
