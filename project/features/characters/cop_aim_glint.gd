class_name CopAimGlint
extends Node2D
## A sight catching the danger ink on the braced drawing. Points were read on row zero
## of each shipped kit on a 150 x 150 reference cell. The rear patrol drawing hides its pistol.
const MOUNT: NodePath = ^"AimGlint"
const PATROL55: Array[Vector2] = [
	Vector2(83, 95), Vector2(104, 93), Vector2(119, 72), Vector2(101, 59), Vector2.ZERO
]
const PATROL70: Array[Vector2] = [
	Vector2(78, 114), Vector2(109, 102), Vector2(125, 70), Vector2(107, 56), Vector2.ZERO
]
const SWAT55: Array[Vector2] = [
	Vector2(125, 26), Vector2(131, 32), Vector2(140, 32), Vector2(128, 32), Vector2(110, 10)
]
const SWAT70: Array[Vector2] = [
	Vector2(119, 39), Vector2(128, 40), Vector2(138, 37), Vector2(126, 35), Vector2(99, 17)
]


static func uses_brace(strip: String) -> bool:
	return strip.get_file() in [StreetCopWalk.EIGHT, CastSwatAnchors.EIGHT]


static func place(card: Sprite2D, active: bool, moving: bool = false) -> void:
	var glint: CopAimGlint = card.get_node_or_null(MOUNT)
	var tex: Texture2D = card.texture
	if not active or tex == null or not uses_brace(tex.resource_path):
		if glint != null:
			glint.hide()
		return
	var swat: bool = tex.resource_path.get_file() == CastSwatAnchors.EIGHT
	var low: bool = tex.resource_path.get_base_dir().get_file() == "p55"
	var points: Array[Vector2] = (
		(SWAT55 if low else SWAT70) if swat else (PATROL55 if low else PATROL70)
	)
	if not moving:
		card.frame_coords.y = 0
	var point: Vector2 = points[card.frame_coords.x]
	if point == Vector2.ZERO:
		if glint != null:
			glint.hide()
		return
	if glint == null:
		glint = CopAimGlint.new()
		glint.name = &"AimGlint"
		card.add_child(glint)
	var rect: Rect2 = card.get_rect()
	var uv: Vector2 = point / 150.0
	if card.flip_h:
		uv.x = 1.0 - uv.x
	glint.position = rect.position + rect.size * uv
	glint.scale = rect.size / 150.0
	glint.show()


func _draw() -> void:
	var star: PackedVector2Array = PackedVector2Array(
		[
			Vector2(0, -12),
			Vector2(3, -3),
			Vector2(10, 0),
			Vector2(3, 3),
			Vector2(0, 12),
			Vector2(-3, 3),
			Vector2(-10, 0),
			Vector2(-3, -3)
		]
	)
	draw_colored_polygon(star, Ink.VERMILION)
	draw_circle(Vector2.ZERO, 2.5, Ink.CREAM)
