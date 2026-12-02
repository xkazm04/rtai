class_name WarWalkContact
extends RefCounted
## The stack walker's pads support four drawings each, even while the cannon turns.

var _enabled: bool = LaunchArgs.value("--cop-step") != "off"
var _last_stride: int = -1
var _stance: int = -1
var _face: Vector2i
var _sheet: Texture2D
var _landing: Vector2


func place(card: Sprite2D, stride: int, motion: Vector2, previous: Vector2) -> void:
	var held: bool = stride >= 0 and stride == _last_stride
	_last_stride = stride
	if motion != Vector2.ZERO and held:
		card.position = previous
	if (
		motion == Vector2.ZERO
		or stride < 0
		or not _enabled
		or card.vframes != CastWarAnchors.EIGHT_ROWS
	):
		_stance = -1
		return
	# The cannon can aim across the approach. A walking pad advances along the
	# ground track; windup, fire and recovery use the fighter's weapon bearing.
	var face: Vector2i = RigHeadCard.frame_of(motion.angle())
	card.frame_coords.x = face.x
	card.flip_h = face.y != 0
	var sole: Vector2 = sole_offset(card)
	var stance: int = stride >> 2
	if stance != _stance or face != _face or card.texture != _sheet:
		_landing = card.position + sole
		_face = face
		_sheet = card.texture
		_stance = stance
	card.position = _landing - sole


static func sole_offset(card: Sprite2D) -> Vector2:
	var index: int = card.frame_coords.x * CastWarAnchors.EIGHT_ROWS + card.frame_coords.y
	var ink: Vector4 = (
		CastWarAnchors.EIGHT55[index]
		if ViewMode.shared().art == "p55"
		else CastWarAnchors.EIGHT70[index]
	)
	return Vector2(-ink.x if card.flip_h else ink.x, ink.y) * card.scale
