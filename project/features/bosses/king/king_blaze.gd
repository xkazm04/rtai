class_name KingBlaze
extends Node2D
## n45 (`--kings-men-n45`, render only): the heat on a guard's head card (KingTemper): flames behind
## it, standing up over the dome. Drawn in the card's own pixels, so it leans and shrinks
## with him. Flat fills in amber under an ink line, like the print's fire.

const OUTER: Color = Color("#E8891C")
const INNER: Color = Color("#FFD063")
## The flames' feet behind the dome (cell px from its middle), their height and half width.
const TONGUES: Array[Vector3] = [
	Vector3(-52, 112, 27),
	Vector3(-30, 162, 32),
	Vector3(-2, 200, 36),
	Vector3(27, 174, 33),
	Vector3(51, 122, 27)
]
const FOOT_Y: float = 96.0
const INK_W: float = 7.0

var _k: float = 0.0
var _now: int = 0


static func on(card: Sprite2D) -> KingBlaze:
	var b: KingBlaze = KingBlaze.new()
	b.show_behind_parent = true
	card.add_child(b)
	return b


func burn(k: float, now: int) -> void:
	if k <= 0.0 and _k <= 0.0:
		return
	_k = k
	_now = now
	queue_redraw()


func _cell() -> Vector2:
	var card: Sprite2D = get_parent() as Sprite2D
	return Vector2(card.texture.get_width() / float(card.hframes), card.texture.get_height())


func _draw() -> void:
	if _k <= 0.0:
		return
	var card: Sprite2D = get_parent() as Sprite2D
	var foot: Vector2 = card.offset + Vector2(_cell().x * 0.5, FOOT_Y)
	var ink: Array[PackedVector2Array] = []
	for i: int in TONGUES.size():
		ink.append(_tongue(foot, i, 1.0))
		draw_polyline(ink[i], BossView.INK_INK, INK_W * 2.0)
	for shape: PackedVector2Array in ink:
		draw_colored_polygon(shape, OUTER)
	for i: int in TONGUES.size():
		draw_colored_polygon(_tongue(foot, i, 0.55), INNER)


## One flame: a bellied blade whose tip licks from side to side.
func _tongue(foot: Vector2, i: int, size: float) -> PackedVector2Array:
	var t: Vector3 = TONGUES[i]
	var beat: float = float(_now) * 0.21 + float(i) * 2.4
	var high: float = t.y * _k * (0.86 + 0.16 * sin(beat * 1.7)) * lerpf(1.0, size, 0.45)
	var wide: float = t.z * size
	var lick: float = sin(beat) * 13.0
	var at: Vector2 = foot + Vector2(t.x, 0.0)
	return PackedVector2Array(
		[
			at + Vector2(-wide * 0.7, 0.0),
			at + Vector2(-wide, -high * 0.38),
			at + Vector2(-wide * 0.45 + lick * 0.4, -high * 0.72),
			at + Vector2(lick, -high),
			at + Vector2(wide * 0.5 + lick * 0.3, -high * 0.66),
			at + Vector2(wide, -high * 0.33),
			at + Vector2(wide * 0.7, 0.0)
		]
	)
