class_name RivetPress
extends RefCounted
## n45 same-size: draws a standing cell of Rivet's with everything under his neck pressed to the
## height his walk has (RivetSameSize). The helmet keeps its shape and comes down, the boots stay
## on the ground line, which is the card's origin. Pressing the whole cell flattened the helmet by
## up to a seventh. As RivetSoleSheet, only the sprite's draw command is replaced; its texture,
## tint, material and visibility stay. Render only.

const META: StringName = &"rivet_press"
const QUADS: PackedInt32Array = [0, 1, 2, 2, 1, 3, 2, 3, 4, 4, 3, 5]

var _path: String


## `card` draws the strip `path` from now on (RivetFrames, or a twin laid on his card).
static func attach(card: Sprite2D, path: String) -> void:
	var press: RivetPress = card.get_meta(META) if card.has_meta(META) else null
	if press == null:
		if RivetSameSize.sheet(path) == null:
			return
		press = RivetPress.new()
		card.set_meta(META, press)
		@warning_ignore("return_value_discarded")
		card.draw.connect(press._draw.bind(card))
	if press._path != path:
		press._path = path
		card.queue_redraw()


## `twin` shows what `card` shows (a print, a ghost, a glow laid on him).
static func mirror(card: Sprite2D, twin: Sprite2D) -> void:
	if card.has_meta(META):
		var press: RivetPress = card.get_meta(META)
		attach(twin, press._path)
	elif twin.has_meta(META):
		attach(twin, "")


## Where the point `at` of `card` (its own space) is drawn.
static func moved(card: Sprite2D, at: Vector2) -> Vector2:
	var k: Vector2 = _cell(card)
	return Vector2(at.x, _y(at.y, k)) if k.x < 1.0 else at


## The factor of the cell `card` shows and its neck line in the card's space; 1 = as painted.
static func _cell(card: Sprite2D) -> Vector2:
	if not card.has_meta(META) or RivetHalfSheet.on(card):
		return Vector2.ONE
	var press: RivetPress = card.get_meta(META)
	var row: RivetSameSize.Sheet = RivetSameSize.sheet(press._path)
	if row == null or card.vframes != 1 or card.frame >= row.press.size():
		return Vector2.ONE
	return Vector2(row.press[card.frame], card.offset.y + row.neck[card.frame])


static func _y(y: float, k: Vector2) -> float:
	return y * k.x if y >= k.y else y + k.y * (k.x - 1.0)


func _draw(card: Sprite2D) -> void:
	var k: Vector2 = _cell(card)
	if k.x >= 1.0 or card.texture == null:
		return
	var box: Rect2 = card.get_rect()
	var corners: PackedVector2Array = []
	var uvs: PackedVector2Array = []
	for y: float in [box.position.y, k.y, box.end.y]:
		var v: float = (y - box.position.y) / box.size.y
		for side: int in 2:
			@warning_ignore("return_value_discarded")
			corners.append(Vector2(box.position.x + side * box.size.x, _y(y, k)))
			var u: float = 1.0 - side if card.flip_h else float(side)
			@warning_ignore("return_value_discarded")
			uvs.append(Vector2((card.frame + u) / card.hframes, v))
	var item: RID = card.get_canvas_item()
	RenderingServer.canvas_item_clear(item)
	RenderingServer.canvas_item_add_triangle_array(
		item,
		QUADS,
		corners,
		PackedColorArray(),
		uvs,
		PackedInt32Array(),
		PackedFloat32Array(),
		card.texture.get_rid()
	)
