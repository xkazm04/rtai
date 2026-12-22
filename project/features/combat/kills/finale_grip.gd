class_name FinaleGrip
extends RefCounted
## n43 claw: the layers of a held body (FinaleHold): the claw drawn again over the neck it holds,
## and the body over Rivet unless he faces up the screen.

const CLAW_PX: float = 26.0

var rig: CutRig
var _fingers: Polygon2D


func _init(p_rig: CutRig) -> void:
	rig = p_rig


func layer(body: FinaleBody, hold: ClawHold, flying: bool) -> void:
	var card: Sprite2D = rig.head_card
	var held: bool = hold.released < 0 and RivetClawSheet.shows(card, RivetClawSheet.GRAB)
	body.z_as_relative = not flying
	body.z_index = 0
	if flying:
		body.z_index = _z_of(card) + (-1 if hold.octant() in [5, 6, 7] and held else 1)
	if _fingers == null:
		_fingers = Polygon2D.new()
		_fingers.z_as_relative = false
		body.add_sibling(_fingers)
	_fingers.visible = held
	if held:
		_overlay(card)


func _overlay(card: Sprite2D) -> void:
	var cell: Vector2 = card.texture.get_size() / Vector2(card.hframes, card.vframes)
	var fist: Vector2 = RivetClawSheet.fist_px(card.frame_coords)
	var ring: PackedVector2Array = PackedVector2Array()
	var texels: PackedVector2Array = PackedVector2Array()
	for i: int in 20:
		var p: Vector2 = fist + Vector2.from_angle(TAU * i / 20.0) * CLAW_PX
		p = p.clamp(Vector2.ZERO, cell)
		@warning_ignore_start("return_value_discarded")
		texels.append(p + Vector2(card.frame_coords) * cell)
		ring.append(card.offset + (Vector2(cell.x - p.x, p.y) if card.flip_h else p))
		@warning_ignore_restore("return_value_discarded")
	_fingers.texture = card.texture
	_fingers.polygon = ring
	_fingers.uv = texels
	_fingers.global_transform = card.global_transform
	_fingers.z_index = _z_of(card) + 2
	_fingers.self_modulate = card.self_modulate


static func _z_of(item: CanvasItem) -> int:
	var z: int = 0
	var at: CanvasItem = item
	while at != null:
		z += at.z_index
		if not at.z_as_relative:
			break
		at = at.get_parent() as CanvasItem
	return z
