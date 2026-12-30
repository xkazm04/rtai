class_name DoctorPose
extends RefCounted
## The drawing a rig shows now as one number, so that two ticks can be compared: every visible
## sprite's sheet and cell; and, for a body still made of limbs, how they are turned.

const TURN_STEP: float = 0.02
const MOVE_STEP: float = 0.25


## 0 when the rig shows nothing.
static func of_rig(rig: CutRig) -> int:
	if rig == null or not is_instance_valid(rig):
		return 0
	var card: Sprite2D = RobotDeaths.card_of(rig)
	if card != null and card.is_visible_in_tree():
		return of_sprite(card)
	if not rig.is_visible_in_tree():
		return 0
	var whole: bool = StreetWalkerCards.hides_parts(rig) or RivetFrames.drawn(rig)
	if whole:
		return of_sprite(rig.head_card)
	var parts: PackedInt64Array = PackedInt64Array()
	_limbs(rig.body, parts)
	return hash(parts) if not parts.is_empty() else 0


static func of_sprite(s: Sprite2D) -> int:
	if s == null or s.texture == null:
		return 0
	return maxi(1, hash([s.texture.get_rid().get_id(), s.frame, s.region_rect, s.flip_h]))


static func _limbs(node: Node, out: PackedInt64Array) -> void:
	for child: Node in node.get_children():
		var item: Node2D = child as Node2D
		if item == null or not item.visible:
			continue
		var spr: Sprite2D = item as Sprite2D
		if spr != null and spr.texture != null:
			@warning_ignore("return_value_discarded")
			out.append(of_sprite(spr))
		@warning_ignore("return_value_discarded")
		out.append(roundi(item.rotation / TURN_STEP))
		@warning_ignore("return_value_discarded")
		out.append(hash((item.position / MOVE_STEP).round()))
		_limbs(item, out)
