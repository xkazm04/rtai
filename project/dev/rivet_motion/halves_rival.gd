class_name HalvesRival
extends RefCounted
## n43 halves, the rival that was weighed against the splice (docs/night/2026-12-22/n43-halves):
## no second drawing, the action cell's own legs are bent by a banded mesh, the boots swinging in
## turn with the stride phase. Drawn by the course only (`--rival`), with --halves-n43 off.

const BAND: PackedFloat32Array = [0.0, 0.52, 0.66, 0.78, 0.88, 1.0]
const LOAD: PackedFloat32Array = [0.0, 0.0, 0.2, 0.6, 1.0, 1.0]
const SWING: float = 26.0
const LIFT: float = 14.0

var _card: Sprite2D
var _frame: int = -1
var _sheet: Texture2D
var _swing: Vector2


## After the pose: bends the card while a standing action cell is carried over the ground.
func apply(rig: CutRig) -> void:
	var card: Sprite2D = rig.head_card
	if _card != card:
		_card = card
		@warning_ignore("return_value_discarded")
		card.draw.connect(_draw)
	_sheet = null
	card.queue_redraw()
	if RivetWalk.is_grid(card) and card.hframes == 8 or not RivetWalk.moving(rig):
		return
	_sheet = card.texture
	_frame = card.frame
	var ph: float = rig.get_meta(RivetWalk.META_PH, 0.0) + rig.t_alive * 2.4
	_swing = Vector2(sin(ph * TAU), cos(ph * TAU))
	var way: Vector2 = rig.vel_in.normalized()
	card.set_meta(&"rival_way", way)


func _draw() -> void:
	if _sheet == null or _card.texture != _sheet or _card.frame != _frame:
		return
	var box: Rect2 = _card.get_rect()
	var way: Vector2 = _card.get_meta(&"rival_way", Vector2.RIGHT)
	var points: PackedVector2Array = []
	var uvs: PackedVector2Array = []
	var quads: PackedInt32Array = []
	var grid: Vector2 = Vector2(_card.hframes, _card.vframes)
	for leg: int in 2:
		var k: float = 1.0 if leg == 0 else -1.0
		var push: Vector2 = way * SWING * _swing.x * k + Vector2.UP * LIFT * maxf(_swing.y * k, 0.0)
		for i: int in BAND.size():
			for side: int in 2:
				var at: Vector2 = Vector2((leg + side) * 0.5, BAND[i])
				var free: float = LOAD[i] if (leg == 0) == (side == 0) or i > 1 else 0.0
				points.append_array([box.position + box.size * at + push * free])
				uvs.append_array([(Vector2(_card.frame_coords) + at) / grid])
			if i < BAND.size() - 1:
				var p: int = (leg * BAND.size() + i) * 2
				quads.append_array([p, p + 1, p + 2, p + 2, p + 1, p + 3])
	var item: RID = _card.get_canvas_item()
	RenderingServer.canvas_item_clear(item)
	RenderingServer.canvas_item_add_triangle_array(
		item,
		quads,
		points,
		PackedColorArray(),
		uvs,
		PackedInt32Array(),
		PackedFloat32Array(),
		_sheet.get_rid()
	)
