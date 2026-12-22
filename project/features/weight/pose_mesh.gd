class_name PoseMesh
extends RefCounted
## n43 weight (render only): one drawing on a coarse grid that follows its marks. Each corner of
## the grid moves with the marks near it as a stiff piece (moving least squares, Schaefer 2006:
## turned and moved, stretched only STRETCH of the way), so a crown stays a crown while the arm
## beside it swings. The weights are worked out once per drawing; a bend is then a few sums.

const NX: int = 8
const NY: int = 9
## How sharply a corner listens to its nearest mark, and the distance (px) under which it is on it.
const FALL: float = 1.6
const NEAR: float = 5.0
const STRETCH: float = 0.35
const SCALE_MIN: float = 0.6
const SCALE_MAX: float = 1.45
const LEAST_K: float = 0.12

static var _quads: PackedInt32Array = []

var _uvs: PackedVector2Array = []
var _corners: PackedVector2Array = []
## Per corner and mark: the mark's share, and its turn (a complex factor and that factor times i).
var _share: PackedFloat32Array = []
var _turn_x: PackedVector2Array = []
var _turn_y: PackedVector2Array = []
var _arm: PackedFloat32Array = []
## The smallest a tile may get before the paper counts as folded (px squared).
var _least: float = 0.0


func _init(box: Rect2, marks: PackedVector2Array, tile: Vector2, sheet: Vector2) -> void:
	if _quads.is_empty():
		_quads = _grid()
	_least = LEAST_K * box.get_area() / (NX * NY)
	for j: int in NY + 1:
		for i: int in NX + 1:
			var at: Vector2 = box.position + box.size * Vector2(float(i) / NX, float(j) / NY)
			_uvs.append_array([(tile + at) / sheet])
			_weigh(at, marks)
	_corners = _uvs.duplicate()


static func _grid() -> PackedInt32Array:
	var out: PackedInt32Array = []
	for j: int in NY:
		for i: int in NX:
			var a: int = j * (NX + 1) + i
			out.append_array([a, a + 1, a + NX + 1, a + NX + 1, a + 1, a + NX + 2])
	return out


func _weigh(at: Vector2, marks: PackedVector2Array) -> void:
	var w: PackedFloat32Array = []
	var sum: float = 0.0
	for p: Vector2 in marks:
		var one: float = pow(maxf(at.distance_squared_to(p), NEAR * NEAR), -FALL)
		w.append_array([one])
		sum += one
	var mid: Vector2 = Vector2.ZERO
	for i: int in marks.size():
		w[i] /= sum
		mid += marks[i] * w[i]
	var spread: float = 0.001
	for i: int in marks.size():
		spread += w[i] * marks[i].distance_squared_to(mid)
	var arm: Vector2 = at - mid
	_arm.append_array([arm.length()])
	for i: int in marks.size():
		var p: Vector2 = marks[i] - mid
		# w * conj(p) * arm / spread, as a complex number
		var k: Vector2 = Vector2(p.x * arm.x + p.y * arm.y, p.x * arm.y - p.y * arm.x)
		k *= w[i] / spread
		_share.append_array([w[i]])
		_turn_x.append_array([k])
		_turn_y.append_array([Vector2(-k.y, k.x)])


## The grid's corners as last bent (px of the cell).
func corners() -> PackedVector2Array:
	return _corners


## Bends the grid until its marks stand at `to` (px of the cell). True: it folded over somewhere.
func bend(to: PackedVector2Array) -> bool:
	var n: int = to.size()
	var at: int = 0
	for v: int in _arm.size():
		var mid: Vector2 = Vector2.ZERO
		var arm: Vector2 = Vector2.ZERO
		for j: int in n:
			var q: Vector2 = to[j]
			mid += q * _share[at]
			arm += _turn_x[at] * q.x + _turn_y[at] * q.y
			at += 1
		var length: float = arm.length()
		var own: float = _arm[v]
		if length > 0.001 and own > 0.001:
			var stretch: float = clampf(length / own, SCALE_MIN, SCALE_MAX)
			arm *= own * lerpf(1.0, stretch, STRETCH) / length
		_corners[v] = mid + arm
	return folded()


func folded() -> bool:
	for j: int in NY:
		for i: int in NX:
			var a: int = j * (NX + 1) + i
			var across: Vector2 = _corners[a + 1] - _corners[a]
			if across.cross(_corners[a + NX + 1] - _corners[a]) < _least:
				return true
	return false


## Draws the grid as last bent, moved by `into`, in place of whatever `item` was going to draw.
func draw(item: RID, tex: Texture2D, into: Transform2D, tint: PackedColorArray) -> void:
	RenderingServer.canvas_item_add_triangle_array(
		item,
		_quads,
		into * _corners,
		tint,
		_uvs,
		PackedInt32Array(),
		PackedFloat32Array(),
		tex.get_rid()
	)
