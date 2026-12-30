class_name FlatDiscs
extends RefCounted
## n45: a handful of plain filled discs, each at its own place and in its own ink, as one shape:
## the points, triangles and order of that many draw_circle calls (the engine's fan of 64, no
## feather), so the same pixels, with one buffer for the graphics card instead of one a disc.

const SEGMENTS: int = 64
const POINTS: int = SEGMENTS + 2

static var _fan: PackedVector2Array = PackedVector2Array()
static var _cuts: Dictionary[int, PackedInt32Array] = {}


## `discs`: where (x, y) and how big (z), the first at the bottom; one ink a disc.
static func draw(ci: CanvasItem, discs: PackedVector3Array, inks: PackedColorArray) -> void:
	if discs.is_empty():
		return
	var tints: PackedColorArray = PackedColorArray()
	var one: PackedColorArray = PackedColorArray()
	@warning_ignore("return_value_discarded")
	one.resize(POINTS)
	for ink: Color in inks:
		one.fill(ink)
		tints.append_array(one)
	RenderingServer.canvas_item_add_triangle_array(
		ci.get_canvas_item(), cuts(discs.size()), points(discs), tints
	)


static func points(discs: PackedVector3Array) -> PackedVector2Array:
	if _fan.is_empty():
		for i: int in SEGMENTS + 1:
			var a: float = i * TAU / SEGMENTS
			@warning_ignore("return_value_discarded")
			_fan.append(Vector2(cos(a), sin(a)))
		@warning_ignore("return_value_discarded")
		_fan.append(Vector2.ZERO)
	var out: PackedVector2Array = PackedVector2Array()
	for d: Vector3 in discs:
		var place: Transform2D = Transform2D(
			Vector2(d.z, 0.0), Vector2(0.0, d.z), Vector2(d.x, d.y)
		)
		out.append_array(place * _fan)
	return out


static func cuts(count: int) -> PackedInt32Array:
	if _cuts.has(count):
		return _cuts[count]
	var out: PackedInt32Array = PackedInt32Array()
	for disc: int in count:
		var at: int = disc * POINTS
		for i: int in SEGMENTS:
			out.append_array([at + SEGMENTS + 1, at + i, at + i + 1])
	_cuts[count] = out
	return out
