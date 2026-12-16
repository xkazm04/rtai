class_name KronkAnkles
extends RefCounted
## Two adjoining leg panels. The lower rails carry the boots as units,
## the middle rail hinges out as each knee takes compression.
const BAND: PackedFloat32Array = [0.0, 0.556, 0.681, 0.806, 1.0]
const PULL: PackedFloat32Array = [0.0, 0.0, 0.50, 1.0, 1.0]

var nominal: Vector4
var adjustment: Vector4
var dip: float
var tint: Color
var _indices: PackedInt32Array = []
var _points: PackedVector2Array = []
var _uvs: PackedVector2Array = []


func _init() -> void:
	var a: int = _points.resize(20)
	var b: int = _uvs.resize(20)
	assert(a == OK and b == OK)
	for i: int in BAND.size() - 1:
		for j: int in 3:
			var p: int = i * 4 + j
			_indices.append_array([p, p + 1, p + 4, p + 4, p + 1, p + 5])


## When the painted soles touch, carry them together. Limit convergence
## and shear across their gap so the inside edges of both pads stay round.
static func solve(at: Vector4, goal: Vector4, load_y: float = 0.0) -> Vector4:
	var d: Vector4 = goal - at
	var lo: float = maxf(-76.0, load_y - 52.0)
	var hi: float = minf(92.0, load_y + 52.0)
	var a: Vector2 = Vector2(d.x, clampf(d.y, lo, hi)).limit_length(105.0)
	var b: Vector2 = Vector2(d.z, clampf(d.w, lo, hi)).limit_length(105.0)
	var gap: float = at.z - at.x
	var split: float = smoothstep(80.0, 146.0, gap)
	var mid: Vector2 = (a + b) * 0.5
	var half: Vector2 = (b - a) * 0.5 * split
	var seam: float = _seam(gap)
	half.x = maxf(half.x, -seam * 0.48)
	var close: float = smoothstep(0.0, 0.35, -half.x / seam)
	half.y = lerpf(half.y, clampf(half.y, -0.75 * seam, 0.75 * seam), close)
	a = mid - half
	b = mid + half
	return Vector4(a.x, a.y, b.x, b.y)


static func _seam(gap: float) -> float:
	return maxf(14.0, gap * 0.5 - 63.0)


func show_legs(ci: CanvasItem, tex: Texture2D, tile: Rect2, dst: Rect2) -> void:
	var mid: float = (nominal.x + nominal.z) * 0.5
	var half: float = _seam(nominal.z - nominal.x)
	var lo: float = 0.5 + (mid - half) / dst.size.x
	var hi: float = 0.5 + (mid + half) / dst.size.x
	var x: Vector4 = Vector4(0.0, lo, hi, 1.0)
	var top: float = 0.556 if tex.get_height() > 288 else 0.0
	for i: int in BAND.size():
		for j: int in 4:
			var at: Vector2 = Vector2(x[j], maxf(BAND[i], top))
			_uvs[i * 4 + j] = (tile.position + tile.size * at) / tex.get_size()
	_bend(dst, x, top)
	RenderingServer.canvas_item_add_triangle_array(
		ci.get_canvas_item(),
		_indices,
		_points,
		[tint],
		_uvs,
		PackedInt32Array(),
		PackedFloat32Array(),
		tex.get_rid()
	)


## A high lifted knee can make the centre panel concave. Use the other
## diagonal when that happens. Ease toward a common shift if both fold.
func _bend(dst: Rect2, x: Vector4, top: float) -> void:
	var limit: float = (x.z - x.y) * dst.size.x * 6.0
	for attempt: int in 5:
		for i: int in BAND.size():
			var y: float = maxf(BAND[i], top)
			var left: Vector2 = _offset(i, true)
			var right: Vector2 = _offset(i, false)
			for j: int in 4:
				var p: Vector2 = dst.position + dst.size * Vector2(x[j], y)
				_points[i * 4 + j] = p + (left if j < 2 else right)
		if _join(1, limit) and _join(2, limit):
			return
		var share: float = 1.0 if attempt >= 3 else 0.25
		adjustment = adjustment.lerp(Vector4(0, dip, 0, dip), share)


func _join(row: int, limit: float) -> bool:
	var start: int = row * 4 + 1
	var index: int = (row * 3 + 1) * 6
	var a: Vector2 = _points[start]
	var b: Vector2 = _points[start + 1]
	var c: Vector2 = _points[start + 4]
	var d: Vector2 = _points[start + 5]
	var first: float = minf((b - a).cross(c - a), (d - c).cross(d - b))
	var other: float = minf((b - a).cross(d - b), (d - c).cross(c - a))
	var swap: bool = first < limit and other > first
	_indices[index + 2] = start + (5 if swap else 4)
	_indices[index + 4] = start + (0 if swap else 1)
	return maxf(first, other) >= limit


func _offset(i: int, left: bool) -> Vector2:
	var target: Vector2 = (
		Vector2(adjustment.x, adjustment.y) if left else Vector2(adjustment.z, adjustment.w)
	)
	var value: Vector2 = Vector2.DOWN * dip
	var off: Vector2 = value.lerp(target, PULL[i])
	if i == 2:
		var compression: float = clampf((dip - target.y) * 0.22, -8.0, 17.0)
		off.x += (-1.0 if left else 1.0) * compression
	return off
