class_name SlamChips
extends RefCounted
## n45 late-waves: a paper chip of SlamDebris as one shape. It was a paper quad and a smooth ink
## outline of three strips: four buffers for the graphics card, sixteen chips a tick for a hundred
## ticks after a slam. These are the same triangles in the same order (the engine's own outline of a
## closed line, RendererCanvasCull.canvas_item_add_polyline), kept a size and drawn under the same
## transform. All chips in one array was tried: turned here instead of on the card they round
## differently, and a few pixels came out one shade off.

const FEATHER: float = 1.25
const CORNERS: int = 4
## Points of the outline's three strips: two a corner, the first corner twice.
const STRIP: int = 2 * (CORNERS + 1)
const POINTS: int = CORNERS + 3 * STRIP

static var _shapes: Dictionary[Vector2, PackedVector2Array] = {}
static var _cuts: PackedInt32Array = PackedInt32Array()


## The colours of a chip's points, the same for every chip of a tick.
static func inks(paper: Color, ink: Color) -> PackedColorArray:
	var out: PackedColorArray = PackedColorArray()
	@warning_ignore("return_value_discarded")
	out.resize(POINTS)
	out.fill(ink)
	for i: int in CORNERS:
		out[i] = paper
	var clear: Color = Color(ink, 0.0)
	for i: int in range(POINTS - 2 * STRIP + 1, POINTS, 2):  # the outer edge of both side strips
		out[i] = clear
	return out


## Prints one chip (`shape_of`) at `at`, turned `spin`; leaves the draw origin at zero.
static func draw(
	ci: CanvasItem, at: Vector2, spin: float, shape: PackedVector2Array, colours: PackedColorArray
) -> void:
	ci.draw_set_transform(at, spin)
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), cuts(), shape, colours)
	ci.draw_set_transform(Vector2.ZERO)


## The quad (SlamDebris.chip_points) and its outline's strips: the line, its left and right feather.
static func shape_of(s: float, w: float) -> PackedVector2Array:
	var key: Vector2 = Vector2(s, w)
	if _shapes.has(key):
		return _shapes[key]
	var quad: PackedVector2Array = SlamDebris.chip_points(s)
	var line: PackedVector2Array = PackedVector2Array()
	var left: PackedVector2Array = PackedVector2Array()
	var right: PackedVector2Array = PackedVector2Array()
	var half: float = w * 0.25  # a smooth line up to 2.5 px wide keeps half its width as its core
	for i: int in CORNERS + 1:
		var p: Vector2 = quad[i % CORNERS]
		var before: Vector2 = (p - quad[posmod(i - 1, CORNERS)]).normalized()
		var after: Vector2 = (quad[(i + 1) % CORNERS] - p).normalized()
		var side: Vector2 = _mitre(after, before)
		var edge: Vector2 = side * half
		var rim: Vector2 = side * FEATHER * minf(w * 0.5, 1.0)
		line.append_array([p + edge, p - edge])
		left.append_array([p + edge, p + edge + rim])
		right.append_array([p - edge, p - edge - rim])
	var out: PackedVector2Array = quad + line + left + right
	_shapes[key] = out
	return out


## The engine's offset of a line's corner (compute_polyline_edge_offset_clamped).
static func _mitre(dir: Vector2, before: Vector2) -> Vector2:
	var bisector: Vector2 = (before - dir).normalized()
	var turn: float = sin(atan2(bisector.cross(before), bisector.dot(before)))
	return bisector * clampf(1.0 / turn, -3.0, 3.0)


static func cuts() -> PackedInt32Array:
	if _cuts.is_empty():
		_cuts.append_array([0, 1, 2, 0, 2, 3])
		for strip: int in 3:
			var at: int = CORNERS + strip * STRIP
			for k: int in STRIP - 2:
				_cuts.append_array([at + k, at + k + 1, at + k + 2])
	return _cuts
