class_name RivetSoleSheet
extends RefCounted
## A short two-leg rig on the existing printed card. Helmet, collar and shoulders
## keep the pose. Pelvis, knee and ankle take successively more of the step.
## The two inner rails slide to either side of the gap between the boots.
## The sprite keeps its tint, outline and visibility (including the guard's alpha).

## Leave three transparent texels at the crown. The outline shader can
## otherwise collect a sliver of the adjacent row while the sprite leans.
const BAND: PackedFloat32Array = [0.016, 0.48, 0.64, 0.77, 0.87, 1.0]
## n43: with a gun out the bend starts under his hands, so the barrel and its muzzle hold still.
const BAND_ARMED: PackedFloat32Array = [0.016, 0.62, 0.73, 0.82, 0.90, 1.0]
const LOAD: PackedFloat32Array = [0.0, 0.0, 0.08, 0.57, 1.0, 1.0]
const VERTICES: int = 24

var _shift: Vector2
var _cell: Vector2i
var _grid: Vector2 = Vector2(8, 8)  ## the sheet's columns and rows: a gun walk has four
var _sole: float
var _run: bool
var _band: PackedFloat32Array = BAND
var _sheet: Texture2D
var _quads: PackedInt32Array = []
var _corners: PackedVector2Array = []
var _uvs: PackedVector2Array = []


func _init() -> void:
	var a: int = _corners.resize(VERTICES)
	var b: int = _uvs.resize(VERTICES)
	assert(a == OK and b == OK)
	for i: int in BAND.size() - 1:
		for column: int in 3:
			var p: int = i * 4 + column
			_quads.append_array([p, p + 1, p + 4, p + 4, p + 1, p + 5])


## The draw signal follows Sprite2D's own command. Replace just that command
## for a matching contact. A late hold or sheet swap leaves the sprite intact.
func pose(card: Sprite2D, shift: Vector2, sole: float, running: bool, armed: bool = false) -> void:
	_band = BAND_ARMED if armed else BAND
	if not card.draw.is_connected(_draw.bind(card)):  # n43: his card, or his legs under an action
		var status: Error = card.draw.connect(_draw.bind(card))
		assert(status == OK)
	_shift = shift
	_cell = card.frame_coords
	_grid = Vector2(card.hframes, card.vframes)
	_sole = sole
	_run = running
	_sheet = card.texture
	card.queue_redraw()


func release(card: Sprite2D) -> void:
	if _sheet != null:
		_sheet = null
		card.queue_redraw()


func posed() -> bool:
	return _sheet != null


## n44 seen: `twin`, laid on `card` with its own sheet `to`, bends as `card` does this frame.
func mirror(card: Sprite2D, twin: Sprite2D, to: RivetSoleSheet) -> void:
	if _sheet != null and _sheet == card.texture and _cell == card.frame_coords:
		to.pose(twin, _shift, _sole, _run, _band == BAND_ARMED)
	else:
		to.release(twin)


## n43: where the bend moves the cell points `at` (texels) of `card`, for a cut half of the cell.
func moved(card: Sprite2D, at: PackedVector2Array) -> PackedVector2Array:
	var box: Rect2 = card.get_rect()
	_layout(box, card.global_transform.affine_inverse().basis_xform(_shift))
	var out: PackedVector2Array = at.duplicate()
	for i: int in at.size():
		var k: Vector2 = at[i] / box.size
		var row: int = 0
		while row < BAND.size() - 2 and k.y > _source(row + 1, 0).y:
			row += 1
		var col: int = 0
		while col < 2 and k.x > _source(row, col + 1).x:
			col += 1
		var a: Vector2 = _source(row, col)
		var b: Vector2 = _source(row + 1, col + 1)
		var t: Vector2 = (k - a) / (b - a).max(Vector2.ONE * 0.001)
		var p: int = row * 4 + col
		var top: Vector2 = _corners[p].lerp(_corners[p + 1], t.x)
		out[i] = top.lerp(_corners[p + 4].lerp(_corners[p + 5], t.x), t.y)
	return out


