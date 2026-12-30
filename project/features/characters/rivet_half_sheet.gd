class_name RivetHalfSheet
extends RefCounted
## n43 halves: draws one half of a Sprite2D's cell (RivetHips.Cut) in place of the whole cell. The
## sprite keeps its texture, frame, tint, material and visibility; only its draw command changes,
## and only while the cut still belongs to what the sprite shows (as RivetSoleSheet).

const META: StringName = &"rivet_half"
const GHOST: float = 0.3  ## A dash ghost's legs; its body fades from 0.5.

var _cut: RivetHips.Cut
var _texture: Texture2D
var _frame: int
var _flip: bool
var _bent: bool = false
var _cell: Vector2
var _corners: PackedVector2Array = []
var _tint: Color


## `tint` levels its metal; `bend` (a planted boot) moves the outline with it.
static func show(
	card: Sprite2D, cut: RivetHips.Cut, tint: Color, bend: RivetSoleSheet = null
) -> void:
	var half: RivetHalfSheet = card.get_meta(META) if card.has_meta(META) else null
	if half == null:
		half = RivetHalfSheet.new()
		card.set_meta(META, half)
		@warning_ignore("return_value_discarded")
		card.draw.connect(half._draw.bind(card))
	if half._same(card, cut, tint) and bend == null and not half._bent:
		return
	half._bent = bend != null
	half._cut = cut
	half._tint = tint
	half._texture = card.texture
	half._frame = card.frame
	half._flip = card.flip_h
	half._cell = card.texture.get_size() / Vector2(card.hframes, card.vframes)
	card.queue_redraw()
	if bend != null:  # the walk and run grids are never mirrored
		half._corners = bend.moved(card, cut.points)
		return
	half._corners = cut.points.duplicate()
	for i: int in half._corners.size():
		if half._flip:
			half._corners[i].x = half._cell.x - half._corners[i].x
		half._corners[i] += card.offset


## The whole cell again.
static func release(card: Sprite2D) -> void:
	var half: RivetHalfSheet = card.get_meta(META) if card.has_meta(META) else null
	if half != null and half._cut != null:
		half._cut = null
		card.queue_redraw()


## True while `card` draws a half.
static func on(card: Sprite2D) -> bool:
	var half: RivetHalfSheet = card.get_meta(META) if card.has_meta(META) else null
	return half != null and half._cut != null


## A dash's ghost (PlayerMotionDashView) of `card`, already placed: both halves, or the whole cell.
static func echo(card: Sprite2D, ghost: Sprite2D) -> void:
	_twin(card, ghost)
	RivetPress.mirror(card, ghost)
	var legs: Sprite2D = card.get_node_or_null(RivetHalves.LEGS) as Sprite2D
	var low: Sprite2D = ghost.get_node_or_null(RivetHalves.LEGS) as Sprite2D
	if low == null and legs != null:
		low = Sprite2D.new()
		low.name = RivetHalves.LEGS.get_name(0)
		low.centered = false
		low.show_behind_parent = true
		low.self_modulate.a = GHOST
		ghost.add_child(low)
	if low == null:
		return
	low.visible = legs != null and legs.visible and on(card)
	if low.visible:
		low.texture = legs.texture
		low.hframes = legs.hframes
		low.vframes = legs.vframes
		low.frame = legs.frame
		low.offset = legs.offset
		low.global_transform = legs.global_transform
		_twin(legs, low)


## n44 seen: `ghost` draws what `item` draws now, this frame's bend included.
static func mirror(item: Sprite2D, ghost: Sprite2D) -> void:
	_twin(item, ghost)
	if on(ghost):
		ghost.queue_redraw()


static func _twin(item: Sprite2D, ghost: Sprite2D) -> void:
	if not on(item):
		release(ghost)
		return
	var half: RivetHalfSheet = item.get_meta(META)
	show(ghost, half._cut, half._tint)
	var twin: RivetHalfSheet = ghost.get_meta(META)
	twin._corners = half._corners.duplicate()


func _same(card: Sprite2D, cut: RivetHips.Cut, tint: Color) -> bool:
	return _cut == cut and _tint == tint and _texture == card.texture and _flip == card.flip_h


func _draw(card: Sprite2D) -> void:
	if _cut == null or card.texture != _texture or card.frame != _frame or card.flip_h != _flip:
		return
	var origin: Vector2 = Vector2(
		_cut.frame % card.hframes, floori(_cut.frame / float(card.hframes))
	)
	var from: Texture2D = _cut.sheet if _cut.sheet != null else _texture
	var size: Vector2 = from.get_size()
	var cell: Vector2 = size / Vector2(card.hframes, card.vframes)
	# a sibling's smaller cell stands on the same lower edge, centred (tools/art/rivet_hips.py)
	var pad: Vector2 = ((_cell - cell) * Vector2(0.5, 1.0)).floor()
	var uvs: PackedVector2Array = []
	for p: Vector2 in _cut.points:
		@warning_ignore("return_value_discarded")
		uvs.append((origin * cell + p - pad) / size)
	var item: RID = card.get_canvas_item()
	RenderingServer.canvas_item_clear(item)
	RenderingServer.canvas_item_add_triangle_array(
		item,
		_cut.triangles,
		_corners,
		_cut.colors(_tint),
		uvs,
		PackedInt32Array(),
		PackedFloat32Array(),
		from.get_rid()
	)
