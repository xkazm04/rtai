class_name SquadCarInk
extends RefCounted
## Two small meshes keep a bracing officer at ordinary actor depth and
## his fingers over the sill. Each mesh submits an ordered list of strokes,
## filling in both the limb and its black outline in a single draw.

const PPM: float = SimConst.PX_PER_M
const TAN: Color = Color("#eaa65e")
const CUFF: Color = Color("#6c412e")
const INK: Color = Color("#171318")

const ARC: Array[Vector2] = [
	Vector2(0, -1),
	Vector2(.5, -.8660254),
	Vector2(.8660254, -.5),
	Vector2(1, 0),
	Vector2(.8660254, .5),
	Vector2(.5, .8660254),
	Vector2(0, 1)
]
const RIM: int = 14
const VERTICES: int = 1 + 2 * RIM

# Two layouts for the eight body strokes and the two pieces of either arm.
static var _layouts: Dictionary[int, PackedInt32Array] = {}

var _points: PackedVector2Array = []
var _colors: PackedColorArray = []
var _triangles: PackedInt32Array = []
var _next: int = 0


func _init(strokes: int) -> void:
	@warning_ignore("return_value_discarded")
	_points.resize(strokes * 2 * VERTICES)
	@warning_ignore("return_value_discarded")
	_colors.resize(_points.size())
	if _layouts.has(strokes):
		_triangles = _layouts[strokes]
		return
	# A solid fan with a one-pixel feather. The index order never changes.
	for core: int in range(0, _points.size(), VERTICES):
		for j: int in RIM:
			var a: int = core + 1 + j * 2
			var b: int = core + 1 + ((j + 1) % RIM) * 2
			@warning_ignore("return_value_discarded")
			_triangles.append_array(PackedInt32Array([core, a, b, a, a + 1, b, b, a + 1, b + 1]))
	_layouts[strokes] = _triangles


func draw(ci: Node2D) -> void:
	RenderingServer.canvas_item_add_triangle_array(
		ci.get_canvas_item(), _triangles, _points, _colors
	)
	_next = 0


func stroke(a: Vector2, b: Vector2, width: float, colour: Color) -> void:
	var along: Vector2 = a.direction_to(b)
	if along.is_zero_approx():
		along = Vector2.RIGHT
	var cross: Vector2 = -along.orthogonal()
	for pass_id: int in 2:
		var col: Color = INK if pass_id == 0 else colour
		var radius: float = PPM * 0.5 * (width + (0.068 if pass_id == 0 else 0.0))
		_put((a + b) * PPM * 0.5, col)
		for side: int in 2:
			var centre: Vector2 = (b if side == 0 else a) * PPM
			for v: Vector2 in ARC:
				var dir: Vector2 = (along * v.x + cross * v.y) * (1.0 if side == 0 else -1.0)
				_put(centre + dir * (radius - 0.42), col)
				_put(centre + dir * (radius + 0.69), Color(col, 0.0))


func _put(at: Vector2, col: Color) -> void:
	_points[_next] = at
	_colors[_next] = col
	_next += 1


static func palm(
	ci: Node2D, wrist: Vector2, direction: Vector2, side: float, spread: float
) -> void:
	var axis: Vector2 = direction.orthogonal() * side
	# One ink silhouette from the heel of the hand to the open thumb.
	if direction.is_zero_approx():
		return
	var reach: float = 0.19 + 0.05 * spread
	var fingers: Vector2 = wrist + direction * reach
	var outline: PackedVector2Array = [
		(wrist - axis * 0.07 - direction * 0.04) * PPM,
		(wrist - axis * 0.17 + direction * 0.05) * PPM,
		(wrist - axis * 0.15 + direction * 0.10) * PPM,
		(wrist - axis * 0.09 + direction * 0.085) * PPM,
		(fingers - axis * 0.077) * PPM,
		(fingers + axis * 0.055) * PPM,
		(fingers + axis * 0.105 - direction * 0.055) * PPM,
		(wrist + axis * 0.08 - direction * 0.04) * PPM
	]
	ci.draw_colored_polygon(outline, TAN)
	ci.draw_polyline(outline, INK, 1.7, true)
	ci.draw_line((fingers - direction * 0.09) * PPM, fingers * PPM, CUFF, 1.0, true)