func _source(row: int, col: int) -> Vector2:
	return _uvs[row * 4 + col] * _grid - Vector2(_cell)


func _draw(card: Sprite2D) -> void:
	if (
		RivetHalfSheet.on(card)
		or _sheet == null
		or _sheet != card.texture
		or _cell != card.frame_coords
	):
		return
	var box: Rect2 = card.get_rect()
	var shift: Vector2 = card.global_transform.affine_inverse().basis_xform(_shift)
	_layout(box, shift)
	var item: RID = card.get_canvas_item()
	RenderingServer.canvas_item_clear(item)
	RenderingServer.canvas_item_add_triangle_array(
		item,
		_quads,
		_corners,
		PackedColorArray(),
		_uvs,
		PackedInt32Array(),
		PackedFloat32Array(),
		_sheet.get_rid()
	)


## A diagonal walker swings its glove lower than the runner. Share the
## vertical load across the hip and knee. Take less of the lateral shift
## at the outer rails so the wrist can pass close to the thigh.
func _layout(box: Rect2, shift: Vector2) -> void:
	var diagonal: bool = not _run and _cell.y % 4 == 1
	var fore: bool = _run and _cell.x % 4 == 0
	var rear: bool = _run and _cell.x % 4 == 2
	var rails: Vector4 = _rails(shift.x, box.size.x, fore, rear)
	var tuck: Vector2 = _tuck(shift.x) if fore and _cell.y % 4 == 2 else Vector2.ZERO
	for i: int in BAND.size():
		for j: int in 4:
			var left: bool = (j < 2) != (_cell.y > 4)
			var free_leg: bool = (fore and left) or (rear and not left)
			var at: Vector2 = Vector2(rails[j], _band[i])
			var pull: Vector2 = shift * LOAD[i]
			if diagonal:
				if i == 2:
					pull = Vector2(shift.x * 0.16, shift.y * 0.23)
				elif i == 3:
					at.y = 0.785
					pull = Vector2(shift.x * 0.46, shift.y * 0.56)
				elif i == 4:
					at.y = 0.94
				if j == 0 or j == 3:
					pull.x *= 0.48
					pull.y *= 0.82
			if free_leg:
				pull.x *= 0.0 if fore else 0.22
				pull.y *= 0.70
				pull += tuck * LOAD[i]
			_corners[i * 4 + j] = box.position + box.size * at + pull
			_uvs[i * 4 + j] = (Vector2(_cell) + at) / _grid


## As the weight reaches the front boot, the free heel begins to tuck
## under the knee before the next, shorter drawing.
func _tuck(x: float) -> Vector2:
	var facing: float = -1.0 if _cell.y > 4 else 1.0
	return Vector2(facing * 12.0, -6.0) * (1.0 - smoothstep(-17.0, 13.0, x * facing))


## Front pad and trailing toe extend 26 and 17 texels from their datum.
## Pull the seam close on compression. The narrowest gap still exceeds the
## maximum allowed displacement, so the knees cannot fold inside out.
func _rails(x: float, width: float, fore: bool, rear: bool) -> Vector4:
	if not _run and _cell.y % 4 == 1:
		var sole_x: float = clampf(_sole, -19.0, 19.0) * (-1.0 if _cell.y > 4 else 1.0)
		return Vector4(0.0, 0.5 + (sole_x - 20.0) / width, 0.5 + (sole_x + 20.0) / width, 1.0)
	if not fore and not rear:
		return Vector4(0.0, 0.34, 0.66, 1.0)
	var to_free: float = -1.0 if fore else 1.0
	var facing: float = -1.0 if _cell.y > 4 else 1.0
	var gap: float = lerpf(54.0, 39.0, smoothstep(-6.0, 6.0, x * facing * to_free))
	if fore and _cell.y % 4 == 2:
		gap = 62.0
	var edge: float = _sole + to_free * (26.0 if fore else 17.0)
	var mid: float = 0.5 + facing * (edge + to_free * gap * 0.5) / width
	return Vector4(0.0, mid - gap * 0.5 / width, mid + gap * 0.5 / width, 1.0)
