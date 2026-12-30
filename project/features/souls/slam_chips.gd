class_name SlamChips
extends RefCounted
## n45 late-waves: SlamDebris' chips as one shape. Each was a shadow disc, a paper quad and a smooth
## ink outline of three strips: five buffers for the graphics card, eighty a tick for a slam's
## sixteen chips. These are the same triangles in the same order (the engine's own outline of a
## closed line, RendererCanvasCull.canvas_item_add_polyline), about the slam's centre, so that the
## small ones keep their precision far out in the city.

const FEATHER: float = 1.25
const CORNERS: int = 4
## Points of the outline's three strips: two a corner, the first corner twice.
const STRIP: int = 2 * (CORNERS + 1)
const SHAPE: int = CORNERS + 3 * STRIP
const POINTS: int = FlatDiscs.POINTS + SHAPE

static var _shapes: Dictionary[Vector2, PackedVector2Array] = {}
static var _cuts: Dictionary[int, PackedInt32Array] = {}

var _c: Vector2
var _points: PackedVector2Array = PackedVector2Array()
var _count: int = 0


## A slam at `c` (canvas px).
func _init(c: Vector2) -> void:
	_c = c


## One chip (`shape_of`) at `at`, turned `spin`; its shadow on the ground at `ground`, `r` px.
func add(ground: Vector2, r: float, at: Vector2, spin: float, shape: PackedVector2Array) -> void:
	var disc: PackedVector2Array = FlatDiscs.points(
		PackedVector3Array([Vector3(ground.x, ground.y, r)])
	)
	_points.append_array(Transform2D(0.0, -_c) * disc)
	_points.append_array(Transform2D(spin, at - _c) * shape)
	_count += 1


func points() -> PackedVector2Array:
	return _points


## Prints them all; leaves the item's draw origin at zero, as SlamDebris.chip does.
func draw(ci: CanvasItem, shadow: Color, paper: Color, ink: Color) -> void:
	if _count == 0:
		return
	var one: PackedColorArray = PackedColorArray()
	@warning_ignore("return_value_discarded")
	one.resize(POINTS)
	one.fill(ink)
	for i: int in FlatDiscs.POINTS:
		one[i] = shadow
	for i: int in CORNERS:
		one[FlatDiscs.POINTS + i] = paper
	var clear: Color = Color(ink, 0.0)
	for i: int in range(POINTS - 2 * STRIP + 1, POINTS, 2):  # the outer edge of both side strips
		one[i] = clear
	var inks: PackedColorArray = PackedColorArray()
	for _i: int in _count:
		inks.append_array(one)
	ci.draw_set_transform(_c)
	RenderingServer.canvas_item_add_triangle_array(
		ci.get_canvas_item(), cuts(_count), _points, inks
	)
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


static func cuts(count: int) -> PackedInt32Array:
	if _cuts.has(count):
		return _cuts[count]
	var out: PackedInt32Array = PackedInt32Array()
	for chip: int in count:
		var at: int = chip * POINTS
		for k: int in FlatDiscs.cuts(1):
			@warning_ignore("return_value_discarded")
			out.append(at + k)
		at += FlatDiscs.POINTS
		out.append_array([at, at + 1, at + 2, at, at + 2, at + 3])
		at += CORNERS
		for strip: int in 3:
			for k: int in STRIP - 2:
				out.append_array([at + k, at + k + 1, at + k + 2])
			at += STRIP
	_cuts[count] = out
	return out
