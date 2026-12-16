class_name FinaleShield
extends Node2D
## Only the high-angle final cell has a clear gap between the two pieces in every facing.
## Project a seam through that gap and slide the loose panel out from behind the chassis.
## Keep one holder, the original atlas, the same landing footprint and the same expiry.

# X at the midline, then the slope towards the left down the drawing (source pixels).
const GAPS: Array[Vector2] = [
	Vector2(322.2, 0.616),
	Vector2(314.2, 0.932),
	Vector2(311.4, 1.23),
	Vector2(303.4, 1.08),
	Vector2(281.3, 0.2)
]
const TRAVEL: float = 6.0
const TOP: float = 112.0
const BOTTOM: float = 328.0

var _cell: Vector2i
var _atlas: Texture2D
var _from: int = -1
var _travel: Vector2


func slide(card: Sprite2D, age: int) -> void:
	if card.frame_coords.y != 2 or not card.get_rect().size.is_equal_approx(Vector2(468, 418)):
		return
	if _from < 0:
		_from = age
		_atlas = card.texture
		_cell = card.frame_coords
		scale.x = -1.0 if card.flip_h else 1.0
		card.self_modulate = Color.TRANSPARENT
	var t: float = clampf((age - _from) / TRAVEL, 0.0, 1.0)
	if t >= 1.0:
		if visible:
			card.self_modulate = Color.WHITE
			hide()
		return
	var back: float = 1.0 - t
	_travel = Vector2(-122.0 * back * back, -42.0 * t * back)
	queue_redraw()


static func seam(face: int, y: float) -> Vector2:
	var line: Vector2 = GAPS[face]
	return Vector2(line.x - line.y * (y - 209.0), y)


func _draw() -> void:
	if _atlas == null:
		return
	var a: Vector2 = seam(_cell.x, TOP)
	var b: Vector2 = seam(_cell.x, BOTTOM)
	_patch([a, Vector2(468, TOP), Vector2(468, BOTTOM), b], _travel)
	_patch([Vector2(0, TOP), a, b, Vector2(0, BOTTOM)], Vector2.ZERO)


func _patch(vertices: PackedVector2Array, shift: Vector2) -> void:
	var uv: PackedVector2Array = vertices.duplicate()
	var cell: Vector2 = Vector2(468, 418)
	for i: int in vertices.size():
		uv[i] = (Vector2(_cell) * cell + vertices[i]) / _atlas.get_size()
		vertices[i] += shift - cell * 0.5
	draw_colored_polygon(vertices, Color.WHITE, uv, _atlas)
