class_name KingBlaze
extends Node2D
## n45 (`--kings-men-n45`, render only): the heat on a guard's head card (KingTemper): flames behind
## it, standing up over the dome, and his lenses lit. Drawn in the card's own pixels, so it
## leans, falls and shrinks with him. Flat fills in amber under an ink line, like the print's fire.

const OUTER: Color = Color("#E8891C")
const INNER: Color = Color("#FFD063")
const LENS: Color = Color("#FFB52E")
const CORE: Color = Color("#FFF0B8")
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
## The lens of each drawing of gang_head_card (cell px; the back views show none).
const LENSES: Array[PackedVector2Array] = [
	[
		Vector2(16, 77),
		Vector2(68, 90),
		Vector2(122, 77),
		Vector2(115, 99),
		Vector2(87, 111),
		Vector2(68, 103),
		Vector2(50, 111),
		Vector2(22, 99)
	],
	[
		Vector2(11, 71),
		Vector2(25, 80),
		Vector2(58, 91),
		Vector2(95, 90),
		Vector2(83, 114),
		Vector2(48, 114),
		Vector2(33, 100),
		Vector2(23, 101)
	],
	[Vector2(8, 82), Vector2(26, 93), Vector2(51, 101), Vector2(38, 115), Vector2(16, 108)]
]

var _k: float = 0.0
var _now: int = 0
var _eyes: Node2D = null


static func on(card: Sprite2D) -> KingBlaze:
	var b: KingBlaze = KingBlaze.new()
	b.show_behind_parent = true
	card.add_child(b)
	b._eyes = Node2D.new()
	card.add_child(b._eyes)
	@warning_ignore("return_value_discarded")
	b._eyes.draw.connect(b._draw_eyes)
	return b


func burn(k: float, now: int) -> void:
	if k <= 0.0 and _k <= 0.0:
		return
	_k = k
	_now = now
	queue_redraw()
	_eyes.queue_redraw()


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


func _draw_eyes() -> void:
	var card: Sprite2D = get_parent() as Sprite2D
	if _k <= 0.0 or card.frame >= LENSES.size():
		return
	var shape: PackedVector2Array = PackedVector2Array()
	var middle: Vector2 = Vector2.ZERO
	for p: Vector2 in LENSES[card.frame]:
		var at: Vector2 = Vector2(_cell().x - p.x if card.flip_h else p.x, p.y) + card.offset
		middle += at / LENSES[card.frame].size()
		@warning_ignore("return_value_discarded")
		shape.append(at)
	_eyes.draw_colored_polygon(shape, Color(LENS, _k))
	for i: int in shape.size():
		shape[i] = middle + (shape[i] - middle) * Vector2(0.72, 0.4)
	_eyes.draw_colored_polygon(shape, Color(CORE, _k))
