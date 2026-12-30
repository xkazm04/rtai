class_name KingDiscs
extends RefCounted
## n45: many discs as one shape. The King's fight draws its coins, dust and smoke from circles, a
## volley 144 of them a frame, and the engine sends every circle to the graphics card as a shape of
## its own, each frame anew (8 ms on the volley's worst frames). Here the same 64-cornered discs,
## in the same order and inks, go there together: the same pixels (test_king_discs.gd).
## Add them in the order they lie, the lowest first, then draw() once.

## The corners the engine gives a filled circle.
const CORNERS: int = 64

static var _unit: PackedVector2Array = PackedVector2Array()
## The triangles of as many discs as were ever drawn at once.
static var _cuts: PackedInt32Array = PackedInt32Array()

var _points: PackedVector2Array = PackedVector2Array()
var _inks: PackedColorArray = PackedColorArray()
var _ink: PackedColorArray = PackedColorArray()


func _init() -> void:
	if _unit.is_empty():
		for i: int in CORNERS:
			@warning_ignore("return_value_discarded")
			_unit.append(Vector2.from_angle(TAU * float(i) / float(CORNERS)))
	@warning_ignore("return_value_discarded")
	_ink.resize(CORNERS)


func add(at: Vector2, r: float, ink: Color) -> void:
	_points.append_array(Transform2D(Vector2(r, 0.0), Vector2(0.0, r), at) * _unit)
	_ink.fill(ink)
	_inks.append_array(_ink)


func count() -> int:
	return _points.size() / CORNERS


func points() -> PackedVector2Array:
	return _points


func inks() -> PackedColorArray:
	return _inks


## Every disc so far, onto `ci` at its present draw origin (from its _draw).
func draw(ci: CanvasItem) -> void:
	if _points.is_empty():
		return
	RenderingServer.canvas_item_add_triangle_array(
		ci.get_canvas_item(), cuts(count()), _points, _inks
	)


## The triangles of `n` discs: a fan each.
static func cuts(n: int) -> PackedInt32Array:
	var each: int = (CORNERS - 2) * 3
	for disc: int in range(_cuts.size() / each, n):
		var from: int = disc * CORNERS
		for i: int in range(1, CORNERS - 1):
			_cuts.append_array(PackedInt32Array([from, from + i, from + i + 1]))
	return _cuts if _cuts.size() == n * each else _cuts.slice(0, n * each)
